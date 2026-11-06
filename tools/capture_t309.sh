#!/usr/bin/env bash
# T-309 (sem escrita japonesa na interface): prints das telas em pt-BR e em ingles, PC 1920x1080 e celular 2400x1080.
# Uso (na raiz do projeto, Git Bash): bash tools/capture_t309.sh [PASTA] [telas...]
#   PASTA padrao: docs/capturas_t309. Telas: menu campanha diario opcoes opcoes_audio corrida duelo resultado garagem loja
#   (sem lista = todas). Nome do arquivo: <tela>_<pc|cel>_<pt|en>.png
# Precisa de janela (nao use --headless). GODOT=... troca o executavel.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t309}"
shift 1 2>/dev/null
LIST="${*:-menu campanha diario opcoes opcoes_audio corrida duelo resultado garagem loja}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
RACE=res://scenes/race/race3d.tscn
MENU=res://scenes/menu/main_menu.tscn
GARAGE=res://scenes/garage/garage.tscn
shot() {   # arquivo, cena, tamanho, argumentos...
	local name="$1" scene="$2" size="$3"
	shift 3
	echo "== $name ($size)"
	timeout 150 "$GODOT" --path game --resolution "$size" "$scene" -- --window="$size" --shot-size="$size" "$@" \
		--shot="$ABS/$name.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for lang in pt-BR en; do
	l=pt; [ "$lang" = "en" ] && l=en
	for size in 1920x1080 2400x1080; do
		tag=pc; [ "$size" = "2400x1080" ] && tag=cel
		touch=""; [ "$tag" = "cel" ] && touch="--touch"
		for s in $LIST; do
			n="${s}_${tag}_${l}"
			case "$s" in
				menu) shot "$n" $MENU $size --lang=$lang --shot-delay=4 ;;
				campanha) shot "$n" $MENU $size --lang=$lang --screen=campaign --shot-delay=3 ;;
				diario) shot "$n" $MENU $size --lang=$lang --screen=diary --shot-delay=3 ;;
				opcoes) shot "$n" $MENU $size --lang=$lang --screen=options --options-tab=controls --shot-delay=3 ;;
				opcoes_audio) shot "$n" $MENU $size --lang=$lang --screen=options --options-tab=audio --shot-delay=3 ;;
				corrida) shot "$n" $RACE $size --lang=$lang --route=kanto_1_coast --start=400 --voice-sub-demo $touch --shot-delay=6 ;;
				duelo) shot "$n" $RACE $size --lang=$lang --route=kanto_1_coast --intro=full --no-prefetch $touch --shot-delay=8.5 ;;
				resultado) shot "$n" $RACE $size --lang=$lang --route=kanto_1_coast --demo=result --result-at=9 ;;
				garagem) shot "$n" $GARAGE $size --lang=$lang --demo ;;
				loja) shot "$n" $GARAGE $size --lang=$lang --demo --slot=roof_paint ;;
				*) echo "tela desconhecida: $s" ;;
			esac
		done
	done
done
ls "$OUT"
