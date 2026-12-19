# Ashen Souls V2

Novo projeto independente na Godot. O projeto anterior permanece preservado e é usado somente como fonte de consulta e importação seletiva de recursos.

## Iniciar pelo plano

**Central de documentação V2:** https://github.com/patrck-dev/codex-game-studio/tree/main/ashen-souls/V2 — [GDD visual](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/gdd.html), [Design técnico](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/design.md), [Plano](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/development-plan.md), [Telas](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html) e [Guided Experience](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/guided-experience.html).

**Acompanhamento:** [Registro de desenvolvimento](docs/development-log.md) · [Plano de desenvolvimento e gates](docs/development-plan.md)

**Etapa atual:** V2-12.2 — Cartas temáticas (**implementada e testada**, com aceite pendente). [Relatório e cobertura](docs/reports/v2-12-2.md) · [Matriz das 14 classes](docs/reports/v2-12-1.md) · [Proveniência dos recursos](docs/asset-provenance.md).

Abra este projeto no Godot 4.7.2 e pressione **F5**. Abra **Coleção** para navegar pelas cartas ou escolha uma fase em **World** para ver o arsenal e testar as ofertas e o uso em combate. O **Laboratório de Heróis** continua no rodapé do World. O jogo abre em janela de 1600 × 900.

## Referências

- [Documento técnico oficial da nova versão](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/V2/design.md) — regras e decisões de produto; consultar capítulos relevantes.
- [HTML de especificação visual e interações](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/screens.html) — referência conceitual, não runtime.
- [Experiência guiada](https://patrck-dev.github.io/codex-game-studio/ashen-souls/V2/guided-experience.html) — sequência ilustrativa.
- [Projeto V1](https://github.com/patrck-dev/ashen-souls) — recursos reutilizáveis; **não modificar**.

O desenvolvedor já criou a pasta local V2 e este repositório. O Codex tem acesso às pastas locais V1 e V2: deve usar a **pasta V2 existente**, sem criar outro projeto, copiar assets seletivamente da V1 (nunca mover ou editar a origem), e preservar o V1 integralmente.

A UI usa nós nativos Godot e preserva os recursos visuais já aprovados. O Laboratório de Heróis da V2 usa o executor de combate da partida com um cenário independente do progresso permanente. Código, cenas, recursos e testes devem priorizar desempenho e arquitetura orientada a dados. Não executar etapas seguintes sem aceite.
