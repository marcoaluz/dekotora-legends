#!/usr/bin/env bash
# T-289: APK de teste (debug) pelo procedimento da T-270, num script: copia LIMPA do commit atual (`git archive`, com os
# arquivos do LFS de verdade) + cache game/.godot (import rapido), "Min SDK"/"Target SDK" vazios SO na copia (Gradle
# desligado), exporta, confere (tamanho, assinatura, ponteiros do LFS) e guarda o APK anterior.
# Uso (raiz do projeto, Git Bash): bash tools/export_apk_clean.sh [PASTA_DA_COPIA] [SUFIXO_DO_APK_ANTERIOR]
#   padrao: D:/DEV/tmp_claude/apk_<commit> e builds/kaido-bakuso-debug_<commit anterior>.apk
# So gera quando o Marco pedir (regra "APK so sob pedido"). A copia (~1 GB) fica no disco: apague com o OK do Marco.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
SDK=/d/DEV/android-tools/sdk
REV="$(git rev-parse --short HEAD)"
COPY="${1:-/d/DEV/tmp_claude/apk_$REV}"
OLD_SUFFIX="${2:-}"
OUT="$(pwd)/builds/kaido-bakuso-debug.apk"
if [ -n "$(git status --porcelain -- game)" ]; then
  echo "AVISO: game/ tem mudancas sem commit; o APK sai do commit $REV (sem elas)."
fi
mkdir -p "$COPY"
[ -z "$(ls -A "$COPY" 2>/dev/null)" ] || { echo "ERRO: $COPY nao esta vazia"; exit 1; }
git archive --format=tar HEAD game | tar -x -C "$COPY"
PTR=$(grep -rl --include=*.ttf --include=*.mp3 --include=*.blend "^version https://git-lfs" "$COPY/game" 2>/dev/null | wc -l || true)
echo "ponteiros do LFS na copia: $PTR (tem que ser 0)"
[ "$PTR" = "0" ] || { echo "ERRO: arquivos do LFS vieram como ponteiro"; exit 1; }
cp -r game/.godot "$COPY/game/.godot"
sed -i 's/^gradle_build\/min_sdk=.*/gradle_build\/min_sdk=""/; s/^gradle_build\/target_sdk=.*/gradle_build\/target_sdk=""/' \
  "$COPY/game/export_presets.cfg"
grep -E '^gradle_build/(min|target)_sdk' "$COPY/game/export_presets.cfg"
if [ -f "$OUT" ]; then
  PREV="builds/kaido-bakuso-debug_${OLD_SUFFIX:-anterior}.apk"
  cp "$OUT" "$PREV"
  echo "APK anterior guardado em $PREV"
fi
"$GODOT" --headless --path "$COPY/game" --import > "$COPY/import.log" 2>&1 || true
"$GODOT" --headless --path "$COPY/game" --export-debug "Android" "$OUT" > "$COPY/export.log" 2>&1
grep -E "ERROR|SCRIPT ERROR|WARNING|DONE" "$COPY/export.log" | tail -8 || true
ls -l "$OUT"
BT=$(ls -d "$SDK"/build-tools/* | tail -1)
JAVA_HOME="$(ls -d /d/DEV/android-tools/jdk/* | head -1)" "$BT/apksigner.bat" verify --print-certs "$OUT" 2>&1 | head -3 || true
sha256sum "$OUT"
echo "commit $REV  protocolo $(grep -oE 'const VERSION: int = [0-9]+' game/scripts/net/protocol.gd | grep -oE '[0-9]+$')"
