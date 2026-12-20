# Ashen Souls V2 — Registro de ajustes das cartas de campo

Criado em 2026-12-20 durante a validação manual CARDS-02/CARDS-03 no Hero Lab.

Registro exclusivo de ajustes visuais (VFX) e mecânicos (poder, dano, cura, duração, área e demais parâmetros) solicitados pelo desenvolvedor, por classe e carta. Referência: [catálogo oficial](thematic-card-field-skills.md).

Registrar apenas alterações solicitadas, preservando os detalhes e valores informados. Quando houver ambiguidade, marcar como pendente de definição. Estados por ajuste: Pendente, Implementado, Validado. Uma carta sem registro não significa que foi aprovada. Este documento não autoriza implementação automática nem substitui o catálogo normativo; incorporar as alterações aprovadas à documentação oficial após validação.

## Alchemist

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Acid Rain | Aumentar de 3 para 8 gotas (adicionar 5), distribuídas uniformemente por toda a região circular de dano. Efeito atual percebido como curto; preservar a área aprovada. | Sem alteração solicitada no dano, alcance ou duração mecânica. | Pendente |
| II | Toxic Cloud | Aumentar de 3 para 6 nuvens de fumaça, distribuídas uniformemente pela região circular de dano. Sincronizar o término de todas as animações de fumaça com o término do círculo de dano; nenhuma fumaça deve permanecer visível após o fim da área ativa. | Preservar dano, alcance, pulsos e duração mecânica atuais; ajustar somente o VFX. | Pendente |
| III | Combat Elixir | Substituir a gota única no centro da arena por uma gota de acid-splash na posição de cada herói vivo beneficiado. Preservar o efeito visual de buff power-up-aura já aprovado e a sequência existente. | Nenhuma alteração mecânica; preservar o buff coletivo, sem multiplicar sua aplicação pela quantidade de gotas. | Pendente |
| IV | Chain Reaction | Sincronizar o término da animação com o término da área de dano. Atualmente a área termina muito antes do VFX; ajustar o VFX para que ambos terminem simultaneamente. Preservar os demais aspectos visuais. | Nenhuma alteração mecânica solicitada; preservar a duração da área de dano e os demais parâmetros. | Pendente |
| V | Chemical Catastrophe | Sincronizar o término das últimas animações com o término da área de dano. Atualmente a área termina muito antes dos VFX finais; ajustar a sequência visual para que nenhum efeito permaneça após o fim da área ativa. Preservar os demais aspectos visuais. | Nenhuma alteração mecânica solicitada; preservar a duração da área de dano e os demais parâmetros. | Pendente |

## Archer

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Arrow Rain | Três ondas de 6 flechas cada (18 no total), em vez de 3 por onda; distribuir uniformemente na área de dano. | Preservar dano total, cadência e área. | Pendente |
| II | Explosive Arrows | Reutilizar queda de Arrow Rain em duas ondas de 4 flechas; no frame de impacto de cada flecha, gerar explosão na mesma posição. Posições aleatórias bem distribuídas dentro da área; 8 flechas e 8 explosões no total. | Preservar dano total, duas ondas e área; VFX adicionais não multiplicam dano. | Pendente |
| III | Hunter's Trap | Aumentar para 8 animações repetidas, distribuídas na área reduzida. Quantidade final explícita de 8 prevalece sobre a contagem intermediária informada. | Reduzir área (percentual pendente de definição); preservar dano e duração. Quantidade de armadilhas mecânicas não alterada sem autorização. | Pendente |
| IV | Endless Rain | Aumentar significativamente quantidade e frequência de flechas; disparos individuais dessincronizados, com intervalos e posições de impacto aleatórios dentro da área, formando chuva contínua. Quantidade e intervalo exatos pendentes. | Preservar seleção aleatória da área, dano total e duração. | Pendente |
| V | Skyfall | Aumentar quantidade de flechas acima de Endless Rain; disparos dessincronizados em posições aleatórias, com trajetórias diagonais ↘ e ↙, sprites rotacionadas conforme movimento. Distribuição aproximadamente equilibrada; quantidade, frequência e ângulo exatos pendentes. | Preservar cobertura integral da arena, dano total e duração. | Pendente |

## Assassin

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Shadow Blades | Reduzir moderadamente escala; substituir duas ondas de três cortes por sequência única de cinco cortes, com intervalos mínimos, sobreposição permitida e posições aleatórias dentro da área a cada ativação. | Preservar dano total e área; quantidade de VFX independente do dano. | Pendente |
| II | Veil of Shadows | Aumentar escala em 20–25%, renderizar à frente dos heróis, elevar ligeiramente no eixo Y, acompanhar heróis e sincronizar com buff. | Duração do buff: 15 segundos; preservar demais atributos. | Pendente |
| III | Mass Execution | Aumentar de 5 para 8 VFX circulares uniformemente distribuídos na área; preservar velocidade, escala e duração. | Preservar dano e demais parâmetros. | Pendente |
| IV | Phantom Field | Sincronizar término de todas as animações com fim da área de dano; quantidade e distribuição aprovadas. | Preservar mecânica. | Pendente |
| V | Death's Judgment | Substituir duas ondas por cinco grupos de quatro VFX (20 total), intervalos curtos (referência 0,2 s), posições aleatórias na arena e sobreposição; sincronizar fim dos VFX e área. | Preservar dano total inicialmente; reavaliar duração da área se insuficiente para a sequência. | Pendente |

