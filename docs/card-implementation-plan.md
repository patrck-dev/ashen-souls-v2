# Ashen Souls V2 — Plano de implementação das cartas
Aprovado para planejamento em 2026-12-20. Consulte a tabela para o estado de implementação e aceite.
Fonte normativa: [thematic-card-field-skills.md](thematic-card-field-skills.md), seção aprovada em 19/12/2026 (70 cartas, 14 classes, graus I–V). Valores mecânicos experimentais são baseline configurável para testes, não balanceamento definitivo.

## Progresso oficial
| Etapa | Estado | Aceite |
|---|---|---|
| CARDS-01 — Catálogo e Collections | Aprovada | 2026-12-20 — validação manual do desenvolvedor |
| CARDS-02 — Mecânicas e VFX | Implementada — aguardando validação manual | Pendente |
| CARDS-03 — Hero Lab | Implementada — aguardando validação manual | Pendente |
| CARDS-04 — Gameplay | Planejada | Pendente |

Próxima ação: validar as 70 cartas no Hero Lab pelo F5, conforme o [relatório CARDS-03](reports/cards-03.md). CARDS-02 e CARDS-03 aguardam aceite manual. CARDS-04 permanece planejada e depende de autorização explícita.

## CARDS-01 — Catálogo e Collections
Cadastrar as 70 cartas em catálogo único orientado a dados, reutilizando arquitetura existente: IDs estáveis, classe, grau, título e descrição EN/PT-BR (fallback EN), ícone, custo, ativação, alvos, parâmetros e referências VFX. Preservar IDs e desbloqueios legados; não inventar regras definitivas de desbloqueio. Mapear assets locais em res://assets/runtime/cards/icons/ e card-effects/; registrar ausências sem substituições arbitrárias.
Atualizar Collections e modal preservando layout aprovado, margens e legibilidade. Compartilhar componente visual com Hero Lab e gameplay: moldura atual, título, ícone, descrição, energia no canto superior esquerdo usando res://assets/runtime/cards/energy-bg.png com número centralizado; remover energia duplicada abaixo do ícone. Custos experimentais I–V: 1/1/2/3/3.
Atalho de desenvolvimento Ctrl+Alt+K em Collections para exibir e inspecionar todas as cartas sem desbloqueio. Começa desligado, funciona somente em execução pelo editor e não grava no save. O F8 originalmente previsto encerra a execução no Godot.
Entrega: catálogo completo e Collections disponível pelo F5 para aceite visual manual.


### CARDS-01 — Especificação obrigatória dos atlas de ícones (2026-12-20)
Cada classe possui um spritesheet horizontal em res://assets/runtime/cards/icons/, dimensão 320×64 px, cinco células contíguas de 64×64 px, sem margem ou espaçamento. Ordem esquerda→direita corresponde aos graus I–V da classe no catálogo normativo. Para grau g (1–5), índice g−1 e região Rect2((g−1)*64, 0, 64, 64). Usar AtlasTexture (ou resolver equivalente existente), compartilhar/cachear por classe e grau; não exibir o atlas inteiro, não recortar arquivos físicos nem duplicar assets. Preservar proporção quadrada, centralização, transparência e layout existente. Aplicar o mesmo resolver em Collections, modal, Hero Lab e gameplay. Mapear pelo ID estável da classe e grau, não pelo texto localizado ou posição na lista filtrada. Conferir dimensões e correspondência dos 14 arquivos locais; reportar divergências sem inventar substitutos. Exemplo Archer: I Arrow Rain x=0; II Explosive Arrows x=64; III Hunter's Trap x=128; IV Endless Rain x=192; V Skyfall x=256. Aceite manual: cada carta mostra somente seu ícone correto, inclusive no modal e em ambos os idiomas. 
Registro: desenvolvedor identificou atlas inteiro exibido em cada carta na implementação local CARDS-01; correção obrigatória antes do aceite. Estado histórico anterior à correção e ao aceite registrados abaixo. Integrar esta revisão aos documentos locais sem sobrescrever alterações pendentes; registrar correção no relatório CARDS-01 e histórico. 

