# Auditoria das peças (T-373, parte 1; T-381, parte 2; T-389, decisão 1)

Data: 2026-11-12. **Parte 1 (seções 1 a 7) = só medição: nenhuma peça, preço, modelo ou regra do jogo foi alterada.**
As correções (só posição/encaixe, sem refazer arte, sem mexer em preço) estão na seção 8, "Parte 2 — correções".
Tabelas completas (geradas, não editar à mão): `docs/capturas/pecas/medidas_t373.md`. Dados brutos:
`docs/capturas/pecas/medidas_t373.json`. Imagens: `docs/capturas/pecas/*.png` (legenda em `docs/capturas/pecas/LEGENDA.md`).

## 1. O que foi medido (em português simples)

O jogo tem **297 peças** (`game/data/parts/*.tres`): **272 à venda** e 25 retiradas (continuam no disco por causa dos
saves antigos, mas não aparecem na loja). As 272 à venda foram montadas pelo **mesmo código do jogo** (`TruckNode.apply_loadout`),
sem tela, e medidas assim:

| Medida | Como |
| --- | --- |
| **Cabine × peça** | cada peça sozinha nas 7 cabines (chata, JAC, curta, americana, HAYATE larga, HAYATE quad, Canter), na 1ª carga onde a loja deixa instalar (quase sempre o baú `base`). 1.904 montagens. |
| **200 montagens aleatórias** | semente fixa 373: carga e cabine sorteadas, uma peça sorteada em cada encaixe (só o que a loja deixa: `PartRules`), peça × peça e peça × caminhão. |
| **Entra na lataria?** | 6 raios a partir de cada ponto da peça (vértices e centros dos triângulos). Ponto "dentro" = bate por trás em 4+ faces. A profundidade é a distância exata até a lataria. Até 4 mm = encosta; acima de 2 cm = **enterrada**; acima de 5 cm em 10+ pontos = **grave** (aparece de longe). |
| **Solta no ar?** | menor distância da peça até qualquer parte do caminhão. Mais de 2 cm sem encostar em nada = **solta**. |
| **Atravessa?** | arestas que furam a outra malha (pega chapas finas que se cruzam sem nenhum ponto "dentro"). |
| **Zonas protegidas** | 3+ pontos da peça dentro da caixa do farol, lanterna, seta, placa, para-brisa, porta ou roda (zonas medidas em cada caminhão; regra do prompt 17 / decisão 12). |
| **Tamanho** | largura (ou comprimento) da peça ÷ a da cabine ou da carga; aponta quem foge da "família" do encaixe. |
| **Arquivos** | nomes (id, arquivo, chave de texto pt/en), slot × encaixe do catálogo, escala, pivô, orientação, normais invertidas, faces no mesmo plano (z-fighting), materiais vazios/duplicados, triângulos, colisão, peça repetida com outro nome. Também com a peça **já montada e esticada** (as do lote 4 são montadas por pedaços no jogo). |

Limites do método (para não confundir): a medida é por pontos, então um detalhe muito fino (menor que a distância entre
pontos) pode passar; a lataria escondida **dentro** de uma peça (ex.: o para-choque de fábrica dentro de um para-choque
novo) não reprova, porque não aparece; peças de roda (calotas, rodas) ficam por cima da roda de fábrica por projeto.

## 2. Números principais

Peças à venda pelo **pior caso entre as 7 cabines**:

| Situação | Peças da oficina (com encaixe medido) | Peças clássicas (ponto fixo, antes da T-211) | Total |
| --- | --- | --- | --- |
| ok / encosta (certo) | **186** | 0 | 186 |
| enterrada leve (2–5 cm, pontas de fixação) | 41 | 4 | 45 |
| enterrada **grave** | 1 | 13 | 14 |
| atravessa (chapa fina, conferir no olho) | 2 | 4 | 6 |
| **solta no ar** | 19 | 2 | 21 |
| **Total** | 249 | 23 | 272 |

Montagens: cabine × peça 1.904 (307 ok, 1.275 encosta, 95 leve, **58 grave**, 43 atravessa, **81 solta**, 45 "não cabe" pela
regra da loja). 200 montagens aleatórias: peça × peça 736 pares que se tocam, **13 graves**, 57 leves.

Resumo: **as peças da oficina estão quase todas certas**; os problemas graves se concentram nas **23 peças clássicas**
(as que ainda usam um ponto fixo do modelo, com tamanho fixo), e em 4 grupos da oficina com defeito de posição.

## 3. O que está certo

- **Todas as pinturas** (32 murais, 42 traseiras, 14 tetos), **contornos de LED do baú** de trás e do teto, **foguetes**,
  **retrovisores**, **escadas**, **placas da frente**, **extensões do para-choque**, **frisos**, **tampas** da graneleira/lona,
  **interiores** e **placas do teto da carga**: encostam, sem entrar nem sobrar, em todas as cabines.
- **Para-choques grandes T-264** (`fb_wrap_*`) e **saias T-265**: encostam certinho em todas as cabines (só a
  `skirt_chrome_rails` sobra no Canter, ver 4.2).
- Nomes: os 297 ids estão em snake_case, arquivo = id, chave `part.<id>` com nome em pt-BR **e** em inglês. Nenhuma peça
  aponta para modelo inexistente. Nenhum modelo tem nó de colisão (o dano é por zona, de propósito).
- Nenhuma peça é a mesma coisa com outro nome (mesmo modelo **e** mesma cor). Os modelos com a mesma malha (contornos de LED,
  placas da frente/trás, lábios, frisos, para-lamas/neon de chão) são módulos de propósito: o jogo estica/monta no lugar.

## 4. O que está errado

### 4.1 Enterradas (graves)

| Peça | Onde | Quanto | O que aparece |
| --- | --- | --- | --- |
| `fb_basic` (para-choque de fábrica, vem em **todo caminhão novo**) | todas as cabines; cobre o farol em JAC, curta, HAYATE e Canter | 7–19 cm dentro do nariz | ponta e fundo do para-choque dentro da lataria; parte de cima na frente do farol baixo |
| `kw_bumper` | chata (7 cm); nas outras fica **solta** e cobre o farol | — | tamanho fixo de uma cabine só |
| `kw_grille`, `grille_rad_chrome` (americana) | americana | 7–15 cm | caixa da grade com o fundo dentro do capô (a frente aparece normal; conferir no olho) |
| `grille_frame_chrome` | chata 5,6 cm (JAC/curta/Canter leves) | — | toca a zona dos faróis em todas |
| `kw_steps`, `kw_steps_led` | 5 de 7 cabines, até 18 cm | entra no pneu da frente (700–800 pontos dentro do cilindro da roda) | degrau dentro da roda/para-lama |
| `step_lit_dx` | Canter 6 cm; JAC/curta tocam a roda da frente | — | idem |
| `step_metal`, `step_metal_led` | leves (2–4 cm), mas tocam a roda da frente em todas | — | idem |
| `skirt_chrome`, `skirt_light_bar`, `side_bumper_dx` | todas (7–9 cm) | 4,2 m fixos | atravessam o tanque e a bateria de fábrica; metade do comprimento da carga |
| `underglow_neon_dx` | todas, 14–18 cm | — | neon antigo dentro do chassi; no Canter, dentro da roda |
| `kw_exhaust_stacks` | 5 cabines (6 cm); **solta** 15 cm no Canter | — | escapamento clássico atravessando a cabine/carga |
| **Para-lamas** (`fender_*`, 5 peças) | ok no baú `base`, mas **graves em 8 das 10 cargas** (alubox, pinkbox, leve, longo, tanker, tarp, graneleira, dump; ~5 cm) | — | o topo do arco entra no piso da carga (visto nas montagens aleatórias) |
| `jac_steel_rims` | todas (5–6 cm) | por projeto | roda nova por cima da roda de fábrica (z-fighting possível no aro) |

### 4.2 Soltas no ar

| Peça | Onde | Folga |
| --- | --- | --- |
| **11 para-choques baixos da T-233** (`fb_fan_*`, `fb_box_*`, `fb_deck_*`, `fb_smooth_chrome`) | **HAYATE larga e quad** | mais de 4 cm, à frente e abaixo do para-choque de fábrica (bem visível de lado: `problemas_dia_3/4.png`) |
| `visor_basic`, `visor_gold_lights` (viseiras clássicas) | americana (> 4 cm), JAC, curta, Canter (~3 cm); atravessa na chata | barra no ar acima do para-brisa (`problemas_dia_7.png`) e mais larga que a cabine (1,05–1,14×) |
| **Buzinas** (`horn_*`, 3 peças) | JAC e curta (3,6 cm), Canter (> 4 cm) | no ar acima da carga |
| **Escapamentos** `stack_*` (3 peças) | curta (28–30 cm) e Canter (23 cm) | em pé no vão entre cabine e carga, sem encostar em nada |
| **Neon de chão T-291** (`underglow_dash/led/tube/twin`) | todas (8–12 cm) | tubo no ar embaixo do chassi, sem suporte (só aparece de câmera baixa) |
| `skirt_chrome_rails` | Canter | 6 cm |

