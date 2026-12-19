# VFX 2.0 — Mapeamento de habilidades por classe

Status: proposta de design, não implementada nem aprovada individualmente. Fonte: https://codex-game-studio.vercel.app/ashen-souls/vfx-2.0/ . Inventário HTML revisado; animações não validadas visualmente.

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

## Cartas de campo — proposta revisada
Ativação manual; ofensivas abrangem aproximadamente 25%, 50%, 75% ou 100% da arena jogável de referência; suporte coletivo, podendo priorizar um aliado sem excluir os demais. Geometria em coordenadas de mundo, independente de zoom. Dano periódico por área, sem status negativos individuais em inimigos comuns. Chefes imunes à execução instantânea. Somente Necromancer invoca unidades. Valores, custos, durações e nomes pendentes; preservar IDs e Knight I–III até autorização. Nenhuma alteração de runtime. Cada linha corresponde aos graus I a V; nomes de VFX omitem .png.

### Alchemist
- Acid Rain — ácido em 25% da arena; acid-splash.
- Toxic Cloud — dano periódico regional; poison-cloud.
- Combat Elixir — ataque e velocidade de ataque de todos os heróis; alchemy-bubbles + power-up-aura.
- Chain Reaction — explosões em 50%; cluster-bomb.
- Chemical Catastrophe — explosão em 75%; toxic-explosion.
### Archer
- Arrow Volley — flechas em 25%.
- Piercing Barrage — faixa ampla perfurante.
- Crossfire — flechas opostas em 50%.
- Endless Volley — ondas sucessivas em região ampla.
- Skyfall — chuva de flechas global.
VFX: arrow-flight + arrow-impact; wind-blade opcional. Composição visual, não centenas de entidades de combate.
### Assassin
- Shadow Blades — cortes em 25%; shadow-claw.
- Veil of Shadows — redução de dano recebido por todos; cloak-shimmer.
- Mass Execution — execução de comuns com pouca vida em 50%; quickdraw-slash + blood-slash.
- Phantom Assault — cortes em 75%; shadow-step + dagger-slash.
- Death's Judgment — execução global de comuns vulneráveis, dano aos demais; shadow-explosion.
### Barbarian
- Savage Cleave — cortes em 25%; axe-smear.
- War Cry — ataque coletivo; berserk + enrage-flare.
- Whirlwind — dano repetido regional; spin-slash.
- Earthbreaker — dano em 50%; fissure.
- Cataclysm — dano físico global; ground-slam + shockwave-ring.
### Bard
- Song of Courage — ataque coletivo; music-notes.
- Quick Tempo — velocidade de ataque coletiva; haste.
- Resonant Wave — dano em 50%; sonic-boom.
- Anthem of Valor — ataque e redução de dano coletivos; power-up-aura.
- Symphony of War — ataque, velocidade de ataque e Skill CDR coletivos; music-notes + buff-arrow.
### Cleric
- Prayer of Healing — cura coletiva; heal-plus.
- Divine Blessing — cura e ataque coletivos; blessed.
- Sacred Ground — cura periódica em 50%; sanctuary.
- Greater Restoration — cura coletiva, adicional ao mais ferido; holy-heal.
- Divine Grace — cura forte e regeneração coletiva; angel-feathers + regen-aura.
### Druid
- Thorn Field — dano em 25%; thorn-wall.
- Nature's Embrace — regeneração coletiva; bloom-heal.
- Wild Growth — cura aliados e dano inimigos em 50%; sprout-burst.
- Wrath of Nature — espinhos em 75%; earth-spike.
- Ancient Awakening — dano periódico global e regeneração coletiva; leaf-storm + nature-cast.
### Fire Mage
- Flame Burst — explosões em 25%; fire-nova.
- Burning Ground — dano periódico em 25%; ground-flames.
- Pillars of Fire — pilares em 50%; fire-pillar.
- Inferno — tornados em 75%; fire-tornado.
- Meteor Storm — meteoros em 75%; meteor-strike + meteor-shadow.
### Guardian
- Shared Guard — redução de dano coletiva; block-guard.
- Bubble Shield — escudo coletivo; bubble-shield.
- Tower Bastion — escudo da torre e heróis; barrier-block.
- Guardian's Oath — escudo forte no aliado escolhido e menor nos demais; shield-bubble.
- Unbreakable Bastion — escudo reforçado coletivo e torre; energy-shield.
### Knight
- Blade Wave — cortes em 25%; greatsword-sweep.
- Rallying Guard — ataque e resistência coletivos; block-guard + buff-arrow.
- Sword Storm — cortes em 50%; sword-combo.
- Royal Offensive — ondas em 75%; wind-slash-wave.
- King's Judgment — cortes globais; quickdraw-slash + shockwave-ring.
### Lancer
- Spear Line — faixa de 25%; spear-thrust.
- Piercing Formation — faixas paralelas em 25%; spear-thrust + rapier-flurry.
- Crossed Lances — corredores cruzados em 50%; wind-slash-wave.
- Lance Barrage — estocadas sucessivas em 50%; spear-thrust.
- Heaven's Spears — lanças em 75%; wind-blade + shock-lines.
### Mage
- Arcane Burst — explosões em 25%; arcane-burst.
- Chain Lightning — relâmpagos em região de 50%; chain-lightning.
- Arcane Convergence — feixes em 50%; arcane-beam.
- Arcane Rain — chuva arcana em 75%; arcane-rain.
- Arcane Singularity — implosões em 75%; void-implosion.
### Necromancer
- Bone Field — ossos em 25%; bone-spike-erupt.
- Raise Dead — invoca esqueletos em múltiplos pontos de uma região ampla; grave-rise.
- Soul Harvest — dano em 50%, cura coletiva limitada por acertos; soul-harvest.
- Army of the Dead — invoca esqueletos em vários setores; necro-summon-circle.
- Death's Dominion — dano periódico em 75% e invocações limitadas; dark-mist + shadow-tendrils + grave-rise.
### Paladin
- Sacred Strike — dano sagrado em 25%; holy-smite.
- Divine Protection — redução de dano coletiva; halo-crown.
- Sacred Explosion — dano em 50%; holy-explosion.
- Divine Judgment — espadas celestes em 75%; holy-sword-fall.
- Heaven's Wrath — dano global e proteção coletiva; divine-beam + holy-nova.

## Validação
Separar visual e resolver de dano; evitar entidade por projétil decorativo, limitar invocações, pooling, sobreposição e transparência. Buffs de ataque básico e Skill CDR independentes. Escudos e cura não ressuscitam. Cobertura medida pela união de áreas efetivas, não pelo tamanho da textura. Arte da carta derivada do frame original, texto localizado separado. Revisar classe a classe antes de implementar.
