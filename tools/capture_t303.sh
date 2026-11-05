#!/usr/bin/env bash
# T-303: prints no jogo dos murais anime do Marco (docs/Murais, T-242) no grupo Wallpapers e folhas de contato.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t303.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t303/: laterais.png (direita de dia no médio, esquerda de dia no leve, direita de noite na
# carreta, esquerda de noite no Canter), traseiras.png (médio de dia, Canter de dia, alumínio de noite, caçamba),
# cargas_abertas.png, teto.png e garagem.png. Prints crus em blender/renders/t303/shots (fora do Git).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t303/shots"
OUT="$ROOT/docs/capturas_t303"
mkdir -p "$RAW" "$OUT"
MURALS="wall_anime_neon wall_anime_quimono wall_anime_lua wall_anime_cyber wall_anime_kitsune"
REARS="wallrear_anime_neon_a wallrear_anime_neon_b wallrear_anime_quimono_a wallrear_anime_quimono_b wallrear_anime_lua wallrear_anime_cyber"
ROOF="wallroof_anime_neon"
GATES="gate_paint_r,gate_paint_l,gate_paint_rear"

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  for m in $MURALS; do
    echo "--body=base --cab=chata --parts=$m --view=side --label=${m}_direita_dia --out=$RAW/${m}_a.png" >> "$f"
    echo "--body=leve --cab=jac --parts=$m --view=side_l --label=${m}_esquerda_dia_leve --out=$RAW/${m}_b.png" >> "$f"
    echo "--body=carreta --cab=chata --parts=$m --view=side --night --label=${m}_direita_noite_carreta --out=$RAW/${m}_c.png" >> "$f"
    echo "--body=canter --cab=canter --parts=$m --view=side_l --night --label=${m}_esquerda_noite_canter --out=$RAW/${m}_d.png" >> "$f"
  done
  for r in $REARS; do
    echo "--body=base --cab=chata --parts=$r --view=back --fov=24 --label=${r}_medio_dia --out=$RAW/${r}_a.png" >> "$f"
    echo "--body=canter --cab=canter --parts=$r --view=back --fov=24 --label=${r}_canter_dia --out=$RAW/${r}_b.png" >> "$f"
    echo "--body=alubox --cab=chata --parts=$r --view=back --fov=24 --night --label=${r}_aluminio_noite --out=$RAW/${r}_c.png" >> "$f"
    echo "--body=dump --cab=chata --parts=$r --view=back --fov=24 --label=${r}_cacamba --out=$RAW/${r}_d.png" >> "$f"
  done
  echo "--body=dump --cab=jac --parts=wall_anime_neon,wallrear_anime_neon_a --view=side --label=cacamba_mural_neon --out=$RAW/open_a.png" >> "$f"
  echo "--body=dump --cab=jac --parts=wall_anime_lua,wallrear_anime_lua --view=back34 --night --label=cacamba_lua_noite --out=$RAW/open_b.png" >> "$f"
  local mix="--img=gate_paint_r:wall_anime_kitsune --img=gate_paint_l:wall_anime_kitsune --img=gate_paint_rear:wallrear_anime_cyber"
  echo "--body=graneleira --cab=chata --parts=$GATES,wall_anime_kitsune,wallrear_anime_cyber $mix --view=side --label=graneleira_tampas_kitsune --out=$RAW/open_c.png" >> "$f"
  echo "--body=graneleira --cab=chata --parts=$GATES,wall_anime_kitsune,wallrear_anime_cyber $mix --view=back34 --night --label=graneleira_tampas_noite --out=$RAW/open_d.png" >> "$f"
  mix="--img=gate_paint_r:wall_anime_quimono --img=gate_paint_l:wall_anime_quimono --img=gate_paint_rear:wallrear_anime_quimono_b"
  echo "--body=tarp --cab=curta --parts=$GATES,wall_anime_quimono,wallrear_anime_quimono_b $mix --view=side_l --label=lona_verde_tampas_quimono --out=$RAW/open_e.png" >> "$f"
  echo "--body=tarp --cab=curta --parts=$GATES,wall_anime_quimono,wallrear_anime_quimono_b $mix --view=back34 --label=lona_verde_tampa_tras --out=$RAW/open_f.png" >> "$f"
  for bc in "base chata" "leve jac" "carreta chata"; do
    read -r body cab <<< "$bc"
    echo "--body=$body --cab=$cab --parts=$ROOF --view=roof --label=${ROOF}_${body} --out=$RAW/${ROOF}_${body}.png" >> "$f"
  done
  echo "--body=base --cab=chata --parts=$ROOF,wall_anime_neon --view=roof_back --night --label=${ROOF}_noite --out=$RAW/${ROOF}_noite.png" >> "$f"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

garage() {
  local s="--shot-size=1600x900"
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --paint-filter=wallpapers --day --preview=wall_anime_lua --view=side $s --shot="$RAW/gar_mural.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --paint-filter=wallpapers --preview=wallrear_anime_cyber --view=rear $s --shot="$RAW/gar_rear.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  local files=()
  for m in $MURALS; do files+=("$RAW/${m}_a.png" "$RAW/${m}_b.png" "$RAW/${m}_c.png" "$RAW/${m}_d.png"); done
  sheet "laterais.png" 4 420 "${files[@]}"
  files=()
  for r in $REARS; do files+=("$RAW/${r}_a.png" "$RAW/${r}_b.png" "$RAW/${r}_c.png" "$RAW/${r}_d.png"); done
  sheet "traseiras.png" 4 300 "${files[@]}"
  sheet "cargas_abertas.png" 2 560 "$RAW"/open_{a,b,c,d,e,f}.png
  sheet "teto.png" 4 360 "$RAW/${ROOF}_base.png" "$RAW/${ROOF}_leve.png" "$RAW/${ROOF}_carreta.png" "$RAW/${ROOF}_noite.png"
  [ -f "$RAW/gar_mural.png" ] && sheet "garagem.png" 2 800 "$RAW/gar_mural.png" "$RAW/gar_rear.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t303.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
