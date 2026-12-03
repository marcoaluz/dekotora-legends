#!/usr/bin/env bash
# T-586: menus e garagem com o tamanho de interface do celular (precisa de janela; rode na raiz do projeto, Git Bash).
# Uso: bash tools/capture_t586.sh PASTA [ESCALA] [RES] [telas...]
#   ESCALA = fator do UiScale (1.3 = celular 2712x1220; 1 = como era antes). RES padrao 1200x540 (= 2400x1080/2712x1220).
# EXTRA="--ui-scale-log" passa argumentos a mais para o jogo.
# Telas: menu options options_graphics options_account diary market newcareer profile campaign shop garage garage_parts
#        garage_slot garage_mech garage_repair garage_paint lobby title age
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t586}"
SC="${2:-1.3}"
RES="${3:-1200x540}"
shift 3 2>/dev/null
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_x${SC}"
ALL="menu options options_graphics options_account diary market newcareer profile campaign shop garage garage_parts garage_slot garage_mech garage_repair garage_paint lobby title age"
LIST="${*:-$ALL}"
run() {   # nome, cena, argumentos...
	local name="$1" scene="$2"
	shift 2
	echo "== $name"
	timeout 90 "$GODOT" --path game --resolution "$RES" "$scene" -- --ui-scale="$SC" --no-prefetch --no-signature $EXTRA "$@" \
		--shot="$ABS_OUT/${name}_${TAG}.png" 2>&1 | grep -E "CAPTURA|UISCALE_T586|SCRIPT ERROR|ERROR:" \
		| grep -v "resources still in use\|main_menu.tscn" | head -8
}
M=res://scenes/menu/main_menu.tscn
G=res://scenes/garage/garage.tscn
for s in $LIST; do
	case "$s" in
		menu) run menu $M --shot-delay=3 ;;
		options) run options $M --screen=options --shot-delay=2.5 ;;
		options_graphics) run options_graphics $M --screen=options --options-tab=graphics --shot-delay=2.5 ;;
		options_account) run options_account $M --screen=options --options-tab=account --shot-delay=2.5 ;;
		diary) run diary $M --screen=diary --shot-delay=2.5 ;;
		market) run market $M --screen=market --shot-delay=2.5 ;;
		newcareer) run newcareer $M --screen=newcareer --shot-delay=2.5 ;;
		profile) run profile $M --screen=profile --shot-delay=2.5 ;;
		campaign) run campaign $M --screen=campaign --shot-delay=2.5 ;;
		shop) run shop $M --screen=shop --shot-delay=2.5 ;;
		title) run title $M --title --shot-delay=2.5 ;;
		age) run age $M --legal=age --shot-delay=2.5 ;;
		garage) run garage $G --demo ;;
		garage_parts) run garage_parts $G --demo --tab=parts ;;
		garage_slot) run garage_slot $G --demo --slot=front_bumper ;;
		garage_mech) run garage_mech $G --demo --tab=mech ;;
		garage_repair) run garage_repair $G --demo --damage --tab=repair ;;
		garage_paint) run garage_paint $G --demo --tab=paint ;;
		lobby) run lobby res://scenes/lobby/lobby.tscn ;;
	esac
done
