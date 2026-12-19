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
