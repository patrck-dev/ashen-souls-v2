# Inventário de recursos UI
Status: inventário inicial por caminhos de repositório; nenhuma importação nesta etapa.
Origem oficial: patrck-dev/codex-game-studio/ashen-souls/visual-assets/png.
| Origem | Destino proposto | Uso |
|---|---|---|
| ui-backgrounds/heroes-background.png | assets/runtime/ui/backgrounds/ | Heroes |
| ui-backgrounds/bestiary-background.png | idem | Bestiary |
| ui-backgrounds/mastery-tree-background.png | idem | Global Mastery |
| ui-backgrounds/relics-background.png | idem | Relics |
| icons/monochrome-classes.png | assets/runtime/ui/icons/ | atlas de classes, confirmar células |
| icons/skills.png; retro-skills.png | idem | avaliar correspondência com habilidades reais |
| cursors/cursors.png | assets/runtime/ui/cursors/ | validar células e hotspot antes de ativar |
Fontes Cinzel.ttf e Alegreya.ttf e licenças OFL já em assets/runtime/ui/fonts/. Sprites heróis/inimigos, cartas e artes de habilidades já presentes: reutilizar sem cópias. Não importar toda galeria. Background de World Map, molduras nine-slice e ícones de navegação: lacunas a verificar visualmente; não inventar substitutos definitivos. PNG original, hash/proveniência, dimensões, alpha, atlas e filtro registrados no momento da importação. Não copiar .import da V1.

## UI-R01.2 — Preparação seletiva
R01.1 aprovada. Quatro backgrounds originais importados com igualdade de Git blob SHA; dimensões e tipo PNG verificados no IHDR. Usar cover, filtro linear e overlay escuro por tela; sem ativação no runtime nesta etapa. Atlas de ícones e cursores adiados até uso específico e inspeção de células/hotspots; não são dependências do tema base. Importação pelo editor e inspeção visual ainda pendentes.
- assets/runtime/ui/backgrounds/heroes-background.png: 1672×941, PNG color type 2, blob f4653b0353f3c7e10130790bc7dfd1f9aaf22ce9
- assets/runtime/ui/backgrounds/bestiary-background.png: 1672×941, PNG color type 2, blob c73b5ddce88e612c907552a8433136ca779dab6f
- assets/runtime/ui/backgrounds/mastery-tree-background.png: 1672×941, PNG color type 2, blob d6f1f4e00d10df2bd53a1b0544e130a559320368
- assets/runtime/ui/backgrounds/relics-background.png: 1672×941, PNG color type 2, blob d87e7b7a00f6423a6a3d5bef505612ca615cae2a


## UI-R01.3 — Tipografia internacional aprovada
Noto Sans substitui Cinzel e Alegreya no tema compartilhado, com pesos 400/500/600/700 e hierarquia por tamanho. Fonte variável original de google/fonts, ofl/notosans/NotoSans[wdth,wght].ttf, blob 75575046c015ff623a848096a15779867ba71453, armazenada em assets/runtime/ui/fonts/NotoSans.ttf com NotoSans-OFL.txt. Licença OFL. Fontes legadas preservadas enquanto telas antigas ainda dependem delas. Cobertura base latina, grega e cirílica; famílias Noto complementares por idioma serão adicionadas sob demanda via fallback explícito, ainda não configurado. Não antecipar localização CJK/RTL. Validar importação, pesos, acentos, layout e F6 na Godot; sem execução local. Commits dfdc24f e e32de6c. Sem alterações no gameplay ou saves.

## 2026-12-19 — R01.3: refinamento de controles
SVGs geométricos originais do projeto em assets/runtime/ui/frames/: tab_normal.svg, tab_hover.svg, tab_active.svg, tab_disabled.svg (64×44; nine-slice 12/12/12/4 px: esquerda/direita/topo/base). Importação Godot pendente. Não utilizar imagens geradas com fundos incorporados nas molduras.

## R02.1 — Tooltip opaco
R02.1: tooltip do Theme passa a utilizar SVG próprio com preenchimento opaco #191b1d e mesma moldura nine-slice do painel; demais painéis mantêm transparência. Validação visual F5 pendente. Direção proposta para expansão do World Map: viewport recortado, pan por arraste, zoom pela roda e limites; não implementados nesta correção, sem alteração de topologia.

## R07.3 — Consolidação
R07.2 aceita pelo desenvolvedor. Baseline estrutural: 0c84ec0dd0e4770f0663b7163c1c35b2f8f34dfa. R01–R06 e R07.1–R07.2 aprovadas; R07.3 consolidação documental publicada, aguardando aceite final. Não equivale a certificação runtime integrada. Próximo ciclo proposto, sujeito a autorização: refinamento artístico tela por tela, começando pelo Main Menu como referência de identidade; consultar screens.html e manifesto antes de escolher assets, preservar layout, navegação, regras e saves. Pendências funcionais permanecem no backlog; não antecipar expansão de fases ou Ultimates.

## Ativação dos backgrounds — 2026-12-20

Implementados no shell refinado da V2 (commit `5a8937cad6ba0cf25cb768b6b1b8fe7d5165ef8c`): Heroes, Global Mastery, Bestiary e Relics. PNGs originais reutilizados, cover proporcional, filtro linear, overlay escuro de 48% e painel principal com modulação alpha de 38%. World Map, Collection e UI legada preservados. Validação no editor e aceite visual pendentes; nenhuma alteração de gameplay ou persistência.
