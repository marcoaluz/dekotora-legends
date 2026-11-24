#!/usr/bin/env bash
# T-496: prints do VIP em 960x540 (base) e no celular 2400x1080 (renderizador Compatibility, como no aparelho). Liga so
# nesta execucao o interruptor do VIP (--shop=vip; build de depuracao) e o VIP de TESTE da loja falsa (sem cobranca),
# sempre no perfil de demonstracao (--demo / --profile-demo gravam em user://demo_profile.json; nunca o do Marco).
# Precisa de janela (nao roda com --headless). Um Godot por vez.
# Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t496.sh [PASTA] [TAMANHOS...]     (padrao: docs/capturas_t496, 960x540 e 2400x1080)
#   CASES="vip cartao" bash tools/capture_t496.sh         (so alguns casos)
# Casos da garagem: vip (tela do VIP, assinante), vip_nao (nao assinante, vindo da tecla FOTO), oficina (2 mecanicos e o
# vale diario), modelos (MODELO > SALVOS 12/15), foto (modo foto mirando), cartao (cartao para compartilhar), ingles.
# Casos do perfil: perfil_selo (selo VIP e a tecla VIP), perfil_nome (aba Nome: 1 troca por semana, espera).
# Cada print: PASTA/<pc|celular>_<tamanho>_<caso>.png.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t496}"
shift 2>/dev/null
SIZES="${*:-960x540 2400x1080}"
GAME="${GAME:-game}"
ALL="vip vip_nao oficina modelos foto cartao ingles perfil_selo perfil_nome"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
garage() {   # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 120 "$GODOT" --path "$GAME" $extra --resolution "$size" --position 0,0 res://scenes/garage/garage.tscn -- \
		--demo --shop=vip --no-mechanic-talk --shot-size="$size" "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
menu() {     # tag, caso, tamanho, argumentos...
	local tag="$1" name="$2" size="$3"
	shift 3
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 120 "$GODOT" --path "$GAME" $extra --resolution "$size" --position 0,0 res://scenes/menu/main_menu.tscn -- \
		--no-prefetch --window="$size" --shot-delay=5 --shop=vip --vip=on --screen=profile --profile-demo \
		--profile-avatar=av_m02 "$@" --shot="$ABS/${tag}_${name}.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	for c in ${CASES:-$ALL}; do
		case "$c" in
			vip) garage "$tag" "$c" "$size" --t496=vip ;;
			vip_nao) garage "$tag" "$c" "$size" --t496=vip_none ;;
			oficina) garage "$tag" "$c" "$size" --eco=reparo_tempo --t496=repair ;;
			modelos) garage "$tag" "$c" "$size" --t496=presets ;;
			foto) garage "$tag" "$c" "$size" --t496=photo ;;
			cartao) garage "$tag" "$c" "$size" --t496=card ;;
			ingles) garage "$tag" "$c" "$size" --t496=vip --lang=en ;;
			perfil_selo) menu "$tag" "$c" "$size" --profile-tab=photo ;;
			perfil_nome) menu "$tag" "$c" "$size" --profile-tab=name --t496-renamed ;;
		esac
	done
done
ls "$OUT"
