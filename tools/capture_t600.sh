#!/usr/bin/env bash
# T-600: prints da aba OFICINA da garagem (Oficina com niveis; precisa de janela; raiz do projeto, Git Bash).
# Uso: bash tools/capture_t600.sh PASTA [ESCALA] [RES] [casos...]
#   ESCALA = fator do UiScale (1.3 = celular 2712x1220; 1 = PC). RES padrao 1200x540.
# Casos: lock (Pneus N2, N3 trancado pela fase 3) ready (fase 3 vencida, MELHORAR aceso) demo (N4/N5 = versao completa)
#        engine (Motor com barras de aceleracao) exhaust (escape na DECORACAO) oyassan (fala da categoria)
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t600}"
SC="${2:-1.3}"
RES="${3:-1200x540}"
shift 3 2>/dev/null
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_x${SC}"
ALL="lock ready demo engine exhaust oyassan"
LIST="${*:-$ALL}"
G=res://scenes/garage/garage.tscn
run() {   # nome, argumentos...
	local name="$1"
	shift
	echo "== $name"
	timeout 120 "$GODOT" --path game --resolution "$RES" "$G" -- --ui-scale="$SC" --no-prefetch --no-signature --demo --perf-flags $EXTRA "$@" \
		--shot="$ABS_OUT/${name}_${TAG}.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|ERROR:" \
		| grep -v "resources still in use" | head -8
}
for s in $LIST; do
	case "$s" in
		lock) run lock --tab=perf --sel=tires --perf=tires:2 --no-mechanic-talk ;;
		ready) run ready --tab=perf --sel=tires --perf=tires:2,engine:2,brakes:2 --perf-won=f03 --perf-money=400000 --no-mechanic-talk ;;
		demo) run demo --edition=demo --tab=perf --sel=engine --perf=tires:3,engine:3,turbo:2 --perf-won=f03 --no-mechanic-talk ;;
		engine) run engine --tab=perf --sel=engine --perf=engine:1 --no-mechanic-talk ;;
		exhaust) run exhaust --tab=parts --cat=exhaust --no-mechanic-talk ;;
		oyassan) run oyassan --tab=perf --sel=suspension --mech-say=perf_suspension ;;
	esac
done
