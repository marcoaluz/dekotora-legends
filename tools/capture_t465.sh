#!/usr/bin/env bash
# T-465: prints do acelerar automatico em 960x540 (base) e no celular 2400x1080 (renderizador Compatibility, como no
# aparelho). A opcao e ligada so na memoria (--opt=auto_throttle=true: nao grava o settings.cfg do PC) e o perfil e
# sempre o de demonstracao (--demo-body / --profile-demo / --decorated gravam em user://demo_profile.json).
# Precisa de janela (nao roda com --headless). Um Godot por vez.
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t465.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t465, 960x540 e 2400x1080)
#   CASES="opcoes corrida_toque" bash tools/capture_t465.sh
# Casos: opcoes (Opcoes > Controles, interruptor vip desligado: so offline), opcoes_bloqueado (vip ligado, sem VIP:
# aviso ambar + CONHECER O VIP), opcoes_vip (com VIP de teste), ingles (opcoes em ingles, bloqueado), corrida_toque
# (pedal AUTO + AUTO no velocimetro), corrida_pc (sem controles na tela),
# contagem (aviso na largada), contagem_online (aviso "so VIP no online" simulado), vip (tela do VIP: lampada verde).
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t465}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
GAME="${GAME:-game}"
ALL="opcoes opcoes_bloqueado opcoes_vip ingles corrida_toque corrida_pc contagem contagem_online vip"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
pre_for() { [ "$1" = "2400x1080" ] && echo "--rendering-method gl_compatibility"; }
q_for() { [ "$1" = "2400x1080" ] && echo 1 || echo 3; }
menu() {     # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	timeout 150 "$GODOT" --path "$GAME" $(pre_for "$size") --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=$(q_for "$size") --opt=auto_throttle=true --screen=options \
		--options-tab=controls "$@" --shot="$ABS/${tag}_${name}.png" --shot-delay=4 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
race() {     # tag, caso, tamanho, atraso, argumentos...
	local tag="$1" name="$2" size="$3" delay="$4"
	shift 4
	timeout 200 "$GODOT" --path "$GAME" $(pre_for "$size") --resolution "$size" --position 0,0 res://scenes/race/race3d.tscn -- \
		--window="$size" --quality=$(q_for "$size") --route=kanto_1_coast --decorated --no-intro --no-rain --no-hint \
		--opt=auto_throttle=true "$@" --shot="$ABS/${tag}_${name}.png" --shot-delay=$delay 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
garage() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	timeout 120 "$GODOT" --path "$GAME" $(pre_for "$size") --resolution "$size" --position 0,0 res://scenes/garage/garage.tscn -- \
		--demo --shop=vip --no-mechanic-talk --shot-size="$size" "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-$ALL}; do
		case "$c" in
			opcoes) menu "$tag" "$c" "$size" --demo-body=base --lang=pt-BR ;;
			opcoes_bloqueado) menu "$tag" "$c" "$size" --profile-demo --shop=vip --vip=off --lang=pt-BR ;;
			opcoes_vip) menu "$tag" "$c" "$size" --profile-demo --shop=vip --vip=on --lang=pt-BR ;;
			ingles) menu "$tag" "$c" "$size" --profile-demo --shop=vip --vip=off --lang=en ;;
			corrida_toque) race "$tag" "$c" "$size" 5 --touch --start=600 ;;
			corrida_pc) race "$tag" "$c" "$size" 5 --no-touch --start=600 ;;
			contagem) race "$tag" "$c" "$size" "${COUNT_DELAY:-2}" --touch ;;
			contagem_online) race "$tag" "$c" "$size" "${COUNT_DELAY:-2}" --touch --auto-throttle-as=online_vip ;;
			vip) garage "$tag" "$c" "$size" --t496=vip ;;
		esac
	done
done
ls "$OUT"
