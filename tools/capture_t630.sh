#!/usr/bin/env bash
# T-630: capturas do tutorial guiado do Oyassan (precisa de janela; raiz do projeto, Git Bash), PC 16:9 e celular 20:9.
# Uso: bash tools/capture_t630.sh [PASTA] [pc|cel|tudo] [casos...]
# Casos: inicio corrida resultado garagem mecanica modos. --tutorial=<parte> forca a parte (nunca grava no perfil) e
# --tutorial-step=N abre na fala N. Depois: powershell -ExecutionPolicy Bypass -File tools\compare_sheet_t630.ps1
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t630}"
WHICH="${2:-tudo}"
shift 2 2>/dev/null
LIST="${*:-inicio corrida resultado garagem mecanica modos}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
filter() { grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use\|main_menu.tscn\|race3d.tscn\|rain_drops" | head -5; }
menu() {   # nome, res, escala, argumentos...
	local name="$1" res="$2" sc="$3"
	shift 3
	echo "== $name"
	timeout 90 "$GODOT" --path game --resolution "$res" res://scenes/menu/main_menu.tscn -- --ui-scale="$sc" --no-prefetch \
		--no-signature "$@" --shot="$ABS/$name.png" --shot-delay=4.5 2>&1 | filter
}
garage() {
	local name="$1" res="$2" sc="$3"
	shift 3
	echo "== $name"
	timeout 90 "$GODOT" --path game --resolution "$res" res://scenes/garage/garage.tscn -- --ui-scale="$sc" --no-prefetch \
		--no-signature --demo --no-mechanic-talk --eco=off "$@" --shot="$ABS/$name.png" 2>&1 | filter
}
race() {
	local name="$1" res="$2"
	shift 2
	echo "== $name"
	timeout 120 "$GODOT" --path game --resolution "$res" res://scenes/race/race3d.tscn -- --window="$res" --route=kanto_1_coast \
		"$@" --shot="$ABS/$name.png" 2>&1 | filter
}
for dev in pc cel; do
	[ "$WHICH" != "tudo" ] && [ "$WHICH" != "$dev" ] && continue
	if [ "$dev" = "pc" ]; then RES=960x540; SC=1; TOUCH="--tutorial-device=keyboard"; else RES=1200x540; SC=1.3; TOUCH="--touch --tutorial-device=touch"; fi
	for c in $LIST; do
		case "$c" in
			inicio)
				menu "inicio_titulo_$dev" $RES $SC --title
				menu "inicio_cadastro_$dev" $RES $SC --onboarding ;;
			corrida)
				for n in 0 1 2 3; do
					race "corrida_${n}_$dev" $RES --no-intro --autoplay $TOUCH --tutorial=race --tutorial-step=$n --shot-delay=9
				done ;;
			resultado)
				for n in 0 1 2; do
					race "resultado_${n}_$dev" $RES --demo=result --result-at=9 --tutorial=result --tutorial-step=$n --shot-delay=6
				done ;;
			garagem)
				for n in 0 1 2 3; do garage "garagem_${n}_$dev" $RES $SC --tutorial=garage --tutorial-step=$n; done ;;
			mecanica)
				for n in 0 1 2 3; do garage "mecanica_${n}_$dev" $RES $SC --tutorial=mech --tutorial-step=$n; done ;;
			modos)
				for n in 0 1 2; do menu "modos_${n}_$dev" $RES $SC --no-title --tutorial=modes --tutorial-step=$n; done ;;
		esac
	done
done
