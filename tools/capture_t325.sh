#!/usr/bin/env bash
# T-325: prints da camera de dentro da cabine (1a pessoa). PC 1920x1080 e celular 2400x1080 (20:9, qualidade media
# no renderizador do celular). Precisa de janela (sem --headless). UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t325.sh [PASTA] [casos...] [-- extras...]
#   caso = <pc|cel>_<cabine>_<interior>_<dia|noite>[_esq|_dir|_curva|_fora|_abertura]
#     _abertura = abertura cheia do duelo com a camera de dentro ligada (grava _1 abertura, _2 contagem, _3 correndo)
#     cabine: chata jac curta americana flat_wide canter
#     interior: fab (de fabrica, sem pecas) | capitone | cortina | lustre
#   sem lista = o conjunto padrao (abaixo). Grava PASTA/<caso>.png e PASTA/raw/<caso>/tNN_1.png.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t325}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do CASES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
if [ ${#CASES[@]} -eq 0 ]; then
  CASES=(pc_chata_fab_dia pc_chata_cortina_noite pc_jac_capitone_dia pc_americana_lustre_noite pc_flat_wide_fab_noite
         pc_curta_lustre_dia pc_chata_cortina_dia_dir pc_chata_capitone_noite_esq pc_chata_fab_dia_curva pc_chata_fab_dia_fora
         pc_chata_fab_noite_fora pc_chata_cortina_noite_abertura
         cel_chata_cortina_dia cel_chata_lustre_noite cel_flat_wide_capitone_dia cel_canter_fab_dia)
fi
PC="--window=1920x1080 --no-touch --quality=2"
CEL="--rendering-method gl_compatibility --window=2400x1080 --touch --hud-scale=1.25 --safe-area=22,0,0,0 --quality=1"
COMMON="--no-motion-blur --no-rain --life=off --start-speed=24 --autoplay --event-seed=7 --mirror=on --cockpit --decorated"
mkdir -p "$OUT/raw"
for C in "${CASES[@]}"; do
  IFS=_ read -r DEV A B C2 D E <<< "$C"
  # cabine pode ter "_" (flat_wide): junta de volta
  if [ "$A" = "flat" ]; then CAB="flat_$B"; INT="$C2"; TOD="$D"; EXTRA="$E"; else CAB="$A"; INT="$B"; TOD="$C2"; EXTRA="$D"; fi
  case "$DEV" in pc) PRE=""; ARGS="$PC" ;; cel) PRE="--rendering-method gl_compatibility"; ARGS="--window=2400x1080 --touch --hud-scale=1.25 --safe-area=22,0,0,0 --quality=1" ;;
    *) echo "caso desconhecido: $C"; continue ;; esac
  BODY="--body=base"
  [ "$CAB" = "canter" ] && BODY="--body=canter"
  ARGS="$ARGS --cab=$CAB $BODY"
  case "$INT" in fab) ARGS="$ARGS --noparts" ;; capitone) ARGS="$ARGS --parts=interior_tufted" ;;
    cortina) ARGS="$ARGS --parts=interior_curtain" ;; lustre) ARGS="$ARGS --parts=interior_chandelier" ;;
    *) echo "caso desconhecido: $C"; continue ;; esac
  case "$TOD" in dia) ARGS="$ARGS --time=day" ;; noite) ARGS="$ARGS --time=night" ;; *) echo "caso desconhecido: $C"; continue ;; esac
  ROUTE="--route=kanto_1_coast --start=400"
  case "$EXTRA" in "") ;; esq) ARGS="$ARGS --look=left" ;; dir) ARGS="$ARGS --look=right" ;;
    curva) ROUTE="--route=kanto_3_mountain --start=900" ;; fora) ARGS="$ARGS --race-cam=standard" ;;
    abertura) ROUTE="--route=kanto_1_coast --intro=full" ;;
    *) echo "caso desconhecido: $C"; continue ;; esac
  COCK="--cockpit"
  [ "$EXTRA" = "fora" ] && COCK="--no-cockpit"
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    QUIT=900
    [ "$EXTRA" = "abertura" ] && QUIT=1500
    "$GODOT" $PRE --path game --quit-after $QUIT res://scenes/race/race3d.tscn -- ${COMMON/--cockpit/$COCK} $ROUTE $ARGS \
        --shots="$OUT/raw/$C" --snap-every=3 "$@" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -5
    [ -f "$OUT/raw/$C/t02_1.png" ] && break
  done
  if [ "$EXTRA" = "abertura" ]; then
    for P in "1 t01" "2 t03" "3 t05"; do read -r N F <<< "$P"; [ -f "$OUT/raw/$C/${F}_1.png" ] && cp "$OUT/raw/$C/${F}_1.png" "$OUT/${C}_$N.png"; done
  else
    [ -f "$OUT/raw/$C/t02_1.png" ] && cp "$OUT/raw/$C/t02_1.png" "$OUT/$C.png"
  fi
done
echo "capturas em $OUT"
