#!/usr/bin/env bash
# T-362: a suite inteira em PARTES (uma por letra inicial do arquivo de teste), um processo do Godot por vez:
# o PC do Marco fica sem memoria rodando os ~310 arquivos num processo so. Soma os totais e lista as falhas,
# os SCRIPT ERROR e os avisos de vazamento ("ObjectDB instances leaked", "resources still in use").
# Uso (raiz do projeto, Git Bash): bash tools/run_tests_parts.sh [SAIDA.txt] [letras...]
#   sem letras = todas.  Codigo de saida 0 = nenhuma falha.
#   T-600: ECO_BASE=progressao_desempenho,progressao_travas_campanha bash tools/run_tests_parts.sh SAIDA.txt
#          = a suite com esses interruptores ligados (no lugar do flags.tres, sem mexer no arquivo).
source "$(dirname "$0")/env.sh"
OUT="${1:-/tmp/testes_partes.txt}"
shift 2>/dev/null
LETTERS="${*:-$(ls game/tests/test_*.gd | sed -E 's#.*/test_(.).*#\1#' | sort -u)}"
: > "$OUT"
TOTAL=0; FAILED=0
for L in $LETTERS; do
  LOG="$(mktemp)"
  timeout 2400 "$GODOT" --headless --path game -s res://tests/run_tests.gd -- --only="test_$L" ${ECO_BASE:+--eco-base=$ECO_BASE} > "$LOG" 2>&1
  LINE="$(grep -E "^[0-9]+ testes, [0-9]+ falharam" "$LOG" | tail -1)"
  T=$(echo "$LINE" | sed -E 's/^([0-9]+) testes.*/\1/'); F=$(echo "$LINE" | sed -E 's/.* ([0-9]+) falharam/\1/')
  TOTAL=$((TOTAL + ${T:-0})); FAILED=$((FAILED + ${F:-0}))
  echo "== test_$L*: ${LINE:-SEM RESUMO (travou ou erro de script)}" | tee -a "$OUT"
  grep -E "FALHA|^        - |SCRIPT ERROR|Parse Error|leaked|still in use|orphan" "$LOG" | sort | uniq -c | sed 's/^ *1 //' | head -60 >> "$OUT"
  rm -f "$LOG"
done
echo "TOTAL: $TOTAL testes, $FAILED falharam" | tee -a "$OUT"
[ "$FAILED" -eq 0 ]
