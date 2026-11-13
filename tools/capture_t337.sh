#!/usr/bin/env bash
# T-337: prints das pinturas exclusivas do Chefe 1 (Daigo Tanaka) no caminhão e na garagem (travada e destravada) + folhas.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t337.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t337/: laterais.png, traseira_teto.png, garagem_travada.png, garagem_destravada.png.
# Prints crus em blender/renders/t337/shots (fora do Git).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t337/shots"
OUT="$ROOT/docs/capturas_t337"
mkdir -p "$RAW" "$OUT"
M=mural_ryu_t337
R=rearpaint_ryu_t337
T=roofpaint_ryu_t337

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  echo "--body=base --cab=chata --parts=$M --view=side --label=mural_direita_dia --out=$RAW/lat_a.png" >> "$f"
  echo "--body=base --cab=chata --parts=$M --view=side_l --label=mural_esquerda_dia --out=$RAW/lat_b.png" >> "$f"
  echo "--body=leve --cab=jac --parts=$M --view=side_l --night --label=mural_esquerda_noite_leve --out=$RAW/lat_c.png" >> "$f"
  echo "--body=canter --cab=canter --parts=$M --view=side --night --label=mural_direita_noite_canter --out=$RAW/lat_d.png" >> "$f"
  echo "--body=carreta --cab=chata --parts=$M --view=side_l --label=mural_esquerda_carreta --out=$RAW/lat_e.png" >> "$f"
  echo "--body=dump --cab=jac --parts=$M,$R --view=side --label=mural_cacamba --out=$RAW/lat_f.png" >> "$f"
  echo "--body=base --cab=chata --parts=$R --view=back --fov=24 --label=traseira_medio_dia --out=$RAW/rt_a.png" >> "$f"
  echo "--body=alubox --cab=chata --parts=$R --view=back --fov=24 --night --label=traseira_aluminio_noite --out=$RAW/rt_b.png" >> "$f"
  echo "--body=base --cab=chata --parts=$T --view=roof --label=teto_medio --out=$RAW/rt_c.png" >> "$f"
  echo "--body=base --cab=chata --parts=$M,$R,$T --view=back34 --night --label=conjunto_noite --out=$RAW/rt_d.png" >> "$f"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

gshot() {   # gshot ARQUIVO args...
  local out="$1"
  shift
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --shot-size=1600x900 "$@" --shot="$RAW/$out" \
    2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

garage() {
  # travada: perfil sem a vitória sobre o chefe; o cartão mostra o cadeado e "Vença Daigo Tanaka"; a prévia mostra no caminhão
  gshot gar_lock_mural.png --day --preview=$M --view=side_l
  gshot gar_lock_rear.png --preview=$R --view=rear
  # destravada: perfil de teste que já venceu o Chefe 1 (--boss-won), as 3 instaladas
  gshot gar_open_mural_l.png --boss-won --parts=$M,$R,$T --day --slot=mural --view=side_l
  gshot gar_open_mural_r.png --boss-won --parts=$M,$R,$T --day --slot=mural --view=side
  gshot gar_open_rear.png --boss-won --parts=$M,$R,$T --slot=rear_paint --view=rear
  gshot gar_open_roof.png --boss-won --parts=$M,$R,$T --day --slot=roof_paint
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  sheet "laterais.png" 2 560 "$RAW"/lat_{a,b,c,d,e,f}.png
  sheet "traseira_teto.png" 2 560 "$RAW"/rt_{a,b,c,d}.png
  sheet "garagem_travada.png" 2 800 "$RAW/gar_lock_mural.png" "$RAW/gar_lock_rear.png"
  sheet "garagem_destravada.png" 2 800 "$RAW"/gar_open_{mural_l,mural_r,rear,roof}.png
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t337.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
