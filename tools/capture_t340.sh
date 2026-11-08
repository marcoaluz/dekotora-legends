#!/usr/bin/env bash
# T-340: modo das luzes (fixas/sequencial/alternado/respirando) na FICHA DE CADA PECA com luz (a secao LUZES da
# decoracao saiu) e o neon de chao com cor e modo. Prints da garagem (perfil de demonstracao, nunca o real).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t340.sh [PASTA] [1600x900 1200x540 ...]
# Saida: PASTA (padrao docs/capturas_t340)/<tamanho>_<caso>.png; os sequenciais tambem <caso>_1..6.png (0,22 s entre
# eles: a onda correndo), faixas faixa_*.png (o chao dos 6 quadros empilhado) e folhas folha_*.png.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
OUT="${1:-docs/capturas_t340}"
shift || true
SIZES=("$@")
[ ${#SIZES[@]} -eq 0 ] && SIZES=(1600x900 1200x540)
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -W)"
BASE="--demo --noparts --cab=chata --tab=parts"

shot() {   # shot TAMANHO NOME args...
  local size="$1" name="$2"
  shift 2
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $BASE --shot-size="$size" "$@" --shot="$OUT/${size}_${name}.png" > /dev/null 2>&1 || true
  [ -f "$OUT/${size}_${name}.png" ] && echo "ok  ${size}_${name}.png" || echo "FALTOU ${size}_${name}.png"
}

for s in "${SIZES[@]}"; do
  # Ficha de uma peca com luz: Deque LED, cor dos LEDs + MODO DAS LUZES (sequencial escolhido)
  shot "$s" ficha_deque_modo --parts=deck_led_box --slot=andon --part-mode=deck_led_box:sequential --right-scroll=end
  # Neon de chao original: cor do neon (agora troca) + modo, rosa sequencial
  shot "$s" ficha_neon_chao_original --parts=underglow_neon_dx --slot=underglow \
    --part-light=underglow_neon_dx:neon:rosa --part-mode=underglow_neon_dx:sequential --right-scroll=end
  # Neon de chao de 2 linhas: verde alternado
  shot "$s" ficha_neon_chao_2linhas --parts=underglow_twin --slot=underglow \
    --part-light=underglow_twin:neon:verde --part-mode=underglow_twin:alternate --right-scroll=end
  # Secao DECORACAO sem LUZES (lista de subcategorias)
  shot "$s" decoracao_sem_luzes --parts=deck_led_box --slot=andon
done

# Neon de chao em cores e modos diferentes, de lado, sem a interface (so 1600x900), com a onda em 6 quadros
S=1600x900
seq() {    # seq NOME args...
  local name="$1"
  shift
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $BASE --shot-size="$S" --hideui --view=side --zoom=0.55 "$@" \
    --shot-seq=6:220 --shot="$OUT/${S}_${name}.png" > /dev/null 2>&1 || true
  [ -f "$OUT/${S}_${name}_6.png" ] && echo "ok  ${S}_${name}_1..6.png" || echo "FALTOU ${S}_${name}_*.png"
  # faixa do chao (embaixo do caminhao) dos 6 quadros empilhados: a onda andando de uma linha para a outra
  local F=()
  for k in 1 2 3 4 5 6; do F+=("$OUT/${S}_${name}_${k}.png"); done
  "$GODOT" --headless --path game -s res://tools_dev/crop_frames_t340.gd -- "$OUT/faixa_${name}.png" 0 540 1200 160 1 "${F[@]}" \
    > /dev/null 2>&1 || true
}
seq neon_tubo_rosa_sequencial --parts=underglow_tube --part-light=underglow_tube:neon:rosa --part-mode=underglow_tube:sequential
seq neon_original_ciano_sequencial --parts=underglow_neon_dx --part-mode=underglow_neon_dx:sequential
seq neon_led_ambar_alternado --parts=underglow_led --part-light=underglow_led:led:ambar --part-mode=underglow_led:alternate
seq neon_tracejado_violeta_respirando --parts=underglow_dash --part-light=underglow_dash:neon:violeta --part-mode=underglow_dash:breathing
seq neon_2linhas_verde_fixo --parts=underglow_twin --part-light=underglow_twin:neon:verde

# Folhas: a sequencia do tubo (6 quadros) e as 5 pecas lado a lado (1o quadro de cada)
P="$OUT/${S}_neon_tubo_rosa_sequencial"
"$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/folha_sequencial_tubo_rosa.png" \
  --cols=3 --w=640 "${P}_1.png" "${P}_2.png" "${P}_3.png" "${P}_4.png" "${P}_5.png" "${P}_6.png" > /dev/null 2>&1 || true
L=()
for n in neon_tubo_rosa_sequencial neon_original_ciano_sequencial neon_led_ambar_alternado neon_tracejado_violeta_respirando neon_2linhas_verde_fixo; do
  L+=("$OUT/${S}_${n}_1.png")
done
"$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/folha_neon_cores_modos.png" \
  --cols=2 --w=800 "${L[@]}" > /dev/null 2>&1 || true
ls "$OUT"/folha_*.png 2>/dev/null || echo "FALTOU folhas"
