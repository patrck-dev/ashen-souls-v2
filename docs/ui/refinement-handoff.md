# V2 UI Refinement — registro de retomada (2026-12-19)

Baseline verificada em main: 7a89f0b8a0dc5649a9a5f8cb3463806a4a265d02. A conversa anterior foi recuperada por capturas fornecidas pelo desenvolvedor. Os commits ca6bb59 e 7a89f0b e os seis documentos abaixo foram conferidos no GitHub. Este registro não substitui suas especificações.

**Estado vigente:** Decisão do desenvolvedor: R07.3 aceita, ciclo estrutural pré-batalha encerrado. Refinamento artístico V01–V11 adiado (proposta, não iniciado). Retomar desenvolvimento funcional no ponto V2-12.4B → V2-12.5. Antes de implementar, conferir estado real do catálogo e bônus Bestiary e pendências de validação, planejar hordas exclusivamente nas fases iniciais existentes e submeter escopo ao desenvolvedor. Preservar Varkhan como único chefe jogável, demais chefes demonstrativos, Ultimates adiadas para análise individual. Não expandir mundo ou fases antes de consolidar gameplay, ritmo, economia e balanceamento da região inicial. Aceites visuais não equivalem a validação quantitativa. Nenhum runtime alterado nesta decisão.

## Fontes
- [Design System](design-system.md)
- [Screen Specifications](screen-specifications.md)
- [Asset Manifest](asset-manifest.md)
- [Acceptance Criteria](acceptance-criteria.md)
- [Plano](../development-plan.md)
- [Diário](../development-log.md)

## Prioridade e sequência
Refinar interfaces pré-batalha antes de expandir gameplay e conteúdo. Primeiras fases como referência para expansão posterior; Ultimates adiadas para análise individual de VFX. Referência visual obrigatória: demos internos de screens.html da V2, conforme Design System. Analisar o conjunto, implementar uma tela por vez, com aceite visual explícito.
R01 Foundation; R02 World Map/Preparation; R03 Heroes/Collection; R04 Global Mastery; R05 Bestiary/Relics; R06 Main Menu/Settings; R07 validação integrada.

## Estado e próximo gate
- R01.1: especificação publicada em ca6bb59; aceite registrado no manifesto e diário posteriores. O cabeçalho original da especificação ainda diz proposta: interpretar como histórico, não como bloqueio de aceite documental.
- R01.2: quatro PNGs 1672×941 publicados em 7a89f0b; manifesto registra igualdade dos blobs e dimensões. Importação Godot e inspeção visual pendentes; não confundir publicação com validação runtime. Atlas e cursores adiados até uso específico.
- R01.3: em andamento, implementação inicial publicada (81cac19 a 018c3d0): resources/ui/ashen_theme.tres, scenes/ui/components/section_panel.tscn e scenes/ui/design_system_lab.tscn. Noto Sans aprovada e publicada (dfdc24f, e32de6c), pesos 400/500/600/700. Próximo gate: abrir lab com F6, validar importação, parser, render, foco, popup, scroll, tooltip, estados e textos EN/PT-BR em 1280×720, 1600×900 e 1920×1080. Revisar separadores, diálogo, bloqueios e transições. Fallbacks adicionais por idioma pendentes. Sem aplicação global a gameplay/Hero Lab. Não antecipar shell nem declarar aceite sem validação.
- R01.4: App Shell integrado primeiro ao World Map existente, sem modificar topologia; fallback legado até aceite.
- R01.5: testes renderizados em 1280×720, 1600×900 e 1920×1080 em EN e PT-BR. Comparação com os demos de mapa e preparação registrada. Aguardando aceite visual pelo F5 antes de R02. [Relatório](../reports/v2-ui-r01-5.md).

## Backlog funcional recuperado das capturas
Hero Mastery: validar efeitos; Ultimate Skills: adiadas; Bestiary: validar catálogo e bônus; Relics: catálogo e efeitos incompletos; Relic Trials e Find on Map: pendentes; arsenal: apresentação completa pendente; persistência: validar integridade; áudio/settings e localização: revisão; onboarding: pendente. Estes itens não autorizam ampliação de escopo da R01.3.

## Limitações
Conferência documental e de histórico Git, sem execução Godot, comparação renderizada ou nova verificação binária dos assets. Nenhum runtime, save, combate ou economia alterado nesta retomada. Preservar regras existentes e registrar evidências por etapa. A divergência de status textual da R01.1 é resolvida pelo registro posterior de aceite; R01.2 ainda tem validação de importação pendente.

