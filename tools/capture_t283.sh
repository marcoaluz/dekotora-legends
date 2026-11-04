#!/usr/bin/env bash
# T-283 (T-272 etapa 8): cargas abertas nas 6 cabines, antes x depois. Caçamba aberta/tapada, murais e pintura da
# traseira na caçamba, contorno de LED; graneleira e Lona verde com tampas de imagem/cor independentes (mural de fábrica
# da graneleira = padrão), LED. Mais a garagem (ficha da tampa e da lona da caçamba).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t283.sh [antes|depois|garagem|folhas|tudo]
#   antes = prints sem peças (o caminhão como estava: as peças novas não existiam e as de pintura/LED não cabiam)
# Saída: docs/capturas_t283/*.png; prints crus em builds/capturas_t283_raw/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t283_raw"
OUT="$ROOT/docs/capturas_t283"
mkdir -p "$RAW" "$OUT"
CABS=(chata jac curta americana flat_wide flat_quad)
LED="boxlight_dash_r,boxlight_dash_l,boxlight_neon_rear"
GATES="gate_paint_r,gate_paint_l,gate_paint_rear"
MIX="--img=gate_paint_r:mural_ryu_kumo --img=gate_paint_l:color --color=gate_paint_l:preto_rosa --img=gate_paint_rear:rearpaint_hoo"

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  for cab in "${CABS[@]}"; do
    local a="--cab=$cab --paint=#e9eef5"
    for v in side back34; do
      echo "--body=dump $a --view=$v --label=cacamba_${cab}_aberta --out=$RAW/dump_${cab}_aberta_$v.png" >> "$f"
      echo "--body=dump $a --parts=dump_tarp_roll --view=$v --label=cacamba_${cab}_tapada --out=$RAW/dump_${cab}_tapada_$v.png" >> "$f"
      echo "--body=dump $a --parts=mural_ryu_kumo,rearpaint_hoo --view=$v --label=cacamba_${cab}_pintura --out=$RAW/dump_${cab}_pintura_$v.png" >> "$f"
      echo "--body=dump $a --parts=mural_ryu_kumo,rearpaint_hoo,dump_tarp_roll,$LED --view=$v --night --label=cacamba_${cab}_LED_noite --out=$RAW/dump_${cab}_led_$v.png" >> "$f"
      for b in graneleira tarp; do
        echo "--body=$b $a --view=$v --label=${b}_${cab}_antes --out=$RAW/${b}_${cab}_antes_$v.png" >> "$f"
        echo "--body=$b $a --parts=$GATES --view=$v --label=${b}_${cab}_fabrica --out=$RAW/${b}_${cab}_fabrica_$v.png" >> "$f"
        echo "--body=$b $a --parts=$GATES $MIX --view=$v --label=${b}_${cab}_tampas --out=$RAW/${b}_${cab}_tampas_$v.png" >> "$f"
        echo "--body=$b $a --parts=$GATES,$LED $MIX --view=$v --night --label=${b}_${cab}_LED_noite --out=$RAW/${b}_${cab}_led_$v.png" >> "$f"
      done
    done
    echo "--body=graneleira $a --parts=$GATES $MIX --view=side_l --label=graneleira_${cab}_lado_esq --out=$RAW/graneleira_${cab}_tampas_side_l.png" >> "$f"
  done
  echo "$f"
}

shoot() {
  local f
  f="$(batch)"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

garage() {
  local s="--shot-size=1600x900"
  "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --body=graneleira --parts=gate_paint_r,mural_ryu_kumo,wall_praia_amigas --tab=parts --slot=gate_r --preview=gate_paint_r $s --shot="$RAW/garagem_tampa.png" > /dev/null 2>&1 || true
  "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --body=dump --tab=parts --slot=dump_cover --preview=dump_tarp_roll $s --shot="$RAW/garagem_cacamba.png" > /dev/null 2>&1 || true
}

sheet() {
  local out="$1" cols="$2" w="$3"
  shift 3
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$out" "$cols" "$w" "$@" > /dev/null 2>&1
}

sheets() {
  local L=()
  for cab in "${CABS[@]}"; do
    L=()
    for v in side back34; do
      L+=("$RAW/dump_${cab}_aberta_$v.png" "$RAW/dump_${cab}_tapada_$v.png" "$RAW/dump_${cab}_pintura_$v.png" "$RAW/dump_${cab}_led_$v.png")
      for b in graneleira tarp; do
        L+=("$RAW/${b}_${cab}_antes_$v.png" "$RAW/${b}_${cab}_fabrica_$v.png" "$RAW/${b}_${cab}_tampas_$v.png" "$RAW/${b}_${cab}_led_$v.png")
      done
    done
    sheet "$OUT/folha_${cab}.png" 4 320 "${L[@]}"
  done
  L=()
  for cab in "${CABS[@]}"; do L+=("$RAW/graneleira_${cab}_tampas_side_l.png"); done
  sheet "$OUT/folha_graneleira_lado_esquerdo.png" 3 400 "${L[@]}"
  sheet "$OUT/folha_garagem.png" 2 800 "$RAW/garagem_tampa.png" "$RAW/garagem_cacamba.png"
  ls "$OUT"
}

case "$WHAT" in
  antes|depois|prints) shoot ;;
  garagem) garage ;;
  folhas) sheets ;;
  *) shoot; garage; sheets ;;
esac
