#!/usr/bin/env bash
# T-493: prints das VAGAS DE CAMINHAO na garagem (MODELO > VAGAS) em 960x540 (base) e no celular 2400x1080 (renderizador
# Compatibility, como no aparelho). Liga so nesta execucao o interruptor das vagas (--shop=vagas_caminhao,vip; build de
# depuracao) e usa o perfil de demonstracao (--demo grava em user://demo_profile.json; nunca o perfil do Marco).
# Precisa de janela (nao roda com --headless). Um processo do Godot por vez (PC com pouca memoria).
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t493.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t493, 960x540 e 2400x1080)
#   CASES="vagas ingles" bash tools/capture_t493.sh       (so alguns casos)
# Casos: vagas (as 4 vagas: principal, livre, gema 1.500, VIP), caminhao (tocou no baú rosa: ele na plataforma com
# DEFINIR COMO PRINCIPAL), livre (vaga livre: ESCOLHER CAMINHAO), bloqueada (vaga de gema: DESTRAVAR), escolher (a
# lista de modelos da vaga livre), trancado (o VIP acabou: qual caminhao fica trancado), ingles (vagas em ingles).
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t493}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
GAME="${GAME:-game}"
ALL="vagas caminhao livre bloqueada escolher trancado ingles"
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
			vagas) shot "$tag" "$c" "$size" --t493=slots ;;
			caminhao) shot "$tag" "$c" "$size" --t493=view ;;
			livre) shot "$tag" "$c" "$size" --t493=free ;;
			bloqueada) shot "$tag" "$c" "$size" --t493=blocked ;;
			escolher) shot "$tag" "$c" "$size" --t493=pick ;;
			trancado) shot "$tag" "$c" "$size" --t493=locked ;;
			ingles) shot "$tag" "$c" "$size" --t493=slots --lang=en ;;
		esac
	done
done
ls "$OUT"
