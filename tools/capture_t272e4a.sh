#!/usr/bin/env bash
# T-272 etapa 4a (frente): grades por família de cabine, extensões do para-choque, faróis auxiliares, frisos frontais e
# LED do retrovisor, nas 6 cabines + Canter, de dia e de noite (shot_t231.gd, janela; um Godot por vez).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t272e4a.sh [prints|folhas|tudo] [DOCX_MEDIA]
#   DOCX_MEDIA = pasta com as imagens do docx do Marco (word/media/image*.png; extraia o docx numa pasta de rascunho, ele
#   fica fora do Git) para a folha "docx x agora" das imagens 4, 5 e 6.
# Saída: docs/capturas_t272_e4a/*.png (folhas); prints crus em builds/capturas_t272e4a_raw/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
MEDIA="${2:-}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t272e4a_raw"
OUT="$ROOT/docs/capturas_t272_e4a"
mkdir -p "$RAW" "$OUT"
CABS=("base chata" "base jac" "base curta" "base americana" "base flat_wide" "base flat_quad" "canter canter")
LIPS=(bumper_extension_lip lip_checker_step lip_neon_splitter lip_led_wing lip_gold_bar)
AUXES=(aux_round_lamps_pair aux_square_pair aux_twin_round aux_led_bar aux_cannon)
TRIMS=(front_trim_set trim_chrome_triple trim_led_band)
MIRRORS=(mirror_stay_l mirror_stay_truss mirror_stay_frame mirror_stay_box mirror_stay_chain mirror_stay_grand)

grilles_of() {   # grades da família da cabine (PartDef.fit_cabs)
  case "$1" in
    americana) echo "grille_rad_chrome kw_grille" ;;
    flat_wide|flat_quad) echo "grille_panel_louver grille_panel_neon" ;;
    *) echo "grille_bars_led grille_honey_sun grille_slats_neon grille_frame_chrome" ;;
  esac
}

# para-choque com lugar para os faróis em cada cabine (o de fábrica da plana não tem: vai o cromado liso)
aux_bumper() { case "$1" in flat_wide|flat_quad|jac|curta|canter) echo "fb_smooth_chrome," ;; *) echo "" ;; esac; }

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  for c in "${CABS[@]}"; do
    read -r body cab <<< "$c"
    local a="--body=$body --cab=$cab --paint=#e9eef5"
    for g in $(grilles_of "$cab"); do
      echo "$a --parts=$g --view=ref34 --out=$RAW/grade_${cab}_${g}_dia.png" >> "$f"
      echo "$a --parts=$g --view=ref34 --night --out=$RAW/grade_${cab}_${g}_noite.png" >> "$f"
    done
    for p in "${LIPS[@]}"; do
      echo "$a --parts=$p --view=fb_ref --out=$RAW/ext_${cab}_${p}_dia.png" >> "$f"
      echo "$a --parts=$p --view=fb_ref --night --out=$RAW/ext_${cab}_${p}_noite.png" >> "$f"
    done
    local fb; fb="$(aux_bumper "$cab")"
    for p in "${AUXES[@]}"; do
      echo "$a --parts=${fb}$p --view=fb_ref --out=$RAW/aux_${cab}_${p}_dia.png" >> "$f"
      echo "$a --parts=${fb}$p --view=fb_ref --night --out=$RAW/aux_${cab}_${p}_noite.png" >> "$f"
    done
    if [ "$cab" != "americana" ]; then
      for p in "${TRIMS[@]}"; do
        echo "$a --parts=$p --view=front_close --out=$RAW/friso_${cab}_${p}_dia.png" >> "$f"
        echo "$a --parts=$p --view=front_close --night --out=$RAW/friso_${cab}_${p}_noite.png" >> "$f"
      done
    fi
    # caminhão inteiro com uma combinação da frente nova: frente, lado e 3/4, dia e noite
    local g1; g1="$(grilles_of "$cab" | cut -d' ' -f1)"
    local full="${fb}lip_led_wing,aux_round_lamps_pair,$g1,mirror_stay_frame"
    for v in front fb_side q34; do
      echo "$a --parts=$full --ledopt=mirror_stay_frame:1 --view=$v --out=$RAW/todo_${cab}_${v}_dia.png" >> "$f"
      echo "$a --parts=$full --ledopt=mirror_stay_frame:1 --view=$v --night --out=$RAW/todo_${cab}_${v}_noite.png" >> "$f"
    done
  done
  for m in "${MIRRORS[@]}"; do
    echo "--body=base --cab=jac --paint=#e9eef5 --parts=$m --view=mirror_front --out=$RAW/led_${m}_sem_dia.png" >> "$f"
    echo "--body=base --cab=jac --paint=#e9eef5 --parts=$m --ledopt=$m:1 --view=mirror_front --out=$RAW/led_${m}_com_dia.png" >> "$f"
    echo "--body=base --cab=jac --paint=#e9eef5 --parts=$m --ledopt=$m:1 --view=mirror_front --night --out=$RAW/led_${m}_com_noite.png" >> "$f"
    echo "--body=base --cab=jac --paint=#e9eef5 --parts=$m --ledopt=$m:1 --led=$m:rosa --view=mirror_front --night --out=$RAW/led_${m}_rosa_noite.png" >> "$f"
  done
  # mesmos casos das imagens 4, 5 e 6 do docx (leve + plana larga, frente 3/4)
  local d="--body=leve --cab=flat_wide --paint=#e9eef5"
  echo "$d --parts=bumper_extension_lip --view=ref34 --out=$RAW/docx4_agora.png" >> "$f"
  echo "$d --parts=grille_panel_louver --view=ref34 --night --out=$RAW/docx5_agora.png" >> "$f"
  echo "$d --parts=fb_smooth_chrome,aux_round_lamps_pair --view=ref34 --night --out=$RAW/docx6_agora.png" >> "$f"
  echo "$f"
}

