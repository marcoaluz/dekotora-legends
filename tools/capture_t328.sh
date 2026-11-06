#!/usr/bin/env bash
# T-328: prints da tela de resultado refeita com o kit de UI (vitoria, 1a vitoria S, derrota, tempo esgotado, tudo
# zerado, muitos danos, nomes compridos, a entrada animada em 6 instantes, "Reduzir efeitos" e ingles) em PC 1920x1080 /
# 1366x768 e celular 2400x1080 (o celular usa o renderizador Compatibility, como no aparelho).
# Uso (na raiz do projeto, Git Bash; precisa de janela): bash tools/capture_t328.sh [PASTA] [TAMANHOS...]
# GRUPO=anim|tudo (padrao tudo) limita o que tira.
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t328}"
shift 2>/dev/null
SIZES="${*:-1920x1080 2400x1080 1366x768}"
GRUPO="${GRUPO:-tudo}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # nome, tamanho, argumentos...
	local name="$1" size="$2"
	shift 2
	local extra=""
	[ "$size" = "2400x1080" ] && extra="--rendering-method gl_compatibility"
	timeout 150 "$GODOT" --path game $extra --resolution "$size" res://scenes/race/race3d.tscn -- --window="$size" \
		--route=kanto_1_coast "$@" --shot="$ABS/$name.png" --shot-delay=5 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	tag="pc_${size}"
	[ "$size" = "2400x1080" ] && tag="celular_${size}"
	if [ "$GRUPO" = "tudo" ]; then
		shot "${tag}_vitoria" $size --demo=result --result-at=9
		shot "${tag}_derrota" $size --demo=result_lose --result-at=9
	fi
	if [ "$size" = "1366x768" ]; then continue; fi
	if [ "$GRUPO" = "tudo" ]; then
		shot "${tag}_vitoria_S" $size --demo=result_first --result-at=9
		shot "${tag}_tempo_esgotado" $size --demo=result_timeout --result-at=9
		shot "${tag}_zerado" $size --demo=result_zero --result-at=9
		shot "${tag}_muitos_danos" $size --demo=result_wreck --result-at=9
		shot "${tag}_nomes_longos" $size --demo=result_long --result-at=9
		shot "${tag}_ingles" $size --demo=result --result-at=9 --lang=en
		shot "${tag}_reduzir_efeitos_0.3s" $size --demo=result --result-at=0.3 --reduce-ui-fx
	fi
	for t in 0.15 0.35 0.6 1.2 1.95 2.6; do
		shot "${tag}_anim_${t}s" $size --demo=result --result-at=$t
	done
done
ls "$OUT"
