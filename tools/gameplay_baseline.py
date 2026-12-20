"""Run and reconcile the V2-12.5C1 gameplay diagnostics in fresh Godot profiles."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
STAGES = ("first_stage", "knight_path_a", "knight_path_b")
HEROES = (
    "alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid",
    "firemage", "guardian", "lancer", "mage", "necromancer", "paladin",
)


def extract(output, marker):
    rows = [json.loads(line[len(marker):]) for line in output.splitlines() if line.startswith(marker)]
    if len(rows) != 1:
        raise ValueError(f"Expected one {marker.strip()} line, got {len(rows)}")
    return rows[0]


def validate(metrics, trace, scenario):
    stage, behavior, hero = scenario
    assert abs(metrics["tower_hp"] - (100 - trace["tower_damage"] + trace["tower_repaired"])) < 0.001
    assert trace["pressure_ticks"] >= 1 and trace["enemy_ticks"] >= 0
    plays = [action for action in trace["actions"] if action["type"] == "play"]
    choices = [action for action in trace["actions"] if action["type"] == "choice"]
    moves = [action for action in trace["actions"] if action["type"] == "reposition"]
    assert (metrics["stage"], trace["behavior"], metrics["protagonist"]) == scenario
    assert metrics["won"] == trace["result"]["won"]
    assert metrics["defeat_reason"] == ("" if metrics["won"] else "tower_destroyed")
    assert metrics["kills"] == trace["result"]["kills"]
    assert metrics["accepted"] == trace["admission_signals"]
    assert metrics["enemy_deaths"] == trace["death_signals"] == sum(metrics["kills"].values())
    assert metrics["accepted"] == metrics["enemy_deaths"] + metrics["remaining_enemies"]
    assert metrics["peak_enemies"] == trace["observed_peak"] <= metrics["accepted"]
    assert metrics["skipped"] == 0
    assert metrics["energy_spent"] == sum(action["cost"] for action in plays)
    assert metrics["cards_played"] == [action["card"] for action in plays]
    assert metrics["initial_energy"] + metrics["energy_generated"] == metrics["energy_spent"] + metrics["final_energy"]
    assert 0 <= metrics["final_energy"] <= trace["energy_limit"]
    assert metrics["enemy_deaths"] == (
        metrics["energy_generated"] * trace["essence_per_energy"]
        + metrics["final_essence"] + metrics["essence_wasted_at_cap"]
    )
    assert 0 <= metrics["empty_active_seconds"] <= metrics["active_seconds"]
    assert metrics["empty_active_seconds"] <= metrics["empty_combat_seconds"] <= metrics["combat_seconds"]
    assert abs(metrics["combat_seconds"] - sum(metrics[key] for key in (
        "active_seconds", "intermission_seconds", "cleanup_seconds",
    ))) < 0.001
    assert abs(metrics["combat_seconds"] + metrics["selection_hold_seconds"] - trace["ticks"] / 60) <= 0.034
    assert abs(metrics["selection_hold_seconds"] - len(choices) / 2) < 0.001
    for metric, phase in (("empty_combat_seconds", None), ("empty_active_seconds", "ACTIVE")):
        empty_ticks = sum(span["last_tick"] - span["first_tick"] + 1
                          for span in trace["empty_spans"] if phase is None or span["phase"] == phase)
        assert abs(metrics[metric] - empty_ticks / 60) <= 0.017
    assert len(choices) <= len(trace["intervals"]) <= 2
    assert 0 <= metrics["tower_hp"] <= metrics["tower_max_hp"] == 100
    assert all(0 <= unit["hp"] <= unit["max_hp"] for unit in metrics["heroes"].values())
    assert bool(metrics["tower_hp"]) == metrics["won"]
    if metrics["won"]:
        assert metrics["remaining_enemies"] == 0 and len(choices) == 2
    if behavior == "passive":
        assert not plays
    if behavior != "tactical":
        assert not moves


def run_case(godot, scenario, enabled=True, reference=False):
    with tempfile.TemporaryDirectory(prefix="ashen-v2-qa-") as directory:
        args = [godot, "--headless", "--fixed-fps", "60", "--resolution", "1280x720",
                "--path", str(ROOT), "--script", "res://tests/gameplay_baseline.gd", "--", *scenario]
        if reference:
            args.append("--reference")
        if enabled:
            args.append("--gameplay-baseline")
        run = subprocess.run(args, env=dict(os.environ, APPDATA=directory, LOCALAPPDATA=directory),
                             timeout=30, capture_output=True, text=True, encoding="utf-8", errors="replace")
    output = run.stdout + run.stderr
    if run.returncode or re.search(r"(?m)^\s*(?:SCRIPT ERROR|ERROR):", output):
        raise RuntimeError(f"{scenario}:\n{output}")
    trace = extract(output, "GAMEPLAY_TRACE ")
    if not enabled:
        if "GAMEPLAY_BASELINE " in output:
            raise ValueError("Diagnostics emitted without the opt-in flag")
        return trace
    metrics = extract(output, "GAMEPLAY_BASELINE ")
    try:
        validate(metrics, trace, scenario)
    except AssertionError as error:
        raise RuntimeError(f"Inconsistent counters for {scenario}:\n{output}") from error
    return {"metrics": metrics, "trace": trace}


def validate_candidate(runs):
    text = (ROOT / "docs/development-log.md").read_text(encoding="utf-8")
    matrix = text.split("## V2-12.5C2 — Candidato inicial publicado", 1)[1]
    rows = re.findall(
        r"^\| (first_stage|knight_path_a|knight_path_b) \| (\d+) \| (\d+) \| "
        r"(TOP|LEFT|RIGHT) \| (\w+) \| (\d+) \|$", matrix, re.MULTILINE,
    )
    totals = ((18, 25, 32), (21, 30, 39), (24, 35, 46))
    assert len(rows) == 63
    for stage, expected_waves in zip(STAGES, totals, strict=True):
        planned = [(int(wave), int(second), sector, species, int(count))
                   for row_stage, wave, second, sector, species, count in rows if row_stage == stage]
        for wave, duration, count in zip((1, 2, 3), (25, 35, 45), expected_waves, strict=True):
            pulses = [item for item in planned if item[0] == wave]
            assert [item[1] for item in pulses] == list(range(0, duration, 5))
            assert sum(item[4] for item in pulses) == count
        for run in runs:
            metrics, trace = run["metrics"], run["trace"]
            if metrics["stage"] != stage:
                continue
            assert trace["wave_durations"] == [25, 35, 45]
            assert trace["stage_resource"] == f"res://data/stages/{stage}.tres"
            assert len(trace["spawns"]) == metrics["accepted"] == sum(expected_waves)
            by_wave = sorted(trace["spawns"], key=lambda event: (event["wave"], event["elapsed"]))
            offset = 0
            delay = 0.0
            for wave, second, sector, species, count in planned:
                for event in by_wave[offset:offset + count]:
                    assert (event["wave"], event["sector"], event["species"]) == (wave, sector, species)
                    delay = max(delay, event["elapsed"] - second)
                    assert -0.001 <= event["elapsed"] - second <= 0.2
                offset += count
            trace["max_admission_delay_seconds"] = delay


def compare_repeats(first_runs, repeats):
    for first, repeat in zip(first_runs, repeats, strict=True):
        assert first["trace"] == repeat["trace"], first["trace"]["result"]
        assert {key: value for key, value in first["metrics"].items() if key != "wall_seconds"} == {
            key: value for key, value in repeat["metrics"].items() if key != "wall_seconds"
        }, first["trace"]["result"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--pilot", action="store_true", help="Run the three Knight profiles on First Stage")
    parser.add_argument("--candidate", action="store_true", help="Repeat active/tactical C2 and replay C1")
    args = parser.parse_args()
    studio = (ROOT / (ROOT / ".studio-path").read_text().strip()).resolve()
    godot = json.loads((studio / "config/tools.local.json").read_text(encoding="utf-8-sig"))["godot"]
    knight = [(stage, behavior, "knight") for stage in STAGES
              for behavior in ("passive", "active", "tactical")]
    cases = knight[:3] if args.pilot else knight * 2 + [
        (stage, "active", hero) for hero in HEROES for stage in STAGES
    ]
    if args.candidate:
        focused = [case for case in knight if case[1] != "passive"]
        cases = focused * 3
        with ThreadPoolExecutor(max_workers=4) as pool:
            futures = [pool.submit(run_case, godot, case, reference=index < 6)
                       for index, case in enumerate(cases)]
            results = []
            for index, (case, future) in enumerate(zip(cases, futures, strict=True)):
                results.append(future.result())
                print(f"PASS {'C1' if index < 6 else 'C2'} {' '.join(case)}", flush=True)
        args.output.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
        validate_candidate(results[6:])
        compare_repeats(results[6:12], results[12:18])
        args.output.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
        return
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = []
        for case, result in zip(cases, pool.map(lambda case: run_case(godot, case), cases), strict=True):
            results.append(result)
            print(f"PASS {' '.join(case)}", flush=True)
    args.output.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    if not args.pilot:
        for first, repeat in zip(results[:9], results[9:18], strict=True):
            assert first["trace"] == repeat["trace"], first["trace"]
            assert {key: value for key, value in first["metrics"].items() if key != "wall_seconds"} == {
                key: value for key, value in repeat["metrics"].items() if key != "wall_seconds"
            }
        assert run_case(godot, knight[0], enabled=False) == results[0]["trace"]


if __name__ == "__main__":
    main()
