#!/usr/bin/env bash
# T-532: versao Windows (release) numa copia LIMPA do commit atual e, se o Inno Setup 6 estiver instalado, o
# instalador ChromeDynasty-Setup.exe (o arquivo que vai para o GitHub Releases).
# Uso (raiz do projeto, Git Bash): [WIN_PRESET=Windows|"Windows Demo"] bash tools/build_windows_installer.sh [PASTA_DA_COPIA]
#   padrao: copia em D:/DEV/tmp_claude/win_<commit>; saida em builds/windows/
# Inno Setup (gratis): https://jrsoftware.org/isdl.php  ou aponte a variavel ISCC para o ISCC.exe.
# A copia (~2 GB) fica no disco: apague com o OK do Marco.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
source tools/env.sh
REV="$(git rev-parse --short HEAD)"
COPY="${1:-/d/DEV/tmp_claude/win_$REV}"
PRESET="${WIN_PRESET:-Windows}"
# T-557: o preset "Windows Demo" (tag demo) sai numa pasta propria, com instalador proprio
if [[ "$PRESET" == *Demo* ]]; then
  OUTDIR="$ROOT/builds/windows/demo"; NAME="ChromeDynasty-Demo"; ISS_DEMO="/DDemo=1"
else
  OUTDIR="$ROOT/builds/windows"; NAME="ChromeDynasty"; ISS_DEMO="/DDemo=0"
fi
EXE="$OUTDIR/$NAME.exe"
VERSION="$(sed -n 's/^config\/version="\(.*\)"/\1/p' game/project.godot)"
echo "preset: $PRESET  versao: $VERSION  commit: $REV"
# temporarios no D: (o C: do PC do Marco esta quase cheio)
mkdir -p /d/DEV/tmp_claude/win_tmp "$OUTDIR"
export TMP="D:/DEV/tmp_claude/win_tmp" TEMP="D:/DEV/tmp_claude/win_tmp"
if [ -n "$(git status --porcelain -- game)" ]; then
  echo "AVISO: game/ tem mudancas sem commit; o jogo sai do commit $REV (sem elas)."
fi
mkdir -p "$COPY"
[ -z "$(ls -A "$COPY" 2>/dev/null)" ] || { echo "ERRO: $COPY nao esta vazia"; exit 1; }
git archive --format=tar HEAD game | tar -x -C "$COPY"
# o client_config.json (Supabase + Google) esta fora do Git; sem ele o jogo sai sem login
if [ -f game/data/account/client_config.json ]; then
  cp game/data/account/client_config.json "$COPY/game/data/account/client_config.json"
  grep -q 'sb_secret_' "$COPY/game/data/account/client_config.json" && { echo "ERRO: chave SECRETA no client_config.json"; exit 1; }
  echo "client_config.json copiado (login ligado)"
else
  echo "AVISO: game/data/account/client_config.json nao existe; o jogo sai SEM login"
fi
PTR=$(grep -rl --include=*.ttf --include=*.mp3 --include=*.ogg --include=*.wav --include=*.blend "^version https://git-lfs" "$COPY/game" 2>/dev/null | wc -l || true)
[ "$PTR" = "0" ] || { echo "ERRO: arquivos do LFS vieram como ponteiro ($PTR)"; exit 1; }
cp -r game/.godot "$COPY/game/.godot"
rm -f "$EXE"
"$GODOT" --headless --path "$COPY/game" --import > "$COPY/import.log" 2>&1 || true
"$GODOT" --headless --path "$COPY/game" --export-release "$PRESET" "$EXE" > "$COPY/export.log" 2>&1 || true
grep -E "ERROR|SCRIPT ERROR|FAILED" "$COPY/export.log" | tail -12 || true
[ -f "$EXE" ] || { echo "ERRO: o .exe nao foi gerado (ver $COPY/export.log)"; exit 1; }
ls -l "$EXE"
sha256sum "$EXE"
# T-565: sem isto o instalador nao sai
bash "$ROOT/tools/check_export_data.sh" "$COPY" "$EXE" || { echo "ERRO: os dados chegaram diferentes no pacote"; rm -f "$OUTDIR/$NAME-Setup.exe"; exit 1; }

ISCC="${ISCC:-}"
if [ -z "$ISCC" ]; then
  for c in "/c/Program Files (x86)/Inno Setup 6/ISCC.exe" "/c/Program Files/Inno Setup 6/ISCC.exe" \
           "$(cygpath -u "${LOCALAPPDATA:-C:/}")/Programs/Inno Setup 6/ISCC.exe" "/d/DEV/Inno Setup 6/ISCC.exe"; do
    [ -f "$c" ] && { ISCC="$c"; break; }
  done
fi
if [ -z "$ISCC" ]; then
  echo "SEM INSTALADOR: Inno Setup 6 nao encontrado. O jogo (.exe) saiu em $EXE"
  exit 2
fi
MSYS_NO_PATHCONV=1 "$ISCC" /Q "/DGameExe=$(cygpath -w "$EXE")" "/DOutDir=$(cygpath -w "$OUTDIR")" "/DAppVersion=$VERSION" "$ISS_DEMO" \
  "$(cygpath -w "$ROOT/tools/installer/chrome_dynasty.iss")"
SETUP="$OUTDIR/$NAME-Setup.exe"
[ -f "$SETUP" ] || { echo "ERRO: o instalador nao foi gerado"; exit 1; }
SIZE=$(stat -c %s "$SETUP")
ls -l "$SETUP"
sha256sum "$SETUP"
# limite do GitHub Releases: cada arquivo menor que 2 GiB
[ "$SIZE" -lt 2147483648 ] || { echo "ERRO: instalador passou de 2 GiB"; exit 1; }
echo "PRONTO: envie $SETUP para o GitHub Releases (repositorio publico de downloads)"
