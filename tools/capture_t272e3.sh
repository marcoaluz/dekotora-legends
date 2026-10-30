#!/usr/bin/env bash
# T-272 etapa 3: prints da garagem sem as pecas retiradas (lista de encaixes aberta em FRENTE, LATERAL e TRASEIRA),
# grade x frisos, peca que nao cabe (foguete na graneleira), aviso do reembolso. Precisa de janela (nao roda com
# --headless). Perfil de teste (--demo), nunca o real. Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t272e3.sh [PASTA] [RES ...]     (padrao: docs/capturas_t272_e3, as 3 resolucoes)
#   CASES="frente_lista nao_cabe" bash tools/capture_t272e3.sh
set -u
OUT="${1:-docs/capturas_t272_e3}"
shift || true
RESES="${*:-1920x1080 1600x900 1366x768}"
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
GAME="${GAME:-game}"
case "$OUT" in /*|[A-Za-z]:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
mkdir -p "$OUT"
CASES="${CASES:-frente_lista teto_lista lateral_lista traseira_lista rodas grade_friso nao_cabe reembolso}"
shot() {   # res, nome, argumentos...
	local res="$1" name="$2"; shift 2
	"$GODOT" --path "$GAME" --resolution "$res" --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size="$res" "$@" \
		--shot="$OUT/${res}_${name}.png" > /dev/null 2>&1
	echo "$OUT/${res}_${name}.png"
}
for res in $RESES; do
	for c in $CASES; do
		case "$c" in
			frente_lista) shot "$res" frente_lista --slot=front_bumper --slot-list ;;
			teto_lista) shot "$res" teto_lista --slot=visor --slot-list --day ;;
			lateral_lista) shot "$res" lateral_lista --slot=mural --slot-list --day ;;
			traseira_lista) shot "$res" traseira_lista --slot=rear_bumper --slot-list ;;
			rodas) shot "$res" rodas --slot=hubcaps --day ;;
			grade_friso) shot "$res" grade_friso --preview=front_trim_set --day ;;
			nao_cabe) shot "$res" nao_cabe --body=graneleira --noparts --slot=rocket --preview=rocket_round --day ;;
			reembolso) shot "$res" reembolso --retired-demo --slot=front_bumper ;;
		esac
	done
done
