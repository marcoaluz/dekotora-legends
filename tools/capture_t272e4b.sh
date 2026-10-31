#!/usr/bin/env bash
# T-272 etapa 4b (teto e laterais): prints e folhas -> docs/capturas_t272_e4b/
# Uso (raiz do projeto, Git Bash, com janela): bash tools/capture_t272e4b.sh [prints|folhas|tudo] [PASTA_MEDIA_DO_DOCX]
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
MEDIA="${2:-}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t272e4b_raw"
OUT="$ROOT/docs/capturas_t272_e4b"
mkdir -p "$RAW" "$OUT"
# os 10 modelos com cabines representativas (+ as 2 HAYATE nos baús antigos, onde o deque estica)
TRUCKS=("base chata" "leve jac" "longo curta" "graneleira americana" "canter canter" "alubox flat_wide" "tarp flat_quad"
        "pinkbox jac" "tanker chata" "dump americana" "base flat_wide" "leve flat_quad")
STYLES=(dash bulb block neon)
FENDERS=(fender_extension fender_chrome_ribs fender_led_dots fender_neon_line fender_checker_led)
DECKS=(deck_cap_trio deck_led_box deck_pods_round deck_painted_wings)
LADDERS=(ladder_chrome ladder_green ladder_neon)
STACKS=(stack_neon_twin stack_j_amber stack_side_triple)
STEPS=(step_metal step_metal_led kw_steps kw_steps_led)

