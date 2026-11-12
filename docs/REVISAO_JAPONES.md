# Japonês para revisão de nativo

Regra (rodada T-362, fase 4): **ninguém inventa japonês novo**. Qualquer linha nova (placa, letreiro, pintura, fala)
entra aqui primeiro, com o contexto, e só vai para o jogo depois de revisada por um falante nativo.

## Linhas novas desta rodada

**Nenhuma.** A rodada de melhoria (controles, dica, HUD, textos, visual, desempenho) não criou nem alterou nenhum
texto em japonês. A interface continua sem kanji/kana (regra T-309); o japonês que existe está só no mundo do jogo.

## Onde está o japonês que já existe (se o Marco quiser mandar revisar)

| O quê | Onde | Observação |
| --- | --- | --- |
| Falas dos rivais (30 falas × vozes) | `docs/AUDIO_VOZES.md` e `docs/audio_vozes.csv` (colunas japonês / romaji / tradução) | Escritas nas tarefas T-276 a T-295 e conferidas pela transcrição do áudio, não por nativo |
| Placas e pinturas do asfalto (速度落とせ, ゴール, 2号線…) | `game/scripts/road3d/` (`SignAtlas`, `RoadFurniture`, `ArrivalCity`) | Termos de sinalização reais |
| Letreiros e neons da cidade, do posto do menu (丸八運輸, ドライブイン 24H, 営業中, 焼肉 炎…) | atlas `neon_*`, `ui/menu_bg/` | Nomes fictícios |
| Frases em caligrafia nas pinturas do caminhão | catálogo de pinturas (T-232) | Frases curtas de caminhoneiro |
| Selo 爆走 do logo | `ChromeLogo` / `NeonSeal` | Decisão do Marco (identidade) |

## Modelo para uma linha nova

| Onde aparece | Japonês proposto | Leitura | O que quer dizer | Quem propôs | Revisado por nativo? |
| --- | --- | --- | --- | --- | --- |
| (ex.: placa do pedágio) | | | | | não |
