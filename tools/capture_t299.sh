#!/usr/bin/env bash
# T-299: prints no jogo das pinturas das imagens do Marco (docs/Murais/Pinturas) e folhas por grupo.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t299.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t299/: <grupo>_laterais.png (direita de dia no médio, esquerda de dia no leve, direita de noite
# na carreta, esquerda de noite no Canter), <grupo>_traseiras.png (médio de dia, Canter de dia, alumínio de noite,
# caçamba), cargas_abertas.png (caçamba e graneleira com as tampas), teto.png e garagem.png.
# Prints crus em blender/renders/t299/shots (fora do Git; caminho sem espaços: o --batch separa por espaço).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t299/shots"
OUT="$ROOT/docs/capturas_t299"
mkdir -p "$RAW" "$OUT"
GROUPS_=(animal demon dragon mascara)
declare -A MUR REA
MUR[animal]="mural_pantera_lua mural_tigre_branco"
MUR[demon]="mural_oni_lua mural_oni_templo"
MUR[dragon]="mural_dragao_lua mural_dragao_celeste"
MUR[mascara]="mural_mascara_sakura mural_mascara_azul mural_mascara_hannya"
REA[animal]="rearpaint_pantera_lua rearpaint_pantera_negra rearpaint_tigre_branco"
REA[demon]="rearpaint_oni_lua_cheia rearpaint_oni_sakura rearpaint_oni_templo rearpaint_oni_lua_vermelha"
REA[dragon]="rearpaint_dragao_montanhas rearpaint_dragao_templos rearpaint_dragao_lua_dourada rearpaint_dragao_sol_vermelho"
REA[mascara]="rearpaint_mascara_fumaca rearpaint_mascara_nevoa rearpaint_mascara_neon rearpaint_mascara_sol rearpaint_mascara_ondas rearpaint_mascara_galeria rearpaint_mascara_oni_ouro rearpaint_mascara_oni_negro rearpaint_mascara_kitsune"
ROOFS="roofpaint_dragao_lua_dourada roofpaint_dragao_montanhas"
GATES="gate_paint_r,gate_paint_l,gate_paint_rear"

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  for g in "${GROUPS_[@]}"; do
    for m in ${MUR[$g]}; do
      echo "--body=base --cab=chata --parts=$m --view=side --label=${m}_direita_dia --out=$RAW/${m}_a.png" >> "$f"
      echo "--body=leve --cab=jac --parts=$m --view=side_l --label=${m}_esquerda_dia_leve --out=$RAW/${m}_b.png" >> "$f"
      echo "--body=carreta --cab=chata --parts=$m --view=side --night --label=${m}_direita_noite_carreta --out=$RAW/${m}_c.png" >> "$f"
      echo "--body=canter --cab=canter --parts=$m --view=side_l --night --label=${m}_esquerda_noite_canter --out=$RAW/${m}_d.png" >> "$f"
    done
    for r in ${REA[$g]}; do
      echo "--body=base --cab=chata --parts=$r --view=back --fov=24 --label=${r}_medio_dia --out=$RAW/${r}_a.png" >> "$f"
      echo "--body=canter --cab=canter --parts=$r --view=back --fov=24 --label=${r}_canter_dia --out=$RAW/${r}_b.png" >> "$f"
      echo "--body=alubox --cab=chata --parts=$r --view=back --fov=24 --night --label=${r}_aluminio_noite --out=$RAW/${r}_c.png" >> "$f"
      echo "--body=dump --cab=chata --parts=$r --view=back --fov=24 --label=${r}_cacamba --out=$RAW/${r}_d.png" >> "$f"
    done
  done
  # cargas abertas: caçamba (mural + traseira) e graneleira/Lona verde (tampas com mural e traseira da T-299)
  echo "--body=dump --cab=jac --parts=mural_dragao_lua,rearpaint_dragao_lua_dourada --view=side --label=cacamba_mural_dragao --out=$RAW/open_a.png" >> "$f"
  echo "--body=dump --cab=jac --parts=mural_mascara_sakura,rearpaint_mascara_galeria --view=back34 --night --label=cacamba_mascaras_noite --out=$RAW/open_b.png" >> "$f"
  local mix="--img=gate_paint_r:mural_oni_templo --img=gate_paint_l:mural_oni_templo --img=gate_paint_rear:rearpaint_oni_templo"
  echo "--body=graneleira --cab=chata --parts=$GATES,mural_oni_templo,rearpaint_oni_templo $mix --view=side --label=graneleira_tampas_oni --out=$RAW/open_c.png" >> "$f"
  echo "--body=graneleira --cab=chata --parts=$GATES,mural_oni_templo,rearpaint_oni_templo $mix --view=back34 --night --label=graneleira_tampas_oni_noite --out=$RAW/open_d.png" >> "$f"
  mix="--img=gate_paint_r:mural_pantera_lua --img=gate_paint_l:mural_pantera_lua --img=gate_paint_rear:rearpaint_tigre_branco"
  echo "--body=tarp --cab=curta --parts=$GATES,mural_pantera_lua,rearpaint_tigre_branco $mix --view=side_l --label=lona_verde_tampas_pantera --out=$RAW/open_e.png" >> "$f"
  echo "--body=tarp --cab=curta --parts=$GATES,mural_pantera_lua,rearpaint_tigre_branco $mix --view=back34 --label=lona_verde_tampa_tras_tigre --out=$RAW/open_f.png" >> "$f"
  for r in $ROOFS; do
    for bc in "base chata" "leve jac" "carreta chata"; do
      read -r body cab <<< "$bc"
      echo "--body=$body --cab=$cab --parts=$r --view=roof --label=${r}_${body} --out=$RAW/${r}_${body}.png" >> "$f"
    done
    echo "--body=base --cab=chata --parts=$r,mural_dragao_lua --view=roof_back --night --label=${r}_noite --out=$RAW/${r}_noite.png" >> "$f"
  done
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

garage() {   # garagem: grupo Pinturas aberto, peça em prévia antes de comprar
  local s="--shot-size=1600x900"
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --paint-filter=pinturas --day --preview=mural_dragao_lua --view=side $s --shot="$RAW/gar_mural.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --paint-filter=pinturas --preview=rearpaint_mascara_galeria --view=rear $s --shot="$RAW/gar_rear.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  local files
  for g in "${GROUPS_[@]}"; do
    files=()
    for m in ${MUR[$g]}; do files+=("$RAW/${m}_a.png" "$RAW/${m}_b.png" "$RAW/${m}_c.png" "$RAW/${m}_d.png"); done
    sheet "${g}_laterais.png" 4 420 "${files[@]}"
    files=()
    for r in ${REA[$g]}; do files+=("$RAW/${r}_a.png" "$RAW/${r}_b.png" "$RAW/${r}_c.png" "$RAW/${r}_d.png"); done
    sheet "${g}_traseiras.png" 4 300 "${files[@]}"
  done
  sheet "cargas_abertas.png" 2 560 "$RAW"/open_{a,b,c,d,e,f}.png
  files=()
  for r in $ROOFS; do files+=("$RAW/${r}_base.png" "$RAW/${r}_leve.png" "$RAW/${r}_carreta.png" "$RAW/${r}_noite.png"); done
  sheet "teto.png" 4 360 "${files[@]}"
  [ -f "$RAW/gar_mural.png" ] && sheet "garagem.png" 2 800 "$RAW/gar_mural.png" "$RAW/gar_rear.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t299.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