## Protocolo obrigatório de continuidade (2026-12-19)
Entrada permanente: https://github.com/patrck-dev/ashen-souls-v2/blob/main/docs/development-hub.html. Antes de iniciar, ler plano, diário e handoff atuais em main, conferir revisão e escopo. A cada passo, atualizar plano (estado e próximo gate), diário (alterações, evidências, commits, limitações), handoff (retomada) e documentos técnicos afetados; manter apenas o plano canônico neste repositório e revisar o índice HTML se fontes ou prioridades mudarem. Não declarar entrega concluída sem verificar a publicação documental. Distinguir planejado, implementado, testado e aprovado; registrar bloqueios e aguardar aceite antes de avançar. Se não houver acesso de escrita, informar bloqueio e não declarar encerramento. O HTML é índice, não substitui os documentos vivos.

## 2026-12-19 — R01.3: refinamento de controles
Refinamento de componentes: popup do select com fundo sólido opaco; destaque de item sutil, sem reutilizar a moldura externa do select; indicador de seleção dedicado. Abas NavTab com SVGs próprios, chanfros superiores, base reta, destaque dourado superior no estado ativo e altura alvo de 44 px. Commit das abas: 1d66bfea. A conexão com o painel de conteúdo fica para o App Shell. Validação visual da última revisão e aceite integral de R01.3 pendentes; não avançar R01.4.

## Aceite visual R01.3 e próximo gate
2026-12-19 — Desenvolvedor aprovou visualmente a revisão R01.3 do Design System. Baseline visual aceita; validação técnica completa nas três resoluções, foco, localização e cobertura dos componentes não comprovada integralmente. Próxima etapa proposta: R01.4 App Shell, integrado inicialmente ao World Map existente, sem alterar topologia, gameplay ou saves; preservar fallback legado. Aguardar autorização de execução. Refinamentos de componentes complementares sob demanda nas telas reais; manter pendências de validação para R01.5.

## 2026-12-19 — App Shell R01.4
R01.4 — primeira integração publicada: cena editável scenes/ui/shell/app_shell.tscn, Theme aprovado, navegação com seis destinos existentes, slot de conteúdo e rodapé; World Map reutiliza lógica e dados existentes, demais telas permanecem legadas. Fallback por argumento de usuário --legacy-ui (após -- na linha de comando). Validação local F5 pendente: mapa, seleção/preparação, navegação ida/volta, Hero Lab, resoluções e fallback. Sem alteração de saves, combate ou topologia. Não avançar R01.5 sem aceite.

## 2026-12-19 — R02.1 World Map
R01.5: aceite visual explícito do desenvolvedor após relatório técnico publicado em 4374be4. R02.1: primeira revisão visual do World Map implementada: geometria proporcional centralizada, fundo cartográfico discreto, estados de nós e chefes diferenciados, anel de seleção, conexões por estado e painel contextual ajustado. Preservados Nodes, Edges, revelação, elegibilidade, dados, preparação e fallback legado. Sem novos assets, zoom ou filtros. Validação F5 e comparação visual pendentes; não avançar R02.2 antes do aceite. Referência: screens.html e docs/ui/screen-specifications.md.

## R02.1 — Revisão estrutural
R02.1 revisão estrutural: mapa em coluna dominante com título e legenda próprios, painel contextual expansível (proporção alvo 70/30 sujeita a mínimos), título da fase independente, slot StageArtwork reservado sem textura, CTA inferior preservado. Removida grade radial e contorno interno do mapa; nomes de nós visíveis e conclusão complementar. Sem novos recursos, configurações, arte ou alterações de topologia. Validação F5 pendente, especialmente clipping e colisão de rótulos em 1280×720 e estados avançados. Não avançar R02.2 antes do aceite.

## R02.1 — Tooltip opaco
R02.1: tooltip do Theme passa a utilizar SVG próprio com preenchimento opaco #191b1d e mesma moldura nine-slice do painel; demais painéis mantêm transparência. Validação visual F5 pendente. Direção proposta para expansão do World Map: viewport recortado, pan por arraste, zoom pela roda e limites; não implementados nesta correção, sem alteração de topologia.

## R02.1 — Navegação e renderização
R02.1: tooltip aprovado visualmente pelo desenvolvedor. App Shell usa filtro Linear local (texture_filter=2), preservando Nearest global do gameplay; posições dos controles de mapa arredondadas. Hipótese de distorção: filtro Nearest herdado e escala 1,25 em 1600×900; confirmação visual pendente. Navegação inicial: arraste em área livre, roda do mouse sobre área livre, zoom por botões −/+, reset ◎, recorte e limites de deslocamento. Nós mantêm tamanho de leitura; coordenadas e conexões existentes preservadas. Limites provisórios para mapa atual, expansão orientada a dados e filtros ainda pendentes. Testar F5, três resoluções, seleção, arraste, zoom, reset e fallback. Sem alteração de gameplay ou saves.

