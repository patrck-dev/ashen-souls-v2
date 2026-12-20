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

## Padrão obrigatório de demonstrações visuais
Primeira pose estática de boss e heróis reais, vista superior esquemática, barras de HP reativas, telegraph coerente com impacto, etapas e tempos explícitos, VFX animados, controles individuais de pausa/reinício. Deslocamento apenas quando exigido pela mecânica. Separar aprovação de asset de validação de roteiro e runtime.

### Roteiro Varkhan
- Crimson Cleave: seleção/orientação, telegraph 1,5 s, corte Scythe Reap carmesim (recoloração de preview), dano único 2 em 100 × 80 px, hit flash, recovery 0,75 s, cooldown 9 s (baseline).
- Executioner's Instinct: menor HP percentual, Target Mark, alvo fixo, perseguição e básicos, encerra se alvo morrer; duração 6 s e cooldown 18 s propostos, sem bônus de dano/velocidade.
- Blood Fury: cruza 50% HP uma vez, Blood Nova sem dano, pulsação vermelha discreta, +25% ATK SPD básico por 10 s propostos, Skill CDR inalterado, encerra efeito e restaura atributos.
Tempos e HP da demonstração são ilustrativos; validação visual pendente. Nenhuma alteração de runtime.

## Ghorvak — seleção visual aprovada 2026-12-20
- Ravenous Charge: Dash Dust durante a investida + Ground Slam visual na finalização, sem dano adicional. Telegraph 1,8 s, trajeto 120 × 40 px, velocidade 160 px/s, dano único 2, recovery 0,75 s, cooldown 10 s (baseline).
- Bone Gate: Portal Summon → Portal Idle → Grave Rise a cada invocação. Proposta: conjuração 1,5 s, portal 6 s, um esqueleto a cada 2 s, três por portal, máximo dois portais por confronto, cooldown 20 s. Sem dano do portal. Reforços permanecem ativos e utilizam Lightweight Enemy System.
- Laboratório visual reutiliza estrutura de Varkhan; parâmetros, escala e reprodução sujeitos a validação. Sem alteração de runtime.

## Morghast — seleção visual aprovada 2026-12-20
- Profane Roots: Ash Drift + Vine Snare. Baseline: dois círculos de raio 36 px; dano 2; aviso 2 s; recovery 0,75 s; cooldown 10 s. Sem imobilização.
- Corrupted Ground: Ash Drift + Quicksand recolorida verde-oliva no preview. Proposta: raio 48 px; aviso 1,5 s; duração 6 s; dano 1 por segundo; cooldown 16 s; uma área; sem veneno residual.
- Rooted Form: Vine Snare + Petrified. Proposta: uma ativação; redução de dano 35%; duração 8 s; movimento zero; básicos e especiais mantidos.
- Laboratório segue padrão Varkhan/Ghorvak; HP ilustrativo, parâmetros novos pendentes de balanceamento e reprodução pendente de validação visual. Sem alteração de runtime.

## Zyrax — seleção visual aprovada 2026-12-20
- Abyssal Sting: spear-thrust.png. Timing ilustrativo: aviso 1,5 s; recovery 0,75 s. Perfuração frontal sem deslocamento; dano e dimensões a calibrar.
- Venom Pool: ash-drift.png + acid-splash.png + poison-cloud.png. Proposta: raio 40 px; aviso 1,5 s; duração 8 s; dano 1/s; cooldown 14 s; uma poça; sem dano residual.
- Toxic Aura: poisoned.png. Proposta: aviso 1 s; duração 5 s; raio 48 px; dano 1/s; cooldown 20 s; sem debuff residual.
- Burrow: dig-dirt-clods.png + ash-drift.png. Proposta: preparação 0,75 s; subterrâneo 1,5 s; aviso de destino 1 s dentro desse intervalo; recovery 0,75 s; cooldown 22 s. Não ativa durante Toxic Aura.
Spear Thrust recolorida verde tóxico apenas no preview; Toxic Aura com indicador circular. Laboratório segue padrão anterior. Parâmetros novos sujeitos a balanceamento; reprodução pendente de validação visual. Sem alteração de runtime.