### 4.3 Enterradas leves (2–5 cm) — aceitáveis, mas dá para limpar

- **13 deques** e **4 segundas partes do teto** só na **americana** (1–5 cm no teto curto e inclinado).
- **4 faróis auxiliares** na JAC/Canter (2,5 cm no para-choque de fábrica) e na chata (fixação).
- **8 contornos de LED laterais** só no Canter (2,1 cm).
- `dump_tarp_roll` (lona da caçamba) na JAC/curta (2,4 cm); `kw_visor` (2–3,5 cm).
- Peça × peça nas montagens: deque × viseira clássica, para-choque × grade, contorno do baú × saia clássica, faróis
  auxiliares × extensão do para-choque (todas de 2–4 cm).

### 4.4 Peça × peça graves (200 montagens)

Todas as 13 são **buzina × viseira clássica** (`horn_*` × `visor_basic`/`visor_gold_lights`, 6–7 cm, HAYATE e Canter): a
buzina do topo da carga e a viseira clássica disputam o mesmo espaço. Some quando a viseira clássica é corrigida/retirada.

### 4.5 Zonas protegidas

- **Reais**: `fb_basic` e `kw_bumper` sobre os faróis (JAC, curta, HAYATE, Canter); `grille_frame_chrome` sobre os faróis;
  degraus clássicos dentro da roda da frente; saias clássicas sobre a seta e a porta no Canter.
- **Falsos alarmes da regra** (para a Parte 2 ajustar a regra, não a peça): placas de trás/da frente "cobrem a zona da placa"
  (elas SÃO a placa; falta a isenção); frisos "cobrem a lanterna da frente" (a zona `front_lamp_*` engloba as pontas da
  sobrancelha de luzinhas, armadilha já anotada na T-272); lábios sobre a placa da frente na chata (sem placa por padrão, P8).

### 4.6 Arquivos (modelos)

| Problema | Peças |
| --- | --- |
| **Normais invertidas** (luz ao contrário) | `fb_basic` (80 tri, modelo `fb_standard_chrome`) e `rb_basic`/`rb_chrome` (72, `rb_decorative`) — **as duas peças de fábrica de todo caminhão**; `aux_twin_round` (160 montado); `dump_tarp_roll` (38); `fb_wrap_*` (24, só depois de montado: as abas espelhadas); `visor_chrome_louver` (9) |
| **Z-fighting** (faces no mesmo plano, materiais diferentes; pisca de longe) | todos os 11 para-choques traseiros (6 pares cromo × acabamento); 13 deques e 4 segundas partes do teto (2 pares: enchimento × acabamento); para-choques da T-233/T-264 (4–5 pares); contornos de LED "bloco" (39–46 pares cromo × corpo); escadas (16–32 pares); `ladder_chrome`, `grille_frame_chrome` e `stack_neon_twin` com faces repetidas; com a lataria: rodas (`hub_led_ring` 42, `jac_steel_rims` 14) e interiores (4, no vidro) |
| Pivô fora da peça | foguetes e módulos montados pelo jogo (de propósito); `side_bumper_dx`, `underglow_neon_dx`, `kw_bumper` (clássicas) |
| Triângulos | só 2 modelos acima de 4.500 sem LOD, ambos de peças retiradas (`andon_ichiban_dx`, `rear_tail_bar_dx`) |
| Degenerados | `roof_sign_lightbox` (306, peça retirada), `andon_ichiban_dx` (20, retirada) |
| Mesma malha, arquivo diferente (conferir no olho) | `visor_twin_line` × `visor_split_bars` e `visor_v_step` × `visor_v_split`: mesmo número de triângulos e mesma caixa; provavelmente só o desenho do neon muda (capturas 032 × 039 e 035 × 037) |

Materiais: nenhuma superfície sem material, nenhuma cópia ".001" do Blender, nenhum material repetido na mesma malha.
"Sem textura" é normal (cor sólida por material, pipeline do projeto).

### 4.7 Tamanho

- Clássicas fora da família: `visor_basic`/`visor_gold_lights` 1,05–1,14× a cabine (as novas ficam em 0,89×); `fb_basic`
  1,17–1,27× (as novas 1,10×); `rb_basic`/`rb_chrome` 0,84× a carga (as novas 1,00×); saias clássicas e `underglow_neon_dx`
  = metade do comprimento da carga.
- Da oficina: os canhões (`deck_pods_*`) são 0,44–0,63× a cabine (são 2 tubos: de propósito?); `csign_classic` 0,43× da
  carga (as outras placas do teto 0,59×); deques e segundas partes do teto na americana 0,59–0,64× (teto curto, decisão
  da T-214); na HAYATE 0,96×.

## 5. Lista de correções para a Parte 2

### A) Só ajuste de transformação (posição/escala/medida do encaixe; sem mexer em modelo)

1. **11 para-choques baixos da T-233 nas HAYATE**: recuar até encostar no nariz (o `front_bumper` das HAYATE está medido
   à frente do para-choque de fábrica). Teste: folga ≤ 4 mm nas 7 cabines.
2. **Para-lamas** (`fender_*`) nas 8 cargas que não são `base`: limitar a altura do arco pelo piso da carga de cada uma.
3. **Buzinas** (JAC, curta, Canter): descer até o topo da carga (ou um pé/base até ele).
4. **Escapamentos `stack_*`** na curta e no Canter: encostar na traseira da cabine (o vão destas cabines é mais largo).
5. **Neon de chão T-291**: subir até o chassi (ou aceitar "flutuando" por ser luz embaixo do caminhão: decisão do Marco).
6. `skirt_chrome_rails` no Canter: descer/encostar.
7. Leves: deques e segundas partes do teto na americana (subir 1–5 cm), faróis auxiliares na JAC/Canter (recuar 2 cm),
   contornos laterais no Canter (afastar 2 cm), `dump_tarp_roll` na JAC/curta.
8. **Regra das zonas** (não é peça): isentar placas da zona da placa; não usar `front_lamp_*` como guarda dos frisos.

### B) Precisa remodelagem (Blender) ou decisão do Marco

1. **As 23 peças clássicas** (ponto fixo, tamanho de uma cabine só): `fb_basic`, `kw_bumper`, `kw_grille`,
   `grille_frame_chrome`, `kw_steps`, `kw_steps_led`, `step_lit_dx`, `step_metal`, `step_metal_led`, `skirt_chrome`,
   `skirt_light_bar`, `side_bumper_dx`, `underglow_neon_dx`, `kw_exhaust_stacks`, `kw_visor`, `visor_basic`,
   `visor_gold_lights` (+ 6 de roda, que estão aceitáveis). Ajuste de posição não resolve: o tamanho é fixo e cada cabine é
   diferente. Opções na seção 6.
2. **Normais invertidas** em `fb_standard_chrome` (= `fb_basic`) e `rb_decorative` (= `rb_basic`/`rb_chrome`): regerar no
   Blender (as duas peças de fábrica de todo caminhão), e `aux_twin_round`, `dump_tarp_roll`, `visor_chrome_louver`.
   Abas espelhadas das `fb_wrap_*` (24 triângulos virados depois de montadas): corrigir no `BumperWrap` (código).
3. **Z-fighting** sistemático: para-choques traseiros, deques/segundas partes do teto, contornos "bloco", escadas,
   para-choques T-233/T-264: afastar 1–2 mm a face de cima no script do Blender (ou no código que monta).
4. Peça × peça: buzina × viseira clássica some com o item B1.

## 6. PRECISA DECISÃO DO MARCO

1. **Peças clássicas (23)**, entre elas `fb_basic` e `rb_basic`, que **vêm em todo caminhão novo** (**decidido: opção (a),
   T-389, seção 11**):
   - (a) **Retirar da loja** as que já têm substituta melhor (saias, degraus, viseiras, escapamento e neon antigos),
     com reembolso automático (`RetiredParts`, como na T-272), e trocar a peça de fábrica por uma da oficina; ou
   - (b) **Refazer** cada uma como peça da oficina (encaixe medido por cabine), mantendo os ids (quem comprou continua com
     ela). Mais trabalho, mantém o catálogo do jeito que está.
   - Trade-off: (a) é rápido e limpo, mas muda o que o jogador tem (mexe na economia: reembolso); (b) não mexe em nada do
     jogador, mas são ~17 modelos para refazer.