## R02.1 — Cursor e aceite
R02.1: desenvolvedor aceitou a revisão de navegação e solicitou manter cursor padrão na área livre do mapa. Removida troca para CURSOR_DRAG; arraste, zoom e seleção preservados. Cursor dos nós interativos permanece inalterado. Próxima etapa autorizada: R02.2 Preparation; validação local da correção de cursor pendente.

## R02.2 — Preparation
R02.2 primeira revisão estrutural: preparação com Theme/App Shell, três colunas (protagonista, pool real de cartas em grid rolável, regras e relíquia), slots de arte provisórios, ações voltar/iniciar no rodapé. Navegação global oculta durante preparação, seleção de protagonista em chefes preservada, pool atualizado ao selecionar, estatísticas e saldos removidos apenas da apresentação nova. Fallback legado preservado. EN/PT-BR adicionados. Validação local pendente nas três resoluções, seleção, pool, retorno, início e fallback. Não avançar R02.3 antes do aceite.

## R02.2 — Revisão estrutural
R02.2 revisão estrutural: nome do protagonista acima do slot, grid de três colunas com cards verticais, título e custo separados, objetivo identificado, relíquia com slot de ícone e efeito localizado existente, moldura externa removida apenas na preparação. Atributos do herói não adicionados nesta revisão para evitar apresentar valores não resolvidos. Sem alterações de gameplay ou saves. Validação F5 pendente, especialmente dimensões uniformes e clipping em 1280×720; aguardar aceite antes de R02.3.

## R02.2 — Modal
R02.2: preparação convertida em modal sobre World Map existente, com overlay escuro, foco inicial removido, bloqueio de foco dos controles anteriores enquanto aberto e restauração de referências ao fechar. Esc usa ação de fechamento. Dimensões e fontes locais reduzidas; escala global não alterada. Validação local pendente (incluindo foco, retorno, zoom preservado, resoluções e início da batalha).

## R02.2 — Modal opaco
R02.2: corrigida transparência do modal de preparação. ModalPanel reutiliza moldura modal.svg com preenchimento opaco #191B1D e draw_center=true; PopupPanel e AcceptDialog também recebem a superfície opaca compartilhada. Overlay externo mantém alpha 0.72; painéis internos inalterados. Validação visual F5 pendente.

## R02.3 — Gate integrado
R02.2: aceite visual explícito do desenvolvedor em 2026-12-19, após correção do fundo opaco (f3da41f). R02.3 autorizada: validação integrada local pendente. Não iniciar R03 antes do gate técnico e aceite. Arte final, expansão da constelação e escala global permanecem fora deste gate.

## R03.1 — Collection
R02 encerrada por decisão explícita do desenvolvedor: validação técnica adicional dispensada, resultados não executados permanecem pendentes. R03.1 iniciada: Collection integrada ao App Shell com aba ativa correta, lateral de classes compacta, filtros e galeria rolável, mantendo cards reais, estados de descoberta e diálogo existente. Fallback legado preservado. Sem mudanças em regras ou saves. Validação visual F5 pendente; não avançar Heroes antes do aceite.

## R03.1 — Revisão visual
R03.1 revisão visual: scrollbars dedicadas compactas no Theme, CollectionRow com seleção discreta, galeria distribuída em cinco colunas, filtros expansíveis, modal de detalhe sem decoração de janela com preview e descrição, Noto Sans e filtro linear apenas nos textos das cartas da Coleção. Arte pixel e gameplay preservados. Validação visual local pendente.

## R03.2 — Heroes
R03.1 aceita pelo desenvolvedor. R03.2 primeira revisão: Heroes integrado ao App Shell, lista compacta CollectionRow, perfil central com espaço de arte, rank e ultimate existentes, painel de melhorias com linhas de categoria, progresso 0–5 e ação de compra. Store, custos, requisitos e persistência inalterados; fallback legado mantido. Validação visual F5 pendente; não avançar R04 antes do aceite.

## R03.2 — Revisão visual
R03.2 revisão: Cavaleiro inicial no topo, demais classes ordenadas pelo nome localizado; UpgradeRow com borda simples de 1 px, UpgradeProgress sem moldura ornamental, espaçamento reduzido, botões de largura mínima uniforme com tooltip para textos longos, tipografia secundária compacta. Sem alteração de custos, efeitos ou saves. Validação visual pendente.

## Collection — Modal compacto
R03.1 correção pontual: detalhe de carta usa Window sem decoração, exclusiva, com wrap_controls desativado, painel ModalPanel opaco, overlay escuro em CanvasLayer, largura base 560 e altura calculada pelo conteúdo (mínimo 260), fechamento por botão ou Esc. R03.2 permanece em revisão. Validação visual local pendente.

