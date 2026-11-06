#!/usr/bin/env bash
# T-321: prints do HUD da corrida com o combo de estilo (x5 e x10, com o brilho do marco), PC 1920x1080 e celular
# 2400x1080. Precisa de janela (sem --headless); UM processo por vez (memoria do PC). O combo fica parado na tela
# por --combo-demo=N (so apresentacao; a corrida anda normal).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t321.sh [PASTA] [casos...] [-- extras...]
#   casos: pc_x5 pc_x10 cel_x5 cel_x10 pc_x10_en cel_x5_noite (sem lista = todos). PASTA padrao: docs/capturas_t321
# Grava PASTA/<caso>.png (quadro de 6 s depois do --start) e PASTA/raw/<caso>/tNN_1.png.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t321}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do CASES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
[ ${#CASES[@]} -eq 0 ] && CASES=(pc_x5 pc_x10 cel_x5 cel_x10 pc_x10_en cel_x5_noite)
PC="--window=1920x1080 --no-touch"
CEL="--window=2400x1080 --touch --hud-scale=1.25 --safe-area=22,0,0,0"
COMMON="--quality=1 --no-motion-blur --no-rain --life=off --start-speed=26 --autoplay --event-seed=7 --race-cam=standard --mirror=on --route=kanto_1_coast --start=400"
mkdir -p "$OUT/raw"
for C in "${CASES[@]}"; do
  case "$C" in
    pc_x5)        ARGS="$PC --time=day --combo-demo=5" ;;
    pc_x10)       ARGS="$PC --time=night --combo-demo=10" ;;
    cel_x5)       ARGS="$CEL --time=day --combo-demo=5" ;;
    cel_x10)      ARGS="$CEL --time=night --combo-demo=10" ;;
    pc_x10_en)    ARGS="$PC --time=day --combo-demo=10 --lang=en" ;;
    cel_x5_noite) ARGS="$CEL --time=night --combo-demo=5 --event=accident:3@760" ;;
    *) echo "caso desconhecido: $C"; continue ;;
  esac
  rm -rf "$OUT/raw/$C"
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    "$GODOT" --path game --quit-after 1400 res://scenes/race/race3d.tscn -- $COMMON $ARGS \
        --shots="$OUT/raw/$C" --snap-every=3 "$@" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -3
    [ -f "$OUT/raw/$C/t02_1.png" ] && break
  done
  [ -f "$OUT/raw/$C/t02_1.png" ] && cp "$OUT/raw/$C/t02_1.png" "$OUT/$C.png"
done
echo "capturas em $OUT"
