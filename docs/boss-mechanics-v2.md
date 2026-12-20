# Boss mechanics V2 — direção aprovada 2026-12-20

Referência visual: https://codex-game-studio.vercel.app/ashen-souls/boss-encyclopedia.html

## Fonte vigente

As seções de seleção visual aprovadas abaixo substituem integralmente as listas iniciais de VFX candidatos. Parâmetros marcados como proposta não são balanceamento aprovado. Histórico anterior preservado no Git.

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
- Rooted Form: Vine Snare + Petrified. Proposta: uma ativação ao cruzar 50% HP; redução de dano 35%; duração 8 s; movimento zero; básicos e especiais mantidos.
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
- Prison of the Damned: portal-summon + portal-idle + grave-rise. Proposta de evolução do baseline: aviso 1,5 s; portal 4 s; dois reforços no total, um a cada 2 s; cooldown 20 s; máximo dois portais e quatro reforços por encontro. Sem dano; reforços permanecem. Recoloração espectral no preview.
- Soul Attraction: gravity-well + spectral-chains. Proposta: raio 120 px; aviso 1,5 s; deslocamento máximo 48 px em 0,4 s; cooldown 18 s; sem dano; escudos excluem alvos; destinos válidos, sem atravessar torre; recovery 0,5 s. Não encadear Soul Chains imediatamente após atração.
- Soul Protection: soul-drain. Proposta: passiva condicional; 10% de redução por reforço próprio vivo, máximo 40%; sem cooldown. Baixas ilustrativas; sem cura ou barreira. Pulsação espectral enquanto houver reforços.
Prison of the Damned: baseline histórico de aviso 2 s e cooldown 16 s permanece registrado; novos tempos são proposta. Reforços usam Lightweight Enemy System; validar aquisição autônoma de alvos. Laboratório ilustrativo, recoloração apenas no preview, reprodução pendente de validação visual. Sem alteração de runtime.

## Aureth — seleção visual aprovada 2026-12-20
- Fallen Judgment: holy-sword-fall. Baseline: 150 × 90 px; dano 3,5; aviso 2 s; recovery 0,75 s; cooldown 11 s. Espada vertical no centro da área.
- Sacred Rupture: ash-drift + holy-smite. Baseline: até três círculos de raio 36 px; dano 2 por explosão; aviso 2,2 s; intervalo 1,5 s; recovery 0,75 s; cooldown 16 s.
- Broken Halo: aoe-ring-donut + holy-nova. Baseline: raios 40 e 112 px; dano 3; aviso 2 s; recovery 0,75 s; cooldown 13 s. Holy Nova recortada ao anel no preview.
- Divine Translocation: blink-out + teleport-in. Proposta: preparação 0,75 s; transição 0,5 s; recovery 0,75 s; cooldown 20 s; sem dano; não sobrepor especiais nem ocupar torre ou heróis.
- Divine Stance: phoenix-burst + purify. Proposta: início ao cruzar 75% HP, Wrath primeiro; posturas de 12 s, transição 1 s, sem acúmulo. Wrath: ATK +30%, ATK SPD +20%, dano recebido +15%. Sanctuary: ATK normal, ATK SPD −20%, dano recebido −35%. Skill CDR inalterado.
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

## Registro consolidado e próximos gates

- 9 bosses, 36 habilidades, 46 sprites distintos e 63 associações boss/habilidade/sprite aprovadas; 20 sprites também referenciados por heróis ou cartas. Registro: https://codex-game-studio.vercel.app/ashen-souls/vfx-2.0/asset-registry.html
- B01: auditar os 36 laboratórios; B02: consolidar especificações; B03: sincronizar registro VFX (concluído documentalmente); B04: fechar regras e parâmetros; B05: diagnosticar arquitetura V2; B06: propor componentes reutilizáveis e Boss Lab; B07: implementar e validar Varkhan; B08: demais bosses progressivamente; B09: audiovisual; B10: balanceamento, integração e desempenho. Sequência proposta, não autorização de implementação.
- Pendências: critérios de desempate, colisões de investida, parâmetros de Abyssal Sting, interação de barreiras e críticos, propriedade e limpeza de reforços, elegibilidade de atração/teleporte, seleção de inimigos fortalecidos, criaturas de Hellgate, transições e cooldowns, áudio e validação visual. Reutilizar lógica existente, preservar E11/E08.1, saves isolados e recovery de movimento 0,5 s.
