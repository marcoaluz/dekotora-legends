#!/usr/bin/env bash
# T-506: prints da garagem, MECANICA > SOM (sons de motor compraveis) em 960x540 (base) e no celular 2400x1080
# (renderizador Compatibility, como no aparelho). Perfil de demonstracao (--demo grava em user://demo_profile.json;
# nunca o perfil do Marco) e --eco=off (precos de hoje, mesmo que a economia nova esteja ligada nas Opcoes). Precisa de janela (nao roda com --headless). Um Godot por vez.
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t506.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t506, 960x540 e 2400x1080)
#   CASES="comprar ingles" bash tools/capture_t506.sh     (so alguns casos)
# Casos: padrao (nada comprado: Padrao EM USO), comprar (Cano Cantor e Seda Turbo comprados, o 1o em uso; ficha do
# Trovao V8 com COMPRAR e OUVIR), em_uso (ficha do Cano Cantor EM USO), usar (ficha da Seda Turbo: USAR ESTE SOM),
# gemas (com loja_gemas: botao COMPRAR COM 250 GEMAS), ingles (comprar em ingles).
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t506}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
GAME="${GAME:-game}"
ALL="padrao comprar em_uso usar gemas ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 120 "$GODOT" --path "$GAME" $extra --resolution "$size" --position 0,0 res://scenes/garage/garage.tscn -- \
		--demo --eco=off --no-mechanic-talk --shot-size="$size" "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-$ALL}; do
		case "$c" in
			padrao) shot "$tag" "$c" "$size" --t506=:standard ;;
			comprar) shot "$tag" "$c" "$size" --t506=flat_quad,jac:americana ;;
			em_uso) shot "$tag" "$c" "$size" --t506=flat_quad,jac:flat_quad ;;
			usar) shot "$tag" "$c" "$size" --t506=flat_quad,jac:jac ;;
			gemas) shot "$tag" "$c" "$size" --shop=loja_gemas --t506=flat_quad:canter ;;
			ingles) shot "$tag" "$c" "$size" --t506=flat_quad,jac:americana --lang=en ;;
		esac
	done
done
ls "$OUT"
