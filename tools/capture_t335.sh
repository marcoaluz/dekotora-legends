#!/usr/bin/env bash
# T-335: prints do DIARIO DE DIRECAO refeito com o kit de UI (T-328 fase 2, tela 3 de 4) em PC 1920x1080 / 1366x768
# e celular 2400x1080 (o celular usa o renderizador Compatibility e a qualidade Media, como no aparelho). Sempre com
# perfil de demonstracao (--demo-body / --campaign-demo gravam em user://demo_profile.json; nunca o perfil do Marco).
# Precisa de janela (nao roda com --headless). Um processo do Godot por vez (PC com pouca memoria).
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t335.sh [PASTA] [TAMANHOS...]          (padrao: docs/capturas_t335/depois, os 3 tamanhos)
#   CASES="recordes ingles" bash tools/capture_t335.sh PASTA 1920x1080                (so alguns casos)
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
# Casos: inicio (perfil novo: trechos com cadeado), recordes (trecho 1 vencido, trecho 2 perdido, trecho 3 bloqueado),
# tudo (todos vencidos), ingles, reduzir ("Reduzir efeitos da interface"), nova_carreira (a confirmacao aberta),
# entrada (a entrada no meio, 0,35 s).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t335/depois}"
shift 2>/dev/null
SIZES="${*:-1920x1080 1366x768 2400x1080}"
GAME="${GAME:-game}"
ALL="inicio recordes tudo ingles reduzir nova_carreira entrada"
SMALL="recordes ingles nova_carreira"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, atraso, argumentos...
	local tag="$1" name="$2" size="$3" delay="$4"
	shift 4
	local pre="" q=3
	if [ "$size" = "2400x1080" ]; then pre="--rendering-method gl_compatibility"; q=1; fi
	timeout 150 "$GODOT" --path "$GAME" $pre --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=$q --screen=diary "$@" --shot="$ABS/${tag}_${name}.png" --shot-delay=$delay 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	list="${CASES:-$ALL}"
	[ -z "${CASES:-}" ] && [ "$size" = "1366x768" ] && list="$SMALL"
	for c in $list; do
		case "$c" in
			inicio) shot "$tag" "$c" "$size" 3 --campaign-demo=novo --lang=pt-BR ;;
			recordes) shot "$tag" "$c" "$size" 3 --campaign-demo=recusa --lang=pt-BR --diary-demo=records ;;
			tudo) shot "$tag" "$c" "$size" 3 --demo-body=base --lang=pt-BR --diary-demo=all ;;
			ingles) shot "$tag" "$c" "$size" 3 --campaign-demo=recusa --lang=en --diary-demo=records ;;
			reduzir) shot "$tag" "$c" "$size" 3 --campaign-demo=recusa --lang=pt-BR --diary-demo=records --reduce-ui-fx ;;
			nova_carreira) shot "$tag" "$c" "$size" 3 --campaign-demo=recusa --lang=pt-BR --diary-demo=career ;;
			entrada) shot "$tag" "$c" "$size" 0.35 --campaign-demo=recusa --lang=pt-BR --diary-demo=records ;;
		esac
	done
done
ls "$OUT"