2. **Neon de chão T-291** solto 8–12 cm embaixo do chassi: aceitar (é luz) ou subir até o chassi?
3. **Canhões do deque** com 0,44–0,63 da largura da cabine e **`csign_classic`** menor que as outras placas do teto: de
   propósito ou aumentar?

## 7. Como repetir (para a Parte 2)

| Para | Comando (raiz do projeto, Git Bash, `source tools/env.sh`) |
| --- | --- |
| Medir tudo (sem tela, ~30 min) | `"$GODOT" --headless --path game -s res://tools_dev/audit_parts_t373.gd` |
| Só uma fase / poucas peças | `... -- --phase=static,matrix,random,mounted,bodies --only=id1,id2 --limit=N` (fase que não roda fica com o resultado anterior do JSON) |
| Tabelas | `PYTHONIOENCODING=utf-8 python -I tools/report_t373.py` |
| Imagens (janela, ~15 min) | `GODOT=$GODOT PYTHONIOENCODING=utf-8 python -I tools/capture_t373.py --problems` (`--cats=frente,teto,laterais,traseira,pinturas`, `--sheets-only`) |
| Teste da medida | `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=part_overlap` |

Código reaproveitável: `game/scripts/truck/part_overlap.gd` (`PartOverlap.against(peça, sólido)`, `pair(a, b)`, `verdict`,
`severity`, `faces_of`) e `game/scripts/truck/mesh_audit.gd` (`MeshAudit.winding`, `coplanar`, `materials`). Para a Parte 2
virar teste que reprova: montar as peças (como `tools_dev/audit_parts_t373.gd` faz) e exigir `verdict` em `ok`/`encosta` e
`severity` diferente de `grave`, com uma lista de exceções por projeto (rodas, interiores).

**Não rodou até o fim**: a fase `bodies` (cada peça da carga/lateral/traseira em cada uma das 10 cargas, ~630 montagens) foi
parada pelo sistema por falta de memória do PC. As montagens aleatórias cobriram as 10 cargas e foi delas que saiu o
problema dos para-lamas; rodar `--phase=bodies` com o PC livre completa a tabela.

## 8. Parte 2 — correções (T-381, 2026-11-13)

Só **ajuste de transformação e de encaixe** (posição, quanto a peça anda até encostar, o que a peça esconde da lataria de
fábrica atrás dela, ordem dos triângulos de uma tampa feita no jogo). **Nenhum modelo .glb, preço, ganho ou forma de obter
peça mudou.** Medidas: `PartOverlap` (as mesmas da Parte 1). "Antes" = Parte 1 (`medidas_t373.json`, sem o encosto
automático) e, quando diferente, o estado no começo da T-381 (o `PartSnap` da Parte 1 já estava no código).

### 8.1 O que foi corrigido (antes → depois)

| # | Peças | Antes | Depois | Como |
| --- | --- | --- | --- | --- |
| A1 | 11 para-choques baixos T-233 nas HAYATE (larga e quad) | Parte 1: **solta** (> 4 cm à frente). Começo da T-381: encosta no nariz (recua 4,4 cm), mas **atravessa** 2 suportes de reboque de fábrica (aço, saem 4,4 cm, 49–57 arestas) | **ok**, folga 5 mm, 0 arestas atravessando | `PartSnap` grava a caixa do que a peça atravessou (`part_snap_hide`); o `TruckNode._refresh_stock` esconde o que a lataria tem INTEIRO ali dentro (os 2 suportes), como já fazia com o espelho e o para-lama de fábrica |
| A2 | 5 para-lamas (`fender_*`) nas 8 cargas que não são `base` | **grave** 5–13 cm (alubox 6,8 cm em 226 pontos; leve, caçamba e tanque 12,9 cm em 243–414 pontos) | **encosta** (alubox, caçamba, tanque: 5–6 mm em 2 pontos; leve: folga 4 mm); `base` igual | Causa: o `room` medido no Blender está certo (`probe_fender_room_t381`: 0 ângulos diferentes nas 10 cargas); nessas cargas o para-lama de fábrica é uma CAIXA larga e o jogo só esconde o anel dela: o arco novo ia até `x_in` e ficava dentro das paredes que sobram. Agora o lado de dentro do arco para antes dessa parede, raio por raio (`FenderFit.walls`: raios na lataria real ao montar) |
| A3 | 3 buzinas (`horn_*`) | Parte 1: **solta** 3,6 cm (JAC, curta), > 4 cm (Canter). Começo da T-381: na HAYATE **atravessa** a borracha do teto (2 mm); na chata **afundava 4,4 cm** no painel de trás do teto | JAC ok (folga 11 mm); curta e Canter encostam; HAYATE ok; chata **encosta** (folga 4 mm) | `PartSnap` da buzina para no 1º toque (percentil 0; antes 10%) e fica a 8 mm (antes 3 mm). A caixa do encaixe aceita o quanto ela desceu (`Lot5Fit.grown_by_snap`) |
| A4 | 3 escapamentos `stack_*` na curta, no Canter e em mais cargas (leve, longo, graneleira, alubox, caçamba) | Parte 1: **solta** 28–30 cm (curta) e 23 cm (Canter). Começo da T-381: solta 2,6–4 cm (curta), 2,8–3 cm (Canter), 2,3–2,4 cm (alubox), 8–13 cm (caçamba JAC/curta) | **ok**, folga 2 mm (26 caminhões) | Tabela `PartNudge` (ajuste fino medido): a peça anda até o ponto da lataria mais perto (1,8–7,1 cm; o maior é na caçamba) |
| A5 | `skirt_chrome_rails` no Canter | **solta** 6,1 cm (começo da T-381: 4,2 cm) | **ok**, folga 2 mm | `PartNudge` (4,0–4,2 cm, para dentro e para trás) |
| A6 | Leves: contornos de LED laterais (Canter, leve, americana, HAYATE…: 13 modelos), de trás e de cima (caçamba, graneleira…) | **enterrada leve** 2,1–3,7 cm | **encosta** (≤ 2 cm em menos de 3 pontos) | `PartNudge`: laterais para fora 1,1–2,3 cm; de trás e de cima 4,3–5,1 cm (a moldura da tampa da caçamba sai 5 cm) |
| A6 | Faróis auxiliares na JAC e no Canter (10 modelos) | **enterrada leve** 2,1–2,6 cm | **encosta** | `PartNudge` 0,2–2,0 cm para a frente |
| A6 | `dump_tarp_roll` (JAC, curta) | **enterrada leve** 2,3–2,4 cm | **encosta** | `PartNudge` 3,8–5,4 cm para cima |
| A7 | Placa da frente comprada + extensão do para-choque (`front_lip`) | (não medido na Parte 1) moldura **enterrada** 4,3 cm (`bumper_extension_lip`) e 2,4 cm (`lip_gold_bar`) na extensão | **na frente da extensão** (o par não entra) | `PlateFit.front_clear`: a moldura inteira vai para a frente do que estiver na área dela (no máximo 8 cm); `TruckPlateSpots` mede a placa na altura toda |
| A8 | Regra das zonas | placas "cobrem a zona da placa"; frisos, extensões e grades "cobrem a lanterna" (`front_lamp_*`); extensões "cobrem a placa" na chata | isentos | `PartOverlap.zone_hits`: placa na zona de placa; `front_trim`/`front_lip`/`grille` fora das `front_lamp_*` (armadilha da T-272); `front_lip` fora da `front_plate` (sem placa de fábrica, P8; com placa comprada vale o A7). Com para-choque traseiro da oficina a lanterna de fábrica some: as zonas `rear_lamp_*`/`blinker_rear_*` não valem (no teste) |
| A9 | Abas do `BumperWrap` (`fb_wrap_*`) | 24 triângulos virados (luz invertida) depois de montado | **0** | `BumperWrap.corner_cap`: uma ordem de vértice por face (a que olha para cima no topo e para baixo embaixo), em vez das duas |
| A10 | Suportes do para-choque traseiro (`RB_MOUNT`, `RearFit`) | `rb_double_deck`/`rb_square_row` "atravessam" (os suportes entram 2–5 mm na peça) | ok | Nas medidas os suportes contam como parte do para-choque (eles o seguram), não como lataria |

Custo (PC, `tools_dev/time_fender_t381.gd`): a parede do para-lama mede em ~4 ms por caminhão; a malha de raios do
caminhão (`PartSnap.truck_mesh`, ~90 ms) agora é feita uma vez **por modelo** (cache estático, das malhas originais) em vez
de uma vez por caminhão montado; montar de novo a mesma peça leva 10–18 ms, como antes.

Medição completa depois das correções: seção 8.4. Imagens de conferência (antes/depois): seção 8.7.

### 8.2 Teste que reprova (`game/tests/test_part_overlap_scene_t373.gd`, entra sozinho no `run_tests`)

