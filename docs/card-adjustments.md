# Ashen Souls V2 — Registro de ajustes das cartas de campo

Criado em 2026-12-20 durante a validação manual CARDS-02/CARDS-03 no Hero Lab.

Registro exclusivo de ajustes visuais (VFX) e mecânicos (poder, dano, cura, duração, área e demais parâmetros) solicitados pelo desenvolvedor, por classe e carta. Referência: [catálogo oficial](thematic-card-field-skills.md).

Registrar apenas alterações solicitadas, preservando os detalhes e valores informados. Quando houver ambiguidade, marcar como pendente de definição. Estados por ajuste: Pendente, Implementado, Validado. Uma carta sem registro não significa que foi aprovada. Este documento não autoriza implementação automática nem substitui o catálogo normativo; incorporar as alterações aprovadas à documentação oficial após validação.

## Diretrizes transversais da revisão

- Indicadores de seleção de área: vermelho para dano/ofensiva, verde para suporte/cura/buffs e amarelo para efeitos híbridos de dano e suporte. Aplicação também aos indicadores de execução é uma extensão proposta, não uma decisão expressa.
- Quantidade, escala, posicionamento e cadência de VFX não alteram automaticamente dano, cura, pulsos ou quantidade de invocações. Preservar parâmetros não explicitamente alterados, inclusive escala e velocidade de animação, área e duração mecânica.
- Sincronizar VFX com a janela de dano ou buff quando solicitado. Não aumentar dano por aumentar quantidade de VFX; validar compatibilidade temporal e balanceamento. Valores indefinidos e sugestões não aprovadas permanecem pendentes.
- Alterações de alvo automático central usam o centro fixo da arena; cobertura global dispensa seleção manual quando explicitamente solicitada.
- Descrições propostas para atualização após validação: Greater Restoration — EN: Fully heals all allied heroes and grants health regeneration for 5 seconds. PT-BR: Restaura toda a vida dos heróis aliados e concede regeneração de vida por 5 segundos. Divine Grace — EN: Fully heals all allied heroes and grants a temporary holy aura that damages nearby enemies. PT-BR: Restaura toda a vida dos heróis aliados e concede uma aura sagrada temporária que causa dano aos inimigos próximos.
- Revisão de design concluída: 70/70 cartas, 14 classes; 2 aprovadas sem alterações, 68 com ajustes pendentes. Não equivale a implementação ou validação dos ajustes. Implementação por classe e validação manual no Hero Lab, mediante autorização; não avançar CARDS-04 automaticamente.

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
| IV | Anthem of Valor | Visual aprovado; sincronizar VFX com buff. | Acrescentar 3 s ao buff. | Pendente |
| V | Symphony of War | À frente dos heróis, escala +25%; sincronizar com buff. | Acrescentar 5 s ao buff. | Pendente |

## Cleric

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Prayer of Healing | À frente dos heróis, escala +25%. | Triplicar cura atual (3×). | Pendente |
| II | Divine Blessing | À frente dos heróis, escala +25%. | Triplicar cura atual (3×). | Pendente |
| III | Sacred Ground | Indicador verde; remover VFX no cenário e vincular efeito de cura a cada herói beneficiado, acompanhando-o. | Curar 100% do HP máximo dos heróis na área selecionada; preservar dimensões. | Pendente |
| IV | Greater Restoration | Escala +50%, à frente dos heróis; sincronização com regeneração proposta. | Restaurar instantaneamente 100% do HP máximo de todos os heróis vivos e conceder regeneração por 5 s. Taxa pendente; proposta não aprovada: 5% do HP máximo/s, limitada ao HP máximo. | Pendente |
| V | Divine Grace | VFX atual à frente de cada herói e VFX de Sacred Ground atrás; ambos acompanham o herói. | Cura integral dos heróis vivos, seguida de aura temporária de dano leve aos inimigos próximos de cada herói. Duração, raio, dano e acumulação pendentes; proposta não aprovada: 5 s, pulsos de 1 s, raio pequeno, dano baixo e sem acumulação entre auras. | Pendente |

