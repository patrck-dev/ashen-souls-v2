# CARDS-03 — Hero Lab e validação das cartas

**Data** 2026-12-20

**Estado** Implementada — aguardando validação manual.

## Entrega

- Aba **Teste de Cartas** no Hero Lab com as 14 classes e os cinco graus de cada classe. O seletor de classe existente prepara o herói correspondente e o seletor de grau mostra os títulos do catálogo. **Adicionar à mão** aceita repetições até os três espaços da mão do laboratório.
- O laboratório usa o mesmo `CardHud`, `CardState`, fluxo de mira, `FieldCardExecutor` e `FieldCardVfx` do combate. O estado existe apenas na sessão local. Os pools do gameplay, as cartas legadas, a apresentação das cartas e os saves foram preservados.
- A aba inclui energia infinita opcional, reposição de energia, preparo de PV do herói, aliado e torre, redução de PV de inimigos, Varkhan, reset de cooldowns e limpeza de efeitos. Permanecem disponíveis os modos do herói, habilidades, geração de inimigos comuns, aliado ferido, limpeza de alvos e reset da arena. Varkhan usa o mesmo perfil de combate do chefe da campanha, sem o roteiro do encontro.
- Após a conferência manual, a prévia passou a usar apenas um preenchimento vermelho translúcido, com o centro e os eixos de `FieldCardArea`. [Detalhes da correção](cards-02.md#correção-do-indicador-de-área-na-cards-03)

## Validação manual pelo F5

O painel do Hero Lab usa três abas. **Herói** reúne atributos, modos de combate e recargas. **Teste de Cartas** concentra a prévia da carta, a mão e a energia. **Alvos** reúne os inimigos, Varkhan e o preparo de PV. A mão permanece ativa ao alternar entre as duas últimas abas. **Limpar alvos** e **Reiniciar cenário** ficam no rodapé.

1. Abra **F5 → Configurações → Laboratório de Heróis → Teste de Cartas**. Escolha a classe no seletor superior e o grau **I–V** na aba. Alterar a classe ou o nível do herói reinicia a arena e esvazia a mão. O [catálogo da CARDS-02](cards-02.md#cobertura) lista as cinco cartas de cada classe.
2. Na aba **Herói**, mantenha **Manual** no modo de combate para isolar a carta. Na aba **Alvos**, use o seletor de espécie e **Gerar inimigo** ou **Gerar grupo** para dano. Para cura e prioridade, use **Preparar PV** e os botões **Herói** e **Aliado**. Ajuste a torre com **Torre** e marque **Permitir dano à torre** para testar a absorção. Para execução, reduza inimigos comuns e Varkhan a 10% e confira a diferença de resultado.
3. Clique em **Adicionar à mão** e depois na carta. Nas manuais, mova a mira e confirme em uma **posição válida da arena**, com ou sem alvos presentes. Mesmo em terreno vazio, uma confirmação válida consome a carta e, em modo finito, a energia. Confira a área vermelha translúcida para 25%, 50% e 75%, inclusive perto das bordas. Pressione **Esc** em uma tentativa e clique fora da arena em outra. Ambas devem preservar a mão e o saldo. Cartas aleatórias, globais e prioritárias resolvem automaticamente.
4. Repita cada carta adicionando outra cópia. Use **Repor energia** ou **Energia infinita** conforme o cenário. Confira consumo único, dano total em ondas, pulsos, escudos, cura, duração dos buffs e os VFX indicados na especificação. Arme Hunter's Trap no trajeto dos inimigos e observe a detonação por contato. Para Necromancer, confira quantidades, expiração e limpeza de esqueletos.
5. Use **Zerar recargas**, **Limpar efeitos** e **Reiniciar cenário** para verificar os controles. Limpar efeitos preserva os alvos. Limpar alvos remove os inimigos e os efeitos. Reiniciar recria a arena, restaura PV e energia e esvazia a mão. Volte à aba **Herói** e confira as ações e os modos existentes.

No teste visual, use **Toxic Cloud** para conferir a área persistente até o quinto pulso. Lance **Meteor Storm** e **Arrow Rain** para conferir o fim de cada impacto, inclusive após a última onda de dano. Com dois lançamentos sobrepostos, cada área deve sumir quando seu próprio efeito terminar.

## Arquivos e pendências

- Cena e controles em `scenes/hero_lab.tscn` e `scripts/hero_lab.gd`. Integração compartilhada em `scripts/field_card_combat.gd`, `scripts/wave_sample.gd` e `scripts/card_sample.gd`. Indicador em `scripts/cards/field_card_aim_indicator.gd`. Apoio em `field_card_area.gd`, `card_state.gd`, `card_hud.gd`, `lightweight_enemy.gd`, `boss_catalog.gd`, `vertical_slice_battle.gd` e traduções EN/PT-BR.
- Revisão estática do catálogo, da integração e dos dados do PNG. Carregamento em Godot, comportamento funcional e legibilidade da interface aguardam o F5. CARDS-02 e CARDS-03 aguardam aceite manual. CARDS-04 depende de nova autorização.
