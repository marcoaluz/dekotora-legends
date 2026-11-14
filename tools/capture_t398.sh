#!/usr/bin/env bash
# T-398: lona estampada (Lona verde, graneleira e caçamba tapada) com as pinturas do Takeshi Mori e com pinturas que já
# existiam; dia e noite, sem e com imagem, lados, traseira e teto. Mais a garagem (ficha com o aviso "vai na lona").
# Uso (Git Bash, raiz do projeto): bash tools/capture_t398.sh [prints|garagem|folhas|tudo]
# Saída: docs/capturas_t398/*.png (folhas e alguns prints de perto); prints crus em builds/capturas_t398_raw/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t398_raw"
OUT="$ROOT/docs/capturas_t398"
mkdir -p "$RAW" "$OUT"
MORI="wall_mori_tigre,wallrear_mori_tigre,wallroof_mori_tigre"
OLD="mural_tigre_branco,rearpaint_oni_templo,roofpaint_dragao_montanhas"

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  for b in tarp graneleira; do
    local a="--body=$b --cab=chata --paint=#e9eef5"
    for v in q34 tarp_l34; do
      echo "$a --view=$v --label=${b}_sem_imagem --out=$RAW/${b}_sem_$v.png" >> "$f"
      echo "$a --parts=$MORI --view=$v --label=${b}_Mori --out=$RAW/${b}_mori_$v.png" >> "$f"
      echo "$a --parts=$MORI --view=$v --night --label=${b}_Mori_noite --out=$RAW/${b}_mori_${v}_noite.png" >> "$f"
    done
    for v in side side_l back roof tarp_close tarp_edge; do
      echo "$a --parts=$MORI --view=$v --label=${b}_Mori_$v --out=$RAW/${b}_mori_$v.png" >> "$f"
    done
    echo "--body=$b --cab=jac --paint=#e9eef5 --parts=$OLD --view=tarp_l34 --label=${b}_jac_pinturas_antigas --out=$RAW/${b}_old_jac.png" >> "$f"
    echo "--body=$b --cab=americana --paint=#e9eef5 --parts=$OLD --view=q34 --night --label=${b}_americana_noite --out=$RAW/${b}_old_am_noite.png" >> "$f"
  done
  local d="--body=dump --cab=chata --paint=#1f2b4d"
  echo "$d --parts=dump_tarp_roll --view=q34_back --label=cacamba_tapada_sem_imagem --out=$RAW/dump_sem.png" >> "$f"
  echo "$d --parts=dump_tarp_roll,$MORI --view=q34_back --label=cacamba_tapada_Mori --out=$RAW/dump_mori.png" >> "$f"
  echo "$d --parts=dump_tarp_roll,$MORI --view=tarp_edge --label=cacamba_teto_de_perto --out=$RAW/dump_mori_edge.png" >> "$f"
  echo "$d --parts=dump_tarp_roll,$MORI --view=q34_back --night --label=cacamba_Mori_noite --out=$RAW/dump_mori_noite.png" >> "$f"
  echo "$d --parts=$MORI --view=q34_back --label=cacamba_aberta_(teto_fica_guardado) --out=$RAW/dump_aberta.png" >> "$f"
  echo "$f"
}

shoot() {
  local f
  f="$(batch)"
  "$GODOT" --path game --resolution 960x600 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

garage() {
  local s="--shot-size=1600x900"
  "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --boss-won --body=tarp --parts=$MORI --tab=parts --slot=mural --preview=wall_mori_tigre $s --shot="$RAW/garagem_lona_mural.png" > /dev/null 2>&1 || true
  "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --boss-won --body=dump --parts=$MORI --tab=parts --slot=roof_paint --preview=wallroof_mori_tigre $s --shot="$RAW/garagem_cacamba_teto.png" > /dev/null 2>&1 || true
}

sheet() {
  local out="$1" cols="$2" w="$3"
  shift 3
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$out" "$cols" "$w" "$@" > /dev/null 2>&1
}

sheets() {
  for b in tarp graneleira; do
    sheet "$OUT/folha_${b}_dia_noite.png" 3 480 \
      "$RAW/${b}_sem_q34.png" "$RAW/${b}_mori_q34.png" "$RAW/${b}_mori_q34_noite.png" \
      "$RAW/${b}_sem_tarp_l34.png" "$RAW/${b}_mori_tarp_l34.png" "$RAW/${b}_mori_tarp_l34_noite.png"
    sheet "$OUT/folha_${b}_faces.png" 3 480 \
      "$RAW/${b}_mori_side.png" "$RAW/${b}_mori_side_l.png" "$RAW/${b}_mori_back.png" \
      "$RAW/${b}_mori_roof.png" "$RAW/${b}_mori_tarp_close.png" "$RAW/${b}_mori_tarp_edge.png"
    cp "$RAW/${b}_mori_tarp_close.png" "$OUT/${b}_de_perto.png"
  done
  sheet "$OUT/folha_pinturas_antigas.png" 2 480 "$RAW/tarp_old_jac.png" "$RAW/graneleira_old_jac.png" \
    "$RAW/tarp_old_am_noite.png" "$RAW/graneleira_old_am_noite.png"
  sheet "$OUT/folha_cacamba.png" 3 480 "$RAW/dump_sem.png" "$RAW/dump_mori.png" "$RAW/dump_mori_noite.png" \
    "$RAW/dump_mori_edge.png" "$RAW/dump_aberta.png"
  sheet "$OUT/folha_garagem.png" 2 800 "$RAW/garagem_lona_mural.png" "$RAW/garagem_cacamba_teto.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  garagem) garage ;;
  folhas) sheets ;;
  tudo) shoot; garage; sheets ;;
  *) echo "uso: $0 [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
