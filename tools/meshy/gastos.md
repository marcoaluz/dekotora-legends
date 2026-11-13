# Gastos na Meshy (T-363)

Saldo inicial em 2026-11-11: 1.453. Reserva intocável: 150.

| Data | ID da tarefa | O que fez | Créditos | Saldo depois |
| --- | --- | --- | --- | --- |
| 2026-11-11 | d449d5ae…f1 / 7236c0ef…d1 | Download do GLB do mecânico (grátis) | 0 | 1.453 |
| 2026-11-11 | 01a1cb46-a0bb-7172-8ff5-89e0151c8b12 | Remesh do mecânico: 475.996 → 18.658 triângulos (mantém textura) | 5 | 1.448 |
| 2026-11-11 | 01a1cb49-4883-75fa-8a1e-89641c33b937 | Rig do mecânico, 1,65 m, esqueleto meshyrig (24 ossos) + andar + correr grátis | 5 | 1.443 |
| 2026-11-11 | 01a1cb4a-526c-7561-9c4b-227273b49b9c | 10 animações da biblioteca em um arquivo (ids 0, 308, 28, 311, 36, 59, 317, 25, 318, 391); ficou 20+ min em 95% antes de concluir | 30 | 1.413 |
| 2026-11-11 | 01a1cb4a-55b2-72ca-839d-78d136511881 | Texto para movimento (prime, 8 s): mecânico comendo salgadinho | 10 | 1.403 |
| 2026-11-11 | 01a1cb4c-4bf4-71bc-87ff-2c4739a95e20 | Aplicação do movimento "comer" no rig | 3 | 1.400 |

**Total do piloto: 53 créditos. Saldo conferido na Meshy: 1.400.** Nenhuma tarefa falhou.

## T-364: refazer o mecânico sem deformação (a malha 1 tinha as mãos fundidas ao quadril)

Tentei primeiro refazer os pesos no Blender (calor automático): piorou, porque a malha é uma peça só com mãos no bolso. Causa raiz: a imagem de origem tinha a mão no bolso. Solução: mesma imagem, braços afastados, 3D em T-pose.

| Data | ID da tarefa | O que fez | Créditos |
| --- | --- | --- | --- |
| 2026-11-11 | 01a1cb84-380f-708a-ba1c-1f063ddf1a26 | Imagem para imagem (nano-banana-2): mesmo mecânico em A-pose, braços afastados | 6 |
| 2026-11-11 | 01a1cb85-8109-779e-a070-4bbc0ebe53bc | Imagem para 3D, meshy-t2.5 topologia limpa 15 mil, textura meshy-n1, T-pose | 15 |
| 2026-11-11 | 01a1cb86-8b6e-70e1-9251-ed6543e69ef8 | Rig 1,75 m (meshyrig, 24 ossos) + andar + correr | 5 |
| 2026-11-11 | 01a1cb89-2407-7540-84c1-a1c3d74f98a8 | 10 animações da biblioteca (0, 308, 28, 311, 36, 59, 317, 25, 318, 391) | 30 |
| 2026-11-11 | 01a1cb89-25b6-729a-9988-9c8b5c0d5471 | Animação "Stand and Drink" (342), base do comer | 3 |

Subtotal T-364: 59 créditos. Acumulado (piloto 53 + T-364 59) = 112.

**Saldo conferido na Meshy depois da T-364: 1.391.** Pelas minhas contas deveria ser 1.341 (1.453 − 112). A diferença de +50 apareceu nos créditos permanentes (80 → 130): entrou crédito na conta fora desta sessão. Gasto real desta tarefa: 112 créditos no total (piloto 53 + T-364 59).

T-365: baixei o prop `d9a9d444-0596-4abe-99a4-d2419fda57c4` (Snack Bag Prop 3D, texturizado) e o `8de864aa…` (sem textura, não usado). Download é grátis: **0 créditos**.

## T-367: expressões dos rostos (imagem para imagem, nano-banana-2, 6 créditos cada)

40 imagens: mecânico 5 (neutro, falando, ganhou, perdeu, bravo), protagonista, protagonista feminina e 5 chefes (Kimono, Yakuza,
Night Drift, Veterano, Punk Goth) com 5 cada = **240 créditos**. Tarefas `01a1cba6-*` (mecânico), `01a1cba7-*` (protagonistas),
`01a1cba9-*` (chefes). Nenhuma falhou. Imagens em `docs/Personagens/<id>_<expressão>.png` (fora do Git).

## T-369: rostos do chefe de terno (Renji Kuroda, antes chamado de outro nome)

5 imagens (neutro, falando, ganhou, perdeu, bravo), imagem para imagem, nano-banana-2, 6 cada = **30 créditos**. Tarefas `01a1cbd0-*`, fonte `91bc51ec-6598-431d-8cd8-bac88b752712` (a versão de terno formal do chefe final de roupa chique). Nenhuma falhou. **Saldo conferido: 1.121.** Total gasto até aqui: mecânico 112 + expressões 240 + terno 30 = **382**.
