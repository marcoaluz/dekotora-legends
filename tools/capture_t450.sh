#!/usr/bin/env bash
# T-450: Segunda parte do teto POR CIMA / POR BAIXO (garagem) e as 7 pecas novas. Perfil de demonstracao, nunca o real.
# Uso (Git Bash, raiz do projeto): bash tools/capture_t450.sh [PASTA]
# Saida: PASTA (padrao docs/capturas_t450)/garagem_<caso>.png e pecas_<vista>.png (folhas)
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
OUT="${1:-docs/capturas_t450}"
mkdir -p "$OUT" builds/capturas_t450_raw
OUT="$(cd "$OUT" && pwd -W)"
RAW="$(cd builds/capturas_t450_raw && pwd -W)"
BASE="--demo --body=longo --cab=jac --tab=parts --slot=roof_box --shot-size=1600x900"
NEW="roofcyl_triple_chrome roofcyl_stand_row roofcyl_pods_quad roofcyl_horns roofbox_bulb_bar roofbox_rack_lamps roofbox_kanji_sign"

shot() {   # shot NOME args...
  local name="$1"
  shift
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $BASE "$@" --shot="$OUT/garagem_${name}.png" > /dev/null 2>&1 || true
  [ -f "$OUT/garagem_${name}.png" ] && echo "ok  garagem_${name}.png" || echo "FALTOU garagem_${name}.png"
}

# o caso do Marco: Deque com sobrancelhas neon + Bau de teto com LED
shot sobrancelha_por_cima --parts=deck_eyebrow,roofbox_led --preview=roofbox_led
shot sobrancelha_por_baixo --parts=deck_eyebrow,roofbox_led --preview=roofbox_led --preview-pos=under
# sem deque: a ficha diz para instalar um
shot sem_deque --noparts --preview=roofcyl_horns --preview-pos=top
# lista com as pecas novas
shot lista_pecas_novas --parts=deck_led_box --preview=roofcyl_pods_quad --left-scroll=end

# folhas das pecas novas em cima e embaixo do deque (fora da garagem)
B="$RAW/batch_pecas.txt"
: > "$B"
for id in $NEW; do
  echo "--body=longo --cab=chata --parts=deck_led_box,$id --view=andon_q34 --label=${id}_por_cima --out=$RAW/${id}_top.png" >> "$B"
  echo "--body=longo --cab=chata --parts=deck_led_box,$id --pos=$id:under --view=andon_q34 --label=${id}_por_baixo --out=$RAW/${id}_under.png" >> "$B"
  echo "--body=longo --cab=chata --parts=deck_pods_round,$id --view=andon_q34 --night --label=${id}_noite --out=$RAW/${id}_night.png" >> "$B"
done
"$GODOT" --path game --resolution 960x600 -s res://tools_dev/shot_t231.gd -- --batch="$B" > /dev/null 2>&1 || true
for v in top under night; do
  files=()
  for id in $NEW; do files+=("$RAW/${id}_${v}.png"); done
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/pecas_${v}.png" "${files[@]}" 2>&1 | grep -E "^OK" || echo "FALTOU pecas_${v}.png"
done
