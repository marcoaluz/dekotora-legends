#!/usr/bin/env bash
# T-291: prints do neon de chao ENTRE AS RODAS no jogo (4 pecas novas; a underglow_neon_dx continua) e as folhas de
# contato em docs/capturas_t291/. Precisa de janela. UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): bash tools/capture_t291.sh [prints|garagem|folhas|tudo]
#   prints  -> builds/capturas_t291_raw/*.png (tools_dev/shot_t231.gd --batch)
#   garagem -> builds/capturas_t291_raw/garagem_*.png (garage.tscn --demo, perfil de teste)
#   folhas  -> docs/capturas_t291/folha_*.png (make_compare_sheet.gd)
set -u
cd "$(dirname "$0")/.."
source tools/env.sh
ROOT="$(pwd -W 2>/dev/null || pwd)"
RAW="$ROOT/builds/capturas_t291_raw"
DOC="$ROOT/docs/capturas_t291"
WHAT="${1:-tudo}"
mkdir -p "$RAW" "$DOC"

prints() {
  local B="$RAW/batch.txt"
  : > "$B"
  # 1) os 4 modelos no bau medio + cabine chata (2 eixos atras): lado de noite, roda de tras de perto de noite, lado de dia
  for m in tube dash twin led; do
    echo "--body=base --cab=chata --parts=underglow_$m --view=sk_side --night --label=underglow_${m}_noite --out=$RAW/m_${m}_lado_noite.png" >> "$B"
    echo "--body=base --cab=chata --parts=underglow_$m --view=sk_arch --night --label=underglow_${m}_perto --out=$RAW/m_${m}_perto_noite.png" >> "$B"
    echo "--body=base --cab=chata --parts=underglow_$m --view=sk_side --label=underglow_${m}_dia --out=$RAW/m_${m}_lado_dia.png" >> "$B"
  done
  # 2) 8 caminhoes (1/2/3 eixos atras, Canter, tanque, cacamba, lona com postes, bau rosa HAYATE), um modelo em cada
  for row in leve:jac:tube longo:curta:twin canter:jac:led tanker:flat_wide:dash dump:americana:tube tarp:curta:led \
             pinkbox:flat_quad:twin alubox:flat_wide:dash; do
    IFS=: read -r b c m <<< "$row"
    echo "--body=$b --cab=$c --parts=underglow_$m --view=sk_side --night --label=${b}_${c}_${m} --out=$RAW/c_${b}_${c}_lado_noite.png" >> "$B"
    echo "--body=$b --cab=$c --parts=underglow_$m --view=sk_arch --night --label=${b}_${c}_${m}_perto --out=$RAW/c_${b}_${c}_perto_noite.png" >> "$B"
    echo "--body=$b --cab=$c --parts=underglow_$m --view=sk_side --label=${b}_${c}_${m}_dia --out=$RAW/c_${b}_${c}_lado_dia.png" >> "$B"
    echo "--body=$b --cab=$c --parts=underglow_$m --view=sk_left --night --label=${b}_${c}_${m}_esquerda --out=$RAW/c_${b}_${c}_esq_noite.png" >> "$B"
  done
  # 3) junto com saia, para-lama, degrau e escada (nada se cruza); 4) a peca de hoje; 5) cor da luz e quebrado
  echo "--body=base --cab=chata --parts=underglow_tube,skirt_neon_twin --view=sk_side --night --label=com_saia --out=$RAW/v_saia_lado.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_tube,skirt_neon_twin --view=sk_low --night --label=com_saia_baixo --out=$RAW/v_saia_baixo.png" >> "$B"
  echo "--body=longo --cab=chata --parts=underglow_led,fender_neon_line --view=fender_close --night --label=com_para-lama --out=$RAW/v_paralama.png" >> "$B"
  echo "--body=canter --cab=jac --parts=underglow_twin,fender_led_dots,step_metal_led --view=sk_side --night --label=canter_para-lama_degrau --out=$RAW/v_canter.png" >> "$B"
  echo "--body=base --cab=americana --parts=underglow_dash,ladder_neon --view=sk_front --night --label=americana_escada --out=$RAW/v_escada.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_neon_dx --view=sk_side --night --label=hoje_underglow_neon_dx --out=$RAW/v_hoje_lado.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_neon_dx --view=sk_arch --night --label=hoje_de_perto --out=$RAW/v_hoje_perto.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_tube --neon=underglow_tube:rosa --view=sk_arch --night --label=luz_rosa --out=$RAW/v_luz_rosa.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_led --led=underglow_led:ciano --view=sk_arch --night --label=LED_ciano --out=$RAW/v_led_ciano.png" >> "$B"
  echo "--body=base --cab=chata --parts=underglow_twin --state=underglow_twin:broken --view=sk_arch --night --label=quebrado --out=$RAW/v_quebrado.png" >> "$B"
  "$GODOT" --path game --resolution 960x540 -s res://tools_dev/shot_t231.gd -- --batch="$B" 2>&1 \
    | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -20
  ls "$RAW"/*.png | wc -l
}

garagem() {
  local G="$RAW"
  "$GODOT" --path game --resolution 1920x1080 --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size=1920x1080 \
    --slot=underglow --shot="$G/garagem_neon_noite.png" > /dev/null 2>&1
  "$GODOT" --path game --resolution 1920x1080 --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size=1920x1080 \
    --slot=underglow --preview=underglow_twin --shot="$G/garagem_previa_2linhas.png" > /dev/null 2>&1
  "$GODOT" --path game --resolution 1920x1080 --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size=1920x1080 \
    --slot=underglow --preview=underglow_led --day --shot="$G/garagem_previa_led_dia.png" > /dev/null 2>&1
  ls "$G"/garagem_*.png
}

folhas() {
  local S=res://tools_dev/make_compare_sheet.gd
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_modelos.png" --cols=3 --w=640 \
    "$RAW"/m_tube_lado_noite.png "$RAW"/m_tube_perto_noite.png "$RAW"/m_tube_lado_dia.png \
    "$RAW"/m_dash_lado_noite.png "$RAW"/m_dash_perto_noite.png "$RAW"/m_dash_lado_dia.png \
    "$RAW"/m_twin_lado_noite.png "$RAW"/m_twin_perto_noite.png "$RAW"/m_twin_lado_dia.png \
    "$RAW"/m_led_lado_noite.png "$RAW"/m_led_perto_noite.png "$RAW"/m_led_lado_dia.png 2>&1 | grep -i error
  local list=()
  for bc in leve_jac longo_curta canter_jac tanker_flat_wide; do
    list+=("$RAW/c_${bc}_lado_noite.png" "$RAW/c_${bc}_perto_noite.png" "$RAW/c_${bc}_lado_dia.png" "$RAW/c_${bc}_esq_noite.png")
  done
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_caminhoes_1.png" --cols=4 --w=560 "${list[@]}" 2>&1 | grep -i error
  list=()
  for bc in dump_americana tarp_curta pinkbox_flat_quad alubox_flat_wide; do
    list+=("$RAW/c_${bc}_lado_noite.png" "$RAW/c_${bc}_perto_noite.png" "$RAW/c_${bc}_lado_dia.png" "$RAW/c_${bc}_esq_noite.png")
  done
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_caminhoes_2.png" --cols=4 --w=560 "${list[@]}" 2>&1 | grep -i error
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_vizinhos_cor_dano.png" --cols=3 --w=640 \
    "$RAW"/v_saia_lado.png "$RAW"/v_saia_baixo.png "$RAW"/v_paralama.png \
    "$RAW"/v_canter.png "$RAW"/v_escada.png "$RAW"/v_quebrado.png \
    "$RAW"/v_hoje_lado.png "$RAW"/v_hoje_perto.png "$RAW"/v_luz_rosa.png 2>&1 | grep -i error
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_garagem.png" --cols=3 --w=960 \
    "$RAW"/garagem_neon_noite.png "$RAW"/garagem_previa_2linhas.png "$RAW"/garagem_previa_led_dia.png 2>&1 | grep -i error
  cp "$RAW"/v_led_ciano.png "$DOC"/led_cor_ciano.png
  ls "$DOC"/*.png
}

case "$WHAT" in
  prints) prints ;;
  garagem) garagem ;;
  folhas) folhas ;;
  tudo) prints; garagem; folhas ;;
  *) echo "uso: bash tools/capture_t291.sh [prints|garagem|folhas|tudo]" ;;
esac
