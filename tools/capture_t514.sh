#!/usr/bin/env bash
# T-514: prints da camera de dentro da cabine NO CELULAR (botao do volante acima da CAMERA nos controles na tela).
# Renderizador do celular (gl_compatibility), controles na tela forcados (--touch), entalhe de 22 unidades a esquerda.
# Precisa de janela (sem --headless). UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t514.sh [PASTA] [casos...]
#   caso = <tela>_<dentro|fora>_<dia|noite>[_media|_baixa][_canhoto]
#     tela: 20x9 (2400x1080) | 16x9 (960x540)
#   sem lista = o conjunto padrao (abaixo). Grava PASTA/<caso>.png e PASTA/raw/<caso>/tNN_1.png.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t514}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=("$@")
if [ ${#CASES[@]} -eq 0 ]; then
  CASES=(20x9_dentro_dia 20x9_dentro_noite 20x9_fora_dia 20x9_dentro_dia_baixa 20x9_dentro_dia_canhoto
         16x9_dentro_dia 16x9_dentro_noite 16x9_fora_dia)
fi
COMMON="--rendering-method gl_compatibility"
GAME="--no-motion-blur --no-rain --life=off --start-speed=24 --autoplay --event-seed=7 --touch --hud-scale=1.25 --safe-area=22,0,0,0 --decorated --route=kanto_1_coast --start=400 --cab=chata --body=base --noparts"
mkdir -p "$OUT/raw"
for C in "${CASES[@]}"; do
  ARGS="$GAME"
  case "$C" in 20x9_*) ARGS="$ARGS --window=2400x1080" ;; 16x9_*) ARGS="$ARGS --window=960x540" ;; *) echo "caso desconhecido: $C"; continue ;; esac
  case "$C" in *_dentro_*) ARGS="$ARGS --cockpit" ;; *_fora_*) ARGS="$ARGS --no-cockpit --race-cam=standard" ;; esac
  case "$C" in *_noite*) ARGS="$ARGS --time=night" ;; *) ARGS="$ARGS --time=day" ;; esac
  case "$C" in *_baixa*) ARGS="$ARGS --quality=0" ;; *) ARGS="$ARGS --quality=1" ;; esac
  case "$C" in *_canhoto*) ARGS="$ARGS --touch-lefty" ;; esac
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    "$GODOT" $COMMON --path game --quit-after 900 res://scenes/race/race3d.tscn -- $ARGS \
        --shots="$OUT/raw/$C" --snap-every=3 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -5
    [ -f "$OUT/raw/$C/t02_1.png" ] && break
  done
  [ -f "$OUT/raw/$C/t02_1.png" ] && cp "$OUT/raw/$C/t02_1.png" "$OUT/$C.png"
done
echo "capturas em $OUT"
