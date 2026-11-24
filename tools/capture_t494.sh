#!/usr/bin/env bash
# T-494: prints do PREDIO DA LOJA no patio do menu e da tela da Loja, em 960x540 (base) e no celular 2400x1080
# (renderizador Compatibility, qualidade Media, como no aparelho). Os interruptores da loja so ligam nesta execucao
# (--shop=...; build de depuracao) e sempre no perfil de demonstracao (--profile-demo grava em user://demo_profile.json;
# nunca o do Marco). As compras de teste usam a LOJA FALSA (sem cobranca): --t494-buy=...
# Precisa de janela (nao roda com --headless). Um Godot por vez.
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t494.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t494, 960x540 e 2400x1080)
#   CASES="predio gemas" bash tools/capture_t494.sh       (so alguns casos)
# Casos: predio (camera na Loja, beta: placa EM BREVE), em_breve (porta da Loja no beta), predio_aberto (interruptores
# ligados: placa ABERTO), gemas, vip, kits, passe, extras, historico (depois de compras de teste), ingles (aba GEMAS em en).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t494}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
ALL="predio em_breve predio_aberto gemas vip kits passe extras historico ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 150 "$GODOT" --path game $extra --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=1 --profile-demo --shot-delay=5 "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-$ALL}; do
		case "$c" in
			predio) shot "$tag" "$c" "$size" --menu-focus=shop ;;
			em_breve) shot "$tag" "$c" "$size" --screen=shop ;;
			predio_aberto) shot "$tag" "$c" "$size" --menu-focus=shop --shop=all ;;
			gemas) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=gems ;;
			vip) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=vip ;;
			kits) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=kits ;;
			passe) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=pass ;;
			extras) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=extras ;;
			historico) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=extras --t494-buy=gems_1100,gems_starter,pass_s1_premium ;;
			ingles) shot "$tag" "$c" "$size" --shop=all --screen=shop --shop-tab=gems --lang=en ;;
		esac
	done
done
ls "$OUT"
