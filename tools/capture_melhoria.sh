#!/usr/bin/env bash
# T-362 (rodada de melhoria): as MESMAS capturas em cada fase, para comparar antes x depois.
# PC = Forward+ Ultra 1920x1080 sem toque; CEL = Compatibility, qualidade Media, 2400x1080 (20:9) com toque.
# Sempre com perfil de demonstracao (nunca o perfil do Marco). Precisa de janela. UM processo por vez.
# Uso (raiz do projeto, Git Bash): bash tools/capture_melhoria.sh FASE [casos...] [-- flags extras da corrida]
#   grava docs/capturas/FASE/<pc|cel>_<caso>.png
#   casos: menu garagem opcoes opcoes_controles corrida_dia corrida_noite contagem duelo pausa vitoria derrota
#          (fora do padrao) dica dica_controle rever
#   SO=pc ou SO=cel roda um lado so (tambem SO=tab = tablet 4:3 1440x1080 e SO=c16 = celular 16:9 1920x1080,
#   os dois so nas telas de corrida).   TAB=1 acrescenta o tablet aos lados padrao.
source "$(dirname "$0")/env.sh"
FASE="${1:?fase (ex.: fase0)}"
shift
CASES=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do CASES+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
[ ${#CASES[@]} -eq 0 ] && CASES=(menu garagem opcoes opcoes_controles corrida_dia corrida_noite contagem duelo pausa vitoria derrota)
OUT="docs/capturas/$FASE"
mkdir -p "$OUT"
ABS="$(cd "$OUT" && pwd -W 2>/dev/null || pwd)"
SIDES="${SO:-pc cel}"
[ -n "${TAB:-}" ] && SIDES="$SIDES tab"
RACE="--decorated --no-rain --no-motion-blur --race-cam=standard --no-cockpit --mirror=on --event-seed=7 --no-perf --lang=pt-BR"
run() {   # lado, caso, cena, atraso, flags...
  local side="$1" name="$2" scene="$3" delay="$4"
  shift 4
  local pre=() size=1920x1080 q=3 touch="--no-touch"
  if [ "$side" = cel ]; then pre=(--rendering-method gl_compatibility); size=2400x1080; q=1; touch="--touch --touch-scale=1.0 --hud-scale=1.25 --safe-area=22,0,0,0"; fi
  if [ "$side" = tab ]; then pre=(--rendering-method gl_compatibility); size=1440x1080; q=1; touch="--touch --touch-scale=0.6 --hud-scale=1.0"; fi
  if [ "$side" = c16 ]; then pre=(--rendering-method gl_compatibility); size=1920x1080; q=1; touch="--touch --touch-scale=1.0 --hud-scale=1.25"; fi
  local f="$ABS/${side}_${name}.png"
  rm -f "$f"
  for TRY in 1 2; do
    timeout 240 "$GODOT" --path game "${pre[@]}" --resolution "$size" --position 0,0 "$scene" -- \
        --window="$size" --quality=$q $touch "$@" --shot="$f" --shot-delay="$delay" 2>&1 \
        | grep -E "SCRIPT ERROR|Parse Error|^ERROR" | sort | uniq -c | head -4
    [ -f "$f" ] && break
  done
  [ -f "$f" ] && echo "ok $f" || echo "FALHOU ${side}_${name}"
}
MENU=res://scenes/menu/main_menu.tscn
RACE_SCN=res://scenes/race/race3d.tscn
for side in $SIDES; do
  for c in "${CASES[@]}"; do
    if [ "$side" = tab ] || [ "$side" = c16 ]; then case "$c" in corrida_*|contagem|pausa|dica*|rever) ;; *) continue ;; esac; fi
    case "$c" in
      menu) run $side $c $MENU 4 --no-perf --no-prefetch --demo-body=base --lang=pt-BR ;;
      garagem) run $side $c res://scenes/garage/garage.tscn 3 --demo --lang=pt-BR --shot-size=$([ $side = cel ] && echo 2400x1080 || echo 1920x1080) ;;
      opcoes) run $side $c $MENU 3 --no-perf --no-prefetch --demo-body=base --lang=pt-BR --screen=options --options-tab=graphics ;;
      opcoes_controles) run $side $c $MENU 3 --no-perf --no-prefetch --demo-body=base --lang=pt-BR --screen=options --options-tab=controls ;;
      corrida_dia) run $side $c $RACE_SCN 7 $RACE --route=kanto_1_coast --time=day --start=400 --start-speed=26 --autoplay "$@" ;;
      corrida_noite) run $side $c $RACE_SCN 7 $RACE --route=kanto_2_viaduct --time=night --start=500 --start-speed=26 --autoplay "$@" ;;
      contagem) run $side $c $RACE_SCN 2.2 $RACE --route=kanto_1_coast --time=day --intro=short "$@" ;;
      duelo) run $side $c $RACE_SCN 6.5 $RACE --route=kanto_3_mountain --time=night --intro=full "$@" ;;
      pausa) run $side $c $RACE_SCN 6 $RACE --route=kanto_1_coast --time=day --no-intro --paused "$@" ;;
      dica) run $side $c $RACE_SCN 2.0 $RACE --route=kanto_1_coast --time=day --intro=short --hint=$([ $side = pc ] && echo keyboard || echo touch) "$@" ;;
      dica_controle) run $side $c $RACE_SCN 2.0 $RACE --route=kanto_1_coast --time=day --intro=short --hint=gamepad "$@" ;;
      rever) run $side $c $RACE_SCN 6 $RACE --route=kanto_1_coast --time=day --no-intro --paused --pause-review=$([ $side = pc ] && echo keyboard || echo touch) "$@" ;;
      vitoria) run $side $c $RACE_SCN 9 $RACE --route=kanto_1_coast --demo=result --contract=ceramica "$@" ;;
      derrota) run $side $c $RACE_SCN 9 $RACE --route=kanto_1_coast --demo=result_lose "$@" ;;
      *) echo "caso desconhecido: $c" ;;
    esac
  done
done
echo "capturas em $OUT"
