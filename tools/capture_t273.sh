#!/usr/bin/env bash
# T-273: prints da garagem mostrando a montagem por cabine e por carga e os modelos salvos. Precisa de janela (nao roda
# com --headless). Perfil de teste (--demo), nunca o real. Uso (raiz do projeto, Git Bash):
#   bash tools/capture_t273.sh [PASTA] [RES ...]      (padrao: docs/capturas_t273, 1920x1080 1600x900 1366x768)
#   STEPS="cab_chata cab_jac" bash tools/capture_t273.sh    (so alguns passos)
# Passos (GarageDebugT273): cab_chata (cabine com pecas), cab_jac (troca: JAC no padrao, a carga igual), cab_back
# (volta: a chata como estava), body_leve (troca a carga: baú leve no padrao, a cabine igual), body_back, paint2
# (pintura: CARGA / CABINE), preset_list (MODELO > SALVOS) e preset_load (carregou na JAC, com a peca que falta).
# Cada print: PASTA/<res>_<passo>.png. Folha: PASTA/folha_<res>.png (godot tools_dev/make_compare_sheet.gd).
set -u
OUT="${1:-docs/capturas_t273}"
shift || true
RESES="${*:-1920x1080 1600x900 1366x768}"
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
GAME="${GAME:-game}"
case "$OUT" in /*|[A-Za-z]:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
mkdir -p "$OUT"
STEPS="${STEPS:-cab_chata cab_jac cab_back body_leve body_back paint2 preset_list preset_load}"
for res in $RESES; do
	files=()
	for st in $STEPS; do
		extra=""
		case "$st" in body_*) extra="--view=side" ;; cab_*|preset_*) extra="--view=front" ;; esac
		"$GODOT" --path "$GAME" --resolution "$res" --position 0,0 res://scenes/garage/garage.tscn -- --demo --shot-size="$res" \
			--day --t273="$st" $extra --shot="$OUT/${res}_${st}.png" > /dev/null 2>&1
		echo "$OUT/${res}_${st}.png"
		files+=("$OUT/${res}_${st}.png")
	done
	"$GODOT" --headless --path "$GAME" -s res://tools_dev/make_compare_sheet.gd -- --out="$OUT/folha_${res}.png" --cols=2 --w=960 \
		"${files[@]}" > /dev/null 2>&1
	echo "$OUT/folha_${res}.png"
done
