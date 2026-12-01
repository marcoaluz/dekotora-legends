#!/usr/bin/env bash
# T-565: confere se TODOS os data/*.tres chegam ao pacote exportado com os mesmos valores do projeto.
# Uso: bash tools/check_export_data.sh PASTA_DA_COPIA PACOTE
#   PASTA_DA_COPIA = a copia limpa usada na exportacao (tem game/ ja importado)
#   PACOTE = .exe/.pck (--main-pack) ou .apk (os assets sao extraidos para PASTA_DA_COPIA/check_apk)
#            ou .aab (T-561: base/assets + assetPackInstallTime/assets extraidos para PASTA_DA_COPIA/check_aab)
# Sai com erro se algo for diferente (em 2026-12-01 a exportacao esvaziava listas de 462 de 650 arquivos).
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd -W 2>/dev/null || pwd)"
source tools/env.sh
COPY="$(cd "$1" && pwd -W 2>/dev/null || pwd)"
[ -f "$2" ] || { echo "ERRO: pacote nao encontrado: $2"; exit 1; }
PACK="$(cd "$(dirname "$2")" && pwd -W 2>/dev/null || pwd)/$(basename "$2")"   # caminho completo (o teste muda de pasta)
WORK="$COPY/check_data"
mkdir -p "$WORK/appdata"
export APPDATA="$WORK/appdata"                  # nunca toca nos dados do jogo do Marco
DUMP="$ROOT/game/tools_dev/dump_resources_t565.gd"
if [[ "$PACK" == *.apk ]]; then
  mkdir -p "$COPY/check_apk"
  python - "$PACK" "$COPY/check_apk" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    z.extractall(sys.argv[2], [n for n in z.namelist() if n.startswith('assets/')])
PY
  TARGET=(--path "$COPY/check_apk/assets")
elif [[ "$PACK" == *.aab ]]; then
  # T-561: no AAB os arquivos do jogo ficam no asset pack (assetPackInstallTime/assets/) e o resto em base/assets/
  rm -rf "$COPY/check_aab" && mkdir -p "$COPY/check_aab/assets"
  python - "$PACK" "$COPY/check_aab/assets" <<'PY'
import os, sys, zipfile
dst = sys.argv[2]
with zipfile.ZipFile(sys.argv[1]) as z:
    for n in z.namelist():
        parts = n.split('/', 2)
        if len(parts) == 3 and parts[1] == 'assets' and parts[2] and not n.endswith('/'):
            out = os.path.join(dst, parts[2])
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with z.open(n) as src, open(out, 'wb') as f:
                f.write(src.read())
PY
  TARGET=(--path "$COPY/check_aab/assets")
else
  TARGET=(--main-pack "$(cygpath -m "$PACK")")
fi
rm -f "$WORK/project.txt" "$WORK/package.txt"
timeout 600 "$GODOT" --headless --path "$COPY/game" -s "$DUMP" -- "$WORK/project.txt" > "$WORK/project.log" 2>&1 || true
(cd "$WORK" && timeout 600 "$GODOT" --headless "${TARGET[@]}" -s "$DUMP" -- "$WORK/package.txt" > "$WORK/package.log" 2>&1 || true)
python - "$WORK/project.txt" "$WORK/package.txt" <<'PY'
import sys
def read(path):
    try:
        return dict(line.rstrip('\n').partition('\t')[::2] for line in open(path, encoding='utf-8'))
    except OSError:
        return {}
a, b = read(sys.argv[1]), read(sys.argv[2])
bad = sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))
print('DADOS: projeto=%d pacote=%d diferentes=%d' % (len(a), len(b), len(bad)))
for k in bad[:10]:
    print('  ', k)
sys.exit(0 if a and not bad else 1)
PY
