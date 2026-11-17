#!/usr/bin/env bash
# T-457: compila o plugin Android do "Entrar com Google" nativo (android_plugins/gdm_google_sign_in, Java) e copia o
# .aar para game/addons/gdm_google_sign_in/bin/. So precisa rodar de novo quando o Java mudar (o .aar fica no Git).
# Usa o JDK 17 e o Android SDK de D:\DEV\android-tools; o Gradle baixa o que falta na 1a vez (internet).
# Uso (raiz do projeto, Git Bash): bash tools/build_google_signin_plugin.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
export JAVA_HOME="$(ls -d /d/DEV/android-tools/jdk/* | head -1)"
export ANDROID_HOME=/d/DEV/android-tools/sdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
# Cache do Gradle no D: (o C: do PC do Marco esta quase cheio).
export GRADLE_USER_HOME="D:/DEV/android-tools/gradle-home"
cd android_plugins/gdm_google_sign_in
./gradlew --no-daemon -q assembleRelease
AAR=build/outputs/aar/gdm_google_sign_in-release.aar
[ -f "$AAR" ] || { echo "ERRO: $AAR nao foi gerado"; exit 1; }
mkdir -p "$ROOT/game/addons/gdm_google_sign_in/bin"
cp "$AAR" "$ROOT/game/addons/gdm_google_sign_in/bin/gdm-google-sign-in.aar"
ls -l "$ROOT/game/addons/gdm_google_sign_in/bin/gdm-google-sign-in.aar"
echo "PLUGIN_T457: OK"
