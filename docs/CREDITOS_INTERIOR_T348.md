# Créditos e origem: interior da cabine (T-348)

Tudo o que entrou no jogo é versão **reduzida** gerada por script; os originais pesados ficam em
`docs/Referencias/Cabine_interior_mao/` (fora de `game/`, não vão para o APK). Nada foi apagado nem movido de lá.

| O que | Origem | Licença / situação | Arquivo no jogo | Script |
| --- | --- | --- | --- | --- |
| Mão do motorista (luva branca) | `Modelos de mão/hand.fbx` (antebraço + mão com 20 ossos de dedo, 109 mil triângulos). A pasta não traz README nem nome de site; o `.obj` de `hands` diz só "Blender v2.80, hands.blend" e o `right_hand.OBJ` diz "ZBrush 2018". | **Declarado livre pelo Marco em 2026-11-08** ("livre de licença, pode ser usada no jogo"). Sem outra prova na pasta. | `game/assets/vehicles/dekotora/interior/hand_t348.glb` (1.600 triângulos, ~100 KB) | `blender/scripts/build_t348_hands.py` |
| Volante (miolo com barra de botões; o aro é pintado pelo jogo) | `Volante/tripo_pbr_model_ec56f65a-….fbx` + 4 texturas PBR 4096 px. Gerado por IA (**Tripo**) a partir das imagens de referência. | **Gerado por IA/Tripo, fornecido pelo Marco em 2026-11-08, uso declarado livre pelo Marco.** Falta o Marco confirmar o plano do Tripo (ver "Pendência"). | `game/assets/vehicles/dekotora/interior/wheel_t348.glb` (3.200 triângulos, ~220 KB) + `game/assets/textures/interior/wheel_t348.png` (512 px) | `blender/scripts/build_t348_wheel.py` |
| Painel/interior de van | `Interno_criado/tripo_pbr_model_9d27f376-….fbx` (Tripo, IA). | Mesma situação do volante. | **Não entrou no jogo**: malha derretida (95 mil triângulos, 402 pedaços soltos, 17.755 bordas abertas, volante à esquerda, peças grudadas). Usado só como referência. Prova: `docs/capturas_t348/tripo/painel_*.png`. | `blender/scripts/t348_probe_tripo.py` (só mede e faz prints) |
| Imagens `Interior_caminhão_proximo.jpg` / `_longe.jpg` | Renders de modelos de loja com marca d'água. | **Só referência de composição** (console virado para o motorista, relógios em tubos, barra de botões no volante, painel em dois tons, costura em losango nos bancos). Nenhuma malha, logotipo ou textura copiada. | — | — |
| Kit do interior (cowl dos relógios, console, saídas de ar, porta, banco, para-sol, retrovisor interno, amuleto, celular, papéis, lenços, café, CB, alça) | Desenho nosso, por código. | Nosso. | `game/assets/vehicles/dekotora/interior/interior_kit_t348.glb` | `blender/scripts/build_t348_interior.py` (+ `lib/t348_geo.py`, `lib/t348_modules.py`) |
| Textura de detalhe (granulado, couro, trama, sujeira) | Ruído filtrado por numpy, nosso. | Nosso. | `game/assets/textures/interior/interior_detail_t348.png` | `build_t348_interior.py` |
| Atlas de etiquetas (rádio, teclas, papéis, celular, amuleto 交通安全, adesivos) | Desenhado no Godot com as fontes do projeto (OFL). | Nosso. | `game/assets/textures/interior/interior_atlas_t348.png` | `game/tools_dev/make_interior_atlas_t348.gd` |

## Pendência (só o Marco resolve)

- **Plano do Tripo**: pelo que conheço dos termos do Tripo, modelos gerados no plano gratuito costumam ficar públicos e
  sob licença de atribuição (CC BY 4.0, que exige crédito), e nos planos pagos o uso comercial fica com quem gerou.
  Confirme em qual plano o volante foi gerado. Se for o gratuito, basta manter este crédito (e pôr nos créditos do jogo).
  Se o Marco preferir não depender disso, o volante por código da T-325 continua no jogo como reserva (é só apagar
  `wheel_t348.glb` que o jogo volta a ele sozinho).
