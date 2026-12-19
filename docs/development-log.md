# Registro de desenvolvimento — Ashen Souls V2

## Estado atual

**V2-03 — Energy & Cards.** Implementada e testada na fase de referência. Aguarda avaliação pelo F5 e aceite explícito. A V2-04 ainda não foi iniciada.

O F5 abre em janela de **1600 × 900**, com referência lógica de 1280 × 720 e expansão conforme a proporção da janela. O Knight e a torre enfrentam 39 inimigos distribuídos em três ondas. Arraste o Knight para um ponto livre para reposicioná-lo. Use **Reiniciar** para repetir a fase.

O playtest da V2-02 também recebeu as duas barras sobre o herói que existiam na V1. A superior mostra a vida e a inferior, em dourado, mostra a recarga da habilidade especial. As barras acompanham o reposicionamento e desaparecem na morte.

Na V2-03, as baixas alimentam a energia exibida abaixo à esquerda. Arraste uma carta da mão para um alvo compatível. Use Esc para cancelar. Escolha uma de três cartas em cada intervalo.

## Histórico

| Etapa | Entrega e evidências | Situação |
| --- | --- | --- |
| **V2-00 — Foundation & Selective Migration** | Fundação independente, núcleo Lightweight Enemy System da V1 e recursos das 14 classes. Proveniência de 101 PNGs conferida. Importação, smoke e playtest renderizado passaram. [Relatório](reports/v2-00.md) · [Manifesto](asset-provenance.md) | Validada. Fundação registrada no commit local `faf4d19`. |
| **V2-01 — Combat Core** | Knight com básico multi-alvo e Sonic Boom em cooldown independente, reposicionamento com recuperação de 0,5 s, torre com projéteis e integração de dano e morte. Playtest renderizado em 1600 × 900. [Relatório](reports/v2-01.md) | Concluída. Commit `1c102f0`. |
| **V2-02 — Wave Director** | Três ondas configuráveis, entradas pelo topo e laterais, HUD segmentada, regeneração de HP e limpeza final. O teste admitiu 39 inimigos, fez dois intervalos e registrou uma vitória. [Relatório](reports/v2-02.md) | Concluída. Prosseguimento autorizado para V2-03. |
| **V2-03 — Energy & Cards** | Energia por baixas, seleção de uma entre três cartas, mão, substituição, arraste, validação de alvo e consumo. [Relatório](reports/v2-03.md) | Implementada e testada. Aguarda aceite. |
| **V2-04 — Hero Composition** | Formação de classes únicas com recrutamento, evolução e retorno de aliados conforme o plano. | Planejada. |

A meta de 500 inimigos simultâneos a 60 FPS em combate completo segue pendente de medição.

## Manutenção

Atualizar o estado atual e o histórico a cada entrega, teste relevante ou aceite. Registrar o resultado verificável, as pendências e a próxima etapa. Usar os relatórios de etapa para os detalhes técnicos.

[Plano operacional](development-plan.md) · [Central oficial da V2](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/)