## Druid

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Thorn Field | 6 VFX em posições aleatórias bem distribuídas na área circular. | Sem alteração. | Pendente |
| II | Nature's Embrace | Aumentar moderadamente a escala (20% sugeridos, não definidos); renderizar à frente dos heróis. | Sem alteração. | Pendente |
| III | Wild Growth | Aumentar de 5 para 8 animações de plantas uniformemente distribuídas na área circular. | Sem alteração. | Pendente |
| IV | Wrath of Nature | Aprovado sem alterações. | Aprovado sem alterações. | Aprovado sem alterações |
| V | Ancient Awakening | Aumentar quantidade de VFX distribuídos na área (contagem pendente); indicador amarelo por ser híbrido. | Preservar dano e cura. | Pendente |

## Fire Mage

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Flame Burst | 6 animações uniformemente distribuídas na área circular. | Sem alteração. | Pendente |
| II | Burning Ground | 8 animações uniformemente distribuídas na área circular; duração visual aprovada. | Sem alteração. | Pendente |
| III | Pillars of Fire | Preservar VFX atuais. | Ativação automática no centro fixo da arena, em vez de posição aleatória. | Pendente |
| IV | Inferno | 7 tornados simultâneos persistentes durante toda a área de dano; movimento lento, suave e contínuo por trajetórias variadas dentro da área; não desaparecer/reaparecer; fade-out suave ao final. | Movimento exclusivamente visual; preservar dano, área e duração. | Pendente |
| V | Meteor Storm | Substituir sprite de pré-impacto por círculos pequenos nativos da Godot, vermelhos, borda fina mais clara; preenchimento semitransparente sugerido. Indicador na posição/área exata do impacto, desaparecendo no impacto. Aumentar moderadamente escala dos meteoros; substituir três grupos por quedas individuais aleatórias dessincronizadas na área. | Preservar quantidade de meteoros, dano total, duração e área. | Pendente |

## Guardian

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Shared Guard | Escala +25%, atrás dos beneficiários; sincronizar com buff. | Sem alteração. | Pendente |
| II | Bubble Shield | Escala +30%, ligeiramente mais baixo no eixo Y, à frente dos heróis, acompanhando-os. | Preservar absorção e duração. | Pendente |
| III | Tower Bastion | Escudo da torre 4×, à frente; escudo dos heróis 2×, à frente; sincronizar com proteção. | Sem alteração. | Pendente |
| IV | Guardian's Oath | Escala +15%, à frente do protegido, baixar Y para cobrir os pés. | Sem alteração. | Pendente |
| V | Unbreakable Bastion | Escudo da torre 3× à frente; dos heróis 2× à frente e mais baixo; sincronizar com proteção. | Acrescentar 4 s à proteção. | Pendente |

## Knight

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Blade Circle | Substituir duas ondas de três lâminas por seis simultâneas uniformemente distribuídas na área circular; escala +15%. | Preservar dano total, cadência, duração e área. | Pendente |
| II | Rallying Guard | Escala +50%, à frente dos heróis; sincronizar com buff. | Acrescentar 2 s ao buff. | Pendente |
| III | Sword Storm | Substituir três ondas por VFX individuais a cada 0,1 s em posições aleatórias na área; preservar contagem e escala. | Ativação automática no centro fixo da arena. | Pendente |
| IV | Royal Bladestorm | Substituir três grupos por sequência de VFX individuais aleatórios na área, intervalos curtos conforme Sword Storm (referência 0,1 s); preservar escala e contagem até definição diferente. | Ativação automática no centro fixo da arena. | Pendente |
| V | King's Judgment | Eliminar três ondas sincronizadas; aumentar quantidade (pendente), VFX individuais a cada 0,1 s em posições aleatórias por toda a arena. | Preservar dano e cobertura global; verificar compatibilidade da sequência com duração atual. | Pendente |

