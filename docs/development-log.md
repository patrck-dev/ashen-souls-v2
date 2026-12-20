# Registro de desenvolvimento — Ashen Souls V2

**Aceite visual — 19/12/2026:** [Field Skills Lab](https://codex-game-studio.vercel.app/ashen-souls/field-skills/) aprovado pelo desenvolvedor. [Catálogo técnico consolidado](https://github.com/patrck-dev/ashen-souls-v2/blob/main/docs/thematic-card-field-skills.md) substitui propostas anteriores de conteúdo visual. 70 cartas atuais; cinco por classe não é exigência futura. Balanceamento, IDs/desbloqueios, integração e testes Godot pendentes; nenhum avanço operacional ou migração autorizado por este aceite.


## Retomada na V2-12

O desenvolvedor aprovou a V2-11 no escopo revisado de Varkhan e Ember Crown. A base local `main`, `origin/main` e a `main` do GitHub coincidem em `5824359`. O próximo gate é o aceite do planejamento da V2-12.1.

A expansão foi subdividida em V2-12.1 a V2-12.9 no [plano](development-plan.md). A auditoria confirmou os 14 perfis e as 28 ações em recursos da V1, com lacunas de execução concentradas em projéteis, suporte, pulsos e seleção de alvos. A V2 ainda não possui Hero Lab. O [diagnóstico e proposta](reports/v2-12-1-plan.md) define o executor compartilhado, o laboratório sem persistência e os critérios de aceite. O trabalho desta rodada foi documental.

### V2-12.1 — Hero Combat e Hero Lab

Após aprovação do planejamento, as 28 ações passaram pelo teste dirigido com o executor compartilhado. O Laboratório de Heróis abre pelo F5, permite selecionar classe e nível, gerar inimigos, testar Básico e Primary separadamente e reiniciar sem sair do jogo. A equipe manteve a lógica de partida, os coeficientes dos recursos e o perfil de testes isolado. [Relatório e matriz](reports/v2-12-1.md)

A V2-12.1 aguarda avaliação pelo F5. A V2-12.2 ainda não começou.

O desenvolvedor autorizou o avanço após a V2-12.1. O próximo trabalho é a V2-12.2, com o catálogo temático e sua integração à Coleção e às partidas.

### V2-12.2 — Cartas temáticas

Foram integradas 70 cartas em português e inglês, cinco por classe, usando as famílias existentes de dano em área, cura de herói e reparo de torre. A Coleção exibe progresso, filtros e detalhes das cartas descobertas. A preparação de fase e as ofertas de combate consultam o mesmo catálogo e seguem as regras de acesso temporário, desbloqueio permanente e custo.

O teste direcionado percorreu a entrada normal do jogo, exerceu as 70 cartas no executor de batalha e verificou desbloqueios com um perfil isolado. A Coleção também foi renderizada em português em uma janela de 1600 × 900. A [implementação e as pendências de conteúdo](reports/v2-12-2.md) estão disponíveis para aceite pelo F5. A próxima etapa planejada é a V2-12.3, Hero Mastery e Ultimate.

## Estado atual

**V2-06 — World & Stage Progression.** Implementação inicial publicada; aguarda testes manuais e aceite. F5 abre o mapa com revelação por vitória e três fases jogáveis. A V2-05 teve avanço autorizado pelo desenvolvedor. As descrições abaixo referem-se à arena reutilizada.

O F5 abre em janela de **1600 × 900**, com referência lógica de 1280 × 720 e expansão conforme a proporção da janela. O Knight e a torre enfrentam 39 inimigos distribuídos em três ondas. Arraste o Knight para um ponto livre para reposicioná-lo. Use **Reiniciar** para repetir a fase.

O playtest da V2-02 também recebeu as duas barras sobre o herói que existiam na V1. A superior mostra a vida e a inferior, em dourado, mostra a recarga da habilidade especial. As barras acompanham o reposicionamento e desaparecem na morte.

Na V2-03, as baixas alimentam a energia exibida abaixo à esquerda. Arraste uma carta da mão para um alvo compatível. Use Esc para cancelar. Escolha uma de três cartas em cada intervalo.

Na V2-04, a fase começa só com Knight e comporta até três classes únicas. O painel lateral mostra as vagas, o nível e a vida dos heróis. Entre ondas, escolha cartas de recrutamento, evolução ou retorno conforme a formação.

Após revisão pelo F5, a seleção voltou a usar as cartas ilustradas da V1. A apresentação recupera o verso, a virada, o destaque e o Ashen Burn da escolha. A mão exibe versões compactas e conserva os textos e custos da V2.

Na revisão do depurador, foram corrigidos os 17 avisos de GDScript da sessão anterior e duas conversões implícitas encontradas nos testes. A análise dos 46 scripts passou com os avisos padrão do GDScript tratados como erros em uma cópia temporária. A suíte e o playtest renderizado com `--debug` emitiram `GODOT_SMOKE_OK`, sem avisos ou erros do Godot na execução verificada.

Correção `fef8cda`: `RunLedger.totals()` retorna contadores zerados quando o diretório isolado ainda não existe, evitando erro na primeira abertura. Reportado pelo desenvolvedor no F5; reteste pendente.

## Histórico

| Etapa | Entrega e evidências | Situação |
| --- | --- | --- |
| **V2-00 — Foundation & Selective Migration** | Fundação independente, núcleo Lightweight Enemy System da V1 e recursos das 14 classes. Proveniência de 101 PNGs conferida. Importação, smoke e playtest renderizado passaram. [Relatório](reports/v2-00.md) · [Manifesto](asset-provenance.md) | Validada. Fundação registrada no commit local `faf4d19`. |
| **V2-01 — Combat Core** | Knight com básico multi-alvo e Sonic Boom em cooldown independente, reposicionamento com recuperação de 0,5 s, torre com projéteis e integração de dano e morte. Playtest renderizado em 1600 × 900. [Relatório](reports/v2-01.md) | Concluída. Commit `1c102f0`. |
| **V2-02 — Wave Director** | Três ondas configuráveis, entradas pelo topo e laterais, HUD segmentada, regeneração de HP e limpeza final. O teste admitiu 39 inimigos, fez dois intervalos e registrou uma vitória. [Relatório](reports/v2-02.md) | Concluída. Prosseguimento autorizado para V2-03. |
| **V2-03 — Energy & Cards** | Energia por baixas, seleção de uma entre três cartas, mão, substituição, arraste, validação de alvo e consumo. [Relatório](reports/v2-03.md) | Concluída. Prosseguimento autorizado para V2-04. |
| **V2-04 — Hero Composition** | Até três classes únicas, evolução até 5, morte com vaga reservada, retorno no nível conquistado e invocações exclusivas do Necromante. [Relatório](reports/v2-04.md) | Implementada e testada; avanço autorizado para V2-05. |
| **V2-05 — Vertical Slice** | Primeira fase completa, preparação, resultados e persistência inicial de recompensas. | Avanço autorizado para V2-06. [Relatório](reports/v2-05.md) |
| **V2-06 — World & Stage Progression** | Mapa nativo, descoberta por vitória, três fases e gate de chefe provisório. [Relatório](reports/v2-06.md) | Implementação inicial publicada; testes locais pendentes. |

A meta de 500 inimigos simultâneos a 60 FPS em combate completo segue pendente de medição.

## Manutenção

Após a integração de `codex/v2-00` na `main`, o desenvolvimento da V2 segue exclusivamente na branch `main`. O merge foi verificado no GitHub e o commit `96dec67` passou na importação e nos cinco testes de cena em uma cópia limpa. A V2-05 parte dessa linha de trabalho. [Main no GitHub](https://github.com/patrck-dev/ashen-souls-v2/tree/main)

Atualizar o estado atual e o histórico a cada entrega, teste relevante ou aceite. Registrar o resultado verificável, as pendências e a próxima etapa. Usar os relatórios de etapa para os detalhes técnicos.

[Plano operacional](development-plan.md) · [Central oficial da V2](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/)

## V2-06 — Revisão estrutural de interface

**UI estrutural de alta fidelidade, gráfica de baixa fidelidade:** planejar desde a primeira implementação a diagramação próxima da final, hierarquia, dimensões, navegação, seleção, foco de teclado, hover, clique, estados bloqueados/concluídos, feedback e retorno/cancelamento. Usar Containers, Theme e StyleBoxFlat compartilhados, geometria simples, cores sólidas, tipografia e transições leves; sem novas imagens, texturas, molduras ou ornamentação de interface. Preservar assets de gameplay e apresentações já aprovadas. Referência estrutural: screens.html e guided-experience.html V2. Validar em 1280×720, 1600×900 e janela mínima; não antecipar funcionalidades futuras nem substituir layout por listas de debug. O acabamento posterior deve trocar a camada visual sem reconstruir fluxos. Cada gate inclui revisão visual e interativa.

Mapa, preparação e resultados revisados; HUD/cartas preservados, revisão estrutural pendente. Teste manual F5 pendente. Ver relatório V2-06.

### Referência de navegação V1

Referência somente leitura: `scripts/session/sanctuary_flow.gd` e `scenes/ui/sanctuary_home.tscn`. V2 adapta cabeçalho, aba World Map, quadros e fade de conteúdo de 0,24 s; nós circulares com hover, seleção, conclusão e detalhes laterais. Sem importar imagens ou sistemas legados. Abas futuras, crossfade completo entre abas e bloqueio de entrada durante troca ainda pendentes. Commits f066e5c e 5385520; reteste F5 pendente.

# V2-07 — Collection

Implementação parcial publicada. Navegação World Map / Collection, 14 classes × 5 slots, filtros, painel de detalhes e localização. Slot I inicial por regra de design, II–V ocultos quanto ao conteúdo. Cleave existente exibido como referência provisória do Knight I; combate e loadout preservados. Não há novos efeitos nem recompensas fictícias. Ainda pendentes: catálogo temático aprovado, integração de desbloqueio permanente II–V com fases correspondentes, pool temporário do protagonista e validação de uso. A V2-06 teve continuidade autorizada com ressalva visual. Sem execução local. Gate V2-07 permanece aberto.

Teste manual do desenvolvedor: Collection abriu, seleção de classe e slot IV visíveis. Identificadas chaves de localização expostas para dez classes; corrigidas em EN/PT-BR nos commits 8184896 e b81330e. Reteste pendente. Aceite visual parcial não encerra o gate funcional: desbloqueios II–V e pool temporário ainda pendentes.

### Integração funcional de referência

Localização validada pelo print do desenvolvedor. Catálogo central `collection_catalog.gd` deriva desbloqueios cumulativos Knight I–III das vitórias nas três fases existentes, inclusive registros anteriores, sem migração. Collection usa contagem e filtros derivados, seleção de classe persistente na tela e oculta detalhes bloqueados. Knight I–III reutilizam Cleave, Aid e Repair como associações provisórias; protagonista tem acesso temporário às três definições reais, sem desbloqueio permanente automático. Loadout duplicado por partida; demais classes e ranks IV–V permanecem placeholders até conteúdo correspondente. Recrutas ainda não possuem cartas temáticas implementadas. Sem execução local. Testar contagem 14–16, derrota sem desbloqueio, replay sem duplicação, filtros e uso das cartas existentes. Commits 67faa86, cd57ef6, 26d4a20. Gate V2-07 aguarda validação.

Correção após F5: conflito de constante herdada `Catalog` em `vertical_slice_battle.gd`, renomeada para `CollectionCatalog` no commit `8eca485`. Reteste local pendente; nenhuma alteração de mecânica ou save.

# V2-08 — Hero Mastery

Implementação inicial de subset publicada; V2-07 teve continuidade autorizada após correção do parser. Não houve execução local.

- Aba Heroes com 14 classes, saldo líquido de Hero Souls, pontos e ranks Awakened/Adept/Veteran (0/3/8).
- Attack +2% e Vitality +4% por nível, cinco níveis, custos 10/20/35/55/80 conforme design. Compras sequenciais persistidas como registros imutáveis no ledger isolado, ID por classe/categoria/nível; saldo derivado das recompensas menos custos. Sem migração.
- Snapshot por partida aplicado no spawn/recrutamento/revive via AttributeResolver; multiplicadores combinados com nível da partida. Cenas de teste mantêm mastery vazio. Sem alterações de cooldown ou summons.
- Quatro categorias restantes, ranks Elite/Ascended e ultimates pendentes; subset deliberado. Sem concorrência multi-instância suportada. Recompensa atual de 1 Soul/vitória exige dez vitórias para primeira compra; não alterar economia sem aprovação.
- Teste F5: abrir Heroes, verificar saldos por classe, compra bloqueada sem saldo, comprar com saldo legítimo, verificar débito e persistência após reiniciar; conferir HP/ataque antes/depois em mesma fase e nível, inclusive recruta/revive. Testes de idempotência e regressão ainda pendentes. Não modificar saves manualmente.
- Gate: validar subset antes de V2-09. Commits de implementação até c4294b0.

## Revisão de fidelidade estrutural — screens.html

Referência obrigatória: https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html (seções World Map, Collection, Heroes). Preservar diagramação, proporções, navegação, estados e fluxos; substituir somente decoração por geometria. Collection agora tem visão geral, contagem por classe, galeria vertical de cartas e diálogo de detalhes; Heroes tem roster, perfil central e melhorias à direita com categorias pendentes desativadas; mapa tem composição radial de referência, posições responsivas e legenda. Shell mais compacto. Sem novas imagens ou alterações de combate/save. Ainda pendentes zoom/pan e filtros do mapa, filtros de custo/tipo da coleção, atributos/habilidades/arsenal do perfil e fidelidade visual em runtime. Não copiar dados simulados do HTML. Revisão parcial publicada, reteste F5 antes de V2-09. Commits até d902e53.

# V2-09 — Global Mastery

Subset publicado, aguardando F5. Economia aprovada: 20 Ashes por vitória nova, custo inicial 20, sem coleta durante combate. Vitórias antigas não recebem crédito retroativo (decisão conservadora, sem migração). Cinco nós em quatro categorias, centro gratuito, quatro rotas iniciais e ataque da torre dependente de HP. Mão 3→4, energia 3→4, Essence 4→3, HP e ataque da torre +5%. Valores provisórios. Ledger isolado registra compras por ID e saldo líquido; snapshot por partida, sem alterar Hero Souls. Gate do chefe lê energia permanente, combate de chefe ainda indisponível. UI geométrica baseada em screens.html, resumo, constelação e painel de compra; legenda e expansão de rotas pendentes. Sem execução local. Testar vitória +20, derrota +0, compra e débito, bloqueio por saldo e pré-requisito, persistência, efeitos na arena e requisito de chefe. V2-08 continuidade autorizada, sem confirmação quantitativa de efeitos. Parar antes de V2-10.

# V2-10 — Bestiary

V2-09 aceita pelo desenvolvedor após correção Skin → PrototypeTheme (9152cd4). V2-10 subset publicado, aguardando F5.

- Catálogo real de três espécies elegíveis: Goblin Warrior, Goblin Archer, Skeleton Warrior. Descoberta no primeiro abate; contagem derivada do ledger idempotente existente, inclusive derrotas registradas. Sem migração ou moeda nova.
- Marcos provisórios conforme design: 100/250/500, bônus acumulados 0,5/1/2%. Associação provisória: Warrior ataque de heróis, Archer ataque da torre, Skeleton HP da torre. Snapshot no início da partida; heróis via AttributeResolver, torre combina multiplicadores existentes; invocações não recebem bônus direto duplicado.
- Aba Bestiary conforme screens.html: resumo, roster, perfil, progressão; placeholder geométrico, nomes ocultos até descoberta. Sem Find on Map, sprites ou descrição final nesta etapa.
- Testar F5, descoberta, contagem após vitória e derrota, persistência, marcos e efeito real, ausência de duplicação ao reabrir. Sem execução local; não editar saves reais. Abandono não registra abates no fluxo atual. Parar antes de V2-11.

### Ajuste aprovado — progressão sequencial do Bestiary
Cada rank exige abates adicionais: I 100, II 250, III 500; totais acumulados 100/350/850. UI e bônus usam o mesmo cálculo stage_progress. Abates históricos preservados; ranks e bônus derivados recalculados pelos novos limites (podem diminuir). Casos de fronteira esperados: 28→28/0/0; 100→100/0/0; 101→100/1/0; 350→100/250/0; 850→100/250/500. Sem execução Godot; aguarda F5.

## V2-11 — Diretriz de migração dos chefes V1
O desenvolvedor determinou preservar os nove chefes V1 e sua ordem de poder, em vez de inventar novo catálogo. Fontes runtime V1 main: scripts/combat/lesser_boss_spec.gd, greater_boss_spec.gd, supreme_boss_spec.gd, demon_lord_spec.gd e boss.gd. Ordem: Varkhan (150 HP/1.5 ATK), Ghorvak (165/1.8), Morghast (180/2), Zyrax (360/2.2), Dolmorr (375/2.6), Nethrion (390/2.8), Aureth (600/3), Thal'Zerath (650/3.2), Demon Lord (1200/3.5). Preservar identidade, especiais, cadências, avisos, recovery, alcance, velocidade, arte e escala; valores V1 são baseline, não validação de equilíbrio V2. Migrar seletivamente para arquitetura V2, sem reintroduzir sistemas legados. Nove chefes no catálogo e implementação incremental; distribuição dos gates de profundidade e relíquias exclusivas ainda requer definição. V2-10 aceita após ajuste sequencial. Nenhum runtime de boss alterado neste registro.

### V2-11 — Gates e capacidade de energia
Distribuição aprovada: I Varkhan (4), II Ghorvak/Morghast (5), III Zyrax/Dolmorr (6), IV Nethrion/Aureth (7), V Thal'Zerath/Demon Lord (8). Catálogo registra profundidade e requisito. Global Mastery possui cinco compras sequenciais +1 energia, 20 Ashes cada (custo provisório estendido do nó inicial), total 100 Ashes; ID original preservado. Gate existente consulta Varkhan no catálogo, permanece não jogável. Demais nós de chefes, runtime, especiais, assets e relíquias pendentes. Sem execução Godot. Validar compras e layout antes de continuar. Commits 94ca999, fd7e4d7, 106e6be, 4135ada.


# V2-11 — Varkhan reference

First provisional playable boss route published. Existing gate uses permanent energy >=4, clones PathB waves with distinct boss_varkhan stage ID, admits Varkhan before cleanup victory, retries blocked spawn. Uses existing target-compatible enemy actor with boss species and V1 base stats; no changes to common enemy loop. Provisional rectangular cleave warning 1.5s, damage 2, length 100 width 80, 9s cooldown; targets heroes, not tower, no dedicated recovery or movement lock yet. Not full V1 boss behavior. Existing Varkhan asset reused; frame alignment unverified. Boss excluded from Bestiary by default. Knight-only reference remains; other eight bosses, dedicated boss runtime, full special fidelity, free protagonist and relics pending. F5 manual validation required; no local execution. Test gate at 3/4 energy, complete waves, boss spawns before victory, dodge warning, kill boss, result persists. No relic reward yet. No claim of full V2-11 completion.

### V2-11 — Escopo revisado pelo desenvolvedor
Somente Varkhan será jogável nesta etapa, complementando as primeiras fases do World. Os outros oito chefes terão nós demonstrativos não jogáveis, sujeitos à revelação progressiva, preservando catálogo, hierarquia, profundidade e gates aprovados. Implementação de seus confrontos e mecânicas individuais fica para V2-12 Content Expansion. V2-11 mantém sistema de relíquias e primeira recompensa exclusiva. Não expandir o runtime dos demais chefes nesta etapa.

### V2-11 — Handoff para validação local / Codex
Implementação de referência publicada: Varkhan com barra de HP e intervalo de recovery do especial (sem bloqueio integral de movimento/ataque básico); oito nós demonstrativos não jogáveis, revelação por vizinhos (após Varkhan somente Ghorvak é revelado); escolha das 14 classes na preparação de boss; Ember Crown como recompensa exclusiva derivada da primeira vitória persistida, equipamento em ConfigFile isolado, três slots visuais (somente uma relíquia existente), primeira carta válida gratuita com HUD e validação de drag. Sem recompensa duplicada; derrota não desbloqueia. EN/PT adicionados. Cartas temáticas ainda só Knight; demais protagonistas podem iniciar sem cartas, expansão pendente. UI simplificada, filtro All/Essence equivalente por existir uma única relíquia. Valores e arte do boss ainda exigem validação. Nenhuma execução Godot realizada. Não marcar aprovado nem iniciar V2-12 automaticamente. Gate manual: F5, energia 3/4, vitória Varkhan, revelação Ghorvak bloqueado, recompensa única, equipar/desequipar e reiniciar, primeira carta válida gratuita e segunda com custo, cancelar drag não consome benefício, derrota não concede relíquia, seleção de protagonista e revive. Conferir layout e parser. V2-12 será conduzida pelo desenvolvedor no Codex após validação deste gate. Commit de integração f64a62b e correções até d654f2d.

### Correção de resultados V2-11
Teste manual do desenvolvedor confirmou tela de vitória com Ember Crown e equipamento visível; detectou overflow vertical ocultando saída. Resultados reorganizados em três colunas, conteúdo rolável, status de persistência e retorno/retry no rodapé externo; Esc retorna somente após save bem-sucedido. EN/PT adicionados. Commits 04cfc17, 5d2cc42, aea2d9a. Revalidar F5 em vitória/derrota e resolução menor. Sem alteração de economia, saves ou combate. V2-12 não iniciada.

## V2-12.3A — Hero Mastery
V2-12.2 aprovada pelo desenvolvedor. Seis categorias, gates Adept, ranks até Ascended, UI rolável e modificadores no resolver publicados. Skill Power escala dano Primary e magnitude de suporte, sem duração; efeito de invocação Necromancer ainda pendente de definição. Attack Range apenas básico; Skill Recovery apenas Primary. Ultimate não implementada. Sem execução Godot nesta rodada; validar F5 e efeitos antes do aceite.

### V2-12.3B — Ultimate adiada pelo desenvolvedor
Placeholder informativo localizado em Heroes para todas as classes; sem lógica de combate. Análise individual de VFX e aprovação de cada Ultimate necessárias antes da implementação. Nenhuma alteração de save ou combate. F5 pendente.

## V2-12.4A — Catálogo de inimigos
30 comuns da V1, 27 PNGs originais adicionados, atributos preservados, catálogo ordenado por nível, Hero Lab usa catálogo ampliado. Ondas existentes preservam a sequência das três espécies originais. Bestiary com lista rolável, retrato após descoberta e progressão existente; bônus das 27 novas espécies pendentes de distribuição aprovada. Sem execução Godot; validar F5 antes do aceite. Ultimates permanecem adiadas.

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

## 2026-12-19 — Development Hub e gate documental obrigatório
Publicado https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/development-hub.html no repositório central (8b5a670); handoff sincronizado (99b4dfc), plano operacional atualizado (ab5f5cd) e espelho central sincronizado (d3b80e9, mesmo blob). README central aponta para o hub. A cada passo, atualizar plano, diário, handoff e documentos técnicos afetados, sincronizar espelho e verificar publicação antes de concluir. R01.3 permanece em andamento: Noto Sans aprovada, validação F6 pendente; não avançar R01.4 sem aceite. Alteração exclusivamente documental; sem execução Godot ou validação visual do HTML publicado.

## 2026-12-19 — Hub transferido para o repositório V2
Entrada canônica: https://github.com/patrck-dev/ashen-souls-v2/blob/main/docs/development-hub.html (f63ee71). Links operacionais atualizados; página central anterior passa a apontar para a nova localização. Sem alterações no runtime ou gate de desenvolvimento. Renderização via GitHub Pages não verificada.

## 2026-12-19 — Eliminação de duplicatas documentais
Removidos `ashen-souls/V2/development-plan.md` e `development-hub.html` do codex-game-studio (commits 5853d5f e 218d610). README, design.md e gdd.html apontam para o plano canônico em `ashen-souls-v2/docs/`. Documentos exclusivos preservados. Não manter espelhos operacionais. Sem alterações no runtime.


### 2026-12-19 — V2-UI-R01.3 geometric frames
SVG frame sources and native theme styles prepared; isolated lab updated for selected, locked and secondary panel. Runtime validation pending (F6). No gameplay or save changes.

## 2026-12-19 — R01.3: refinamento de controles
Refinamento de componentes: popup do select com fundo sólido opaco; destaque de item sutil, sem reutilizar a moldura externa do select; indicador de seleção dedicado. Abas NavTab com SVGs próprios, chanfros superiores, base reta, destaque dourado superior no estado ativo e altura alvo de 44 px. Commit das abas: 1d66bfea. A conexão com o painel de conteúdo fica para o App Shell. Validação visual da última revisão e aceite integral de R01.3 pendentes; não avançar R01.4.

## Aceite visual R01.3 e próximo gate
2026-12-19 — Desenvolvedor aprovou visualmente a revisão R01.3 do Design System. Baseline visual aceita; validação técnica completa nas três resoluções, foco, localização e cobertura dos componentes não comprovada integralmente. Próxima etapa proposta: R01.4 App Shell, integrado inicialmente ao World Map existente, sem alterar topologia, gameplay ou saves; preservar fallback legado. Aguardar autorização de execução. Refinamentos de componentes complementares sob demanda nas telas reais; manter pendências de validação para R01.5.

## 2026-12-19 — App Shell R01.4
R01.4 — primeira integração publicada: cena editável scenes/ui/shell/app_shell.tscn, Theme aprovado, navegação com seis destinos existentes, slot de conteúdo e rodapé; World Map reutiliza lógica e dados existentes, demais telas permanecem legadas. Fallback por argumento de usuário --legacy-ui (após -- na linha de comando). Validação local F5 pendente: mapa, seleção/preparação, navegação ida/volta, Hero Lab, resoluções e fallback. Sem alteração de saves, combate ou topologia. Não avançar R01.5 sem aceite.

## V2-UI-R01.5 — Validação integrada da fundação visual

O App Shell e o Design System passaram na matriz renderizada de 1280×720, 1600×900 e 1920×1080 em EN e PT-BR. O teste com perfil isolado percorreu navegação, seleção, preparação, retorno, Hero Lab e popup. Foram corrigidos o foco de retorno e a ação de preparação no fallback. A suíte de smoke passou. O [relatório](reports/v2-ui-r01-5.md) registra a comparação com os demos e o roteiro de aceite pelo F5. A etapa aguarda aprovação visual. R02 não iniciada.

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

### Collection — Foco do modal
Removido foco inicial do botão Fechar, preservando Esc e restauração do foco anterior. Commit d0e6a26. Conferência visual pendente.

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


## V2-12.5A — Consolidação da fundação (19/12/2026)

- Auditoria estática parcial: `run_ledger.gd`, `hero_mastery.gd`, `tests/wave_smoke.gd` e `tests/foundation_smoke.gd`.
- Corrigida a leitura das seis categorias de Hero Mastery no ledger (commit `5d9fe7bf9f2311bbe8f85c009c5ecf742ff9e37f`); sem migração de saves ou alteração de balanceamento.
- Testes Godot não executados: ambiente sem executável Godot e sem acesso Git direto. Validar em perfil isolado: compra/releitura das seis categorias, saldo, limites e efeitos reais; Bestiary nos limiares cumulativos 100/350/850, idempotência, bônus, hordas e Varkhan. Reutilizar smokes existentes quando aplicáveis.
- Gate aberto: V2-12.4B e V2-12.5A não encerradas; não avançar para V2-12.5B sem evidência e aceite.

### Validação técnica local — 20/12/2026

- A main foi conferida após atualização de origin. A baseline é `464a962` e inclui a correção `5d9fe7b` das seis categorias de Hero Mastery. A validação usa o Godot 4.7.2, perfis temporários em APPDATA e limite de 30 s por processo.
- Hero Mastery: 30 compras persistidas do nível 1 ao 5 nas seis categorias. Custos de 10/20/35/55/80, saldo por herói, rejeição por falta de saldo, pré-requisito de três pontos e teto de nível conferidos. A arena leu os níveis do ledger e aplicou os modificadores a HP, dano, cadência, alcance, recuperação e potência da habilidade.
- Bestiary: limites cumulativos de 100/350/850, contabilização na derrota e na vitória, exclusão de Varkhan, idempotência da transação e aplicação dos três atributos em combate. O teste combina o bônus de espécie original com o bônus de meia taxa.
- Inimigos: 30 comuns instanciados com seus atributos de catálogo, sendo 21 corpo a corpo e 9 à distância. A amostra verificou alcance, aproximação, alvo, dano e cooldown. Os testes existentes cobrem colisão mútua, invalidação lógica e Ashen Fade.
- Hordas: 39 admissões e dois intervalos no smoke inicial. Os caminhos A e B preservaram 47 e 52 admissões na simulação do cronograma. Na arena oficial, a rota de Varkhan exercitou 52 admissões, dois intervalos com escolha, limpeza final, aviso e dano do golpe, vitória e desbloqueio da Coroa de Brasa. O resultado concedeu 20 cinzas e uma alma do Cavaleiro uma única vez. A derrota registrou a baixa elegível e concedeu zero cinzas e almas.
- Reprodução: `python tools/validate.py`. O F5 do projeto V2 continua abrindo o menu oficial. A rodada renderizada usa a mesma cena principal e automatiza as escolhas e baixas para isolar as transições.

## Aceite V2-12.4B / V2-12.5A

Desenvolvedor aprovou validação manual F5. Codex reportou oito smokes aprovados, 30 espécies, 30 compras persistidas nas seis categorias, Bestiary 100/350/850, idempotência, 39 admissões na fase inicial e 52 na rota Varkhan, dois intervalos, vitória/derrota e recompensa única. Perfis descartáveis e saves reais preservados. Evidências reportadas pelo Codex; não reexecutadas nesta sessão. Encerradas V2-12.4B e V2-12.5A. Planejamento V2-12.5B registrado no development-plan.md; implementação aguarda autorização. Nenhum runtime alterado nesta rodada.

## V2-12.5B — Composição implementada, validação pendente

Entradas com species_id explícito, fallback legado, aviso de admissões perdidas. Mantidos tempos, setores, totais 39/47/52 e atributos. Smoke ampliado para espécie real na primeira fase e determinismo incluindo ID. Nenhum teste Godot executado nesta sessão. Validar três rotas, accepted/skipped, pico simultâneo, intervalos, cartas e Varkhan em perfil isolado antes do aceite. Sem avanço 12.5C.

| Fase | Horda | Segundo | Setor | Espécie | Quantidade |
|---|---:|---:|---|---|---:|
| first_stage | 1 | 0.0 | TOP | goblin_warrior | 5 |
| first_stage | 1 | 6.0 | LEFT | goblin_warrior | 4 |
| first_stage | 2 | 0.0 | RIGHT | goblin_warrior | 5 |
| first_stage | 2 | 6.0 | TOP | goblin_archer | 4 |
| first_stage | 2 | 6.0 | LEFT | goblin_warrior | 4 |
| first_stage | 3 | 0.0 | LEFT | skeleton_warrior | 5 |
| first_stage | 3 | 0.0 | RIGHT | goblin_archer | 5 |
| first_stage | 3 | 7.0 | TOP | goblin_warrior | 7 |
| knight_path_a | 1 | 0.0 | TOP | skeleton_warrior | 6 |
| knight_path_a | 1 | 6.0 | LEFT | goblin_warrior | 5 |
| knight_path_a | 2 | 0.0 | RIGHT | skeleton_warrior | 6 |
| knight_path_a | 2 | 6.0 | TOP | spiked_toad | 5 |
| knight_path_a | 2 | 6.0 | LEFT | goblin_warrior | 5 |
| knight_path_a | 3 | 0.0 | LEFT | skeleton_warrior | 6 |
| knight_path_a | 3 | 0.0 | RIGHT | goblin_archer | 6 |
| knight_path_a | 3 | 7.0 | TOP | spiked_toad | 8 |
| knight_path_b | 1 | 0.0 | TOP | goblin_warrior | 7 |
| knight_path_b | 1 | 6.0 | LEFT | werewolf | 5 |
| knight_path_b | 2 | 0.0 | RIGHT | goblin_assassin | 7 |
| knight_path_b | 2 | 6.0 | TOP | goblin_archer | 5 |
| knight_path_b | 2 | 6.0 | LEFT | werewolf | 5 |
| knight_path_b | 3 | 0.0 | LEFT | kobold_archer | 7 |
| knight_path_b | 3 | 0.0 | RIGHT | goblin_assassin | 7 |
| knight_path_b | 3 | 7.0 | TOP | skeleton_warrior | 9 |

### Validação técnica local — 20/12/2026

A main foi sincronizada com origin no commit `48f7beb`. O teste conferiu as 24 entradas da matriz acima e repetiu cada fase duas vezes na arena oficial a 60 ticks/s. As duas rodadas por fase tiveram a mesma ordem, instante e posição das admissões, o mesmo pico de inimigos vivos e o mesmo desfecho. Os setores TOP, LEFT e RIGHT corresponderam à matriz, e o maior atraso entre o instante configurado e a admissão foi de 0,150 s em cada fase.

| Fase | Admitidos | Descartados | Pico simultâneo | Desfecho do roteiro |
|---|---:|---:|---:|---|
| First Stage | 39 | 0 | 17 | Vitória após a limpeza |
| Knight Path A | 47 | 0 | 24 | Derrota por queda da torre |
| Knight Path B | 52 | 0 | 21 | Derrota por queda da torre |

- O roteiro usou o Cavaleiro inicial, escolheu a primeira oferta nos dois intervalos de 4 s de cada fase e deixou o combate agir automaticamente, sem jogar cartas da mão. Conferiu o bloqueio durante a escolha pendente, a entrada da carta na mão e a retomada da horda. Os picos pertencem a esse roteiro.
- Varkhan: o smoke integrado confirmou o requisito de quatro pontos de energia, a mesma composição de Knight Path B, 52 admissões, zero descartes, dois intervalos, entrada do chefe antes da vitória, aviso e dano do golpe e crédito único das recompensas. Essa rodada controlou as baixas para isolar o encontro final.
- Correções restritas aos testes: o contador do smoke de ondas passou a incrementar por espécie e a incluir inimigos admitidos antes da conexão do observador. A expectativa do smoke de Varkhan passou da rotação legada para a distribuição publicada. A matriz ganhou verificação de setores, instantes, contagens e determinismo no fluxo de combate, sem alteração de dados ou balanceamento.
- Reprodução com `python tools/validate.py`, perfil descartável por processo e limite de 30 s por execução. A cena principal abriu em janela a 1280 × 720 e segue disponível pelo F5. O smoke renderizado da primeira fase passou e a captura do primeiro intervalo foi inspecionada. A V2-12.5B aguarda aceite do desenvolvedor.

## Aceite V2-12.5B

Desenvolvedor aprovou encerramento. Codex reportou 138 admissões, zero descartes, picos 17/24/21, atraso máximo 150 ms, nove smokes e primeira fase renderizada aprovados; vitória/derrota/derrota no roteiro sem uso da mão, Varkhan validado controladamente. Evidências reportadas, não reexecutadas. V2-12.5C planejada no development-plan.md, aguardando autorização. Nenhum runtime alterado.

## V2-12.5C1 — Instrumentação inicial

Telemetria opt-in via `--gameplay-baseline` após `--`: linha JSON GAMEPLAY_BASELINE ao fim da partida, sem alterar resultado persistido. Contadores de energia, essência descartada no teto, cartas efetivamente usadas, HP, baixas, admissões, pico amostrado por tick, duração ativa e tempo ativo sem inimigos. Tempo de escolha mede apenas bloqueio após intervalo; duração real e decisões/reposicionamentos devem ser registrados pelo roteiro. Pico amostrado pode subestimar eventos intratick. Nenhuma alteração de balanceamento. Runtime e coleta comparativa pendentes no Codex local; não avançar C2.

### V2-12.5C1 — Validação local e método

A main foi sincronizada em `e1c25ca`. O diagnóstico usa a arena oficial a 60 ticks/s, viewport lógico de 1280 × 720, um perfil vazio por processo e a seed 12501. O jogo inicia com 1 de energia, limite 3, conversão de 4 essências por energia e sem melhorias permanentes. O roteiro usa o mesmo seletor de cartas, a validação de alvos, a aplicação de cartas e o reposicionamento da arena. Não altera HP, energia, atributos, baixas ou relógio de simulação.

- **Passivo:** primeira oferta disponível, substituição da primeira carta se necessário, sem jogar cartas ou mover heróis.
- **Ativo:** prioriza recrutas e permite reviver quando ofertado. Usa cartas de dano em concentrações ou alvos elimináveis, cura quando há dano suficiente e coloca recrutas nas posições legais mais próximas da torre, na ordem fixa do roteiro.
- **Tático:** mesma política de cartas. Reposiciona o protagonista quando um inimigo está perto da torre e longe do herói, com nova avaliação a cada 0,2 s e pelo menos 3 s entre reposicionamentos. Evita interromper uma ação do protagonista.

O roteiro espera 0,5 s após o countdown de cada intervalo antes de confirmar. O tempo ativo cobre apenas as hordas. O tempo de combate soma hordas, countdowns e limpeza. A espera bloqueada é medida separadamente e se soma ao tempo de combate para obter o total jogável. O tempo de relógio mede a execução acelerada no computador. Os trechos vazios registram o início, fim e fase em ticks e excluem a espera bloqueada.

O JSON `GAMEPLAY_BASELINE` continua opt-in e preserva o resultado persistido. A coleta passou a medir o pico no evento de admissão, separar countdown, espera e limpeza, informar duração de relógio e registrar sobreviventes e motivo de derrota. O roteiro confere o JSON com os sinais de adição e baixa, o registro de ações e os períodos vazios. Admissões equivalem a baixas mais sobreviventes. Energia inicial mais gerada equivale à gasta mais final. Baixas equivalem a essência convertida mais residual e descartada.

Reprodução com `python tools/gameplay_baseline.py caminho-do-relatorio.json`. Cada execução do Godot tem limite de 30 s. O arquivo reúne a telemetria e a trilha de escolhas, alvos, gastos, reposicionamentos e intervalos. Os resultados abaixo são de roteiros fixos, sem estimativa de taxa de vitória de jogadores.

#### Matriz Knight

As nove combinações foram repetidas. Métricas simuladas, escolhas, cartas, coordenadas e desfechos coincidiram nas repetições. O perfil passivo da First Stage também foi repetido com o diagnóstico desligado. Produziu a mesma trilha sem emitir `GAMEPLAY_BASELINE`.

| Fase | Perfil | Resultado | Torre HP | Admitidos / descartados | Pico | Baixas | Ativo (s) | Limpeza (s) | Total jogável (s) | Relógio (s) |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| First Stage | Passivo | Vitória | 67,0 | 39 / 0 | 17 | 39 | 54,00 | 6,93 | 69,97 | 1,78 |
| First Stage | Ativo | Vitória | 100,0 | 39 / 0 | 17 | 39 | 54,00 | 0,02 | 63,05 | 2,28 |
| First Stage | Tático | Vitória | 100,0 | 39 / 0 | 17 | 39 | 54,00 | 0,25 | 63,28 | 2,39 |
| Knight Path A | Passivo | Torre destruída | 0,0 | 47 / 0 | 24 | 33 | 54,00 | 4,23 | 67,27 | 2,24 |
| Knight Path A | Ativo | Vitória | 97,5 | 47 / 0 | 19 | 47 | 54,00 | 0,02 | 63,05 | 2,23 |
| Knight Path A | Tático | Vitória | 100,0 | 47 / 0 | 20 | 47 | 54,00 | 3,37 | 66,40 | 2,63 |
| Knight Path B | Passivo | Torre destruída | 0,0 | 52 / 0 | 21 | 47 | 54,00 | 17,17 | 80,20 | 2,39 |
| Knight Path B | Ativo | Vitória | 100,0 | 52 / 0 | 21 | 52 | 54,00 | 0,98 | 64,02 | 2,48 |
| Knight Path B | Tático | Vitória | 98,6 | 52 / 0 | 20 | 52 | 54,00 | 1,77 | 64,80 | 1,97 |

Cada execução acima registrou 8,03 s nos dois countdowns, com os ticks de transição incluídos, e mais 1,00 s de espera bloqueada. O total dos intervalos foi 9,03 s, cerca de 4,52 s por intervalo. O total jogável inclui essa espera. O relógio é da primeira repetição acelerada.

| Fase | Perfil | Vazio ativo / total (s) | Energia inicial / gerada / gasta / final | Essência final / descartada | Cartas usadas | Repos. | HP final dos heróis |
|---|---|---:|---:|---:|---:|---:|---|
| First Stage | Passivo | 0,03 / 0,90 | 1 / 2 / 0 / 3 | 0 / 31 | 0 | 0 | Knight 22,4/25 |
| First Stage | Ativo | 1,98 / 4,78 | 1 / 5 / 3 / 3 | 0 / 19 | 3 | 0 | Knight 25,0/25, Lancer 35,0/35, Necromancer 25,0/25 |
| First Stage | Tático | 0,05 / 3,47 | 1 / 5 / 3 / 3 | 0 / 19 | 3 | 6 | Knight 25,0/25, Lancer 35,0/35, Necromancer 25,0/25 |
| Knight Path A | Passivo | 0,02 / 0,02 | 1 / 2 / 0 / 3 | 0 / 25 | 0 | 0 | Knight 19,0/25 |
| Knight Path A | Ativo | 0,75 / 0,77 | 1 / 6 / 4 / 3 | 0 / 23 | 4 | 0 | Knight 23,7/25, Lancer 35,0/35, Necromancer 25,0/25 |
| Knight Path A | Tático | 0,05 / 2,02 | 1 / 5 / 3 / 3 | 0 / 27 | 3 | 6 | Knight 23,9/25, Lancer 35,0/35, Necromancer 25,0/25 |
| Knight Path B | Passivo | 0,05 / 3,33 | 1 / 2 / 0 / 3 | 0 / 39 | 0 | 0 | Knight 17,3/25 |
| Knight Path B | Ativo | 0,05 / 5,25 | 1 / 6 / 4 / 3 | 0 / 28 | 4 | 0 | Knight 23,3/25, Lancer 25,8/35, Necromancer 24,7/25 |
| Knight Path B | Tático | 0,05 / 3,72 | 1 / 6 / 4 / 3 | 0 / 28 | 4 | 8 | Knight 22,7/25, Lancer 26,8/35, Necromancer 25,0/25 |

#### Outras classes iniciais

As 13 classes restantes executaram o perfil ativo nas três fases. Todas venceram, com 39/47/52 admissões, zero descartes e duas escolhas por partida. Cada célula registra HP final da torre e pico simultâneo.

| Classe | First Stage | Knight Path A | Knight Path B |
|---|---:|---:|---:|
| Alchemist | 97,9 / 17 | 98,9 / 19 | 90,7 / 22 |
| Archer | 100,0 / 17 | 100,0 / 20 | 98,6 / 22 |
| Assassin | 100,0 / 16 | 97,9 / 19 | 98,4 / 21 |
| Barbarian | 100,0 / 17 | 94,3 / 20 | 96,5 / 22 |
| Bard | 100,0 / 17 | 99,3 / 20 | 100,0 / 23 |
| Cleric | 100,0 / 17 | 100,0 / 20 | 87,4 / 21 |
| Druid | 100,0 / 16 | 100,0 / 20 | 92,3 / 22 |
| Firemage | 100,0 / 17 | 99,2 / 20 | 87,9 / 21 |
| Guardian | 100,0 / 16 | 100,0 / 19 | 100,0 / 21 |
| Lancer | 100,0 / 15 | 99,3 / 18 | 99,1 / 20 |
| Mage | 99,3 / 17 | 98,5 / 20 | 94,4 / 22 |
| Necromancer | 100,0 / 17 | 99,3 / 20 | 99,1 / 21 |
| Paladin | 100,0 / 17 | 100,0 / 19 | 100,0 / 21 |

#### Diagnóstico

- **Ritmo.** As três hordas somaram 54 s em todos os roteiros do Knight. O maior trecho vazio fora dos intervalos foi de 2,45 s, com Druid na First Stage. O Path B passivo prolongou a limpeza por 17,17 s antes da queda da torre. No perfil ativo do Knight a limpeza caiu para 0,98 s.
- **Densidade.** O Path A passivo atingiu pico 24 ante 21 no Path B, apesar da população menor. Jogar cartas baixou o pico do Path A para 19, enquanto o Path B ativo manteve o pico em 21. O maior pico entre as outras classes foi 23, com Bard no Path B.
- **Dificuldade e cartas.** O Knight passivo venceu a primeira fase com 67 HP e perdeu as duas rotas após admitir todos os inimigos. Os perfis com cartas venceram as duas rotas. Os 39 testes ativos complementares também venceram. O menor HP final da torre foi 87,4, com Cleric no Path B. A política de recrutar nos intervalos é comum a esses resultados, portanto a coleta não isola a contribuição de cada carta ou classe.
- **Reposicionamento e economia.** Os 6/6/8 reposicionamentos não mudaram o desfecho frente ao ativo. O Knight tático ganhou 2,5 HP de torre no Path A, com 3,35 s a mais de limpeza, e terminou o Path B com 1,4 HP a menos. O roteiro ativo terminou as três fases no teto de energia, descartando 19/23/28 essências mesmo usando a mão. A amostra mostra espaço para investigar oportunidade de gasto e decisão espacial, sem recomendar alterações nesta etapa.

Importação e nove smokes de regressão aprovados. A V2-12.5C1 aguarda aceite, com parâmetros e regras de jogo preservados.

## V2-12.5C1 — Aceite

Desenvolvedor aprovou C1. Codex reportou 57 partidas isoladas, nove combinações Knight repetidas, ativo/tático venceram todas, passivo perdeu A/B; 70 essências descartadas no ativo, nove smokes aprovados. Evidência reportada, não reexecutada.

## V2-12.5C2 — Candidato inicial publicado

25/35/45 s, 75/90/105 inimigos, pulsos a cada 5 s, espécies e setores derivados das composições aprovadas. Distribuição por horda 18/25/32, 21/30/39, 24/35/46. Preservados intervalos, atributos, cartas e energia. Varkhan mantém configuração anterior de Path B (52), isolada em baseline para evitar calibrar boss antes de C3. Amostras técnicas mantêm fixtures antigas; teste de produção novo necessário. Validar F5 e telemetria antes de aceite. Nenhum runtime executado nesta sessão.

| Fase | Horda | Segundo | Setor | Espécie | Quantidade |
|---|---:|---:|---|---|---:|
| first_stage | 1 | 0 | TOP | goblin_warrior | 3 |
| first_stage | 1 | 5 | LEFT | goblin_warrior | 3 |
| first_stage | 1 | 10 | TOP | goblin_warrior | 4 |
| first_stage | 1 | 15 | LEFT | goblin_warrior | 4 |
| first_stage | 1 | 20 | TOP | goblin_warrior | 4 |
| first_stage | 2 | 0 | RIGHT | goblin_warrior | 3 |
| first_stage | 2 | 5 | TOP | goblin_archer | 3 |
| first_stage | 2 | 10 | LEFT | goblin_warrior | 3 |
| first_stage | 2 | 15 | RIGHT | goblin_warrior | 4 |
| first_stage | 2 | 20 | TOP | goblin_archer | 4 |
| first_stage | 2 | 25 | LEFT | goblin_warrior | 4 |
| first_stage | 2 | 30 | RIGHT | goblin_warrior | 4 |
| first_stage | 3 | 0 | LEFT | skeleton_warrior | 3 |
| first_stage | 3 | 5 | RIGHT | goblin_archer | 3 |
| first_stage | 3 | 10 | TOP | goblin_warrior | 3 |
| first_stage | 3 | 15 | LEFT | skeleton_warrior | 3 |
| first_stage | 3 | 20 | RIGHT | goblin_archer | 4 |
| first_stage | 3 | 25 | TOP | goblin_warrior | 4 |
| first_stage | 3 | 30 | LEFT | skeleton_warrior | 4 |
| first_stage | 3 | 35 | RIGHT | goblin_archer | 4 |
| first_stage | 3 | 40 | TOP | goblin_warrior | 4 |
| knight_path_a | 1 | 0 | TOP | skeleton_warrior | 4 |
| knight_path_a | 1 | 5 | LEFT | goblin_warrior | 4 |
| knight_path_a | 1 | 10 | TOP | skeleton_warrior | 4 |
| knight_path_a | 1 | 15 | LEFT | goblin_warrior | 4 |
| knight_path_a | 1 | 20 | TOP | skeleton_warrior | 5 |
| knight_path_a | 2 | 0 | RIGHT | skeleton_warrior | 4 |
| knight_path_a | 2 | 5 | TOP | spiked_toad | 4 |
| knight_path_a | 2 | 10 | LEFT | goblin_warrior | 4 |
| knight_path_a | 2 | 15 | RIGHT | skeleton_warrior | 4 |
| knight_path_a | 2 | 20 | TOP | spiked_toad | 4 |
| knight_path_a | 2 | 25 | LEFT | goblin_warrior | 5 |
| knight_path_a | 2 | 30 | RIGHT | skeleton_warrior | 5 |
| knight_path_a | 3 | 0 | LEFT | skeleton_warrior | 4 |
| knight_path_a | 3 | 5 | RIGHT | goblin_archer | 4 |
| knight_path_a | 3 | 10 | TOP | spiked_toad | 4 |
| knight_path_a | 3 | 15 | LEFT | skeleton_warrior | 4 |
| knight_path_a | 3 | 20 | RIGHT | goblin_archer | 4 |
| knight_path_a | 3 | 25 | TOP | spiked_toad | 4 |
| knight_path_a | 3 | 30 | LEFT | skeleton_warrior | 5 |
| knight_path_a | 3 | 35 | RIGHT | goblin_archer | 5 |
| knight_path_a | 3 | 40 | TOP | spiked_toad | 5 |
| knight_path_b | 1 | 0 | TOP | goblin_warrior | 4 |
| knight_path_b | 1 | 5 | LEFT | werewolf | 5 |
| knight_path_b | 1 | 10 | TOP | goblin_warrior | 5 |
| knight_path_b | 1 | 15 | LEFT | werewolf | 5 |
| knight_path_b | 1 | 20 | TOP | goblin_warrior | 5 |
| knight_path_b | 2 | 0 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 2 | 5 | TOP | goblin_archer | 5 |
| knight_path_b | 2 | 10 | LEFT | werewolf | 5 |
| knight_path_b | 2 | 15 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 2 | 20 | TOP | goblin_archer | 5 |
| knight_path_b | 2 | 25 | LEFT | werewolf | 5 |
| knight_path_b | 2 | 30 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 3 | 0 | LEFT | kobold_archer | 5 |
| knight_path_b | 3 | 5 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 3 | 10 | TOP | skeleton_warrior | 5 |
| knight_path_b | 3 | 15 | LEFT | kobold_archer | 5 |
| knight_path_b | 3 | 20 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 3 | 25 | TOP | skeleton_warrior | 5 |
| knight_path_b | 3 | 30 | LEFT | kobold_archer | 5 |
| knight_path_b | 3 | 35 | RIGHT | goblin_assassin | 5 |
| knight_path_b | 3 | 40 | TOP | skeleton_warrior | 6 |

### V2-12.5C2 — Validação técnica local

A main foi sincronizada no commit `18bf23e` com as alterações locais da C1 preservadas. A cena principal do F5 abriu em janela a 1280 × 720. O roteiro acionou a seleção do mapa e verificou o recurso de produção carregado pela arena. Os smokes das amostras técnicas continuaram exercitando as fixtures antigas de 39/47/52.

As três fases de produção executaram hordas de 25/35/45 s. As 63 entradas da matriz publicada corresponderam às admissões reais por horda, instante, setor, espécie e quantidade. Cada horda teve pulsos a cada 5 s. A distribuição observada foi 18/25/32 na First Stage, 21/30/39 no Path A e 24/35/46 no Path B. O maior atraso de admissão foi 0,150 s e não houve descartes. As duas repetições por fase e perfil reproduziram a trilha de ações e as métricas simuladas.

Foram seis replays C1 e 12 partidas C2 com Knight sem melhorias permanentes, perfis ativo e tático da C1, seed 12501 e simulação a 60 ticks/s. Os seis replays reproduziram os contadores e ações do registro original da C1. Os dois countdowns totalizaram 8,03 s, com transições, e a espera bloqueada pela escolha somou 1,00 s em cada partida. O tempo jogável inclui essa espera. A média de vivos é ponderada pelos ticks de combate fora da espera bloqueada.

#### C1 → C2

| Fase | Perfil | Admitidos / baixas C2 | Pico | Média de vivos | Ativo (s) | Total jogável (s) | Torre HP | Resultado C2 |
|---|---|---:|---:|---:|---:|---:|---:|---|
| First Stage | Ativo | 75 / 75 | 17 → 11 | 6,85 → 5,98 | 54 → 105 | 63,05 → 122,27 | 100,0 → 92,3 | Vitória |
| First Stage | Tático | 75 / 75 | 17 → 12 | 6,98 → 6,73 | 54 → 105 | 63,28 → 122,57 | 100,0 → 100,0 | Vitória |
| Knight Path A | Ativo | 90 / 90 | 19 → 13 | 8,53 → 7,80 | 54 → 105 | 63,05 → 126,08 | 97,5 → 80,4 | Vitória |
| Knight Path A | Tático | 90 / 90 | 20 → 14 | 8,57 → 8,44 | 54 → 105 | 66,40 → 121,60 | 100,0 → 97,7 | Vitória |
| Knight Path B | Ativo | 105 / 105 | 21 → 13 | 8,44 → 7,87 | 54 → 105 | 64,02 → 122,77 | 100,0 → 86,6 | Vitória |
| Knight Path B | Tático | 105 / 105 | 20 → 15 | 8,28 → 8,42 | 54 → 105 | 64,80 → 118,48 | 98,6 → 96,8 | Vitória |

| Fase | Perfil | Vazio ativo (s) | Vazio em combate (s) | Limpeza (s) | Essência descartada | Cartas | Repos. |
|---|---|---:|---:|---:|---:|---:|---:|
| First Stage | Ativo | 1,98 → 0,02 | 4,78 → 0,02 | 0,02 → 8,23 | 19 → 55 | 3 → 3 | 0 → 0 |
| First Stage | Tático | 0,05 → 0,02 | 3,47 → 0,02 | 0,25 → 8,53 | 19 → 55 | 3 → 3 | 6 → 13 |
| Knight Path A | Ativo | 0,75 → 0,02 | 0,77 → 0,02 | 0,02 → 12,05 | 23 → 70 | 4 → 3 | 0 → 0 |
| Knight Path A | Tático | 0,05 → 0,02 | 2,02 → 0,02 | 3,37 → 7,57 | 27 → 66 | 3 → 4 | 6 → 17 |
| Knight Path B | Ativo | 0,05 → 0,02 | 5,25 → 0,02 | 0,98 → 8,73 | 28 → 81 | 4 → 4 | 0 → 0 |
| Knight Path B | Tático | 0,05 → 0,02 | 3,72 → 0,02 | 1,77 → 4,45 | 28 → 81 | 4 → 4 | 8 → 18 |

| Fase | Perfil | Energia inicial / gerada / gasta / final C2 | HP Knight / Necromancer / Lancer C2 | Relógio acelerado C2 (s) |
|---|---|---:|---:|---:|
| First Stage | Ativo | 1 / 5 / 3 / 3 | 25,0 / 25,0 / 35,0 | 2,49 |
| First Stage | Tático | 1 / 5 / 3 / 3 | 25,0 / 25,0 / 35,0 | 2,88 |
| Knight Path A | Ativo | 1 / 5 / 3 / 3 | 25,0 / 25,0 / 35,0 | 3,47 |
| Knight Path A | Tático | 1 / 6 / 4 / 3 | 22,7 / 25,0 / 35,0 | 3,51 |
| Knight Path B | Ativo | 1 / 6 / 4 / 3 | 15,1 / 25,0 / 35,0 | 3,63 |
| Knight Path B | Tático | 1 / 6 / 4 / 3 | 6,3 / 25,0 / 35,0 | 3,75 |

- **Ritmo e pressão.** No C2 restou só um tick sem inimigos por rodada focal. Os picos ficaram entre 11 e 15, ante 17 a 21 na C1. A média de vivos variou de 5,98 a 8,44 e caiu em cinco das seis combinações. A pressão ficou mais contínua e o tempo total aumentou de cerca de 63–66 s para 118–126 s.
- **Dificuldade e reposicionamento.** Todos os roteiros focais venceram. A torre terminou com mais HP no tático nas três fases, com maior diferença no Path A, de 80,4 para 97,7 HP. Nesse caminho o tático também usou uma carta a mais. No Path B o tático preservou a torre, mas o Knight terminou com 6,3 HP, ante 15,1 no ativo. O piloto passivo adicional da First Stage perdeu pela queda da torre na limpeza, com 67 baixas em 75 admissões.
- **Cartas e energia.** A trilha registrou Knight Card 1 e os recrutamentos do Necromancer e Lancer em todas as partidas C2. Knight Card 2 entrou no Path A tático e nos dois perfis do Path B. Todas terminaram com 3 de energia e 0 de essência residual. O descarte subiu para 55–81 essências, ante 19–28 na C1.
- **Varkhan.** O recurso baseline de Path B é idêntico ao recurso de produção anterior. O teste integrado confirmou 52 admissões, dois intervalos, zero descartes, entrada do chefe e vitória com recompensa única.

Importação e nove smokes aprovados. Reprodução focal com `python tools/gameplay_baseline.py --candidate caminho-do-relatorio.json`, com perfis descartáveis e limite de 30 s por processo. Os contadores de baixas, HP, energia, essência e ações foram reconciliados. Avaliação manual pelo F5 pendente. V2-12.5C3 aguarda autorização.

## V2-12.5C2.1 — Horde-Driven Gameplay

C2 técnica reportada aprovada, avaliação manual identificou ritmo lento. Desenvolvedor autorizou revisão exclusiva First Stage. Opt-in kill_driven: 24/36/48 (108), últimos grupos em 13/13/14 s, intervalo 2 s + escolha. Barra por baixas, retry sem descarte temporal, transições localizadas. Demais fases e Varkhan preservam modo temporal. Atributos e economia intactos. Validação Godot e F5 pendentes. Risco: spawn permanentemente inválido bloqueia progressão; validar catálogo e admissão. 

## C2.1 — Aceite manual e refinamento

First Stage aprovada quanto à direção de hordas. Corrida usa quatro frames (atlas 4–7, módulo 4); cadência e velocidade base multiplicadas por 1,25. First Stage limite 1 sem recrutas; Path A (Knight 2) limite 2, Archer recrutável por carta, 36/48/60 inimigos, progressão por baixas e intervalo 2 s. Sem gate artificial de mastery, alterações de HP/dano/economia. Path B e Varkhan preservados. Validação manual F5, sem solicitação de testes Codex.

## Refinamento de IA — defesa contextual e congestionamento

Herói ocioso sem alvo local busca ameaça próxima à torre fora do raio normal; mantém alvo até eliminação, preservando recovery. Inimigos orientados ao alvo real, inclusive em espera e desvios. Retry existente de congestionamento recebe tentativa tangencial alternada por ID para contornar filas na torre; sem pathfinding ou consultas físicas adicionais por inimigo. Herói reaproveita deslizamento em colisão. Validação manual F5 pendente; sem benchmark de 500 inimigos nesta sessão.

## Feedback de interação dos heróis

IA defensiva e contorno aprovados manualmente pelo desenvolvedor. Hover de heróis reposicionáveis com cursor de mão e anel dourado nos pés; feedback removido ao sair, finalizar ou escolher cartas. Corrigidos warnings de declaração local em lightweight_enemy_group e ternário int/float em vertical_slice. Validação visual F5 pendente.

## Refinamento de interação — arraste intencional

Hover aprovado manualmente. Reposicionamento por mouse exige pressão mínima de 300 ms e deslocamento de 8 unidades de viewport entre pressionar e soltar. Cliques e microdeslocamentos não chamam reposition nem iniciam recovery. Cancelamento quando interação indisponível ou botão solto fora do fluxo. Validação manual F5 pendente.

## Prévia de reposicionamento

Pressão mínima reduzida a 100 ms, sem distância mínima. Sprite espectral reutiliza textura/frame do herói, acompanha mouse com marcador de destino dourado ou vermelho para posição inválida. Herói real continua combatendo até soltura válida. Validação manual pendente.

## HUD de combate — simplificação

Hover/arraste aprovados; destino válido verde, inválido vermelho. HUD superior de debug e roster ocultos, HP da torre em barra local, hordas no topo, energia em círculos azuis dinâmicos com título localizado (essência interna preservada). Campo visual integral, limites de reposicionamento derivados do viewport com margem 12, spawns 64 unidades fora da borda. Sem alteração de economia ou atributos. F5 pendente.

## Refinamento visual da mão de combate

Energia retorna ao canto inferior esquerdo, sem painel e sem texto de relíquia. HP da torre 84×5 com margens de estilo zeradas. Mão de cartas com layout em leque adaptativo, escala 0,55 em repouso e 0,86 em hover, inclinação máxima 9°, transição 190 ms, Noto Sans e filtro linear. Descrição oficial exibida no hover; hit test pela transformação visual preserva arraste. Seleção de recompensas e regras de cartas preservadas. Validação F5 pendente.

## Ajuste fino da mão de combate

Leque, descrição e transições aprovados manualmente. Hover reduzido de 0,86 para 0,70, sem glow. Custo nominal da carta em círculo azul de 40 unidades no canto superior esquerdo, número branco Noto Sans; acompanha a transformação da carta. Demais apresentações preservadas. F5 pendente.

## Seleção e mira de cartas

Hover com margem inferior 6, escala 0,70 e sombra dourada discreta sem borda. Clique arma carta e anima para canto inferior direito (0,65); segundo clique válido aplica via resolver existente, ESC cancela sem custo. Cursor mão/mira; bloqueio de reposicionamento durante mira. Cancelamento em oferta, indisponibilidade ou troca de carta. Validação F5 pendente.

## Aquisição visual de cartas

Removida queima na seleção de recompensa. Rejeitadas mantêm saída original; carta adquirida anima da posição da oferta até slot real da mão, com reorganização do leque. Mão cheia preserva escolha de substituição. Regras de aquisição intactas. Validação F5 pendente.

## Consumo visual de cartas

Ashen Burn reutilizado no canto inferior direito após uso confirmado. Cópia visual independente da mão preserva animação durante atualização do estado; cancelamento e alvo inválido não queimam. F5 pendente.

## Aceite manual — interação e HUD de combate

Desenvolvedor aprovou o fluxo de aquisição, seleção, mira, cancelamento e consumo Ashen Burn. Estado visual consolidado: mão em leque 0,55, hover 0,70 com margem inferior 6 e glow dourado reduzido (opacidade 0,07, extensão 9), carta armada 0,65 no canto inferior direito, custo em círculo azul, descrição no hover, energia inferior esquerda sem painel, HP local da torre 84×5, arena integral e indicador de destino verde/vermelho. Aceite manual não equivale a benchmark ou regressão automatizada.

### Próxima proposta — instruções de mira (aguarda aceite)

Exibir instrução localizada abaixo da barra de hordas apenas durante mira, com ESC — Cancel / ESC — Cancelar. Tipos base atuais BattleCard: HERO — Select an allied hero / Selecione um herói aliado; ENEMY_AREA — Select a target area / Selecione uma área-alvo; TOWER — Select the tower / Selecione a torre. Verificar tipos especializados antes de implementar; não criar novas mecânicas. Chaves de localização e fallback inglês.

## Instruções de mira — implementação

HUD contextual abaixo das hordas, visível durante mira, sem bloquear mouse. EN/PT-BR: alvo aliado, torre, área, recrutamento, ressurreição e evolução da classe específica; ESC para cancelar. Oculta ao desarmar. Sem alteração de regras. F5 pendente.

## Legibilidade dos avisos de combate

Instruções de mira, aviso de horda e título da oferta usam Noto Sans e filtro linear local, sem sombra/contorno pesado. Aviso de horda deslocado para faixa superior (42–78), separado do título da oferta, preservando layout das cartas. Validação visual F5 pendente.

## Uso automático de cartas de evolução

UPGRADE identifica a classe existente no roster, anima ao canto inferior direito por 240 ms e executa pelo resolver normal com alvo atualizado. Ashen Burn somente após sucesso; energia e limite de nível preservados. Sem mira manual; ESC durante transição cancela. Alvo indisponível cancela sem consumo. Demais cartas inalteradas. F5 pendente.


## 2026-12-20 — Planejamento CARDS-01 a CARDS-04
Plano oficial criado em [card-implementation-plan.md](card-implementation-plan.md). Próxima etapa CARDS-01; implementação e validação pendentes. Codex deve atualizar progresso e relatórios a cada etapa.

## 2026-12-20 — CARDS-01 implementada, validação manual pendente

Registradas 70 cartas de campo com IDs e desbloqueios legados preservados, localização EN/PT-BR, custos 1/1/2/3/3 e dados experimentais de efeitos e alvos. Inventário local com 14 ícones de classe e 70 referências VFX distintas presentes. Collections usa as definições de campo, o componente visual compartilhado mostra o selo único de energia e F8, no editor, permite inspeção sem mudar o save. Híbridos com dano entram no filtro Ofensiva. O pool de combate mantém as definições legadas.

Arquivos de runtime: catálogo `data/cards/thematic_catalog.tres`, scripts `field_card.gd`, `theme_card_catalog.gd`, `collection_catalog.gd`, `card_button.gd` e `collection_view.gd`, traduções `en.po` e `pt_BR.po`. Progresso registrado no plano oficial, plano de desenvolvimento, hub e [relatório CARDS-01](reports/cards-01.md).

Revisão estática. Próxima ação: F5 → Jogar → Coleções, conferir desbloqueios, alternar F8, navegar pelos graus e filtros, abrir e fechar o modal e conferir idiomas e selo na mão de combate. Carregamento e legibilidade em execução aguardam verificação. CARDS-02 depende de aceite e autorização explícitos.

Correção antes do aceite: Ctrl+Alt+K substitui F8, que encerra a execução no editor. Atalho atualizado na interface em EN/PT-BR, no plano oficial e no roteiro do relatório. Conferência manual pendente.

Correção dos atlas antes do aceite: a galeria exibia a faixa inteira de cinco ícones. `field_card.gd` resolve a célula de 64×64 px por classe e grau e reutiliza a textura. `card_button.gd` usa esse resolver na galeria, no modal e nas demais instâncias do componente que exibam cartas de campo. Os 14 PNGs locais têm 320×64 px. A revisão foi estática e a conferência dos 70 ícones pelo F5 continua pendente.


## 2026-12-20 — Aceite CARDS-01
Desenvolvedor confirmou validação manual e autorizou CARDS-02. Catálogo, Collections e correção de atlas aprovados. Próxima etapa: mecânicas e VFX das 70 cartas. Validação funcional permanece pendente.

## 2026-12-20 — CARDS-02 implementada, validação manual pendente

O aceite manual da CARDS-01 foi confirmado pelo desenvolvedor. Implementadas as mecânicas e a apresentação das 70 cartas de campo, com 70 PNGs locais referenciados. Áreas elípticas, prioridade por percentual de HP, pulsos depois de um segundo, armadilhas sem teto global adicional e esqueletos com o perfil aliado existente seguem as decisões do desenvolvedor. Em 18 cartas, o dano total é dividido em ondas iguais sobre a mesma área. Os efeitos de impacto não multiplicam a parcela mecânica.

O executor, a geometria, os estados temporários e o desenho em lote ficaram em scripts de `scripts/cards/`. O caminho de confirmação foi integrado ao fluxo de mão existente e usa o catálogo de campo. As ofertas e cartas legadas permanecem em uso. O [relatório CARDS-02](reports/cards-02.md) lista os arquivos, a cobertura, o indicador geométrico usado no lugar do PNG de prévia ausente e os pontos a conferir pelo F5.

A revisão foi estática. A próxima ação é aguardar autorização explícita da CARDS-03 para expor as cartas no Hero Lab. O aceite de mecânicas e VFX continua pendente.

## 2026-12-20 — CARDS-03, Hero Lab e AOE Circle Loop

Disponibilizadas as 70 cartas por classe e grau na aba Teste de Cartas. A mão, a energia, o fluxo de mira e o executor são compartilhados com o combate. O laboratório cria sua própria sessão em memória. A aba reutiliza seleção de classe, modo do herói, geração de inimigos comuns, aliado ferido e reset. Foram adicionados energia finita ou infinita, recarga, geração de Varkhan, preparo de PV dos aliados, torre e inimigos, reset de cooldowns e limpeza de efeitos.

O AOE Circle Loop substitui o contorno anterior com 24 quadros de 96×62 px. A escala da área alfa segue os diâmetros da elipse do executor. Alterações em `hero_lab.gd`, `hero_lab.tscn`, base compartilhada de cartas, indicador, HUD, estado de energia, perfil de Varkhan e traduções EN/PT-BR. A revisão foi estática. Próxima ação: F5 → Configurações → Hero Lab → Teste de Cartas. CARDS-02 e CARDS-03 aguardam aceite manual. CARDS-04 depende de autorização. [Roteiro completo](reports/cards-03.md)
