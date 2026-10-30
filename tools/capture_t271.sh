#!/usr/bin/env bash
# T-271: prints da garagem nova nas 3 resolucoes 16:9 (1920x1080, 1600x900, 1366x768), dia e noite, varias categorias,
# com e sem miniatura. Precisa de janela (nao roda com --headless). Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t271.sh [PASTA] [RES ...]       (padrao: docs/capturas_t271, as 3 resolucoes)
#   GAME=../outra_copia/game bash tools/capture_t271.sh PASTA    (ex.: o "antes" numa copia antiga)
# Cada print: PASTA/<res>_<caso>.png. Perfil de teste (--demo), nunca o real.
set -u
OUT="${1:-docs/capturas_t271}"
shift || true
RESES="${*:-1920x1080 1600x900 1366x768}"
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
GAME="${GAME:-game}"
case "$OUT" in /*|[A-Za-z]:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
mkdir -p "$OUT"
CASES="${CASES:-modelo frente_noite frente_dia previa lateral_dia rodas teto traseira pintura luzes adesivos mecanica reparo cabine sem_dinheiro}"
shot() {   # res, nome, argumentos...
	local res="$1" name="$2"; shift 2
	"$GODOT" --path "$GAME" --resolution "$res" --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size="$res" "$@" \
		--shot="$OUT/${res}_${name}.png" > /dev/null 2>&1
	echo "$OUT/${res}_${name}.png"
}
for res in $RESES; do
	for c in $CASES; do
		case "$c" in
			modelo) shot "$res" modelo --tab=model ;;
			cabine) shot "$res" cabine --tab=model --cat=cab ;;
			frente_noite) shot "$res" frente_noite --slot=front_bumper ;;
			frente_dia) shot "$res" frente_dia --slot=grille --day ;;
			previa) shot "$res" previa --preview=fb_wrap_lamps ;;
			lateral_dia) shot "$res" lateral_dia --slot=side_skirts --day ;;
			rodas) shot "$res" rodas --slot=hubcaps ;;
			teto) shot "$res" teto --slot=visor --day ;;
			traseira) shot "$res" traseira --slot=rear_bumper ;;
			pintura) shot "$res" pintura --deco=paint --day ;;
			luzes) shot "$res" luzes --deco=lights ;;
			adesivos) shot "$res" adesivos --deco=decals --decals --day ;;
			mecanica) shot "$res" mecanica --tab=mech ;;
			reparo) shot "$res" reparo --tab=repair --damage ;;
			sem_dinheiro) shot "$res" sem_dinheiro --preview=visor_gold_lights --fame=0 --noparts ;;
		esac
	done
done