## Dolmorr — seleção visual aprovada 2026-12-20
- Funeral Bell: sonic-boom. Baseline: raio 90 px; dano 2,5; aviso 2 s; recovery 0,75 s; cooldown 10 s. Sem stun ou knockback. Sonic Boom recolorida em dourado.
- Final Toll: ash-drift + holy-explosion. Baseline: até três círculos de raio 36 px; dano 3; aviso 2,2 s; recovery 0,75 s; cooldown 14 s. Um hit por alvo por cast.
- Iron Sanctuary: crystal-glow. Proposta: uma ativação a 50% HP; barreira de 10% HP máximo; duração máxima 8 s; absorção integral até esgotar; excedente passa ao HP; movimento e básicos mantidos. Quebra aos 5 s apenas ilustrativa. Crystal Glow e barreira translúcida dourada com barra própria.
- Death Resonance: shield-shatter + holy-explosion. Proposta: gatilho ao destruir ou expirar Iron Sanctuary; raio 80 px; aviso 2 s; dano 3; recovery 1 s; uma ativação; prioridade sobre especiais recorrentes; sem escala com dano absorvido.
Laboratório com quatro cenas independentes, barra de barreira própria e transição documentada para Death Resonance. Recoloração apenas no preview; parâmetros novos sujeitos a balanceamento; reprodução pendente de validação visual. Sem alteração de runtime.

## Nethrion — seleção visual aprovada 2026-12-20
- Soul Chains: ash-drift + spectral-chains. Baseline: raio 55 px; dano 2,5; aviso 1,8 s; recovery 0,75 s; cooldown 10 s. Sem imobilização.
- Prison of the Damned: portal-summon + portal-idle + grave-rise. Proposta de evolução do baseline: aviso 1,5 s; portal 4 s; dois reforços a cada 2 s (um por intervalo); cooldown 20 s; máximo dois portais e quatro reforços por encontro. Sem dano; reforços permanecem. Recoloração espectral no preview.
- Soul Attraction: gravity-well + spectral-chains. Proposta: raio 120 px; aviso 1,5 s; deslocamento máximo 48 px em 0,4 s; cooldown 18 s; sem dano; escudos excluem alvos; destinos válidos, sem atravessar torre; recovery 0,5 s. Não encadear Soul Chains imediatamente após atração.
- Soul Protection: soul-drain. Proposta: passiva condicional; 10% de redução por reforço próprio vivo, máximo 40%; sem cooldown. Baixas ilustrativas; sem cura ou barreira. Pulsação espectral enquanto houver reforços.
Prison of the Damned: baseline histórico de aviso 2 s e cooldown 16 s permanece registrado; novos tempos são proposta. Reforços usam Lightweight Enemy System; validar aquisição autônoma de alvos. Laboratório ilustrativo, recoloração apenas no preview, reprodução pendente de validação visual. Sem alteração de runtime.

## Aureth — seleção visual aprovada 2026-12-20
- Fallen Judgment: holy-sword-fall. Baseline: 150 × 90 px; dano 3,5; aviso 2 s; recovery 0,75 s; cooldown 11 s. Espada vertical no centro da área.
- Sacred Rupture: ash-drift + holy-smite. Baseline: até três círculos de raio 36 px; dano 2 por explosão; aviso 2,2 s; intervalo 1,5 s; recovery 0,75 s; cooldown 16 s.
- Broken Halo: aoe-ring-donut + holy-nova. Baseline: raios 40 e 112 px; dano 3; aviso 2 s; recovery 0,75 s; cooldown 13 s. Holy Nova recortada ao anel no preview.
- Divine Translocation: blink-out + teleport-in. Proposta: preparação 0,75 s; transição 0,5 s; recovery 0,75 s; cooldown 20 s; sem dano; não sobrepor especiais nem ocupar torre ou heróis.
- Divine Stance: phoenix-burst + purify. Proposta: posturas de 12 s, transição 1 s, sem acúmulo. Wrath: ATK +30%, ATK SPD +20%, dano recebido +15%. Sanctuary: ATK normal, ATK SPD −20%, dano recebido −35%. Skill CDR inalterado.
Serializar ataques especiais; preservar básicos e posturas independentes. Holy Nova recortada ao anel apenas na demonstração, PNG original preservado. Laboratório ilustrativo, reprodução pendente de validação visual. Sem alteração de runtime.

