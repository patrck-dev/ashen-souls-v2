# VFX 2.0 — Mapeamento de habilidades por classe

Status desta seção histórica: sugestões individuais, não aprovadas como cartas. Fonte: https://codex-game-studio.vercel.app/ashen-souls/vfx-2.0/ . Inventário HTML revisado; animações não validadas visualmente.

## Referência histórica: habilidades individuais (não são cartas)
Classe | Básico | Ultimate | cinco sugestões individuais anteriores (VFX)
---|---|---|---
Alchemist | acid-glob-flight + acid-glob-impact | toxic-explosion | acid-splash; small-explosion; poison-cloud; cluster-bomb; toxic-explosion
Archer | arrow-flight + arrow-impact | arrow-flight em chuva | arrow-flight; triple shot; wind-blade; volley; rain
Assassin | dagger-slash | shadow-burst | dagger-slash; shadow-claw; crit-hit; shadow-step + blood-slash; shadow-explosion
Barbarian | axe-smear | ground-slam | axe-smear; berserk; spin-slash; fissure; ground-slam + shockwave-ring
Bard | sonic-boom | power-up-aura + music-notes | music-notes; haste; sonic-boom; power-up-aura; music-notes + buff-arrow
Cleric | holy-lance-flight + holy-lance-impact | holy-heal + blessed | heal-plus; blessed; sanctuary; holy-heal; angel-feathers + holy-nova
Druid | thorn-shot-flight + thorn-shot-impact | leaf-storm | thorn-shot-flight; bloom-heal; sprout-burst; earth-spike; leaf-storm + nature-cast
Fire Mage | fireball-flight + fireball-impact | meteor-strike | fireball-flight + fireball-impact; flame-ring; fire-pillar; fire-tornado; meteor-strike
Guardian | shield-bash | shield-bubble | shield-bash; block-guard; barrier-block; shield-bubble; energy-shield
Knight | sword-combo | greatsword-sweep | quickdraw-slash; parry; greatsword-sweep; sword-combo; wind-slash-wave + crit-hit
Lancer | spear-thrust | wind-slash-wave | spear-thrust; rapier-flurry; wind-slash-wave; spear-thrust em sequência; wind-blade + shock-lines
Mage | arcane-bolt-flight + arcane-bolt-impact | arcane-rain | arcane-burst; chain-lightning; arcane-beam; arcane-rain; void-implosion
Necromancer | bone-spear-flight + bone-spear-impact | necro-summon-circle + grave-rise | bone-spike-erupt; grave-rise; soul-harvest; necro-summon-circle; dark-mist + shadow-tendrils
Paladin | quickdraw-slash | holy-sword-fall | holy-smite; halo-crown; holy-explosion; holy-sword-fall; divine-beam + holy-nova

## Cartas de campo — referência visual aprovada em 2026-12-19