Correção implementada nas 70 cartas. O componente compartilhado pede a célula de 64×64 px ao resolver de FieldCard, que mantém uma textura por classe e grau. A conferência das 14 dimensões foi feita no inventário local. Aceite manual confirmado pelo desenvolvedor em 2026-12-20; CARDS-02 autorizada.

## CARDS-02 — Mecânicas e VFX
Implementar as 70 cartas conforme tabela normativa, sem usar sugestões históricas. Executor compartilhado e componentes reutilizáveis de dano, cura, regeneração, buffs, escudos, execução, armadilhas, invocações e híbridos; sem 70 scripts independentes. Resolver ATK na ativação conforme documentação; HP máximo do alvo; ATK SPD e Skill CDR independentes; buffs da mesma origem renovam duração; cura/escudo não ressuscitam; chefes imunes à execução instantânea; somente Necromancer invoca. Preservar E11/E08.1, recovery e resolver central de atributos.
Ativação manual com área em coordenadas de mundo, preview coerente, confirmação/cancelamento sem consumo; aleatória, global e prioritária automáticas sem cliques redundantes. **Regra obrigatória de posicionamento livre:** a região escolhida pode estar vazia; não exigir alvos presentes para confirmar cartas de área, apenas posição espacialmente válida e pré-requisitos gerais da carta. Uma ativação manual válida consome carta e energia mesmo sem atingir ninguém; Esc ou ponto espacialmente inválido não consomem. Diferenciar elegibilidade para receber efeito de elegibilidade para ativar. Consumir energia e carta apenas após validação e confirmação válidas, sem consumo duplicado. Preservar fluxo de arraste vigente.
Usar assets em res://assets/runtime/cards/card-effects/ e referência https://codex-game-studio.vercel.app/ashen-souls/field-skills/ . Respeitar frames, velocidade, escala, âncora, rotações, recolorações e sequências aprovadas. Separar duração visual de mecânica, dano de VFX, processar áreas/pulsos em lotes sem timers/nós por inimigo; sobreposição visual não multiplica dano. Limpar efeitos ao término/reset.
Atenção: Combat Elixir acid-splash seguido de power-up-aura; Hunter's Trap seis armadilhas reais por contato, uma detonação cada; Mass Execution e Death's Judgment sem execução instantânea de chefes; Guardian's Oath proteção prioritária e secundária; Phalanx dano imediato e buff 6s; Soul Harvest cura limitada; Death's Dominion invoca sem grave-rise; Arcane Convergence arcane-beam +90°; Heaven's Wrath divine-beam 0° e proteção coletiva. Demais regras na tabela normativa.
Geometria exata, distribuição aleatória, pulsos, limites de invocação/armadilhas e regras ambíguas: registrar propostas configuráveis e solicitar decisão quando necessário; não inventar design definitivo. Não migrar saves nem substituir Knight I–III.
Entrega: execução das 70 cartas implementada, pendências explicitadas, sem alegar validação.

Baseline autorizado em 2026-12-20. Elipses de 25%, 50% e 75% em coordenadas de mundo, área integral em 100%, pulsos de um segundo com primeira aplicação após um segundo. A prioridade usa o menor percentual de HP e a ordem do roster em empate. Hunter's Trap prepara seis armadilhas por uso. As invocações usam o perfil aliado existente, com os totais e durações normativos e sem teto global adicional. O dano total com múltiplos impactos visuais é dividido em ondas de parcelas iguais sobre a mesma área. Quantidades e tempos são configuráveis. Phalanx e Heaven's Wrath preservam o dano imediato.

Executor e VFX implementados para as 70 cartas. Os pools e as cartas legadas permanecem em uso nas partidas. O aceite manual fica pendente da disponibilização no Hero Lab.


