# CARDS-02 — Mecânicas e VFX

**Data** 2026-12-20  
**Estado** Implementada — aguardando validação manual no Hero Lab.

## Cobertura

O executor lê os efeitos das 70 cartas de campo do catálogo da CARDS-01. São 27 ativações manuais, 17 aleatórias, 25 globais e uma prioritária. A entrega cobre dano direto e periódico, execução de comuns, cura imediata e periódica, mitigação, escudos, modificadores independentes de ATK, ATK SPD e Skill CDR, armadilhas, invocações e efeitos híbridos.

| Classe | Graus I–V |
|---|---|
| Alchemist | Acid Rain, Toxic Cloud, Combat Elixir, Chain Reaction, Chemical Catastrophe |
| Archer | Arrow Rain, Explosive Arrows, Hunter's Trap, Endless Rain, Skyfall |
| Assassin | Shadow Blades, Veil of Shadows, Mass Execution, Phantom Field, Death's Judgment |
| Barbarian | Savage Impact, War Cry, Raging Pulse, Earthbreaker, Cataclysm |
| Bard | Song of Courage, Quick Tempo, Resonant Pulse, Anthem of Valor, Symphony of War |
| Cleric | Prayer of Healing, Divine Blessing, Sacred Ground, Greater Restoration, Divine Grace |
| Druid | Thorn Field, Nature's Embrace, Wild Growth, Wrath of Nature, Ancient Awakening |
| Fire Mage | Flame Burst, Burning Ground, Pillars of Fire, Inferno, Meteor Storm |
| Guardian | Shared Guard, Bubble Shield, Tower Bastion, Guardian's Oath, Unbreakable Bastion |
| Knight | Blade Circle, Rallying Guard, Sword Storm, Royal Bladestorm, King's Judgment |
| Lancer | Spear Eruption, Spear Formation, Piercing Impact, Lance Storm, Phalanx |
| Mage | Arcane Burst, Thunder Field, Arcane Convergence, Arcane Rain, Arcane Singularity |
| Necromancer | Bone Field, Raise Dead, Soul Harvest, Army of the Dead, Death's Dominion |
| Paladin | Sacred Strike, Divine Protection, Sacred Explosion, Divine Judgment, Heaven's Wrath |

## Regras e integração

