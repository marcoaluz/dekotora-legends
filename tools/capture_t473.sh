#!/usr/bin/env bash
# T-473: capturas da tela de carregamento (scenes/ui/TelaCarregamento.tscn aberta sozinha, modo demo da LoadingDemo)
# e a folha de contato. Uso (raiz do projeto, Git Bash): bash tools/capture_t473.sh [PASTA]
#   padrao: docs/capturas_t473. CASES="rival_960 menu_960" = so esses casos. Abre uma janela por caso (headless nao desenha).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t473}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
SCENE=res://scenes/ui/TelaCarregamento.tscn
ALL="rival_960 chefe_960 rival_1200 sem_rival_960 pronto_960 menu_960 reduzido_960 en_1200 pequeno_800 erro_960"
CASES="${CASES:-$ALL}"
run() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 90 "$GODOT" --path game --resolution "$res" "$SCENE" -- --loading-freeze --shot="$ABS/$name.png" --shot-delay=1.2 "$@" 2>&1 \
		| grep -E "CAPTURA|LOAD_T473|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use" | head -5
}
for c in $CASES; do
	case "$c" in
		rival_960) run "$c" 960x540 --loading-demo=0.42 --loading-stage=1 --loading-tip=1.6 ;;
		chefe_960) run "$c" 960x540 --loading-demo=0.83 --loading-stage=f12 --loading-tip=5.6 ;;
		rival_1200) run "$c" 1200x540 --loading-demo=0.64 --loading-stage=f05 --loading-tip=9.6 ;;
		sem_rival_960) run "$c" 960x540 --loading-demo=0.18 --loading-stage=none --loading-tip=13.6 ;;
		pronto_960) run "$c" 960x540 --loading-demo=1.0 --loading-stage=f03 --loading-tip=17.6 ;;
		menu_960) run "$c" 960x540 --loading-demo=0.57 --loading-kind=menu --loading-tip=21.6 ;;
		reduzido_960) run "$c" 960x540 --loading-demo=0.42 --loading-stage=f08 --reduce-ui-fx --loading-tip=25.6 ;;
		en_1200) run "$c" 1200x540 --loading-demo=0.71 --loading-stage=f10 --lang=en --loading-tip=1.6 ;;
		pequeno_800) run "$c" 800x450 --loading-demo=0.33 --loading-stage=f02 --loading-tip=29.6 ;;
		erro_960) run "$c" 960x540 --loading-demo=0.4 --loading-kind=garage --loading-state=2 --loading-tip=1.6 ;;
	esac
done
LIST=""
for c in $ALL; do [ -f "$OUT/$c.png" ] && LIST="$LIST $ABS/$c.png"; done
"${GODOT_CONSOLE:-$GODOT}" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$ABS/contact_sheet.png" --cols=2 --w=640 $LIST 2>&1 | grep -E "FOLHA|ERROR" | head -3
ls -1 "$OUT"