shoot() {
  local f
  f="$(batch)"
  "$GODOT" --path game --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

sheet() {   # sheet SAIDA COLUNAS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$out" "$cols" "$w" "$@" > /dev/null 2>&1
}

sheets() {
  local r="$RAW"
  for t in dia noite; do
    local L=()
    for c in "${CABS[@]}"; do read -r _ cab <<< "$c"; for g in $(grilles_of "$cab"); do L+=("$r/grade_${cab}_${g}_$t.png"); done; done
    sheet "$OUT/folha_grades_${t}.png" 4 480 "${L[@]}"
    L=(); for c in "${CABS[@]}"; do read -r _ cab <<< "$c"; for p in "${LIPS[@]}"; do L+=("$r/ext_${cab}_${p}_$t.png"); done; done
    sheet "$OUT/folha_extensoes_${t}.png" 5 400 "${L[@]}"
    L=(); for c in "${CABS[@]}"; do read -r _ cab <<< "$c"; for p in "${AUXES[@]}"; do L+=("$r/aux_${cab}_${p}_$t.png"); done; done
    sheet "$OUT/folha_farois_aux_${t}.png" 5 400 "${L[@]}"
    L=(); for c in "${CABS[@]}"; do read -r _ cab <<< "$c"; [ "$cab" = americana ] && continue; for p in "${TRIMS[@]}"; do L+=("$r/friso_${cab}_${p}_$t.png"); done; done
    sheet "$OUT/folha_frisos_${t}.png" 3 480 "${L[@]}"
    L=(); for c in "${CABS[@]}"; do read -r _ cab <<< "$c"; for v in front fb_side q34; do L+=("$r/todo_${cab}_${v}_$t.png"); done; done
    sheet "$OUT/folha_cabines_frente_lado_34_${t}.png" 3 480 "${L[@]}"
  done
  local L=(); for m in "${MIRRORS[@]}"; do L+=("$r/led_${m}_sem_dia.png" "$r/led_${m}_com_dia.png" "$r/led_${m}_com_noite.png" "$r/led_${m}_rosa_noite.png"); done
  sheet "$OUT/folha_retrovisor_led.png" 4 400 "${L[@]}"
  if [ -n "$MEDIA" ]; then
    sheet "$OUT/docx_imagens_4_5_6_antes_agora.png" 2 640 "$MEDIA/image4.png" "$r/docx4_agora.png" "$MEDIA/image5.png" "$r/docx5_agora.png" \
      "$MEDIA/image6.png" "$r/docx6_agora.png"
  fi
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  folhas) sheets ;;
  *) shoot; sheets ;;
esac
