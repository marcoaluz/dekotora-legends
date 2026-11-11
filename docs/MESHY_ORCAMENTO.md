# Orçamento de créditos da Meshy (T-363)

Data: 2026-11-11. Saldo de partida: **1.453** (1.373 mensais que renovam em 2026-12-10 + 80 permanentes).
Reserva intocável: **150**. Disponível para gastar: **1.303**.

## Custos (fonte: docs.meshy.ai/en/api/pricing e /api/rigging-and-animation, lidos em 2026-11-11)

| Operação | Custo |
| --- | --- |
| Remesh | 5 por pedido |
| Rig automático (já inclui andar + correr grátis) | 5 por pedido |
| Animação da biblioteca | 3 por ação (até 10 ações num pedido) |
| Texto para movimento | 10 (modo prime) ou 3 (modo swift) |
| Listar biblioteca, baixar, ver saldo | grátis |
| Tarefa que falha | reembolsada (consumed_credits = 0) |

## Fatos que mudam o plano

- Rig só aceita GLB texturizado, humanoide, rosto para +Z, **até 380.000 triângulos**.
- O mecânico baixado tem **475.996 triângulos**: precisa de remesh antes do rig.
- Os arquivos da API **expiram em 3 dias**: baixar tudo na hora (feito para o mecânico em 2026-11-11).
- O rig aceita `skeleton_template` (meshyrig, mixamo, unity_humanoid, ue5_mannequin…). Para a biblioteca compartilhada (etapa 4) o piloto já usa um template padrão.

## Piloto: mecânico (Oyassan), tarefa de origem `d449d5ae-b7ed-4bfc-a5d0-12fbc3b6e1f1` ("Garage Master Character 3D")

| Passo | Créditos |
| --- | --- |
| Remesh para ~18 mil triângulos | 5 |
| Rig (3 pedidos no pior caso se o template precisar trocar: 5 a 15) | 5 |
| Animações da biblioteca, 10 ações num pedido (idle, falar, acenar, bravo, pensando, vitória, dar de ombros, concordar, deboche, derrota) | 30 |
| Comer salgadinho por texto (prime 10 + aplicar 3) | 13 |
| **Total do piloto** | **53 (teto 63)** |

## Lote (só depois de o Marco aprovar o piloto)

Com o mesmo esqueleto, as animações da biblioteca do mecânico são reaproveitadas pelo Godot (BoneMap), então os outros personagens só pagam remesh + rig.

| Personagem (tarefas encontradas no catálogo) | Remesh | Rig | Total |
| --- | --- | --- | --- |
| Chefe Kimono (Elegant Kimono Boss) | 5 | 5 | 10 |
| Chefe Yakuza (Traditional Yakuza Boss) | 5 | 5 | 10 |
| Chefe Night Drift | 5 | 5 | 10 |
| Chefe Veterano (Veteran Truck Boss) | 5 | 5 | 10 |
| Chefe Punk Goth | 5 | 5 | 10 |
| Protagonista masculino | 5 | 5 | 10 |
| Protagonista feminina | 5 | 5 | 10 |
| Midori (despachante): ainda não achei no catálogo; se não existir, geração nova 5 a 30 + remesh + rig | 0 a 40 | | até 40 |
| Reserva para repetições | | | 100 |
| **Total do lote** | | | **até 240** |

## Totais

| Item | Créditos |
| --- | --- |
| Piloto (teto) | 63 |
| Lote (teto) | 240 |
| **Total estimado (teto)** | **303** |
| Disponível (1.453 − 150) | 1.303 |
| Sobra estimada | ~1.000 |

O total cabe com folga: sigo sem pedir confirmação, mas **paro após o piloto** como você pediu.
Observação: o catálogo foi lido só até os 75 itens mais novos; falta conferir os mais antigos (rivais, Midori).


## Atualização T-364 e T-365 (2026-11-11)

O primeiro mecânico saiu com as mãos fundidas ao quadril (a imagem de origem tinha a mão no bolso) e a roupa rasgava
nas animações. Foi gerado de novo a partir da mesma imagem em A-pose, 3D em T-pose.

| Passo | Créditos |
| --- | --- |
| Imagem para imagem (mesmo mecânico com os braços afastados) | 6 |
| Imagem para 3D, topologia limpa de 15 mil triângulos, textura meshy-n1, T-pose | 15 |
| Rig (andar e correr incluídos) | 5 |
| 10 animações da biblioteca | 30 |
| Animação "Stand and Drink" (testada e descartada) | 3 |
| **Total T-364** | **59** |

Lições para o lote: gerar SEMPRE em A-pose ou T-pose (braços longe do corpo, mãos fora do bolso) e com `pose_mode: "t-pose"`.
Personagem com mãos nos bolsos ou braços colados ao corpo não tem como ser rigado direito, nem repesando no Blender.

T-365 (salgadinho e animação "comer"): 0 créditos. O pacote é o "Snack Bag Prop 3D" que já estava na conta
(tarefa `d9a9d444-0596-4abe-99a4-d2419fda57c4`, o texturizado), decimado de 420 mil para 1.500 triângulos no Blender.
A animação "comer" foi feita por script (IK de 2 ossos), sem a Meshy.

Gasto acumulado do mecânico: 53 (piloto, descartado) + 59 = **112 créditos**. Estimativa do lote continua em até 240.

## Atualização T-367 (2026-11-11): expressões dos rostos

Em vez de animar os chefes em 3D, cada personagem ganha 5 retratos (neutro, falando, ganhou, perdeu, bravo): imagem para imagem
no nano-banana-2, 6 créditos cada. 8 personagens × 5 = 40 imagens = **240 créditos**. Total gasto até aqui (mecânico 112 + expressões 240) = **352**.
Como os chefes não precisam de animação 3D, o lote 3D deles (remesh + rig, 10 créditos cada) fica opcional.

## Atualização T-369 (2026-11-11): chefe de terno

Faltava o rosto do chefe 6 (o de roupa chique): 5 imagens × 6 = **30 créditos**. Gasto total: 112 + 240 + 30 = **382**; saldo 1.121 (reserva de 150 intacta).