- Peça × caminhão: o veredito tem de ser **`ok` ou `encosta`** (nem enterrada, nem solta, nem chapa atravessando) e
  **nenhuma zona protegida** coberta (regra do prompt 17). Rodízio pelas 7 cabines; para-choques sem abas também na HAYATE
  quad; peças da carga/lateral/traseira em mais 2 cargas (rodízio pelas 10); **para-lamas e saias em todas as cargas**.
- 20 montagens aleatórias (semente 373, as 10 cargas): peça × caminhão igual (sem "solta": a peça pode estar em cima de
  outra) e **par de peças nunca enterrado**.
- Um teste por correção (HAYATE encosta e os suportes somem e voltam sem a peça; para-lamas em 5 cargas; tabela do
  `PartNudge` só com ajuste fino ≤ 8 cm; tampas do `BumperWrap` sem triângulo virado; extensão × placa comprada) e um que
  confere que a regra REPROVA (a mesma peça certa empurrada 6 cm para dentro ou para o ar).
- Exceções por projeto (cada uma com o motivo escrito no teste):

| Lista | Peças | Motivo |
| --- | --- | --- |
| `KNOWN` (não mede) | as 17 clássicas da seção 5.B1 | decisão 1 do Marco (seção 6) |
| `KNOWN` | 6 rodas/calotas (`hub_*`, `fumi_sport_rims`, `jac_steel_rims`) | por cima da roda de fábrica, por projeto |
| `KNOWN` | 4 neons de chão T-291 | decisão 2 do Marco (hoje soltos 5–8 cm) |
| `KNOWN` | `grille_rad_chrome` | fundo da caixa da grade dentro do capô da americana (escondido; só remodelando) |
| `KNOWN_COMBO` | `stack_j_amber`, `stack_neon_twin` na caçamba | o protetor da caçamba ocupa o vão cabine-carga (8–10 cm na tela perfurada): encaixe a medir de novo |
| `KNOWN_COMBO` | `stack_j_amber` (americana), `stack_ryu_daichi`, `stack_deco_renji` na caçamba | escapamento de fábrica coaxial (T-428, aceito) |
| `KNOWN_SLOT_BODY` | todo para-choque traseiro no tanque | 8–11 cm atrás do tanque e o cromo do tanque atravessa o topo: encaixe a medir de novo |
| `LEVE_OK` (aceita "enterrada leve" até o limite) | escapamentos `stack_*` (5 cm) | presos no poste cromado da quina da carga (nas cabines em que o vão é estreito; conferido no olho) |
| `LEVE_OK` | grades `grille_bars_led`, `grille_honey_sun`, `grille_slats_neon` (5 cm) | grade embutida no vão entre os faróis |
| `LEVE_OK` | 5 faróis auxiliares (3 cm) | pé/alça do farol preso no para-choque de fábrica (também no par com a extensão) |
| `SEAT_LEVE` | deques e segunda parte do teto (5 cm) | assento no teto curto e inclinado da americana (T-214); subir deixaria a frente no ar |

Resultado: `part_overlap` **17/17** (a parte com o caminhão leva ~6 min). Suíte inteira em partes (`tools/run_tests_parts.sh`): 1.111 testes, 2 falhas de outras tarefas (retratos T-366 sem as imagens de `docs/Personagens`; texto `campaign.all_done` da T-380 com exclamação).

### 8.3 Ferramentas novas

| Para | Comando (raiz do projeto, Git Bash, `source tools/env.sh`) |
| --- | --- |
| Refazer a tabela do ajuste fino (`game/assets/vehicles/dekotora/truck/part_nudge.json`) | `"$GODOT" --headless --path game -s res://tools_dev/gen_part_nudge_t381.gd` (~15 min; `--parts=id1,id2 --merge` refaz só essas; `--dry` só imprime). Rode de novo se mudar o modelo de um caminhão, um encaixe ou uma dessas peças |
| Em que malha do caminhão a peça entra ou atravessa | `"$GODOT" --headless --path game -s res://tools_dev/probe_who_t381.gd -- --part=ID --body=alubox --cab=chata [--tris] [--axle]` |
| `room` dos para-lamas (Blender) × lataria do jogo | `"$GODOT" --headless --path game -s res://tools_dev/probe_fender_room_t381.gd -- --all` |
| O que sobra do para-lama de fábrica em volta do eixo | `"$GODOT" --headless --path game -s res://tools_dev/probe_stock_fender_t381.gd -- --body=alubox [--part=fender_extension]` |
| Teste | `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=part_overlap` |

### 8.4 Medição completa depois

Mesma ferramenta da Parte 1 (`audit_parts_t373.gd --phase=matrix,bodies,mounted --only=...`), nas **87 peças afetadas**
(para-choques T-233 e T-264, para-lamas, buzinas, escapamentos, neon de chão, saias, deques e 2ª parte do teto, faróis
auxiliares, contornos de LED, extensões, placas, `dump_tarp_roll`). Dados: `docs/capturas/pecas/medidas_t381_depois.json`
(o "antes" continua em `medidas_t373.json`). A auditoria agora refaz a lataria quando uma peça esconde um suporte de fábrica
(antes ela reaproveitava a lataria de outra montagem).

| Cabine × peça (7 cabines, 1ª carga onde cabe) | ok | encosta | enterrada leve | enterrada grave | solta | atravessa |
| --- | --- | --- | --- | --- | --- | --- |
| Antes (Parte 1) | 132 | 345 | 62 | 0 | 66 | 0 |
| **Depois** | **170** | **372** | **35** | 0 | **28** | 0 |

- As 28 "soltas" que sobraram são **todas o neon de chão T-291** (4 peças × 7 cabines, 5–8 cm): decisão 2 do Marco.
- As 35 "enterradas leves" são as aceitas por projeto (seção 8.2): deques e 2ª parte do teto na americana (1–4,7 cm),
  escapamentos no poste da quina (1,9–3,3 cm) e o pé dos faróis auxiliares na chata (5 mm).
- **Cargas** (peças da carga/lateral/traseira nas 9 outras cargas, cabine chata e Canter; esta fase não tinha rodado na
  Parte 1): 46 ok, 185 encosta, 19 leves (escapamentos), **2 graves** (escapamentos `stack_j_amber`/`stack_neon_twin` na
  caçamba: seção 8.5, item 3) e 36 soltas (todas neon de chão). **Para-lamas: encostam nas 10 cargas.**
- Peça montada: abas do `fb_wrap_*` **0** triângulos virados (eram 24); sobram `aux_twin_round` (160) e `dump_tarp_roll`
  (38), que vêm do modelo/da lona e estão na seção 8.5.

### 8.5 Só dá certo remodelando (LISTADO, NÃO TOCADO)

1. **Normais invertidas nos modelos** `fb_standard_chrome` (= `fb_basic`, 80 triângulos), `rb_decorative` (= `rb_basic`/`rb_chrome`,
   72), `aux_twin_round` (80 por farol) e `visor_chrome_louver` (9). Provável causa comum: `M.cylinder(..., bevel=...)` de
   `blender/scripts/lib/mesh3d.py` (cilindro com chanfro e tampa em n-gono; os 3 primeiros têm cilindros deitados com
   chanfro). Consertar no Blender (recalcular as normais no `_bevel`) e regerar só esses 4 modelos. **Arriscado agora**:
   `fb_basic` e `rb_basic` vêm em todo caminhão novo, e mexer no `mesh3d.py` muda todo modelo que usa cilindro com chanfro.
2. **Z-fighting** (faces no mesmo plano com materiais diferentes): contornos de LED "bloco" (39–46 pares cromo × corpo),
   escadas (16–32), para-choques traseiros (6), para-choques da frente T-233/T-264 (4–5), deques e 2ª parte do teto (2,
   enchimento × acabamento). Afastar 1–2 mm a face de cima no script do Blender de cada família e regerar: barato por peça,
   mas são ~45 modelos e precisa de folha de contato; fica para uma tarefa de Blender.
3. **Escapamentos × caçamba** e **para-choques traseiros × tanque**: medir de novo os encaixes `exhaust_stacks_*` (caçamba)
   e `rear_bumper` (tanque) no Blender (`build_sockets.py -- --only dump_*,tanker_*`). Não é arte, mas regera os encaixes de
   12 modelos e o que depende deles (tabela do neon de chão, `stack_fit.json`, esta tabela do `PartNudge`).
4. As **clássicas** e `grille_rad_chrome`: seção 6 (decisão do Marco).

### 8.6 Estado da seção 6 (decisões do Marco, NÃO decididas aqui)

1. **Peças clássicas (23)**: sem mudança; continuam fora do teste (`KNOWN`). `fb_basic`/`rb_basic` seguem como peça de fábrica.
2. **Neon de chão T-291**: medido agora 5–8 cm solto embaixo do chassi (a Parte 1 dava 8–12 cm). Sem mudança: aceitar ou
   subir até o chassi é decisão do Marco.
