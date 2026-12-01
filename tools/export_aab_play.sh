#!/usr/bin/env bash
# T-561: AAB RELEASE da DEMO para a Google Play (preset "Android Demo AAB": tag "demo", com.gdm.chromedynasty, arm64,
# Min SDK 26 / Target SDK 36), assinado com a CHAVE DE ENVIO, numa copia LIMPA do commit atual (como export_apk_clean.sh).
#
# O MARCO NAO RODA ESTE ARQUIVO DIRETO: rode tools/export_aab_play.ps1 numa janela do PowerShell SUA. O .ps1 pede a senha
# sem mostrar e entrega a chave a este script SO por variaveis de ambiente do processo (lidas pelo Godot 4.7.2):
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH / _USER (alias) / _PASSWORD
# Este script nunca imprime nem grava a senha. O Godot a passa ao Gradle na linha de comando (-Prelease_keystore_password),
# visivel so para programas do seu usuario enquanto o Gradle roda; o export.log normal (sem --verbose) nao a mostra
# (conferido abaixo: se aparecer, as linhas sao apagadas do log).
#
# Opcionais: AAB_OUT=caminho.aab  AAB_VERSION_CODE=N (muda version/code SO na copia)  AAB_COPY=pasta_vazia
# Saida padrao: builds/play/chrome-dynasty-demo-v<code>-<commit>.aab (+ .txt com o relatorio das conferencias).
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
PRESET="Android Demo AAB"
SDK=/d/DEV/android-tools/sdk
JDK="$(ls -d /d/DEV/android-tools/jdk/*/ | head -1)"
JAVA="${JDK}bin/java.exe"
KEYTOOL="${JDK}bin/keytool.exe"
BT=$(ls -d "$SDK"/build-tools/* | tail -1)
G=/d/DEV/android-tools/gradle-home/caches/modules-2/files-2.1

for v in GODOT_ANDROID_KEYSTORE_RELEASE_PATH GODOT_ANDROID_KEYSTORE_RELEASE_USER GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD; do
  [ -n "${!v:-}" ] || { echo "ERRO: $v vazia. Rode tools/export_aab_play.ps1 (ele pede a senha)."; exit 1; }
done
KS="$GODOT_ANDROID_KEYSTORE_RELEASE_PATH"
[ -f "$KS" ] || { echo "ERRO: chave nao encontrada: $KS"; exit 1; }
case "$(cygpath -u "$KS" 2>/dev/null || echo "$KS")" in
  "$(pwd)"/*) echo "ERRO: a chave nao pode ficar dentro do projeto"; exit 1 ;;
esac

# 1) Senha e apelido certos ANTES de gastar 10+ minutos (keytool le a senha da variavel: nada na linha de comando).
if ! "$KEYTOOL" -list -keystore "$KS" -storetype PKCS12 -alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
     -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD > /dev/null 2>&1; then
  echo "ERRO: senha errada ou apelido '$GODOT_ANDROID_KEYSTORE_RELEASE_USER' nao existe na chave. Nada foi gerado."
  exit 2
fi
echo "chave e senha conferidas (apelido $GODOT_ANDROID_KEYSTORE_RELEASE_USER)"

REV="$(git rev-parse --short HEAD)"
COPY="${AAB_COPY:-/d/DEV/tmp_claude/aab_${REV}_$(date +%H%M%S)}"
SEC=$(grep -n "^name=\"$PRESET\"" game/export_presets.cfg | head -1 | cut -d: -f1)
[ -n "$SEC" ] || { echo "ERRO: preset '$PRESET' nao existe em game/export_presets.cfg"; exit 1; }
PNUM=$(head -n "$SEC" game/export_presets.cfg | grep -oE '^\[preset\.[0-9]+\]' | tail -1 | grep -oE '[0-9]+')
CODE_IN_GIT=$(git show HEAD:game/export_presets.cfg | awk -v s="[preset.$PNUM.options]" '$0==s{f=1;next} /^\[/{f=0} f&&/^version\/code=/{sub(/.*=/,"");print}')
[ -n "$CODE_IN_GIT" ] || { echo "ERRO: o preset '$PRESET' nao esta no commit $REV (faca o commit antes)"; exit 1; }
CODE="${AAB_VERSION_CODE:-$CODE_IN_GIT}"
[[ "$CODE" =~ ^[1-9][0-9]*$ ]] || { echo "ERRO: version code invalido: $CODE"; exit 1; }
OUT="${AAB_OUT:-builds/play/chrome-dynasty-demo-v${CODE}-${REV}.aab}"
case "$OUT" in /*|[A-Za-z]:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
REPORT="${OUT%.aab}.txt"
mkdir -p "$(dirname "$OUT")"
[ ! -e "$OUT" ] || { echo "ERRO: $OUT ja existe (nao sobrescrevo). Mude o version code ou apague o antigo."; exit 1; }
echo "preset: $PRESET  commit: $REV  version code: $CODE  saida: $OUT"
if [ -n "$(git status --porcelain -- game android_plugins)" ]; then
  echo "AVISO: game/ ou android_plugins/ tem mudancas sem commit; o AAB sai do commit $REV (sem elas)."
fi

# 2) Copia limpa do commit (+ client_config.json, que fica fora do Git, + cache .godot para importar rapido).
export GRADLE_USER_HOME="D:/DEV/android-tools/gradle-home"
export GRADLE_OPTS="-Dorg.gradle.daemon=false"           # nenhum Gradle fica rodando (com a senha) depois do export
mkdir -p /d/DEV/tmp_claude/gradle_tmp
export TMP="D:/DEV/tmp_claude/gradle_tmp" TEMP="D:/DEV/tmp_claude/gradle_tmp"
mkdir -p "$COPY"
[ -z "$(ls -A "$COPY" 2>/dev/null)" ] || { echo "ERRO: $COPY nao esta vazia"; exit 1; }
echo "copia limpa: $COPY"
git archive --format=tar HEAD game | tar -x -C "$COPY"
if [ -f game/data/account/client_config.json ]; then
  cp game/data/account/client_config.json "$COPY/game/data/account/client_config.json"
else
  echo "AVISO: game/data/account/client_config.json nao existe; o AAB sai SEM Supabase/Google"
fi
PTR=$(grep -rl --include=*.ttf --include=*.mp3 --include=*.ogg --include=*.wav --include=*.blend "^version https://git-lfs" "$COPY/game" 2>/dev/null | wc -l || true)
[ "$PTR" = "0" ] || { echo "ERRO: $PTR arquivos do LFS vieram como ponteiro"; exit 1; }
cp -r game/.godot "$COPY/game/.godot"
rm -f "$COPY/game/.godot/export_credentials.cfg"          # nunca levar credenciais do editor para a copia
if [ "$CODE" != "$CODE_IN_GIT" ]; then
  awk -v s="[preset.$PNUM.options]" -v c="$CODE" '$0==s{f=1} /^\[/&&$0!=s{f=0} f&&/^version\/code=/{$0="version/code=" c} {print}' \
    "$COPY/game/export_presets.cfg" > "$COPY/export_presets.tmp" && mv "$COPY/export_presets.tmp" "$COPY/game/export_presets.cfg"
  echo "version code $CODE so na copia (no Git continua $CODE_IN_GIT)"
fi

# 3) Importar e exportar (release). Nunca use --verbose aqui: o modo verboso mostra o comando do Gradle com a senha.
echo "importando (alguns minutos)..."
"$GODOT" --headless --path "$COPY/game" --import > "$COPY/import.log" 2>&1 || true
echo "exportando o AAB (10 a 30 minutos)..."
"$GODOT" --headless --path "$COPY/game" --install-android-build-template --export-release "$PRESET" "$OUT" \
  > "$COPY/export.log" 2>&1 || true
LEAK=$(grep -c -F -f <(printf '%s\n' "$GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD") "$COPY/export.log" || true)
if [ "$LEAK" != "0" ]; then
  grep -v -F -f <(printf '%s\n' "$GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD") "$COPY/export.log" > "$COPY/export.tmp" || true
  mv "$COPY/export.tmp" "$COPY/export.log"
  echo "AVISO: $LEAK linhas do export.log tinham a senha e foram apagadas do log"
fi
grep -E "ERROR|SCRIPT ERROR|FAILED|BUILD SUCCESSFUL" "$COPY/export.log" | tail -12 || true
[ -f "$OUT" ] || { echo "ERRO: o AAB nao foi gerado (ver $COPY/export.log)"; exit 1; }

# T-565: todos os data/*.tres tem que chegar ao AAB iguais ao projeto (a exportacao ja esvaziou listas: a demo abria o
# jogo inteiro). Diferente = o AAB e RECUSADO: renomeado para .aab.recusado (a Play Console nao o aceita assim).
echo "conferindo os dados do jogo dentro do AAB (T-565)..."
if ! bash tools/check_export_data.sh "$COPY" "$OUT" | tee "$COPY/check_data.txt"; then
  mv "$OUT" "$OUT.recusado"
  echo "ERRO: os dados dentro do AAB sao diferentes dos do projeto. AAB RECUSADO: $OUT.recusado (NAO envie)."
  exit 3
fi

# 4) Conferencias (tudo vai tambem para o relatorio .txt ao lado do AAB).
bash tools/check_aab.sh "$OUT" "$COPY" | tee "$REPORT"
{
  echo "commit $REV  preset $PRESET  version code $CODE  protocolo $(grep -oE 'const VERSION: int = [0-9]+' game/scripts/net/protocol.gd | grep -oE '[0-9]+$')"
  echo "assinatura (chave de envio):"
  "$KEYTOOL" -printcert -jarfile "$OUT" 2>/dev/null | grep -a -E "Owner|Propriet|SHA1|SHA256" | head -4 || true
} | tee -a "$REPORT"
echo "PRONTO: $OUT"
echo "relatorio: $REPORT"
echo "copia limpa (pode apagar): $COPY"