Fonte visual: [Field Skills Lab](https://codex-game-studio.vercel.app/ashen-souls/field-skills/), revisão 7d4ab03. Aprovação explícita do desenvolvedor. Esta seção substitui todos os mapeamentos anteriores de cartas de campo. Catálogo atual: 70 cartas, 14 classes, cinco por classe nesta revisão; igualdade de quantidade não é requisito futuro. Valores mecânicos, custos, duração e regras de desbloqueio ainda experimentais; não autorizam migração do runtime. Preservar IDs, saves e Knight I–III existentes até gate específico.

### Regras de aplicação
- Efeitos de campo, não ataques básicos isolados. Priorizar vertical, radial, solo e suporte coletivo. Componentização visual não multiplica dano por sobreposição.
- Área em coordenadas de mundo, independente de zoom; porcentagem da arena jogável de referência. Geometria efetiva e correspondência com AOE Circle Loop ainda precisam de definição técnica.
- Manual: 27 cartas; selecionar região, confirmar ou cancelar sem consumo; preservar fluxo de arraste vigente até decisão de UX.
- **Posicionamento livre (decisão de design):** cartas manuais de área podem ser confirmadas em qualquer posição permitida da arena, inclusive em regiões vazias. Não exigir inimigo, aliado ou outro alvo presente no ponto de ativação. A elegibilidade define apenas quais entidades serão afetadas após a ativação. Restrições espaciais da arena continuam válidas. Uma confirmação válida consome carta e energia mesmo sem alvos atingidos; cancelamento ou clique fora da arena válida não consomem. Aleatório: 17; impactos automáticos em região, distribuição final a validar. Global: 25; todos os alvos elegíveis ou arena inteira. Prioritário: 1; Guardian's Oath.
- ATK = ataque da classe da carta na ativação; HP = máximo do alvo. Cura e escudos não ressuscitam. Buffs da mesma origem renovam duração, não acumulam. Chefes imunes à execução instantânea; sem status negativos individuais em comuns. Somente Necromancer invoca. ATK SPD e Skill CDR independentes.
- Custos experimentais I–V: 1/1/2/3/3. Duração indicada inclui janela visual quando instantâneo; separar duração mecânica na implementação.
- Combat Elixir: acid-splash primeiro, power-up-aura depois; transição visual experimental de 0,65 s. Hunter's Trap: seis armadilhas, demonstração temporizada não equivale a colisão real. Phalanx: dano imediato e buff de seis segundos, representação do buff ainda incompleta. Death's Dominion mantém invocação sem grave-rise.
- Feixes ancorados no chão; divine-beam nativo vertical, 0°; arcane-beam horizontal, +90°. Shadow Blades usa ângulos variáveis. PNGs originais intactos. Recolorações indicadas abaixo são transformações da prévia.
- Removidas Piercing Rain, Arrow Bombardment, Spearfall e Heaven's Spears; substituídas por Explosive Arrows, Hunter's Trap, Piercing Impact e Phalanx. Lance Storm preservada.

### Catálogo integral

#### Alchemist

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Acid Rain | Ácido em toda a região | acid-splash.png (0°) | 25% | Manual | 1 | 1 | Dano: 100% ATK, uma vez |
| 2 | Toxic Cloud | Nuvem de dano periódico | poison-cloud.png (0°) | 25% | Manual | 5 | 1 | Dano: 25% ATK/s, 5 pulsos |
| 3 | Combat Elixir | Poção se quebra no chão; em seguida fortalece todos os heróis | acid-splash.png (0°); power-up-aura.png (0°) | Heróis vivos | Global | 6 | 2 | ATK +15%; ATK SPD +10% |
| 4 | Chain Reaction | Explosões em sequência | cluster-bomb.png (0°) | 50% | Aleatório | 2 | 3 | Dano: 130% ATK total |
| 5 | Chemical Catastrophe | Reação química massiva | toxic-explosion.png (0°) | 75% | Aleatório | 2 | 3 | Dano: 160% ATK total |

#### Archer

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Arrow Rain | Chuva vertical de flechas | arrow-flight.png (Original horizontal · +90° · queda vertical); arrow-impact.png (0°) | 25% | Manual | 1 | 1 | Dano: 100% ATK total |
| 2 | Explosive Arrows | Flechas explosivas detonam ao atingir o chão | shrapnel-blast.png (0°) | 25% | Manual | 1 | 1 | Dano: 140% ATK total |
| 3 | Hunter's Trap | Armadilhas explosivas aguardam a aproximação de inimigos | rune-trap.png (0°); small-explosion.png (0°) | 50% | Manual | 10 | 2 | 6 armadilhas; dano: 100% ATK por detonação; cada armadilha detona uma vez ao contato |
| 4 | Endless Rain | Ondas verticais persistentes | arrow-flight.png (Original horizontal · +90° · queda vertical); arrow-impact.png (0°) | 50% | Aleatório | 4 | 3 | Dano: 40% ATK/s, 4 pulsos |
| 5 | Skyfall | Chuva global de flechas | arrow-flight.png (Original horizontal · +90° · queda vertical); arrow-impact.png (0°) | 100% | Global | 3 | 3 | Dano: 150% ATK total |

#### Assassin

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Shadow Blades | Cortes sombrios distribuídos em múltiplas orientações | dagger-slash.png (Cortes radiais · ângulos variáveis) | 25% | Manual | 1 | 1 | Dano: 110% ATK |
| 2 | Veil of Shadows | Proteção coletiva | cloak-shimmer.png (0°) | Heróis vivos | Global | 5 | 1 | Dano recebido −15% |
| 3 | Mass Execution | Explosões executam inimigos vulneráveis | shadow-burst.png (0°) | 50% | Manual | 1 | 2 | Executa comuns com HP ≤15%; demais: 60% ATK |
| 4 | Phantom Field | Erupções sombrias distribuídas | shadow-spikes.png (0°) | 75% | Aleatório | 2 | 3 | Dano: 130% ATK total |
| 5 | Death's Judgment | Julgamento global | shadow-explosion.png (0°) | 100% | Global | 2 | 3 | Executa comuns com HP ≤20%; demais: 100% ATK |

#### Barbarian

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Savage Impact | Impactos físicos circulares | ground-slam.png (0°) | 25% | Manual | 1 | 1 | Dano: 120% ATK |
| 2 | War Cry | Fortalece todos os heróis | berserk.png (0°); enrage-flare.png (0°) | Heróis vivos | Global | 6 | 1 | ATK +20% |
| 3 | Raging Pulse | Ondas de impacto radiais sucessivas | shockwave-ring.png (0°) | 25% | Manual | 4 | 2 | Dano: 40% ATK/s, 4 pulsos |
| 4 | Earthbreaker | Rupturas distribuídas pelo solo | ground-crack-warn.png (0°); rock-shatter.png (0°) | 50% | Aleatório | 1.5 | 3 | Dano: 150% ATK |
| 5 | Cataclysm | Terremoto global | ground-slam.png (0°); shockwave-ring.png (0°) | 100% | Global | 2 | 3 | Dano: 160% ATK |

#### Bard

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Song of Courage | Canção coletiva | buff-arrow.png (0°) | Heróis vivos | Global | 6 | 1 | ATK +15% |
| 2 | Quick Tempo | Acelera ataques básicos; rastros de velocidade | speed-lines.png (0°) | Heróis vivos | Global | 6 | 1 | ATK SPD +20% |
| 3 | Resonant Pulse | Ondas sonoras radiais | shockwave-ring.png (0°); sonic-boom.png (0°) | 50% | Manual | 1.5 | 2 | Dano: 100% ATK |
| 4 | Anthem of Valor | Fortalecimento coletivo | power-up-aura.png (0°) | Heróis vivos | Global | 8 | 3 | ATK +15%; dano recebido −15% |
| 5 | Symphony of War | Sinfonia coletiva | music-notes.png (0°) | Heróis vivos | Global | 8 | 3 | ATK +20%; ATK SPD +20%; Skill CDR +15% |

#### Cleric

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Prayer of Healing | Cura todos os heróis | heal-plus.png (0°) | Heróis vivos | Global | 1 | 1 | Cura imediata: 12% HP máximo |
| 2 | Divine Blessing | Cura e fortalece | blessed.png (0°) | Heróis vivos | Global | 6 | 1 | Cura imediata: 10% HP máximo; ATK +15% por 6 s |
| 3 | Sacred Ground | Cura aliados dentro da região | sanctuary.png (0°) | 50% | Manual | 6 | 2 | Cura: 3% HP máximo/s, 6 pulsos |
| 4 | Greater Restoration | Cura coletiva prioritária | holy-heal.png (0°) | Heróis vivos | Global | 1 | 3 | Cura: 20% HP máximo; mais ferido +15 pontos percentuais |
| 5 | Divine Grace | Cura e regeneração | angel-feathers.png (0°) | Heróis vivos | Global | 6 | 3 | Cura imediata: 20%; mais 3% HP máximo/s por 6 s |

#### Druid

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Thorn Field | Espinhos regionais | thorn-wall.png (0°) | 25% | Manual | 1 | 1 | Dano: 100% ATK |
| 2 | Nature's Embrace | Regeneração coletiva | bloom-heal.png (0°) | Heróis vivos | Global | 6 | 1 | Cura: 3% HP máximo/s, 6 pulsos |
| 3 | Wild Growth | Cura e dano regionais | sprout-burst.png (0°) | 50% | Manual | 5 | 2 | Dano: 20% ATK/s; cura: 2% HP máximo/s, 5 pulsos |
| 4 | Wrath of Nature | Espinhos em sequência | earth-spike.png (0°) | 75% | Aleatório | 2 | 3 | Dano: 140% ATK total |
| 5 | Ancient Awakening | Tempestade e regeneração | nature-cast.png (0°) | 100% | Global | 6 | 3 | Dano: 20% ATK/s; cura: 2% HP máximo/s, 6 pulsos |

#### Fire Mage

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Flame Burst | Explosões regionais | fire-nova.png (0°) | 25% | Manual | 1 | 1 | Dano: 120% ATK |
| 2 | Burning Ground | Solo incendiado | ground-flames.png (0°) | 25% | Manual | 5 | 1 | Dano: 30% ATK/s, 5 pulsos |
| 3 | Pillars of Fire | Pilares distribuídos | fire-pillar.png (0°) | 50% | Aleatório | 2 | 2 | Dano: 150% ATK total |
| 4 | Inferno | Tornados de fogo | fire-tornado.png (0°) | 75% | Aleatório | 5 | 3 | Dano: 35% ATK/s, 5 pulsos |
| 5 | Meteor Storm | Impactos escalonados | meteor-shadow.png (0°); meteor-strike.png (0°) | 75% | Aleatório | 3 | 3 | Dano: 200% ATK total |

#### Guardian

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Shared Guard | Defesa coletiva | frost-armor.png (0°) | Heróis vivos | Global | 6 | 1 | Dano recebido −20% |
| 2 | Bubble Shield | Escudos coletivos | bubble-shield.png (0°) | Heróis vivos | Global | 6 | 1 | Escudo: 20% HP máximo por herói |
| 3 | Tower Bastion | Protege torre e heróis | mana-shield.png (0°) | Heróis vivos + torre | Global | 7 | 2 | Escudo: 15% HP máximo por alvo |
| 4 | Guardian's Oath | Proteção prioritária | shield-bubble.png (0°) | Heróis vivos | Prioritário | 8 | 3 | Alvo: escudo 35% HP por 8 s; demais 15% por 4 s |
| 5 | Unbreakable Bastion | Proteção reforçada | energy-shield.png (0°) | Heróis vivos + torre | Global | 10 | 3 | Escudo: 30% HP máximo por alvo |

#### Knight

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Blade Circle | Círculos de lâminas | spin-slash.png (0°) | 25% | Manual | 1 | 1 | Dano: 110% ATK |
| 2 | Rallying Guard | Ofensiva e defesa | blessed.png (0°) | Heróis vivos | Global | 6 | 1 | ATK +10%; dano recebido −15% |
| 3 | Sword Storm | Espadas espectrais prateadas | holy-sword-fall.png (0°; recoloração experimental) | 50% | Aleatório | 2 | 2 | Dano: 130% ATK total |
| 4 | Royal Bladestorm | Círculos de lâminas distribuídos | spin-slash.png (0°); attack-glint.png (0°) | 75% | Aleatório | 2 | 3 | Dano: 140% ATK total |
| 5 | King's Judgment | Impactos de espadas globais | holy-sword-fall.png (0°; recoloração experimental); shockwave-ring.png (0°) | 100% | Global | 2 | 3 | Dano: 150% ATK total |

#### Lancer

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Spear Eruption | Lanças emergem do solo | bone-spike-erupt.png (0°; recoloração experimental) | 25% | Manual | 1 | 1 | Dano: 120% ATK |
| 2 | Spear Formation | Lanças em formação vertical | spear-thrust.png (Original horizontal · +90° · queda vertical) | 25% | Manual | 1.5 | 1 | Dano: 140% ATK total |
| 3 | Piercing Impact | Impactos perfurantes distribuídos pelo solo | crater-impact.png (0°) | 50% | Manual | 2 | 2 | Dano: 150% ATK total |
| 4 | Lance Storm | Ondas de lanças celestes | spear-thrust.png (Original horizontal · +90° · queda vertical) | 50% | Aleatório | 4 | 3 | Dano: 40% ATK/s, 4 pulsos |
| 5 | Phalanx | Ondas de pressão e fortalecimento coletivo | air-burst.png (0°) | 75% | Aleatório | 6 | 3 | Dano imediato: 150% ATK total; ATK de todos os heróis +15% por 6 s |

#### Mage

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Arcane Burst | Explosões arcanas | arcane-burst.png (0°) | 25% | Manual | 1 | 1 | Dano: 110% ATK |
| 2 | Thunder Field | Relâmpagos verticais | lightning-strike.png (0°); storm-field.png (0°) | 50% | Aleatório | 2 | 1 | Dano: 130% ATK total |
| 3 | Arcane Convergence | Runas e pilares arcanos | magic-circle.png (0°); arcane-burst.png (0°); arcane-beam.png (Original horizontal · +90° · coluna vertical) | 50% | Manual | 2 | 2 | Dano: 150% ATK total |
| 4 | Arcane Rain | Chuva arcana | arcane-rain.png (0°) | 75% | Aleatório | 4 | 3 | Dano: 40% ATK/s, 4 pulsos |
| 5 | Arcane Singularity | Implosões distribuídas | void-implosion.png (0°) | 75% | Manual | 2 | 3 | Dano: 180% ATK total |

#### Necromancer

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Bone Field | Espinhos de ossos | bone-spike-erupt.png (0°) | 25% | Manual | 1 | 1 | Dano: 110% ATK |
| 2 | Raise Dead | Invocação regional | grave-rise.png (0°) | 50% | Manual | 12 | 1 | Invoca 3 esqueletos por 12 s |
| 3 | Soul Harvest | Dano e cura coletiva | soul-harvest.png (0°) | 50% | Manual | 2 | 2 | Dano: 100% ATK; cura 1% HP máximo por inimigo atingido, máximo 15% por herói |
| 4 | Army of the Dead | Invocação em setores | necro-summon-circle.png (0°) | 100% | Global | 15 | 3 | Invoca 6 esqueletos por 15 s |
| 5 | Death's Dominion | Dano e invocação | dark-mist.png (0°); shadow-tendrils.png (0°) | 75% | Aleatório | 8 | 3 | Dano: 20% ATK/s por 8 s; invoca 4 esqueletos por 8 s |

#### Paladin

| Grau | Carta | Descrição | VFX e transformação | Área / alvo | Ativação | Duração (s) | Energia | Efeito experimental |
|---|---|---|---|---|---|---:|---:|---|
| 1 | Sacred Strike | Golpes sagrados | holy-smite.png (0°) | 25% | Manual | 1 | 1 | Dano: 110% ATK |
| 2 | Divine Protection | Proteção coletiva | halo-crown.png (0°) | Heróis vivos | Global | 6 | 1 | Dano recebido −20% |
| 3 | Sacred Explosion | Explosões sagradas | holy-explosion.png (0°) | 50% | Manual | 1.5 | 2 | Dano: 140% ATK |
| 4 | Divine Judgment | Espadas celestiais | holy-sword-fall.png (0°) | 75% | Aleatório | 2 | 3 | Dano: 160% ATK total |
| 5 | Heaven's Wrath | Colunas de luz e expansão sagrada | divine-beam.png (Original vertical · 0° · coluna descendente); holy-nova.png (0°) | 100% | Global | 6 | 3 | Dano imediato: 140% ATK; dano recebido −15% por 6 s |

## Gate de implementação
Aprovação visual não comprova funcionamento Godot. Antes de implementar: definir mapeamento de IDs e desbloqueios sem migração antecipada, geometria e pulsos, efeitos híbridos, limites de invocações e armadilhas, textos EN/PT-BR, custos e balanceamento. Resolver dano em lotes, separar VFX de colisão, preservar E11/E08.1, testar perfil isolado e desempenho em gate próprio. Não avançar automaticamente.


## Plano de implementação das cartas de campo
Consultar [card-implementation-plan.md](card-implementation-plan.md) para CARDS-01 (Collections), CARDS-02 (mecânicas/VFX), CARDS-03 (Hero Lab) e CARDS-04 (gameplay). Status inicial: planejadas; próxima etapa CARDS-01. Validação manual pelo desenvolvedor.