3. **Canhões do deque** (0,44–0,63 da cabine) e **`csign_classic`** (0,43 da carga): sem mudança.

### 8.7 Imagens de conferência

Em `docs/capturas/pecas/t381/` (prints do `tools_dev/shot_t231.gd`, mesma câmera antes e depois):

| Arquivos | O que olhar |
| --- | --- |
| `hayate_parachoque_antes/depois.png` (HAYATE quad, `fb_fan_plate`, de lado) | depois: a peça encostada no para-choque de fábrica, sem vão |
| `paralama_alubox_antes/depois.png` (baú de alumínio, `fender_chrome_ribs`) | depois: o arco cromado inteiro por fora da caixa preta de fábrica (antes metade sumia dentro dela) |
| `escapamento_curta_antes/depois.png`, `escapamento_canter_antes/depois.png` | depois: o escapamento encostado na quina da carga |
| `saia_trilhos_canter_antes/depois.png` | depois: os trilhos encostados embaixo da carga |
| `extensao_placa_depois.png` (chata, `bumper_extension_lip` + `plate_wing_front`) | a placa comprada na frente da extensão azul (antes metade ficava dentro dela) |
| `contorno_tras_cacamba_depois.png` (caçamba, `boxlight_bulb_rear`) | o contorno de LED de trás na borda da tampa |

### 8.8 Como o Marco confere no jogo

1. Garagem → MODELO → cabine **HAYATE** (larga ou quad) → FRENTE → para-choque baixo (ex.: leque): ele fica colado no
   para-choque de fábrica, sem os 2 suportes de reboque aparecendo por cima.
2. MODELO → carga **Baú de alumínio** (ou Leve, Caçamba, Tanque) → LATERAIS → para-lamas: o arco aparece inteiro por fora
   da caixa preta de fábrica, nos dois eixos.
3. Cabine **Curta** ou **Canter** → escapamento alto: encostado na quina da frente da carga (não fica mais no ar).
4. Cabine **chata** → FRENTE → extensão do para-choque + PLACA da frente: a placa fica na frente da extensão.

## 9. Decisões 2 e 3 do Marco (T-386, 2026-11-13)

O Marco respondeu as decisões 2 e 3 da seção 6 (a decisão 1, peças clássicas, **continua sem mudança**). Nenhum modelo .glb,
preço, ganho ou forma de obter peça mudou. Dados: `docs/capturas/pecas/medidas_t386_depois.json` (mesma ferramenta da Parte 1,
`--phase=matrix,bodies` nas 14 peças: 4 neons, 4 canhões, 5 placas do teto e `deck_led_box` de referência). Imagens:
`docs/capturas/pecas/t386/` (só PC, mesma câmera antes e depois).

### 9.1 Neon de chão T-291 (decisão 2: "subir até o chassi, se ficar bom")

| | Antes | Depois |
| --- | --- | --- |
| Altura do topo da peça | 0,43 m (0,38 no Canter), topo 5 cm abaixo do eixo | **rente ao fundo da carroceria**: 0,837 m (0,947 no Canter), 3 mm abaixo dele |
| Cabine × peça (7 cabines) | 28 **soltas** (folga 5–8 cm) | **28 ok** (folga 3 mm) |
| Cargas (9 cargas, chata e Canter) | 36 soltas | **36 ok** |
| Comprimento total do neon (55 caminhões, 2 lados) | 320 m | 245 m (77%): perto das rodas o para-lama de fábrica desce até 0,55–0,70 m e corta a ponta dos trechos |

Como (`game/scripts/truck/underglow_fit.gd`, `underglow_check.gd`):
- A medida (`tools_dev/measure_underglow_t291.gd`) agora grava também `ceil` por caminhão na tabela
  `underglow_fit.json`: raios para cima ao longo da linha de antes; vale a altura que cobre a **maior parte** da linha (moda em
  faixas de 1 cm, a mais baixa das 2 laterais). Medido: 0,840 m em todos os caminhões grandes (as 9 cargas × 6 cabines e a
  carreta) e 0,950 no Canter. Embaixo da carroceria o chão é reto nessa faixa de x (sonda `tools_dev/probe_underglow_ceil_t386.gd`).
- A linha sobe até o topo ficar 3 mm abaixo desse fundo (`TOP_GAP`). Cada desenho sobe até o **topo dele** encostar
  (`KIND_TOP`), então o tubo de neon (contínuo, tracejado, 2 linhas) continua **por baixo do canal** e o LED do trilho para fora:
  o fio de luz aparece de baixo e de lado, e a mancha de luz no asfalto continua igual.
- O que fica mais baixo que esse fundo na linha (para-lama de fábrica, tanque, suporte, travessa da caçamba) sai pelos bloqueios,
  medidos **já na altura nova**. A laje da medida passa só 1 mm acima do topo (`SLAB_TOP`), senão o fundo em que a peça encosta
  bloquearia tudo.
- Subida, a linha vai **8 cm mais para dentro** (`INSET_LIFTED` = 0,28 m, era 0,20): nessa altura as saias clássicas
  (`skirt_chrome`, `skirt_light_bar`, `side_bumper_dx`) chegam até 1,08 m do centro e o LED sai 6,5 cm da linha. Assim nenhuma
  peça vizinha à venda cruza o neon (teste `test_never_crosses_skirts_fenders_steps_ladders`, 8 caminhões).
- Sem `ceil` na tabela (modelo novo ainda não medido), a linha fica onde era (LIFT/AXLE_GAP).

Trade-off: o neon ficou ~23% mais curto em média (na `leve`, de 1,24 para 0,81 m por lado; no Canter do lado esquerdo ficou
mais longo, 0,99 → 3,47 m, porque agora passa acima do tanque). Visto de lado ele aparece como uma linha de luz logo abaixo da
borda da carroceria (antes ficava na altura do cubo da roda).

### 9.2 Canhões do deque (decisão 3: aumentar)

| Peça | Antes (largura ÷ cabine) | Depois |
| --- | --- | --- |
| `deck_pods_square`, `deck_pods_round`, `deck_pods_long` | 0,44–0,46 americana; 0,56–0,63 nas outras; 0,69–0,72 HAYATE | **0,64** americana; **0,80–0,86**; **0,98** HAYATE |
| `deck_pods_five` | 0,59 americana; 0,74–0,91 | **0,64**; **0,80–0,98** |
| (referência) deques de caixa | 0,64 americana; 0,78–0,96 | igual |

Como (`game/scripts/truck/pod_spread.gd`, novo; chamado no `SocketSeat.seat`): os canhões (nós `POD*`) **se afastam para os
lados** até a fileira ter a largura dos deques de caixa (2,14 m na escala da peça, `DECK_W`), no máximo a caixa do encaixe menos
1 cm de cada lado. **Cada canhão continua do mesmo tamanho** (altura, fundo e diâmetro iguais): por isso a altura da pilha, a
tabela do deque de 2 níveis (`stack_fit.json`, refeita e **idêntica**) e a caixa do encaixe não mudam. Em cima de uma caixa (2º
nível) a fileira fica dentro da face de cima dela (`PodSpread.fit_on`).

Na americana fica em 0,64, igual aos deques de caixa ali: o teto curto encolhe todo deque pelo fundo (T-214), e passar disso seria
mais largo que os outros deques. A auditoria marca 0,64 como "fora da família" (mediana 0,79) do mesmo jeito que marca os deques
de caixa na americana; está acima da metade da cabine.

### 9.3 Placa `csign_classic` (decisão 3: aumentar)

| | Antes | Depois |
| --- | --- | --- |
| Largura × altura × espessura | 1,128 × 0,552 × 0,34 m | **1,41 × 0,69 × 0,34 m** (largura e altura × 1,25; a espessura não muda) |
| Largura ÷ carga | 0,43 (0,49 no Canter) | **0,54** (0,61 no Canter); as outras placas: 0,55–0,65 |

Como: campo novo `sign_grow` (1,25) no catálogo (e no `blender/scripts/build_t339_parts.py`, para não sumir se o catálogo for
gerado de novo); `CargoSign.scale_for` deixa a placa crescer até esse fator e `scale_vec` mantém a espessura (a caixa do encaixe
tem 0,36 m de fundo e 0,70 m de altura: × 1,25 dá 0,69 de altura, 1 cm abaixo do limite). Não dá para chegar a 1,53 m (a
`csign_neon`) sem esticar o desenho: × 1,355 passaria de 0,70 de altura.

### 9.4 Conferência de vizinhas e testes

- Pares (PartOverlap.pair, 6 caminhões, montados pelo jogo): `csign_classic` × buzinas/foguetes/contornos do teto/pinturas do
  teto e `deck_pods_round`/`deck_pods_five` × viseiras/2ª parte do teto/retrovisores/buzinas/foguetes: **900 pares, nenhum
  entra nem atravessa** (300 ok, 48 encostam, 552 longe).
