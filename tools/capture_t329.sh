#!/usr/bin/env bash
# T-329: prints do menu com o PREDIO GRANDE ao fundo (IBuilding49, transportadora 丸八運輸) e a GARAGEM NOVA (galpao
# Warehouse com 2 portas de enrolar que sobem e oficina acesa por dentro). PC 1920x1080 (Forward+, Ultra), celular
# 2400x1080 (renderizador do celular, qualidade Media) e Baixa (celular, qualidade Baixa).
# Uso (raiz do projeto, Git Bash; precisa de janela; um Godot por vez, nunca junto com o Blender):
#   bash tools/capture_t329.sh PASTA [pc] [cel] [baixa] [-- extras]   (sem grupos = pc + cel)
# Grava PASTA/<pc|cel|baixa>_<cena>.png. Cenas: inicio (vitrine), garagem (camera na garagem, portas abertas),
# garagem_fechada (a camera chegando, portas ainda fechadas), fretes, campanha, visao (lugar do SAIR: patio inteiro).
# "Antes" (sem a T-329): bash tools/capture_t329.sh docs/capturas_t329/antes pc cel -- --no-t329
# ONLY="inicio garagem" = so essas cenas.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t329/depois}"
shift || true
WANT=""
EXTRA=()
while [ $# -gt 0 ]; do
	if [ "$1" = "--" ]; then shift; EXTRA=("$@"); break; fi
	WANT="$WANT $1"
	shift
done
WANT="${WANT:- pc cel}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # grupo, nome, atraso, argumentos extras...
	local grp="$1" name="$2" delay="$3"
	shift 3
	if [ -n "$ONLY" ]; then case " $ONLY " in *" $name "*) ;; *) return ;; esac; fi
	local size=1920x1080 pre="" q=3
	if [ "$grp" = "cel" ]; then size=2400x1080; pre="--rendering-method gl_compatibility"; q=1; fi
	if [ "$grp" = "baixa" ]; then size=2400x1080; pre="--rendering-method gl_compatibility"; q=0; fi
	timeout 150 "$GODOT" --path game $pre --resolution "$size" res://scenes/menu/main_menu.tscn -- --window="$size" \
		--no-prefetch --lang=pt-BR --quality=$q "$@" "${EXTRA[@]}" --shot="$ABS/${grp}_${name}.png" --shot-delay="$delay" 2>&1 \
		| grep -E "SCRIPT ERROR|Parse Error|ERROR:|T329" | grep -v "race3d.tscn" | head -6
}
for grp in pc cel baixa; do
	case " $WANT " in *" $grp "*) ;; *) continue ;; esac
	shot $grp inicio 4
	shot $grp garagem 5 --menu-focus=garage
	shot $grp garagem_fechada 0.35 --menu-focus=garage
	shot $grp fretes 5 --menu-focus=freight
	shot $grp campanha 5 --menu-focus=campaign
	shot $grp visao 5 --menu-focus=quit
done
ls "$OUT"
