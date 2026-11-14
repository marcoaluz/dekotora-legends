#!/usr/bin/env bash
# T-393: capturas das telas que mostram retrato de personagem (agora PNG sem fundo).
# Uso (raiz do projeto, Git Bash): bash tools/capture_t393.sh [PASTA] [RESOLUCAO...]
#   padrao: docs/capturas_t393  1920x1080 1200x540 (1200x540 = layout do celular 2400x1080)
#   CASES="campanha dialogo" = so esses casos. Abre uma janela por tela (o modo headless nao desenha).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t393}"
shift 2>/dev/null
RESES="${*:-1920x1080 1200x540}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
ALL="campanha dialogo_chefe dialogo_jogador escolha garagem reacao_venceu reacao_perdeu editor editor_fases"
CASES="${CASES:-$ALL}"
MENU=res://scenes/menu/main_menu.tscn
run() {   # nome, resolucao, cena, argumentos...
	local name="$1" res="$2" scene="$3"
	shift 3
	echo "== $name $res"
	timeout 120 "$GODOT" --path game --resolution "$res" "$scene" -- "$@" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use" | head -5
}
for res in $RESES; do
	tag="${res/x/_}"
	for c in $CASES; do
		case "$c" in
			campanha) run "$c" "$res" "$MENU" --screen=campaign --campaign-demo=tudo --protagonist=male --shot="$ABS/campanha_$tag.png" --shot-delay=4 ;;
			dialogo_chefe) run "$c" "$res" "$MENU" --screen=campaign --campaign-demo=chefe --protagonist=male --campaign-dialog=intro --shot="$ABS/dialogo_chefe_$tag.png" --shot-delay=5 ;;
			dialogo_jogador) run "$c" "$res" "$MENU" --screen=campaign --campaign-demo=chefe --protagonist=female --campaign-dialog=intro --dialog-line=2 --shot="$ABS/dialogo_jogador_$tag.png" --shot-delay=5 ;;
			escolha) run "$c" "$res" "$MENU" --screen=campaign --campaign-demo=novo --shot="$ABS/escolha_protagonista_$tag.png" --shot-delay=4 ;;
			garagem) run "$c" "$res" res://scenes/garage/garage.tscn --demo --shot="$ABS/garagem_mecanico_$tag.png" --shot-delay=5 ;;
			reacao_venceu) run "$c" "$res" res://scenes/race/race3d.tscn --route=kanto_1_coast --demo=result --result-boss=f03 --shot="$ABS/reacao_chefe_venceu_$tag.png" --shot-delay=6 ;;
			reacao_perdeu) run "$c" "$res" res://scenes/race/race3d.tscn --route=kanto_1_coast --demo=result_lose --result-boss=f02:lose --shot="$ABS/reacao_chefe_perdeu_$tag.png" --shot-delay=6 ;;
			editor) run "$c" "$res" res://scenes/creator/rival_editor.tscn --creator --shot="$ABS/editor_rivais_$tag.png" --shot-delay=4 ;;
			editor_fases) run "$c" "$res" res://scenes/creator/stage_editor.tscn --creator --shot="$ABS/editor_fases_$tag.png" --shot-delay=4 ;;
		esac
	done
done
ls -1 "$OUT"
