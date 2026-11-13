#!/usr/bin/env bash
# T-324: prints da luz nova dos retratos do chefe 1 (Daigo Tanaka) (rosto sem estourar, cigarro e brasa visiveis) em PC 1920x1080
# e celular 2400x1080: o dialogo da Campanha nas 3 expressoes, o mapa com a carinha dele, a folha dos 4 retratos sobre
# fundo escuro com o rosto ampliado e (grupo "perto") o close-up do Rival1 3D no estudio do duelo.
# Uso (raiz do projeto, Git Bash; precisa de janela): bash tools/capture_t324.sh PASTA [menu] [retratos] [perto]
#   sem grupos = menu + retratos. PASTA/retratos_png/ recebe uma copia dos 4 PNG usados (para comparar depois).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t324/depois}"
shift || true
WANT="${*:-menu retratos}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
P="$(pwd -W 2>/dev/null || pwd)/game/assets/ui/portraits"
menu() {   # nome, tamanho, atraso, argumentos...
	local name="$1" size="$2" delay="$3"
	shift 3
	timeout 120 "$GODOT" --path game --resolution "$size" res://scenes/menu/main_menu.tscn -- --window="$size" --no-prefetch \
		"$@" --shot="$ABS/$name.png" --shot-delay="$delay" 2>&1 | grep -E "SCRIPT ERROR|Parse Error" | head -3
}
case " $WANT " in *" menu "*)
	for size in 1920x1080 2400x1080; do
		tag=pc; [ "$size" = "2400x1080" ] && tag=cel
		menu "campanha_${tag}_chefe_provocando" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro
		menu "campanha_${tag}_chefe_furioso" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=3
		menu "campanha_${tag}_chefe_confiante" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=4
		menu "campanha_${tag}_mapa_chefe" $size 4 --screen=campaign --campaign-demo=chefe
	done ;;
esac
case " $WANT " in *" retratos "*)
	mkdir -p "$OUT/retratos_png"
	cp "game/assets/ui/portraits/"rival1{,_taunt,_angry,_confident}.png "$OUT/retratos_png/"
	"$GODOT" --headless --path game -s res://tools_dev/portrait_dark_t316.gd -- --out="$ABS/retratos_fundo_escuro.png" --zoom=3 \
		--face=150,130,170,150 "$P/rival1.png" "$P/rival1_taunt.png" "$P/rival1_angry.png" "$P/rival1_confident.png" >/dev/null 2>&1 ;;
esac
case " $WANT " in *" perto "*)
	for size in 1920x1080 2400x1080; do
		tag=pc; [ "$size" = "2400x1080" ] && tag=cel
		timeout 120 "$GODOT" --path game --rendering-method gl_compatibility --resolution "$size" \
			-s res://tools_dev/rival_closeup_t316.gd -- --out="$ABS" --tag="perto_$tag" --views=front,q34,left --wait=90 \
			2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
	done ;;
esac
ls "$OUT"
