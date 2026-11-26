#!/usr/bin/env bash
# T-314: prints do editor de rivais (PC 1920x1080): lista, ficha, os 3 niveis, comparacao com o meu caminhao, garagem do
# rival (modelo e pecas) e Opcoes > Avancado com o Modo Criador. Precisa de janela (sem --headless); UM processo por vez.
# Nada e gravado nos rivais (so abre e tira o print). Uso (raiz do projeto, Git Bash):
#   GODOT=... bash tools/capture_t314.sh [PASTA] [casos...]
#   casos: lista ficha niveis comparar garagem garagem_pecas opcoes (sem lista = todos). PASTA padrao: docs/capturas_t314
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t314}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=("$@")
[ ${#CASES[@]} -eq 0 ] && CASES=(lista ficha niveis comparar garagem garagem_pecas opcoes)
mkdir -p "$OUT"
ED="--creator --window=1920x1080 --shot-delay=3"
GA="--creator --shot-size=1920x1080 --shot-delay=6"
for C in "${CASES[@]}"; do
  SCENE=""
  case "$C" in
    lista)         ARGS="$ED --editor-select=rival_coast" ;;
    ficha)         ARGS="$ED --editor-select=boss_kanto_02" ;;
    niveis)        ARGS="$ED --editor-select=boss_kanto_02 --editor-view=levels" ;;
    comparar)      ARGS="$ED --editor-select=boss_kanto_02 --editor-view=compare" ;;
    garagem)       SCENE="res://scenes/creator/rival_garage.tscn"; ARGS="$GA --editor-select=boss_kanto_02 --editor-level=1" ;;
    garagem_pecas) SCENE="res://scenes/creator/rival_garage.tscn"; ARGS="$GA --editor-select=rival_coast --editor-level=2 --tab=parts --slot=visor" ;;
    opcoes)        ARGS="--window=1920x1080 --screen=options --options-tab=advanced --options-scroll=end --shot-delay=4" ;;
    *) echo "caso desconhecido: $C"; continue ;;
  esac
  rm -f "$OUT/$C.png"
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    "$GODOT" --path game $SCENE -- $ARGS --shot="$OUT/$C.png" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -3
    [ -f "$OUT/$C.png" ] && break
  done
  [ -f "$OUT/$C.png" ] && echo "ok $C" || echo "FALHOU $C"
done
echo "capturas em $OUT"
