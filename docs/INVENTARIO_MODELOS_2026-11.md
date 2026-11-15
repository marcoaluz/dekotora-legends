# Inventário dos modelos novos da Meshy (T-390, prompt 23F parte 1)

Data: 2026-11-14. Pasta de origem: `docs/Referencias/Novos Itens 3D/` (6 lotes `Meshy_AI_assets_20261114_*`, 3,5 GB,
**fora do Git**: a regra `referencias/` do `.gitignore` cobre a pasta inteira). Nada foi apagado nem movido lá.
O inventário antigo (T-130 a T-211) continua em `docs/INVENTARIO_MODELOS.md`.

## Resumo em uma tela

- **29 modelos** (58 pastas): cada modelo vem em 2 versões, "generate" e "image-to-3d-texture". **São a mesma malha**
  (mesmo número de triângulos e o mesmo tamanho); a "generate" só não tem textura. Usei sempre a texturizada.
- **28 aproveitados**, já convertidos para GLB leve em `game/assets/` com `.json` de metadados ao lado:
  6 de interior da cabine (com LOD), 6 peças externas (só padronizadas, **fora do sistema de peças**) e 16 props de oficina.
- **1 deixado de fora**: a estante de metal (`Industrial_Metal_Shelf`), porque as prateleiras de grade viram lâminas na redução.
- Redução: de **181 mil a 1,69 milhão** de triângulos para **12 a 5.820** (dentro do orçamento pedido). Texturas
  de 4096 para 512/1024 (cor JPEG, ORM e normal PNG). A emissão da Meshy foi descartada em todos (era só ruído).
- **Licença**: plano **pago** da Meshy, informado pelo Marco em 2026-11-14. Sugestão: guardar o comprovante do plano
  (recibo ou fatura do mês de 2026-11) junto dos documentos do jogo.
- Teste novo `game/tests/test_meshy_t390.gd` (3 testes): carrega cada GLB e confere triângulos, tamanho real plausível,
  pivô, nome do nó, texturas de até 1024 px, LOD e compressão VRAM. **3/3 passam.**
- Folhas de contato: `docs/capturas/novos/` (`folha_interior.jpg`, `folha_pecas_externas.jpg`, `folha_oficina_1.jpg`,
  `folha_oficina_2.jpg`, `folha_deixados_de_fora.jpg`).

## Como ler as folhas

Cada linha é um modelo, com 6 quadros na mesma escala: **ORIGINAL 3/4** (a malha da Meshy, já girada e na escala real)
| **reduzido 3/4** (com nome, triângulos e medidas) | **frente** | **lado** | **trás** | **3/4 sem textura** (só a forma,
para julgar a redução). Nas peças de interior que olham para o motorista (volante, quadros, console, rádio) a "frente" é a
face que o motorista vê.

## O que já existia (sem duplicar)

| Pasta | O que tem | Situação |
| --- | --- | --- |
| `docs/Referencias/Cabine_interior_mao/` | mãos (`hand.fbx`), volante Tripo, painel Tripo (`Interno_criado`), 2 fotos | Mão e volante Tripo estão no jogo desde a T-348/T-351 (`hand_t348`, `wheel_t348`); o painel Tripo foi rejeitado na T-348. Nenhum foi tocado agora |
| `docs/Referencias/oficina/` | capturas de outro jogo (Art Truck Battle) usadas como referência das peças (T-210/T-211) | Só imagens, nenhum modelo 3D. Nada a converter |
| `game/assets/` | não havia props de oficina (extintor, tambor, macaco etc.) nem banco, quadro de instrumentos ou console em malha de arquivo | Nada duplicado |

Duas sobreposições que valem decisão do Marco (ver "O que depende do Marco"):
- **Volante**: o `steer_t390` da Meshy (plano pago) pode **substituir** o `wheel_t348` do Tripo, cuja licença ainda está
  pendente (`docs/CREDITOS_INTERIOR_T348.md`).
- **Console**: o `dash_t390` é um console central inteiro (tela, ar, botões, porta-copos); o painel do T-348 é feito
  pelo kit do Blender. Os dois podem conviver (o console no meio, o kit nas laterais).