loadout() {   # loadout ÍNDICE -> peças do caminhão inteiro (um estilo de contorno e de para-lama por caminhão)
  local i="$1"
  local s="${STYLES[$((i % 4))]}"
  local f="${FENDERS[$((i % 5))]}"
  local l="${LADDERS[$((i % 3))]}"
  local k="${STACKS[$((i % 2))]}"
  echo "deck_cap_trio,boxlight_${s}_r,boxlight_${s}_l,boxlight_${s}_top,$l,$k,$f,kw_steps_led"
}

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  local i=0
  for t in "${TRUCKS[@]}"; do
    read -r body cab <<< "$t"
    local a="--body=$body --cab=$cab --paint=#e9eef5"
    local p; p="$(loadout $i)"
    for v in side q34 roof; do
      echo "$a --parts=$p --view=$v --out=$RAW/todo_${body}_${cab}_${v}_dia.png" >> "$f"
      echo "$a --parts=$p --view=$v --night --out=$RAW/todo_${body}_${cab}_${v}_noite.png" >> "$f"
    done
    i=$((i + 1))
  done
  # contornos: 4 modelos x 2 baús, 3/4 de trás, dia e noite
  for t in "base chata" "pinkbox jac" "longo curta"; do
    read -r body cab <<< "$t"
    for s in "${STYLES[@]}"; do
      local a="--body=$body --cab=$cab --paint=#e9eef5 --parts=boxlight_${s}_r,boxlight_${s}_l,boxlight_${s}_top"
      echo "$a --view=back34 --out=$RAW/cont_${body}_${s}_dia.png" >> "$f"
      echo "$a --view=back34 --night --out=$RAW/cont_${body}_${s}_noite.png" >> "$f"
    done
  done
  # para-lamas: 5 modelos x caminhões de 1, 2 e 3 eixos de trás (leve, Canter, médio, tanque, longo)
  for t in "leve chata" "canter canter" "base jac" "tanker flat_wide" "longo curta" "dump chata"; do
    read -r body cab <<< "$t"
    for p in "${FENDERS[@]}"; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$p --view=sk_side --out=$RAW/pl_${body}_${p}_dia.png" >> "$f"
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$p --view=sk_side --night --out=$RAW/pl_${body}_${p}_noite.png" >> "$f"
    done
    echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=fender_led_dots,skirt_neon_arch --view=sk_arch --out=$RAW/plsaia_${body}_dia.png" >> "$f"
  done
  # deque nas cabines planas HAYATE (estica até a carga) e nas outras (igual)
  for t in "base flat_wide" "alubox flat_quad" "base chata" "base jac"; do
    read -r body cab <<< "$t"
    for d in "${DECKS[@]}"; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$d --view=q34 --out=$RAW/deque_${cab}_${body}_${d}_dia.png" >> "$f"
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$d --view=side --night --out=$RAW/deque_${cab}_${body}_${d}_noite.png" >> "$f"
    done
  done
  # escadas: ao lado da porta (chata, JAC, curta, plana) e na quina da carga (americana, Canter)
  for t in "base chata" "base jac" "base curta" "base flat_wide" "base americana" "graneleira americana" "canter canter"; do
    read -r body cab <<< "$t"
    for l in "${LADDERS[@]}"; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$l --view=lad_34 --out=$RAW/esc_${body}_${cab}_${l}_dia.png" >> "$f"
    done
    echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=ladder_neon --view=lad_34 --night --out=$RAW/esc_${body}_${cab}_ladder_neon_noite.png" >> "$f"
  done
  # escapamentos (LED maior) e degraus (com e sem LED)
  for k in "${STACKS[@]}"; do
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$k --view=lad_34 --out=$RAW/escap_${k}_dia.png" >> "$f"
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$k --view=lad_34 --night --out=$RAW/escap_${k}_noite.png" >> "$f"
  done
  for s in "${STEPS[@]}"; do
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$s --view=fb_side --out=$RAW/degrau_${s}_dia.png" >> "$f"
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$s --view=fb_side --night --out=$RAW/degrau_${s}_noite.png" >> "$f"
  done
  # mesmos casos das imagens 7, 8 e 9 do docx
  echo "--body=leve --cab=flat_wide --paint=#e9eef5 --parts=deck_cap_trio --view=deck_tail --out=$RAW/docx7_agora.png" >> "$f"
  echo "--body=base --cab=flat_wide --paint=#e9eef5 --parts=fender_extension --view=fender_close --out=$RAW/docx8_agora.png" >> "$f"
  echo "--body=base --cab=flat_wide --paint=#e9eef5 --parts=boxlight_dash_r,boxlight_dash_l,boxlight_dash_top --view=back34 --night --out=$RAW/docx9_agora.png" >> "$f"
  # de perto: deque nas HAYATE (estica até o fim do teto), para-lamas por eixo (sem/com/LED de noite), degraus com LED
  for t in "base flat_wide" "leve flat_quad" "base chata"; do
    read -r body cab <<< "$t"
    for d in deck_cap_trio deck_led_box deck_pods_round; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$d --view=deck_tail --out=$RAW/tail_${body}_${cab}_${d}.png" >> "$f"
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$d --view=deck_tail --night --out=$RAW/tailn_${body}_${cab}_${d}.png" >> "$f"
    done
  done
  for t in "leve chata" "base jac" "longo curta" "canter canter" "tanker chata"; do
    read -r body cab <<< "$t"
    echo "--body=$body --cab=$cab --paint=#e9eef5 --parts= --view=fender_close --out=$RAW/fc_${body}_sem.png" >> "$f"
    for p in fender_extension fender_led_dots; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=$p --view=fender_close --out=$RAW/fc_${body}_${p}.png" >> "$f"
    done
    echo "--body=$body --cab=$cab --paint=#e9eef5 --parts=fender_led_dots --view=fender_close --night --out=$RAW/fc_${body}_led_noite.png" >> "$f"
  done
  for s in step_metal_led kw_steps_led; do
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$s --view=wheel_close --out=$RAW/st_${s}_dia.png" >> "$f"
    echo "--body=base --cab=chata --paint=#e9eef5 --parts=$s --view=wheel_close --night --out=$RAW/st_${s}.png" >> "$f"
  done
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
    for x in "${TRUCKS[@]}"; do read -r b c <<< "$x"; for v in side q34 roof; do L+=("$r/todo_${b}_${c}_${v}_$t.png"); done; done
    sheet "$OUT/folha_modelos_lado_34_cima_${t}.png" 3 480 "${L[@]}"
    L=(); for b in base pinkbox longo; do for s in "${STYLES[@]}"; do L+=("$r/cont_${b}_${s}_$t.png"); done; done
    sheet "$OUT/folha_contornos_${t}.png" 4 400 "${L[@]}"
    L=(); for b in leve canter base tanker longo dump; do for p in "${FENDERS[@]}"; do L+=("$r/pl_${b}_${p}_$t.png"); done; done
    sheet "$OUT/folha_paralamas_${t}.png" 5 400 "${L[@]}"
  done
  local L=()
  for x in "base flat_wide" "alubox flat_quad" "base chata" "base jac"; do read -r b c <<< "$x"; for d in "${DECKS[@]}"; do
    L+=("$r/deque_${c}_${b}_${d}_dia.png" "$r/deque_${c}_${b}_${d}_noite.png"); done; done
  sheet "$OUT/folha_deque.png" 4 400 "${L[@]}"
  L=(); for x in "base chata" "base jac" "base curta" "base flat_wide" "base americana" "graneleira americana" "canter canter"; do
    read -r b c <<< "$x"; for l in "${LADDERS[@]}"; do L+=("$r/esc_${b}_${c}_${l}_dia.png"); done; L+=("$r/esc_${b}_${c}_ladder_neon_noite.png"); done
  sheet "$OUT/folha_escadas.png" 4 400 "${L[@]}"
  L=(); for k in "${STACKS[@]}"; do L+=("$r/escap_${k}_dia.png" "$r/escap_${k}_noite.png"); done
  for s in "${STEPS[@]}"; do L+=("$r/degrau_${s}_dia.png" "$r/degrau_${s}_noite.png"); done
  for b in leve canter base tanker longo dump; do L+=("$r/plsaia_${b}_dia.png"); done
  sheet "$OUT/folha_escapamentos_degraus_paralama_saia.png" 4 400 "${L[@]}"
  L=(); for t in base_flat_wide leve_flat_quad; do for d in deck_cap_trio deck_led_box deck_pods_round; do L+=("$r/tail_${t}_${d}.png"); done
    for d in deck_cap_trio deck_led_box deck_pods_round; do L+=("$r/tailn_${t}_${d}.png"); done; done
  for d in deck_cap_trio deck_led_box deck_pods_round; do L+=("$r/tail_base_chata_${d}.png"); done
  sheet "$OUT/folha_deque_perto.png" 3 420 "${L[@]}"
  L=(); for b in leve base longo canter tanker; do L+=("$r/fc_${b}_sem.png" "$r/fc_${b}_fender_extension.png" "$r/fc_${b}_fender_led_dots.png" "$r/fc_${b}_led_noite.png"); done
  sheet "$OUT/folha_paralamas_perto.png" 4 400 "${L[@]}"
  sheet "$OUT/folha_degraus_led_perto.png" 2 400 "$r/st_step_metal_led.png" "$r/st_step_metal_led_dia.png" "$r/st_kw_steps_led.png" "$r/st_kw_steps_led_dia.png"
  if [ -n "$MEDIA" ]; then
    sheet "$OUT/docx_imagens_7_8_9_antes_agora.png" 2 640 "$MEDIA/image7.png" "$r/docx7_agora.png" "$MEDIA/image8.png" "$r/docx8_agora.png" \
      "$MEDIA/image9.png" "$r/docx9_agora.png"
  fi
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  folhas) sheets ;;
  *) shoot; sheets ;;
esac
