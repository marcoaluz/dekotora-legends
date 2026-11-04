#!/usr/bin/env bash
# T-288: prints da T-192b (arvores adultas e retrato do duelo) e da PROPOSTA do neon de chao entre as rodas (T-211+,
# so folha de contato; a peca nao esta no jogo). Precisa de janela. UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): bash tools/capture_t288.sh [neon|arvores|retrato|folhas|tudo]
#   neon    -> builds/capturas_t288_raw/neon/*.png (tools_dev/proposal_underglow_t288.gd)
#   arvores -> docs/capturas_t288/arvores_depois/ (model_sheet_t186.gd; o "antes" ja esta em arvores_antes/)
#   retrato -> docs/capturas_t288/retrato_depois.png (shot_bust_t288.gd)
#   folhas  -> docs/capturas_t288/folha_neon_*.png (make_compare_sheet.gd)
set -u
cd "$(dirname "$0")/.."
source tools/env.sh
ROOT="$(pwd -W 2>/dev/null || pwd)"
RAW="$ROOT/builds/capturas_t288_raw/neon"
DOC="$ROOT/docs/capturas_t288"
WHAT="${1:-tudo}"
mkdir -p "$RAW" "$DOC"

neon() {
  local B="$RAW/batch.txt"
  : > "$B"
  # 1) os 4 modelos no bau medio + cabine chata: lado de noite, roda de tras de perto de noite, lado de dia
  for m in tube:22e6ff dash:ff3d9a twin:3dff7a led:ffb020; do
    n="${m%%:*}"
    echo "--body=base --cab=chata --view=sk_side --night --ug=$m --label=${n}_noite --out=$RAW/m_${n}_lado_noite.png" >> "$B"
    echo "--body=base --cab=chata --view=sk_arch --night --ug=$m --label=${n}_perto --out=$RAW/m_${n}_perto_noite.png" >> "$B"
    echo "--body=base --cab=chata --view=sk_side --ug=$m --label=${n}_dia --out=$RAW/m_${n}_lado_dia.png" >> "$B"
  done
  # 2) a peca de hoje (passa por fora dos pneus) para comparar
  echo "--body=base --cab=chata --view=sk_side --night --ug=old --label=hoje_underglow_neon_dx --out=$RAW/m_old_lado_noite.png" >> "$B"
  echo "--body=base --cab=chata --view=sk_arch --night --ug=old --label=hoje_de_perto --out=$RAW/m_old_perto_noite.png" >> "$B"
  # 3) o neon continuo em 6 caminhoes (1, 2 e 3 eixos atras, Canter, tanque e cacamba): lado e roda de tras
  for bc in base:chata longo:curta leve:jac canter:jac tanker:flat_wide dump:americana; do
    b="${bc%%:*}"; c="${bc##*:}"
    echo "--body=$b --cab=$c --view=sk_side --night --ug=tube:22e6ff --label=${b}_${c} --out=$RAW/c_${b}_${c}_lado.png" >> "$B"
    echo "--body=$b --cab=$c --view=sk_arch --night --ug=led:ffb020 --label=${b}_${c}_LED --out=$RAW/c_${b}_${c}_perto.png" >> "$B"
  done
  # 4) com saia grande instalada (o neon fica por baixo da saia; a luz aparece no chao)
  echo "--body=base --cab=chata --parts=skirt_chrome --view=sk_side --night --ug=tube:22e6ff --label=com_saia --out=$RAW/s_saia_lado.png" >> "$B"
  echo "--body=base --cab=chata --parts=skirt_chrome --view=sk_low --night --ug=tube:22e6ff --label=com_saia_baixo --out=$RAW/s_saia_baixo.png" >> "$B"
  "$GODOT" --path game --resolution 960x540 -s res://tools_dev/proposal_underglow_t288.gd -- --batch="$B" 2>&1 \
    | grep -E "UG_T288|SCRIPT ERROR|Parse Error|^ERROR" | head -60
}

arvores() {
  "$GODOT" --path game --resolution 640x640 -s res://tools_dev/model_sheet_t186.gd -- --out="$DOC/arvores_depois" \
    --only=tree_leafy_c,tree_leafy_d,tree_leafy_e,tree_leafy_f 2>&1 | grep -E "FOTO|ERROR" | head
}

retrato() {
  "$GODOT" --path game -s res://tools_dev/shot_bust_t288.gd -- --out="$DOC/retrato_depois.png" 2>&1 | grep -E "BUST|ERROR"
}

folhas() {
  local S=res://tools_dev/make_compare_sheet.gd
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_neon_modelos.png" --cols=3 --w=640 \
    "$RAW"/m_tube_lado_noite.png "$RAW"/m_tube_perto_noite.png "$RAW"/m_tube_lado_dia.png \
    "$RAW"/m_dash_lado_noite.png "$RAW"/m_dash_perto_noite.png "$RAW"/m_dash_lado_dia.png \
    "$RAW"/m_twin_lado_noite.png "$RAW"/m_twin_perto_noite.png "$RAW"/m_twin_lado_dia.png \
    "$RAW"/m_led_lado_noite.png "$RAW"/m_led_perto_noite.png "$RAW"/m_led_lado_dia.png 2>&1 | grep -i error
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_neon_hoje_x_proposta.png" --cols=2 --w=800 \
    "$RAW"/m_old_lado_noite.png "$RAW"/m_tube_lado_noite.png "$RAW"/m_old_perto_noite.png "$RAW"/m_tube_perto_noite.png \
    "$RAW"/s_saia_lado.png "$RAW"/s_saia_baixo.png 2>&1 | grep -i error
  "$GODOT" --headless --path game -s $S -- --out="$DOC/folha_neon_caminhoes.png" --cols=2 --w=800 \
    "$RAW"/c_base_chata_lado.png "$RAW"/c_base_chata_perto.png "$RAW"/c_longo_curta_lado.png "$RAW"/c_longo_curta_perto.png \
    "$RAW"/c_leve_jac_lado.png "$RAW"/c_leve_jac_perto.png "$RAW"/c_canter_jac_lado.png "$RAW"/c_canter_jac_perto.png \
    "$RAW"/c_tanker_flat_wide_lado.png "$RAW"/c_tanker_flat_wide_perto.png \
    "$RAW"/c_dump_americana_lado.png "$RAW"/c_dump_americana_perto.png 2>&1 | grep -i error
  ls "$DOC"/folha_neon_*.png
}

case "$WHAT" in
  neon) neon ;;
  arvores) arvores ;;
  retrato) retrato ;;
  folhas) folhas ;;
  tudo) neon; arvores; retrato; folhas ;;
  *) echo "uso: bash tools/capture_t288.sh [neon|arvores|retrato|folhas|tudo]" ;;
esac
