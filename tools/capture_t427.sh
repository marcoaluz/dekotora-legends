#!/usr/bin/env bash
# T-427: prints dos objetos da Meshy nas 3 rotas (mesmas poses antes/depois), camera livre sem painel.
# Precisa de janela (sem --headless). Roda UM processo Godot por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t427.sh PASTA [day night] [-- extras...]
#   "antes": acrescente `-- --no-meshy-props`. Q=1 (padrao, media = celular) ou Q=0/2. ROUTES= e POSES= filtram.
#   Grava PASTA/<hora>/<rota>_<pose>.png. Poses = onde a MeshyPropLayout pos os grupos (--meshy-log mostra os lugares).
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
GAME="${GAME:-game}"
OUT="${1:?pasta de saida}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
TIMES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do TIMES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
[ ${#TIMES[@]} -eq 0 ] && TIMES=(day night)
Q="${Q:-1}"
RM=(--rendering-method gl_compatibility)
# pose = nome@km,lateral_m,altura_m,giro_graus,inclinacao_graus (lateral + = direita; giro + = para a esquerda)
COAST="pedagio@0.112,0,4.5,0,-4;porto@0.595,-4,4.5,25,-6;placa_azul@0.955,-3,3.2,6,0;parada@1.345,-4,4,28,-5;duna@1.83,6,6,-32,-7;obra@3.17,-3,4,5,-2;obra_perto@3.38,-4,4,30,-6;placa_verde@3.19,3,4.5,-6,0;santuario@3.535,-4,3.5,30,-5;painel@4.14,-3,3.5,6,0;perto_azul@0.978,-7,2.6,28,2;perto_painel@4.17,-7,2.8,28,2;perto_obra@3.29,-7,2.6,30,0"
CITY="pedagio@0.112,0,4.5,0,-4;placa_1@1.50,-3,3.5,5,0;placa_2@3.25,-3,3.5,5,0;placa_3@4.66,-3,3.5,5,0"
MOUNT="pedagio@0.112,0,4.5,0,-4;santuario@0.335,-4,3.5,30,-5;obra_dir@1.245,6,6,-35,-6;placa_azul@1.59,-3,3.2,6,0;outdoor@1.99,-3,5,16,-2;obra@2.52,-3,4,5,-2;obra_perto@2.70,-4,4,30,-6;placa_verde@3.03,3,4.5,-6,0;santuario_2@3.315,-4,3.5,30,-5;parada_dir@3.75,6,5,-35,-6;perto_azul@1.61,-7,2.6,28,2"
pick() {
  [ -z "${POSES:-}" ] && { echo "$1"; return; }
  local out="" p
  IFS=';' read -ra ITEMS <<< "$1"
  for p in "${ITEMS[@]}"; do
    IFS=';' read -ra WANT <<< "$POSES"
    for w in "${WANT[@]}"; do case "${p%%@*}" in *"$w"*) out="$out;$p" ;; esac; done
  done
  echo "${out#;}"
}
for T in "${TIMES[@]}"; do
  for SPEC in "kanto_1_coast|$COAST" "kanto_2_viaduct|$CITY" "kanto_3_mountain|$MOUNT"; do
    ROUTE="${SPEC%%|*}"
    case " ${ROUTES:-kanto_1_coast kanto_2_viaduct kanto_3_mountain} " in *" $ROUTE "*) ;; *) continue ;; esac
    TOUR="$(pick "${SPEC#*|}")"
    [ -z "$TOUR" ] && continue
    LAST="${TOUR##*;}"; LAST="${LAST%%@*}"
    for TRY in 1 2; do
      timeout 420 "$GODOT" --path "$GAME" "${RM[@]}" --resolution 1280x720 res://scenes/race/race3d.tscn -- --route="$ROUTE" \
          --quality="$Q" --no-motion-blur --no-intro --no-rain --life=off --event-seed=7 --time="$T" --freecam \
          --freecam-tour="$OUT/$T" --tour="$TOUR" --tour-clean --meshy-log --meshy-check "$@" 2>&1 \
          | grep -E "^TOUR|SCRIPT ERROR|Parse Error|^MESHY_T427 grupos|^MESHY_CHECK" | sed "s/^TOUR/TOUR $T/" | cut -c1-400
      [ -f "$OUT/$T/${ROUTE}_${LAST}.png" ] && break
    done
  done
done
echo "capturas em $OUT"
