#!/usr/bin/env bash
# T-281: faróis auxiliares em TODOS os para-choques da frente (18) nas 6 cabines + Canter, antes × depois.
# "antes" e "depois" usam o shot_t231.gd com --rules (só o que a loja/servidor deixam instalar, como no jogo).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t281.sh [antes|depois|folhas|tudo] [AUX]
#   antes  = prints com o código atual em builds/capturas_t281_raw/antes (rode ANTES de mudar o código, ou num worktree)
#   depois = prints em builds/capturas_t281_raw/depois
#   folhas = docs/capturas_t281/folha_<cabine>_antes_depois.png (cada folha: 19 casos antes em cima, depois embaixo)
#            + folha_farois_<cabine>.png (os 5 faróis no para-choque grande e no de fábrica, depois, dia e noite)
#   AUX    = farol usado nas folhas de para-choque (padrão aux_round_lamps_pair)
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
AUX="${2:-aux_round_lamps_pair}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t281_raw"
OUT="$ROOT/docs/capturas_t281"
mkdir -p "$RAW/antes" "$RAW/depois" "$OUT"
CABS=("base chata" "base jac" "base curta" "base americana" "base flat_wide" "base flat_quad" "canter canter")
BUMPERS=(sem fb_basic kw_bumper fb_smooth_chrome fb_box_steps fb_box_amber fb_deck_checker fb_deck_neon fb_fan_amber
  fb_fan_chrome fb_fan_gold fb_fan_plate fb_fan_red fb_fan_stripe fb_wrap_chrome fb_wrap_lamps fb_wrap_tower fb_wrap_deck4
  fb_wrap_deck_wide)
AUXES=(aux_round_lamps_pair aux_square_pair aux_twin_round aux_led_bar aux_cannon)
FOCUS=(fb_basic fb_fan_plate fb_wrap_tower fb_wrap_deck_wide)

batch() {   # batch PASTA
  local dir="$1" f="$1/batch.txt"
  : > "$f"
  for c in "${CABS[@]}"; do
    read -r body cab <<< "$c"
    local a="--body=$body --cab=$cab --paint=#e9eef5 --rules"
    for b in "${BUMPERS[@]}"; do
      local parts="$AUX"
      [ "$b" != sem ] && parts="$b,$AUX"
      echo "$a --parts=$parts --view=fb_ref --label=${cab}_${b} --out=$dir/${cab}_${b}.png" >> "$f"
    done
    if [ "$dir" = "$RAW/depois" ]; then
      for b in "${FOCUS[@]}"; do
        for p in "${AUXES[@]}"; do
          echo "$a --parts=$b,$p --view=fb_ref --label=${b}_${p} --out=$dir/aux_${cab}_${b}_${p}_dia.png" >> "$f"
          echo "$a --parts=$b,$p --view=fb_ref --night --label=${b}_${p} --out=$dir/aux_${cab}_${b}_${p}_noite.png" >> "$f"
        done
        echo "$a --parts=$b,aux_round_lamps_pair --view=fb_front --label=${b}_frente --out=$dir/front_${cab}_${b}.png" >> "$f"
      done
    fi
  done
  echo "$f"
}

shoot() {   # shoot antes|depois
  local f
  f="$(batch "$RAW/$1")"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -E "SCRIPT ERROR|ERROR:" | grep -v gitkeep | head -5 || true
  ls "$RAW/$1"/*.png | wc -l
}

sheet() {   # sheet SAIDA COLUNAS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$out" "$cols" "$w" "$@" > /dev/null 2>&1
}

sheets() {
  for c in "${CABS[@]}"; do
    read -r _ cab <<< "$c"
    local L=()
    for b in "${BUMPERS[@]}"; do L+=("$RAW/antes/${cab}_${b}.png"); done
    L+=("$RAW/none.png")
    for b in "${BUMPERS[@]}"; do L+=("$RAW/depois/${cab}_${b}.png"); done
    sheet "$OUT/folha_${cab}_antes_depois.png" 5 320 "${L[@]}"
    L=()
    for b in "${FOCUS[@]}"; do
      for p in "${AUXES[@]}"; do L+=("$RAW/depois/aux_${cab}_${b}_${p}_dia.png"); done
      for p in "${AUXES[@]}"; do L+=("$RAW/depois/aux_${cab}_${b}_${p}_noite.png"); done
    done
    sheet "$OUT/folha_farois_${cab}.png" 5 320 "${L[@]}"
  done
  ls "$OUT"
}

case "$WHAT" in
  antes) shoot antes ;;
  depois) shoot depois ;;
  folhas) sheets ;;
  *) shoot depois; sheets ;;
esac
