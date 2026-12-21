# Refinamento das cartas de campo

**Estado** Implementado para validação manual no Hero Lab, com pendências registradas.

## Cobertura

Foram ajustadas **68 das 70 cartas** das 14 classes. **62** têm os ajustes implementados conforme a especificação aplicável e **6** têm implementação parcial. **Wrath of Nature** e **Army of the Dead** foram preservadas, incluindo as entradas do catálogo. A situação individual está no [registro de ajustes](../card-adjustments.md).

Os indicadores de seleção usam vermelho para dano, verde para suporte e amarelo para híbridos. A cor da área de execução foi preservada conforme o escopo aprovado. O mesmo executor e renderizador atendem o Hero Lab e a arena. Distribuição de cartas, saves e progressão foram preservados.

## Parâmetros visuais adotados

| Grupo | Baseline visual |
|---|---|
| Distribuição | Distribuição radial estratificada dentro da elipse. Na arena inteira, grade estratificada com margem por célula. Distância e ordem recebem variação reproduzível por lançamento quando solicitado. |
| Archer | Arrow Rain usa três grupos de seis com intervalo visual de 0,28 s. Endless Rain usa 22 flechas com intervalos de 0,10–0,18 s e Skyfall usa 32 com intervalos de 0,055–0,10 s e inclinação alternada de 24°. Explosive Arrows usa oito pares de queda e explosão sincronizados às duas ondas. |
| Dano sequencial | Shadow Blades usa escala de 0,85× e intervalos de 0,055–0,08 s. Earthbreaker usa escala de 1,10×. Cataclysm usa 24 emissões visuais em grupos de um a três. Sword Storm e Royal Bladestorm mantêm 15 e 24 pontos. King's Judgment usa 36. |
| Ampliação e movimento | Ancient Awakening usa 14 focos. Arcane Convergence, Arcane Rain e Arcane Singularity usam 20, 16 e 32 focos. Inferno usa amplitude de movimento de 22 px com fade-out de 0,5 s. Meteor Storm usa 24 impactos, círculos de raio 18 px por 0,35 s, meteoros a 1,15× e intervalos de 0,065–0,11 s. |
| Posicionamento | Veil of Shadows usa 1,225× e deslocamento vertical de −12 px. Nature's Embrace usa 1,20× e Bone Field, 0,85×. Bubble Shield e Guardian's Oath descem 8 px. O halo de Divine Protection sobe 70 px. O ajuste de frente e atrás acompanha o pivô do alvo. |
| Transições | Todos os VFX de cartas mantêm 12 fps. A janela do efeito limita o início de novas repetições, e os ciclos já iniciados terminam na velocidade original. Após o uso da carta, o marcador de área começa um fade de 0,5 s, independente dos VFX. Apenas a névoa fina de Death's Dominion usa fades de 1,1 s. |

Os parâmetros estão no catálogo, com exceção das constantes compartilhadas de geometria, quedas e avisos no renderizador. Contagens, escalas e intervalos são visuais e independentes da aplicação mecânica.

A Hunter's Trap usa 14 animações em sete pares simétricos, com seis armadilhas mecânicas. Sua área passou de 50% para 38% da arena.

## Pendências

| Carta | Implementado | Decisão pendente |
|---|---|---|
| Death's Judgment | Cinco grupos de quatro VFX em intervalos de 0,2 s. | A janela atual de dano instantâneo é menor que a sequência. Definir a janela antes de sincronizar o final. |
| Cataclysm | Sequência global dessincronizada com 24 emissões. | Definir como sincronizar o término com a marca da área sem prolongar o dano instantâneo. |
| Greater Restoration | Cura instantânea integral e VFX em primeiro plano com escala de 1,5×. | Taxa da regeneração prevista para 5 s. A regeneração anterior foi substituída pela cura confirmada. |
| Divine Grace | Cura integral imediata e duas camadas visuais acompanhando o herói. | Duração, raio, dano, cadência e regra de acumulação da aura. A cura periódica anterior foi substituída pela cura confirmada. |
| Raise Dead | Um ciclo por esqueleto, com tentativa de nascimento no centro e pontos livres próximos. | Percentual da área reduzida. |
| Heaven's Wrath | Quantidade visual dobrada na arena e suporte mecânico preservado. | Duração da nova janela de dano e relação temporal com o dano imediato atual. |

Os aumentos de 5% por segundo e demais sugestões de balanceamento ainda abertas não foram adotados.

## Código, limites e validação

- [Catálogo](../../data/cards/thematic_catalog.tres) e [recurso de carta](../../scripts/cards/field_card.gd) guardam perfis visuais, descrições EN/PT-BR e parâmetros mecânicos autorizados.
- [Geometria](../../scripts/cards/field_card_area.gd), [executor](../../scripts/cards/field_card_executor.gd) e [renderizador](../../scripts/cards/field_card_vfx.gd) compartilham posicionamento, cadência, avisos, animações de queda, acompanhamento e fades. O [fluxo de mira](../../scripts/field_card_combat.gd) aplica a cor de seleção.
- O aumento de quantidade cria mais sprites em alguns lançamentos. Texturas são reutilizadas, avisos e animações usam o mesmo avanço existente e o dano continua resolvido em lote. Desempenho em execução, sincronização e legibilidade permanecem a conferir.
- Revisão estática apenas. Para validação manual, abra **F5 → Configurações → Laboratório de Heróis → Teste de Cartas** e selecione classe e grau. Confira primeiro as cores de Sacred Ground, Wild Growth e Acid Rain. Em seguida confira as quedas de Archer, o fim de Toxic Cloud, o movimento de Inferno, o centro fixo de Pillars of Fire e os círculos de Meteor Storm. As mudanças mecânicas estão no catálogo e no registro por carta.
