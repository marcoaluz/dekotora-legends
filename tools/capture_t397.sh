#!/usr/bin/env bash
# T-397: prints das 3 pinturas da Reika Nakamura (gatos nas laterais, ursinho na traseira e no teto) num caminhão de
# teste: no caminhão sozinho (dia e noite) e na garagem (DECORAÇÃO > PEÇAS, filtro Wallpapers) + folhas.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t397.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t397/: caminhao_dia/noite.png, garagem_dia/noite.png (destravadas), garagem_travada.png. Prints crus em blender/renders/t397/shots.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t397/shots"
OUT="$ROOT/docs/capturas_t397"
mkdir -p "$RAW" "$OUT"
M=wall_reika_gatos
R=wallrear_reika_urso
T=wallroof_reika_urso
ALL="$M,$R,$T"

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  for tod in dia noite; do
    local n=""
    [ "$tod" = noite ] && n="--night"
    echo "--body=base --cab=chata --parts=$ALL --view=side_l $n --label=esquerda_$tod --out=$RAW/${tod}_a.png" >> "$f"
    echo "--body=base --cab=chata --parts=$ALL --view=side $n --label=direita_$tod --out=$RAW/${tod}_b.png" >> "$f"
    echo "--body=base --cab=chata --parts=$ALL --view=back --fov=24 $n --label=traseira_$tod --out=$RAW/${tod}_c.png" >> "$f"
    echo "--body=base --cab=chata --parts=$ALL --view=roof $n --label=teto_$tod --out=$RAW/${tod}_d.png" >> "$f"
  done
  echo "--body=canter --cab=canter --parts=$ALL --view=side_l --label=esquerda_canter --out=$RAW/extra_a.png" >> "$f"
  echo "--body=carreta --cab=chata --parts=$ALL --view=side --night --label=direita_carreta_noite --out=$RAW/extra_b.png" >> "$f"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

gshot() {   # gshot ARQUIVO args...
  local out="$1"
  shift
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --shot-size=1600x900 --paint-filter=wallpapers \
    "$@" --shot="$RAW/$out" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

garage() {
  # destravadas: perfil de teste que já venceu a Reika Nakamura nas 2 fases (f02 + revanche f08), as 3 montadas
  local W="--boss-won=boss_punk --parts=$ALL"
  gshot gar_mural_l_dia.png $W --day --slot=mural --view=side_l
  gshot gar_mural_r_dia.png $W --day --slot=mural --view=side
  gshot gar_rear_dia.png $W --day --slot=rear_paint --view=rear
  gshot gar_roof_dia.png $W --day --slot=roof_paint
  gshot gar_mural_l_noite.png $W --slot=mural --view=side_l
  gshot gar_mural_r_noite.png $W --slot=mural --view=side
  gshot gar_rear_noite.png $W --slot=rear_paint --view=rear
  gshot gar_roof_noite.png $W --slot=roof_paint
  # travadas: perfil sem as vitórias; o cartão mostra o cadeado e "Vença Reika Nakamura pela 2ª vez"; a prévia mostra no caminhão
  gshot gar_lock_mural.png --day --slot=mural --preview=$M --view=side_l
  gshot gar_lock_rear.png --slot=rear_paint --preview=$R --view=rear
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  sheet "caminhao_dia.png" 2 560 "$RAW"/dia_{a,b,c,d}.png "$RAW"/extra_a.png
  sheet "caminhao_noite.png" 2 560 "$RAW"/noite_{a,b,c,d}.png "$RAW"/extra_b.png
  sheet "garagem_dia.png" 2 800 "$RAW"/gar_{mural_l,mural_r,rear,roof}_dia.png
  sheet "garagem_noite.png" 2 800 "$RAW"/gar_{mural_l,mural_r,rear,roof}_noite.png
  sheet "garagem_travada.png" 2 800 "$RAW/gar_lock_mural.png" "$RAW/gar_lock_rear.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t397.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
