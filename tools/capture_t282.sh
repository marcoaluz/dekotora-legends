#!/usr/bin/env bash
# T-282: segunda parte do teto (2 baús e 2 cilindros) sozinha, POR CIMA e POR BAIXO do deque, nas 6 cabines + Canter,
# de dia e de noite (shot_t231.gd), e a garagem com a ficha (miniatura, POR CIMA / POR BAIXO em prévia antes de comprar).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t282.sh [prints|garagem|folhas|tudo]
# Saída: docs/capturas_t282/*.png (folhas); prints crus em builds/capturas_t282_raw/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t282_raw"
OUT="$ROOT/docs/capturas_t282"
mkdir -p "$RAW" "$OUT"
CABS=("base chata" "base jac" "base curta" "base americana" "base flat_wide" "base flat_quad" "canter canter")
PARTS=(roofbox_chrome roofbox_led roofcyl_chrome roofcyl_twin_led)
DECK=deck_led_box

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  for c in "${CABS[@]}"; do
    read -r body cab <<< "$c"
    local a="--body=$body --cab=$cab --paint=#e9eef5 --rules"
    for p in "${PARTS[@]}"; do
      for t in dia noite; do
        local n=""; [ "$t" = noite ] && n="--night"
        echo "$a --parts=$p --view=cab34 $n --label=${cab}_${p}_sozinha --out=$RAW/${cab}_${p}_so_$t.png" >> "$f"
        echo "$a --parts=$DECK,$p --view=cab34 $n --label=${cab}_${p}_POR_CIMA --out=$RAW/${cab}_${p}_cima_$t.png" >> "$f"
        echo "$a --parts=$DECK,$p --pos=$p:under --view=cab34 $n --label=${cab}_${p}_POR_BAIXO --out=$RAW/${cab}_${p}_baixo_$t.png" >> "$f"
      done
      echo "$a --parts=$DECK,$p --view=roof_stack --label=${cab}_${p}_cima_perto --out=$RAW/${cab}_${p}_cima_perto.png" >> "$f"
      echo "$a --parts=$DECK,$p --pos=$p:under --view=roof_stack --label=${cab}_${p}_baixo_perto --out=$RAW/${cab}_${p}_baixo_perto.png" >> "$f"
    done
  done
  echo "$f"
}

shoot() {
  local f
  f="$(batch)"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

garage() {   # ficha da peça NÃO comprada em prévia (POR CIMA e POR BAIXO) e da comprada; 1600x900
  local g="--demo --cab=chata --parts=$DECK --tab=parts --slot=roof_box --shot-size=1600x900"
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $g --preview=roofbox_led --shot="$RAW/garagem_previa_cima.png" > /dev/null 2>&1 || true
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $g --preview=roofbox_led --preview-pos=under --shot="$RAW/garagem_previa_baixo.png" > /dev/null 2>&1 || true
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $g --preview=roofcyl_chrome --preview-pos=under --shot="$RAW/garagem_cilindro_baixo.png" > /dev/null 2>&1 || true
  "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --cab=flat_wide --parts=deck_pods_round --tab=parts --slot=roof_box --shot-size=1600x900 --preview=roofcyl_twin_led --shot="$RAW/garagem_plana_cilindros.png" > /dev/null 2>&1 || true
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
    for p in "${PARTS[@]}"; do
      L+=("$RAW/${cab}_${p}_so_dia.png" "$RAW/${cab}_${p}_cima_dia.png" "$RAW/${cab}_${p}_baixo_dia.png"
          "$RAW/${cab}_${p}_cima_perto.png" "$RAW/${cab}_${p}_baixo_perto.png" "$RAW/${cab}_${p}_baixo_noite.png")
    done
    sheet "$OUT/folha_${cab}.png" 6 320 "${L[@]}"
  done
  sheet "$OUT/folha_garagem.png" 2 800 "$RAW/garagem_previa_cima.png" "$RAW/garagem_previa_baixo.png" \
    "$RAW/garagem_cilindro_baixo.png" "$RAW/garagem_plana_cilindros.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  garagem) garage ;;
  folhas) sheets ;;
  *) shoot; garage; sheets ;;
esac
