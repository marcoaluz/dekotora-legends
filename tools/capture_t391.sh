#!/usr/bin/env bash
# T-391: prints das pecas de interior (banco, volante, painel digital / analogico+tela, console, radio PX).
#   garagem "ver por dentro" (dia e noite) e corrida na camera de dentro (opcao, tecla F).
# Precisa de janela (sem --headless). UM processo por vez (memoria do PC). Perfil de demonstracao (--demo /
# --interior-parts nunca gravam no perfil do Marco).
# Uso (raiz do projeto, Git Bash): source tools/env.sh && bash tools/capture_t391.sh [PASTA] [casos...]
#   caso garagem: gar_<cabine>_<digital|hibrido>_<dia|noite>[_ui|_esq|_baixo]  (_ui = com a interface; _esq = olhando
#                 para o console e o radio do passageiro; _baixo = olhando para baixo, banco e console)
#   caso corrida: run_<pc|cel|baixa>_<cabine>_<digital|hibrido|fab>_<dia|noite>[_esq|_baixo]
#   cabine: chata jac curta americana flat_wide flat_quad canter
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas/novos/interior}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=("$@")
if [ ${#CASES[@]} -eq 0 ]; then
  CASES=(gar_chata_digital_dia gar_chata_digital_noite gar_chata_hibrido_dia_ui gar_flat_quad_hibrido_noite
         gar_americana_digital_dia gar_canter_hibrido_dia gar_chata_digital_dia_esq gar_jac_hibrido_noite_baixo
         run_pc_chata_digital_dia run_pc_chata_hibrido_noite run_pc_flat_wide_digital_noite run_pc_americana_hibrido_dia
         run_pc_chata_digital_dia_baixo run_pc_chata_digital_dia_esq run_pc_chata_fab_dia_baixo
         run_cel_jac_hibrido_dia run_baixa_canter_digital_noite)
fi
mkdir -p "$OUT" blender/renders/t391/raw
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
RAW="$(cd blender/renders/t391/raw && pwd -W 2>/dev/null || pwd)"   # quadros brutos da corrida (fora do Git)
cab_parse() {   # "flat_wide_x_y" -> CAB REST
  if [[ "$1" == flat_* ]]; then CAB="flat_$(cut -d_ -f2 <<< "$1")"; REST="$(cut -d_ -f3- <<< "$1")"
  else CAB="$(cut -d_ -f1 <<< "$1")"; REST="$(cut -d_ -f2- <<< "$1")"; fi
}
for C in "${CASES[@]}"; do
  case "$C" in
    gar_*)
      cab_parse "${C#gar_}"
      IFS=_ read -r KIND TOD UI <<< "$REST"
      LOOK=""
      case "$UI" in esq) LOOK="--inside-look=72,68"; UI="" ;; baixo) LOOK="--inside-look=45,-28"; UI="" ;; esac
      PARTS="all"; [ "$KIND" = "hibrido" ] && PARTS="hybrid"
      ARGS="--demo --noparts --cab=$CAB --interior-parts=$PARTS --view=inside --shot-size=1600x900"
      [ "$CAB" = "canter" ] && ARGS="$ARGS --body=canter"
      [ "$TOD" = "dia" ] && ARGS="$ARGS --day"
      [ "$UI" = "ui" ] || ARGS="$ARGS --hideui"
      ARGS="$ARGS $LOOK"
      # shellcheck disable=SC2086
      timeout 150 "$GODOT" --path game --resolution 1600x900 --position 0,0 res://scenes/garage/garage.tscn -- \
          $ARGS --shot="$ABS/$C.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error|^ERROR" | head -5
      ;;
    run_*)
      R="${C#run_}"
      DEV="${R%%_*}"
      cab_parse "${R#*_}"
      IFS=_ read -r KIND TOD EXTRA <<< "$REST"
      case "$DEV" in
        pc) PRE=""; ARGS="--window=1600x900 --no-touch --quality=2" ;;
        cel) PRE="--rendering-method gl_compatibility"; ARGS="--window=1200x540 --touch --hud-scale=1.25 --safe-area=11,0,0,0 --quality=1" ;;
        baixa) PRE="--rendering-method gl_compatibility"; ARGS="--window=1200x540 --touch --hud-scale=1.25 --safe-area=11,0,0,0 --quality=0" ;;
        *) echo "caso desconhecido: $C"; continue ;; esac
      BODY="--body=base"; [ "$CAB" = "canter" ] && BODY="--body=canter"
      ARGS="$ARGS --cab=$CAB $BODY --noparts"
      case "$KIND" in digital) ARGS="$ARGS --interior-parts=all" ;; hibrido) ARGS="$ARGS --interior-parts=hybrid" ;; fab) ;; *) echo "caso desconhecido: $C"; continue ;; esac
      case "$TOD" in dia) ARGS="$ARGS --time=day" ;; noite) ARGS="$ARGS --time=night" ;; esac
      case "$EXTRA" in "") ;; esq) ARGS="$ARGS --look=left" ;; baixo) ARGS="$ARGS --cockpit-pitch=-12" ;; esac
      COMMON="--no-motion-blur --no-rain --life=off --start-speed=24 --autoplay --event-seed=7 --mirror=on --decorated --no-perf"
      for TRY in 1 2; do
        # shellcheck disable=SC2086
        "$GODOT" $PRE --path game --quit-after 900 res://scenes/race/race3d.tscn -- $COMMON --cockpit \
            --route=kanto_1_coast --start=400 $ARGS --shots="$RAW/$C" --snap-every=3 2>&1 \
            | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -5
        [ -f "blender/renders/t391/raw/$C/t02_1.png" ] && break
      done
      [ -f "blender/renders/t391/raw/$C/t02_1.png" ] && cp "blender/renders/t391/raw/$C/t02_1.png" "$OUT/$C.png"
      ;;
    *) echo "caso desconhecido: $C" ;;
  esac
done
echo "capturas em $OUT"
