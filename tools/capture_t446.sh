#!/usr/bin/env bash
# T-446: prints e custo do portico de CHEGADA (ArrivalCity._gantry / FinishGantry) nas 3 rotas.
# Precisa de janela (sem --headless). UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): source tools/env.sh; bash tools/capture_t446.sh PASTA [pc|cel] [day night] [-- extras...]
#   pc  = 1280x720, renderizador padrao do projeto, qualidade Q (padrao 1 = media)
#   cel = 1560x720 (proporcao de celular), gl_compatibility, qualidade Q
#   ROUTES="kanto_3_mountain" = so essas rotas
# Grava PASTA/<pc|cel>_<hora>/<rota>_<pose>.png e imprime "TOUR hora rota pose km draw tri fps".
# Poses relativas a linha de chegada L (fim da pista da simulacao): aprox (como a camera de tras), perto (passando
# por baixo), lado (corte lateral da chegada, 15 m ao lado) alto (3/4 de cima) e tras (olhando para tras, como a camera do resultado).
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:?pasta de saida}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
DEV="${2:-pc}"
shift 2 || true
TIMES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do TIMES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
[ ${#TIMES[@]} -eq 0 ] && TIMES=(day night)
Q="${Q:-1}"
if [ "$DEV" = cel ]; then RES=1560x720; FLAGS=(--rendering-method gl_compatibility); else RES=1280x720; FLAGS=(); fi
poses() {   # $1 = L em metros
  awk -v L="$1" 'BEGIN { k = L / 1000.0;
    printf "aprox@%.3f,0,3.6,0,1;", k - 0.085;
    printf "perto@%.3f,0,2.6,0,8;", k - 0.026;
    printf "lado@%.3f,15,5.6,82,-9;", k + 0.003;
    printf "alto@%.3f,-10,10,-28,-12;", k - 0.032;
    printf "tras@%.3f,3,3.2,180,7", k + 0.045 }'
}
for T in "${TIMES[@]}"; do
  for SPEC in "kanto_1_coast|6250" "kanto_2_viaduct|7150" "kanto_3_mountain|4400"; do
    ROUTE="${SPEC%%|*}"
    [ -n "${ROUTES:-}" ] && [[ " $ROUTES " != *" $ROUTE "* ]] && continue
    TOUR="$(poses "${SPEC#*|}")"
    for TRY in 1 2; do
      "$GODOT" --path game "${FLAGS[@]}" --resolution "$RES" res://scenes/race/race3d.tscn -- --route="$ROUTE" --quality="$Q" \
          --no-motion-blur --no-intro --no-rain --life=off --event-seed=7 --time="$T" --freecam --tour-clean \
          --freecam-tour="$OUT/${DEV}_$T" --tour="$TOUR" "$@" 2>&1 \
          | grep -E "^TOUR|SCRIPT ERROR|Parse Error|^ERROR" | sed "s/^TOUR/TOUR $T/"
      [ -f "$OUT/${DEV}_$T/${ROUTE}_tras.png" ] && break
    done
  done
done
echo "capturas em $OUT"
