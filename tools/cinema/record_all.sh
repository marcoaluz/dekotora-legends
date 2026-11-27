#!/usr/bin/env bash
# T-515: grava varias tomadas do modo cinema, uma depois da outra (uma janela por vez: o PC tem pouca memoria).
# Uso (Git Bash, na raiz do projeto):
#   bash tools/cinema/record_all.sh [roteiro ...] [-- opcoes do record.py]
# Sem roteiros: todos de tools/cinema/shots/. Exemplos:
#   bash tools/cinema/record_all.sh tools/cinema/shots/a01_noite_costa.json -- --preview
#   bash tools/cinema/record_all.sh a02 a04 -- --set hud=false --suffix _semhud     (prefixo do nome tambem vale)
set -u
cd "$(dirname "$0")/../.."
PY="${PY:-/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python}"
shots=()
extra=()
seen_dd=0
for a in "$@"; do
  if [ "$a" = "--" ]; then seen_dd=1; continue; fi
  if [ $seen_dd = 1 ]; then extra+=("$a"); continue; fi
  if [ -f "$a" ]; then shots+=("$a"); else for f in tools/cinema/shots/"$a"*.json; do [ -f "$f" ] && shots+=("$f"); done; fi
done
if [ ${#shots[@]} = 0 ]; then shots=(tools/cinema/shots/*.json); fi
for s in "${shots[@]}"; do
  echo "=== $s ${extra[*]:-}"
  "$PY" -I tools/cinema/record.py "$s" "${extra[@]}" 2>&1 | grep -E "GRAVANDO|PRONTO|ERRO|SCRIPT ERROR" | cut -c1-400
done
