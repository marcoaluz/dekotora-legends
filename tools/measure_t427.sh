#!/usr/bin/env bash
# T-427: custo dos objetos da Meshy na corrida de verdade (camera da corrida, autoplay), perto dos grupos novos:
# FPS medio, ms por quadro, chamadas de desenho (max no periodo), triangulos. Renderizador do celular (Compatibility).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/measure_t427.sh [QUADROS=1500] [day|night] [QS="0 1 2"]
#   "antes": MEASURE_EXTRA="--no-meshy-props". Um processo Godot por vez (memoria do PC).
GODOT="${GODOT:-/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe}"
GAME="${GAME:-game}"
FRAMES="${1:-1500}"
TOD="${2:-day}"
QS="${3:-0 1 2}"
for SPOT in "kanto_1_coast 540" "kanto_1_coast 2840" "kanto_2_viaduct 60" "kanto_3_mountain 290" "kanto_3_mountain 2600"; do
  set -- $SPOT
  for Q in $QS; do
    echo "== $1 start=$2 $TOD q=$Q ${MEASURE_EXTRA:-}"
    timeout 300 "$GODOT" --path "$GAME" --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync \
        --quit-after "$FRAMES" res://scenes/race/race3d.tscn -- --fps-log --quality="$Q" --life=off --route="$1" \
        --start="$2" --start-speed=22 --autoplay --event-seed=7 --no-intro --no-rain --no-motion-blur --mirror=off \
        --time="$TOD" $MEASURE_EXTRA 2>&1 | grep -E "^FPS medio|^PERF_T289 FPS|SCRIPT ERROR|Parse Error" | tail -n 2 || true
  done
done
