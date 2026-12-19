# V2-UI-R01.1 — Design System
Status: especificação proposta para aceite; nenhum runtime alterado.
Fonte visual: https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html (blob 53e73750ae946c20e58da4d19dc1e34db379258a). Usar os demos internos, não o layout editorial da página. Baseline lógico 1280×720, canvas_items/expand; validar 1600×900 e 1920×1080.
## Tokens
Extraídos do CSS: fundo #101214, superfície #191b1d, divisor #3c3934, moldura #796346, dourado #d7b77a, texto #eee9df, secundário #b8b4ab. Painéis internos #141618, listas #111315, seleção #443725 com borda #8c7145, foco #fff1c7, energia #194b73, chefes #552e32/#df9690. Não usar cor como único indicador de estado.
Proposta de escala lógica (validar render): títulos 28–30, subtítulos 22–24, corpo 16–18, metadados 13–14; Noto Sans para toda a hierarquia (decisão aprovada; validar legibilidade e glifos PT-BR). Espaçamento 4/8/12/16/24; margens externas 16–24; bordas 1–2; controles acionáveis altura mínima 32, CTA 44. Não copiar px do navegador literalmente. Raio 3–8 conforme componente. Textura decorativa PNG apenas quando disponível/aprovada; StyleBoxFlat para superfícies simples, StyleBoxTexture com nine-slice para molduras reais. Não fabricar ornamentação SVG.
## Componentes
Theme .tres compartilhado com variações Heading, Caption, PrimaryButton, SecondaryButton, NavTab, RosterRow, SectionPanel, DetailPanel, ResourceValue. Cobrir Button, Label, RichTextLabel, OptionButton/PopupMenu, ScrollContainer/ScrollBar, ProgressBar, Separator, Tooltip e diálogo. Estados normal/hover/pressed/selected/focus/disabled/locked; seleção persistente independente do hover. Barras e ícones sem duplicar valores do domínio. Sprites centrais nearest, ícones pequenos avaliar linear por tela; fontes e UI não herdam filtro nearest global indiscriminadamente. Sem shaders novos ou polling por frame para UI.
## Arquitetura
resources/ui/ashen_theme.tres e styles; scenes/ui/shell/app_shell.tscn, components e screens; scripts/ui/core para navegação e adaptação de dados. Shell contém navegação, cabeçalho contextual, slot de conteúdo e footer; não duplicar títulos. Cenas editáveis no Inspector, containers e size flags; scripts apenas para binding, eventos e conteúdo dinâmico. Um roteador de telas, sem reimplementar regras de progressão. Stores/ledger existentes permanecem fonte de verdade. Não mover arquivos legados em massa. Integrar primeiro World Map atual, sem alterar topologia; manter fallback legado até aceite. Não aplicar tema global a gameplay/Hero Lab.
## Sequência
R01.2 importar recursos estritamente necessários; R01.3 tema/componentes e cena isolada; R01.4 shell e integração World Map; R01.5 aceite visual. Depois R02 World Map/Preparation, R03 Heroes/Collection, R04 Global Mastery, R05 Bestiary/Relics, R06 Main Menu/Settings, R07 integração. Uma tela por gate. Expansão das fases e Ultimates adiadas.


## UI-R01.3 — Tipografia internacional aprovada
Noto Sans substitui Cinzel e Alegreya no tema compartilhado, com pesos 400/500/600/700 e hierarquia por tamanho. Fonte variável original de google/fonts, ofl/notosans/NotoSans[wdth,wght].ttf, blob 75575046c015ff623a848096a15779867ba71453, armazenada em assets/runtime/ui/fonts/NotoSans.ttf com NotoSans-OFL.txt. Licença OFL. Fontes legadas preservadas enquanto telas antigas ainda dependem delas. Cobertura base latina, grega e cirílica; famílias Noto complementares por idioma serão adicionadas sob demanda via fallback explícito, ainda não configurado. Não antecipar localização CJK/RTL. Validar importação, pesos, acentos, layout e F6 na Godot; sem execução local. Commits dfdc24f e e32de6c. Sem alterações no gameplay ou saves.


## Geometric frame refinement — V2-UI-R01.3
Approved direction: simple SVG source textures, no AI-generated textures. Native StyleBoxTexture nine-slice, 12 px button margins and 14 px panel margins. Panel centers transparent; backgrounds independent. Selected and locked variations separate from momentary pressed and disabled. Noto Sans unchanged. Runtime import and F6 visual acceptance pending; no App Shell advancement.

## 2026-12-19 — R01.3: refinamento de controles
Refinamento de componentes: popup do select com fundo sólido opaco; destaque de item sutil, sem reutilizar a moldura externa do select; indicador de seleção dedicado. Abas NavTab com SVGs próprios, chanfros superiores, base reta, destaque dourado superior no estado ativo e altura alvo de 44 px. Commit das abas: 1d66bfea. A conexão com o painel de conteúdo fica para o App Shell. Validação visual da última revisão e aceite integral de R01.3 pendentes; não avançar R01.4.