## Barbarian

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Savage Impact | Aumentar de 3 para 5 impactos simultâneos uniformemente distribuídos na área circular; preservar escala e duração. | Preservar área média e dano total. | Pendente |
| II | War Cry | Aumentar escala em aproximadamente 10%; sincronizar animação com buff. | Definir duração do buff em 12 segundos; preservar demais atributos. | Pendente |
| III | Raging Pulse | Aumentar de 3 para 6 animações distribuídas uniformemente na área circular. | Preservar área média, dano e duração. | Pendente |
| IV | Earthbreaker | Aumentar de aproximadamente 5 para 8 animações de terremoto, ligeiramente maiores, distribuídas pela área. | Substituir posição aleatória pelo centro fixo da arena, sem alternância; preservar área, dano e duração. | Pendente |
| V | Cataclysm | Adicionar 4 VFX à quantidade atual; substituir duas ondas sincronizadas por grupos variáveis de 1 a 3 efeitos, intervalos de aproximadamente 0,1–0,2 s, posições aleatórias em toda a arena, sequência mais rápida e dessincronizada; sincronizar término com área de dano. | Preservar dano total, duração e cobertura integral da arena. | Pendente |

## Bard

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Song of Courage | Aumentar escala do brilho em 40% (1,4×), mantendo atrás do herói. | Preservar duração e atributos do buff. | Pendente |
| II | Quick Tempo | Aumentar escala da sprite em 20% (1,2×); sincronizar VFX com nova duração do buff. | Acrescentar 3 segundos à duração atual do buff; preservar demais atributos. | Pendente |
| III | Resonant Pulse | Aumentar de 5 para 8 animações distribuídas pela área; sincronizar término das animações com término da área de dano. | Preservar dano total, área e duração mecânica; ajustar VFX para sincronização. | Pendente |
| IV | Anthem of Valor | — | — | Sem registro |
| V | Symphony of War | — | — | Sem registro |

## Cleric

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Prayer of Healing | — | — | Sem registro |
| II | Divine Blessing | — | — | Sem registro |
| III | Sacred Ground | — | — | Sem registro |
| IV | Greater Restoration | — | — | Sem registro |
| V | Divine Grace | — | — | Sem registro |

## Druid

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Thorn Field | — | — | Sem registro |
| II | Nature's Embrace | — | — | Sem registro |
| III | Wild Growth | — | — | Sem registro |
| IV | Wrath of Nature | — | — | Sem registro |
| V | Ancient Awakening | — | — | Sem registro |

## Fire Mage

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Flame Burst | — | — | Sem registro |
| II | Burning Ground | — | — | Sem registro |
| III | Pillars of Fire | — | — | Sem registro |
| IV | Inferno | — | — | Sem registro |
| V | Meteor Storm | — | — | Sem registro |

## Guardian

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Shared Guard | — | — | Sem registro |
| II | Bubble Shield | — | — | Sem registro |
| III | Tower Bastion | — | — | Sem registro |
| IV | Guardian's Oath | — | — | Sem registro |
| V | Unbreakable Bastion | — | — | Sem registro |

## Knight

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Blade Circle | — | — | Sem registro |
| II | Rallying Guard | — | — | Sem registro |
| III | Sword Storm | — | — | Sem registro |
| IV | Royal Bladestorm | — | — | Sem registro |
| V | King's Judgment | — | — | Sem registro |

## Lancer

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Spear Eruption | — | — | Sem registro |
| II | Spear Formation | — | — | Sem registro |
| III | Piercing Impact | — | — | Sem registro |
| IV | Lance Storm | — | — | Sem registro |
| V | Phalanx | — | — | Sem registro |

## Mage

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Arcane Burst | — | — | Sem registro |
| II | Thunder Field | — | — | Sem registro |
| III | Arcane Convergence | — | — | Sem registro |
| IV | Arcane Rain | — | — | Sem registro |
| V | Arcane Singularity | — | — | Sem registro |

## Necromancer

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Bone Field | — | — | Sem registro |
| II | Raise Dead | — | — | Sem registro |
| III | Soul Harvest | — | — | Sem registro |
| IV | Army of the Dead | — | — | Sem registro |
| V | Death's Dominion | — | — | Sem registro |

## Paladin

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Sacred Strike | — | — | Sem registro |
| II | Divine Protection | — | — | Sem registro |
| III | Sacred Explosion | — | — | Sem registro |
| IV | Divine Judgment | — | — | Sem registro |
| V | Heaven's Wrath | — | — | Sem registro |
