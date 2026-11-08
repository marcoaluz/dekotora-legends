#!/usr/bin/env bash
# T-339: placas do teto da carga (inicio e fim do bau) e caminhao de fabrica limpo. Prints da garagem (perfil de
# demonstracao, nunca o real) e da corrida (camera de tras, placa de tras).
# Uso (Git Bash, raiz do projeto): bash tools/capture_t339.sh [PASTA] [1600x900 1200x540 ...]
# Saida: PASTA (padrao docs/capturas_t339)/<tamanho>_<caso>.png
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
OUT="${1:-docs/capturas_t339}"
shift || true
SIZES=("$@")
[ ${#SIZES[@]} -eq 0 ] && SIZES=(1600x900 1200x540)
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -W)"
BASE="--demo --noparts --tab=parts"

shot() {   # shot TAMANHO NOME args...
  local size="$1" name="$2"
  shift 2
  "$GODOT" --path game res://scenes/garage/garage.tscn -- $BASE --shot-size="$size" "$@" --shot="$OUT/${size}_${name}.png" > /dev/null 2>&1 || true
  [ -f "$OUT/${size}_${name}.png" ] && echo "ok  ${size}_${name}.png" || echo "FALTOU ${size}_${name}.png"
}

for s in "${SIZES[@]}"; do
  # caminhao padrao limpo (sem pecas): bau medio e as cargas que tinham ilustracao de fabrica
  shot "$s" padrao_limpo_bau_medio --cab=chata --view=side
  shot "$s" padrao_limpo_graneleira --body=graneleira --cab=chata --view=side
  shot "$s" padrao_limpo_canter --body=canter --view=side
  # placas: as duas pontas (padrao), varias cargas e placas
  shot "$s" placas_bau_medio_classico --cab=chata --parts=csign_classic --slot=cargo_sign
  shot "$s" placas_bau_leve_neon --body=leve --cab=jac --parts=csign_neon --slot=cargo_sign
  shot "$s" placas_longo_lampadas --body=longo --cab=curta --parts=csign_marquee --slot=cargo_sign
  shot "$s" placas_aluminio_tripla --body=alubox --cab=flat_wide --parts=csign_triple --slot=cargo_sign
  shot "$s" placas_canter_arco --body=canter --parts=csign_arch --slot=cargo_sign
  shot "$s" placas_bau_medio_lado --cab=chata --parts=csign_arch --view=side
  # previa antes de comprar: so na frente
  shot "$s" previa_so_frente --cab=chata --slot=cargo_sign --preview=csign_neon --preview-pos=front
  # carga aberta: nao cabe (so para bau fechado)
  shot "$s" graneleira_nao_cabe --body=graneleira --cab=chata --slot=cargo_sign --preview=csign_neon
done

# corrida: camera de perseguicao (padrao), a placa de tras na frente da camera, de noite (perfil de demonstracao)
RACE="--quality=1 --no-motion-blur --no-rain --life=off --start-speed=26 --autoplay --event-seed=7 --race-cam=standard --route=kanto_1_coast --start=400 --time=night --decorated --parts=csign_marquee"
mkdir -p "$OUT/raw"
for s in "${SIZES[@]}"; do
  "$GODOT" --path game --resolution "$s" --quit-after 1400 res://scenes/race/race3d.tscn -- $RACE \
      --shots="$OUT/raw/corrida_$s" --snap-every=3 > /dev/null 2>&1 || true
  [ -f "$OUT/raw/corrida_$s/t02_1.png" ] && cp "$OUT/raw/corrida_$s/t02_1.png" "$OUT/${s}_corrida_placa_de_tras.png" \
      && echo "ok  ${s}_corrida_placa_de_tras.png" || echo "FALTOU ${s}_corrida_placa_de_tras.png"
done
rm -rf "$OUT/raw"
