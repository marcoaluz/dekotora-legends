# T-463 · "A música é a energia do jogo" — medições antes e depois

Tudo medido nos arquivos do jogo, sem mudar nenhum arquivo de música do Marco. O jogo soma um ganho por faixa
(`game/data/audio/music_gain.tres`) e a mistura nova (`game/data/audio/audio_mix.tres`).

Ferramentas (Python do Blender, que tem numpy e lê mp3/ogg):

```
D:/Blender/blender.exe -b --factory-startup -P tools/music_loudness_t463.py -- --self-test --write   (~4 min)
D:/Blender/blender.exe -b --factory-startup -P tools/music_mix_t463.py                               (segundos)
```

- Medidor: EBU R128 / ITU-R BS.1770-4 (filtro K, blocos de 400 ms, portas -70 LUFS e -10 LU), pico real com 4x de
  sobreamostragem. Autoteste: seno de 1 kHz a 0 dBFS num canal = -3,01 LUFS (certo pela norma); a -20 dBFS nos 2
  canais = -20,00 LUFS; pico entre amostras de um seno em fs/4 achado (+0,1 dBTP com amostras a -3 dB).
- Regra do ganho: alvo **-14 LUFS**; se o pico real passar de **-1 dBTP**, o ganho é cortado; passos de 0,1 dB
  arredondados para baixo. Arquivo silencioso (`fase_prov_*`) fica sem entrada = 0 dB.

## 1. Cada faixa: LUFS antes, ganho, LUFS depois

![LUFS por faixa](lufs_por_faixa.png)

| Faixa | LUFS antes | Pico antes (dBTP) | Ganho no jogo (dB) | LUFS depois | Pico depois (dBTP) |
| --- | ---: | ---: | ---: | ---: | ---: |
| boss_enka_rock.mp3 | -10,6 | 0,8 | -3,5 | -14,1 | -2,7 |
| chrome_dynasty_signature.ogg | -11,1 | -0,5 | -2,9 | -14,0 | -3,4 |
| f01_daigo_n1.ogg | -15,7 | -3,6 | +1,7 | -14,0 | -1,9 |
| f02_reika_n1.ogg | -15,8 | -3,2 | +1,7 | -14,1 | -1,5 |
| f03_takeshi_n1.ogg | -15,9 | -3,4 | +1,9 | -14,0 | -1,5 |
| f04_ren_n1.ogg | -15,6 | -4,0 | +1,5 | -14,1 | -2,5 |
| f05_miyuki_n1.ogg | -16,3 | -3,7 | +2,3 | -14,0 | -1,4 |
| f06_daigo_n2.ogg | -15,4 | -3,9 | +1,3 | -14,1 | -2,5 |
| f07_takeshi_n2.ogg | -15,4 | -2,7 | +1,4 | -14,1 | -1,3 |
| f08_reika_n2.ogg | -16,1 | -2,4 | +1,3 | -14,8 | -1,1 |
| f09_ren_n2.ogg | -15,4 | -3,8 | +1,4 | -14,0 | -2,4 |
| f10_miyuki_n2.ogg | -16,2 | -3,1 | +2,1 | -14,1 | -1,0 |
| f11_renji.ogg | -15,5 | -3,1 | +1,4 | -14,1 | -1,7 |
| f12_daichi.ogg | -14,3 | -3,0 | +0,2 | -14,1 | -2,8 |
| fase_prov_3min.wav | silêncio | — | sem entrada (0) | — | — |
| fase_prov_4min.wav | silêncio | — | sem entrada (0) | — | — |
| fase_prov_5min.wav | silêncio | — | sem entrada (0) | — | — |
| garage_chill.mp3 | -15,9 | -1,4 | +0,3 | -15,6 | -1,1 |
| lobby_wait.mp3 | -16,6 | -0,9 | -0,2 | -16,8 | -1,1 |
| menu_citypop.mp3 | -14,4 | 0,2 | -1,2 | -15,6 | -1,0 |
| race_day_rock.mp3 | -10,4 | 0,2 | -3,6 | -14,0 | -3,4 |
| race_night_synthwave.mp3 | -10,7 | 0,8 | -3,4 | -14,1 | -2,5 |
| results_lose.mp3 | -13,2 | -1,3 | -0,8 | -14,1 | -2,1 |
| results_win.mp3 | -11,8 | -0,1 | -2,3 | -14,1 | -2,4 |

Notas:
- As 12 músicas das fases estavam entre -14,3 e -16,3 LUFS (o "-19 dBFS" do diagnóstico é RMS, que não conta como o
  ouvido): sozinhas, elas ganham só +0,2 a +2,3 dB. O que mais traz a música para a frente é a mistura (seção 2).
- As antigas (`race_day_rock`, `race_night_synthwave`, `boss_enka_rock`) e a assinatura estavam bem mais altas
  (-10,4 a -11,1 LUFS) e descem ~3 dB: agora todas tocam no mesmo nível.
