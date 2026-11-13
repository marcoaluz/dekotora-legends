#!/usr/bin/env bash
# T-313: prints da Campanha nova em PC 1920x1080 e celular 2400x1080: mapa "Escolha a rodovia" (vista do Japao e do
# capitulo, meio da campanha e o chefe), dialogo com retrato (chefe provocando / furioso / confiante, rival desenhado,
# o jogador), dialogo de depois com o caminhao andando no mapa, premio da peca exclusiva, abertura do duelo com o chefe
# Daigo Tanaka (caminhao preto, dragao vermelho, neon vermelho; Media com o Rival1 3D, Baixa com o retrato grande) e o menu.
# Uso (raiz do projeto, Git Bash; precisa de janela): bash tools/capture_t313.sh [PASTA] [TAMANHOS...]
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t313}"
shift 2>/dev/null
SIZES="${*:-1920x1080 2400x1080}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
menu() {   # nome, tamanho, atraso, argumentos...
	local name="$1" size="$2" delay="$3"
	shift 3
	timeout 120 "$GODOT" --path game --resolution "$size" res://scenes/menu/main_menu.tscn -- --window="$size" --no-prefetch \
		"$@" --shot="$ABS/$name.png" --shot-delay="$delay" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag=pc; [ "$size" = "2400x1080" ] && tag=cel
	menu "${tag}_mapa_japao" $size 3 --screen=campaign --campaign-demo=meio --campaign-map=japan
	menu "${tag}_mapa_kanto" $size 4 --screen=campaign --campaign-demo=meio
	menu "${tag}_mapa_chefe" $size 4 --screen=campaign --campaign-demo=chefe
	menu "${tag}_mapa_novo" $size 4 --screen=campaign --campaign-demo=novo
	menu "${tag}_dialogo_chefe_provocando" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro
	menu "${tag}_dialogo_chefe_furioso" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=3
	menu "${tag}_dialogo_chefe_confiante" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=4
	menu "${tag}_dialogo_jogador" $size 2.5 --screen=campaign --campaign-demo=chefe --campaign-dialog=intro --dialog-line=2
	menu "${tag}_dialogo_rival_desenhado" $size 2.5 --screen=campaign --campaign-demo=novo --campaign-dialog=intro
	menu "${tag}_depois_caminhao_andando" $size 3.2 --screen=campaign --campaign-demo=venceu
	menu "${tag}_premio_exclusivo" $size 2.5 --screen=campaign --campaign-demo=chefe_vencido --campaign-dialog=skip
	menu "${tag}_menu" $size 3 --menu-focus=campaign
done
# abertura do duelo com o chefe (corrida da montanha a noite; o rival dela nos fretes tambem e o chefe 1)
COMMON="--intro=full --no-events --no-rain --no-motion-blur --decorated --route=kanto_3_mountain --time=night"
COMPAT="--rendering-method gl_compatibility"
for C in pc cel baixa; do
	case "$C" in
		pc) ARGS="--window=1920x1080 --no-touch --quality=1 --life=off" ;;
		cel) ARGS="--window=2400x1080 --touch --hud-scale=1.25 --safe-area=22,0,0,0 --quality=1 --life=off" ;;
		baixa) ARGS="--window=1920x1080 --no-touch --quality=0 --life=off" ;;
	esac
	mkdir -p "$OUT/duelo_$C"
	timeout 180 "$GODOT" --path game $COMPAT --fixed-fps 60 --quit-after 560 res://scenes/race/race3d.tscn -- $COMMON $ARGS \
		--shots="$ABS/duelo_$C" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|^ERROR|ABERTURA" | head -5
done
ls "$OUT"
