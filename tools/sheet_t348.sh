#!/usr/bin/env bash
# T-348: folhas antes | depois do interior (esquerda = antes, direita = depois). Usa docs/capturas_t348/antes e /depois.
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/sheet_t348.sh [PASTA]
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
D="${1:-docs/capturas_t348}"
case "$D" in /*|?:*) ;; *) D="$(pwd)/$D" ;; esac
sheet() {
  local out="$1"; shift
  local args=()
  for c in "$@"; do
    [ -f "$D/antes/$c.png" ] && [ -f "$D/depois/$c.png" ] && args+=("$D/antes/$c.png" "$D/depois/$c.png")
  done
  [ ${#args[@]} -eq 0 ] && return
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$D/$out" --cols=2 --w=800 "${args[@]}" \
      2>&1 | grep -E "ERROR|SCRIPT" | head -3
  echo "folha $D/$out"
}
sheet folha_pc_dia.png pc_chata_fab_dia pc_americana_fab_dia pc_flat_wide_fab_dia pc_canter_fab_dia pc_jac_fab_dia pc_flat_quad_fab_dia
sheet folha_pc_noite.png pc_chata_fab_noite pc_americana_fab_noite pc_flat_wide_fab_noite pc_curta_fab_noite
sheet folha_pc_pecas_e_olhar.png pc_chata_capitone_noite pc_chata_cortina_dia pc_jac_lustre_noite pc_chata_fab_dia_esq pc_chata_fab_dia_dir
sheet folha_celular.png cel_chata_fab_dia cel_chata_fab_noite cel_americana_fab_dia cel_flat_wide_fab_noite cel_canter_capitone_dia baixa_chata_fab_dia
