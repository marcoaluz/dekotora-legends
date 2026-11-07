#!/usr/bin/env bash
# T-334: prints do MERCADO DE FRETES refeito com o kit de UI (T-328 fase 2, tela 2 de 4) em PC 1920x1080 / 1366x768
# e celular 2400x1080 (o celular usa o renderizador Compatibility e a qualidade Media, como no aparelho). Sempre com
# perfil de demonstracao (--demo-body / --campaign-demo gravam em user://demo_profile.json; nunca o perfil do Marco).
# Precisa de janela (nao roda com --headless). Um processo do Godot por vez (PC com pouca memoria).
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t334.sh [PASTA] [TAMANHOS...]          (padrao: docs/capturas_t334/depois, os 3 tamanhos)
#   GAME=../copia_antiga/game bash tools/capture_t334.sh docs/capturas_t334/antes   (o "antes" numa copia)
#   CASES="padrao ingles" bash tools/capture_t334.sh PASTA 1920x1080                (so alguns casos)
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
# Casos: padrao (Fama 500, tudo liberado), inicio (perfil novo: trechos com cadeado), recusa (o rival recusa),
# recusa_folha (a folha de um contrato que o rival recusa), graneleira (contratos que pedem bau), ingles, reduzir ("Reduzir efeitos da interface"), rolado (lista no fim),
# entregue (com o ultimo frete entregue no rodape; --market-demo=done so existe no codigo novo).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t334/depois}"
shift 2>/dev/null
SIZES="${*:-1920x1080 1366x768 2400x1080}"
GAME="${GAME:-game}"
ALL="padrao inicio recusa recusa_folha graneleira ingles reduzir rolado entregue"
SMALL="padrao inicio recusa ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local pre="" q=3
	if [ "$size" = "2400x1080" ]; then pre="--rendering-method gl_compatibility"; q=1; fi
	timeout 150 "$GODOT" --path "$GAME" $pre --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --quality=$q --screen=market "$@" --shot="$ABS/${tag}_${name}.png" --shot-delay=3 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	list="${CASES:-$ALL}"
	[ -z "${CASES:-}" ] && [ "$size" = "1366x768" ] && list="$SMALL"
	for c in $list; do
		case "$c" in
			padrao) shot "$tag" "$c" "$size" --demo-body=base --lang=pt-BR ;;
			inicio) shot "$tag" "$c" "$size" --campaign-demo=novo --lang=pt-BR ;;
			recusa) shot "$tag" "$c" "$size" --campaign-demo=recusa --lang=pt-BR ;;
			recusa_folha) shot "$tag" "$c" "$size" --campaign-demo=recusa --lang=pt-BR --market-pick=-1 ;;
			graneleira) shot "$tag" "$c" "$size" --demo-body=graneleira --lang=pt-BR ;;
			ingles) shot "$tag" "$c" "$size" --campaign-demo=recusa --lang=en ;;
			reduzir) shot "$tag" "$c" "$size" --demo-body=base --lang=pt-BR --reduce-ui-fx ;;
			rolado) shot "$tag" "$c" "$size" --campaign-demo=novo --lang=pt-BR --market-scroll=end ;;
			entregue) shot "$tag" "$c" "$size" --demo-body=base --lang=pt-BR --market-demo=done ;;
		esac
	done
done
ls "$OUT"
