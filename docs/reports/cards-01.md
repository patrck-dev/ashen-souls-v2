# CARDS-01 — Catálogo e Collections

**Data:** 2026-12-20  
**Estado:** Implementada — aguardando validação manual.

## Entrega

- 70 cartas de campo no catálogo temático existente, cinco graus para cada uma das 14 classes. Cada entrada mantém o ID `<classe>_card_<grau>` e registra título e descrição em EN/PT-BR com fallback em inglês, ícone, custo por grau (1/1/2/3/3), ativação, alvos, área, parâmetros experimentais e referências VFX ordenadas.
- Cobertura de ativação: 27 manuais, 17 aleatórias, 25 globais e uma prioritária. Mapeados 14 ícones de classe e 70 arquivos VFX distintos em `assets/runtime/cards/`, sem ausências no inventário local. A energia usa `energy-bg.png`. A duração de referência é independente da duração dos efeitos temporizados.
- Correção pré-aceite dos ícones. Os 14 atlas locais têm 320×64 px e contêm 70 células ao todo. `FieldCard.display_icon()` retorna um `AtlasTexture` de 64×64 px por classe e grau, nos deslocamentos 0, 64, 128, 192 e 256 px. O componente compartilhado usa a mesma textura na galeria e no modal e fica pronto para reutilização no Hero Lab e no gameplay. Os PNGs originais foram preservados.
- Collections usa os dados aprovados na galeria e no modal. O componente visual já usado na mão de combate exibe o custo uma vez, no canto superior esquerdo. O filtro de tipo inclui híbridos com dano em Ofensiva. Os filtros de descoberta e a contagem mantêm o desbloqueio real.
- Ctrl+Alt+K na aba Collections, em execução pelo editor, abre todas as cartas para inspeção e limpa os filtros ao ativar. A opção começa desligada a cada entrada na aba e fica em memória. O catálogo de campo compartilha os IDs legados, enquanto o pool de combate continua lendo as definições legadas, incluindo Knight I–III. Nenhum save é migrado.

## Arquivos

- Dados e apresentação: `data/cards/thematic_catalog.tres`, `data/i18n/en.po`, `data/i18n/pt_BR.po`, `scripts/cards/field_card.gd`, `scripts/cards/theme_card_catalog.gd`, `scripts/cards/collection_catalog.gd`, `scripts/cards/card_button.gd` e `scripts/ui/collection_view.gd`.
- Progresso: `docs/card-implementation-plan.md`, `docs/development-plan.md`, `docs/development-log.md`, `docs/development-hub.html` e este relatório.

## Validação manual pelo F5

1. Abra o projeto no Godot e use **F5 → Jogar → Coleções**. Confira o contador de desbloqueios, as cartas viradas e os filtros disponíveis antes de pressionar Ctrl+Alt+K.
2. Pressione **Ctrl+Alt+K**. Confira as 14 classes, os cinco graus por classe e os custos 1/1/2/3/3. Cada carta deve mostrar apenas o ícone quadrado e centralizado do seu grau, tanto na galeria quanto no modal. Em Archer, confira a ordem Arrow Rain, Explosive Arrows, Hunter's Trap, Endless Rain e Skyfall. Abra também cartas de títulos longos e cartas híbridas. Confira a moldura, o custo centralizado no selo e a descrição sem recortes no modal. Feche pelo botão e por **Esc**.
3. Confira os filtros por classe, descoberta, tipo e energia. Pressione **Ctrl+Alt+K** novamente, depois saia e volte à aba. As cartas bloqueadas voltam a ficar viradas. Repita a leitura em inglês e PT-BR pelas Configurações.
4. Entre em batalha e verifique se as cartas legadas, a mão, a mira e o consumo continuam disponíveis. Confira a legibilidade do selo no leque e durante a mira.

A revisão foi estática. O carregamento Godot, a navegação e a legibilidade em execução aguardam o F5. Geometria, execução e comportamento dos VFX serão tratados na CARDS-02, após aceite manual e nova autorização.
