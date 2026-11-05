#!/usr/bin/env bash
# T-308 (dopamina): prints de cada etapa em PC 1920x1080 e celular 2400x1080 (janela sem borda do tamanho exato).
# Uso (na raiz do projeto, Git Bash): bash tools/capture_t308.sh ETAPA [PASTA]
#   ETAPA = e1 (cerimonia do resultado) | e2 (combo na corrida) | e3 (album e revelacao) | e4 (carta, foto, frete do dia,
#           baú) | e5 (ranking e vitrine)
#   PASTA padrao: docs/capturas_t308_<ETAPA>
# Precisa de janela (nao use --headless). GODOT=... troca o executavel.
source "$(dirname "$0")/env.sh"
STEP="${1:-e1}"
OUT="${2:-docs/capturas_t308_$STEP}"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
RACE=res://scenes/race/race3d.tscn
MENU=res://scenes/menu/main_menu.tscn
shot() {   # arquivo, cena, tamanho, argumentos...
	local name="$1" scene="$2" size="$3"
	shift 3
	echo "== $name ($size)"
	timeout 120 "$GODOT" --path game --resolution "$size" "$scene" -- --window="$size" "$@" --shot="$ABS/$name.png" 2>&1 \
		| grep -E "CAPTURA|SCRIPT ERROR|Parse Error" | head -3
}
for size in 1920x1080 2400x1080; do
	tag=pc; [ "$size" = "2400x1080" ] && tag=cel
	case "$STEP" in
		e1)
			shot "resultado_${tag}_contando" $RACE $size --route=kanto_1_coast --demo=result --result-at=1.1
			shot "resultado_${tag}_placa" $RACE $size --route=kanto_1_coast --demo=result --result-at=2.7
			shot "resultado_${tag}_final" $RACE $size --route=kanto_1_coast --demo=result --result-at=9
			shot "resultado_${tag}_primeira_S" $RACE $size --route=kanto_1_coast --demo=result_first --result-at=9
			shot "resultado_${tag}_derrota" $RACE $size --route=kanto_1_coast --demo=result_lose --result-at=9
			shot "resultado_${tag}_tempo" $RACE $size --route=kanto_1_coast --demo=result_timeout --result-at=9
			;;
		*)
			if [ -f "tools/capture_t308_$STEP.sh" ]; then source "tools/capture_t308_$STEP.sh"; else echo "etapa desconhecida: $STEP"; exit 1; fi
			;;
	esac
done
ls "$OUT"