- Ficam abaixo do alvo porque o pico manda: `f08_reika_n2`, `garage_chill`, `lobby_wait`, `menu_citypop`.

## 2. A mistura na corrida (estimativa no ouvido)

Velocidade de cruzeiro, música da fase tocando, volumes de fábrica. Camadas somadas como na `RaceAudio` (vento 0,55 a
-8 dB e pneu 0,75 a -9 dB, os dois -7 dB por baixo da música; motor `el_i6` a 1900 rpm). EQ aproximado: resposta do
EQ6 interpolada entre os centros das bandas, filtro K por banda de 1/3 de oitava.

| Camada | Antes | Depois | Diferença |
| --- | ---: | ---: | ---: |
| Música da fase (média f01-f12) | -21,6 | -16,1 | +5,5 |
| Motor do jogador (el_i6, 1900 rpm) | -14,4 | -19,0 | -4,6 |
| Vento | -37,1 | -43,6 | -6,5 |
| Pneu na estrada | -32,9 | -39,2 | -6,3 |
| Voz do rival (sem ducking) | -18,1 | -15,2 | +2,9 |

- EQ: motor -2,08 LU, vento -2,07 LU, pneu -1,85 LU (perda de loudness só pelo EQ)
- Música - motor: antes -7,2 LU, depois +2,9 LU
- Voz - música abaixada: antes +10,5 LU (duck -7), depois +4,9 LU (duck -4)

Mascaramento por 1/3 de oitava (motor + ambiente acima da música, em dB; positivo = cobre a música):

| Hz | Antes | Depois |
| ---: | ---: | ---: |
| 50 | -4,0 | -13,4 |
| 63 | -6,4 | -16,3 |
| 80 | -5,6 | -15,4 |
| 100 | +15,2 | +5,7 |
| 125 | +8,9 | -1,0 |
| 160 | +5,5 | -5,0 |
| 200 | +4,1 | -6,9 |
| 250 | +12,6 | +1,1 |
| 315 | +10,3 | -1,7 |
| 400 | +9,1 | -2,7 |
| 500 | +14,9 | +3,5 |
| 630 | +12,3 | +1,2 |
| 800 | +8,8 | -2,0 |
| 1000 | +9,5 | -1,0 |
| 1250 | +13,0 | +2,8 |
| 1600 | +20,0 | +10,2 |
| 2000 | +11,9 | +2,4 |
| 2500 | +12,5 | +3,2 |
| 3150 | +11,9 | +3,0 |
| 4000 | +11,0 | +2,2 |

Antes | Depois (verde = música, vermelho = motor, azul = ambiente):

![antes](espectro_antes.png)
![depois](espectro_depois.png)

Leitura do mascaramento: antes o motor ficava 4 a 20 dB acima da música de 100 Hz a 4 kHz (o ouvido perde a música
inteira). Depois sobra cobertura no 100 Hz (o ronco do diesel; cortado só -1,5 dB de propósito, é a alma do
caminhão) e no pico estreito de 1,6 kHz do motor (um EQ de 6 bandas não acerta um pico tão estreito sem tirar o
médio da música junto). Na faixa de médios-graves (125-1000 Hz), onde ficam baixo, guitarra e voz da música, o motor
ficou abaixo ou empatado com a música.

## 3. O que mudou no jogo (valores de fábrica)

| Item | Antes | Depois |
| --- | --- | --- |
| Slider Música | 80% (-1,9 dB) | 100% (0 dB) |
| Slider Motor | não existia (seguia Efeitos, 100%) | 75% (-2,5 dB) |
| Slider Efeitos | 100% | 85% (-1,4 dB) |
| Slider Vozes | 90% | 100% + 2 dB no barramento |
| Player da música (menu, fase, editor) | -4 dB | -2 dB + ganho da faixa |
| Jingle vitória/derrota | -2 dB | 0 dB + ganho da faixa |
| Ambiente (vento, estrada, chuva, cenário, trens) | no SFX | barramento Ambient → SFX, -3 dB, EQ |
| EQ Motor (32/100/320/1k/3,2k/10k Hz) | nenhum | 0 / -1,5 / -4 / -2,5 / -1 / 0 dB |
| EQ Ambiente | nenhum | 0 / -2 / -4 / -1,5 / 0 / 0 dB |
| Ducking enquanto alguém fala | -7 dB, volta em 0,45 s | -4 dB, desce 0,10 s, volta 0,25 s |
| Master | sem proteção | limitador, teto -0,5 dB |

Quem já tinha mexido num slider fica com o valor dele (ver `docs/DECISOES.md`, T-463). Para ouvir o antes:
`-- --mix=old`.

Arquivos: `medicoes.json` (todos os números, inclusive o espectro de cada arquivo), `mistura.txt` (saída do
`music_mix_t463.py`).