## R03.2 — Espaçamento
R03.2: melhorias com margens internas 14×10, espaçamento entre linhas 10, nome separado de nível/efeito, botões de 36 px sem truncamento e custo abreviado (Hero Souls identificadas no saldo e tooltip completo). Borda simples preservada. Sem alterações de regras; validação visual pendente.

## Collection — Modal interno
Collection: substituído Window por CanvasLayer + CenterContainer e ModalPanel com altura natural, largura mínima 560, overlay 72%, foco restrito ao botão Fechar e restauração ao fechar. Corrige abordagem anterior que produziu janela cortada. Validação visual pendente.

## R04 — Global Mastery
R03 aceita pelo desenvolvedor. R04 primeira revisão: Global Mastery integrada ao App Shell, grafo existente preservado, painel de detalhes, legenda localizada e contornos simples dos nós. Store, posições relativas, dependências, custos e saves inalterados. Validação visual F5 pendente.

## R05.1 — Bestiary
R04 aceita. R05.1 Bestiary: App Shell, lista lateral rolável, painéis de perfil e progressão com rolagem independente, proporção 1:1.2, retrato nearest e barras discretas. Descoberta, bônus, catálogo e persistência preservados; validação visual pendente.

## R05.2 — Relics
R05.1 aceita. R05.2 Relics: App Shell, coleção com filtro e grid de três colunas, painel de detalhes com arte provisória, ação de equipar/desequipar e três slots informativos. Apenas Coroa de Brasas funcional; regras e persistência preservadas. Filtro mantém comportamento existente para catálogo unitário. Validação visual pendente.

## R06.1 — Main Menu
R05 aceita. R06.1 Main Menu: entrada padrão com título e ações em coluna à esquerda, área de arte reservada, Jogar abre mapa, Sair encerra jogo, Configurações desabilitada até R06.2. --legacy-ui e --studio-validate preservam entrada direta no mapa. Sem alteração de saves ou gameplay. Validação visual pendente.

## R06.2 — Settings
R06.1 aceita. R06.2 Settings: modal central opaco, idioma EN/PT-BR, tela cheia e volume master, aplicar/cancelar/Esc, persistência separada em user://ui_settings.cfg. Sem reset de progresso ou alteração de saves. Validação F5 pendente.

## R07.1 — Integração
R06 aceita pelo desenvolvedor. R07.1 integração: retorno explícito ao menu principal no rodapé do App Shell e via Esc; removido foco automático da aba World ao entrar; modal Settings libera foco anterior e restaura ao cancelar. Revisão estática focal, sem validação runtime. Gate R07 permanece aberto para conferência visual e navegação; artes definitivas e gameplay fora do escopo.

## R07.2 — Uniformização
R07.1 aceita pelo desenvolvedor. R07.2: uniformização focal de títulos (20 px), filtros e ações secundárias (36 px), ações primárias (mínimo 40 px), espaçamento de detalhes (12 px). Listas compactas, navegação, arte, regras e saves preservados. Referências tipográficas: corpo 16, secundário 13–14, modal 20–24; não impor dimensões fixas a conteúdo localizado. Revisão estática, conferência runtime pendente.

## R07.3 — Consolidação
R07.2 aceita pelo desenvolvedor. Baseline estrutural: 0c84ec0dd0e4770f0663b7163c1c35b2f8f34dfa. R01–R06 e R07.1–R07.2 aprovadas; R07.3 consolidação documental publicada, aguardando aceite final. Não equivale a certificação runtime integrada. Próximo ciclo proposto, sujeito a autorização: refinamento artístico tela por tela, começando pelo Main Menu como referência de identidade; consultar screens.html e manifesto antes de escolher assets, preservar layout, navegação, regras e saves. Pendências funcionais permanecem no backlog; não antecipar expansão de fases ou Ultimates.

## Retomada funcional — V2-12.5
Decisão do desenvolvedor: R07.3 aceita, ciclo estrutural pré-batalha encerrado. Refinamento artístico V01–V11 adiado (proposta, não iniciado). Retomar desenvolvimento funcional no ponto V2-12.4B → V2-12.5. Antes de implementar, conferir estado real do catálogo e bônus Bestiary e pendências de validação, planejar hordas exclusivamente nas fases iniciais existentes e submeter escopo ao desenvolvedor. Preservar Varkhan como único chefe jogável, demais chefes demonstrativos, Ultimates adiadas para análise individual. Não expandir mundo ou fases antes de consolidar gameplay, ritmo, economia e balanceamento da região inicial. Aceites visuais não equivalem a validação quantitativa. Nenhum runtime alterado nesta decisão.
