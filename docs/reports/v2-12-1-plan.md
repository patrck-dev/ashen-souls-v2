# V2-12.1 — Diagnóstico e proposta de Hero Combat

**Status:** planejamento aprovado pelo desenvolvedor. A execução e as evidências estão no [relatório V2-12.1](v2-12-1.md).

## Base auditada

A `main` local, `origin/main` e a revisão consultada no GitHub coincidem em `5824359`. A V1 foi consultada em `38e7657`. A árvore local da V2 já continha uma alteração em cache do Godot e um arquivo `scripts/stages/relic_store.gd.uid` não rastreado. Ambos foram preservados. Esta rodada foi documental, sem executar o jogo ou gravar saves.

As **42 definições** de perfil, Basic e Primary das **14 classes** coincidem em conteúdo com as da V1 após normalizar finais de linha. As **58 referências diretas a PNGs** desses recursos existem. Essa conferência cobre disponibilidade, não sincronismo visual nem funcionamento. A preparação de Varkhan permite escolher as 14 classes e instancia `BattleHero`, o mesmo ator da partida. A seleção na interface não garante fidelidade das ações. [Design técnico da V2](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/design.md) · [GDD](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/gdd.html) · [Interfaces](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html)

## Estado por classe

Na matriz, **referência** significa que o caminho principal da ação já é reconhecido no runtime, **parcial** indica que só parte do comportamento foi portada e **ausente** indica que o executor correspondente não existe, embora haja dados.

| Classe | Basic atual | Primary atual | Lacuna para concluir |
| --- | --- | --- | --- |
| Knight | **Referência:** Sword Strike em cone multi-alvo, um quadro de dano. | **Referência:** Sonic Boom em cone, com cooldown e VFX. | Congelar a baseline V2 de alcance, quadro de hit e limites efetivos antes de generalizar. |
| Guardian | **Referência:** Heavy Swing em cone. | **Referência:** Shield Bash em área com redução temporária de dano. | Conferir limites, raio efetivo e duração do VFX contra a proteção. |
| Lancer | **Parcial:** Spear Thrust em faixa frontal, sem a distribuição de dano do recurso. | **Parcial:** Fury Attack tem aplicação e caminho de pulsos. | Comparar queda de dano, largura, duração de canalização e sincronismo dos pulsos. |
| Necromancer | **Referência:** Shadow Bolt em área centrada no alvo. | **Parcial:** Raise the Dead cria até dois esqueletos com duração e sem vaga da formação. | Invocação hoje exige alvo inimigo e pode consumir cooldown sem vaga. Reconferir atribuição de dano, morte e expiração dos auxiliares. |
| Assassin | **Parcial:** Dagger Strike cai no cone genérico e usa só o primeiro quadro configurado. | **Parcial:** Twin Strike aplica o golpe inicial. | Restaurar os quadros previstos e os cortes seguintes; deduplicar por aplicação e respeitar as exceções de multihit. |
| Barbarian | **Referência:** Axe Sweep tem área circular. | **Parcial:** Whirlwind tem o primeiro impacto, mas os pulsos usam campos que o executor atual não interpreta nesse recurso. | Portar sequência de pulsos e animação contínua no intervalo previsto. |
| Archer | **Ausente:** Arrow Shot seleciona alvo, mas não lança a flecha do perfil. | **Parcial:** Precise Shot reconhece a forma retangular; os impactos sucessivos do recurso não têm execução completa. | Reusar projétil, validar alvo no impacto e executar os disparos no tempo previsto. |
| Mage | **Ausente:** Magic Orb tem dados, mas não tem lançamento pelo herói. | **Ausente:** Arcane Bolt tem dados e VFX, mas o caminho de projétil está ausente. | Conectar lançamento, voo, impacto e cancelamento ao componente existente. |
| Fire Mage | **Ausente:** Ember Shot não lança o projétil com efeito no impacto. | **Parcial:** Fireball reconhece área no alvo, sem todos os impactos e pulsos. | Restaurar splash e sequência visual/de dano pelos dados. |
| Alchemist | **Ausente:** Volatile Flask não tem arco e aterrissagem no executor. | **Ausente:** Corrosive Flask não tem lançamento nem a poça periódica. | Reusar projétil de destino fixo e área persistente da V1 como referência. |
| Bard | **Referência:** Sound Wave tem cone e VFX. | **Ausente:** War Anthem não seleciona aliados nem aplica buff de cadência. | Executar suporte com ou sem inimigos e alterar apenas a cadência apropriada. |
| Cleric | **Referência:** Holy Bolt usa área no alvo. | **Ausente:** Divine Blessing não cura nem fortalece aliados. | Portar seleção de aliados, cura limitada ao HP faltante e duração do fortalecimento. |
| Druid | **Referência:** Thorn Burst usa área no alvo. | **Parcial:** Nature’s Grasp não concentra o centro no grupo nem executa o conjunto de pulsos como na V1. | Portar seleção do centro e sincronizar área e impactos. |
| Paladin | **Referência:** Holy Cleave usa cone. | **Ausente:** Divine Judgment não executa proteção e dano combinado. | Aplicar escudo nos aliados e dano nos inimigos elegíveis; a proteção deve poder ocorrer sem inimigos. |

