# Créditos dos murais

| artista | título | data | museu | número do objeto | link | licença | o que mudamos |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Chrome Dynasty: Truck Dekotora (Claude, por código) | Gueixa, grande onda e sol nascente (baú rosa, T-218) | 2026-10-26 | — | — | `blender/scripts/lib/tex_mural_t218.py` | nossa (feita por código, sem imagem de terceiros) | arte original: formas geométricas em numpy (gueixa com coque e kanzashi, onda com garras de espuma, Fuji, sakura, seigaiha) + tubos de neon com mapa de emissão próprio (`mural_geisha_emit.png`). Sem texto/kanji. Mesma arte nos dois lados (a UV do lado esquerdo é espelhada para a composição ler igual) |

Um mural por lado (esquerdo e direito são artes diferentes); kanji/texto NUNCA espelhado. Obras só de domínio público/CC0, repintadas por nós.

## T-232 — 12 murais (2 lados cada), 12 traseiras e 9 tetos

**Toda a arte é nossa, desenhada por código** (`blender/scripts/lib/paint2d.py` + `lib/t232_*.py`, numpy, determinística;
`blender/scripts/build_t232_paint.py`). **Nenhuma imagem de terceiros foi baixada, recortada, traçada nem repintada**: as
obras abaixo serviram só de referência de tipo e composição (pose, tema), olhadas e não usadas como pixels. Escolha do
Claude: o mural da gueixa (T-218, aprovado) mostrou que o estilo vetorial de aerógrafo por código fica coerente no jogo,
e assim não entra pixel de terceiros (licença mais limpa) e tudo se regera a partir do repositório. Kanji: fonte de pincel
**Yuji Syuku** (Kinuta Font Factory, SIL OFL 1.1, `blender/fonts/`), cada caractere conferido na tabela `cmap` da fonte
(sem tofu). Nenhum kanji é espelhado (o jogo garante u × v = normal em todas as faces).

