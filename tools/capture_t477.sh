#!/usr/bin/env bash
# T-477: prints das pinturas do caminhão do Daichi Shirogane (boss_oyabun) num caminhão de teste, no mesmo padrão da T-458:
# no caminhão sozinho (dia e noite: lado esquerdo, direito, traseira, teto + Canter e Lona verde) e na garagem (destravada
# e travada) + folhas e a folha de contato.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t477.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t477/: shirogane_caminhao_dia.png, shirogane_caminhao_noite.png, shirogane_garagem.png
# (destravada, dia e noite), garagem_travada.png e contact_sheet.png (tudo junto). Prints crus em blender/renders/t477/shots.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t477/shots"
OUT="$ROOT/docs/capturas_t477"
mkdir -p "$RAW" "$OUT"
WHO="shirogane"
RID="boss_oyabun"
M="wall_shirogane_samurai"
R="wallrear_shirogane_oni"
T="wallroof_shirogane_sangue"
COL="#18141c"     # baú preto-arroxeado (a cor do caminhão da yakuza)

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  local all="$M,$R,$T"
  for tod in dia noite; do
    local n=""
    [ "$tod" = noite ] && n="--night"
    local a="--body=base --cab=chata --paint=$COL --parts=$all"
    echo "$a --view=side_l $n --label=${WHO}_esquerda_$tod --out=$RAW/${WHO}_${tod}_a.png" >> "$f"
    echo "$a --view=side $n --label=${WHO}_direita_$tod --out=$RAW/${WHO}_${tod}_b.png" >> "$f"
    echo "$a --view=back --fov=24 $n --label=${WHO}_traseira_$tod --out=$RAW/${WHO}_${tod}_c.png" >> "$f"
    echo "$a --view=roof $n --label=${WHO}_teto_$tod --out=$RAW/${WHO}_${tod}_d.png" >> "$f"
  done
  echo "--body=canter --cab=canter --paint=$COL --parts=$all --view=side_l --label=${WHO}_canter --out=$RAW/${WHO}_extra_a.png" >> "$f"
  echo "--body=tarp --cab=chata --paint=$COL --parts=$all --view=q34 --night --label=${WHO}_lona_noite --out=$RAW/${WHO}_extra_b.png" >> "$f"
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

gshot() {   # gshot ARQUIVO args...
  local out="$1"
  shift
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --shot-size=1600x900 --paint-filter=wallpapers \
    "$@" --shot="$RAW/$out" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

garage() {
  # destravadas: perfil de teste que já venceu o Daichi (f12), as 3 montadas
  local W="--boss-won=$RID --parts=$M,$R,$T"
  gshot "${WHO}_gar_mural_dia.png" $W --day --slot=mural --view=side_l
  gshot "${WHO}_gar_rear_dia.png" $W --day --slot=rear_paint --view=rear
  gshot "${WHO}_gar_mural_noite.png" $W --slot=mural --view=side
  gshot "${WHO}_gar_roof_noite.png" $W --slot=roof_paint
  # travadas: perfil sem a vitória; o cartão mostra o cadeado e "Vença Daichi Shirogane"
  gshot gar_lock_mural.png --day --slot=mural --preview=$M --view=side_l
  gshot gar_lock_rear.png --day --slot=rear_paint --preview=$R --view=rear
  gshot gar_lock_roof.png --slot=roof_paint --preview=$T
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  sheet "${WHO}_caminhao_dia.png" 2 560 "$RAW/${WHO}_dia_"{a,b,c,d}.png "$RAW/${WHO}_extra_a.png"
  sheet "${WHO}_caminhao_noite.png" 2 560 "$RAW/${WHO}_noite_"{a,b,c,d}.png "$RAW/${WHO}_extra_b.png"
  sheet "${WHO}_garagem.png" 2 800 "$RAW/${WHO}_gar_"{mural_dia,rear_dia,mural_noite,roof_noite}.png
  sheet "garagem_travada.png" 2 800 "$RAW/gar_lock_mural.png" "$RAW/gar_lock_rear.png" "$RAW/gar_lock_roof.png"
  sheet "contact_sheet.png" 4 400 "$RAW/${WHO}_dia_"{a,b,c,d}.png "$RAW/${WHO}_noite_"{a,b,c,d}.png \
    "$RAW/${WHO}_extra_"{a,b}.png "$RAW/${WHO}_gar_mural_dia.png" "$RAW/gar_lock_mural.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t477.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
