# Ashen Souls V2 — Ajustes das cartas de campo: segunda rodada

Iniciado em 2026-12-20, após a implementação da primeira rodada, conforme informado pelo desenvolvedor.

Referência histórica: [primeira rodada de ajustes](card-adjustments.md).

Este registro incremental contém exclusivamente as cartas e alterações solicitadas nesta segunda rodada. Preservar todos os demais parâmetros e comportamentos. A ausência de uma carta neste documento não representa nova validação. Valores indefinidos devem ser identificados como pendentes; sugestões não aprovadas não constituem requisitos. O registro não autoriza implementação automática.

## Ajustes solicitados

| Classe | Grau | Carta | Ajustes visuais | Ajustes mecânicos | Estado |
|---|---|---|---|---|---|
| Alchemist | II | Toxic Cloud | Aumentar de 6 para 8 animações de nuvens. Organizar em anel circular externo com 5 ou 6 efeitos equidistantes e 3 ou 2 efeitos internos, respectivamente, totalizando 8. Distribuição inicial sugerida: 6 externas e 2 internas. Preservar escala e sincronização atuais. | Nenhuma alteração solicitada; preservar dano, área e duração. | Pendente |
| Alchemist | III | Combat Elixir | Descer o VFX da gota verde (acid-splash), de modo que seu ponto de impacto fique abaixo dos pés de cada herói, e não nas pernas. Descer ligeiramente o VFX de fogo subsequente (power-up-aura), atualmente no nível dos pés, para ficar um pouco abaixo deles. Ajustar offsets verticais independentemente; valores exatos em pixels pendentes de ajuste visual. Preservar escala, sequência e duração. | Nenhuma alteração mecânica solicitada. | Pendente |
| Alchemist | IV | Chain Reaction | Centralizar todos os VFX da área no centro fixo da arena, mantendo sua distribuição relativa. | Substituir a seleção aleatória da área pela ativação automática sempre no centro fixo da arena (centro da tela na visão padrão). Preservar dano, dimensões e duração. | Pendente |
| Alchemist | V | Chemical Catastrophe | Repetir integralmente a sequência visual atual em duas ondas consecutivas, na mesma grande área centralizada; preservar escala, quantidade e distribuição por onda. Sincronizar cada onda com sua janela de dano. | Duplicar a ação mecânica atual: duas ondas consecutivas, cada uma com o dano integral atualmente aplicado pela carta (2× o dano nominal total, sem dividir entre ondas). Preservar área e duração individual de cada onda. Intervalo adicional entre ondas não especificado; sequência sem pausa adicional sugerida. Validar balanceamento posteriormente. | Pendente |
| Archer | I | Arrow Rain | Preservar quantidade, escala e sequência das animações; concentrar suas posições na área reduzida, mais próximas do centro. | Reduzir aproximadamente 30% da superfície total da área de dano e ajustar indicador de seleção correspondente. Interpretação geométrica: preservar proporção da elipse, multiplicando ambos os semieixos por sqrt(0,7) ≈ 0,837; preservar dano por inimigo, duração e cadência. | Pendente |
