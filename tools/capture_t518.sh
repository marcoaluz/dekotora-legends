#!/usr/bin/env bash
# T-518: prints do MERCADO DE FRETES com escolha livre da rota (10 rotas, carimbo FEITA, amanhecer) em PC 1920x1080 e
# celular 2400x1080 (renderizador Compatibility, qualidade Media, como no aparelho), e a aba "Rotas de frete" do Modo
# Criador em 960x540. Sempre com perfil de demonstracao (--demo-body / --campaign-demo; nunca o perfil do Marco).
# Precisa de janela. Um processo do Godot por vez (PC com pouca memoria).
# Uso (raiz do projeto, Git Bash):  bash tools/capture_t518.sh [PASTA] [TAMANHOS...]   (padrao: docs/capturas_t518)
# Casos: feitas (Fama 500, rotas ja jogadas: r01 FEITA x2 com tempo, r03 so FEITA, r05), aberta_r08 (montanha aberta,
# lista rolada), inicio (perfil novo: trechos bloqueados em vidro, so OUVIR), ingles.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t518}"
shift 2>/dev/null
SIZES="${*:-1920x1080 2400x1080}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local pre="" q=3
	if [ "$size" = "2400x1080" ]; then pre="--rendering-method gl_compatibility"; q=1; fi
	timeout 150 "$GODOT" --path game $pre --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=$q --screen=market "$@" --shot="$ABS/${tag}_${name}.png" --shot-delay=3 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-feitas aberta_r08 inicio ingles}; do
		case "$c" in
			feitas) shot "$tag" "$c" "$size" --demo-body=base --lang=pt-BR --market-demo=played ;;
			aberta_r08) shot "$tag" "$c" "$size" --demo-body=base --lang=pt-BR --market-demo=played --market-route=r08 ;;
			inicio) shot "$tag" "$c" "$size" --campaign-demo=novo --lang=pt-BR ;;
			ingles) shot "$tag" "$c" "$size" --demo-body=base --lang=en --market-demo=played ;;
		esac
	done
done
if [ -z "${CASES:-}" ]; then
	timeout 120 "$GODOT" --path game --resolution 960x540 --position 0,0 res://scenes/creator/freight_editor.tscn -- \
		--creator-freight --window=960x540 --shot="$ABS/editor_rotas_frete_960x540.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
fi
ls "$OUT"
