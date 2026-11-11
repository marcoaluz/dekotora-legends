#!/usr/bin/env bash
# T-338: o 2o nivel do deque (outro deque em cima do deque) saiu da ficha do Deque frontal e foi para a lista da
# Segunda parte do teto, junto dos baus/cilindros. Prints da garagem (perfil de demonstracao, nunca o real).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t338.sh [PASTA] [1600x900 1200x540 ...]
# Saida: PASTA (padrao docs/capturas_t338)/<tamanho>_<caso>.png
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
OUT="${1:-docs/capturas_t338}"
shift || true
SIZES=("$@")
[ ${#SIZES[@]} -eq 0 ] && SIZES=(1600x900 1200x540)
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -W)"
BASE="--demo --cab=chata --tab=parts"

shot() {   # shot TAMANHO NOME args...
  local size="$1" name="$2"
  shift 2
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $BASE --shot-size="$size" "$@" --shot="$OUT/${size}_${name}.png" > /dev/null 2>&1 || true
  [ -f "$OUT/${size}_${name}.png" ] && echo "ok  ${size}_${name}.png" || echo "FALTOU ${size}_${name}.png"
}

for s in "${SIZES[@]}"; do
  # Deque frontal: so a ficha do deque (os deques do 2o nivel nao ficam aqui desde a T-352; sao cartoes da lista Segunda parte do teto)
  shot "$s" deque_frontal --parts=deck_pods_round --top=deck_led_box --slot=andon
  shot "$s" deque_frontal_fim_da_ficha --parts=deck_pods_round --top=deck_led_box --slot=andon --right-scroll=300
  # Segunda parte do teto: baus/cilindros + os deques como cartoes normais da lista (um deque em cima, aceso, e os outros)
  shot "$s" segunda_parte_com_deque_em_cima --parts=deck_pods_round --top=deck_led_box --slot=roof_box
  shot "$s" segunda_parte_com_deque_em_cima_lista --parts=deck_pods_round --top=deck_led_box --slot=roof_box --left-scroll=235
  # so o deque de canhoes: as opcoes para comprar
  shot "$s" segunda_parte_opcoes --parts=deck_pods_round --slot=roof_box --left-scroll=235
  # bau de teto instalado: o deque aparece como cartao normal da lista; instalar o deque tira o bau (botoes PÔR EM CIMA / TIRAR DE CIMA nao existem mais desde a T-352)
  shot "$s" segunda_parte_bau_instalado --parts=deck_pods_round,roofbox_led --slot=roof_box --left-scroll=235
  # sem deque: dica para instalar um deque frontal
  shot "$s" segunda_parte_sem_deque --noparts --slot=roof_box --left-scroll=end
done