## Aceite visual R01.3 e próximo gate
2026-12-19 — Desenvolvedor aprovou visualmente a revisão R01.3 do Design System. Baseline visual aceita; validação técnica completa nas três resoluções, foco, localização e cobertura dos componentes não comprovada integralmente. Próxima etapa proposta: R01.4 App Shell, integrado inicialmente ao World Map existente, sem alterar topologia, gameplay ou saves; preservar fallback legado. Aguardar autorização de execução. Refinamentos de componentes complementares sob demanda nas telas reais; manter pendências de validação para R01.5.

## 2026-12-19 — App Shell R01.4
R01.4 — primeira integração publicada: cena editável scenes/ui/shell/app_shell.tscn, Theme aprovado, navegação com seis destinos existentes, slot de conteúdo e rodapé; World Map reutiliza lógica e dados existentes, demais telas permanecem legadas. Fallback por argumento de usuário --legacy-ui (após -- na linha de comando). Validação local F5 pendente: mapa, seleção/preparação, navegação ida/volta, Hero Lab, resoluções e fallback. Sem alteração de saves, combate ou topologia. Não avançar R01.5 sem aceite.

## R02.1 — Tooltip opaco
R02.1: tooltip do Theme passa a utilizar SVG próprio com preenchimento opaco #191b1d e mesma moldura nine-slice do painel; demais painéis mantêm transparência. Validação visual F5 pendente. Direção proposta para expansão do World Map: viewport recortado, pan por arraste, zoom pela roda e limites; não implementados nesta correção, sem alteração de topologia.

## R02.1 — Navegação e renderização
R02.1: tooltip aprovado visualmente pelo desenvolvedor. App Shell usa filtro Linear local (texture_filter=2), preservando Nearest global do gameplay; posições dos controles de mapa arredondadas. Hipótese de distorção: filtro Nearest herdado e escala 1,25 em 1600×900; confirmação visual pendente. Navegação inicial: arraste em área livre, roda do mouse sobre área livre, zoom por botões −/+, reset ◎, recorte e limites de deslocamento. Nós mantêm tamanho de leitura; coordenadas e conexões existentes preservadas. Limites provisórios para mapa atual, expansão orientada a dados e filtros ainda pendentes. Testar F5, três resoluções, seleção, arraste, zoom, reset e fallback. Sem alteração de gameplay ou saves.

## R02.2 — Modal opaco
R02.2: corrigida transparência do modal de preparação. ModalPanel reutiliza moldura modal.svg com preenchimento opaco #191B1D e draw_center=true; PopupPanel e AcceptDialog também recebem a superfície opaca compartilhada. Overlay externo mantém alpha 0.72; painéis internos inalterados. Validação visual F5 pendente.

## R03.1 — Revisão visual
R03.1 revisão visual: scrollbars dedicadas compactas no Theme, CollectionRow com seleção discreta, galeria distribuída em cinco colunas, filtros expansíveis, modal de detalhe sem decoração de janela com preview e descrição, Noto Sans e filtro linear apenas nos textos das cartas da Coleção. Arte pixel e gameplay preservados. Validação visual local pendente.

## R03.2 — Revisão visual
R03.2 revisão: Cavaleiro inicial no topo, demais classes ordenadas pelo nome localizado; UpgradeRow com borda simples de 1 px, UpgradeProgress sem moldura ornamental, espaçamento reduzido, botões de largura mínima uniforme com tooltip para textos longos, tipografia secundária compacta. Sem alteração de custos, efeitos ou saves. Validação visual pendente.

## R03.2 — Espaçamento
R03.2: melhorias com margens internas 14×10, espaçamento entre linhas 10, nome separado de nível/efeito, botões de 36 px sem truncamento e custo abreviado (Hero Souls identificadas no saldo e tooltip completo). Borda simples preservada. Sem alterações de regras; validação visual pendente.

## R07.2 — Uniformização
R07.1 aceita pelo desenvolvedor. R07.2: uniformização focal de títulos (20 px), filtros e ações secundárias (36 px), ações primárias (mínimo 40 px), espaçamento de detalhes (12 px). Listas compactas, navegação, arte, regras e saves preservados. Referências tipográficas: corpo 16, secundário 13–14, modal 20–24; não impor dimensões fixas a conteúdo localizado. Revisão estática, conferência runtime pendente.

## R07.3 — Consolidação
R07.2 aceita pelo desenvolvedor. Baseline estrutural: 0c84ec0dd0e4770f0663b7163c1c35b2f8f34dfa. R01–R06 e R07.1–R07.2 aprovadas; R07.3 consolidação documental publicada, aguardando aceite final. Não equivale a certificação runtime integrada. Próximo ciclo proposto, sujeito a autorização: refinamento artístico tela por tela, começando pelo Main Menu como referência de identidade; consultar screens.html e manifesto antes de escolher assets, preservar layout, navegação, regras e saves. Pendências funcionais permanecem no backlog; não antecipar expansão de fases ou Ultimates.
