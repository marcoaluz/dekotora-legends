#!/usr/bin/env bash
# T-272 etapa 2: caminhão de fábrica LIMPO (sem luzinhas, andons, neon de baixo, mural sol/montanha e placas).
# Prints do jogo (janela, sem --headless) com o shot_t231.gd: "antes" = --factory-deco (decoração antiga), "depois" = padrão.
# Uso (Git Bash, raiz do projeto): bash tools/capture_t272e2.sh [prints|folhas|tudo] [DOCX_MEDIA]
#   DOCX_MEDIA = pasta com as imagens do docx do Marco (word/media/image*.png) para a folha antes/depois do documento
#   (extraia o docx numa pasta de rascunho; o docx fica fora do Git).
# Saída: docs/capturas_t272_e2/*.png (folhas); prints crus em builds/capturas_t272e2_raw/.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
WHAT="${1:-tudo}"
MEDIA="${2:-}"
ROOT="$(pwd -W)"
RAW="$ROOT/builds/capturas_t272e2_raw"
OUT="$ROOT/docs/capturas_t272_e2"
mkdir -p "$RAW" "$OUT"
# carga cabine cor (os 10 modelos; as 6 cabines aparecem; homenagens na cabine/cor de fábrica)
TRUCKS=("leve flat_wide #e9eef5" "base chata #e9eef5" "longo jac #e9eef5" "graneleira curta #e9eef5"
        "canter canter #e9eef5" "alubox flat_wide #c9cdd2" "tarp flat_quad #1d2a4a" "pinkbox flat_wide #f06aa8"
        "tanker americana #e8ecef" "dump flat_quad #b3262d")

batch() {
  local f="$RAW/batch.txt"
  : > "$f"
  for c in "${TRUCKS[@]}"; do
    read -r body cab paint <<< "$c"
    local parts=""
    [ "$body" = "pinkbox" ] && parts="--parts=mural_geisha_pinkbox"     # vem de graça e instalado com o baú rosa
    local a="--body=$body --cab=$cab --paint=$paint"
    echo "$a --factory-deco --view=q34 --out=$RAW/${body}_${cab}_antes_q34_dia.png" >> "$f"
    echo "$a --factory-deco --view=q34 --night --out=$RAW/${body}_${cab}_antes_q34_noite.png" >> "$f"
    echo "$a --factory-deco --view=back34 --night --out=$RAW/${body}_${cab}_antes_back34_noite.png" >> "$f"
    echo "$a $parts --view=q34 --out=$RAW/${body}_${cab}_depois_q34_dia.png" >> "$f"
    echo "$a $parts --view=q34 --night --out=$RAW/${body}_${cab}_depois_q34_noite.png" >> "$f"
    echo "$a $parts --view=back34 --night --out=$RAW/${body}_${cab}_depois_back34_noite.png" >> "$f"
    echo "$a $parts --view=side --out=$RAW/${body}_${cab}_depois_side_dia.png" >> "$f"
    echo "$a $parts --view=front --night --out=$RAW/${body}_${cab}_depois_front_noite.png" >> "$f"
  done
  # baú rosa sem a gueixa (removida) e as cabines todas no baú médio (frente de noite: sobrancelha e andon)
  echo "--body=pinkbox --cab=flat_wide --paint=#f06aa8 --view=side --out=$RAW/pinkbox_sem_gueixa_side_dia.png" >> "$f"
  for cab in chata jac curta americana flat_wide flat_quad; do
    echo "--body=base --cab=$cab --paint=#e9eef5 --factory-deco --view=front --night --out=$RAW/cab_${cab}_antes_front_noite.png" >> "$f"
    echo "--body=base --cab=$cab --paint=#e9eef5 --view=front --night --out=$RAW/cab_${cab}_depois_front_noite.png" >> "$f"
  done
  # mesmos ângulos das imagens do docx (antes = como o Marco viu; depois = limpo)
  echo "--body=leve --cab=flat_wide --paint=#e9eef5 --view=q34 --night --out=$RAW/docx1_depois.png" >> "$f"
  echo "--body=leve --cab=flat_wide --paint=#e9eef5 --view=front --night --out=$RAW/docx2_depois.png" >> "$f"
  echo "--body=leve --cab=flat_wide --paint=#e9eef5 --view=sk_side --night --out=$RAW/docx3_depois.png" >> "$f"
  echo "--body=base --cab=chata --paint=#e9eef5 --view=q34_back --night --out=$RAW/docx9_depois.png" >> "$f"
  echo "--body=graneleira --cab=chata --paint=#e9eef5 --view=side --night --out=$RAW/docx11_depois.png" >> "$f"
  echo "--body=tarp --cab=flat_quad --paint=#1d2a4a --view=q34 --out=$RAW/docx13_depois.png" >> "$f"
  echo "$f"
}

shoot() {
  local f
  f="$(batch)"
  "$GODOT" --path game --resolution 800x500 -s res://tools_dev/shot_t231.gd -- --batch="$f" 2>&1 | grep -c "^SHOT" || true
}

sheet() {   # $1 = saída  $2 = colunas  resto = arquivos (mesma ordem: esquerda→direita, cima→baixo)
  local o="$1" c="$2"
  shift 2
  "$GODOT" --headless --path game -s res://tools_dev/make_compare_sheet.gd -- --out="$o" --cols="$c" --w=640 "$@" 2>&1 | grep -i "error" || true
}

folhas() {
  local d=() n=() b=() s=() f=()
  for c in "${TRUCKS[@]}"; do
    read -r body cab paint <<< "$c"
    d+=("$RAW/${body}_${cab}_antes_q34_dia.png" "$RAW/${body}_${cab}_depois_q34_dia.png")
    n+=("$RAW/${body}_${cab}_antes_q34_noite.png" "$RAW/${body}_${cab}_depois_q34_noite.png")
    b+=("$RAW/${body}_${cab}_antes_back34_noite.png" "$RAW/${body}_${cab}_depois_back34_noite.png")
    s+=("$RAW/${body}_${cab}_depois_side_dia.png")
    f+=("$RAW/${body}_${cab}_depois_front_noite.png")
  done
  sheet "$OUT/modelos_dia_antes_depois.png" 4 "${d[@]}"
  sheet "$OUT/modelos_noite_antes_depois.png" 4 "${n[@]}"
  sheet "$OUT/traseira_noite_antes_depois.png" 4 "${b[@]}"
  sheet "$OUT/modelos_lado_dia.png" 4 "${s[@]}" "$RAW/pinkbox_sem_gueixa_side_dia.png"
  sheet "$OUT/modelos_frente_noite.png" 4 "${f[@]}"
  local k=()
  for cab in chata jac curta americana flat_wide flat_quad; do
    k+=("$RAW/cab_${cab}_antes_front_noite.png" "$RAW/cab_${cab}_depois_front_noite.png")
  done
  sheet "$OUT/cabines_frente_noite_antes_depois.png" 4 "${k[@]}"
  if [ -n "$MEDIA" ] && [ -d "$MEDIA" ]; then
    local x=()
    for i in 1 2 3 9 11 13; do
      x+=("$MEDIA/image$i.png" "$RAW/docx${i}_depois.png")
    done
    sheet "$OUT/docx_antes_depois.png" 2 "${x[@]}"
  fi
}

case "$WHAT" in
  prints) shoot ;;
  folhas) folhas ;;
  *) shoot; folhas ;;
esac
ls -1 "$OUT"
