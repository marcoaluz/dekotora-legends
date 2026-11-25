# T-501: som do motor de cada cabine (quadro dos 7 perfis)

Gerado por `python -I tools/gen_t501_cab_sounds.py` (a tabela do script é a fonte). Base = o som principal do
motor (T-404, loops do ElevenLabs afinados pelo giro) com o escapamento de cada caminhão por cima (T-347).
Nenhum áudio novo: a cabine só muda tom, filtro, mistura e efeitos em tempo de execução.

**T-505 (2026-11-25):** cada cabine ganhou loops PRÓPRIOS (o motor padrão recriado no ElevenLabs, `docs/audio_t505/README.md`). Com eles tocando (modo "el", motor padrão ou o leve do Canter), este ajuste vira **reserva**: só entra quando faltam os arquivos, em outro modo do som, com o 6 cil. preparado ou o V8, e nos rivais do celular. A cara chata usa os loops do som padrão (T-404) sem ajuste por cima.

| Cabine | Personalidade | Tom lenta → corte | Grave / corpo / latido / brilho | Abafador | Aspereza | Ronco grave | Outros |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Cara chata** (`chata`) | Abafada e encorpada: o motor fica debaixo da cabine, o som sai por baixo, cheio no corpo e sem brilho. | 0 → -0,5 st | +1,5 / +2,5 / -2,5 / -3,0 dB | x0,55, resson. +0,1 | — | — | soltando +0,5 dB, escape aberto -2,0 dB, turbina -1,5 dB, volume +1,5 dB |
| **Japonesa alta** (`jac`) | Fina, rápida e limpa: cabine moderna, o giro sobe e o tom sobe junto, a turbina aparece mais. | +0,5 → +2,5 st | -2,0 / -1,5 / +1,5 / +2,0 dB | x1,20 | — | — | soltando -1,5 dB, turbina +2,0 dB, volume +0,8 dB |
| **Curta japonesa** (`curta`) | Nervosa e anasalada: caminhão curto, nota aguda com um 'honk' no médio e solta rápido. | +1,5 → +3,0 st | -2,5 / +1,0 / +3,5 / +0,5 dB | x1,00, resson. +0,2 | 0,06 | — | acelerando +0,5 dB, soltando -2,5 dB, escape aberto +1,0 dB, volume +1,2 dB |
| **Americana** (`americana`) | Grave e rouca: capô comprido, nota baixa, aspereza no escape e um rugido grave por baixo (uma oitava abaixo). | -2,5 → -1,0 st | +4,0 / +1,0 / +1,0 / -1,5 dB | x0,90, resson. +0,1 | 0,22 | -6,0 dB até 150 Hz | acelerando +1,0 dB, escape aberto +2,0 dB, turbina -1,0 dB, volume +0,5 dB |
| **Plana larga** (`flat_wide`) | Redonda e larga: grave cheio de estrada, sem aspereza, com um ronco grave leve; o caminhão de viagem. | -1,0 → -0,5 st | +2,5 / +3,0 / -1,5 / -1,0 dB | x0,80, resson. -0,1 | — | -13,0 dB até 110 Hz | soltando +1,0 dB, escape aberto -1,0 dB, volume +1,0 dB |
| **Plana de 4 faróis** (`flat_quad`) | Clássica de obra: metálica e rouca no médio, cano que 'canta' (ressonância) e escape aberto mais alto. | 0 → +1,0 st | 0 / -2,0 / +2,5 / +2,5 dB | x1,15, resson. +0,2 | 0,12 | — | escape aberto +3,0 dB, volume +0,6 dB |
| **Curta do Canter** (`canter`) | Leve e zunida: caminhão pequeno, a mais aguda, cabine de lata que ressoa e chiado em cima. | +1,5 → +3,5 st | -3,0 / +1,5 / +0,5 / +3,0 dB | x1,05, resson. +0,1 | 0,04 | — | soltando -1,0 dB, volume +1,2 dB |

st = semitons (12 = uma oitava). Abafador = multiplica o passa-baixa do escape (menor = mais abafado).
Aspereza = distorção no PC; no celular vira mais latido/brilho no equalizador (mais barato).
Ronco grave = o mesmo loop do motor uma oitava abaixo, só os graves (só no caminhão do jogador).

## Distância entre os perfis

1 = claramente diferente (1 semitom, 3 dB, um quarto do abafador...). O teste exige pelo menos 1,2 entre quaisquer dois.

| | chata | jac | curta | americana | flat_wide | flat_quad | canter |
| --- | --- | --- | --- | --- | --- | --- | --- |
| chata | — | 6,3 | 6,1 | 5,7 | 3,4 | 5,9 | 6,4 |
| jac | 6,3 | — | 2,6 | 6,8 | 5,4 | 2,9 | 2,4 |
| curta | 6,1 | 2,6 | — | 7,2 | 6,0 | 3,3 | 1,6 |
| americana | 5,7 | 6,8 | 7,2 | — | 3,4 | 5,4 | 7,6 |
| flat_wide | 3,4 | 5,4 | 6,0 | 3,4 | — | 5,0 | 6,1 |
| flat_quad | 5,9 | 2,9 | 3,3 | 5,4 | 5,0 | — | 3,7 |
| canter | 6,4 | 2,4 | 1,6 | 7,6 | 6,1 | 3,7 | — |
