#!/usr/bin/env bash
# T-458: prints das pinturas dos caminhões de 3 chefes (Miyuki Kanzaki, Ren Kurogane, Renji Kuroda) num caminhão de teste:
# no caminhão sozinho (dia e noite: lado esquerdo, direito, traseira, teto) e na garagem (destravada e travada) + folhas.
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t458.sh [prints|garagem|folhas|tudo]   (padrão: tudo)
# Folhas em docs/capturas_t458/: <chefe>_caminhao_dia/noite.png, <chefe>_garagem.png (destravada, dia e noite),
# garagem_travada.png. Prints crus em blender/renders/t458/shots (fora do Git).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
RAW="$ROOT/blender/renders/t458/shots"
OUT="$ROOT/docs/capturas_t458"
mkdir -p "$RAW" "$OUT"
# nome curto | id do chefe | mural | traseira | teto | cor do baú
BOSSES=(
  "kanzaki|boss_geisha|wall_kanzaki_gueixa|wallrear_kanzaki_princesa|wallroof_kanzaki_jardim|#f2e6ea"
  "kurogane|boss_drift|wall_kurogane_fenix|wallrear_kurogane_fenix|wallroof_kurogane_fenix|#1c1f33"
  "kuroda|boss_suit|wall_kuroda_dragao|wallrear_kuroda_dragao|wallroof_kuroda_escamas|#16161a"
)

prints() {
  local f="$RAW/batch.txt"
  : > "$f"
  for row in "${BOSSES[@]}"; do
    IFS='|' read -r who _rid m r t col <<< "$row"
    local all="$m,$r,$t"
    for tod in dia noite; do
      local n=""
      [ "$tod" = noite ] && n="--night"
      local a="--body=base --cab=chata --paint=$col --parts=$all"
      echo "$a --view=side_l $n --label=${who}_esquerda_$tod --out=$RAW/${who}_${tod}_a.png" >> "$f"
      echo "$a --view=side $n --label=${who}_direita_$tod --out=$RAW/${who}_${tod}_b.png" >> "$f"
      echo "$a --view=back --fov=24 $n --label=${who}_traseira_$tod --out=$RAW/${who}_${tod}_c.png" >> "$f"
      echo "$a --view=roof $n --label=${who}_teto_$tod --out=$RAW/${who}_${tod}_d.png" >> "$f"
    done
    echo "--body=canter --cab=canter --paint=$col --parts=$all --view=side_l --label=${who}_canter --out=$RAW/${who}_extra_a.png" >> "$f"
    echo "--body=tarp --cab=chata --paint=$col --parts=$all --view=q34 --night --label=${who}_lona_noite --out=$RAW/${who}_extra_b.png" >> "$f"
  done
  "$GODOT" --path game --resolution 640x400 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -cE "^SHOT" || true
}

gshot() {   # gshot ARQUIVO args...
  local out="$1"
  shift
  timeout 90 "$GODOT" --path game res://scenes/garage/garage.tscn -- --demo --shot-size=1600x900 --paint-filter=wallpapers \
    "$@" --shot="$RAW/$out" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR" || true
}

garage() {
  for row in "${BOSSES[@]}"; do
    IFS='|' read -r who rid m r t _col <<< "$row"
    # destravadas: perfil de teste que já venceu o chefe em todas as fases dele, as 3 montadas
    local W="--boss-won=$rid --parts=$m,$r,$t"
    gshot "${who}_gar_mural_dia.png" $W --day --slot=mural --view=side_l
    gshot "${who}_gar_rear_dia.png" $W --day --slot=rear_paint --view=rear
    gshot "${who}_gar_mural_noite.png" $W --slot=mural --view=side
    gshot "${who}_gar_roof_noite.png" $W --slot=roof_paint
  done
  # travadas: perfil sem as vitórias; o cartão mostra o cadeado e "Vença <chefe> pela 2ª vez" (Renji: "Vença Renji Kuroda")
  gshot gar_lock_kanzaki.png --day --slot=mural --preview=wall_kanzaki_gueixa --view=side_l
  gshot gar_lock_kurogane.png --day --slot=rear_paint --preview=wallrear_kurogane_fenix --view=rear
  gshot gar_lock_kuroda.png --slot=mural --preview=wall_kuroda_dragao --view=side
}

sheet() {   # sheet SAIDA COLS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/$out" --cols="$cols" --w="$w" "$@" 2>&1 \
    | grep -E "ERROR" || true
}

folhas() {
  for row in "${BOSSES[@]}"; do
    IFS='|' read -r who _rest <<< "$row"
    sheet "${who}_caminhao_dia.png" 2 560 "$RAW/${who}_dia_"{a,b,c,d}.png "$RAW/${who}_extra_a.png"
    sheet "${who}_caminhao_noite.png" 2 560 "$RAW/${who}_noite_"{a,b,c,d}.png "$RAW/${who}_extra_b.png"
    sheet "${who}_garagem.png" 2 800 "$RAW/${who}_gar_"{mural_dia,rear_dia,mural_noite,roof_noite}.png
  done
  sheet "garagem_travada.png" 2 800 "$RAW/gar_lock_kanzaki.png" "$RAW/gar_lock_kurogane.png" "$RAW/gar_lock_kuroda.png"
  ls "$OUT"
}

case "$WHAT" in
  prints) prints ;;
  garagem) garage ;;
  folhas) folhas ;;
  tudo) prints; garage; folhas ;;
  *) echo "uso: bash tools/capture_t458.sh [prints|garagem|folhas|tudo]"; exit 1 ;;
esac
