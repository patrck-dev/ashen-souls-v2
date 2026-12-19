# V2 UI Refinement — registro de retomada (2026-12-19)

Baseline verificada em main: 7a89f0b8a0dc5649a9a5f8cb3463806a4a265d02. A conversa anterior foi recuperada por capturas fornecidas pelo desenvolvedor. Os commits ca6bb59 e 7a89f0b e os seis documentos abaixo foram conferidos no GitHub. Este registro não substitui suas especificações.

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
- R01.3: próxima implementação, tema nativo resources/ui/ashen_theme.tres, variações e componentes editáveis, cena isolada de demonstração. Cobrir estados, foco, scroll, popup, tooltip e textos longos EN/PT-BR. Reutilizar fontes e recursos; sem aplicação global a gameplay/Hero Lab. Não antecipar shell.
- R01.4: App Shell integrado primeiro ao World Map existente, sem modificar topologia; fallback legado até aceite.
- R01.5: comparação renderizada com protótipo em 1280×720, 1600×900 e 1920×1080, sem clipping ou sobreposição; aceite explícito pelo desenvolvedor.

## Backlog funcional recuperado das capturas
Hero Mastery: validar efeitos; Ultimate Skills: adiadas; Bestiary: validar catálogo e bônus; Relics: catálogo e efeitos incompletos; Relic Trials e Find on Map: pendentes; arsenal: apresentação completa pendente; persistência: validar integridade; áudio/settings e localização: revisão; onboarding: pendente. Estes itens não autorizam ampliação de escopo da R01.3.

## Limitações
Conferência documental e de histórico Git, sem execução Godot, comparação renderizada ou nova verificação binária dos assets. Nenhum runtime, save, combate ou economia alterado nesta retomada. Preservar regras existentes e registrar evidências por etapa. A divergência de status textual da R01.1 é resolvida pelo registro posterior de aceite; R01.2 ainda tem validação de importação pendente.