## Lancer

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Spear Eruption | 6 VFX uniformemente distribuídos na área circular, sequência individual a cada 0,1 s. | Sem alteração. | Pendente |
| II | Spear Formation | Aumentar de 6 para aproximadamente 12 VFX individuais a cada 0,1 s, distribuídos na área circular grande; eliminar dois grupos de três. | Sem alteração. | Pendente |
| III | Piercing Impact | Substituir três grupos de cinco por 15 VFX individuais rápidos, aleatórios na área circular; intervalo de 0,1 s sugerido. | Sem alteração. | Pendente |
| IV | Lance Storm | 20 VFX individuais a cada 0,1 s, aleatórios e bem distribuídos na área circular. | Ativação automática no centro fixo da arena. | Pendente |
| V | Phalanx | 9 VFX uniformemente distribuídos na área circular, individuais a cada 0,1 s. | Preservar mecânica instantânea. | Pendente |

## Mage

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Arcane Burst | 5 animações uniformemente distribuídas na área circular. | Sem alteração. | Pendente |
| II | Thunder Field | Animações aprovadas. | Ativação automática no centro fixo da arena. | Pendente |
| III | Arcane Convergence | Eliminar três grupos; aumentar quantidade (pendente), VFX individuais a cada 0,1 s em posições aleatórias por toda a área circular. | Sem alteração. | Pendente |
| IV | Arcane Rain | Eliminar grupos; aumentar quantidade (pendente), VFX individuais a cada 0,1 s em posições aleatórias por toda a área circular. | Ativação automática no centro fixo da arena. | Pendente |
| V | Arcane Singularity | Aumentar quantidade (pendente); eliminar grupos; VFX individuais a cada 0,1 s em posições aleatórias por toda a arena. | Cobertura integral da arena, ativação automática sem seleção manual; preservar dano por inimigo e duração; validar balanceamento da ampliação. | Pendente |

## Necromancer

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Bone Field | Reduzir escala (percentual pendente); 8 animações simultâneas sincronizadas, uniformemente distribuídas na área circular. | Sem alteração. | Pendente |
| II | Raise Dead | Animação de invocação atrás de cada esqueleto deve ocorrer uma única vez, sem repetição ou loop; depois permanece apenas o esqueleto. | Reduzir área de seleção (percentual pendente); manter surgimento no centro selecionado, quantidade, atributos e duração das invocações. | Pendente |
| III | Soul Harvest | Dois grupos de 8 animações sincronizadas por grupo (16 total), distribuídas uniformemente na área circular; preservar escala e intervalo entre grupos. | Sem alteração. | Pendente |
| IV | Army of the Dead | Aprovado sem alterações. | Aprovado sem alterações. | Aprovado sem alterações |
| V | Death's Dominion | Aumentar duração e suavidade de fade-in e fade-out apenas do VFX fino estático persistente na arena; duração exata dos fades pendente. Preservar segundo VFX. | Sem alteração. | Pendente |

## Paladin

| Grau | Carta | Ajustes visuais | Ajustes de poder/mecânica | Estado |
|---|---|---|---|---|
| I | Sacred Strike | 7 animações uniformemente distribuídas na área circular; preservar escala, velocidade e sincronização. | Sem alteração. | Pendente |
| II | Divine Protection | À frente do herói, elevar acima da barra de vida, escala +15%; sincronizar com proteção. | Acrescentar 4 s à proteção. | Pendente |
| III | Sacred Explosion | Substituir grupos de cinco e dois por um grupo de 8 simultâneas sincronizadas, uniformemente distribuídas na área circular; escala +15%. | Preservar dano total, cadência, duração e área. | Pendente |
| IV | Divine Judgment | Sincronizar término dos VFX com fim da área de dano; preservar quantidade, escala, distribuição e cadência. | Sem alteração. | Pendente |
| V | Heaven's Wrath | Dobrar quantidade atual de animações, distribuir por toda a arena; sincronizar término dos VFX com fim da área de dano; preservar escala. | Aumentar duração da área de dano para acompanhar animações (valor pendente). Preservar dano total como recomendação conservadora, sujeita à validação. | Pendente |
