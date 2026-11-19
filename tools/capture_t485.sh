#!/usr/bin/env bash
# T-485: capturas do menu de PERFIL (abas Foto, Nome, Voz masculina/feminina, Carreira; foto propria; ingles) no PC
# (960x540) e na largura de celular (1200x540), o menu principal com a foto no canto, a abertura do duelo e a tela de
# vitoria/derrota com a foto e o nome, e o mapa da Campanha com a foto sobre o caminhao; folha da galeria e folha de
# contato. Sempre perfil de demonstracao (--profile-demo / --decorated / --campaign-demo), nunca o do Marco.
# Uso (raiz do projeto, Git Bash): bash tools/capture_t485.sh [PASTA]   (padrao docs/capturas_t485)
#   CASES="perfil_foto_960 menu_1200" = so esses. Abre uma janela por caso (headless nao desenha).
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t485}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
PHOTO_SRC="$(cd game/assets/ui/portraits && pwd -W)/mechanic.png"     # uma imagem qualquer do projeto como "foto do celular"
ALL="perfil_foto_960 perfil_foto_1200 perfil_foto_propria_1200 perfil_nome_960 perfil_nome_1200 perfil_voz_m_960"
ALL="$ALL perfil_voz_f_1200 perfil_carreira_960 perfil_carreira_1200 perfil_carreira_fim_1200 perfil_en_1200"
ALL="$ALL menu_960 menu_1200 mapa_1200 duelo_1200 vitoria_1200 derrota_960"
CASES="${CASES:-$ALL}"
DEMO="--profile-demo --profile-avatar=av_m02"
menu() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 120 "$GODOT" --path game --resolution "$res" --position 0,0 res://scenes/menu/main_menu.tscn -- --no-prefetch \
		--shot-delay=5 "$@" --shot="$ABS/$name.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error: [^F]" | head -5
}
race() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 150 "$GODOT" --path game --resolution "$res" res://scenes/race/race3d.tscn -- --window="$res" --route=kanto_1_coast \
		--decorated --profile-avatar=av_m02 "--profile-name=Tigre de Osaka" "$@" --shot="$ABS/$name.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error: [^F]" | head -5
}
for c in $CASES; do
	res=960x540
	[ "${c##*_}" = 1200 ] && res=1200x540
	case "$c" in
		perfil_foto_propria_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=photo --profile-photo="$PHOTO_SRC" ;;
		perfil_foto_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=photo ;;
		perfil_nome_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=name ;;
		perfil_voz_m_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=voice ;;
		perfil_voz_f_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=voice --voice-tab=f --voice-listen=1 ;;
		perfil_carreira_fim_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=career --profile-scroll=end ;;
		perfil_carreira_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=career ;;
		perfil_en_*) menu "$c" "$res" --screen=profile $DEMO --profile-tab=career --lang=en ;;
		menu_*) menu "$c" "$res" $DEMO ;;
		mapa_*) menu "$c" "$res" --screen=campaign --campaign-demo=meio --profile-avatar=av_m02 --campaign-map=settle ;;
		duelo_*)   # quadros da propria abertura (DuelPlan.SHOT_TIMES); 6,0 s = faixas dos pilotos no lugar
			echo "== $c $res"
			mkdir -p "$OUT/duelo_tmp"
			timeout 150 "$GODOT" --path game --fixed-fps 60 --quit-after 560 --resolution "$res" res://scenes/race/race3d.tscn -- 				--window="$res" --route=kanto_1_coast --decorated --profile-avatar=av_m02 "--profile-name=Tigre de Osaka" 				--intro=full --no-events --no-rain --shots="$ABS/duelo_tmp" 2>&1 | grep -E "SCRIPT ERROR|Parse Error: [^F]" | head -5
			cp "$OUT/duelo_tmp/abertura_06.00s_1.png" "$OUT/$c.png" 2>/dev/null && echo "CAPTURA: $OUT/$c.png"
			rm -rf "$OUT/duelo_tmp" ;;
		vitoria_*) race "$c" "$res" --demo=result --result-at=9 --shot-delay=5 ;;
		derrota_*) race "$c" "$res" --demo=result_lose --result-at=9 --shot-delay=5 ;;
	esac
done
"${GODOT_CONSOLE:-$GODOT}" --headless --path game -s res://tools_dev/avatar_sheet_t485.gd -- --out="$ABS/galeria_avatares.png" 2>&1 | grep -E "AVATAR_SHEET" | head -2
LIST=""
for c in $ALL; do [ -f "$OUT/$c.png" ] && LIST="$LIST $ABS/$c.png"; done
"${GODOT_CONSOLE:-$GODOT}" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$ABS/contact_sheet.png" --cols=3 --w=600 $LIST 2>&1 | grep -E "FOLHA|ERROR" | head -3
ls -1 "$OUT"