| peça | o que é | referência de tipo/composição (domínio público; só olhada) | o que fizemos |
| --- | --- | --- | --- |
| `mural_ryu_kumo` | dragão verde nas nuvens (dir.: lua cheia e pérola; esq.: tempestade com raios) | dragões nas nuvens da tradição de Hokusai e Kawanabe Kyōsai (tipo, sem obra específica) | corpo em tubo com escamas e placas por código, cabeça, juba, chifres, bigodes, garras, nuvens ruyi |
| `mural_ryu_nami` | dragão azul saindo do mar (dir.); dragão dourado sobre redemoinho e Fuji (esq.) | Hokusai, *Sob a onda de Kanagawa*, c. 1830–32, The Met JP1847, [link](https://www.metmuseum.org/art/collection/search/45434) (Open Access, domínio público; conferido) | onda desenhada por nós (forma própria, a mesma do mural da T-218), dragão, sol, seigaiha |
| `mural_tora_take` | tigre rugindo no bambuzal (dir.); rosto do tigre (esq.) | Kishi Ganku, *Tigre*, rolo, início do séc. XIX, The Met 36.100.11, [link](https://www.metmuseum.org/art/collection/search/49063) e *Tigre*, 1790, The Met 14.76.21, [link](https://www.metmuseum.org/art/collection/search/49061) (Open Access) | tigre de formas unidas por código, listras procedurais, bambu, sol |
| `mural_tora_yuki` | tigre saltando na neve sob a lua (dir.); tigre e pinheiro nevado com Fuji (esq.) | escola de Hokusai, *Tigre*, séc. XIX, The Met 38.106.4, [link](https://www.metmuseum.org/art/collection/search/57300) (Open Access) | tigre, neve, pinheiro e lua por código |
| `mural_nami_fuji` | grande onda e Fuji ao amanhecer com barcos (dir.); ondas, redemoinhos e lua (esq.) | Hokusai, *Sob a onda de Kanagawa* (acima) | onda/redemoinho/seigaiha nossos; barcos simplificados |
| `mural_kabuki` | ator com kumadori vermelho (dir.); leão do kabuki de juba branca entre peônias (esq.) | retratos de atores de Sharaku (1794) e o *renjishi* (tipo) | rosto simétrico e maquiagem por código |
| `mural_musha` | samurai azul com chifres dourados entre chamas (dir.); samurai vermelho com lua crescente (esq.) | guerreiros de Kuniyoshi (*108 heróis do Suikoden*, tipo) | elmo, máscara, armadura em lâminas, espada e estandartes (brasões inventados, sem texto) |
| `mural_bijin_ogi` | dama com leque, quimono de sakura e Fuji (dir.); dama de quimono de ondas sob a lua (esq.) | bijin-ga de Utamaro e Eishi (tipo) | figura de frente por código (mesmo traço da gueixa da T-218) |
| `mural_bijin_tsuki` | dama de cabelo solto com sombrinha, glicínias e lua (dir.); dama no rio com vaga-lumes (esq.) | bijin-ga (tipo) | idem |
| `mural_hoo` | fênix sobre nuvens douradas (dir.); grous sobre o mar com pinheiro (esq.) | aves e flores de Hokusai/Hiroshige (tipo) | penas, plumas com olhos e asas por código |
| `mural_men` | hannya e oni entre chamas e raio (dir.); kitsune, Noh e tengu com lanternas (esq.) | máscaras tradicionais de Noh/kyōgen e de festival (tipo) | máscaras simétricas por código |
| `mural_koi` | carpa subindo a cachoeira (dir.); carpas num lago com nenúfares (esq.) | carpa na cachoeira (tema tradicional, tipo) | carpas em tubo com escamas, nenúfares |
| `rearpaint_*` (12) | rosto no meio + kanji vertical dos 2 lados + fresta das portas: dragão 昇龍/天翔, tigre 猛虎/咆哮, hannya 般若/夜叉, oni 鬼神/豪胆, raposa 稲荷/狐火, tengu 天狗/鞍馬, Noh 能楽/幽玄, kabuki 歌舞伎/見得, gueixa 花魁/夜桜, leão 獅子/牡丹, fênix 鳳凰/瑞祥, carpas 錦鯉/登龍門 | as mesmas acima | arte separada do mural (decisão 8 do Marco) |
| `roofpaint_01..09` | 一番星, 男花道, 爆走, 御意見無用, 唯我独尊, 義理人情, 浪漫街道, 天下御免, 夜明けまで (decisão 7) em caligrafia vertical sobre fundo pintado | — | texto Yuji Syuku com contorno e halo neon; fundos por código |

## T-242 — murais e traseiras a partir de obras prontas (domínio público / CC0)

Pedido do Marco: imagens mais detalhadas, prontas, sem direito autoral, mantendo o **efeito de luz** da noite só em
pontos escolhidos. Escolha do Claude: as **mesmas peças** da T-232 trocam de arte (mesmo id: quem já comprou ganha a
versão nova; a rede e os rivais não mudam). As outras pinturas da T-232 continuam com a arte por código.

**Regras seguidas**: só acervos com licença escrita na própria ficha da obra — The Met Open Access (campo
`isPublicDomain: true` = CC0) e Cleveland Museum of Art Open Access (campo `share_license_status: CC0`); todas as obras são
de 1668 a 1866 (autores mortos há mais de 125 anos). Nada de jogos, Pinterest, wallpapers ou IA. As imagens originais
**não vão para o Git** (ficam em `blender/renders/t242/fontes/`, baixadas por `python -I tools/fetch_t242_sources.py`);
no jogo só entra o recorte final. Nenhum kanji/assinatura é espelhado (o jogo nunca espelha a arte, e nenhum lado foi
invertido por nós). O Art Institute of Chicago ficou de fora só porque a API bloqueou o acesso automático (Cloudflare).

**O que fizemos em cada obra** (`blender/scripts/build_t242_ukiyoe.py`, tabelas `lib/t242_registry.py` e
`lib/t242_sources.py`): recorte na proporção do baú (4:1 nos murais; a traseira põe o retrato num quadro dourado no meio
com o kanji da T-232 dos lados); esticamento horizontal de no máximo 12% (20% no biombo de Sekkei) e, se ainda faltar,
a borda é completada com a cor da borda esfumada; **tratamento de cor** (`lib/t242_photo.py`, `tone`): níveis pelo
preto/branco da própria obra, papel/seda claro escurecido e tingido de sépia (biombos de seda: forte; gravuras: leve,
para não escurecer os rostos, que são do mesmo papel), saturação +10–25% e gama 1,05–1,12. O desenho não é alterado.
Murais de retratos (Sharaku, Utamaro) são 3 gravuras lado a lado com moldura de neon.

**Brilho noturno desenhado à mão** (só nesses pontos; o resto da obra acende fraco, 20%, como a luz das luzinhas do baú
na T-232, que usava 30% na arte inteira): olhos dos tigres (amarelo-esverdeado ou azul, como pintados), sol nascente de
Ise (só acima do horizonte), lua crescente de Kuniyoshi, 22 vaga-lumes no tríptico de Utamaro (só existem de noite),
o feixe de luz do tríptico de Kuniyoshi, a lâmina da espada de Imai Kanehira (Kunisada), as molduras de neon dos
retratos e o kanji das traseiras. A máscara aparece nas folhas `docs/capturas_t242/` (quadro de baixo de cada lado).

| artista | título | data | museu | número do objeto | link | licença | onde está |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Yamaguchi Sekkei (1644–1732) | Lions and Tigers in Peony and Bamboo (par de biombos; usamos o dos tigres) | 1668 | Cleveland Museum of Art | 1972.10 | [página](https://clevelandart.org/art/1972.10) · [imagem](https://openaccess-cdn.clevelandart.org/1972.10/1972.10_print.jpg) | CC0 (`share_license_status: CC0`) | `mural_tora_take` lado esq. |
| Soga Nichokuan (ativo c. 1625–1660) | Tiger (biombo) | early to mid-1600s | Cleveland Museum of Art | 1985.134.2 | [página](https://clevelandart.org/art/1985.134.2) · [imagem](https://openaccess-cdn.clevelandart.org/1985.134.2/1985.134.2_print.jpg) | CC0 (`share_license_status: CC0`) | `mural_tora_take` lado dir. |
| Kishi Ganku (1749/56–1838) | Tiger Family (biombo da direita do par) | early 1800s | Cleveland Museum of Art | 1983.3.1 | [página](https://clevelandart.org/art/1983.3.1) · [imagem](https://openaccess-cdn.clevelandart.org/1983.3.1/1983.3.1_print.jpg) | CC0 (`share_license_status: CC0`) | `mural_tora_yuki` lado dir. |
| Kishi Ganku (1749/56–1838) | Tiger Family (biombo da esquerda do par) | early 1800s | Cleveland Museum of Art | 1983.3.2 | [página](https://clevelandart.org/art/1983.3.2) · [imagem](https://openaccess-cdn.clevelandart.org/1983.3.2/1983.3.2_print.jpg) | CC0 (`share_license_status: CC0`) | `mural_tora_yuki` lado esq. |
| Kishi Ganku (1749–1838) | Tiger (rolo vertical) | early 19th century | The Metropolitan Museum of Art | 36.100.11 | [página](https://www.metmuseum.org/art/collection/search/49063) · [imagem](https://images.metmuseum.org/CRDImages/as/original/36_100_11_O2.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `rearpaint_tora` traseira |
| Tōshūsai Sharaku | Ichikawa Omezō I as Yakko Ippei | 1794 | The Metropolitan Museum of Art | JP196 | [página](https://www.metmuseum.org/art/collection/search/36673) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130177.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado dir. |
| Tōshūsai Sharaku | Bandō Hikosaburō III as Sagisaka Sanai | 1794 | The Metropolitan Museum of Art | JP2823 | [página](https://www.metmuseum.org/art/collection/search/37359) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130229.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado dir. |
| Tōshūsai Sharaku | Ichikawa Komazō III as Shiga Daishichi | 1794 | The Metropolitan Museum of Art | JP2649 | [página](https://www.metmuseum.org/art/collection/search/37352) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130222.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado dir. |
| Tōshūsai Sharaku | Ichikawa Ebizō (Danjūrō V) as Takemura Sadanoshin | 1794 | The Metropolitan Museum of Art | JP3114 | [página](https://www.metmuseum.org/art/collection/search/37368) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130194.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado esq. |
| Tōshūsai Sharaku | Sakata Hangorō III as Fujikawa Mizuemon | 1794 | The Metropolitan Museum of Art | JP1522 | [página](https://www.metmuseum.org/art/collection/search/37331) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130188.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado esq. |
| Tōshūsai Sharaku | Bandō Mitsugorō II as Ishii Genzō | ca. 1794 | The Metropolitan Museum of Art | JP3113 | [página](https://www.metmuseum.org/art/collection/search/37367) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130249.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_kabuki` lado esq. |
| Tōshūsai Sharaku | Ōtani Oniji III as Yakko Edobei | 1794 | The Metropolitan Museum of Art | JP2822 | [página](https://www.metmuseum.org/art/collection/search/37358) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP130228.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `rearpaint_kabuki` traseira |
| Kitagawa Utamaro | A Courtesan | c. 1790s | The Metropolitan Museum of Art | JP1663 | [página](https://www.metmuseum.org/art/collection/search/40601) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP135592.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_ogi` lado dir. |
| Kitagawa Utamaro | Woman Holding Up a Parasol (Ten Classes of Women's Physiognomy) | ca. 1792–93 | The Metropolitan Museum of Art | JP2730 | [página](https://www.metmuseum.org/art/collection/search/55319) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP141292.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_ogi` lado dir. |
| Kitagawa Utamaro | The Courtesan Konosumi (Beauties of the Southern Quarter) | ca. 1793–94 | The Metropolitan Museum of Art | JP1367 | [página](https://www.metmuseum.org/art/collection/search/53689) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP135598.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_ogi` lado dir. |
| Kitagawa Utamaro | Women Worshipping the Rising Sun between the Twin Rocks at Ise (tríptico) | c. 1790s | The Metropolitan Museum of Art | JP1680 | [página](https://www.metmuseum.org/art/collection/search/37340) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP144590.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_ogi` lado esq. |
| Utagawa Kuniyoshi | Autumn, from Women's Pleasures of the Four Seasons (tríptico) | ca. 1844–46 | The Metropolitan Museum of Art | JP3136 | [página](https://www.metmuseum.org/art/collection/search/56684) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP146825.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_tsuki` lado dir. |
| Kitagawa Utamaro | Catching Fireflies (Hotaru gari) (tríptico) | ca. 1796–97 | The Metropolitan Museum of Art | JP151 | [página](https://www.metmuseum.org/art/collection/search/36630) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP144584.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_bijin_tsuki` lado esq. |
| Kitagawa Utamaro | Hanaōgi of the Gomeirō (Comparing the Charms of Beauties) | ca. 1794–95 | The Metropolitan Museum of Art | JP1676 | [página](https://www.metmuseum.org/art/collection/search/53654) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP141287.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `rearpaint_bijin` traseira |
| Tsukioka Yoshitoshi | Masakiyo's Challenging Battle, from Taiheiki (tríptico) | 1866 | The Metropolitan Museum of Art | 2005.351a–c | [página](https://www.metmuseum.org/art/collection/search/72829) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP147714.jpg) | CC0 (Open Access, `isPublicDomain: true`) |  |
| Utagawa Kuniyoshi | Shōtoku Taishi Destroying Mononobe no Moriya (tríptico) | 1852 | The Metropolitan Museum of Art | JP1115.3a–c | [página](https://www.metmuseum.org/art/collection/search/893319) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP149160.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_musha` lado esq. |
| Utagawa Kunisada | Battle of Awazugahara (tríptico) | mid-19th century | The Metropolitan Museum of Art | JP1115.5a–c | [página](https://www.metmuseum.org/art/collection/search/893321) · [imagem](https://images.metmuseum.org/CRDImages/as/original/DP149162.jpg) | CC0 (Open Access, `isPublicDomain: true`) | `mural_musha` lado dir. |

## Como o Marco adiciona imagens

**Imagens suas (criadas por você ou geradas por IA por você)** (T-299, o jeito mais simples): ponha o PNG/JPG em
`docs/Murais/Pinturas/<Grupo>/` (ex.: `docs/Murais/Pinturas/Dragon/Dragão azul.png`) e me peça "importar os murais novos".
Eu rodo `python -I tools/import_murais_t299.py --scan` (lista o que é novo, o que é cópia repetida e o que já está no
jogo), olho cada imagem nova, anoto rosto/lado/brilho na tabela `blender/scripts/lib/t299_murais.py` e rodo
`python -I tools/import_murais_t299.py --sheet <PASTA_ABS>/docs/capturas_t299` (só gera o que falta) + as miniaturas e
`bash tools/capture_t299.sh`. Melhor tamanho: largo (3:1 ou 16:9, pelo menos 1536 px de largura); o rosto/cabeça olhando
para um lado ajuda a escolher o lado do caminhão. Se tiver texto/kanji, eu não espelho.

**Obras de museu (domínio público / CC0)** (T-242):

1. **Onde achar** (só estes, ou outro acervo que escreva CC0/Public Domain na ficha da obra): The Met
   (metmuseum.org, filtro "Open Access"), Cleveland Museum of Art (clevelandart.org, filtro "Open Access"/CC0),
   Art Institute of Chicago (artic.edu, "Public Domain"), Rijksmuseum (CC0), Wikimedia Commons só com etiqueta
   "PD-old"/"Public domain" de obra antiga. Dica: trípticos de Kuniyoshi, Kunisada, Utamaro (largos) e biombos (byōbu).
   **Nunca**: jogos, Pinterest, wallpapers, sites sem licença escrita, imagens feitas por IA.
2. **Formato**: JPG ou PNG, o maior que o acervo der. Mural de lado: obra larga (ideal 4:1, mínimo 2048 x 512 no trecho
   usado); traseira: ~5:4 ou retrato vertical (mínimo 1280 x 1024 no trecho usado); teto: 1:4 (mínimo 512 x 2048).
3. **Onde colocar**: na pasta `docs/Murais/` (ex.: `docs/Murais/kuniyoshi_baleia.jpg`) e, no mesmo pedido, me mande o
   **link da página da obra** (é de lá que eu confiro e anoto a licença).
4. **O que eu faço** (Claude): anoto a obra em `blender/scripts/lib/t242_sources.py` (arquivo, link, autor, data, museu,
   número, licença), escolho o recorte e o lado em `lib/t242_registry.py` e desenho a máscara de brilho (olhos, lua, sol,
   chamas, lanternas, raios) por coordenadas. Depois:
   ```
   python -I tools/fetch_t242_sources.py                     (obras que vêm de link; as da docs/Murais já estão lá)
   blender -b --factory-startup -P blender/scripts/build_t242_ukiyoe.py -- --sheets <PASTA_ABS>/docs/capturas_t242
   bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/paint_t232/mural game/assets/vehicles/dekotora/paint_t232/rear
   python -I tools/gen_t242_data.py                           (nome na loja e licença no catálogo)
   ```
   O build procura a imagem primeiro em `docs/Murais/` e depois em `blender/renders/t242/fontes/`. Imagens grandes em
   `docs/Murais/` entram no Git se forem commitadas: prefira deixar só o link anotado e a imagem fora do commit.

## T-242 (ampliação) — murais estilo anime gerados pelo Marco (EXCEÇÃO dele; NO JOGO desde a T-303, ver o fim)

Origem de todos: **gerada pelo Marco (Gemini)**, uso por decisão dele (registrado em `docs/DECISOES.md`, T-242). Sem link de
museu. Só personagens adultas, sem nudez explícita; nenhum texto/kanji nas imagens. Arquivos em `docs/Murais/` (fora do
Git). Recortes e brilho: `blender/scripts/lib/t242_anime.py`; folha para aprovar: `docs/capturas_t242/anime_proposta.png`.

| arquivo (docs/Murais) | tamanho | peça proposta | lado | recorte |
| --- | --- | --- | --- | --- |
| `laterado D.jpeg` | 2064 x 512 | `mural_anime_neon` | direito | inteira |
| `lateral esquerdo.jpeg` | 2064 x 512 | `mural_anime_neon` | esquerdo | inteira |
| `lateral 4.jpeg` | 2064 x 512 | `mural_anime_quimono` | direito | inteira |
| `lateral esquerdo 2.jpeg` | 2064 x 512 | `mural_anime_quimono` | esquerdo | inteira |
| `lateral.png` | 1536 x 1024 (tarja preta) | `mural_anime_lua` | direito | faixa do meio 19–62% da altura |
| `lateral 2.png` | 1536 x 1024 (tarja preta) | `mural_anime_cyber` | direito | faixa do meio 17–60% da altura |
| `lateral 3.png` (4 faixas) | 1536 x 1024 | `mural_anime_kitsune` (faixas 1 e 4), `mural_anime_cyber` (faixa 2), `mural_anime_lua` (faixa 3) | ver peça | cada faixa cortada em 4:1 mantendo a personagem |

## T-258 — grupo "Wallpapers" (arte digital criada pelo Marco) — como colocar

As pinturas da garagem (mural, traseira, teto) ficam em dois grupos: **Pinturas** (obras de museu, arte por código e os
murais anime já montados) e **Wallpapers** (arte digital criada: ilustração, anime, neon, realista). Na garagem há os
botões Todos / Pinturas / Wallpapers. Origem nos créditos: **"gerada pelo Marco (Gemini)"**, uso por decisão dele.
Regras: só personagens adultas, sem nudez explícita; texto/kanji pode existir na imagem (o jogo nunca espelha a arte).

1. Pasta: `docs/Murais/wallpaper/` (fora do Git).
2. Nome do arquivo = `<nome>_<tipo>.png` (ou .jpg), `<nome>` em minúsculas, números e `_`:
   | tipo | arquivo | tamanho ideal |
   | --- | --- | --- |
   | mural, lado direito | `<nome>_mural_d.png` | 2048 x 512 (4:1) |
   | mural, lado esquerdo | `<nome>_mural_e.png` (obrigatório junto com o direito) | 2048 x 512 (4:1) |
   | traseira (portas) | `<nome>_traseira.png` | 1280 x 1024 (5:4) |
   | teto (o alto da imagem = frente do caminhão) | `<nome>_teto.png` | 512 x 2048 (1:4) |
   Ex.: `dragao_neon_mural_d.png` + `dragao_neon_mural_e.png` viram o mural `wall_dragao_neon`.
3. Brilho noturno (opcional): `<arquivo>_brilho.png` do mesmo tamanho, branco onde acende (lua, olhos, neon). Sem ela,
   acende só o que já é luz forte e colorida na imagem (nunca a pele).
4. O que eu (Claude) rodo:
   ```
   blender -b --factory-startup -P blender/scripts/build_t258_wallpapers.py -- --sheet <PASTA_ABS>/docs/capturas_t258
   (o Marco aprova docs/capturas_t258/wallpaper_proposta.png; depois:)
   blender -b --factory-startup -P blender/scripts/build_t258_wallpapers.py -- --install
   python -I tools/gen_t258_data.py
   bash tools/import_textures_3d.sh game/assets/vehicles/dekotora/paint_wall/mural game/assets/vehicles/dekotora/paint_wall/rear game/assets/vehicles/dekotora/paint_wall/roof
   ```
   Imagem com nome fora do padrão é ignorada (o build avisa qual).

**Sugestão para os 5 murais anime pendentes (T-242, `anime_proposta.png`)**: entram no grupo **Wallpapers** (são imagens
criadas, não pinturas), assim que o Marco aprovar.

## T-266 — tema Praia (arte do Marco, criada por ele) — no jogo, grupo Wallpapers

Origem: **arte do Marco (criada por ele)**, uso por decisão dele. 8 PNGs em `docs/Murais/Paria/` (fora do Git; os
originais **não foram alterados nem apagados**). Personagens adultas, sem nudez explícita. Nenhuma das 7 imagens de mural
tem texto; a traseira tem kanji (夏の海, キツネ, 仲間), e a traseira nunca é espelhada.
Script próprio (recorte, rosto e brilho escolhidos à mão por imagem): `blender/scripts/build_t266_praia.py` com a tabela
`blender/scripts/lib/t266_praia.py`; catálogo/.tres/nome pelo mesmo `tools/gen_t258_data.py --manifest` dos wallpapers.

| arquivo (docs/Murais/Paria) | tamanho | serve melhor em | peça | por quê |
| --- | --- | --- | --- | --- |
| `Raposa Loira na Praia Tropical-4.png` | 2172 x 724 (3:1) | lateral **direita** | `wall_praia_raposa_dourada` (dir.) | rosto à direita = olha para a frente do caminhão |
| `Raposa Dourada na Praia Tropical-3.png` | 2172 x 724 | lateral **esquerda** | `wall_praia_raposa_dourada` (esq.) | rosto à esquerda (a frente, nesse lado) |
| `Raposa Tropical em Dia de Praia.png` | 2172 x 724 | lateral **direita** | `wall_praia_raposa_tropical` (dir.) | rosto à direita |
| `Raposa Dourada na Praia Tropical-5.png` | 2172 x 724 | lateral **esquerda** | `wall_praia_raposa_tropical` (esq.) | rosto à esquerda |
| `Gatinha Anime na Praia Tropical.png` | 2172 x 724 | lateral **direita** | `wall_praia_amigas` (dir.) | rosto à direita |
| `Paraíso Tropical das Garotas Raposa.png` | 2172 x 724 | lateral **esquerda** (ou wallpaper de tela) | `wall_praia_amigas` (esq.) | as 4 personagens juntas: par com a gatinha (mesma personagem) |
| `Garota Raposa na Praia Tropical-2.png` | 2172 x 724 | **teto** (girada 90°) | `wallroof_praia_raposa` | a 7ª imagem não tem par para o outro lado; no teto não precisa de par |
| `parte de traz - praia.png` | 1536 x 1024 (folha com painéis) | **traseira** | `wallrear_praia_verao` (painel 夏の海) e `wallrear_praia_amigas` (raposa + coelhinhas) | só a faixa de cima (as fichas de personagem embaixo ficam de fora) |

- **Murais 3:1** (o baú vai de 2,6:1 no Canter a 7:1 na carreta): o jogo corta seguindo o **rosto** (`focus`) e guarda pelo
  menos 45% da altura (`keep`); só a carreta estica, 5,8% (nada visível). Os outros baús não esticam.
- **Traseira**: cada painel tem 765 x 637 (1,20:1), quase a proporção real das portas (1,07 a 1,26:1): corta no máximo
  11% das laterais, nunca o rosto, e não estica. No painel das amigas a linha branca entre a raposa e as coelhinhas cai
  quase no meio, onde fica a fresta das duas portas.
- **Brilho noturno** só em pontos escolhidos (flor roxa do cabelo, óculos de coração, drinques, lanterna, kanji); o resto
  acende fraco (20%), como as outras pinturas.
- **Peso** (medido): originais 20,61 MB (8 PNGs, fora do jogo). No Git: 10,85 MB (18 PNGs com filtro por linha, mesmos
  pixels). No APK Android vai a textura ETC2 com mipmaps: **4,42 MB** (≈3,6 MB comprimidos no APK); antes da redução
  (murais 2048 x 684) eram 7,16 MB. Murais em 1536 x 512 = a mesma densidade de pixels por metro dos murais da T-232.

## T-299 — imagens do Marco em `docs/Murais/Pinturas/` (Animal, Demon, Dragon, Mascara) — no jogo, grupo Pinturas

Origem: **arte do Marco, gerada por IA por ele** (os nomes dos arquivos são os títulos do gerador), uso por decisão dele.
Nada de museu nem de terceiros; **não é domínio público**: é arte dele, usada no jogo por decisão dele. Sem personagens
humanos (animais, oni, dragões e máscaras). Os originais ficam em `docs/Murais/Pinturas/` (fora do Git) e **não foram
alterados nem apagados**. Grupo **Pinturas** porque o Marco pôs na pasta "Pinturas" (trocar para Wallpapers = um campo).

**Como foi feito** (`blender/scripts/build_t299_murais.py`, tabela `blender/scripts/lib/t299_murais.py`, dados e
varredura `python -I tools/import_murais_t299.py`): **uma textura por imagem** (cor em JPG q92 + emissão PNG em 1/4,
`game/assets/vehicles/dekotora/paint_t299/`); cada peça usa **recortes** dela (`crop` no catálogo): a mesma imagem no
mural, na traseira e no teto não pesa nada a mais no APK. Recortes por proporção (o jogo escolhe o mais perto da face):
mural 3:1 (baús e caçamba, segue o rosto, `keep` 0,45) e faixa 20:1 (tampas da graneleira/Lona verde); traseira 1,17:1
(portas), 2,2:1 (caçamba) e 5:1 (tampa de trás); teto = recorte 3:1 girado (cabeça do dragão para a frente). Cor quase
igual à original (níveis e gama leves). **Espelho** (lado esquerdo) só em imagem SEM texto (panteras, tigre, dragões);
as do oni (鬼, 鬼神), a placa do torii e o símbolo dourado da galeria nunca são espelhados. Brilho noturno só em pontos
escolhidos (olhos, lua/sol, lanternas, chamas azuis, joias das máscaras); o resto acende fraco (20%).

| arquivo (docs/Murais/Pinturas) | tamanho | texto? | usos no jogo |
| --- | --- | --- | --- |
| `Animal/Pantera Lunar no Bosque de Bambu.png` | 1672 x 941 | placa do torii | `mural_pantera_lua` (dir.), `rearpaint_pantera_lua` |
| `Animal/Pantera Negra sob a Lua na Floresta.png` | 1672 x 941 | não | `mural_pantera_lua` (esq., espelhada: rosto para a frente), `rearpaint_pantera_negra` |
| `Animal/Tigre Branco Sob a Lua Mística.png` | 1536 x 1024 | não | `mural_tigre_branco` (dir. e esq. espelhada), `rearpaint_tigre_branco` |
| `Demon/Oni Samurai sob a Lua Cheia.png` | 1672 x 941 | 鬼 | `mural_oni_lua` (esq.), `rearpaint_oni_lua_cheia` (com o 鬼) |
| `Demon/Oni sob a Lua Vermelha.png` | 1672 x 941 | 鬼 | `mural_oni_lua` (dir.), `rearpaint_oni_lua_vermelha` |
| `Demon/Oni Sob a Lua no Templo Japonês.png` | 1536 x 1024 | 鬼神 | `mural_oni_templo` (dir.), `rearpaint_oni_templo` (com o 鬼神) |
| `Demon/Oni Samurai sob a Lua de Sakura.png` | 1536 x 1024 | 鬼 | `mural_oni_templo` (esq.), `rearpaint_oni_sakura` (com o 鬼) |
| `Dragon/Dragão Oriental Sob a Lua Dourada.png` | 2172 x 724 | não | `mural_dragao_lua` (dir.), `rearpaint_dragao_lua_dourada`, `roofpaint_dragao_lua_dourada` |
| `Dragon/Dragão oriental diante do sol vermelho.png` | 1536 x 1024 | não | `mural_dragao_lua` (esq.: já olha para a esquerda), `rearpaint_dragao_sol_vermelho` |
| `Dragon/Dragão Celestial Entre Montanhas e Nuvens.png` | 2048 x 768 | não | `mural_dragao_celeste` (dir.), `rearpaint_dragao_montanhas`, `roofpaint_dragao_montanhas` |
| `Dragon/Dragão Celestial entre Templos e Nuvens.png` | 1774 x 887 | não | `mural_dragao_celeste` (esq., espelhada), `rearpaint_dragao_templos` |
| `Mascara/Máscara Oni entre Sakura e Fumaça.png` | 2172 x 724 | não | `mural_mascara_sakura` (dir.), `rearpaint_mascara_fumaca` |
| `Mascara/Máscara Oni entre Sakura e Névoa.png` | 2172 x 724 | não | `mural_mascara_sakura` (esq.), `rearpaint_mascara_nevoa` |
| `Mascara/Oni Samurái Entre Ondas Tempestuosas.png` | 2172 x 724 | não | `mural_mascara_azul` (dir.), `rearpaint_mascara_ondas` |
| `Mascara/Máscara Oni Neon com Flores de Cerejeira.png` | 2172 x 724 | não | `mural_mascara_azul` (esq.), `rearpaint_mascara_neon` |
| `Mascara/Máscara Oni sob o Sol Vermelho.png` | 2172 x 724 | não | `mural_mascara_hannya` (os dois lados: máscara de frente), `rearpaint_mascara_sol` |
| `Mascara/Galeria de Máscaras Oni e Kitsune.png` | 2172 x 724 (6 painéis) | símbolo dourado | rearrumada em 2 colunas x 3 linhas: `rearpaint_mascara_galeria` (as 6) e os 3 painéis que só existem nela: `rearpaint_mascara_oni_ouro`, `rearpaint_mascara_oni_negro`, `rearpaint_mascara_kitsune` |
| `Mascara/Galeria de Máscaras Oni e Kitsune1.png` | — | — | cópia idêntica da de cima (mesmos bytes): ignorada |

- **Peso medido**: ETC2 (o que vai no APK Android) **14,0 MB** para as 31 peças (17 texturas + 17 emissões); no Git
  12,1 MB (cor em JPG; em PNG seriam 42 MB). Teste `test_paint_t299` segura < 15 MB.
- **Soltas de `docs/Murais/`** (`laterado D.jpeg`, `lateral*.png/jpeg`): são os 5 murais anime da T-242, que ainda estão
  só em proposta (`docs/capturas_t242/anime_proposta.png`), **fora do jogo**: nada foi duplicado. `docs/Murais/Paria/` = T-266.

## T-303 — os murais anime soltos de `docs/Murais` (T-242) — no jogo, grupo Wallpapers

Origem: **arte do Marco, gerada por ele no Gemini** (exceção dele registrada na T-242), uso por decisão dele; aprovados
por ele em 2026-11-05 ao ver `docs/capturas_t242/anime_proposta.png`. Personagens adultas, sem nudez explícita. Não é
domínio público. Originais em `docs/Murais/` (fora do Git), **não alterados nem apagados**. Mesma ferramenta da T-299
(`python -I tools/import_murais_t299.py`, tabela `blender/scripts/lib/t299_murais.py`, bloco T-303), texturas em
`game/assets/vehicles/dekotora/paint_t303/` (cor JPG q92 + emissão PNG em 1/4). Os 5 pares da proposta continuam os
mesmos; o lado de cada imagem segue o rosto (rosto à direita no lado direito, à esquerda no esquerdo), espelhando só a
imagem que precisava (nenhuma tem texto, menos a do carro com placa, que não é espelhada).

| arquivo (docs/Murais) | tamanho | o que entra na textura | usos no jogo |
| --- | --- | --- | --- |
| `laterado D.jpeg` | 2064 x 512 | inteira | `wall_anime_neon` (dir.), `wallrear_anime_neon_a`, `wallroof_anime_neon` |
| `lateral esquerdo.jpeg` | 2064 x 512 | inteira | `wall_anime_neon` (esq., espelhada: rosto para a frente), `wallrear_anime_neon_b` |
| `lateral 4.jpeg` | 2064 x 512 | inteira | `wall_anime_quimono` (dir., espelhada), `wallrear_anime_quimono_a` |
| `lateral esquerdo 2.jpeg` | 2064 x 512 | inteira | `wall_anime_quimono` (esq.), `wallrear_anime_quimono_b` |
| `lateral.png` | 1536 x 1024 (tarja preta) | faixa 16–84% da altura (sem a tarja) | `wall_anime_lua` (dir., espelhada), `wallrear_anime_lua` |
| `lateral 2.png` | 1536 x 1024 (tarja preta) | faixa 15–84,5% (placa do carro: sem espelho) | `wall_anime_cyber` (esq.), `wallrear_anime_cyber` |
| `lateral 3.png` | 1536 x 1024 (4 faixas de ~6:1) | inteira; cada faixa é uma arte | faixa 1 `wall_anime_kitsune` (dir., espelhada), faixa 2 `wall_anime_cyber` (dir., espelhada), faixa 3 `wall_anime_lua` (esq.), faixa 4 `wall_anime_kitsune` (esq.); sem traseira (250 px de altura: borrado na porta) |

- Na proposta da T-242 o lado direito do "cyber" era a `lateral 2.png`; aqui ela foi para a esquerda (o rosto está à
  esquerda e a placa do carro impede espelhar) e a faixa 2 da `lateral 3.png` foi para a direita, espelhada. Mesmo par.
- **Peso medido**: ETC2 **4,31 MB** (7 texturas + 7 emissões) para as 12 peças; Git 3,1 MB. Teste `test_paint_t303` < 5 MB.

## T-337 — pinturas exclusivas do Chefe 1 (Daigo Tanaka), `docs/Referencias/chefe_01/Chefe1 - Imagens do Caminhão`

Origem: **arte do Marco** (as 4 imagens que ele fez para o caminhão do chefe 1), uso por decisão dele. Originais em
`docs/Referencias/chefe_01/` **não alterados, não movidos, não apagados**. Mesma ferramenta da T-299/T-303
(`python -I tools/import_murais_t299.py`, tabela `blender/scripts/lib/t299_murais.py`, bloco T-337; composição das
laterais em `blender/scripts/lib/t337_compose.py`), texturas em `game/assets/vehicles/dekotora/paint_t337/` (cor JPG q92 +
emissão PNG em 1/4). São prêmio da 1ª vitória contra o chefe (não estão na loja).

| arquivo | tamanho | o que entra na textura | uso no jogo |
| --- | --- | --- | --- |
| `Esquerdo.png` | 1085 x 724 | faixa de cima (cabeça do dragão, lua, pagode) **espelhada** para o dragão olhar para a frente do caminhão; o kanji 龍 recortado da original e colado **sem espelho** na ponta da frente, menor; o topo do kanji original que entrava na faixa foi apagado. Textura 1084 x 360 | `mural_ryu_t337`, lado esquerdo |
| `Direito.png` | 1081 x 724 | faixa 13–72% da altura (kanji 決意 inteiro), alargada só nas bordas (árvore e torii esticam; o kanji fica 1,12x). Textura 1452 x 428 | `mural_ryu_t337`, lado direito |
| `Traseiro.png` | 1374 x 1145 | inteira (olho do dragão), reduzida para 768 x 640 | `rearpaint_ryu_t337` |
| `CIma.png` | 724 x 2172 | inteira, em pé (cabeça na frente do caminhão, kanji 力 atrás), reduzida para 320 x 960 | `roofpaint_ryu_t337` |

- **Peso medido**: ETC2 **1,29 MB** (4 texturas + 4 emissões) para as 3 peças. Teste `test_paint_t337` segura < 1,5 MB.

## T-397 · Pintura do caminhão da Reika Nakamura (arte do Marco)

Imagens que o Marco fez para o caminhão da chefe Reika Nakamura, em `docs/Personagens/Reika Nakamura - Gotica/Pintura do
caminhão/`; uso por decisão dele. Ferramenta `python -I tools/import_murais_t299.py` (bloco T-397 de
`blender/scripts/lib/t299_murais.py`), texturas em `game/assets/vehicles/dekotora/paint_t397/` (cor JPG q92 + emissão PNG
em 1/4). Pinturas de chefe: lendárias, vêm de graça na 2ª vitória contra ela (f02 + revanche f08).

| arquivo | tamanho | o que entra na textura | uso no jogo |
| --- | --- | --- | --- |
| `gothic_cat_left_1536x512.png` | 1536 x 512 | inteira, sem espelho (gato de pelúcia sentado, lua, pagode, torii) | `wall_reika_gatos`, lado esquerdo |
| `gothic_cat_right_1536x512.png` | 1536 x 512 | inteira, sem espelho (gato de pelúcia deitado, leque, sakura) | `wall_reika_gatos`, lado direito |
| `gothic_bear_rear_768x640.png` | 768 x 640 | inteira (ursinho, katana, torii com lanternas 夢: nunca espelhada) | `wallrear_reika_urso` |
| `gothic_bear_top_320x960.png` | 320 x 960 | inteira, em pé (lua na frente do caminhão, caveira atrás) | `wallroof_reika_urso` |

- **Peso medido**: ETC2 **1,68 MB** (4 texturas + 4 emissões). Teste `test_paint_t397` segura < 2 MB.

## T-398 · Pinturas do caminhão do Takeshi Mori (arte do Marco) e textura da lona

- Origem das texturas de `game/assets/vehicles/dekotora/paint_t398/`: arte do Marco (pintura do caminhão do Takeshi Mori, `docs/Personagens/Takeshi Mori - Gordinho`), uso por decisão dele (T-398). Ferramenta `python -I tools/import_murais_t299.py` (blocos `mori_*` de `blender/scripts/lib/t299_murais.py`). Texturas: `mori_vale_l` (mural, lado esquerdo), `mori_tigre_r` (mural, lado direito), `mori_tigre_rear` (traseira) e `mori_tigre_top` (teto), cada uma com a emissão `_emit.png`.
- Textura da lona estampada, `game/assets/vehicles/dekotora/tarp_t398/` (`fabric_detail.png` e `fabric_detail_nrm.png`): textura própria, gerada por `tools/gen_tarp_fabric_t398.py`.
- **Peso medido**: ETC2 **+1,80 MB** para as pinturas e a lona da T-398.

## T-458 · Pinturas dos caminhões da Miyuki Kanzaki, do Ren Kurogane e do Renji Kuroda (arte do Marco)

Imagens que o Marco fez para os caminhões de 3 chefes; uso por decisão dele. Ferramenta `python -I tools/import_murais_t299.py`
(bloco T-458 de `blender/scripts/lib/t299_murais.py`), texturas em `game/assets/vehicles/dekotora/paint_t458/` (cor JPG q92 +
emissão PNG em 1/4). As originais (PNG 2172x724, 1374x1145, 724x2172) ficam onde estão; a textura é a imagem inteira
reduzida (1536x512, 768x640, 320x960), sem espelho e sem recorte. Lendárias de chefe (2ª vitória; Renji na 1ª).

| pasta / arquivo | uso no jogo |
| --- | --- |
| `Miyuki Kanzaki - Queixa/Pintura_caminhao/Elegância sob as cerejeiras do Japão.png` (kanji 美) | `wall_kanzaki_gueixa`, lado esquerdo |
| `Miyuki Kanzaki - Queixa/Pintura_caminhao/Gueixa sob Cerejeiras Douradas.png` (kanji 雅) | `wall_kanzaki_gueixa`, lado direito |
| `Miyuki Kanzaki - Queixa/Pintura_caminhao/Retrato da Princesa sob as Cerejeiras.png` (kanji 姫) | `wallrear_kanzaki_princesa` |
| `Miyuki Kanzaki - Queixa/Pintura_caminhao/Jardim Japonês ao Luar com Cerejeiras.png` | `wallroof_kanzaki_jardim` (em pé) |
| `Ren Kurogane - Jovem/pintura_Caminhão/Fênix Neon sob a Lua Cheia.png` | `wall_kurogane_fenix`, lado esquerdo |
| `Ren Kurogane - Jovem/pintura_Caminhão/Fênix Neon Sob a Lua Japonesa.png` | `wall_kurogane_fenix`, lado direito |
| `Ren Kurogane - Jovem/pintura_Caminhão/Fênix Elétrica Sob a Lua Cheia.png` | `wallrear_kurogane_fenix` |
| `Ren Kurogane - Jovem/pintura_Caminhão/Fênix Neon Ascendendo sob a Lua Celestial.png` | `wallroof_kurogane_fenix` (em pé) |
| `Renji Kuroda - Homem com terno/Pintura_caminhao/Dragão Oriental Entre Montanhas e Nuvens.png` | `wall_kuroda_dragao`, lado esquerdo |
| `Renji Kuroda - Homem com terno/Pintura_caminhao/Dragão Oriental sob a Lua Tempestuosa.png` | `wall_kuroda_dragao`, lado direito |
| `Renji Kuroda - Homem com terno/Pintura_caminhao/Dragão Oriental entre Montanhas Tempestuosas.png` | `wallrear_kuroda_dragao` |
| `Renji Kuroda - Homem com terno/Pintura_caminhao/Escamas de Dragão e Nuvens Douradas.png` | `wallroof_kuroda_escamas` (em pé) |

- **Peso medido**: ETC2 **5,04 MB** (12 texturas + 12 emissões; 1,68 MB por chefe, igual à Reika Nakamura). Teste `test_paint_t458` segura < 5,4 MB.

## T-477 · Pinturas do caminhão do Daichi Shirogane (arte do Marco)

Imagens que o Marco fez para o caminhão do chefe Daichi Shirogane (`boss_oyabun`); uso por decisão dele. Ferramenta
`python -I tools/import_murais_t299.py` (bloco T-477 de `blender/scripts/lib/t299_murais.py`), texturas em
`game/assets/vehicles/dekotora/paint_t477/` (cor JPG + emissão PNG em 1/4). As originais (PNG 2172x724, 1374x1145, 724x2172)
ficam onde estão; a textura é a imagem inteira reduzida (1536x512, 768x640, 320x960), sem espelho e sem recorte.
Lendárias de chefe (1ª vitória, f12).

| pasta / arquivo | uso no jogo |
| --- | --- |
| `Daichi Shirogane - Yakuza/Pintura Caminha/Samurai Oni sob a Lua Cheia.png` (kanji 鬼神) | `wall_shirogane_samurai`, lado esquerdo |
| `Daichi Shirogane - Yakuza/Pintura Caminha/Samurai Oni Sob o Kanji Dourado.png` (kanji 修羅) | `wall_shirogane_samurai`, lado direito |
| `Daichi Shirogane - Yakuza/Pintura Caminha/Máscara do Oni Rei Sob a Lua.png` (kanji 鬼王) | `wallrear_shirogane_oni` |
| `Daichi Shirogane - Yakuza/Pintura Caminha/Máscara Oni e Kanji do Sangue.png` (kanji 血) | `wallroof_shirogane_sangue` (em pé) |

- **Peso medido**: ETC2 **1,68 MB** (4 texturas + 4 emissões, igual a cada chefe da T-458). Teste `test_paint_t477` segura < 1,8 MB.
