#!/usr/bin/env bash
# T-310: prints da tela de resultado nova (vitoria, 1a vitoria S, derrota, tempo esgotado, tudo zerado, muitos danos e
# a animacao no meio; T-312: nomes de peca compridos + 2 destaques) em PC 1920x1080 / 1600x900 / 1366x768 e celular 2400x1080.
# Uso (na raiz do projeto, Git Bash; precisa de janela): bash tools/capture_t310.sh [PASTA] [TAMANHOS...]
source "$(dirname "$0")/env.sh"
OUT="${1:-docs/capturas_t310}"
shift 2>/dev/null
SIZES="${*:-1920x1080 1600x900 1366x768 2400x1080}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
shot() {   # nome, tamanho, argumentos...
	local name="$1" size="$2"
	shift 2
	timeout 120 "$GODOT" --path game --resolution "$size" res://scenes/race/race3d.tscn -- --window="$size" \
		--route=kanto_1_coast "$@" --shot="$ABS/$name.png" --shot-delay=5 2>&1 | grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in $SIZES; do
	shot "${size}_vitoria" $size --demo=result --result-at=9
	shot "${size}_derrota" $size --demo=result_lose --result-at=9
	if [ "$size" = "1920x1080" ] || [ "$size" = "2400x1080" ]; then
		shot "${size}_vitoria_S" $size --demo=result_first --result-at=9
		shot "${size}_tempo_esgotado" $size --demo=result_timeout --result-at=9
		shot "${size}_zerado" $size --demo=result_zero --result-at=9
		shot "${size}_muitos_danos" $size --demo=result_wreck --result-at=9
		shot "${size}_nomes_longos" $size --demo=result_long --result-at=9     # T-312: nada cortado com "..."
		shot "${size}_anim_0.4s" $size --demo=result --result-at=0.4
		shot "${size}_anim_1.2s" $size --demo=result --result-at=1.2
		shot "${size}_anim_2.1s" $size --demo=result_wreck --result-at=2.1
		shot "${size}_noite_chuva" $size --demo=result --result-at=9 --time=night --rain
	fi
done
ls "$OUT"