- `underglow_t291` 9/9 (teste novo: cada desenho encosta no fundo e a luz fica por baixo do canal; a regra "topo abaixo do eixo"
  virou "topo rente ao fundo medido"), `part_overlap` 17/17 (o neon saiu da lista `KNOWN`: agora é medido como as outras peças),
  `deck_stack` 7/7, `cargo_sign_t339` 7/7, `part_fit` 9/9, `roofbox` 13/13.
- No teste de montagens aleatórias, o neon sorteia com um gerador próprio (semente 386): com o mesmo gerador as outras 20
  montagens mudariam e apareceram 2 casos leves antigos de outras peças (`fb_box_steps` × `lip_neon_splitter` 2,0 cm na HAYATE
  quad/`longo` e `leve`; `mural_mascara_azul` 2,2 cm na caçamba JAC). **Não são desta tarefa**: ficam para uma tarefa própria.

### 9.5 Seção 6 depois da T-386

1. Peças clássicas: **sem mudança** (o Marco ainda vai decidir).
2. Neon de chão: **feito** (rente ao fundo da carroceria, seção 9.1).
3. Canhões e `csign_classic`: **feito** (seções 9.2 e 9.3).

## 10. Tetos raros (T-382, 2026-11-13)

Três peças novas do **deque frontal** (encaixe `andon`, teto da cabine), com silhuetas próprias (nenhum deque existente é
um portal, um disco ou uma torre). Modelos por script (`blender -b --factory-startup -P blender/scripts/build_t382_parts.py`,
geometria em `blender/scripts/accessories/roof_t382.py`), assentados pelo jogo como os deques (escala pela largura do
teto, inclinação, assento/saia no teto real; nas HAYATE a plataforma estica até o fim do teto, `DeckTail`). Peças da
oficina (`style: deco`): cor L/R, brilho e **dano iguais aos outros deques** (amassada: cromo vira aço e inclina; quebrada:
torta e com as luzes apagadas).

| Peça (id) | Forma | Triângulos | Tamanho nominal (L × A × F, m) | Cor de fábrica | Luzes |
| --- | --- | --- | --- | --- | --- |
| Torii dourado com lanternas (`deck_torii`) | portal: 2 colunas, travessa curva com as pontas para cima, placa de letreiro, 7 lanternas de papel, corda trançada com papéis em zigue-zague | **3.742** | 2,14 × 1,19 × 0,93 | `dourado_ambar` | lanternas e neon da travessa **em onda** (de um lado ao outro) |
| Leque gigante de ondas (`deck_sensu`) | leque aberto 168°, 9 painéis pregueados com pintura de ondas (seigaiha), 10 varetas, pino cromado, atrás na cabine | **1.796** | 2,10 × 1,15 × 0,41 | `preto_ciano` | borda de cada painel **em sequência** (acendem um a um, ficam acesos, apagam juntos) |
| Pagode de três andares (`deck_pagoda`) | torre de 3 andons com telhadinhos curvos de quinas para cima e ponteira cromada | **2.848** | 2,10 × 1,18 × 0,93 | `vermelho_amarelo` | cada andar com a sua cor (ciano, âmbar, rosa) e a sua fase; neon dos beirais junto |

Orçamento: ≤ 4.500 triângulos cada (o script falha acima disso). Comparação: os 17 deques à venda têm 404–3.766
(média 2.016); a segunda parte do teto, 948–3.516. Geometria conferida no teste: 0 triângulos virados, 0 degenerados,
0 pares de faces no mesmo plano com materiais diferentes (z-fighting).

### 10.1 Encaixe por cabine (montadas pelo jogo; `tools_dev/measure_t382.gd`)

"Topo até o limite" = folga entre o ponto mais alto da peça montada e o topo da caixa do encaixe. "Entra" = o quanto o
assento entra no teto (o pé da peça; até 2 cm conta como **encosta**). Nenhuma zona protegida (farol, lanterna, seta,
placa, para-brisa, porta, roda) é coberta em nenhuma cabine. Nas HAYATE, largura × fundo × altura incluem a plataforma que
estica até o fim do teto e o assento.

| Peça | Cabine | Escala | Largura × fundo × altura (m) | Topo até o limite da caixa (m) | Veredito | Folga / entra (m) | Zonas |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_torii` | chata | 0,85 | 1,82 × 0,79 × 1,10 | 0,40 | encosta | entra 0,018 | nenhuma |
| `deck_torii` | JAC | 0,92 | 1,96 × 0,85 × 1,15 | 0,40 | encosta | entra 0,012 | nenhuma |
| `deck_torii` | curta | 0,89 | 1,91 × 0,83 × 1,14 | 0,42 | encosta | entra 0,016 | nenhuma |
| `deck_torii` | americana | 0,70 | 1,50 × 0,64 × 1,26 | 0,64 | enterrada leve | entra 0,010 | nenhuma |
| `deck_torii` | HAYATE larga | 1,13 | 2,42 × 2,70 × 1,54 | 0,14 | encosta | entra 0,018 | nenhuma |
| `deck_torii` | HAYATE quad | 1,13 | 2,42 × 2,70 × 1,54 | 0,14 | encosta | entra 0,018 | nenhuma |
| `deck_torii` | Canter | 0,85 | 1,82 × 0,79 × 1,17 | 0,47 | encosta | entra 0,014 | nenhuma |
| `deck_sensu` | chata | 0,86 | 1,81 × 0,35 × 1,03 | 0,42 | encosta | entra 0,012 | nenhuma |
| `deck_sensu` | JAC | 0,93 | 1,96 × 0,38 × 1,14 | 0,41 | encosta | entra 0,014 | nenhuma |
| `deck_sensu` | curta | 0,91 | 1,91 × 0,37 × 1,12 | 0,44 | encosta | entra 0,016 | nenhuma |
| `deck_sensu` | americana | 0,70 | 1,47 × 0,29 × 1,28 | 0,62 | enterrada leve | entra 0,048 | nenhuma |
| `deck_sensu` | HAYATE larga | 1,15 | 2,42 × 2,13 × 1,40 | 0,16 | encosta | entra 0,011 | nenhuma |
| `deck_sensu` | HAYATE quad | 1,15 | 2,42 × 2,13 × 1,40 | 0,16 | encosta | entra 0,011 | nenhuma |
| `deck_sensu` | Canter | 0,85 | 1,78 × 0,35 × 1,10 | 0,51 | encosta | entra 0,014 | nenhuma |
| `deck_pagoda` | chata | 0,86 | 1,81 × 0,80 × 1,10 | 0,38 | encosta | entra 0,013 | nenhuma |
| `deck_pagoda` | JAC | 0,93 | 1,96 × 0,87 × 1,17 | 0,38 | encosta | entra 0,014 | nenhuma |
| `deck_pagoda` | curta | 0,91 | 1,91 × 0,85 × 1,15 | 0,41 | encosta | entra 0,015 | nenhuma |
| `deck_pagoda` | americana | 0,70 | 1,47 × 0,69 × 1,25 | 0,65 | enterrada leve | entra 0,033 | nenhuma |
| `deck_pagoda` | HAYATE larga | 1,15 | 2,42 × 2,72 × 1,57 | 0,12 | encosta | entra 0,011 | nenhuma |
| `deck_pagoda` | HAYATE quad | 1,15 | 2,42 × 2,72 × 1,57 | 0,12 | encosta | entra 0,011 | nenhuma |
| `deck_pagoda` | Canter | 0,85 | 1,78 × 0,80 × 1,13 | 0,47 | encosta | entra 0,012 | nenhuma |

- **Americana** (teto curto e inclinado): as três ficam em 0,70 da escala (fundo limitado por `max_depth`, como todos os
  deques) e o pé do assento entra 1,0–4,8 cm no teto abaulado. É a **mesma regra que já vale para todos os deques**
  (`SEAT_LEVE` = 5 cm por encaixe `andon`/`roof_box`, seção 8.2): **nenhuma exceção nova**. O leque é o que mais entra
  (4,8 cm, perto do limite): a base dele é curta (0,29 m montada) e fica toda atrás, onde o teto da americana cai.
- Encaixe medido do jogo (`PartFit.check_part`: dentro da caixa do encaixe, fora das zonas, assento por raios) nos 17
  modelos (cabine × carga + Canter): sem problema.
- Não empilham: sem 2º nível do deque e sem segunda parte do teto junto (`stack: null`; o jogo já não monta a segunda parte
  do teto com um deque que não aceita peça em cima). Família própria no catálogo (`"rare": true`): `PartFit.socket_parts`
  deixa as três fora das tabelas e lotes dos deques (`stack_fit.json`, `test_part_fit`, `test_deck_stack`).
- `test_part_overlap_scene_t373`: o rodízio agora passa cada peça fora da loja (`shop_hidden`) nas **7 cabines**, sem mudar
  a cabine sorteada das outras peças. As 20 montagens aleatórias (semente 373) ficam **iguais** (as peças fora da loja não
  entram nesse sorteio); as três têm um sorteio próprio (`test_hidden_parts_in_random_loadouts`, semente 382: cada uma em 3
  montagens com as outras peças sorteadas, peça × caminhão e peça × cada outra peça nunca enterrada).
- Achado de passagem (NÃO é destas peças, não mexido): quando o sorteio de 373 mudava (primeira versão, com as três dentro
  dele), apareceram 2 casos de outras peças: `horn_ship` × `visor_v_band` no Canter (entram 4,8 cm) e `wall_anime_neon` na
  americana/longo (chapa cruzando 56 arestas, 1 mm). Ficam para a auditoria das peças.

### 10.2 Loja, raridade e exclusividade (sem economia)

- `PartDef`: `rarity = "rara"`, **preço 0, destaque (Fama que a peça dá) 0, Fama pedida 0**, sem `reward_of`/`factory_of`
  (sem forma de obter). Campos novos: `shop_hidden = true`, `unlock_flag = "rare_roofs_t382"` e `rival_exclusive` (id do rival
  dono; hoje vazio nas três). Peso/durabilidade parecidos com os deques (90/40, 70/30, 110/45 kg/pontos).
- **Nunca na loja**: `GameState.all_parts()` só lista peça escondida com a flag dela ligada (`PartUnlocks`); `can_buy` recusa
  sempre (também no modo de teste e no servidor, que roda o mesmo código). Quem liga a flag: só o **editor de rivais**
  (`RivalSandbox.enter`; `leave` desliga). Lá as três aparecem no Deque frontal da garagem do rival, já "possuídas".
- **Moldura neon** (rosa) no cartão da garagem para raridade `rara` (`GarageCards.NEON_RARITIES`, só visual). Atenção:
  vale para TODA peça `rara`, inclusive as 37 que já estavam à venda (pendência para o Marco confirmar).
- **Exclusiva do rival** (`RivalExclusive`): rótulo "Exclusiva de <rival>" no cartão e na ficha; avisos no editor (cartões
  dos níveis e barra da garagem do rival) quando outro rival usa a peça, quando o mesmo rival tem duas exclusivas no mesmo
  encaixe ou quando o dono não existe. Avisos não bloqueiam o nível (o validador não mudou); o salvamento do rival não mudou
  (migração/backup da T-375).

### 10.3 Animação das luzes

Cada elemento (lanterna, painel, andar) leva a sua fase na UV.x do modelo; o shader das lâmpadas
(`LightPatterns.SIGNATURE_FN`, índices 4–6, catálogo `light_anim`) lê a fase em vez da posição. Mesmo custo de um material
comum: um material por cor e modo no caminhão, nada de script por lâmpada. A peça com animação própria não mostra a
escolha de modo na ficha (`PartLights.has_lights` = falso); freio e dia/noite funcionam como nas outras luzes. O teste
confere 7 / 9 / 3 fases diferentes e que cada fase acende num instante diferente (`LightPatterns.signature_k`, a mesma conta
do shader em GDScript).

### 10.4 Imagens

Em `docs/capturas/pecas/t382/` (legenda em `t382/LEGENDA.md`): 4 ângulos dia e noite de cada peça, as 7 cabines, dano e
quadros da animação. Prévia do modelo sozinho no Blender: `game/assets/vehicles/dekotora/previews/t382_sheet.png`.

### 10.5 Como repetir

| Para | Comando (raiz do projeto, Git Bash, `source tools/env.sh`) |
| --- | --- |
| Refazer os modelos e o catálogo | `"$BLENDER" -b --factory-startup -P blender/scripts/build_t382_parts.py [-- --only id --no-preview]` e depois `"$GODOT" --headless --path game --import` |
| Medidas por cabine (tabela 10.1) | `"$GODOT" --headless --path game -s res://tools_dev/measure_t382.gd` |
| Imagens (janela) | `GODOT=$GODOT PYTHONIOENCODING=utf-8 python -I tools/capture_t382.py [--sheets-only]` |
| Testes | `"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=rare_roofs_t382` e `-- --only=part_overlap` |

