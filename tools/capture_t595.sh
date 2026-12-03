#!/usr/bin/env bash
# T-595: capturas do logo da empresa (precisa de janela; rode na raiz do projeto, Git Bash).
# Uso: bash tools/capture_t595.sh [PASTA] [RES] [ESCALA]
#   RES padrao 1200x540 (= 2400x1080 / 2712x1220); ESCALA = fator do UiScale (1 = PC, 1.3 = celular, T-586).
# Grava PASTA/<tela>_<RES>_x<ESCALA>.png: 1_logo (a tela do logo na abertura de verdade), 2_carregamento, 3_titulo,
# 4_idade, 5_boas_vindas (login), 6_creditos; e PASTA/ordem_<...>.txt com as linhas do console da abertura real
# (LOGO_T595 / LOAD_T473), que mostram a ordem: logo -> carregamento -> titulo.
# A abertura real roda com APPDATA isolado (pasta temporaria): o perfil e a conta do Marco nao mudam.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t595}"
RES="${2:-1200x540}"
SC="${3:-1}"
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_x${SC}"
ISO="$(mktemp -d)"
TOUCH=""
[ "$SC" != "1" ] && TOUCH="--touch"
M=res://scenes/menu/main_menu.tscn
run() {   # nome, cena ("" = abertura normal pelo main.tscn), argumentos...
	local name="$1" scene="$2"
	shift 2
	echo "== $name"
	APPDATA="$ISO" timeout 60 "$GODOT" --path game --resolution "$RES" $scene -- --ui-scale="$SC" --no-signature $TOUCH "$@" 2>&1 \
		| grep -E "CAPTURA|LOGO_T595|LOAD_T473|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use" | head -12
}
run 1_logo "" --logo --logo-shot="$ABS_OUT/1_logo_${TAG}.png" --quit-after-logo
run 2_carregamento res://scenes/ui/TelaCarregamento.tscn --loading-demo=0.42 --loading-kind=menu --loading-stage=none \
	--loading-freeze --loading-tip=3 --shot="$ABS_OUT/2_carregamento_${TAG}.png" --shot-delay=1.5
run 3_titulo $M --title --title-account=guest --no-prefetch --shot="$ABS_OUT/3_titulo_${TAG}.png" --shot-delay=4
run 4_idade $M --legal=age --no-prefetch --shot="$ABS_OUT/4_idade_${TAG}.png" --shot-delay=3
run 5_boas_vindas $M --onboarding --no-prefetch --shot="$ABS_OUT/5_boas_vindas_${TAG}.png" --shot-delay=3.5
run 6_creditos $M --screen=options --options-tab=account --account-demo=credits --no-prefetch \
	--shot="$ABS_OUT/6_creditos_${TAG}.png" --shot-delay=3
echo "== ordem da abertura real (sem flags de captura)"
APPDATA="$ISO" timeout 25 "$GODOT" --path game --resolution "$RES" -- --ui-scale="$SC" --no-signature 2>&1 \
	| grep -E "LOGO_T595|LOAD_T473|LOAD_T208|SCRIPT ERROR|ERROR:" | grep -v "resources still in use" | tee "$OUT/ordem_${TAG}.txt"
rm -rf "$ISO"