### Complemento de integração — AOE Circle Loop (2026-12-20)
O desenvolvedor informou que adicionou localmente `res://assets/runtime/cards/card-effects/aoe-circle-loop.png` **depois** da execução da CARDS-02. Substituir a elipse desenhada por este asset no indicador de prévia manual, mantendo rigorosamente a geometria usada pelo executor para atingir alvos; garantir alinhamento/escala, legibilidade, alpha e animação conforme spritesheet real, sem alterar alcance mecânico. Conferir importação, dimensões, frames e caminho na instalação local antes de decidir a configuração; não presumir que o arquivo está no GitHub nem aprovar visualmente sem F5. Fazer esta correção em conjunto com a CARDS-03, sem reimplementar as 70 cartas. Registrar a correção e o aceite ainda pendente no relatório CARDS-02. Os 18 efeitos de dano total dividido em ondas são baseline técnico documentado e devem ser avaliados manualmente, não classificados como balanceamento aprovado.

Correção incorporada. A inspeção do PNG local confirmou uma grade de 8×3, com 24 células ocupadas de 96×62 px. A prévia anima a 12 fps e ajusta a área alfa de cada quadro ao centro e aos eixos resolvidos pelo executor. Aceite visual pendente.

Após a conferência do desenvolvedor, o indicador animado foi substituído por um preenchimento vermelho translúcido. A prévia mantém o centro e os eixos usados pelo executor.

## CARDS-03 — Hero Lab
Módulo Card Testing com seletor das 14 classes e cinco graus, Add Card à mão, acesso a todas as 70 independentemente do save. Usar componente visual e executor reais, incluindo seleção de alvo, energia, consumo e VFX. Energia infinita opcional, reposição de energia, spawn de inimigos e chefes, preparação de HP dos heróis, reset de cooldowns, limpeza de efeitos e reset da arena; reutilizar controles existentes. Permitir repetir cada carta sob demanda e preparar alvos apropriados. Isolar completamente saves e progressão permanente. Não criar executor exclusivo de demonstração.
Entrega: todas as cartas acessíveis pelo F5, instruções de uso e validação manual pelo desenvolvedor. Aceite funcional e visual das cartas antes de CARDS-04.

Implementado o módulo Teste de Cartas no Hero Lab. A classe existente seleciona também a origem da carta. Os cinco graus vêm do catálogo de campo e entram na mão compartilhada. A arena local oferece energia finita ou infinita, preparo de PV, inimigos comuns, Varkhan, recargas e limpeza. Consulte o [roteiro da CARDS-03](reports/cards-03.md).

## CARDS-04 — Integração ao gameplay
Somente após aprovação explícita do Hero Lab: integrar cartas aprovadas à distribuição, obtenção, desbloqueios, energia, HUD, ativação, consumo, descarte e progressão reais. Incorporar ajustes aprovados. Preservar saves e legado até autorização explícita de migração/substituição; resolver mapeamento de IDs antes de qualquer migração. Não expandir escopo.

## Política de execução e registro obrigatório
Sem testes automatizados ou visuais pelo Codex, benchmarks, capturas, simulações extensas ou exportações. Apenas revisão estática necessária; desenvolvedor realiza testes manuais. Não confundir implementação com validação. Não avançar automaticamente.
Ao iniciar, ler este plano e o catálogo normativo, conferir estado local e remoto sem sobrescrever trabalho local. Ao finalizar cada etapa, atualizar a tabela e a próxima ação neste arquivo; registrar data, arquivos alterados, cobertura (quantidade de cartas e lacunas), decisões, riscos, instruções F5 e estado de validação em docs/development-log.md e relatório conciso em docs/reports/cards-XX.md. Atualizar status em development-plan.md e development-hub.html. Registrar aceite manual somente após confirmação explícita, inclusive correções e pendências. Publicar alterações documentais no repositório oficial quando autorizado, informando commit; se publicação indisponível, registrar localmente e informar. Estados: Planejada, Em implementação, Implementada — aguardando validação manual, Bloqueada, Aprovada. Manter histórico e não apagar registros anteriores.
