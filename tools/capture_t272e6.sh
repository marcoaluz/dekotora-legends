#!/usr/bin/env bash
# T-272 etapa 6 (traseira e placas): prints ANTES e DEPOIS e folhas -> docs/capturas_t272_e6/.
# O "antes" roda o jogo de um worktree no commit anterior (padrão ../t272e6_antes, criado com
# `git worktree add --detach ../t272e6_antes a302ea2b` + cópia de game/.godot + `--import`), com este shot_t231.gd
# copiado para lá (as vistas rb_*/plate_* são desta etapa).
# Uso (raiz do projeto, Git Bash, com janela):
#   bash tools/capture_t272e6.sh [prints|folhas|tudo] [PASTA_GAME_ANTES] [PASTA_MEDIA_DO_DOCX]
# (PASTA_MEDIA_DO_DOCX = word/media do docs/Referencias/Ajustes nos caminhão.docx extraído; com ela sai a folha da imagem 10.)
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
ROOT="$(pwd -W)"
ANTES="${2:-$ROOT/../t272e6_antes/game}"
MEDIA="${3:-}"
RAW="$ROOT/builds/capturas_t272e6_raw"
OUT="$ROOT/docs/capturas_t272_e6"
mkdir -p "$RAW" "$OUT"
TRUCKS=("base chata" "leve jac" "longo curta" "graneleira americana" "canter canter" "alubox flat_wide" "tarp flat_quad"
        "pinkbox jac" "tanker chata" "dump americana")
FRONT=(plate_chrome_front plate_led_front plate_bulbs_front plate_wing_front)
REAR=(rear_plate_custom plate_led_rear plate_bulbs_rear plate_wing_rear)
STYLES=(dash bulb block neon)
P="--paint=#e9eef5"

batch_antes() {
  local f="$RAW/batch_antes.txt"
  : > "$f"
  for t in "${TRUCKS[@]}"; do
    read -r b c <<< "$t"
    for v in rb_side rb_34; do
      echo "--body=$b --cab=$c $P --parts= --view=$v --out=$RAW/antes_${b}_fab_$v.png" >> "$f"
      echo "--body=$b --cab=$c $P --parts=rb_torpedo --view=$v --out=$RAW/antes_${b}_torp_$v.png" >> "$f"
    done
    echo "--body=$b --cab=$c $P --parts=rb_basic --view=rb_34 --out=$RAW/antes_${b}_basic_rb_34.png" >> "$f"
  done
  echo "--body=base --cab=chata $P --parts=rb_torpedo --view=back34 --out=$RAW/antes_docx10.png" >> "$f"
  echo "$f"
}

batch_depois() {
  local f="$RAW/batch_depois.txt"
  : > "$f"
  local i=0
  for t in "${TRUCKS[@]}"; do
    read -r b c <<< "$t"
    for v in rb_side rb_34; do
      echo "--body=$b --cab=$c $P --parts= --view=$v --out=$RAW/depois_${b}_fab_$v.png" >> "$f"
      echo "--body=$b --cab=$c $P --parts=rb_torpedo --view=$v --out=$RAW/depois_${b}_torp_$v.png" >> "$f"
    done
    echo "--body=$b --cab=$c $P --parts=rb_basic --view=rb_34 --out=$RAW/depois_${b}_basic_rb_34.png" >> "$f"
    echo "--body=$b --cab=$c $P --parts= --view=rb_under --out=$RAW/depois_${b}_fab_rb_under.png" >> "$f"
    # placa de trás sem para-choque da oficina (pendurada / na barra de fábrica) e a da frente
    local r="${REAR[$((i % 4))]}" fr="${FRONT[$((i % 4))]}"
    echo "--body=$b --cab=$c $P --parts=$r,$fr --view=plate_close --out=$RAW/placa_${b}_tras.png" >> "$f"
    echo "--body=$b --cab=$c $P --parts=$r,$fr --view=plate_fclose --out=$RAW/placa_${b}_frente.png" >> "$f"
    i=$((i + 1))
  done
  # os 4 modelos de placa, frente e trás, dia e noite (médio + cara chata)
  for k in 0 1 2 3; do
    for n in "" "--night"; do
      local tag="dia"; [ -n "$n" ] && tag="noite"
      echo "--body=base --cab=chata $P --parts=${FRONT[$k]} --view=plate_fclose $n --out=$RAW/modelo_${FRONT[$k]}_$tag.png" >> "$f"
      echo "--body=base --cab=chata $P --parts=${REAR[$k]} --view=plate_close $n --out=$RAW/modelo_${REAR[$k]}_$tag.png" >> "$f"
    done
  done
  # placa na caixa da placa dos para-choques (e a caixa escura sem placa)
  echo "--body=base --cab=chata $P --parts=rb_torpedo --view=plate_close --out=$RAW/caixa_torp_sem.png" >> "$f"
  echo "--body=base --cab=chata $P --parts=rb_torpedo,plate_led_rear --view=plate_close --out=$RAW/caixa_torp_led.png" >> "$f"
  echo "--body=pinkbox --cab=jac $P --parts=rb_target,plate_bulbs_rear --view=plate_close --night --out=$RAW/caixa_alvo_bulbs.png" >> "$f"
  echo "--body=base --cab=jac $P --parts=fb_wrap_lamps,plate_wing_front --view=plate_fclose --out=$RAW/caixa_frente_wing.png" >> "$f"
  # contorno de LED da porta de trás: 4 modelos x 3 baús, de noite e de dia
  for t in "base chata" "pinkbox jac" "canter canter"; do
    read -r b c <<< "$t"
    for s in "${STYLES[@]}"; do
      echo "--body=$b --cab=$c $P --parts=boxlight_${s}_rear --view=back34 --night --out=$RAW/porta_${b}_${s}_noite.png" >> "$f"
      echo "--body=$b --cab=$c $P --parts=boxlight_${s}_rear --view=back34 --out=$RAW/porta_${b}_${s}_dia.png" >> "$f"
    done
  done
  echo "--body=base --cab=chata $P --parts=rb_torpedo,plate_led_rear,boxlight_bulb_rear --view=back34 --out=$RAW/depois_docx10.png" >> "$f"
  echo "$f"
}

