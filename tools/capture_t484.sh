#!/usr/bin/env bash
# T-484: capturas do seletor de voz do jogador (componente VoicePicker do kit) no cadastro (passo SUA VOZ NO RADIO) e na
# garagem (MECANICA > BUZINA), no PC (960x540) e na largura de celular (1200x540), fileira MASCULINAS e FEMININAS,
# tocando a amostra (onda acesa + legenda no radio), com os nomes propostos (--voice-names) e em ingles; folha de contato.
# Uso (raiz do projeto, Git Bash): bash tools/capture_t484.sh [PASTA]   (padrao docs/capturas_t484)
#   CASES="cadastro_m_960 garagem_f_1200" = so esses. Abre uma janela por caso (headless nao desenha). Perfil de demonstracao.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t484}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
ALL="cadastro_m_960 cadastro_f_960 cadastro_m_1200 cadastro_f_1200 cadastro_ouvir_1200 cadastro_nomes_1200"
ALL="$ALL garagem_m_960 garagem_f_960 garagem_m_1200 garagem_f_1200 cadastro_en_1200"
CASES="${CASES:-$ALL}"
menu() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 120 "$GODOT" --path game --resolution "$res" --position 0,0 res://scenes/menu/main_menu.tscn -- --onboarding=voice \
		--shot-delay=6 "$@" --shot="$ABS/$name.png" 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
}
garage() {   # nome, resolucao, argumentos...
	local name="$1" res="$2"
	shift 2
	echo "== $name $res"
	timeout 120 "$GODOT" --path game --resolution "$res" --position 0,0 res://scenes/garage/garage.tscn -- --demo \
		--shot-size="$res" --tab=mech --cat=horn --voice-scroll --no-mechanic-talk "$@" --shot="$ABS/$name.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
}
for c in $CASES; do
	res=960x540
	[ "${c##*_}" = 1200 ] && res=1200x540
	case "$c" in
		cadastro_m_*) menu "$c" "$res" ;;
		cadastro_f_*) menu "$c" "$res" --voice-tab=f ;;
		cadastro_ouvir_*) menu "$c" "$res" --voice-listen=2 ;;
		cadastro_nomes_*) menu "$c" "$res" --voice-names --voice-listen=3 ;;
		cadastro_en_*) menu "$c" "$res" --lang=en --voice-tab=f ;;
		garagem_m_*) garage "$c" "$res" ;;
		garagem_f_*) garage "$c" "$res" --voice-tab=f --voice-listen=1 ;;
	esac
done
LIST=""
for c in $ALL; do [ -f "$OUT/$c.png" ] && LIST="$LIST $ABS/$c.png"; done
"${GODOT_CONSOLE:-$GODOT}" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$ABS/contact_sheet.png" --cols=3 --w=600 $LIST 2>&1 | grep -E "FOLHA|ERROR" | head -3
ls -1 "$OUT"