- Elipses de 25%, 50% e 75% mantêm a proporção da arena de referência em coordenadas de mundo. O centro manual é limitado às bordas e o aleatório é sorteado na faixa que acomoda a elipse. 100% inclui todos os inimigos elegíveis. A prévia manual usa a mesma geometria da resolução.
- A confirmação valida mão e energia antes de consumir. Cartas de área podem ser usadas em terreno vazio e usam o ATK base da classe quando o herói correspondente estiver ausente. Quando ele está vivo, usam seu ATK efetivo. Cartas de invocação ainda exigem espaço para os esqueletos. Ações automáticas usam o fluxo existente sem pedir alvo manual. Os pulsos começam depois de 1 s e seguem os intervalos e contagens do catálogo.
- As 18 cartas de dano total com impactos múltiplos usam duas ou três ondas configuradas no catálogo, em parcelas iguais sobre a área resolvida. A posição do alvo é verificada em cada onda e a quantidade de sprites nunca altera a parcela aplicada.
- Prioridade pelo menor percentual de HP no momento da ativação, com desempate na ordem do roster. Cura, escudos e buffs incidem em destinatários vivos. O mesmo efeito da mesma carta é renovado. O escudo da carta tem reserva própria e não altera a duração do escudo legado. Execuções instantâneas de comuns passam pela morte normal do E11.
- Hunter's Trap cria seis armadilhas acionadas por contato por ativação, com raio de contato padrão de 18 px e raio de explosão de 54 px, configuráveis na arena. Cada armadilha some na primeira detonação ou ao expirar. Invocações usam o perfil aliado existente e os totais e durações do catálogo. A ativação exige posições livres para o grupo previsto. Armadilhas e invocações seguem as quantidades por carta, sem um teto adicional compartilhado.
- A apresentação usa os 70 PNGs locais. A grade de oito folhas vem da referência explícita e as demais seguem a estimativa da própria prévia. Os sprites são desenhados em lote, com atraso, deslocamento, rotação, recoloração e âncora separados da mecânica. [Código-fonte da referência visual aprovada](https://github.com/patrck-dev/codex-game-studio/blob/7d4ab03/ashen-souls/field-skills/index.html)
- Combat Elixir quebra a poção e aplica os buffs após 0,65 s. Soul Harvest contabiliza acertos efetivos, com cura limitada a 15% por herói. Guardian's Oath separa proteção principal e secundária. Phalanx e Heaven's Wrath aplicam dano imediato e suporte de seis segundos. O visual do buff de Phalanx permanece sem um efeito separado aprovado. Death's Dominion usa a névoa e as gavinhas sem `grave-rise`.

## Correção do indicador de área na CARDS-03

O PNG local `aoe-circle-loop.png` substituiu o indicador elíptico desenhado anteriormente. O atlas mede 768×186 px, com 24 quadros ocupados em grade de 8×3 e células de 96×62 px. Em loop de 12 fps, os recortes alfa de 91×57 px ou 89×55 px são ajustados aos diâmetros da mesma `FieldCardArea` usada na confirmação. A correção é visual e preserva alcance, confirmação, Esc e o consumo somente após uso válido. A inspeção foi estática. A conferência no Godot aguarda o F5.

## Arquivos e validação

Após a conferência manual da prévia, o desenvolvedor pediu um indicador estático. A área agora é preenchida em vermelho translúcido, com a mesma geometria da confirmação. O atlas permanece no projeto.

Os efeitos das cartas agora são ordenados individualmente pela base visível dos sprites, no mesmo grupo dos personagens e da torre. O pivô visual da torre foi alinhado ao pé da construção, preservando sua colisão. A conferência de sobreposição aguarda o F5.

Após a confirmação de uma carta de área, o terreno permanece marcado até o último pulso, a última onda ou a retirada da última armadilha. Em efeitos instantâneos, o marcador fica brevemente visível. A animação tem seu próprio relógio e conclui o ciclo atual antes de desaparecer em uma transição curta de opacidade. O alcance e os instantes do dano permanecem iguais. Cancelar a mira remove somente a prévia. Limpar ou reiniciar a arena remove todos os marcadores e VFX.

O tamanho visual agora usa unidades de mundo. Os efeitos regionais têm uma extensão padrão de 104 px, os de suporte 68 px e os sprites das flechas 44 px. Em Arrow Rain, Endless Rain e Skyfall, a flecha cai até o ponto de impacto, onde o sprite de impacto entra direto no quadro de contato, depois dos três quadros de deslocamento horizontal da folha original. A sequência de impacto termina normalmente. Alcance, dano e cadência mecânica foram preservados.

- Execução e VFX em `scripts/cards/field_card_area.gd`, `field_card_executor.gd`, `field_card_status.gd`, `field_card_vfx.gd`, shader e material. Integração em `scripts/card_sample.gd`, `scripts/composition_sample.gd`, `scripts/cards/card_drop_surface.gd`, `scripts/cards/card_hud.gd`, `scripts/cards/card_state.gd`, `scripts/combat/health.gd`, `scripts/combat/battle_hero.gd` e `scripts/combat/lightweight_enemy.gd`. Parâmetros em `data/cards/thematic_catalog.tres`.
- O executor integra o caminho compartilhado de confirmação, mas a distribuição normal e as cartas legadas continuam com as definições legadas. O seletor e os controles para usar as 70 cartas ficam na CARDS-03. Os saves e o layout da CARDS-01 foram preservados.
- Revisão estática de catálogo, caminhos e código. Sem execução Godot, testes, capturas, benchmarks ou exportações. A CARDS-03 disponibiliza o roteiro manual pelo F5 no Hero Lab. Conferir alcance manual e Esc, consumo único, pulsos, prioridade em empate, armadilhas por contato, imunidade de Varkhan à execução, expiração dos esqueletos e limpeza de efeitos. Conferir também as sequências e a legibilidade dos VFX em escala de arena. [Roteiro CARDS-03](cards-03.md)
