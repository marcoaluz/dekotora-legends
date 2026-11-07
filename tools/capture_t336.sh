#!/usr/bin/env bash
# T-336: prints das OPCOES (Configuracoes) refeitas com o kit de UI (T-328 fase 2, tela 4 de 4) em PC 1920x1080 /
# 1366x768 e celular 2400x1080 (o celular usa o renderizador Compatibility e a qualidade Media, como no aparelho).
# Sempre com perfil de demonstracao (--demo-body grava em user://demo_profile.json; nunca o perfil do Marco). As opcoes
# mostradas sao as do settings.cfg do PC (o print so le; nada e gravado).
# Precisa de janela (nao roda com --headless). Um processo do Godot por vez (PC com pouca memoria).
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t336.sh [PASTA] [TAMANHOS...]          (padrao: docs/capturas_t336/depois, os 3 tamanhos)
#   CASES="graficos ingles" bash tools/capture_t336.sh PASTA 1920x1080                (so alguns casos)
#   GAME=/c/copia/game bash tools/capture_t336.sh docs/capturas_t336/antes            (o "antes" numa copia do HEAD)
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
# Casos: controles, graficos, graficos_fim (rolado ate o fim), audio, conta, avancado, avancado_fim (Modo Criador),
# ingles (Graficos em ingles), ingles_audio, reduzir ("Reduzir efeitos da interface"), entrada (0,35 s), pausa (as
# opcoes abertas na pausa da corrida).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t336/depois}"
shift 2>/dev/null
SIZES="${*:-1920x1080 1366x768 2400x1080}"
GAME="${GAME:-game}"
ALL="controles graficos graficos_fim audio conta avancado avancado_fim ingles ingles_audio reduzir entrada pausa"
SMALL="controles graficos graficos_fim audio conta avancado ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, atraso, argumentos...
	local tag="$1" name="$2" size="$3" delay="$4"
	shift 4
	local pre="" q=3
	if [ "$size" = "2400x1080" ]; then pre="--rendering-method gl_compatibility"; q=1; fi
	timeout 150 "$GODOT" --path "$GAME" $pre --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=$q --demo-body=base --screen=options "$@" \
		--shot="$ABS/${tag}_${name}.png" --shot-delay=$delay 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
race() {   # tag, caso, tamanho, argumentos... (a corrida com perfil de demonstracao, pausada, com as opcoes abertas)
	local tag="$1" name="$2" size="$3"
	shift 3
	local pre="" q=3
	if [ "$size" = "2400x1080" ]; then pre="--rendering-method gl_compatibility"; q=1; fi
	timeout 200 "$GODOT" --path "$GAME" $pre --resolution "$size" --position 0,0 res://scenes/race/race3d.tscn -- \
		--window="$size" --quality=$q --route=kanto_1_coast --decorated --no-intro --no-rain --paused --pause-options "$@" \
		--shot="$ABS/${tag}_${name}.png" --shot-delay=6 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	list="${CASES:-$ALL}"
	[ -z "${CASES:-}" ] && [ "$size" = "1366x768" ] && list="$SMALL"
	for c in $list; do
		case "$c" in
			controles) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=controls ;;
			graficos) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=graphics ;;
			graficos_fim) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=graphics --options-scroll=end ;;
			audio) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=audio ;;
			conta) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=account ;;
			avancado) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=advanced ;;
			avancado_fim) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=advanced --options-scroll=end ;;
			ingles) shot "$tag" "$c" "$size" 3 --lang=en --options-tab=graphics ;;
			ingles_audio) shot "$tag" "$c" "$size" 3 --lang=en --options-tab=audio ;;
			reduzir) shot "$tag" "$c" "$size" 3 --lang=pt-BR --options-tab=graphics --reduce-ui-fx ;;
			entrada) shot "$tag" "$c" "$size" 0.35 --lang=pt-BR --options-tab=graphics ;;
			pausa) race "$tag" "$c" "$size" --lang=pt-BR ;;
		esac
	done
done
ls "$OUT"
