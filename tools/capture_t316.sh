#!/usr/bin/env bash
# T-316: prints do chefe 1 (Daigo Tanaka) com o cigarro aceso (brasa + fumaca) em PC 1920x1080 e celular 2400x1080:
# close-up do Rival1 3D no estudio do duelo (frente, 3/4, perfil, corpo inteiro), a abertura do duelo real (Media,
# Compatibility), um recorte ampliado da figura na abertura, a Campanha (dialogo do chefe nas 3 expressoes e o mapa
# com a carinha dele) e a folha dos 4 retratos sobre fundo escuro com o rosto ampliado.
# Uso (raiz do projeto, Git Bash; precisa de janela): bash tools/capture_t316.sh [PASTA]
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t316}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
for size in 1920x1080 2400x1080; do
	tag=pc; [ "$size" = "2400x1080" ] && tag=cel
	timeout 120 "$GODOT" --path game --rendering-method gl_compatibility --resolution "$size" \
		-s res://tools_dev/rival_closeup_t316.gd -- --out="$ABS" --tag="perto_$tag" --views=front,q34,left,body --wait=90 \
		2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
done
COMMON="--intro=full --no-events --no-rain --no-motion-blur --decorated --route=kanto_3_mountain --time=night"
for C in pc cel; do
	case "$C" in
		pc) ARGS="--window=1920x1080 --no-touch --quality=1 --life=off" ;;
		cel) ARGS="--window=2400x1080 --touch --hud-scale=1.25 --safe-area=22,0,0,0 --quality=1 --life=off" ;;
	esac
	mkdir -p "$OUT/duelo_$C"
	timeout 180 "$GODOT" --path game --rendering-method gl_compatibility --fixed-fps 60 --quit-after 560 \
		res://scenes/race/race3d.tscn -- $COMMON $ARGS --shots="$ABS/duelo_$C" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | head -5
done
menu() {   # nome, tamanho, atraso, argumentos...
	local name="$1" size="$2" delay="$3"
	shift 3
	timeout 120 "$GODOT" --path game --resolution "$size" res://scenes/menu/main_menu.tscn -- --window="$size" --no-prefetch \
		"$@" --shot="$ABS/$name.png" --shot-delay="$delay" 2>&1 | grep -E "SCRIPT ERROR|Parse Error" | head -3
}
for size in 1920x1080 2400x1080; do
	tag=pc; [ "$size" = "2400x1080" ] && tag=cel
	menu "campanha_${tag}_chefe_provocando" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro
	menu "campanha_${tag}_chefe_furioso" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=3
	menu "campanha_${tag}_chefe_confiante" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=4
	menu "campanha_${tag}_mapa_chefe" $size 4 --screen=campaign --campaign-demo=chefe
done
P="$(pwd -W 2>/dev/null || pwd)/game/assets/ui/portraits"
"$GODOT" --headless --path game -s res://tools_dev/portrait_dark_t316.gd -- --out="$ABS/retratos_fundo_escuro.png" --zoom=3 \
	--face=150,130,170,150 "$P/rival1.png" "$P/rival1_taunt.png" "$P/rival1_angry.png" "$P/rival1_confident.png" >/dev/null 2>&1
# recorte ampliado (3x) da figura ao lado do caminhao do chefe, nos quadros em que ele aparece
"$GODOT" --headless --path game -s res://tools_dev/crop_zoom.gd -- --rect=1460,600,200,230 --zoom=3 --out="$ABS/duelo_pc_figura_3x.png" \
	"$ABS/duelo_pc/abertura_03.30s_1.png" "$ABS/duelo_pc/abertura_04.50s_1.png" "$ABS/duelo_pc/abertura_06.00s_1.png" >/dev/null 2>&1
"$GODOT" --headless --path game -s res://tools_dev/crop_zoom.gd -- --rect=1720,620,200,220 --zoom=3 --out="$ABS/duelo_cel_figura_3x.png" \
	"$ABS/duelo_cel/abertura_03.30s_1.png" "$ABS/duelo_cel/abertura_04.50s_1.png" "$ABS/duelo_cel/abertura_06.00s_1.png" >/dev/null 2>&1
ls "$OUT"
