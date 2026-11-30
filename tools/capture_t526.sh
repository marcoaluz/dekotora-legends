#!/usr/bin/env bash
# T-526: prints do teto do bau NA CORRIDA (cromo por matcap) para comparar antes x depois da correcao do z-fight.
# Perfil de demonstracao (--decorated = user://demo_profile.json; o perfil do Marco nao muda). Precisa de janela.
# UM processo por vez (memoria do PC).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/capture_t526.sh PASTA [casos...] [-- extras...]
#   casos (sem lista = todos): alta, cinema, tras_rival, teto_noite, teto_dia, decorado, americana, parachoque, alta_cel, teto_cel
# Grava PASTA/<caso>.png (quadro dos 6 s) e PASTA/raw/<caso>/tNN_1.png.
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
OUT="${1:?pasta de saida}"
case "$OUT" in /*|?:*) ;; *) OUT="$(pwd)/$OUT" ;; esac
shift || true
CASES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do CASES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
[ ${#CASES[@]} -eq 0 ] && CASES=(alta cinema tras_rival teto_noite teto_dia decorado americana parachoque alta_cel teto_cel)
PLAIN="--decorated --noparts --body=longo --cab=chata"
COMMON="--window=1600x900 --no-touch --nohud --quality=3 --no-motion-blur --no-rain --life=off --start-speed=24 --autoplay
 --event-seed=7 --route=kanto_1_coast --start=400 --opt=show_fps=false --opt=music_volume=0.0 --rival-body=longo"
ROOF_CAM="--cam=-7,3.2,7.5,5,0,2.6"          # atras, a esquerda e acima do bau, olhando o teto
mkdir -p "$OUT/raw"
for C in "${CASES[@]}"; do
  REN=""
  case "$C" in
    alta)       ARGS="$PLAIN --time=night --race-cam=far" ;;
    cinema)     ARGS="$PLAIN --time=night --race-cam=cinema" ;;
    tras_rival) ARGS="$PLAIN --time=night --race-cam=standard --look=back" ;;
    teto_noite) ARGS="$PLAIN --time=night $ROOF_CAM" ;;
    teto_dia)   ARGS="$PLAIN --time=day $ROOF_CAM" ;;
    decorado)   ARGS="--decorated --body=longo --cab=chata --time=night $ROOF_CAM" ;;
    americana)  ARGS="--decorated --noparts --body=base --cab=americana --time=day --cam=18,-1.6,2.2,12,0,0.8" ;;
    parachoque) ARGS="--decorated --noparts --body=base --cab=americana --time=day --cam=15.5,-0.6,2.6,11.6,-0.3,0.7" ;;
    alta_cel)   ARGS="$PLAIN --time=night --race-cam=far --quality=1"; REN="--rendering-method gl_compatibility" ;;
    teto_cel)   ARGS="$PLAIN --time=night $ROOF_CAM --quality=1"; REN="--rendering-method gl_compatibility" ;;
    *) echo "caso desconhecido: $C"; continue ;;
  esac
  rm -rf "$OUT/raw/$C"
  for TRY in 1 2; do
    # shellcheck disable=SC2086
    "$GODOT" --path game $REN --quit-after 1100 res://scenes/race/race3d.tscn -- $COMMON $ARGS \
        --shots="$OUT/raw/$C" --snap-every=3 "$@" 2>&1 | grep -E "SCRIPT ERROR|SHADER ERROR|Parse Error|^ERROR" | head -3
    [ -f "$OUT/raw/$C/t02_1.png" ] && break
  done
  [ -f "$OUT/raw/$C/t02_1.png" ] && cp "$OUT/raw/$C/t02_1.png" "$OUT/$C.png"
done
echo "capturas em $OUT"
