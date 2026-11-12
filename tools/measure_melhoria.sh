#!/usr/bin/env bash
# T-362 (rodada de melhoria): numeros de base e de comparacao da CORRIDA, sempre com as mesmas opcoes
# (nao dependem do settings.cfg do PC): PC Ultra (Forward+, qualidade 3, vida ligada, 1920x1080) e
# CELULAR EMULADO (Compatibility, qualidade 1, vida desligada, toque, 1200x540 = layout de 2400x1080).
# O caminhao anda sozinho desde a largada (sem abertura), eventos com semente fixa, sem vsync.
# Para cada caso sai UMA linha: FPS medio, 1% pior, pior quadro, quadros > 33 ms / > 50 ms, chamadas de desenho,
# triangulos, memoria (RAM estatica, video, texturas) e o tempo ate fechar 2 quadros (carregamento).
# Precisa de janela. UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): bash tools/measure_melhoria.sh SAIDA.md [QUADROS=2400] [casos...]
#   casos: pc cel (padrao: os dois)   ROUTES="kanto_1_coast:night ..." troca as rotas/horas
#   MEASURE_EXTRA="--flag ..." acrescenta flags da corrida (comparar com/sem um efeito)
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:?arquivo de saida .md}"
FRAMES="${2:-2400}"
shift 2 2>/dev/null || shift $#
CASES="${*:-pc cel}"
ROUTES="${ROUTES:-kanto_1_coast:night kanto_1_coast:day kanto_2_viaduct:night kanto_3_mountain:night kanto_3_mountain:day}"
COMMON="--fps-log --perf --autoplay --event-seed=7 --no-intro --no-rain --no-motion-blur --race-cam=standard --no-cockpit --mirror=on"
{
  echo "| Caso | Rota | Hora | Carrega (s) | FPS médio | 1% pior | Pior quadro (ms) | >33 ms | >50 ms | Desenhos | Triângulos | RAM (MB) | Vídeo (MB) | Texturas (MB) |"
  echo "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"
} > "$OUT"
for C in $CASES; do
  if [ "$C" = cel ]; then
    FLAGS=(--rendering-method gl_compatibility --resolution 1200x540); EX="--quality=1 --life=off --touch"
  else
    FLAGS=(--resolution 1920x1080); EX="--quality=3 --life=on --no-touch"
  fi
  for RT in $ROUTES; do
    R="${RT%%:*}"; T="${RT##*:}"
    T0=$(date +%s.%N)
    # shellcheck disable=SC2086
    timeout 300 "$GODOT" --path game "${FLAGS[@]}" --disable-vsync --quit-after 2 res://scenes/race/race3d.tscn -- \
        $COMMON $EX --no-perf --route="$R" --time="$T" $MEASURE_EXTRA >/dev/null 2>&1
    T1=$(date +%s.%N)
    LOAD=$(awk "BEGIN{printf \"%.1f\", $T1-$T0}")
    LOG="$(mktemp)"
    # shellcheck disable=SC2086
    timeout 600 "$GODOT" --path game "${FLAGS[@]}" --disable-vsync --quit-after "$FRAMES" res://scenes/race/race3d.tscn -- \
        $COMMON $EX --route="$R" --time="$T" $MEASURE_EXTRA > "$LOG" 2>&1
    P() { grep -m1 "PERF_T289 $1" "$LOG"; }
    FPS=$(P "FPS medio:" | sed -E 's/.*FPS medio: ([0-9.]+).*1% pior: ([0-9.]+).*/\1 | \2/')
    WORST=$(P "Tempo de quadro" | sed -E 's/.*pior ([0-9.]+).*/\1/')
    J33=$(P "Engasgos:" | sed -E 's/.*Engasgos: ([0-9]+) quadros.*/\1/')
    J50=$(P "Engasgos:" | sed -E 's/.*33 ms, ([0-9]+) acima.*/\1/')
    RAM=$(P "Memoria:" | sed -E 's/.*RAM media [0-9.]+ MB \(pico ([0-9.]+)\).*/\1/')
    VID=$(P "Memoria:" | sed -E 's/.*video [0-9.]+ MB \(pico ([0-9.]+)\).*/\1/')
    TEX=$(P "Memoria:" | sed -E 's/.*texturas ([0-9.]+) MB.*/\1/')
    DRAW=$(P "Desenho:" | sed -E 's/.*Desenho: ([0-9.]+) chamadas por quadro \(pico ([0-9]+)\).*/\1 (pico \2)/')
    TRI=$(P "Desenho:" | sed -E 's/.*\), ([0-9.]+) mil triangulos.*/\1 mil/')
    echo "| $C | $R | $T | $LOAD | $FPS | $WORST | $J33 | $J50 | $DRAW | $TRI | $RAM | $VID | $TEX |" | tee -a "$OUT"
    grep -E "SCRIPT ERROR|Parse Error|^ERROR|^WARNING|PICO" "$LOG" | sort | uniq -c | sort -rn | head -8 | sed 's/^/    /'
    [ -n "$KEEP_LOG" ] && cp "$LOG" "$KEEP_LOG"
    rm -f "$LOG"
  done
done
echo "tabela em $OUT"
