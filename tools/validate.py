"""Import V2 and exercise its real main scene through the Studio smoke flag."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile


def main() -> int:
    project = Path(__file__).resolve().parents[1]
    studio = (project / (project / ".studio-path").read_text().strip()).resolve()
    config = json.loads((studio / "config/tools.local.json").read_text(encoding="utf-8-sig"))
    godot = config["godot"]
    for name, args in (
        ("import", ["--editor", "--import"]),
        ("foundation", ["res://scenes/foundation.tscn", "--", "--studio-validate"]),
        ("combat", ["res://scenes/combat_sample.tscn", "--", "--studio-validate"]),
        ("waves", ["--fixed-fps", "60", "res://scenes/wave_sample.tscn", "--", "--studio-validate"]),
        ("cards", ["--fixed-fps", "60", "res://scenes/card_sample.tscn", "--", "--studio-validate"]),
        ("composition", ["--fixed-fps", "60", "res://scenes/composition_sample.tscn", "--", "--studio-validate"]),
        ("hero_lab", ["--fixed-fps", "60", "--", "--studio-validate"]),
        ("thematic_cards", ["--fixed-fps", "60", "--", "--studio-validate", "--thematic-cards"]),
        ("horde_matrix", ["--fixed-fps", "60", "--", "--studio-validate", "--horde-matrix"]),
        ("foundation_progression", ["--fixed-fps", "60", "--", "--studio-validate", "--foundation-progression"]),
    ):
        with tempfile.TemporaryDirectory(prefix="ashen-v2-qa-") as isolated:
            env = {**os.environ, "APPDATA": isolated, "LOCALAPPDATA": isolated}
            result = subprocess.run(
                [godot, "--headless", "--path", str(project), *args],
                cwd=project, env=env, capture_output=True, text=True, encoding="utf-8",
                errors="replace", timeout=30,
            )
            output = result.stdout + result.stderr
            print(output, end="")
            errors = re.search(r"(?im)^\s*(?:SCRIPT ERROR|ERROR):", output)
            marker = name == "import" or "GODOT_SMOKE_OK" in output
            if result.returncode or errors or not marker:
                print(f"FAIL {name} (exit={result.returncode}, marker={marker})")
                return 1
            print(f"PASS {name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