shoot() {
  cp game/tools_dev/shot_t231.gd "$ANTES/tools_dev/shot_t231.gd"
  local fa fd
  fa="$(batch_antes)"
  fd="$(batch_depois)"
  "$GODOT" --path "$ANTES" --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$fa" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
  "$GODOT" --path game --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$fd" 2>&1 | grep -E "SCRIPT ERROR" | head -5 || true
}

sheet() {   # sheet SAIDA COLUNAS LARGURA arquivos...
  local out="$1" cols="$2" w="$3"
  shift 3
  "$BLENDER" -b --factory-startup -P tools/sheet_t264.py -- "$out" "$cols" "$w" "$@" > /dev/null 2>&1
}

sheets() {
  local r="$RAW" L=()
  # para-choque de fábrica: antes x depois (de lado e 3/4), 10 modelos
  for t in "${TRUCKS[@]}"; do read -r b c <<< "$t"
    L+=("$r/antes_${b}_fab_rb_side.png" "$r/depois_${b}_fab_rb_side.png" "$r/antes_${b}_fab_rb_34.png" "$r/depois_${b}_fab_rb_34.png"); done
  sheet "$OUT/folha_parachoque_fabrica_antes_depois.png" 4 360 "${L[@]}"
  L=(); for t in "${TRUCKS[@]}"; do read -r b c <<< "$t"
    L+=("$r/antes_${b}_torp_rb_side.png" "$r/depois_${b}_torp_rb_side.png" "$r/antes_${b}_torp_rb_34.png" "$r/depois_${b}_torp_rb_34.png"); done
  sheet "$OUT/folha_parachoque_comprado_antes_depois.png" 4 360 "${L[@]}"
  L=(); for t in "${TRUCKS[@]}"; do read -r b c <<< "$t"
    L+=("$r/antes_${b}_basic_rb_34.png" "$r/depois_${b}_basic_rb_34.png" "$r/depois_${b}_fab_rb_under.png"); done
  sheet "$OUT/folha_parachoque_classico_e_suportes.png" 3 400 "${L[@]}"
  L=(); for t in "${TRUCKS[@]}"; do read -r b c <<< "$t"; L+=("$r/placa_${b}_tras.png" "$r/placa_${b}_frente.png"); done
  sheet "$OUT/folha_placas_em_todos.png" 4 400 "${L[@]}"
  L=(); for k in 0 1 2 3; do L+=("$r/modelo_${FRONT[$k]}_dia.png" "$r/modelo_${FRONT[$k]}_noite.png" "$r/modelo_${REAR[$k]}_dia.png" "$r/modelo_${REAR[$k]}_noite.png"); done
  L+=("$r/caixa_torp_sem.png" "$r/caixa_torp_led.png" "$r/caixa_alvo_bulbs.png" "$r/caixa_frente_wing.png")
  sheet "$OUT/folha_placas_modelos.png" 4 400 "${L[@]}"
  L=(); for t in base pinkbox canter; do for s in "${STYLES[@]}"; do L+=("$r/porta_${t}_${s}_noite.png"); done; done
  for s in "${STYLES[@]}"; do L+=("$r/porta_base_${s}_dia.png"); done
  sheet "$OUT/folha_led_porta_de_tras.png" 4 400 "${L[@]}"
  if [ -n "$MEDIA" ]; then
    sheet "$OUT/docx_imagem10_antes_agora.png" 3 520 "$MEDIA/image10.png" "$r/antes_docx10.png" "$r/depois_docx10.png"
  else
    sheet "$OUT/docx_imagem10_antes_agora.png" 2 520 "$r/antes_docx10.png" "$r/depois_docx10.png"
  fi
  ls "$OUT"
}

case "$WHAT" in
  prints) shoot ;;
  folhas) sheets ;;
  *) shoot; sheets ;;
esac
