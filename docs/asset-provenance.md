# Proveniência dos recursos da V2-00

## Apresentação de cartas retomada na V2-04

| Caminho comum na V1 e na V2 | Uso |
| --- | --- |
| `assets/runtime/cards/card_front.png` | Frente original na seleção e na mão |
| `assets/runtime/cards/card_back.png` | Verso original durante a entrada e a virada |
| `assets/runtime/cards/cards-illustrations.png` | Atlas original para as cartas de efeito; cartas contextuais usam o retrato da classe |
| `assets/runtime/ui/fonts/Cinzel.ttf` e `Alegreya.ttf` | Tipografia original com licenças OFL copiadas junto dos recursos |

Os arquivos foram copiados da V1 sem transformação. A apresentação recupera o perfil `SoulCardStyle`, o shader de pixel art e o efeito Ashen Burn. Os textos e custos vêm das definições de carta da V2.

## Migração inicial

Origem comum: V1 local, revisão `38e7657`. Para cada linha, o caminho na origem V1 e o caminho no destino V2 são idênticos. A V2-00 copiou os PNGs byte a byte, com os metadados de importação dos derivados disponíveis na origem. Os derivados são lidos exclusivamente da V2. Os originais copiados em `assets/source/` ficam sob `.gdignore`. A pasta de cenário da V1 não fornece PNG de terreno. A cena de verificação usa chão nativo simples.

Os recursos das classes dependem de `data/heroes/` para pivôs, quadros, ações e VFX. Inimigos dependem de `data/enemies/species_catalog.tres` e do perfil Lightweight. Torre e chefe preservam suas folhas e quadros. As imagens de conteúdo futuro não carregam efeitos, catálogo ou regras legadas.

| Caminho V1 e V2 | Uso na V2 |
| --- | --- |
| `assets/runtime/bosses/demon-lord/demonlord_attack_01.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_attack_02.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_attack_03.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_attack_04.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_death_01.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_death_02.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_death_03.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_death_04.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_idle_01.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_idle_02.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_idle_03.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/demon-lord/demonlord_idle_04.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/bosses/varkhan.png` | Representação visual do chefe para V2-11 |
| `assets/runtime/enemies/goblin_archer.png` | Espécie Lightweight da amostra |
| `assets/runtime/enemies/goblin_warrior.png` | Espécie Lightweight da amostra |
| `assets/runtime/enemies/skeleton_warrior.png` | Espécie Lightweight da amostra |
| `assets/runtime/heroes/alchemist-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/alchemist.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/archer-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/archer.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/assassin-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/assassin.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/barbarian-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/barbarian.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/bard-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/bard.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/cleric-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/cleric.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/druid-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/druid.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/firemage-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/firemage.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/guardian-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/guardian.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/knight-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/knight.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/lancer-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/lancer.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/mage-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/mage.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/necro_skeleton-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/necro_skeleton.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/necromancer-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/necromancer.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/paladin-attack.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/heroes/paladin.png` | Atlas de classe, retrato ou invocação |
| `assets/runtime/relics/arcane/ancient-grimoire.png` | Ícone de amostra para V2-11 |
| `assets/runtime/tower/tower_destroyed.png` | Torre da amostra e variante destruída para V2-01 |
| `assets/runtime/tower/tower_1.png` | Torre da amostra, com a escala e o offset da arena vigente da V1 |
| `assets/runtime/tower/tower_idle.png` | Folha histórica disponível para avaliar na V2-01 |
| `assets/runtime/ui/cinematic/hero-skills/arcane-bolt.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/corrosive-flask.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/divine-blessing.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/divine-judgment.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/fireball.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/natures-grasp.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/piercing-lance.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/precise-shot.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/raise-the-dead.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/shield-bash.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/sword-slash.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/twin-strike.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/war-anthem.png` | Ícone de habilidade de classe |
| `assets/runtime/ui/cinematic/hero-skills/whirlwind.png` | Ícone de habilidade de classe |
| `assets/runtime/vfx/alchemist/acid-splash.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/alchemist/flask-attack.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/alchemist/flask-skill.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/alchemist/poison-cloud.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/archer/arrow-rain.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/archer/arrow.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/assassin/dagger-slash.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/assassin/quickdraw-slash.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/bard/buff-arrow.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/bard/emp-pulse.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/bard/shock-cone.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/cleric/buff-arrow.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/cleric/heal-plus.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/cleric/holy-cast.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/cleric/sanctuary.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/druid/thorn-wall.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/druid/vine-snare.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/firemage/fire-nova.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/firemage/fireball-flight.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/firemage/fireball-impact-2.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/guardian/energy-shield.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/guardian/ground-slam.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/knight/sonic-boom.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/lancer/rapier-flurry.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/mage/arcane-bolt-flight.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/mage/arcane-bolt-impact.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/necromancer/magic-hit.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/necromancer/necro-summon-circle.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/paladin/shield-bubble.png` | Efeito ou projétil associado a ação de classe |
| `assets/runtime/vfx/paladin/thunderclap.png` | Efeito ou projétil associado a ação de classe |
| `assets/source/enemies/goblin.png` | Original preservado, excluído da importação |
| `assets/source/enemies/skeleton.png` | Original preservado, excluído da importação |
| `assets/source/heroes/archer/archer.png` | Original preservado, excluído da importação |
| `assets/source/heroes/knight/knight.png` | Original preservado, excluído da importação |
| `assets/source/heroes/mage/mage.png` | Original preservado, excluído da importação |
| `assets/source/tower/tower_0.png` | Original preservado, excluído da importação |
| `assets/source/tower/tower_1.png` | Original preservado, excluído da importação |
