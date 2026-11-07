#!/usr/bin/env bash
# T-333: prints da GARAGEM refeita com o kit de UI (T-328 fase 2, tela 1 de 4) em PC 1920x1080 / 1366x768 e celular
# 2400x1080 (o celular usa o renderizador Compatibility, como no aparelho). Sempre com o perfil de demonstracao
# (--demo grava em user://demo_profile.json; nunca o perfil do Marco). Precisa de janela (nao roda com --headless).
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t333.sh [PASTA] [TAMANHOS...]        (padrao: docs/capturas_t333/depois, os 3 tamanhos)
#   GAME=../copia_antiga/game bash tools/capture_t333.sh docs/capturas_t333/antes   (o "antes" numa copia)
#   CASES="modelo previa" bash tools/capture_t333.sh PASTA 1920x1080                (so alguns casos)
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png. Um processo do Godot por vez (PC com pouca memoria).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t333/depois}"
shift 2>/dev/null
SIZES="${*:-1920x1080 1366x768 2400x1080}"
GAME="${GAME:-game}"
ALL="modelo encaixes previa sem_dinheiro pintura luzes adesivos mecanica buzina reparo salvos cabine ingles reduzir"
SMALL="modelo encaixes previa pintura mecanica ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 120 "$GODOT" --path "$GAME" $extra --resolution "$size" --position 0,0 res://scenes/garage/garage.tscn -- \
		--demo --shot-size="$size" "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	list="${CASES:-$ALL}"
	[ -z "${CASES:-}" ] && [ "$size" = "1366x768" ] && list="$SMALL"
	for c in $list; do
		case "$c" in
			modelo) shot "$tag" "$c" "$size" --tab=model ;;
			cabine) shot "$tag" "$c" "$size" --tab=model --cat=cab ;;
			encaixes) shot "$tag" "$c" "$size" --tab=parts --cat=side --slot-list --day ;;
			previa) shot "$tag" "$c" "$size" --preview=fb_wrap_lamps ;;
			sem_dinheiro) shot "$tag" "$c" "$size" --preview=visor_gold_lights --fame=0 --noparts ;;
			pintura) shot "$tag" "$c" "$size" --deco=paint --day ;;
			luzes) shot "$tag" "$c" "$size" --deco=lights ;;
			adesivos) shot "$tag" "$c" "$size" --deco=decals --decals --day ;;
			mecanica) shot "$tag" "$c" "$size" --tab=mech ;;
			buzina) shot "$tag" "$c" "$size" --tab=mech --cat=horn ;;
			reparo) shot "$tag" "$c" "$size" --tab=repair --damage ;;
			salvos) shot "$tag" "$c" "$size" --t273=preset_list ;;
			ingles) shot "$tag" "$c" "$size" --preview=fb_wrap_lamps --lang=en ;;
			reduzir) shot "$tag" "$c" "$size" --slot=visor --reduce-ui-fx ;;
		esac
	done
done
ls "$OUT"
