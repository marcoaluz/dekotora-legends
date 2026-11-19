#!/usr/bin/env bash
# T-466: capturas de cada DialogoDekotora (codigo real de cada dialogo, sobre uma tela de fundo) no PC (960x540) e na
# largura de celular (1200x540 = 2400x1080), mais NOVA CARREIRA, o dialogo da Campanha e o premio no menu de verdade,
# e a folha de contato.
# Uso (raiz do projeto, Git Bash): bash tools/capture_t466.sh [PASTA]   (padrao docs/capturas_t466)
#   CASES="career_960 fuel_1200" = so esses. Abre uma janela por caso (headless nao desenha). Perfil de demonstracao.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t466}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
SCENE=res://tools_dev/dialogos_demo_t466.tscn
ALL=""
for c in career reset preset fuel reward picker vip retrato; do ALL="$ALL ${c}_960 ${c}_1200"; done
ALL="$ALL kanji_960 reduzido_960 en_1200 menu_career_960 dialogo_campanha_1200 premio_menu_960"
CASES="${CASES:-$ALL}"
run() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 120 "$GODOT" --path game --resolution "$res" "$@" --shot="$ABS/$name.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use" | head -5
}
for c in $CASES; do
	case "$c" in
		menu_career_960) run "$c" 960x540 res://scenes/menu/main_menu.tscn -- --screen=newcareer --shot-delay=9 ;;
		dialogo_campanha_1200) run "$c" 1200x540 res://scenes/menu/main_menu.tscn -- --screen=campaign --campaign-demo=chefe 			--campaign-dialog=intro --protagonist=male --shot-delay=9 ;;
		premio_menu_960) run "$c" 960x540 res://scenes/menu/main_menu.tscn -- --screen=campaign --campaign-demo=chefe_vencido 			--campaign-dialog=skip --protagonist=male --shot-delay=9 ;;
		kanji_960) run "$c" 960x540 "$SCENE" -- --dlg-case=kanji ;;
		reduzido_960) run "$c" 960x540 "$SCENE" -- --dlg-case=career --reduce-ui-fx ;;
		en_1200) run "$c" 1200x540 "$SCENE" -- --dlg-case=fuel --eco=combustivel,ganchos_anuncio,ganchos_gemas --lang=en ;;
		fuel_*) run "$c" "$([ "${c##*_}" = 960 ] && echo 960x540 || echo 1200x540)" "$SCENE" -- --dlg-case=fuel --eco=combustivel,ganchos_anuncio,ganchos_gemas ;;
		*_960) run "$c" 960x540 "$SCENE" -- --dlg-case="${c%_960}" ;;
		*_1200) run "$c" 1200x540 "$SCENE" -- --dlg-case="${c%_1200}" ;;
	esac
done
LIST=""
for c in $ALL; do [ -f "$OUT/$c.png" ] && LIST="$LIST $ABS/$c.png"; done
"${GODOT_CONSOLE:-$GODOT}" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$ABS/contact_sheet.png" --cols=4 --w=480 $LIST 2>&1 | grep -E "FOLHA|ERROR" | head -3
ls -1 "$OUT"
