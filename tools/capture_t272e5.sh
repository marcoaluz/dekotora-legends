#!/usr/bin/env bash
# T-272 etapa 5 (rodas deformando girando): sequências de quadros com a roda girando, ANTES e DEPOIS, e folhas
# -> docs/capturas_t272_e5/. O "antes" roda o jogo de um worktree no commit anterior à correção (padrão ../t272e5_antes,
# criado com `git worktree add --detach ../t272e5_antes 65af07c4` + cópia de game/.godot + `--import`), com este
# shot_t231.gd copiado para lá (a opção --spin é desta etapa).
# Uso (raiz do projeto, Git Bash, com janela): bash tools/capture_t272e5.sh [prints|folhas|tudo] [PASTA_GAME_ANTES]
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
ANTES="${2:-$ROOT/../t272e5_antes/game}"
RAW="$ROOT/builds/capturas_t272e5_raw"
OUT="$ROOT/docs/capturas_t272_e5"
mkdir -p "$RAW" "$OUT"
# caso: "nome corpo cabine peça vista" (peça "-" = só o pneu de fábrica)
CASES=("jac_tanque tanker jac hub_star_gold wheels_rear"
       "jac_frente base jac jac_steel_rims wheel_front"
       "canter canter canter jac_steel_rims wheels_rear"
       "cacamba_curta dump curta hub_led_ring wheels_rear"
       "medio_chata base chata fumi_sport_rims wheel_front"
       "jac_fabrica base jac - wheels_rear")
ANGLES=(0 12 24 36 48 60)

batch() {   # batch ETAPA -> arquivo do lote
  local tag="$1" f="$RAW/batch_$1.txt"
  : > "$f"
  for c in "${CASES[@]}"; do
    read -r name body cab part view <<< "$c"
    local p="--parts="
    [ "$part" != "-" ] && p="--parts=$part"
    for a in "${ANGLES[@]}"; do
      echo "--body=$body --cab=$cab --paint=#e9eef5 $p --view=$view --spin=$a --out=$RAW/${tag}_${name}_$(printf %02d "$a").png" >> "$f"
    done
  done
  echo "$f"
}

shoot() {
  cp game/tools_dev/shot_t231.gd "$ANTES/tools_dev/shot_t231.gd"
  "$GODOT" --path "$ANTES" --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$(batch antes)" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
  (cd "$ANTES/.." && git checkout -- game/tools_dev/shot_t231.gd)
  "$GODOT" --path game --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$(batch depois)" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

sheets() {
  local all=()
  for c in "${CASES[@]}"; do
    read -r name _ <<< "$c"
    local row=()
    for tag in antes depois; do
      local L=()
      for a in "${ANGLES[@]}"; do L+=("$RAW/${tag}_${name}_$(printf %02d "$a").png"); done
      "$BLENDER" -b --factory-startup -P tools/frames_t272e5.py -- "$RAW/${tag}_${name}_rastro.png" "${L[@]}" > /dev/null 2>&1
      row+=("${L[@]}" "$RAW/${tag}_${name}_rastro.png")
    done
    # 2 linhas (antes / depois) x 6 quadros + o rastro (média dos quadros)
    "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$OUT/girando_${name}.png" 7 300 "${row[@]}" > /dev/null 2>&1
    all+=("$RAW/antes_${name}_rastro.png" "$RAW/depois_${name}_rastro.png")
  done
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$OUT/rastros_antes_depois.png" 2 480 "${all[@]}" > /dev/null 2>&1
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  folhas) sheets ;;
  *) shoot; sheets ;;
esac
