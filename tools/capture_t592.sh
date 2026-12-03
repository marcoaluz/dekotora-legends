#!/usr/bin/env bash
# T-592: fichas da garagem com o botao de acao fixo, lista de encaixes e caixa do Oyassan (precisa de janela; raiz do
# projeto, Git Bash).
# Uso: bash tools/capture_t592.sh PASTA [ESCALA] [RES] [casos...]
#   ESCALA = fator do UiScale (1.3 = celular 2712x1220; 1 = PC). RES padrao 1200x540.
# Casos: body_owned body_buy body_inuse cab deco_installed deco_preview deco_list mech oyassan
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t592}"
SC="${2:-1.3}"
RES="${3:-1200x540}"
shift 3 2>/dev/null
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_x${SC}"
ALL="body_owned body_buy body_inuse cab deco_installed deco_preview deco_list mech oyassan"
LIST="${*:-$ALL}"
G=res://scenes/garage/garage.tscn
run() {   # nome, argumentos...
	local name="$1"
	shift
	echo "== $name"
	timeout 90 "$GODOT" --path game --resolution "$RES" "$G" -- --ui-scale="$SC" --no-prefetch --no-signature --demo $EXTRA "$@" \
		--shot="$ABS_OUT/${name}_${TAG}.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|ERROR:" \
		| grep -v "resources still in use" | head -8
}
for s in $LIST; do
	case "$s" in
		body_owned) run body_owned --tab=model --cat=body --sel=leve --no-mechanic-talk ;;
		body_buy) run body_buy --tab=model --cat=body --sel=alubox --no-mechanic-talk ;;
		body_inuse) run body_inuse --tab=model --cat=body --no-mechanic-talk ;;
		cab) run cab --tab=model --cat=cab --sel=jac --no-mechanic-talk ;;
		deco_installed) run deco_installed --slot=front_bumper --no-mechanic-talk ;;
		deco_preview) run deco_preview --slot=front_bumper --preview=fb_box_steps --no-mechanic-talk ;;
		deco_list) run deco_list --slot=front_bumper --slot-list --no-mechanic-talk ;;
		mech) run mech --tab=mech --cat=engine --sel=eng_v8 --no-mechanic-talk ;;
		oyassan) run oyassan --tab=model --cat=body --sel=leve --mech-say=tab_model ;;
	esac
done
