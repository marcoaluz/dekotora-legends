#!/usr/bin/env bash
# T-542: capturas de "Excluir conta" e "Créditos e licenças" (precisa de janela; rode na raiz do projeto, Git Bash).
# Uso: bash tools/capture_t542.sh PASTA [960x540|1200x540] [pt|en]
# Cada captura usa a conta de DEMONSTRACAO (user://account/demo/, sessao falsa, Supabase falso sem rede):
# os arquivos reais da conta e o client_config.json nao sao usados. --account-demo= so funciona na versao de teste.
# Para nao tocar no APPDATA de ninguem: APPDATA=/c/algum/lugar/isolado bash tools/capture_t542.sh ...
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:-docs/capturas_t542}"
RES="${2:-960x540}"
LANG_ARG=""
[ "${3:-pt}" = "en" ] && LANG_ARG="--lang=en"
mkdir -p "$OUT"
ABS_OUT="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
TAG="${RES}_${3:-pt}"
shot() {   # nome, passo
	echo "== $1"
	timeout 90 "$GODOT" --path game --resolution "$RES" res://scenes/menu/main_menu.tscn -- --no-prefetch --no-signature \
		$LANG_ARG --screen=options --options-tab=account --account-demo="$2" \
		--shot="$ABS_OUT/${1}_${TAG}.png" --shot-delay=2.5 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error|ERROR:" | grep -v "resources still in use\|main_menu.tscn" | head -5
}
shot 1_opcoes_convidado guest
shot 2_pergunta ask
shot 3_pedido_registrado done
shot 4_apagar_progresso wipe
shot 5_sem_conexao offline
shot 6_opcoes_pendente pending
shot 7_opcoes_depois_de_sair left
shot 8_creditos credits
