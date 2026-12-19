# Ashen Souls V2

Novo projeto independente na Godot. O projeto anterior permanece preservado e é usado somente como fonte de consulta e importação seletiva de recursos.

## Iniciar pelo plano

**Plano de desenvolvimento e gates:** [docs/development-plan.md](docs/development-plan.md)

**Etapa atual:** V2-00 — Project Foundation (**planejada**; execução e aceite pendentes).

## Referências

- [Documento técnico oficial da nova versão](https://github.com/patrck-dev/codex-game-studio/blob/main/ashen-souls/card-world-expansion/design.md) — regras e decisões de produto; consultar capítulos relevantes.
- [HTML de especificação visual e interações](https://patrck-dev.github.io/codex-game-studio/ashen-souls/card-world-expansion/index.html) — referência conceitual, não runtime.
- [Experiência guiada](https://patrck-dev.github.io/codex-game-studio/ashen-souls/playable-experience/index.html) — sequência ilustrativa.
- [Projeto V1](https://github.com/patrck-dev/ashen-souls) — recursos reutilizáveis; **não modificar**.

O desenvolvedor já criou a pasta local V2 e este repositório. O Codex tem acesso às pastas locais V1 e V2: deve usar a **pasta V2 existente**, sem criar outro projeto, copiar assets seletivamente da V1 (nunca mover ou editar a origem), e preservar o V1 integralmente.

A UI inicial deve utilizar nós nativos Godot, `Theme`, `StyleBoxFlat` e placeholders. Não importar UI antiga, saves ou Hero Lab, nem criar imagens decorativas. Código, cenas, recursos e testes devem priorizar desempenho e arquitetura orientada a dados. Não executar etapas seguintes sem aceite.
