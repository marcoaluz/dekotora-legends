#!/usr/bin/env bash
# T-541: capturas das telas de idade, termos e responsavel (precisa de janela; rode na raiz do projeto, Git Bash).
# Uso: bash tools/capture_t541.sh PASTA [960x540|1200x540] [pt|en]
# Cada tela usa um estado de DEMONSTRACAO (user://account/demo/legal.json): o legal.json real nao muda.
# --legal=<tela> so funciona na versao de teste (debug). --legal-age=AAAA-MM responde a idade antes.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t541}"
RES="${2:-960x540}"
LANG_ARG=""
[ "${3:-pt}" = "en" ] && LANG_ARG="--lang=en"
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_${3:-pt}"
shot() {   # nome, argumentos...
	local name="$1"
	shift
	echo "== $name"
	timeout 90 "$GODOT" --path game --resolution "$RES" res://scenes/menu/main_menu.tscn -- --no-prefetch --no-signature \
		$LANG_ARG "$@" --shot="$ABS_OUT/${name}_${TAG}.png" --shot-delay=2.5 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use\|main_menu.tscn" | head -5
}
shot 0a_titulo --title
shot 0b_entrada --onboarding
shot 1_luzes --legal=lights
shot 2_idade --legal=age
shot 3_regras_adulto --legal=rules --legal-age=1990-05
shot 4_regras_menor --legal=rules --legal-age=2012-02
shot 5_bloqueio --legal=block --legal-age=2016-06
shot 6_responsavel --legal=guardian --legal-age=2011-03
shot 7_pin --legal=pin --legal-age=2011-03
shot 8_painel --legal=panel --legal-age=2011-03
# lobby com o online fechado: a tela 6 deixou o estado de demonstracao com 13 a 17 anos sem autorizacao
shot 6_responsavel --legal=guardian --legal-age=2011-03
echo "== 8b_lobby"
timeout 90 "$GODOT" --path game --resolution "$RES" res://scenes/lobby/lobby.tscn -- $LANG_ARG --legal=lobby 	--shot="$ABS_OUT/8b_lobby_${TAG}.png" --shot-delay=2.5 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
echo "== 9_opcoes_conta"
timeout 90 "$GODOT" --path game --resolution "$RES" res://scenes/menu/main_menu.tscn -- --no-prefetch --no-signature $LANG_ARG \
	--screen=options --options-tab=account --options-scroll=end --shot="$ABS_OUT/9_opcoes_conta_${TAG}.png" --shot-delay=2.5 2>&1 \
	| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -5
