# Rodas da Meshy (T-407, lote 1) — legenda das imagens

| Arquivo | O que mostra |
| --- | --- |
| `rodas_todas.png` | As 6 rodas montadas no caminhão de teste (baú, cabine chata), roda da frente de 3/4 de perto. Em cima dia, embaixo noite. Ordem: cromada de raios, prato fundo, estrela, turbina, neon, enferrujada |
| `rodas_wheel_<id>.png` | Uma roda em 4 ângulos: 3/4 da frente de perto, de lado na roda da frente, rodas de trás de lado, 3/4 de trás no arco de trás. Em cima dia, embaixo noite |
| `conversao_blender.png` | Conversão no Blender, uma linha por roda: original da Meshy (girado e achatado) · peça do jogo 3/4, frente e lado (cores = materiais: cinza = cromo do jogo, amarelo = dourado, ciano = luz neon, outra cor = textura) · só a forma · frente com a textura · LOD1 (o que aparece de longe) |
| `meshy_lite_x_m6.png` | A mesma roda nos dois modelos da Meshy: em cima meshy-6-lite (descartada), embaixo meshy-6 (escolhida) |
| `meshy_previas_a.png`, `_b.png` | As prévias sem textura (5 ângulos, as duas faces), antes de gastar com textura |
| `meshy_refinos.png` | As 6 rodas texturizadas, como a Meshy mostra |

Gerar de novo: `PYTHONIOENCODING=utf-8 python -I tools/capture_t407.py` (janela do Godot; `--sheets-only` só refaz as folhas).
