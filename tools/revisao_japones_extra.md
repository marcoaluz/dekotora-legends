<!-- Fonte das seções extras de docs/REVISAO_JAPONES.md (o gerador tools_dev/gen_voice_docs_t276.gd cola este arquivo no fim). -->

## Regras e japonês do mundo (T-362)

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

## T-380: kanji dos nomes dos chefes e das fases (PENDENTE DE NATIVO)

Proposta do Claude, **não conferida por falante nativo** (não afirmo que está certo). Usado só no MUNDO do jogo (placa do
caminhão, letreiro); a interface continua sem kanji. Fonte: `tools/gen_t370_data.py` (personagens) e
`tools/campaign_story_t380.py` (`STAGE_KANJI`, fases).

| Nome | Kanji proposto (sobrenome + nome) | Leitura | Ideia | Revisado por nativo? |
| --- | --- | --- | --- | --- |
| Daigo Tanaka | 田中大悟 | Tanaka Daigo | 大悟 = "grande despertar" | não |
| Reika Nakamura | 中村麗華 | Nakamura Reika | 麗華 = "bela e vistosa" (mesmo kanji do nome antigo) | não |
| Takeshi Mori | 森武 | Mori Takeshi | 武 = "guerreiro" | não |
| Ren Kurogane | 黒鉄蓮 | Kurogane Ren | 黒鉄 = "ferro negro"; 蓮 = lótus | não |
| Miyuki Kanzaki | 神崎美雪 | Kanzaki Miyuki | 美雪 = "bela neve" | não |
| Renji Kuroda | 黒田蓮司 | Kuroda Renji | escrita comum de Renji | não |
| Daichi Shirogane | 白銀大地 | Shirogane Daichi | 白銀 = "prata"; 大地 = "terra" | não |

| Fase | Kanji (só mundo) | Ideia | Revisado por nativo? |
| --- | --- | --- | --- |
| f02 | 首都高の夕暮れ | entardecer na via expressa | não |
| f03 | 湘南の雨 | chuva em Shōnan | não |
| f06 a f10 | 箱根再戦, 湘南再戦, 首都高再戦, 峠再戦, 湘南雨中再戦 | 再戦 = revanche | não |

Caminhões renomeados por conflito com nomes novos: `Naniwa Ryū-maru` → `Naniwa Tatsu-maru` (tatsu também é "dragão");
`Kurogane-maru` (do Yakuza) → `Shirogane-maru` (Kurogane agora é o sobrenome do Ren). Romaji, sem kanji na interface.

## T-479: kanji dos selos das molduras dos chefes (PENDENTE DE NATIVO)

Proposta do Claude, **não conferida por falante nativo**. Aparece no selo redondo da moldura N2 (e da moldura única)
de cada chefe (`game/assets/ui/boss_frames/<id>_kanji.svg`, desenho da fonte NotoSansJP). É um kanji sozinho, como
emblema; fica numa camada separada (`BossFrames.show_kanji`) porque a interface não usa kanji (T-309) e o Marco ainda
precisa aprovar a exceção (`docs/MOLDURAS_CHEFES.md`).

| Chefe | Kanji | Leitura | Ideia (de onde veio) | Revisado por nativo? |
| --- | --- | --- | --- | --- |
| Daigo Tanaka | 鋼 | hagane | aço; da música 鋼の魂 | não |
| Reika Nakamura | 鬼 | oni | demônio; das músicas 鬼火 e 紅蓮の牙 | não |
| Takeshi Mori | 祭 | matsuri | festival de Shōnan | não |
| Ren Kurogane | 風 | kaze | vento; da música 風を追い越して | não |
| Miyuki Kanzaki | 花 | hana | flor; da música 花よ、もう一度 | não |
| Renji Kuroda | 季 | ki | estação do ano; da música 帰らぬ季節 | não |
| Daichi Shirogane | 黒 | kuro | preto; da música 黒い旅路 | não |
