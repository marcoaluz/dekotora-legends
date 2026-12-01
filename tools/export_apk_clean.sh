#!/usr/bin/env bash
# T-289/T-457: APK de teste (debug) numa copia LIMPA do commit atual (`git archive`, com os arquivos do LFS de verdade)
# + cache game/.godot (import rapido). Desde a T-457 a exportacao usa o GRADLE (o plugin do Google nativo precisa):
# o modelo de compilacao Android e instalado na copia, Min SDK 26 / Target SDK 36 valem como estao no preset.
# Confere tamanho, assinatura, pacote/SDK (aapt2), o plugin dentro do APK e os ponteiros do LFS.
# Uso (raiz do projeto, Git Bash): [APK_OUT=builds/x.apk] [APK_PRESET="Android Demo"] bash tools/export_apk_clean.sh [PASTA_DA_COPIA]
#   T-519: APK_PRESET escolhe o preset (padrao "Android" = jogo completo; "Android Demo" = demo, tag "demo").
#   padrao: copia em D:/DEV/tmp_claude/apk_<commit>; APK em builds/chrome-dynasty-teste-<AAAA-MM-DD>.apk
#   (se ja existir, o anterior vira <nome>_anterior.apk).
# So gera quando o Marco pedir (regra "APK so sob pedido"). A copia (~2 GB) fica no disco: apague com o OK do Marco.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
SDK=/d/DEV/android-tools/sdk
REV="$(git rev-parse --short HEAD)"
COPY="${1:-/d/DEV/tmp_claude/apk_$REV}"
OUT="$(pwd)/${APK_OUT:-builds/chrome-dynasty-teste-$(date +%F).apk}"
PRESET="${APK_PRESET:-Android}"
echo "preset: $PRESET"
# Gradle: cache e temporarios no D: (o C: do PC do Marco esta quase cheio).
export GRADLE_USER_HOME="D:/DEV/android-tools/gradle-home"
mkdir -p /d/DEV/tmp_claude/gradle_tmp
export TMP="D:/DEV/tmp_claude/gradle_tmp" TEMP="D:/DEV/tmp_claude/gradle_tmp"
if [ -n "$(git status --porcelain -- game android_plugins)" ]; then
  echo "AVISO: game/ ou android_plugins/ tem mudancas sem commit; o APK sai do commit $REV (sem elas)."
fi
mkdir -p "$COPY"
[ -z "$(ls -A "$COPY" 2>/dev/null)" ] || { echo "ERRO: $COPY nao esta vazia"; exit 1; }
git archive --format=tar HEAD game | tar -x -C "$COPY"
# T-459: o client_config.json (Supabase + Google) esta fora do Git; copia para a copia limpa para ir dentro do APK.
if [ -f game/data/account/client_config.json ]; then
  cp game/data/account/client_config.json "$COPY/game/data/account/client_config.json"
  echo "client_config.json copiado para a copia (vai dentro do APK)"
else
  echo "AVISO: game/data/account/client_config.json nao existe; o APK sai SEM Supabase/Google"
fi
PTR=$(grep -rl --include=*.ttf --include=*.mp3 --include=*.ogg --include=*.wav --include=*.blend "^version https://git-lfs" "$COPY/game" 2>/dev/null | wc -l || true)
echo "ponteiros do LFS na copia: $PTR (tem que ser 0)"
[ "$PTR" = "0" ] || { echo "ERRO: arquivos do LFS vieram como ponteiro"; exit 1; }
cp -r game/.godot "$COPY/game/.godot"
grep -E '^(package/unique_name|gradle_build/(use_gradle_build|min_sdk|target_sdk))' "$COPY/game/export_presets.cfg"
if [ -f "$OUT" ]; then
  PREV="${OUT%.apk}_anterior.apk"
  mv "$OUT" "$PREV"
  echo "APK anterior com o mesmo nome guardado em $PREV"
fi
"$GODOT" --headless --path "$COPY/game" --import > "$COPY/import.log" 2>&1 || true
"$GODOT" --headless --path "$COPY/game" --install-android-build-template --export-debug "$PRESET" "$OUT" \
  > "$COPY/export.log" 2>&1 || true
grep -E "ERROR|SCRIPT ERROR|FAILED|BUILD SUCCESSFUL|DONE" "$COPY/export.log" | tail -12 || true
[ -f "$OUT" ] || { echo "ERRO: o APK nao foi gerado (ver $COPY/export.log)"; exit 1; }
ls -l "$OUT"
BT=$(ls -d "$SDK"/build-tools/* | tail -1)
JAVA_HOME="$(ls -d /d/DEV/android-tools/jdk/* | head -1)" "$BT/apksigner.bat" verify --print-certs "$OUT" 2>&1 | head -3 || true
"$BT/aapt2.exe" dump badging "$OUT" 2>/dev/null | grep -i -E "^package:|sdkversion|native-code" || true
mkdir -p "$COPY/apk_dex" && unzip -o -q "$OUT" 'classes*.dex' -d "$COPY/apk_dex"
echo "plugin do Google nativo no APK (GdmGoogleSignIn / Credential Manager): $(grep -l -a 'GdmGoogleSignIn' "$COPY"/apk_dex/*.dex | wc -l) / $(grep -l -a 'androidx/credentials/CredentialManager' "$COPY"/apk_dex/*.dex | wc -l) dex"
sha256sum "$OUT"
mkdir -p "$COPY/apk_cfg" && unzip -o -q "$OUT" 'assets/data/account/client_config.json' -d "$COPY/apk_cfg" 2>/dev/null || true
echo "client_config.json dentro do APK: $(ls "$COPY"/apk_cfg/assets/data/account/client_config.json 2>/dev/null | wc -l) (1 = sim)"
echo "sb_secret_ dentro do APK (dex/assets de conta): $(unzip -p "$OUT" 'assets/data/account/*' 2>/dev/null | grep -a -c 'sb_secret_' || true) (0 = ok)"
echo "preset $PRESET  commit $REV  protocolo $(grep -oE 'const VERSION: int = [0-9]+' game/scripts/net/protocol.gd | grep -oE '[0-9]+$')"
# T-565: os dados dentro do APK tem que ser iguais aos do projeto
bash tools/check_export_data.sh "$COPY" "$OUT" || { echo "ERRO: os dados chegaram diferentes no APK: NAO USE este arquivo"; mv -f "$OUT" "$OUT.com-defeito"; exit 1; }
