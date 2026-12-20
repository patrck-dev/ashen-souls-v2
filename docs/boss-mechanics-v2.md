# Boss mechanics V2 — direção aprovada 2026-12-20

Referência visual: https://codex-game-studio.vercel.app/ashen-souls/boss-encyclopedia.html

## Varkhan
- **Crimson Cleave** — Corte frontal orientado ao alvo; alinhar a lâmina à direção real do golpe. VFX candidatos: scythe-reap.
- **Executioner's Instinct** — Prioriza temporariamente o herói com menor HP percentual; desempate estável. VFX candidatos: target-mark.
- **Blood Fury** — Ao atingir 50% HP, uma vez por encontro, propõe-se +25% ATK SPD básico temporário; duração a calibrar. VFX candidatos: blood-nova.

## Ghorvak
- **Ravenous Charge** — Investida com dano único por alvo no trajeto; respeitar torre e bordas. VFX candidatos: dash-dust, ground-slam.
- **Bone Gate** — Substitui o salto predatório. Portal fixo invoca até 3 esqueletos em 6 s; proposta de cooldown 20 s e máximo 2 portais por encontro. Sem buff vinculado; sem fila de spawn. VFX candidatos: portal-summon, portal-idle, grave-rise.

## Morghast
- **Profane Roots** — Raízes em posições fixadas no aviso; sem imobilização no baseline. VFX candidatos: vine-snare.
- **Corrupted Ground** — Área fixa de dano periódico; duração e pulsos a calibrar. VFX candidatos: quicksand.
- **Rooted Form** — Boss imóvel com redução de dano proposta de 35%; duração a calibrar. VFX candidatos: petrified.

## Zyrax
- **Abyssal Sting** — Perfuração frontal sem deslocamento. VFX candidatos: spear-thrust.
- **Venom Pool** — Área fixa com pulsos de dano, sem veneno vinculado ao herói. VFX candidatos: acid-splash, poison-cloud.
- **Toxic Aura** — Área móvel centrada no boss; dano periódico a heróis próximos, sem acumular pulsos duplicados. VFX candidatos: poisoned.
- **Burrow** — Desaparece brevemente e emerge em posição válida próxima de outro herói; sem dano durante trânsito; duração e elegibilidade a validar. VFX candidatos: dig-dirt-clods, dust-puff.

## Dolmorr
- **Funeral Bell** — Onda circular centrada no boss. VFX candidatos: sonic-boom.
- **Final Toll** — Explosões simultâneas em regiões marcadas. VFX candidatos: holy-explosion.
- **Iron Sanctuary** — Barreira destrutível com HP próprio, sem imunidade total; capacidade e duração a calibrar. VFX candidatos: crystal-glow.
- **Death Resonance** — Onda de dano fixo anunciado ao terminar a barreira; não escala com dano absorvido. VFX candidatos: shield-shatter.

## Nethrion
- **Soul Chains** — Área fixa centrada na maior concentração de heróis. VFX candidatos: spectral-chains.
- **Prison of the Damned** — Portal de mortos-vivos; baseline de até 4 reforços acumulados em duas resoluções. VFX candidatos: portal-summon, portal-idle.
- **Soul Attraction** — Atrai até três heróis sem escudo; deslocamento curto, destino válido, sem atravessar torre; preservar recovery de movimento. VFX candidatos: gravity-well, spectral-chains.
- **Soul Protection** — Redução de dano vinculada a reforços próprios vivos, proposta de limite 40%; termina quando morrem. VFX candidatos: soul-drain.

## Aureth
- **Fallen Judgment** — Ataque frontal; sprite vertical candidata exige ajuste de orientação ou substituição antes de aprovação. VFX candidatos: holy-sword-fall.
- **Sacred Rupture** — Explosões sucessivas em centros fixos; indicar ordem. VFX candidatos: holy-smite.
- **Broken Halo** — Dano anelar; centro e exterior seguros; VFX não pode sugerir dano no centro. VFX candidatos: holy-nova.
- **Divine Translocation** — Teleporte para posição válida da arena; sem dano implícito. VFX candidatos: blink-out, teleport-in.
- **Divine Stance** — Alterna Wrath (+30% ATK, +20% ATK SPD, +15% dano recebido) e Sanctuary (-35% dano recebido, -20% ATK SPD); valores candidatos. VFX candidatos: phoenix-burst, purify.

## Thal’Zerath
- **Profane Flames** — Áreas fixas de fogo; deduplicar dano por pulso. VFX candidatos: ground-flames.
- **Inquisition** — Marca herói de maior ATK efetivo; impacto apenas no alvo elegível dentro da área fixada. VFX candidatos: lock-on-reticle, shadow-explosion.
- **Forbidden Ritual** — Fenda demoníaca; baseline até 6 reforços acumulados em duas resoluções. VFX candidatos: hex-sigil, void-rift.
- **Profane Silence** — Silencia habilidades especiais de heróis em área, preservando ataques básicos; duração pendente. VFX candidatos: silenced, debuff-arrow.
- **Dark Blessing** — Fortalece grupo limitado de inimigos com atributos simples; marca visível, sem prioridade automática obrigatória. VFX candidatos: doom-mark, dark-mist.

## Demon Lord
- **Abyssal Meteor** — Meteoro em posição aleatória válida, inclusive vazia. VFX candidatos: ash-drift, meteor-strike.
- **Abyssal Burst** — Explosão circular centrada no boss. VFX candidatos: lava-burst.
- **Abyssal Dominion** — Aura móvel de dano periódico; parâmetros pendentes. VFX candidatos: burning-aura.
- **Hellgate** — Ondas finitas de reforços infernais; limites pendentes. VFX candidatos: void-rift.
- **Infernal Attraction** — Atrai heróis antes de Abyssal Burst; distância e elegibilidade pendentes. VFX candidatos: void-implosion.
- **Demonic Ascension** — Direção V2 aprovada: fases a 60% e 25% HP, sem cura ou reset; aura e portais na segunda, fúria e atração na terceira. Parâmetros pendentes. VFX candidatos: boss-roar-wave, enrage-flare.

## Curadoria pendente
Air Explosion (Pimen), Gilded Blink, Abyssal Rift e portal espectral dos pacotes externos: inspeção visual e licença pendentes. Não publicar arquivos externos sem autorização. Dark Mist somente fullscreen; Doom Mark para inimigos fortalecidos; Toxic Explosion reservada ao Alquimista. Preservar E11/E08.1. Aprovação de direção não equivale a balanceamento, implementação ou teste. Demon Lord substitui direção histórica de fase única; parâmetros ainda pendentes. Validar um boss por vez, começando por Varkhan.

## Varkhan — seleção visual aprovada 2026-12-20
- Crimson Cleave: Scythe Reap.
- Executioner's Instinct: Target Mark.
- Blood Fury: Blood Nova na ativação + pulsação vermelha no boss durante o estado.
- Demonstração animada na Boss Encyclopedia; timing, geometria, escala e reprodução ainda sujeitos a validação visual. Nenhuma alteração de runtime.
