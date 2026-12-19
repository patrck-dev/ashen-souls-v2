# Contratos de layout
Fonte: screens.html, blob 53e73750ae946c20e58da4d19dc1e34db379258a. Proporções CSS são referência, não dimensões rígidas de runtime.
| Tela | Estrutura do demo | Contrato |
|---|---|---|
| World Map | viewport 1000:720, ferramentas inferiores direitas | área dominante, zoom/pan futuro, detalhe contextual, preservar revelação e gates; não expandir fases |
| Preparation | colunas .85:1.5:1.15 | cenário/objetivo/inimigos; protagonista e slots; arsenal/reliquias/capacidade; CTA fixo. Não habilitar seleção de secundários |
| Collection | lateral 190px + galeria flexível, cards .68 | filtros superiores, galeria rolável, modal de detalhe, ocultar conteúdo desconhecido |
| Heroes | lateral 210px + .85:1.15 | perfil/sprite/rank/atributos/souls, seis upgrades e arsenal; Ultimate apenas informativa |
| Global Mastery | mapa 10:7 + detalhe 230px | resumo de quatro métricas, nós circulares, estados e legenda; sem cruzar conexões |
| Bestiary | lateral 220px + 1:1.2 | resumo, lista rolável, perfil e três barras sequenciais, bônus reais; sprite primeiro frame 80×80 de sheet 160×160 quando confirmado |
| Relics | três slots, toolbar, grid 3 colunas | filtros e estados equipados; somente conteúdo funcional disponível |
| Main Menu/Settings | não há demo completo equivalente confirmado | especificação visual própria antes da implementação |
Cada tela: conteúdo rolável independente, CTA e navegação acessíveis, textos localizados, estados vazios/bloqueados reais. Não copiar valores simulados do HTML. Capturar referência renderizada e runtime na mesma resolução antes de aprovar cada tela.

## 2026-12-19 — R02.1 World Map
R01.5: aceite visual explícito do desenvolvedor após relatório técnico publicado em 4374be4. R02.1: primeira revisão visual do World Map implementada: geometria proporcional centralizada, fundo cartográfico discreto, estados de nós e chefes diferenciados, anel de seleção, conexões por estado e painel contextual ajustado. Preservados Nodes, Edges, revelação, elegibilidade, dados, preparação e fallback legado. Sem novos assets, zoom ou filtros. Validação F5 e comparação visual pendentes; não avançar R02.2 antes do aceite. Referência: screens.html e docs/ui/screen-specifications.md.

## R02.1 — Revisão estrutural
R02.1 revisão estrutural: mapa em coluna dominante com título e legenda próprios, painel contextual expansível (proporção alvo 70/30 sujeita a mínimos), título da fase independente, slot StageArtwork reservado sem textura, CTA inferior preservado. Removida grade radial e contorno interno do mapa; nomes de nós visíveis e conclusão complementar. Sem novos recursos, configurações, arte ou alterações de topologia. Validação F5 pendente, especialmente clipping e colisão de rótulos em 1280×720 e estados avançados. Não avançar R02.2 antes do aceite.

## R02.2 — Preparation
R02.2 primeira revisão estrutural: preparação com Theme/App Shell, três colunas (protagonista, pool real de cartas em grid rolável, regras e relíquia), slots de arte provisórios, ações voltar/iniciar no rodapé. Navegação global oculta durante preparação, seleção de protagonista em chefes preservada, pool atualizado ao selecionar, estatísticas e saldos removidos apenas da apresentação nova. Fallback legado preservado. EN/PT-BR adicionados. Validação local pendente nas três resoluções, seleção, pool, retorno, início e fallback. Não avançar R02.3 antes do aceite.

## R02.2 — Revisão estrutural
R02.2 revisão estrutural: nome do protagonista acima do slot, grid de três colunas com cards verticais, título e custo separados, objetivo identificado, relíquia com slot de ícone e efeito localizado existente, moldura externa removida apenas na preparação. Atributos do herói não adicionados nesta revisão para evitar apresentar valores não resolvidos. Sem alterações de gameplay ou saves. Validação F5 pendente, especialmente dimensões uniformes e clipping em 1280×720; aguardar aceite antes de R02.3.

## R02.2 — Modal
R02.2: preparação convertida em modal sobre World Map existente, com overlay escuro, foco inicial removido, bloqueio de foco dos controles anteriores enquanto aberto e restauração de referências ao fechar. Esc usa ação de fechamento. Dimensões e fontes locais reduzidas; escala global não alterada. Validação local pendente (incluindo foco, retorno, zoom preservado, resoluções e início da batalha).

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
