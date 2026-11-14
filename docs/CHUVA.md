# Chuva com raios (T-380): fases 3, 8 e 10

Só **visual e som**. Nada disso entra na simulação nem na rede: física, derrapagem e o tempo do bot são os mesmos com e sem
chuva (teste `test_campaign_t380 :: test_rain_does_not_touch_the_simulation`). Raios e gotas usam um sorteio LOCAL de cada
jogador (`RandomNumberGenerator` próprio), nunca a semente da corrida.

## O que tem

| Parte | Onde | Como |
| --- | --- | --- |
| Chuva caindo (faixas) | `road3d/light_streaks.gd` (T-189) | densidade pelo perfil: Baixa 220, Média 300, Alta 420, Ultra 700 partículas; "Reduzir efeitos da interface" corta pela metade |
| Spray atrás dos caminhões e respingos no asfalto | `road3d/rain_fx.gd` (T-189) | já existia |
| Asfalto molhado, céu carregado, névoa baixa | `UltraLook.tune_tod` (T-189) | reflexo das luzes em tempo real só no PC Ultra (SSR); por hora do dia: dia = céu cinza, entardecer e noite = mais escuros |
| Raio | `road3d/rain_storm.gd` | a cada 8 a 25 s (noite: 30% mais frequente); 1 a 3 pulsos com no mínimo 0,36 s entre eles (nunca mais de 3 por segundo); uma luz fria do céu ilumina o cenário e um véu azulado leve (máx. 14%) na tela; nunca branco total; dentro de túnel não aparece |
| "Reduzir clarões" (Opções) | `Settings.fx_reduce_flash` | o raio vira um brilho suave único (sobe em 0,25 s, some em ~1 s), sem estrobo; menos gotas |
| Trovão | `rain_storm.gd` | depois do clarão, com atraso = distância ÷ 343 m/s (1 a 10 s); perto = `duel_thunder` mais grave, longe = `storm_thunder_far`; barramento próprio "Thunder" com reverb; a música da fase abaixa um pouco (ducking 2,5–4 dB) e volta sozinha (o raio da abertura do duelo usa outro som desde a T-409: `duel_bolt_t409`; a chuva continua com `duel_thunder`) |
| Gotas na lente (câmera de fora) | `road3d/rain_drops.gdshader` | gotas que crescem, escorrem (as grandes), deixam rastro e somem; mais fortes em alta velocidade |
| Gotas no para-brisa + limpador (câmera de dentro, tecla F) | mesmo shader | só no vidro (não no painel); o limpador passa a cada ~2,6 s (mais rápido acima de 72 km/h), ida e volta, limpa as gotas e elas voltam aos poucos; som `wiper_swish` |
| Sons | `rain_storm.gd` | chuva no teto/asfalto (`amb_rain_loop`, um pouco mais alta dentro da cabine) e pneus na água (`rain_tyre_water_loop`, pelo volume da velocidade), por baixo da música como o resto do ambiente |
| Celular | perfil Baixa/Média | menos faixas de chuva, sem reflexo em tempo real, shader de gotas barato (sem ler a tela de trás, 1 camada) |

Sons sintetizados por `python -P tools/synth_t380_rain_audio.py` (não existia som de chuva no projeto).

## FPS medido (PC do Marco, 2026-11-13)

Corrida no viaduto (km 1,7, noite), 3000 quadros, `--fps-log`, eventos com semente fixa, janela 1920x1080. **Atenção**: a suíte
de testes e outra sessão do Godot estavam rodando ao mesmo tempo no PC, então os números absolutos estão mais baixos que o normal;
o que vale é a DIFERENÇA entre seco e chuva medidos nas mesmas condições.

| Perfil | Noite seca | Noite com chuva e raios | Diferença |
| --- | --- | --- | --- |
| PC, Forward+, Ultra | 55,0 FPS | 51,0 FPS | −4 FPS (−7%) |
| Celular simulado no PC (Compatibility, qualidade Média, `--rendering-method gl_compatibility --quality=1`) | 63,1 FPS | 58,8 FPS | −4,3 FPS (−7%) |
| **Celular de verdade** | **a medir pelo Marco** | **a medir pelo Marco** | — |

A diferença inclui a chuva que já existia (faixas, spray, respingos) e a tempestade nova (gotas, raio, sons).

## Como o Marco testa

- Campanha: fases 3 (dia com chuva), 8 (noite com chuva) e 10 (entardecer com chuva).
- Sem jogar a campanha: `godot --path game res://scenes/race/race3d.tscn -- --climate=night_rain` (ou `day_rain`, `dusk_rain`);
  `--strike-at=5` força o 1º raio aos 5 s; `--reduce-flash` testa o brilho suave; `--cockpit` abre na câmera de dentro (limpador).
- Medir no celular: Opções > Gráficos > Mostrar FPS ligado, correr a fase 8 e anotar o FPS com e sem chuva (corrida rápida no
  viaduto à noite, clima "Noite" x "Noite com chuva").
- Prints desta tarefa: `docs/capturas_t380/` (`folha_raio.png` = sem raio x com raio).