Fontes locais para reproduzir a auditoria: `scripts/combat/battle_hero.gd`, `hero_action_area.gd`, `hero_skill.gd`, `projectile.gd`, `scripts/combat_sample.gd`, `scripts/vertical_slice_battle.gd`, `data/heroes/`; na V1, `docs/HERO_PROFILES.md`, `docs/HERO_SKILLS.md`, `docs/HERO_ANIMATIONS.md`, `docs/HERO_LAB.md` e `scripts/combat/hero_skills.gd`. Os números da V1 são referência de comportamento, sujeitos às regras aprovadas da V2 e a confirmação quando divergirem.

## Lacunas comuns e decisões de escopo

- `BattleHero` resolve HP, ataque, movimento e regeneração. A progressão em partida preserva a perda de HP e usa os multiplicadores vigentes de +20% HP base e +15% ATK base por nível além do primeiro. A passagem por Hero Mastery hoje fornece Attack/Vitality e o Bestiary fornece o bônus vigente. Preservar essas regras e o snapshot da partida.
- `attack_speed_points` e `reach_points` existem nos perfis mas não entram no cálculo de intervalo/alcance do ator. A cadência básica lê `config.attack_interval`, a Primary tem relógio próprio e há um alcance específico do Knight fixado no script. Consolidar os valores no resolver e expor geometrias e parâmetros pelos recursos. Comparar valores efetivos V1/V2 e submeter divergências antes de trocar qualquer valor vigente.
- O executor atual tende a usar o primeiro `hit_frames`, restringe pulsos a um conjunto de campos e só dispara parte dos eventos visuais. Usar a geometria da aplicação para o contorno de diagnóstico e casar a emissão com START, APPLY, FLIGHT e IMPACT conforme a ação. Para Basic multi-alvo, atingir cada alvo uma vez por aplicação, com exceções já especificadas por classe.
- A lista de recrutamento da fase de referência não expõe as 14 classes. Validar cada classe individualmente no Lab e no caminho compartilhado, sem ampliar World Map, catálogo temático ou regras de composição nesta entrega.
- O projeto V2 ainda não tem Hero Lab. A suíte atual exercita as cenas de amostra até composição; o `tools/validate.py` não chama a cena principal `vertical_slice.tscn`. Incluir um smoke real do F5 e um teste de entrada e saída do Lab sem persistência. Ultimate e expansão de Hero Mastery ficam na V2-12.3.

## Proposta de execução após aprovação

1. **Baseline e parâmetros.** Registrar por classe HP, ATK, movimento, detecção, alcance, cadência, geometria, quadros, limites, duração, projétil e VFX no nível 1 e no nível 5. Conferir os parâmetros e os contratos do Basic e da Primary no Inspector. Reusar `AttributeResolver`, `HeroConfig`, `HeroSkill` e `HeroActionArea`. Preservar os comportamentos aceitos; encaminhar mudanças de números e conflitos documentais ao desenvolvedor.
2. **Execução compartilhada.** Consolidar ações em `BattleHero` por família, aproveitando o detalhamento do executor V1 e os componentes V2 para projéteis, áreas, vida, status e morte. Sequência proposta: referência melee e pulsos; projéteis e áreas persistentes; suporte e invocação. Cada família deve entrar na mesma arena que roda no F5. Manter recuperação de 0,5 s e cadências independentes, sem polling adicional por inimigo.
3. **Hero Lab.** Propor o acesso **F5 → menu da V2 → Hero Lab**, usando os componentes nativos e a hierarquia de informações da interface oficial. Selecionar uma das 14 classes e nível 1–5, alternar cenário de alvo único/grupo e aliado ferido, reiniciar e mostrar alcance, área, contagem de alvos e tempo até Basic/Primary. O Lab instancia o mesmo ator, grupo leve e atualização de combate da partida. Muda apenas cenário, entradas e leitura de métricas. Usar perfil em memória sem RunLedger, recompensas, progresso de Bestiary ou escrita de relíquias.
4. **Aceite.** Testar as 28 ações em isolamento, cobrindo alvos dentro/fora, grupos, quadros e pulsos, suporte com/sem inimigo, cancelamento por morte e reposicionamento, projéteis, invocação exclusiva e HP/regeneração. Conferir que duas execuções equivalentes no Lab e na partida produzem os mesmos hits, cura e cadências; níveis e modifiers atuais continuam valendo. Rodar `tools/validate.py` com smoke da cena principal e do Lab, sem avisos nem erros novos, e conferir pelo F5 em janela de 1600 × 900. A medição de 500 comuns a 60 FPS em combate completo permanece na V2-13.

**Riscos:** copiar o executor V1 inteiro reintroduziria dependências de maestria, sessão e efeitos legados; reaproveitar por família e testar equivalência. Os casos de área projetada versus hitbox frontal, voo e pulsos podem mudar a cobertura e a cadência se tratados como dano instantâneo. O Lab precisa manter paridade sem acessar o backend de saves. Preservar o fluxo de preparação, cartas, resultados e Varkhan nas regressões.
