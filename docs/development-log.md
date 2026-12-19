# Registro de desenvolvimento — Ashen Souls V2

## Estado atual

**V2-01 — Combat Core.** Implementada e testada em uma amostra de combate. Aguarda avaliação pelo F5 e aceite explícito. A V2-02 ainda não foi iniciada.

O F5 abre em janela de **1600 × 900**, com referência lógica de 1280 × 720 e expansão conforme a proporção da janela. A amostra inclui Knight, torre e 24 inimigos de três espécies. Arraste o Knight para um ponto livre para reposicioná-lo. Use **Reiniciar** para repetir o combate.

## Histórico

| Etapa | Entrega e evidências | Situação |
| --- | --- | --- |
| **V2-00 — Foundation & Selective Migration** | Fundação independente, núcleo Lightweight Enemy System da V1 e recursos das 14 classes. Proveniência de 101 PNGs conferida. Importação, smoke e playtest renderizado passaram. [Relatório](reports/v2-00.md) · [Manifesto](asset-provenance.md) | Validada. Fundação registrada no commit local `faf4d19`. |
| **V2-01 — Combat Core** | Knight com básico multi-alvo e Sonic Boom em cooldown independente, reposicionamento com recuperação de 0,5 s, torre com projéteis e integração de dano e morte. A regressão da fundação e o smoke de combate emitiram `GODOT_SMOKE_OK`. Playtest renderizado em 1600 × 900. [Relatório](reports/v2-01.md) | Registrada localmente na branch `codex/v2-00`. Aguarda aceite. |
| **V2-02 — Wave Director** | Após o aceite, implementar três ondas configuráveis, entradas pelo topo e laterais, intervalos, regeneração de HP e HUD segmentada. | Planejada. |

A meta de 500 inimigos simultâneos a 60 FPS em combate completo segue pendente de medição.

## Manutenção

Atualizar o estado atual e o histórico a cada entrega, teste relevante ou aceite. Registrar o resultado verificável, as pendências e a próxima etapa. Usar os relatórios de etapa para os detalhes técnicos.

[Plano operacional](development-plan.md) · [Central oficial da V2](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/)
