#!/usr/bin/env bash
# T-323: prints da casinha de Fretes (com o atendente) e da mesa do mapa da Campanha (estantes ao fundo) no menu,
# PC 1920x1080 (Forward+, Ultra) e celular 2400x1080 (renderizador do celular, qualidade Media), mais a Baixa.
# Uso (raiz do projeto, Git Bash; precisa de janela; um Godot por vez):
#   bash tools/capture_t323.sh PASTA [pc] [cel] [baixa]      (sem grupos = pc + cel)
# Grava PASTA/<pc|cel|baixa>_<cena>.png. Cenas: inicio (vitrine), fretes (camera no balcao), fretes_cumprimento
# (o atendente olha e acena), mercado (tela do mercado aberta: ele se curva), campanha (mesa do mapa),
# campanha_tela (tela da Campanha aberta). ONLY="fretes_cumprimento campanha" = so essas cenas.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t323/depois}"
shift || true
WANT="${*:-pc cel}"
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
		--no-prefetch --lang=pt-BR --quality=$q "$@" --shot="$ABS/${grp}_${name}.png" --shot-delay="$delay" 2>&1 \
		| grep -E "SCRIPT ERROR|Parse Error|ERROR:|T323" | grep -v "race3d.tscn" | head -6
}
for grp in pc cel baixa; do
	case " $WANT " in *" $grp "*) ;; *) continue ;; esac
	shot $grp inicio 4
	shot $grp fretes 5 --menu-focus=freight
	shot $grp fretes_cumprimento 2.3 --menu-focus=freight
	shot $grp mercado 3 --screen=market
	shot $grp campanha 5 --menu-focus=campaign
	shot $grp campanha_tela 4 --screen=campaign
done
ls "$OUT"
