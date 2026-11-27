#!/usr/bin/env bash
# T-521: capturas da tela de titulo (precisa de janela; uma por vez para poupar memoria).
# Uso (na raiz do projeto): bash tools/capture_t521.sh [PASTA] [filtro]
# Grava PASTA/{pc,cel}_{pt,en}_{convidado,google,novo}.png e PASTA/pc_pt_entrou.png (ENTRAR apertado sozinho = menu).
# pc = 960x540 (16:9); cel = 1200x540 (layout de 2400x1080, 20:9) com o texto de toque.
# A conta mostrada e de demonstracao (--title-account): a conta e o save reais nao mudam.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t521}"
FILTER="${2:-}"
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # nome resolucao argumentos...
	local name="$1" res="$2"
	shift 2
	if [ -n "$FILTER" ] && [[ "$name" != *"$FILTER"* ]]; then return; fi
	echo "== $name"
	for try in 1 2; do
		timeout 90 "$GODOT" --path game --resolution "$res" res://scenes/menu/main_menu.tscn -- --no-signature \
			--title --shot="$ABS_OUT/$name.png" --shot-delay=5 "$@" 2>&1 \
			| grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use" | head -5
		[ -f "$OUT/$name.png" ] && break
	done
}
for lang in pt en; do
	L=""
	[ "$lang" = en ] && L="--lang=en"
	for acc in convidado google novo; do
		A="guest"
		[ "$acc" = google ] && A="google"
		[ "$acc" = novo ] && A="new"
		shot "pc_${lang}_${acc}" 960x540 --title-account=$A $L
		shot "cel_${lang}_${acc}" 1200x540 --title-account=$A --touch $L
	done
done
shot "pc_pt_entrou" 960x540 --title-account=guest --title-enter-after=1.5
