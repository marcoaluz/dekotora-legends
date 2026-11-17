# Simulador da economia (T-432)

Simula jogadores comprando, consertando e correndo, dia a dia, com os dados **reais** do jogo. Não muda nada no jogo.

| Arquivo | Para que serve |
| --- | --- |
| `ler_dados.py` | lê `game/data/*.tres` (peças, fretes, cargas, etapas, rivais, motores, modelos) e as constantes do código |
| `medicao.py` | resume as corridas medidas no Godot (dano por zona, perda de carga, combo, batidas) |
| `modelo.py` | o jogador simulado: escolhe a corrida, corre, conserta, compra |
| `simulador.py` | roda os cenários `atual` e `proposta` para os 3 perfis e grava tudo em `saida/` |
| `calibrar.py` | testa mudanças na proposta sem editar o `parametros.json` |
| `graficos.py`, `planilha.py` | PNG e .xlsx **sem bibliotecas de fora** (o PC não tem numpy/matplotlib/openpyxl) |
| `parametros.json` | regras de cada cenário e o jeito de jogar de cada perfil |

## Como rodar

```
python -I docs/economia/ler_dados.py                    # confere a leitura dos dados (gera saida/dados_jogo.json)
python -I docs/economia/simulador.py                    # tudo (uns 6 minutos)
python -I docs/economia/simulador.py --rapido           # menos sementes, sem a análise de 20%
python -I docs/economia/calibrar.py '{"multiplicador_frete": 0.35}' 8
```

Medição no Godot (só se as regras de dano/colisão mudarem; ~1 min cada):

```
GODOT=/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe
$GODOT --headless --path game -s res://tools_dev/measure_economy_t432.gd -- --seeds=10 --out=<ABS>/docs/economia/saida/medicao_decorado_dificil.jsonl
$GODOT --headless --path game -s res://tools_dev/measure_economy_t432.gd -- --seeds=10 --player=1 --out=<ABS>/docs/economia/saida/medicao_decorado_normal.jsonl
```

## O que sai em `saida/`

| Arquivo | Conteúdo |
| --- | --- |
| `resumo_marcos.csv` | dias, horas jogadas e corridas até cada marco (mediana das sementes), por cenário e perfil |
| `diario_<cenario>_<perfil>.csv` | saldo, peças, Fama, Destaque, etapas e horas no fim de cada dia (mediana) |
| `corridas_<cenario>_<perfil>.csv` | corrida a corrida de um jogador (semente 1000) |
| `precos_atual_x_proposta.csv` | as 259 peças da loja, preço de hoje e proposto |
| `sensibilidade_20pct.csv` | o que muda nos dias até o caminhão completo se um parâmetro subir/descer 20% |
| `grafico_*.png` | peças, Destaque, saldo por dia; barras de dias até o caminhão completo e a coleção |
| `economia.xlsx` | tudo acima numa planilha (uma aba por tabela) |
| `medicao_*.jsonl` | as corridas medidas no Godot (uma linha por corrida) |

## Limites (ler antes de confiar nos números)

- A chance de vitória e o dano de cada perfil são **estimativas**: a medição usa um bot no lugar do jogador. O bot venceu
  75% na Costa, 25% no Viaduto e 0% na Montanha contra o chefe; um humano costuma ir melhor no chefe e pior no resto.
- O jogador simulado segue uma regra simples (encaixe vazio → mecânica → melhor peça de cada encaixe → o resto, da mais
  barata para a mais cara → modelos). Gente de verdade compra por gosto; o tempo até "a 1ª rara" é o que mais varia.
- Uma corrida dura `prazo × 0,94` (medido) + 1 a 2 min de menus; a fase da Campanha soma 0,7 min de diálogo.
- Desde a T-436, as medições trazem `hits` (batidas por tipo) e `side_scuff`; `medicao.py` usa `side_scuff` para o risco dos murais (medições antigas caem em `side_hits`). O simulador não modela prazo estourado (o jogo paga `timeout_pay` = 0).
