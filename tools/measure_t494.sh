#!/usr/bin/env bash
# T-494: FPS e chamadas de desenho do menu COM o predio da Loja (depois) e SEM ele (antes, -- --no-t494), no PC simulando
# o celular (renderizador Compatibility, qualidade Media, 2400x1080) e no PC Ultra. Percorre as faixas do menu (MenuTour
# sem gravar quadros) com o medidor T-289 (-- --perf) e sem vsync. Perfil de demonstracao (nunca o do Marco).
# Uso (raiz do projeto, Git Bash; precisa de janela; um Godot por vez):
#   bash tools/measure_t494.sh [cel|pc|baixa ...]        (padrao: cel)
# Resultado: as linhas "PERF_T289" de cada execucao (FPS medio, pior segundo, chamadas, triangulos, video).
source "$(dirname "$0")/env.sh"
WANT="${*:-cel}"
TMP="${TMPDIR:-/tmp}/t494_tour"
mkdir -p "$TMP"
run() {   # grupo, nome, argumentos extras...
	local grp="$1" name="$2"
	shift 2
	local size=2400x1080 pre="--rendering-method gl_compatibility" q=1
	[ "$grp" = "pc" ] && { size=1920x1080; pre=""; q=3; }
	[ "$grp" = "baixa" ] && q=0
	echo "== $grp $name"
	timeout 200 "$GODOT" --path game $pre --disable-vsync --resolution "$size" res://scenes/menu/main_menu.tscn -- \
		--window="$size" --no-prefetch --profile-demo --quality=$q --perf --menu-tour="$TMP" --tour-no-frames "$@" 2>&1 \
		| grep -E "FPS medio|Desenho:|Memoria|SCRIPT ERROR|Parse Error" | head -6
}
for grp in $WANT; do
	run "$grp" "depois (menu inteiro)"
	run "$grp" "antes (menu inteiro, sem a Loja)" --no-t494
	run "$grp" "so a Loja (camera parada no predio)" --tour-ids=shop,shop,shop
done