## 11. Decisão 1 do Marco: peças clássicas (T-389, 2026-11-13)

O Marco escolheu a **opção (a)**: tirar da loja as clássicas que já têm substituta melhor, com reembolso, e trocar a peça
de fábrica por uma da oficina. **Nenhum modelo .glb foi apagado nem refeito**; nenhum preço, peso ou regra de economia mudou.
Backup: `docs/backup_t389/` (dados e código como eram) e `user://backups/t389_2026-11-13/` (saves do PC).

### 11.1 As 23 clássicas

| Peça | Encaixe | Situação | Substitutas, em ordem (regra na seção 11.2) |
| --- | --- | --- | --- |
| `kw_bumper` Para-choque americano | frente | **saiu da loja** | `fb_smooth_chrome` Cromado liso → `fb_wrap_chrome` |
| `kw_grille` Grade cromada americana | grade | **saiu** | `grille_rad_chrome` (americana) → `grille_panel_louver` (HAYATE) → `grille_bars_led` |
| `grille_frame_chrome` Grade com moldura | grade | **saiu** | `grille_bars_led` (japonesas, Canter) → `grille_panel_louver` → `grille_rad_chrome` |
| `kw_visor` Para-sol cromado com lanternas | viseira | **saiu** | `visor_chrome_v` → `visor_lamp_row` |
| `visor_basic` Quebra-sol simples | viseira | **saiu** | `visor_single_line` → `visor_chrome_v` |
| `visor_gold_lights` Quebra-sol com luzes | viseira | **saiu** | `visor_lamp_row` → `visor_neon_frame` |
| `skirt_chrome` Saia cromada | saia | **saiu** | `skirt_chrome_rails` → `skirt_neon_twin` |
| `skirt_light_bar` Saia com barra de luz | saia | **saiu** | `skirt_neon_twin` → `skirt_chrome_rails` |
| `side_bumper_dx` Estrutura lateral cromada | saia | **saiu** | `skirt_chrome_rails` → `skirt_neon_twin` |
| `underglow_neon_dx` Neon de chão | neon de chão | **saiu** | `underglow_tube` → `underglow_dash` → `underglow_twin` → `underglow_led` |
| `kw_exhaust_stacks` Escapamentos altos cromados | escapamento | **saiu** | `stack_neon_twin` → `stack_j_amber` → `stack_side_triple` |
| `fb_basic` Para-choque simples (de fábrica) | frente | **fica, com o modelo da oficina** | mesmo id, preço, peso, durabilidade e destaque; `accessory_id` passou de `fb_standard_chrome` (clássico) para `fb_smooth_chrome` (encaixe medido por cabine) |
| `kw_steps`, `kw_steps_led`, `step_lit_dx`, `step_metal`, `step_metal_led` (degraus) | degraus | **feito na T-429** | refeitos como peças da oficina (mesmo id, preço, peso); a escada (`ladder_*`) é outro encaixe e convive com os degraus. Saíram do `KNOWN` (encaixe `steps` medido) |
| `hub_chrome`, `hub_chrome_pink`, `hub_gold`, `hub_steel_cyan`, `fumi_sport_rims`, `jac_steel_rims` (rodas) | calotas | **ficam (aceitáveis)** | ficam por cima da roda de fábrica por projeto; há 3 calotas da oficina, mas nenhuma roda inteira (aro) da oficina |

`rb_basic`/`rb_chrome` (para-choque traseiro de fábrica) **não são clássicas**: o modelo `rb_decorative` já tem encaixe medido
(`rear_bumper`). Só têm as normais invertidas (seção 8.5, item 1), que não mudam aqui.

### 11.2 Como funciona no jogo

- Lista `RetiredParts.T389` (`game/scripts/data/retired_parts.gd`): id → substitutas em ordem. `RetiredParts.has()` inclui
  essas 11, então loja, garagem, editor de rivais, bots, rivais e servidor as tratam como as retiradas antigas (não aparecem,
  não se compram, não se instalam). Os `.tres`, modelos e miniaturas continuam no projeto.
