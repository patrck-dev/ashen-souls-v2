# Ashen Souls V2 — Plano de Desenvolvimento

**Aceite visual — 19/12/2026:** [Field Skills Lab](https://codex-game-studio.vercel.app/ashen-souls/field-skills/) aprovado pelo desenvolvedor. [Catálogo técnico consolidado](https://github.com/patrck-dev/ashen-souls-v2/blob/main/docs/thematic-card-field-skills.md) substitui propostas anteriores de conteúdo visual. 70 cartas atuais; cinco por classe não é exigência futura. Balanceamento, IDs/desbloqueios, integração e testes Godot pendentes; nenhum avanço operacional ou migração autorizado por este aceite.


**Hub documental V2:** https://github.com/patrck-dev/codex-game-studio/tree/main/ashen-souls/V2 — [GDD](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/gdd.html), [Design técnico](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/design.md), [Telas](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html) e [Guided Experience](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/guided-experience.html). Este plano é a fonte operacional exclusiva no repositório V2; a documentação central mantém as referências de design, sem duplicar o plano.

**Status atual:** R07 encerrada por aceite; retomada funcional V2-12.4B → V2-12.5 autorizada para planejamento.

## 1. Ambientes e fontes de verdade

- **Projeto V2:** o desenvolvedor já criou uma pasta local independente, acessível ao Codex. **Usar a pasta existente, sem criar outra, sem presumir seu caminho e sem recriar `project.godot`.**
- **Repositório V2:** https://github.com/patrck-dev/ashen-souls-v2 — destino exclusivo do código e assets da nova versão. Já contém `project.godot` inicial; verificar estado local/remoto antes de modificar ou sincronizar. A ligação Git local/remota deve ser conferida, não presumida.
- **Branch de trabalho:** desenvolver a V2 exclusivamente na `main` a partir da integração de `codex/v2-00`. Usar `origin/main` como referência remota e conferir a branch e a revisão local antes de iniciar cada etapa. [Main no GitHub](https://github.com/patrck-dev/ashen-souls-v2/tree/main)
- **Projeto V1:** pasta local antiga também acessível ao Codex; fonte de consulta e cópia seletiva **somente leitura**. Repositório: https://github.com/patrck-dev/ashen-souls .
- **Especificação técnica principal (normativa):** https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/design.md
- **Referência visual/estrutural (não normativa):** https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html
- **Fluxo guiado ilustrativo (não é runtime):** https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/guided-experience.html
- **Biblioteca oficial de assets:** https://codex-game-studio.vercel.app/ashen-souls/visual-assets/

**Precedência:** decisões recentes do desenvolvedor > documento técnico atualizado > este plano (execução) > HTMLs ilustrativos > legado V1. Resolver e registrar divergências antes de codificar; não replicar simplificações ou inconsistências dos protótipos. O repositório de documentação permanece separado do repositório runtime V2.

## 2. Princípios técnicos e escopo

1. **Novo runtime independente:** não migrar cenas, autoloads, salvamentos, telas e sistemas antigos indiscriminadamente; não alterar V1 nem seus saves. Copiar, nunca mover, recursos da V1 para a V2.
2. **Arquitetura enxuta:** definições de dados separadas do estado de run e do perfil permanente; componentes reutilizáveis, eventos pontuais em vez de polling; resolver central de atributos e dano; IDs estáveis e configuração externa ao código.
3. **Desempenho desde a fundação:** preservar conceitos comprovados do Lightweight Enemy System E11/E08.1 sem transplantar código incompatível cegamente; evitar `_process` por inimigo, nós/colliders/VFX efêmeros em massa e alocação por hit; consultas espaciais e processamento em lotes quando viável. Meta de **500 inimigos comuns a 60 FPS em combate completo**, sujeita a benchmark quantitativo em gate apropriado, não promessa antecipada.
4. **UI estrutural de alta fidelidade, gráfica de baixa fidelidade:** planejar desde a primeira implementação a diagramação próxima da final, hierarquia, dimensões, navegação, seleção, foco de teclado, hover, clique, estados bloqueados/concluídos, feedback e retorno/cancelamento. Usar Containers, Theme e StyleBoxFlat compartilhados, geometria simples, cores sólidas, tipografia e transições leves; sem novas imagens, texturas, molduras ou ornamentação de interface. Preservar assets de gameplay e apresentações já aprovadas. Referência estrutural: screens.html e guided-experience.html V2. Validar em 1280×720, 1600×900 e janela mínima; não antecipar funcionalidades futuras nem substituir layout por listas de debug. O acabamento posterior deve trocar a camada visual sem reconstruir fluxos. Cada gate inclui revisão visual e interativa.
5. **Assets:** importar seletivamente PNG/spritesheets de heróis, inimigos, torre, chefes conforme etapa, bioma de combate, VFX básicos e skills, ícones de habilidades/cartas/relíquias apenas usados. Manter PNG original; inventariar origem, licença se aplicável, dimensões, frames e dependências. Não trazer catálogo inteiro, interfaces antigas, Hero Lab, saves ou caches `.godot`.
6. **Escopo progressivo:** primeira arena/fase, poucos inimigos/heróis/cartas reais e constelação de poucas fases de exemplo; expandir após validação. Não implementar Hero Lab novo nesta versão inicial. Collection e demais telas aceitam conteúdo demonstrativo claramente marcado, sem premiar itens fictícios.
7. **Processo:** trabalhos pequenos, Godot F5 real + testes dirigidos (idealmente <=30s cada), perfis de teste isolados, evidências curtas, commits rastreáveis, aceite por etapa. Compilação/headless isolados não substituem validação visual/funcional.

## 3. Plano sequencial e gates

| Etapa | Objetivo e entrega verificável | Gate de aceite |
| --- | --- | --- |
| **V2-00 Foundation & Selective Migration** | Preparar a V2 existente, portar E11/E08.1 com seu grafo mínimo de dependências, migrar configurações, animações e ações das 14 classes e selecionar os demais assets por uso. Validar a integração em cena F5 com UI nativa. Classificar o reaproveitamento e encaminhar sistemas acoplados por etapa. | **Implementada e testada.** V1 intacta, V2 autônoma, F5, manifesto, smoke e playtest. [Relatório](reports/v2-00.md). Aguardar aceite explícito. |
| **V2-01 Combat Core** | Torre, Knight e três espécies em amostra F5. Targeting, movimento, reposicionamento, recovery de 0,5 s, básico multi-alvo, habilidade em cooldown independente, dano, morte e resolver central. | **Concluída.** [Relatório](reports/v2-01.md). Prosseguimento autorizado para V2-02. |
| **V2-02 Wave Director** | Uma fase com três ondas configuráveis, entradas pelo topo e laterais, dois intervalos, regeneração do herói e barra segmentada. | **Concluída.** [Relatório](reports/v2-02.md). Prosseguimento autorizado para V2-03. |
| **V2-03 Energy & Cards** | Energia por eliminação, capacidade e mão configuráveis, três opções e uma escolha por intervalo, arraste, validação, execução, consumo e cancelamento, com três cartas de teste. | **Concluída.** [Relatório](reports/v2-03.md). Prosseguimento autorizado para V2-04. |
| **V2-04 Hero Composition** | Três classes únicas incluindo protagonista, cartas contextuais de recrutamento, evolução 1–5 e retorno com nível e vaga preservados, invocação exclusiva do Necromante. | **Implementada e testada.** [Relatório](reports/v2-04.md). Aguardar aceite explícito. |
| **V2-05 Vertical Slice** | Primeira fase jogável completa: preparação mínima, arena, 3 ondas, seleção, decisões, vitória/derrota, tempo, kills por espécie, recompensas reais, persistência mínima isolada/IDs de run. | F5, resultados reproduzíveis; Bestiary recebe contagens idempotentes de kills válidas; recompensas não duplicadas; primeiro teste de diversão/balanceamento aprovado antes de conteúdo amplo. **Parar.** |
| **V2-06 World & Stage Progression** | Constelação inicial nativa `CanvasItem`, poucos nós representativos e conexões sem cruzamentos; descoberta progressiva somente vizinhos diretos, bloqueios e gates de boss modelados; dados expansíveis. | Acesso/revelação coerentes e sem nós secretos clicáveis; não criar 70 fases nesta etapa. **Parar.** |
| **V2-07 Collection** | Lista EN/PT-BR por 14 classes com cinco slots previstos por classe; descoberta permanente e cartas temporárias de protagonista; apenas algumas cartas com efeito real e placeholders explícitos para ausentes. | Contagens, filtros, desbloqueios e uso de cartas implementadas consistentes. **Parar.** |
| **V2-08 Hero Mastery** | Hero Souls por participação elegível, upgrades individuais e ranks orientados a dados, iniciar com subset validável. | Efeitos reais, cálculo único, salvamento idempotente e sem alterar save de testes. **Parar.** |
| **V2-09 Global Mastery** | Melhorias globais somente sistêmicas/tower; grafo de upgrades sem cruzamentos; conectar efeitos reais à mão, energia, torre conforme especificação. | Custos, gates, efeitos e persistência testados. **Parar.** |
| **V2-10 Bestiary** | Descoberta por espécie, kills elegíveis inclusive derrota, thresholds de domínio e bônus passivos; consolidar sem duplicidade por ID de run. | Avanço real e bônus resolvidos sem polling por inimigo. **Parar.** |
| **V2-11 Bosses & Relics** | Varkhan, primeira recompensa de relíquia e equipamento antes da partida. Oito chefes demonstrativos conforme o escopo revisado. | **Aprovada pelo desenvolvedor.** [Relatório](reports/v2-11.md). |
| **V2-12 Content Expansion** | Expansão em nove subetapas, com aceite separado conforme a ordem abaixo. | **V2-12.2 implementada e disponível para avaliação pelo F5.** |
| **V2-13 Polish & Performance** | Refinamento visual e de UX, desempenho e preparação para distribuição. | Benchmarks com hardware/condições/fps explicitados; regressões e qualidade aprovadas. |

**Dependências:** V2-00 → Combat Core → Wave Director → Energy/Cards → Hero Composition → Vertical Slice. Metaprogressão e conteúdo extensivo somente após aprovação do slice. Etapas podem ser subdivididas internamente quando reduzirem risco, sem execução automática além do gate autorizado.

## 4. Decisões que devem constar no runtime

- Configuração de tela para avaliação: janela de 1600 × 900, referência de 1280 × 720, `canvas_items` com `expand` e escala fracionária, mínimo em janela de 960 × 540 limitado à área útil e filtro linear nos atores da arena.
- A primeira fase de referência possui **três ondas** e uma barra superior central com **duas divisórias**; após cada onda intermediária, parar novas entradas, intervalo + seleção de uma entre três cartas, depois próxima onda. Após a última, estatísticas e recompensas; **sem coleta/indicador de Ashes durante o combate**.
- Recuperação passiva de HP lenta, contínua, sem ressuscitar heróis e sem ultrapassar HP máximo; intervalos não podem ser explorados para cura infinita. Clarear regra de inimigos restantes, temporização do intervalo, mão cheia e duração contabilizada na estatística antes da lógica definitiva.
- Basic attacks podem atingir **múltiplos inimigos**, geometria coerente com classe e VFX; no máximo um hit por alvo por execução salvo exceção explicitada. ATK SPD afeta só básico; Skill CDR só habilidade especial.
- Heróis não se repetem na composição da partida; máximo três classes (protagonista incluído), recrutamento contextual e sem territórios fixos.
- HP, spawn, cartas, economy e progressão são configuráveis. Diferenciar **aprovado** de **proposto** no documento técnico; não transformar parâmetros ilustrativos dos HTMLs em constantes de produção.
- `Bestiary` contabiliza kills elegíveis por espécie inclusive derrota, com consolidação idempotente no encerramento. Tela de resultados mostra tempo, ondas, kills por espécie e recompensas reais.
- A constelação final prevê 70 fases de heróis, mas **V2-06 começa com poucas fases reais**; não criar layout final completo antecipadamente.

## 5. Importação seletiva: método obrigatório

1. Inspecionar V1 e V2 e reunir as dependências do Lightweight Enemy System em uso, das 14 classes e dos recursos gráficos selecionados. Identificar versão do Godot, configurações de importação, spritesheets, animações, quadros, VFX e dados auxiliares.
2. Preparar manifesto `docs/asset-provenance.md` com **recurso V2, caminho fonte V1, uso, transformação (se houver), dependências, etapa**. Evitar importar recursos sem uso imediato; manter índice de candidatos futuros em vez de copiá-los.
3. **Copiar sem mover**, não editar V1. Portar lógica apenas quando compatível e justificada (especialmente E11/E08.1). Priorizar reconstrução de interface e estado da V2; proibir dependências de `res://` apontando para fora da V2.
4. `.gitignore` Godot apropriado; evitar `.godot/`, caches/importados gerados, logs, testes locais e arquivos temporários. Não apagar itens já versionados sem diagnóstico e autorização.
5. Registrar limitações, parâmetros provisórios e decisões pendentes em relatório do gate, sem inventar sistemas definitivos.

## 6. Relatórios

Após cada etapa, registrar em `docs/reports/v2-XX.md`: escopo executado, arquivos principais, comandos e testes, evidências observáveis, desempenho quando pertinente, divergências/risco e próximo gate. Atualizar esta tabela com status **planejado / implementado / testado / aprovado**; status inicial de todas as etapas: **planejado**.

Manter o [registro de desenvolvimento](development-log.md) atualizado com a etapa corrente, as entregas, os testes e as pendências.

V2-12.2 aprovada. V2-12.3A publicada para validação F5; Ultimate permanece pendente.

## V2-12 — Subdivisão operacional

| Subetapa | Entrega | Status |
| --- | --- | --- |
| **V2-12.1 — Hero Combat** | Completar o combate das 14 classes, Basic e Primary, com Hero Lab usando a lógica da partida. | **Aprovada pelo desenvolvedor.** [Relatório e matriz](reports/v2-12-1.md). |
| **V2-12.2 — Cartas temáticas** | Implementar as 70 cartas temáticas. | **Aprovada pelo desenvolvedor.** [Relatório e cobertura](reports/v2-12-2.md). |
| **V2-12.3 — Hero Mastery e Ultimate** | Completar Hero Mastery e as habilidades Ultimate. | Mastery ampliada; validação e Ultimate pendentes. |
| **V2-12.4 — Inimigos e Bestiary** | Expandir os inimigos e o Bestiary. | Planejada. |
| **V2-12.5 — World Map** | Implementar as 70 fases convencionais. | Planejada. |
| **V2-12.6 — Chefes** | Implementar os oito chefes restantes. | Planejada. |
| **V2-12.7 — Relíquias** | Expandir o catálogo de relíquias. | Planejada. |
| **V2-12.8 — Relic Trials** | Implementar os Relic Trials. | Planejada. |
| **V2-12.9 — Balanceamento** | Balancear dificuldade, economia e progressão. | Planejada. |

Validar cada subetapa pelo F5, registrar evidências e aguardar o aceite antes da próxima.

## Revisão de fidelidade estrutural — screens.html

Referência obrigatória: https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html (seções World Map, Collection, Heroes). Preservar diagramação, proporções, navegação, estados e fluxos; substituir somente decoração por geometria. Collection agora tem visão geral, contagem por classe, galeria vertical de cartas e diálogo de detalhes; Heroes tem roster, perfil central e melhorias à direita com categorias pendentes desativadas; mapa tem composição radial de referência, posições responsivas e legenda. Shell mais compacto. Sem novas imagens ou alterações de combate/save. Ainda pendentes zoom/pan e filtros do mapa, filtros de custo/tipo da coleção, atributos/habilidades/arsenal do perfil e fidelidade visual em runtime. Não copiar dados simulados do HTML. Revisão parcial publicada, reteste F5 antes de V2-09. Commits até d902e53.

Economia V2-09 aprovada: 20 Ashes por vitória, custo inicial 20, sem coleta durante combate; valores provisórios.

## V2-11 — Diretriz de migração dos chefes V1
O desenvolvedor determinou preservar os nove chefes V1 e sua ordem de poder, em vez de inventar novo catálogo. Fontes runtime V1 main: scripts/combat/lesser_boss_spec.gd, greater_boss_spec.gd, supreme_boss_spec.gd, demon_lord_spec.gd e boss.gd. Ordem: Varkhan (150 HP/1.5 ATK), Ghorvak (165/1.8), Morghast (180/2), Zyrax (360/2.2), Dolmorr (375/2.6), Nethrion (390/2.8), Aureth (600/3), Thal'Zerath (650/3.2), Demon Lord (1200/3.5). Preservar identidade, especiais, cadências, avisos, recovery, alcance, velocidade, arte e escala; valores V1 são baseline, não validação de equilíbrio V2. Migrar seletivamente para arquitetura V2, sem reintroduzir sistemas legados. Nove chefes no catálogo e implementação incremental; distribuição dos gates de profundidade e relíquias exclusivas ainda requer definição. V2-10 aceita após ajuste sequencial. Nenhum runtime de boss alterado neste registro.

### V2-11 — Gates e capacidade de energia
Distribuição aprovada: I Varkhan (4), II Ghorvak/Morghast (5), III Zyrax/Dolmorr (6), IV Nethrion/Aureth (7), V Thal'Zerath/Demon Lord (8). Catálogo registra profundidade e requisito. Global Mastery possui cinco compras sequenciais +1 energia, 20 Ashes cada (custo provisório estendido do nó inicial), total 100 Ashes; ID original preservado. Gate existente consulta Varkhan no catálogo, permanece não jogável. Demais nós de chefes, runtime, especiais, assets e relíquias pendentes. Sem execução Godot. Validar compras e layout antes de continuar. Commits 94ca999, fd7e4d7, 106e6be, 4135ada.

### V2-11 — Escopo revisado pelo desenvolvedor
Somente Varkhan será jogável nesta etapa, complementando as primeiras fases do World. Os outros oito chefes terão nós demonstrativos não jogáveis, sujeitos à revelação progressiva, preservando catálogo, hierarquia, profundidade e gates aprovados. Implementação de seus confrontos e mecânicas individuais fica para V2-12 Content Expansion. V2-11 mantém sistema de relíquias e primeira recompensa exclusiva. Não expandir o runtime dos demais chefes nesta etapa.

### V2-11 — Handoff para validação local / Codex
Implementação de referência publicada: Varkhan com barra de HP e intervalo de recovery do especial (sem bloqueio integral de movimento/ataque básico); oito nós demonstrativos não jogáveis, revelação por vizinhos (após Varkhan somente Ghorvak é revelado); escolha das 14 classes na preparação de boss; Ember Crown como recompensa exclusiva derivada da primeira vitória persistida, equipamento em ConfigFile isolado, três slots visuais (somente uma relíquia existente), primeira carta válida gratuita com HUD e validação de drag. Sem recompensa duplicada; derrota não desbloqueia. EN/PT adicionados. Cartas temáticas ainda só Knight; demais protagonistas podem iniciar sem cartas, expansão pendente. UI simplificada, filtro All/Essence equivalente por existir uma única relíquia. Valores e arte do boss ainda exigem validação. Nenhuma execução Godot realizada. Não marcar aprovado nem iniciar V2-12 automaticamente. Gate manual: F5, energia 3/4, vitória Varkhan, revelação Ghorvak bloqueado, recompensa única, equipar/desequipar e reiniciar, primeira carta válida gratuita e segunda com custo, cancelar drag não consome benefício, derrota não concede relíquia, seleção de protagonista e revive. Conferir layout e parser. V2-12 será conduzida pelo desenvolvedor no Codex após validação deste gate. Commit de integração f64a62b e correções até d654f2d.

### V2-12.3B — Ultimate Skills: implementação adiada
Por decisão do desenvolvedor, as 14 Ultimates ficam pendentes até análise individual da galeria de VFX e aprovação de identidade, efeitos, parâmetros e recursos visuais. A tela Heroes indica a existência prevista da Ultimate e o marco Elite (15 MP), sem habilidade executável, desbloqueio funcional, cooldown, dano ou efeitos fictícios. A proposta anterior de efeitos e cooldowns não está aprovada. A pendência não bloqueia o planejamento da V2-12.4 após validação da Mastery.

### V2-12.4A — Catálogo ampliado
30 espécies comuns publicadas; validação no Hero Lab e distribuição dos bônus permanentes das 27 novas espécies pendentes. Fases existentes preservadas; expansão de hordas na V2-12.5. Não considerar meta de desempenho validada.

### V2-12.4B — Bestiary Mastery
Distribuição provisória: 10 espécies por atributo (ataque de herói, ataque da torre, HP da torre). Três originais mantêm 0,5/1/2%; 27 novas recebem 0,25/0,5/1%, não cumulativos entre ranks da mesma espécie. Máximo de 11% por atributo. Limiares sequenciais 100/250/500 preservados. UI usa a mesma função de bônus do snapshot. Validação Godot pendente; ajuste final na V2-12.9.

## V2-UI-R01.1 — Prioridade de refinamento pré-batalha
Especificação em docs/ui/; aguarda aceite antes da importação/implementação. Expansão mundial posterior à consolidação das fases iniciais; gameplay das fases adiado até refinamento UI. Ultimates pendentes. Nenhuma mudança runtime.

## UI-R01.2 — Preparação seletiva
R01.1 aprovada. Quatro backgrounds originais importados com igualdade de Git blob SHA; dimensões e tipo PNG verificados no IHDR. Usar cover, filtro linear e overlay escuro por tela; sem ativação no runtime nesta etapa. Atlas de ícones e cursores adiados até uso específico e inspeção de células/hotspots; não são dependências do tema base. Importação pelo editor e inspeção visual ainda pendentes.
- assets/runtime/ui/backgrounds/heroes-background.png: 1672×941, PNG color type 2, blob f4653b0353f3c7e10130790bc7dfd1f9aaf22ce9
- assets/runtime/ui/backgrounds/bestiary-background.png: 1672×941, PNG color type 2, blob c73b5ddce88e612c907552a8433136ca779dab6f
- assets/runtime/ui/backgrounds/mastery-tree-background.png: 1672×941, PNG color type 2, blob d6f1f4e00d10df2bd53a1b0544e130a559320368
- assets/runtime/ui/backgrounds/relics-background.png: 1672×941, PNG color type 2, blob d87e7b7a00f6423a6a3d5bef505612ca615cae2a


## UI-R01.3 — Tema e componentes: primeira implementação
Publicados tema nativo resources/ui/ashen_theme.tres, painel reutilizável scenes/ui/components/section_panel.tscn e cena isolada scenes/ui/design_system_lab.tscn, com chaves EN/PT-BR. Commits 81cac19 a 018c3d0. Tema aplicado apenas à cena de demonstração; project.godot e fluxo principal preservados. Variações de tema e estados são baseline visual, não acabamento aprovado. Seleção de navegação usa ButtonGroup. Nenhuma execução Godot realizada; parser, render, popup, foco, scroll, tradução e reutilização de cena precisam de validação local. Separadores, diálogo, estados específicos de bloqueio, transições e cobertura completa de componentes ainda requerem revisão. Abrir cena e executar F6, não F5; F5 continua iniciando o jogo existente. Conferir 1280×720, 1600×900, 1920×1080, EN/PT-BR. Não avançar R01.4 antes do aceite. Nenhum save ou gameplay alterado.


## UI-R01.3 — Tipografia internacional aprovada
Noto Sans substitui Cinzel e Alegreya no tema compartilhado, com pesos 400/500/600/700 e hierarquia por tamanho. Fonte variável original de google/fonts, ofl/notosans/NotoSans[wdth,wght].ttf, blob 75575046c015ff623a848096a15779867ba71453, armazenada em assets/runtime/ui/fonts/NotoSans.ttf com NotoSans-OFL.txt. Licença OFL. Fontes legadas preservadas enquanto telas antigas ainda dependem delas. Cobertura base latina, grega e cirílica; famílias Noto complementares por idioma serão adicionadas sob demanda via fallback explícito, ainda não configurado. Não antecipar localização CJK/RTL. Validar importação, pesos, acentos, layout e F6 na Godot; sem execução local. Commits dfdc24f e e32de6c. Sem alterações no gameplay ou saves.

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


## V2-12.5B — Composição das hordas (proposta, aguardando aceite)

Gate anterior: V2-12.4B e V2-12.5A encerradas por aceite manual explícito do desenvolvedor após relatório técnico do Codex (8 smokes, 30 espécies, 30 compras Hero Mastery, perfis isolados). Evidências reportadas, não reexecutadas nesta sessão.

Escopo: somente first_stage, knight_path_a e knight_path_b, preservando três hordas, dois intervalos, duração ativa inicial de 16/18/20 s e Varkhan como único chefe jogável. Baseline por horda: first_stage 9/13/17 (39); path_a 11/16/20 (47); path_b 12/17/23 (52). WaveEntry atualmente configura tempo, setor e quantidade, sem espécie explícita.

Proposta de implementação:
1. Conferir seleção atual de espécies e pipeline de spawn; adicionar referência de espécie por entrada apenas se necessária, com fallback legado e validação de IDs no catálogo. Manter diretor único, pool leve e agendamento determinístico.
2. Configurar primeira fase como introdução: melee simples, depois ranged e por fim combinação dos dois com pressão multissetorial. Rotas A/B devem ter identidades distintas: A pressão frontal sustentada; B pressão lateral e ranged, sem exigir classe específica. Selecionar espécies existentes por atributos e comportamento reais, não pelo nome. Não obrigar uso das 30 espécies.
3. Preservar inicialmente totais 39/47/52 e tempos; redistribuir grupos em pulsos menores quando necessário. Não alterar atributos, economia, energia, recompensas ou cartas nesta etapa. Qualquer aumento de população ou duração exige justificativa e aceite antes de aplicar; balanceamento quantitativo fica em 12.5C.
4. Documentar matriz fase/horda/tempo/setor/espécie/quantidade e totais, com comparação ao baseline. Testar IDs válidos, determinismo, admissões por espécie e setor, ausência de perdas silenciosas, dois intervalos e transição final/Varkhan. Registrar accepted/skipped e pico simultâneo; perfil isolado, testes focais até 30 s quando aplicável. F5 para aceite manual. Não certificar 500 inimigos/60 FPS sem benchmark específico.
5. Não iniciar 12.5C antes do aceite. Sem novas fases, chefes, ultimates, arte, migração ou novos sistemas de combate.

## V2-12.5C — Gameplay, ritmo e balanceamento (proposta, aguardando aceite)

V2-12.5B encerrada por aceite explícito do desenvolvedor. Baseline reportado pelo Codex: First Stage 39 admitidos/0 descartados/pico 17/vitória; Path A 47/0/24/derrota; Path B 52/0/21/derrota. Duas repetições determinísticas por fase, atraso máximo 0,150 s, nove smokes aprovados. Roteiro com Knight inicial, escolhas nos intervalos e sem uso da mão; não representa jogo orgânico. Varkhan validado em roteiro controlado. Evidências não reexecutadas nesta sessão.

Objetivo: consolidar experiência inicial, sem expandir mapa. Manter três hordas e dois intervalos, identidades das rotas e Varkhan único boss jogável. Subetapas sequenciais, cada uma com gate do desenvolvedor:
- C1 — baseline jogável e telemetria focal: medir duração real, HP torre/heróis, baixas, pico, energia gerada/gasta/desperdiçada, cartas disponíveis/usadas, tempo sem ação, resultado e motivo de derrota. Comparar Knight inicial sem upgrades, roteiro passivo, uso de cartas e uso de cartas + reposicionamento; seeds e escolhas registradas, perfis descartáveis. Testar também classes iniciais efetivamente disponíveis. Não alterar parâmetros nesta subetapa.
- C2 — ritmo e densidade: a partir de C1, propor e testar duração ativa de referência 25/35/45 s (105 s), populações iniciais candidatas First 12/18/24=54, A 15/22/30=67, B 16/24/32=72. Hipóteses, não valores finais; testar primeiro mudanças de cadência, depois população/duração, comparar baseline. Pulsos menores, evitar longos vazios e saturação, manter intervalos e escolha. Não impor picos artificiais. Aceite F5 antes de C3.
- C3 — economia intrapartida e combate: medir oportunidades de uso de mão, energia, pressão, contribuição e sobrevivência; ajustar apenas parâmetros comprovadamente necessários, uma família por vez. Preservar regras de energia por eliminação, limites/gates, independência ATK SPD/CDR e recovery 0,5 s. Sem mudanças de metaeconomia, saves, novas cartas ou ultimates. Ajustes de atributos globais exigem justificativa e aprovação específica. Varkhan calibrado por último, sem novos golpes.
- C4 — consolidação: comparar baseline/candidato com mesma configuração e roteiros; registrar resultados e parâmetros finais, F5 para experiência orgânica, manter testes focais e regressões de persistência/recompensa. Não iniciar 12.5D sem aceite.

Critérios qualitativos: primeira fase acessível sem grind, rotas seguintes vencíveis com decisões competentes sem exigir classe específica, uso de cartas e reposicionamento com benefício observável, ausência de períodos mortos prolongados, derrota compreensível, pressão crescente sem picos injustos, Varkhan legível. Não fixar taxa de vitória estatística com amostra pequena. Métricas: tempo real/ativo, admitidos/skipped, pico, HP, energia, cartas, baixas, resultado; zero descartes nos roteiros de referência e nenhuma regressão de transição/recompensa. Limite 30 s por processo automatizado quando aplicável (acelerar simulação sem alterar regras; sessões manuais não limitadas). Sem certificação 500/60 FPS neste gate. Nenhum runtime alterado no planejamento.


## Plano de implementação das cartas de campo
CARDS-01 aprovada pelo desenvolvedor no F5 em 2026-12-20. CARDS-02 e CARDS-03 implementadas e aguardando validação manual no Hero Lab. A aba Teste de Cartas disponibiliza as 70 cartas e o AOE Circle Loop substitui a prévia desenhada. CARDS-04 segue planejada, com início condicionado a aceite e autorização explícita. [Plano oficial](card-implementation-plan.md) · [Relatório CARDS-01](reports/cards-01.md) · [Relatório CARDS-02](reports/cards-02.md) · [Relatório CARDS-03](reports/cards-03.md)
