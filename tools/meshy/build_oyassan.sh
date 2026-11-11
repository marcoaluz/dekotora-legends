#!/bin/bash
# Monta game/assets/characters/oyassan/oyassan.glb: rig da Meshy (T-pose) + clipes (T-364). Raiz do projeto, Git Bash.
# Entrada: game/assets/characters/oyassan/_raw/v2/{rigged,walk,run,drink,lib10}.glb (fora do Git, baixados da Meshy).
set -e
source tools/env.sh
D=game/assets/characters/oyassan
R=$D/_raw/v2
EXTRA=""
[ -f $R/lib10.glb ] && EXTRA="$EXTRA lib=$R/lib10.glb"
[ -f $R/clips.glb ] && EXTRA="$EXTRA clips=$R/clips.glb"
"$BLENDER" -b -P tools/meshy/make_character_clips.py -- $R/rigged.glb $R/clips.glb comer mapa acenar | grep -E "CLIP|Error|Traceback|line"
"$BLENDER" -b -P tools/meshy/slim_character.py -- $D/oyassan.glb $R/rigged.glb 1024 \
  walk=$R/walk.glb run=$R/run.glb $EXTRA | grep -E "CLIP|OK|Error|Traceback"
