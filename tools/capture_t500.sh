#!/usr/bin/env bash
# T-500: prints do caminhao = CABINE + BAU, editar qualquer caminhao e mecanica por caminhao (garagem, MODELO > VAGAS) em
# 960x540 (base) e no celular 2400x1080 (renderizador Compatibility, como no aparelho). Liga so nesta execucao o
# interruptor das vagas (--shop=vagas_caminhao,vip; build de depuracao) e usa o perfil de demonstracao (--demo grava em
# user://demo_profile.json; nunca o perfil do Marco). Precisa de janela (nao roda com --headless). Um Godot por vez.
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t500.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t500, 960x540 e 2400x1080)
#   CASES="vagas ingles" bash tools/capture_t500.sh       (so alguns casos)
# Casos: vagas (vaga 2 EM EDICAO: EDITAR + DEFINIR COMO PRINCIPAL), editando (aba PECAS com o selo EDITANDO VAGA 2),
# mecanica (MECANICA > Motor do caminhao em edicao: o de fabrica; o principal tem o V8), em_uso (Carroceria: o bau
# rosa EM USO NA VAGA 1, COMPRAR MAIS UM), escolher (vaga livre escolhendo o bau: o rosa em uso), ingles (vagas em ingles).
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t500}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
GAME="${GAME:-game}"
ALL="vagas editando mecanica em_uso escolher ingles"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 120 "$GODOT" --path "$GAME" $extra --resolution "$size" --position 0,0 res://scenes/garage/garage.tscn -- \
		--demo --shop=vagas_caminhao,vip --no-mechanic-talk --shot-size="$size" "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-$ALL}; do
		case "$c" in
			vagas) shot "$tag" "$c" "$size" --t500=slots ;;
			editando) shot "$tag" "$c" "$size" --t500=editing ;;
			mecanica) shot "$tag" "$c" "$size" --t500=mech --left-scroll=end ;;
			em_uso) shot "$tag" "$c" "$size" --t500=in_use --left-scroll=end ;;
			escolher) shot "$tag" "$c" "$size" --t500=pick --left-scroll=end ;;
			ingles) shot "$tag" "$c" "$size" --t500=slots --lang=en ;;
		esac
	done
done
ls "$OUT"