- Migração `LegacyParts` (`game/scripts/data/legacy_parts.gd`), chamada pelo `GameState.migrate_profile` (ao abrir o jogo e
  quando o servidor adota o perfil de um jogador), **antes** de qualquer coisa que filtra peça retirada:
  1. backup do perfil como estava em `user://backups/t389/<arquivo>_<data>.json`;
  2. em toda montagem (em uso, guardada de cada cabine/carga e modelos salvos) a clássica vira a substituta que deixa aquele
     caminhão **com a mesma cara**: se a clássica aparecia, a 1ª substituta que cabe; se ela estava só guardada (não cabia,
     ex.: grade de cabine japonesa na HAYATE), a 1ª que também não cabe (continua guardada, nada aparece do nada); sem
     nenhuma assim, a 1ª da lista;
  3. a substituta entra **de graça** onde ficou montada (em uso ou guardada) e nos modelos salvos de uma clássica que o
     jogador tinha (sem isso a montagem teria peça que ele não tem);
  4. cada clássica que o jogador tinha sai e devolve o **preço cheio de loja** (o save não guarda quanto foi pago; mesma
     regra das retiradas da T-215/T-272); o modo das luzes escolhido nela passa para a substituta;
  5. registro `legacy_t389` no perfil (o que foi devolvido, dado e trocado): uma clássica já registrada nunca paga de novo;
  6. aviso discreto na garagem, uma vez: "As peças clássicas montadas viraram a versão da oficina (N). Peças clássicas
     saíram da loja: devolvemos o preço cheio, X ¥."
- Save do Marco no PC (`profile.json`): não tem nenhuma das 11 (só `fb_basic` e `rb_basic`): **nada a devolver**; o
  para-choque de fábrica aparece com o modelo novo.

### 11.3 Testes (`game/tests/test_legacy_parts_t389.gd`, 7 testes)

| Caso | Reembolso |
| --- | --- |
| Perfil com 7 clássicas compradas (5 montadas, 2 em montagens guardadas, 3 em modelos salvos) | **216.000 ¥** (uma vez; rodar de novo e a clássica voltando ao perfil: 0) |
| Modo de teste ligado, quebra-sol simples montado | **5.000 ¥** no dinheiro de verdade (`money_real`) |
| Save real do teste de rede (`BETO3333`, fixture `tests/fixtures/profile_t389_beto.json`): quebra-sol simples na JAC, na chata guardada e no modelo salvo | **5.000 ¥**; as 3 montagens com a viseira de 1 linha; backup gravado |
| Fixture antiga da T-273 (`test_retired_t272`, `test_builds_t273`): grade com moldura guardada na HAYATE (não cabe) | **12.000 ¥** (além dos 15.000 das retiradas da T-272); virou a grade de barras com LED, também guardada: massa, destaque e peças montadas iguais |
| Peça montada sem estar comprada + id que não existe | **0 ¥**; ganha a substituta, sem travar |

Também: as 11 fora da loja e da garagem, substitutas à venda e do mesmo encaixe, nenhuma montagem aponta para peça sumida,
nenhum bot/rival/editor de rivais com clássica retirada, `fb_basic` com os mesmos números. `test_part_overlap_scene_t373`:
as 11 saíram da lista `KNOWN`; o `fb_basic` agora é medido nas 7 cabines (`ALL_CABS`, sem mudar o rodízio nem as 20
montagens sorteadas); ficam em `KNOWN` só os 5 degraus, as 6 rodas e `grille_rad_chrome`.

Testes antigos que compravam uma clássica passaram a usar a substituta (`retired_t272`, `builds_t273`, `garage_presets_t273`,
`game_state`, `profile_store`, `parts_thirdparty`, `rival_refusal`, `light_modes_t340`, `aux_t281`, `underglow_t291`).
Resultado: `legacy_parts_t389` 7/7, `part_overlap` 18/18; suíte inteira em partes (`tools/run_tests_parts.sh`): 1.130 testes,
2 falhas no `garage_presets_t273` (ainda com `visor_basic`), corrigidas e reconferidas depois (4/4).

### 11.4 Seção 6 depois da T-389

1. Peças clássicas: **feito** (opção a). Os **5 degraus**: feito na T-429. Ficam para o Marco decidir depois: as **6 rodas** (aceitar como estão).
2. e 3. Feitos na T-386 (seção 9).

## 12. Rodas da Meshy (T-407, 2026-11-14)

- As 6 rodas T-407 (`wheel_chrome_spokes`, `wheel_deep_dish`, `wheel_star`, `wheel_turbine`, `wheel_neon`,
  `wheel_rusty_work`) são medidas nas **7 cabines** (`game/tests/test_wheels_t407.gd`).
- O sorteio de peças fora da loja (`test_part_overlap_scene_t373.gd`, `test_hidden_parts_in_random_loadouts`) usa a
  isenção de roda no `PartOverlap.zone_hits(..., wheel = true)`: as zonas de porta e de roda não contam para essas peças.

## 13. Peças dos chefes (T-399, 2026-11-14)

- Lote 1: 19 peças exclusivas (10 do Daichi Shirogane, 9 do Renji Kuroda), só no editor de rivais, com etiqueta
  "Exclusiva de …", fora da loja. Decisões pendentes do Marco e imagens: `docs/CONFERENCIA_MARCO.md` (seção T-399).
- Testes: `game/tests/test_boss_parts_t399.gd` (`-- --only=boss_parts_t399`).
- Nota: a seção 12 já era das rodas da T-407, por isso esta entrou como 13.

## 14. Encaixes novos e LOD (T-416, 2026-11-14)

- Encaixe novo "Câmbio" (`int_shift`, subcategoria INTERIOR), com `int_shift_dragon_t416`; e LOD genérico para peças com `model_lod`.

## 15. Remodelagem (T-408, 2026-11-15)

Feitas as fatias 1, 2 e 4 (commit 0f693297). Fatias 3 e 5 esperam o Marco (ver abaixo). Fatia 6 não iniciada.

| Problema | Antes | Depois |
| --- | --- | --- |
| Triângulos virados (fb_standard_chrome, rb_decorative, aux_twin_round, visor_chrome_louver, dump_tarp_roll), por modelo na mesma ordem | 80 / 72 / 80 / 9 / 38 | 0 |
| Pares de z-fighting montados: boxlight, escadas, rb, fb, deques, roofbox/cyl, colmeia | boxlight 46/39/39/5, escadas 32/17/16, rb 6, fb 4–5, deques 2–6, roofbox/cyl 2, colmeia 2 | 0 |

- Sobras sem efeito visível (ficam como estão): fb_wrap_chrome 1, trim_led_band 4, stack_j_amber e stack_neon_twin (fundo escondido), fb_box_* e ladder_chrome (só o mesmo material).
- Buzina × viseira no Canter: 2,1 a 4,9 cm de distância, então não encostam mais.
- wall_anime_neon: os murais da americana e do longo encostam 1 mm no friso do topo do baú (também mural_koi e wall_anime_kitsune). Invisível; não mexido.
- T-428: 3a feita (protetor perfurado de fábrica some com escapamento alto; neon duplo cabe nas 4 cabines, J na chata/HAYATE; aceitos: J na americana 6,8 cm, escapamentos dos chefes 8–9 cm) e 3b aceito.
- 5 degraus: feito na T-429. Encaixe `steps` medido, fora do KNOWN, em ALL_CABS do test_part_overlap_scene_t373 + test_steps_t429. Seção 6 da auditoria: fica só a decisão das 6 rodas/calotas.

**Como repetir** (a partir da raiz do projeto, com o Godot):
- `probe_mesh_t408`: checagem estática das malhas (`game/tools_dev/probe_mesh_t408.gd`).
- `probe_zfight_t408 -- --ids=`: peças montadas; lista os pares com z-fighting (`game/tools_dev/probe_zfight_t408.gd`).
- `probe_pairs_t408 -- --jobs=cab:carga:a+b`: um par específico numa combinação (`game/tools_dev/probe_pairs_t408.gd`).
- Teste: `-- --only=mesh_t408` (6/6).
- `probe_dump_t428 -- --jobs=cab:dump:peca;...` e teste `-- --only=dump_stack_t428`.

## 11. Segunda parte do teto: 7 peças novas (T-450, 2026-11-17)

- As 7 peças novas de teto (`roofbox_bulb_bar`, `roofcyl_horns`, `roofcyl_triple_chrome`, `roofcyl_stand_row`,
  `roofcyl_pods_quad`, `roofbox_rack_lamps`, `roofbox_kanji_sign`) entraram no `ALL_CABS` do `test_part_overlap_scene_t373`,
  então são medidas nas 7 cabines (por POR CIMA e POR BAIXO do deque, como na T-282).
- Resultado (commit c160de25): `part_overlap_t373` 8/8. No `test_part_overlap_scene_t373` as 2 falhas são as antigas de
  montagens aleatórias (mesmos itens da T-408/T-428); as 7 novas passam em todas as cabines.
- Arquivo do teste: `game/tests/test_part_overlap_scene_t373.gd`. Preços e Destaques: `docs/BALANCEAMENTO.md`,
  seção "Segunda parte do teto, leva 2 (T-450)".
