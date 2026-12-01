#!/usr/bin/env bash
# T-561: confere um AAB da Play sem instalar nada (bundletool 1.16 do cache do Gradle + JDK/SDK de D:\DEV\android-tools).
# Uso (Git Bash): bash tools/check_aab.sh ARQUIVO.aab [PASTA_DE_TRABALHO]
# Mostra: modulos e asset packs (tamanho comprimido no AAB), estimativa de DOWNLOAD da Play (bundletool get-size),
# manifesto (pacote, versionCode/Name, SDKs, depuravel, permissoes), plugin do Google no dex, arquivos proibidos
# (tests/, tools_dev/, editor de rivais, cinema, scripts em texto .gd), sb_secret_ e a assinatura do AAB.
set -euo pipefail
AAB="$1"
WORK="${2:-$(dirname "$AAB")}/check_aab_tmp"
SDK=/d/DEV/android-tools/sdk
JDK="$(ls -d /d/DEV/android-tools/jdk/*/ | head -1)"
JAVA="${JDK}bin/java.exe"
BT=$(ls -d "$SDK"/build-tools/* | tail -1)
G=/d/DEV/android-tools/gradle-home/caches/modules-2/files-2.1
CP=""
for a in com.android.tools.build/bundletool com.android.tools.build/aapt2-proto com.google.auto.value/auto-value-annotations \
    com.google.errorprone/error_prone_annotations/2.3.1 com.google.guava/guava com.google.guava/failureaccess \
    com.google.protobuf/protobuf-java com.google.protobuf/protobuf-java-util com.google.dagger/dagger javax.inject/javax.inject \
    org.bitbucket.b_c/jose4j org.slf4j/slf4j-api com.google.code.gson/gson/2.10.1; do
  for j in $(find "$G/$a" -name "*.jar" ! -name "*sources*" ! -name "*javadoc*" 2>/dev/null); do CP="$CP;$(cygpath -w "$j")"; done
done
bt() { "$JAVA" -cp "${CP:1}" com.android.tools.build.bundletool.BundleToolMain "$@"; }
mkdir -p "$WORK"
mb() { awk -v b="$1" 'BEGIN{printf "%.1f MB", b/1000000}'; }

echo "== AAB: $AAB  ($(mb "$(stat -c %s "$AAB")"), $(stat -c %s "$AAB") bytes)"
echo "== modulos (soma do tamanho COMPRIMIDO das entradas no AAB / sem comprimir)"
unzip -v "$AAB" | awk 'NR>3 && $8 ~ /\// {split($8,p,"/"); c[p[1]]+=$3; u[p[1]]+=$1}
  END{for (m in c) printf "   %-24s %9.1f MB comprimido  %9.1f MB sem comprimir\n", m, c[m]/1e6, u[m]/1e6}' | sort
echo "== estimativa de DOWNLOAD da Play (bundletool build-apks + get-size total; a Play Console mede o valor oficial)"
rm -f "$WORK/play.apks"
if bt build-apks --bundle="$(cygpath -w "$AAB")" --output="$(cygpath -w "$WORK/play.apks")" \
     --aapt2="$(cygpath -w "$BT/aapt2.exe")" > "$WORK/build_apks.log" 2>&1; then
  bt get-size total --apks="$(cygpath -w "$WORK/play.apks")" | sed 's/^/   /'
  bt get-size total --apks="$(cygpath -w "$WORK/play.apks")" --dimensions=SDK | sed 's/^/   por SDK: /' | head -6
  echo "   so o modulo base (o asset pack install-time = total - base):"
  bt get-size total --apks="$(cygpath -w "$WORK/play.apks")" --modules=base | sed 's/^/      /'
  echo "   APKs que o celular recebe (acima de 0,5 MB; os de idioma/densidade sao minusculos):"
  unzip -v "$WORK/play.apks" | awk 'NR>3 && $8 ~ /\.apk$/ && $3 > 500000 {printf "      %-50s %8.1f MB\n", $8, $3/1e6}'
else
  echo "   FALHOU (ver $WORK/build_apks.log)"; tail -5 "$WORK/build_apks.log" | sed 's/^/   /'
fi
echo "== manifesto do modulo base"
bt dump manifest --bundle="$(cygpath -w "$AAB")" > "$WORK/manifest.xml" 2>/dev/null || true
grep -o -E '(package|android:versionCode|android:versionName|android:minSdkVersion|android:targetSdkVersion|android:debuggable|android:isGame|android:extractNativeLibs)="[^"]*"' "$WORK/manifest.xml" | sort -u | sed 's/^/   /'
echo "   depuravel: $(grep -c 'android:debuggable="true"' "$WORK/manifest.xml" || true) (0 = nao)"
echo "   permissoes:"; grep -o -E 'uses-permission[^>]*android:name="[^"]*"' "$WORK/manifest.xml" | grep -o -E 'name="[^"]*"' | sed 's/^/      /'
echo "== plugin do Google nativo (dex do modulo base)"
rm -rf "$WORK/dex" && mkdir -p "$WORK/dex" && unzip -o -q "$AAB" 'base/dex/*.dex' -d "$WORK/dex"
echo "   GdmGoogleSignIn: $(grep -l -a 'GdmGoogleSignIn' "$WORK"/dex/base/dex/*.dex | wc -l) dex / CredentialManager: $(grep -l -a 'androidx/credentials/CredentialManager' "$WORK"/dex/base/dex/*.dex | wc -l) dex (1+ = presente)"
echo "   bibliotecas nativas: $(unzip -Z1 "$AAB" | grep -E '^base/lib/' | tr '\n' ' ')"
echo "== conteudo"
unzip -Z1 "$AAB" > "$WORK/list.txt"
echo "   arquivos: $(wc -l < "$WORK/list.txt")  (asset pack install-time: $(grep -c '^assetPackInstallTime/' "$WORK/list.txt" || true), base/assets: $(grep -c '^base/assets/' "$WORK/list.txt" || true))"
for pat in '/assets/tests/' '/assets/tools_dev/' '/assets/scenes/creator/' '/assets/scripts/creator/' '/assets/scripts/cinema/' 'make_splash_t300' 'props_view_t392' 'gdm_google_sign_in/bin'; do
  echo "   $pat: $(grep -c -F "$pat" "$WORK/list.txt" || true) (0 = ok)"
done
echo "   scripts em texto (.gd): $(grep -c -E '\.gd$' "$WORK/list.txt" || true) (0 = ok)  compilados (.gdc): $(grep -c -E '\.gdc$' "$WORK/list.txt" || true)"
echo "   client_config.json: $(grep -c 'assets/data/account/client_config.json' "$WORK/list.txt" || true) (1 = dentro)"
echo "   sb_secret_ em QUALQUER arquivo do AAB: $(unzip -p "$AAB" | grep -a -c 'sb_secret_' || true) (0 = ok)"
PB=$(grep -E 'assets/project.binary$' "$WORK/list.txt" | head -1)
echo "   tag demo no project.binary ($PB): $(unzip -p "$AAB" "$PB" | grep -a -c 'demo' || true) (1+ = demo)"
echo "== assinatura do AAB"
echo "   $("${JDK}bin/jarsigner.exe" -verify "$AAB" 2>&1 | grep -a -E 'jar verified|not signed|unsigned' | head -1) (chave propria sem autoridade certificadora: aviso de 'certificate chain' e normal)"
echo "   biblioteca nativa alinhada em 16 KB: $(unzip -p "$AAB" base/lib/arm64-v8a/libgodot_android.so | python -I -c "import struct,sys;d=sys.stdin.buffer.read();o=struct.unpack_from('<Q',d,32)[0];e,n=struct.unpack_from('<HH',d,54);print(all(struct.unpack_from('<Q',d,o+i*e+48)[0]>=16384 for i in range(n) if struct.unpack_from('<I',d,o+i*e)[0]==1))") (True = ok)"
