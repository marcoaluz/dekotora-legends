# Auditoria das peças (T-373, parte 1)

Data: 2026-11-12. **Só medição: nenhuma peça, preço, modelo ou regra do jogo foi alterada.**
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

1. **Peças clássicas (23)**, entre elas `fb_basic` e `rb_basic`, que **vêm em todo caminhão novo**:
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
