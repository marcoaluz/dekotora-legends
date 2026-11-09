#!/usr/bin/env bash
# T-348: prints do interior da cabine (camera de dentro). PC 1600x900 (qualidade media, Forward+) e celular 1200x540
# (= 2400x1080 pela metade; renderizador do celular, qualidade media). Precisa de janela (sem --headless). UM processo
# por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t348.sh [PASTA] [casos...] [-- extras...]
#   caso = <pc|cel|baixa>_<cabine>_<interior>_<dia|noite>[_esq|_dir|_curva|_baixo]
#     cabine: chata jac curta americana flat_wide flat_quad canter
#     interior: fab (de fabrica, sobrio) | capitone | cortina | lustre
#     baixa = celular na qualidade Baixa (--quality=0)
#     _baixo = olhar mais para baixo (painel, console e maos inteiros; --cockpit-pitch=-12)
#   sem lista = o conjunto padrao (abaixo). Grava PASTA/<caso>.png e PASTA/raw/<caso>/tNN_1.png.
# Antes x depois: rode no codigo antigo com PASTA=docs/capturas_t348/antes e no novo com docs/capturas_t348/depois.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t348/depois}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do CASES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
if [ ${#CASES[@]} -eq 0 ]; then
  CASES=(pc_chata_fab_dia pc_chata_fab_noite pc_americana_fab_dia pc_americana_fab_noite pc_flat_wide_fab_dia
         pc_flat_wide_fab_noite pc_canter_fab_dia pc_jac_fab_dia pc_curta_fab_noite pc_flat_quad_fab_dia
         pc_chata_capitone_noite pc_chata_cortina_dia pc_jac_lustre_noite pc_chata_fab_dia_esq pc_chata_fab_dia_dir
         cel_chata_fab_dia cel_chata_fab_noite cel_americana_fab_dia cel_flat_wide_fab_noite cel_canter_capitone_dia
         baixa_chata_fab_dia)
fi
COMMON="--no-motion-blur --no-rain --life=off --start-speed=24 --autoplay --event-seed=7 --mirror=on --decorated --no-perf"
mkdir -p "$OUT/raw"
for C in "${CASES[@]}"; do
  IFS=_ read -r DEV A B C2 D E <<< "$C"
  if [ "$A" = "flat" ]; then CAB="flat_$B"; INT="$C2"; TOD="$D"; EXTRA="$E"; else CAB="$A"; INT="$B"; TOD="$C2"; EXTRA="$D"; fi
  case "$DEV" in
    pc) PRE=""; ARGS="--window=1600x900 --no-touch --quality=2" ;;
    cel) PRE="--rendering-method gl_compatibility"; ARGS="--window=1200x540 --touch --hud-scale=1.25 --safe-area=11,0,0,0 --quality=1" ;;
    baixa) PRE="--rendering-method gl_compatibility"; ARGS="--window=1200x540 --touch --hud-scale=1.25 --safe-area=11,0,0,0 --quality=0" ;;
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
    curva) ROUTE="--route=kanto_3_mountain --start=900" ;; baixo) ARGS="$ARGS --cockpit-pitch=-12" ;;
    *) echo "caso desconhecido: $C"; continue ;; esac
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    "$GODOT" $PRE --path game --quit-after 900 res://scenes/race/race3d.tscn -- $COMMON --cockpit $ROUTE $ARGS \
        --shots="$OUT/raw/$C" --snap-every=3 "$@" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR|COCKPIT_T348" | head -8
    [ -f "$OUT/raw/$C/t02_1.png" ] && break
  done
  [ -f "$OUT/raw/$C/t02_1.png" ] && cp "$OUT/raw/$C/t02_1.png" "$OUT/$C.png"
done
echo "capturas em $OUT"
