# Segunda rodada de refinamento das cartas de campo

**Estado** Implementação local. Validação manual pendente no Hero Lab.

A rodada cobre as 54 cartas registradas nas 14 classes. **49** estão implementadas conforme os parâmetros decididos e **5** têm itens pendentes. As outras **16** entradas do catálogo foram preservadas. O [registro oficial](../card-adjustments-round-2.md) identifica o estado de cada carta.

## Implementação

- Perfis de VFX no catálogo controlam contagem, anéis, distribuição, escala, offsets, ordem de renderização e cadência de emissão. As spritesheets continuam a **12 fps**. Rotinas compartilhadas tratam impactos encadeados, repetições, grupos por pulso e dispersão pela arena. Efeitos extras não adicionam hits.
- Chain Reaction, Chemical Catastrophe e Endless Rain usam o centro fixo da arena. Chemical Catastrophe executa duas séries integrais de três hits e Shadow Blades executa dois hits integrais. As repetições reutilizam a janela atual da carta, sem pausa extra. Nas revisões de cadência autorizadas para Knight, Lancer e Mage, os hits repartidos mantêm contagem e dano total e acompanham o novo espaçamento visual.
- As reduções de superfície aprovadas usam proporções exatas no catálogo. Raise Dead usa uma formação triangular invertida de três esqueletos. Se uma das posições estiver bloqueada, a confirmação fica indisponível e a carta não é consumida.
- Endless Rain emite 44 flechas dentro da janela de 4 s, reservando tempo para queda, impacto e fade. Cataclysm usa 32 emissões dentro da janela de referência. Explosive Arrows usa três grupos de quatro pares dentro da área reduzida. O impacto visual fica na posição final de cada flecha.
- Phalanx usa o impacto de `sonic-boom.png` a +90° e `barrier-block.png` à direita e à frente dos heróis dentro da área. O buff de ATK existente foi preservado. Heaven's Wrath usa 16 colunas na arena e conserva o efeito de suporte junto aos heróis.
- A ativação, a execução, o tempo de animação e o indicador são compartilhados pelo Hero Lab e pelo combate. Os pools de distribuição, os saves e a progressão foram preservados.

## Folhas substitutas

| PNG local | Grade | Quadros reproduzidos |
|---|---|---:|
| `hunters-trap.png` | 4×3 de 48×48 | 12 |
| `quickdraw-slash.png` | 8×2 de 104×64 | 10 |
| `bone-spear-flight.png` | 8×1 de 70×32 | 8 |
| `bone-spear-impact.png` | 8×2 de 72×68 | 14 |
| `hammer-smash.png` | 8×2 de 84×56 | 14 |
| `barrier-block.png` | 8×2 de 40×56 | 15 |

O pivô usa os limites alfa dos quadros ocupados. Em Lance Storm, o voo gira 90° e termina no mesmo ponto em que começa o impacto. O nome local encontrado para o corte do Assassin foi `quickdraw-slash.png`.

## Valores visuais iniciais

Combat Elixir desloca a gota +10 px e a aura +5 px em Y. Toxic Cloud usa seis focos externos e dois internos. Burning Ground usa seis externos e quatro internos. Mass Execution varia a rotação até ±24°. O escudo visual de Phalanx usa +20 px em X. A segunda emissão de Resonant Pulse começa após 0,40 s. Royal Bladestorm, Spear Formation, Piercing Impact, Arcane Convergence, Arcane Rain, King's Judgment e Arcane Singularity usam intervalos de 0,065 s, 0,065 s, 0,045 s, 0,065 s, 0,065 s, 0,050 s e 0,050 s, respectivamente. Spear Formation foi baixada 14 px. Esses parâmetros estão configuráveis no catálogo.

## Pendências

- **Savage Impact, Flame Burst e Blade Circle.** As novas quantidades visuais estão implementadas. As áreas e os indicadores mantêm os valores anteriores até a definição dos percentuais.
- **Explosive Arrows.** A quantidade, a área reduzida e a sincronização de cada par visual foram implementadas. A primeira parcela mecânica acontece aos 0,10 s e o voo nativo leva cerca de 0,67 s. A cadência de dano foi preservada. Sincronizar o primeiro acerto com a chegada exige aprovar um atraso mecânico ou outra regra de lançamento.
- **Heaven's Wrath.** Os 16 focos foram implementados. Dano global e instantâneo foi preservado. Falta determinar o significado mecânico de prolongar a área mantendo um único hit. O fade geral do indicador continua em 0,5 s.

## Arquivos e validação

Alterados `data/cards/thematic_catalog.tres`, `scripts/cards/field_card.gd`, `field_card_area.gd`, `field_card_executor.gd` e `field_card_vfx.gd`. A revisão confirmou as dimensões de PNG e as células ocupadas. Gameplay, alinhamento visual e custo de renderização ainda precisam ser verificados em execução.

No **F5 → Configurações → Laboratório de Heróis → Teste de Cartas**, confira os círculos reduzidos, as contagens e o tempo das folhas substitutas, as duas séries do Alchemist e do Assassin e as versões global e automática. As três abas e o executor da rodada anterior continuam em uso. A CARDS-04 permanece fora desta entrega.