## Thal’Zerath — seleção visual aprovada 2026-12-20
- Profane Flames: ash-drift + ground-flames. Baseline: até 2 círculos de raio 44 px; aviso 2 s; duração 6 s; dano 1,25 por pulso a cada 1 s, sem hit inicial; deduplicar por pulso; recovery 0,75 s após criação; cooldown 16 s. Ground Flames violeta no preview.
- Inquisition: lock-on-reticle + shadow-explosion. Baseline: raio 32 px; aviso 2,2 s; dano 4; recovery 0,75 s; cooldown 11 s. Outros heróis não recebem dano.
- Forbidden Ritual: hex-sigil + void-rift. Baseline: até 3 marcadores válidos em anel 48–110 px; aviso 2,5 s; recovery 0,75 s; cooldown 20 s; até 6 reforços em duas resoluções; sem dano de impacto.
- Profane Silence: hex-sigil + silenced. Proposta: raio 64 px; aviso 2 s; duração 5 s; recovery 0,75 s; cooldown 22 s; sem dano; básicos, movimento, buffs existentes e contagem de cooldown preservados. Não encadear imediatamente com Inquisition.
- Dark Blessing: dark-mist + doom-mark. Proposta: até 8 comuns; ATK +25%, velocidade +15%, HP inalterado; duração 10 s; cooldown 24 s; sem acúmulo, sem bosses, sem prioridade obrigatória. Modificadores simples no Lightweight Enemy System. Dark Mist fullscreen na ativação; Doom Mark persistente.
Laboratório ilustrativo: Dark Blessing usa 1 s de manifestação visual antes dos 10 s ativos; esse tempo é proposta de apresentação. Recoloração apenas no preview. Reprodução pendente de validação visual. Sem alteração de runtime.

## Demon Lord — seleção visual aprovada 2026-12-20
- Abyssal Meteor: ash-drift + meteor-strike. Baseline: raio 128 px; dano 3,5; aviso 1,5 s; recovery 0,75 s; cooldown 10 s. Não seleciona herói; sem dano residual.
- Abyssal Burst: lava-burst. Baseline: raio 112 px; dano 3; aviso 1,5 s; recovery 0,75 s; cooldown 12 s.
- Abyssal Dominion: burning-aura. Proposta: fases II–III; raio 72 px; aviso 1,5 s; duração 8 s; dano 1 por segundo; cooldown 20 s; sem queimadura residual.
- Hellgate: void-rift + portal-idle. Proposta: fases II–III; aviso 2 s; portal 6 s; três ondas de dois reforços a cada 2 s; cooldown 26 s; máximo dois portais e 12 reforços por confronto; sem reset entre fases. Reforços ilustrativos; classe infernal a definir. Recoloração infernal no preview; esqueletos apenas placeholders de reforços.
- Infernal Attraction: void-implosion. Proposta: fase III; raio 160 px; aviso 1,5 s; deslocamento máximo 64 px em 0,5 s; cooldown 18 s; sem dano; excluir protegidos por escudo; destinos válidos; recovery 0,5 s e mais 1 s antes de eventual Burst.
- Demonic Ascension: boss-roar-wave + enrage-flare. Fases aprovadas a 60% e 25% HP; sem cura, invulnerabilidade, dano de transição ou reset de cooldown. Fase II libera Dominion e Hellgate; fase III libera Attraction e fúria proposta: ATK +20%, ATK SPD +25%, MOV SPD +15%, Skill CDR normal. Tempos e perda de HP ilustrativos.
Escala de referência 3× preservada; especiais serializados; limites de invocação compartilhados entre fases. Laboratório ilustrativo, sem alteração de runtime. Curadoria visual dos nove bosses concluída; validação visual do último laboratório e revisão consolidada pendentes.