## Tabela por modelo (aproveitados)

Medidas no eixo do Godot (**L** = largura X, **A** = altura Y, **P** = profundidade Z), em metros. Gerada por
`python -I tools/t390_inventory_table.py`.

| id | modelo Meshy | classe | triângulos (orig. → jogo) | LOD1 | tamanho L x A x P (m) | pivô | cor / ORM / normal / emissão (px) | .glb (KB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `cb_radio_t390` | Vintage_CB_Radio | INTERIOR DA CABINE | 506.644 → 2.910 | 776 | 0.22 x 0.08 x 0.25 | base | 1024 / 512 / 512 / - | 1314 |
| `cluster_digital_t390` | Truck_Cluster_Digital | INTERIOR DA CABINE | 450.498 → 4.850 | 1164 | 0.55 x 0.23 x 0.08 | back | 1024 / 512 / 1024 / - | 1737 |
| `cluster_hybrid_t390` | Truck_Cluster_Hybrid | INTERIOR DA CABINE | 502.676 → 4.850 | 1164 | 0.55 x 0.24 x 0.07 | back | 1024 / 512 / 1024 / - | 1641 |
| `dash_t390` | Truck_Dashboard_Console | INTERIOR DA CABINE | 1.289.106 → 5.819 | 1454 | 0.64 x 0.75 x 0.52 | back_base | 1024 / 512 / 1024 / - | 2108 |
| `seat_t390` | Truck_Driver_Seat | INTERIOR DA CABINE | 997.234 → 5.820 | 1454 | 0.74 x 1.20 x 0.71 | base | 1024 / 512 / 1024 / - | 2165 |
| `steer_t390` | Truck_Steering_Wheel | INTERIOR DA CABINE | 1.168.532 → 5.820 | 1452 | 0.51 x 0.50 x 0.18 | rim | 1024 / 512 / 1024 / - | 1961 |
| `airbag_meshy` | Air_Suspension_Bag | PEÇA EXTERNA | 1.673.368 → 2.486 | - | 0.28 x 0.30 x 0.21 | base | 1024 / 512 / 512 / - | 1213 |
| `bumper_meshy` | Dekotora_Bumper | PEÇA EXTERNA | 331.004 → 4.476 | - | 2.50 x 0.92 x 1.03 | back | 1024 / 512 / 512 / - | 1348 |
| `chrome_rim` | Dekotora_Chrome_Wheel | PEÇA EXTERNA | 791.300 → 2.984 | - | 0.43 x 0.62 x 0.62 | center | 1024 / 512 / 512 / - | 1171 |
| `grille_meshy` | Dekotora_Front_Grille | PEÇA EXTERNA | 857.738 → 4.476 | - | 1.60 x 1.21 x 0.61 | back | 1024 / 512 / 512 / - | 1476 |
| `stack_single` | Dekotora_Exhaust_Stacks | PEÇA EXTERNA | 624.640 → 4.476 | - | 0.42 x 1.80 x 0.32 | base | 1024 / 512 / 512 / - | 1679 |
| `turbo_meshy` | Truck_Turbocharger | PEÇA EXTERNA | 1.304.258 → 2.984 | - | 0.34 x 0.34 x 0.35 | base | 1024 / 512 / 512 / - | 1451 |
| `air_compressor` | Air_Compressor | PROP DE GARAGEM/OFICINA | 1.691.124 → 3.980 | - | 0.63 x 1.05 x 0.65 | base | 1024 / 512 / 512 / - | 1384 |
| `ashtray` | Workshop_Ashtray | PROP DE GARAGEM/OFICINA | 1.028.578 → 1.940 | - | 0.15 x 0.07 x 0.15 | base | 512 / 256 / - / - | 321 |
| `desk_lamp` | Adjustable_Desk_Lamp | PROP DE GARAGEM/OFICINA | 465.598 → 2.910 | - | 0.55 x 0.55 x 0.18 | base | 512 / 256 / - / - | 360 |
| `enamel_mug` | Enamel_Mug | PROP DE GARAGEM/OFICINA | 241.208 → 1.194 | - | 0.12 x 0.09 x 0.09 | base | 512 / 256 / - / - | 187 |
| `factory_lamp` | Hanging_Factory_Light | PROP DE GARAGEM/OFICINA | 451.212 → 2.425 | - | 0.45 x 0.60 x 0.45 | top | 1024 / 512 / 512 / - | 1274 |
| `fire_ext` | Fire_Extinguisher | PROP DE GARAGEM/OFICINA | 181.284 → 1.990 | - | 0.27 x 0.55 x 0.15 | base | 512 / 256 / - / - | 236 |
| `floor_jack` | Hydraulic_Floor_Jack | PROP DE GARAGEM/OFICINA | 637.254 → 3.482 | - | 0.75 x 0.42 x 0.26 | base | 1024 / 512 / 512 / - | 1465 |
| `fuel_jug` | Fuel_Jug | PROP DE GARAGEM/OFICINA | 255.668 → 1.990 | - | 0.42 x 0.47 x 0.14 | base | 512 / 256 / - / - | 228 |
| `oil_drum` | Industrial_Oil_Drum | PROP DE GARAGEM/OFICINA | 219.606 → 1.990 | - | 0.56 x 0.88 x 0.56 | base | 1024 / 512 / 512 / - | 664 |
| `pegboard` | Tool_Pegboard | PROP DE GARAGEM/OFICINA | 1.025.400 → 12 | - | 1.20 x 0.93 x 0.03 | back | 1024 / 512 / 1024 / - | 1283 |
| `route_map` | Route_Map | PROP DE GARAGEM/OFICINA | 349.408 → 1.454 | - | 0.90 x 0.85 x 0.07 | back | 1024 / 512 / 512 / - | 772 |
| `soda_can` | Crushed_Soda_Can | PROP DE GARAGEM/OFICINA | 227.768 → 1.194 | - | 0.06 x 0.11 x 0.06 | base | 512 / 256 / - / - | 245 |
| `tool_cabinet` | Tool_Cabinet | PROP DE GARAGEM/OFICINA | 1.062.632 → 3.879 | - | 0.97 x 1.01 x 0.60 | base | 1024 / 512 / 512 / - | 1139 |
| `wall_clock` | Vintage_Workshop_Clock | PROP DE GARAGEM/OFICINA | 491.578 → 1.938 | - | 0.35 x 0.35 x 0.17 | back | 1024 / 512 / 512 / - | 895 |
| `wall_fan` | Industrial_Wall_Fan | PROP DE GARAGEM/OFICINA | 1.627.602 → 3.980 | - | 0.49 x 0.53 x 0.47 | back | 1024 / 512 / 512 / - | 1546 |
| `worktable` | Tactical_Worktable | PROP DE GARAGEM/OFICINA | 190.548 → 2.910 | - | 1.80 x 0.91 x 0.78 | base | 1024 / 512 / 512 / - | 1074 |

Todos os originais: **1 malha, 1 material**, UV própria da Meshy; texturas cor 4096, normal 4096, metálico, rugosidade
e emissão 2048 (o lote `025123`, de interior, vem sem emissão). Escala de origem: a Meshy normaliza o maior lado para
~1,9 unidade; cada modelo foi posto no tamanho real pela medida da tabela abaixo.

### Escala, qualidade e problemas, modelo a modelo

| id | medida usada para escalar | qualidade depois da redução | problemas / observações |
| --- | --- | --- | --- |
| `seat_t390` | altura 1,20 m (banco com suspensão) | ótima | largura 0,74 m com os braços (banco de caminhão real: 0,6–0,75) |
| `steer_t390` | aro de fora 0,51 m (o do jogo: `WHEEL_R` 0,235 + tubo) | ótima | vinha inclinado 12,7°: endireitado no conversor. Tem um toco de coluna atrás (0,18 m de fundo) |
| `dash_t390` | altura 0,75 m | boa na face; costas irregulares (casca em voxels) | as costas ficam dentro do painel; não aparecem |
| `cluster_digital_t390` | largura 0,55 m | ótima | números e textos inventados pela IA (65 km/h, "12"); sem marca |
| `cluster_hybrid_t390` | largura 0,55 m | ótima | idem; ponteiros pintados na textura (não giram; o jogo já tem ponteiros por shader) |
| `cb_radio_t390` | largura 0,22 m | boa | fio espiral do microfone virou uma faixa |
| `bumper_meshy` | largura 2,50 m (a cabine tem ~2,5) | boa | **as asas laterais vão 1 m para trás**: o pivô "costas" fica na ponta das asas, ~0,8 m atrás da frente da cabine (ver encaixe) |
| `chrome_rim` | diâmetro 0,62 m (aro 22,5") | aceitável | é só o aro, **sem pneu**; a cor é cinza claro (não cromo de verdade); borda com 16 lados de perto |
| `stack_single` | altura 1,80 m | aceitável | o original é um **par**; ficou um só (o do lado +X). A proteção furada ficou levemente irregular |
| `grille_meshy` | largura 1,60 m | boa | não é só a grade: é a **frente inteira** (molduras, emblema em escudo genérico, 0,61 m de fundo) |
| `turbo_meshy` | maior lado 0,35 m | aceitável | fica escondido no motor; útil mais como prop de oficina |
| `airbag_meshy` | altura 0,30 m | boa | fica atrás da roda; útil mais como prop de oficina |
| `air_compressor` | altura 1,05 m | boa | **é compressor de oficina** (tanque vertical, rodas, mangueira), não peça de caminhão: reclassificado como prop |
| `ashtray` | largura 0,15 m | boa | bitucas viraram textura sobre um fundo raso |
| `desk_lamp` | altura 0,55 m (braço aberto) | boa | luminária de grampo; a lâmpada não brilha (a luz deve vir do jogo) |
| `enamel_mug` | altura 0,09 m | ótima | |
| `factory_lamp` | cúpula 0,45 m | boa | pendurada pela corrente (pivô no topo da corrente) |
| `fire_ext` | altura 0,55 m | ótima | |
| `floor_jack` | comprimento 0,75 m | boa | |
| `fuel_jug` | altura 0,47 m | ótima | serve também no cenário (beira de estrada, posto) |
| `oil_drum` | altura 0,88 m (tambor de 200 L) | ótima | serve também no cenário |
| `pegboard` | largura 1,20 m | ótima **como placa** | a chapa furada e as ferramentas finas viraram trapo na redução (9,6 mil tri): virou **placa de 3 cm** com a frente original gravada na textura (12 triângulos); de lado não tem volume |
| `route_map` | largura 0,90 m | boa | **mapa de uma ilha inventada** (não é o Japão), letras ilegíveis; para um mapa clicável da Campanha, use a moldura e troque a textura pelo nosso mapa |
| `soda_can` | altura 0,115 m | ótima | lata amassada com arte de laranja e ondas, sem marca |
| `tool_cabinet` | altura 1,00 m | boa | rodinhas viraram blocos |
| `wall_clock` | diâmetro 0,35 m | boa | **o "4" saiu como "A"** (erro da IA na textura); o relógio é fundo (0,17 m), estilo relógio de navio. Ponteiros pintados: para um relógio que anda, esconder os pintados e pôr ponteiros do jogo |
| `wall_fan` | grade 0,50 m | aceitável de longe | a grade de arame ficou amassada de perto; as pás não giram separadas (é uma malha só) |
| `worktable` | comprimento 1,80 m | ótima | altura 0,91 m |

## Deixado de fora

| Modelo | Por quê | Alternativa |
| --- | --- | --- |
| `Industrial_Metal_Shelf` (estante de metal) | As 5 prateleiras são grade de arame: a redução não consegue fechar os furos; com 5 mil triângulos viram lâminas triangulares atravessando a estante (`docs/capturas/novos/folha_deixados_de_fora.jpg`) | Estante por código (4 colunas + 5 chapas, ~200 triângulos) com a textura gravada desta. Se o Marco quiser, vira tarefa curta. **Feito na T-392** (estante por código; mapa com o nosso Japão) |
| Versões "generate" (29) | Mesma malha da texturizada, sem textura | Nenhuma: ficam só em `docs/Referencias` |
| Mapas de emissão (todos) | São manchas cinza sem sentido (até na lata e no extintor); nas luminárias também não marcam a lâmpada | A luz das luminárias e dos mostradores vem do jogo (material próprio, como no T-348) |

## Encaixe sugerido

### Interior (T-391): `game/assets/vehicles/dekotora/interior/meshy/`

Pontos de `CockpitLayout.compute()` (espaço do modelo do caminhão, frente -Z, motorista em +X). As peças que olham para o
motorista vêm com a face em **+Z** (`"front": [0, 0, 1]` no `.json`), já na posição de instalação; o banco olha para -Z.

| Peça | Onde | Pivô |
| --- | --- | --- |
| `seat_t390` | base no piso: `(drv_x, floor_y, eye_z + 0,12)` | base (piso), banco virado para -Z |
| `steer_t390` | centro do aro em `wheel_c`, girar `wheel_tilt_deg` em X | centro do aro, no plano do aro (de pé) |
| `cluster_digital_t390` / `cluster_hybrid_t390` | costas no painel em `cluster_c` (escolher um dos dois por cabine/estilo) | meio das costas |
| `dash_t390` | console central, costas na parede do painel, entre o motorista e o passageiro (x ≈ 0) | costas, embaixo |
| `cb_radio_t390` | console do teto acima do para-brisa (de cabeça para baixo) ou embaixo do painel | base |

LOD1 de cada um em `interior/meshy/lod/<id>_lod1.glb` (776 a 1.454 triângulos, só cor 512): para a qualidade Baixa.

### Props de oficina e escritório (T-392): `game/assets/props/workshop/`

Pivôs: **base** (chão/mesa), **back** (meio das costas: encosta na parede; frente para -Z) e **top** (luminária
pendurada). Sugestão de lugar: bancada, armário, compressor, macaco, tambor e galão no chão da oficina; painel de
ferramentas, relógio, ventilador e mapa na parede; luminária pendurada no teto; caneca, lata, cinzeiro, luminária de mesa e
extintor na mesa/parede do escritório. Conferir contra o caminho do mecânico é parte da T-392.

### Peças externas (só proposta; NÃO entram no sistema de peças nesta tarefa): `game/assets/vehicles/dekotora/accessories/meshy/`

| Peça | Encaixe proposto | O que falta antes de virar peça da loja |
| --- | --- | --- |
| `bumper_meshy` | `MOUNT_FRONT_BUMPER` / `SOCKET_front_bumper` | recuar o pivô para o fundo do miolo (as asas abraçam os cantos da cabine); medir com o `build_sockets` |
| `grille_meshy` | `SOCKET_grille` | é uma frente inteira de 0,61 m de fundo: só caberia como "frente completa" das cabines chatas; testar sobreposição com faróis |
| `stack_single` | `SOCKET_exhaust_stacks_r` (o esquerdo é o espelho) | perfil de som (`exhsnd_*.tres`) e conferir altura com o deque |
| `chrome_rim` | `MOUNT_WHEEL_*_FACE_*` (face em +X = lado direito) | precisa do pneu do jogo em volta; 6 a 10 rodas por caminhão = 18 a 30 mil triângulos: talvez LOD |
| `turbo_meshy`, `airbag_meshy` | — | ficam escondidos no caminhão; sugestão: usar como props de oficina (prateleira, bancada) |

## Convenções dos arquivos

- Eixos do Godot: +Y para cima, frente -Z, direita +X; metros. Nome do nó `M_<id>` (nenhum id termina em `_wheel`,
  `_col` etc., que o Godot troca de tipo).
- `.json` ao lado de cada `.glb`: `id`, `class`, `use`, `license`, `source_name`/`source_folder`/`source_lot`,
  `source_tris`, `tris`, `budget`, `size_m`, `aabb_min`/`aabb_max`, `offset` (do pivô ao centro da caixa), `pivot`,
  `anchor` (sempre a origem), `front`, `mount`, `notes`, `textures` (tamanho e canais de cada mapa e os de origem),
  `lod1` (interior), `glb_bytes`.
- Texturas: cor JPEG; ORM PNG (R = 1, G = rugosidade, B = metal; sem ORM quando o metal é zero e a rugosidade
  constante); normal PNG tangente (OpenGL). O Godot extrai as imagens ao lado do `.glb`; o
  `tools/import_textures_3d.sh` põe compressão VRAM + mipmaps (e "mapa de normais" nos `_nrm`).
- Peso no projeto: 33 MB de `.glb` + as imagens extraídas (~27 MB): 60 MB no Git. No APK entram as versões
  comprimidas (ETC2), bem menores.

## Como repetir a conversão

Na raiz do projeto, Git Bash. **Até 3 modelos por processo e um programa por vez** (a rodada com os 29 de uma vez foi
derrubada por falta de memória):

```
source tools/env.sh
"$BLENDER" -b --factory-startup -P blender/scripts/build_t390_meshy.py -- --list
"$BLENDER" -b --factory-startup -P blender/scripts/build_t390_meshy.py -- --only seat_t390,steer_t390,dash_t390 --sheet "D:/DEV/dekotora-legends/dekotora-legends/blender/renders/t390/sheet"
# ... repetir em lotes de 3 para os outros ids da lista ...
"$BLENDER" -b --factory-startup -P tools/sheet_t390.py -- "D:/DEV/dekotora-legends/dekotora-legends/blender/renders/t390/sheet" "D:/DEV/dekotora-legends/dekotora-legends/docs/capturas/novos"
"$GODOT" --headless --path game --import
bash tools/import_textures_3d.sh game/assets/props/workshop game/assets/vehicles/dekotora/accessories/meshy game/assets/vehicles/dekotora/interior/meshy game/assets/vehicles/dekotora/interior/meshy/lod
"$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only=meshy_t390
python -I tools/t390_inventory_table.py
```

Como funciona (`build_t390_meshy.py`): importa o FBX texturizado → gira (frente da Meshy -Y → -Z do Godot; o interior
fica virado para o motorista) → escala pela medida real da tabela (`lib/t390_meshy_table.py`) → pivô → copia a malha,
**tira a UV da Meshy**, solda e reduz (colapso; se travar em chapa furada, casca em voxels e reduz de novo) → UV nova
(Smart UV) → **grava** (bake no Cycles) cor, rugosidade/metal e normal da malha original na leve → exporta GLB + JSON
(+ LOD1 no interior). Determinístico: mesma entrada, mesma geometria e mesmas texturas.

Por que gravar e não só reduzir: com a UV da Meshy (centenas de ilhas), reduzir 200 a 800 vezes rasga a arte em cacos
(teste da lata: as laranjas viraram triângulos soltos). Com a UV nova e o bake, a lata reduzida fica igual à original.

## O que depende do Marco

1. **Licença**: confirmado plano pago (2026-11-14). Guardar o comprovante. Registrar em `game/assets/LICENCAS.md`
   (tarefa mecânica, delegada).
2. **Volante**: trocar o `wheel_t348` (Tripo, licença pendente) pelo `steer_t390` (Meshy paga) na T-391? Recomendo trocar.
3. **Quadro de instrumentos**: digital, analógico + tela, ou os dois como peça de interior à escolha?
4. **Estante de metal**: refazer por código (tarefa curta) ou deixar sem estante? *(feito na T-392 (estante por código; mapa com o nosso Japão))*
5. **Peças externas**: o para-choque, a frente/grade, o escapamento e o aro só viram peças da loja numa tarefa própria
   (encaixe medido, preço, catálogo). Turbo e bolsa de ar: usar como enfeite da oficina? *(feito na T-423: aro, escapamento, grade e para-choque na loja; turbo e bolsa de ar seguem pendentes)*
6. **Mapa de rotas**: usar a moldura com o nosso mapa (Japão) na textura, ou o mapa inventado como está? *(feito na T-392 (estante por código; mapa com o nosso Japão))*
