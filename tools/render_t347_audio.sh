#!/usr/bin/env bash
# T-347: grava o som REAL do jogo (Godot Movie Maker) no roteiro DIRIGIR (--sweep) da cena de teste do motor, um
# arquivo por escapamento (6 cil. padrao com turbina simples, o mesmo caminhao em todos, para comparar so o escape).
# Roteiro (26 s): lenta 2,5 s -> pe no fundo trocando as marchas ate 15,5 s -> solta (freio-motor, estalos) ->
# freia ate parar (chegada) -> lenta.
# Uso (na raiz): source tools/env.sh && [ONLY=reto] bash tools/render_t347_audio.sh antes|depois [PASTA]
#   antes  = o jogo ANTES da T-347 (rode antes de mexer em game/; os escapamentos altos ainda nao tinham som proprio)
#   depois = o jogo DEPOIS da T-347 (escape mecanico + escapamento alto, cabine e tunel)
# Abre UMA janela por vez (o Movie Maker precisa de tela); ~50 s por arquivo.
set -e
TAG="${1:?antes|depois}"
OUT="${2:-docs/audio_t347}"
GODOT="${GODOT:?defina GODOT (source tools/env.sh)}"
TMP="$(mktemp -d)"
mkdir -p "$OUT"
# nome  cfg = MOTOR:TURBO:ESCAPE:CARROCERIA:jake|nojake:new|old:out|cab[:ESCAPAMENTO_ALTO|-[:tunnel]]
if [[ "$TAG" == "antes" ]]; then
  CFGS=(
    "antes_padrao        eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
    "antes_reto          eng_i6_std:turbo_single:exh_straight:-:nojake:new:out"
    "antes_chamines      eng_i6_std:turbo_single:exh_stack:-:nojake:new:out"
    "antes_cromado       eng_i6_std:turbo_single:exh_chrome_cut:-:nojake:new:out"
    "antes_padrao_cabine eng_i6_std:turbo_single:exh_std:-:nojake:new:cab"
  )
else
  CFGS=(
    "depois_padrao              eng_i6_std:turbo_single:exh_std:-:nojake:new:out:-"
    "depois_reto                eng_i6_std:turbo_single:exh_straight:-:nojake:new:out:-"
    "depois_chamines            eng_i6_std:turbo_single:exh_stack:-:nojake:new:out:-"
    "depois_cromado             eng_i6_std:turbo_single:exh_chrome_cut:-:nojake:new:out:-"
    "depois_alto_cromados       eng_i6_std:turbo_single:exh_std:-:nojake:new:out:kw_exhaust_stacks"
    "depois_alto_j_ambar        eng_i6_std:turbo_single:exh_std:-:nojake:new:out:stack_j_amber"
    "depois_alto_neon_duplo     eng_i6_std:turbo_single:exh_std:-:nojake:new:out:stack_neon_twin"
    "depois_alto_lateral_tripla eng_i6_std:turbo_single:exh_std:-:nojake:new:out:stack_side_triple"
    "depois_padrao_cabine       eng_i6_std:turbo_single:exh_std:-:nojake:new:cab:-"
    "depois_padrao_tunel        eng_i6_std:turbo_single:exh_std:-:nojake:new:out:-:tunnel"
    "depois_reto_sem_turbo      eng_i6_std:turbo_none:exh_straight:-:nojake:new:out:-"
    "depois_v8_chamines_alto    eng_v8:turbo_twin:exh_stack:-:jake:new:out:kw_exhaust_stacks"
  )
fi
for c in "${CFGS[@]}"; do
  read -r name cfg <<< "$c"
  [[ -n "$ONLY" && "$name" != *"$ONLY"* ]] && continue
  rm -f "$TMP"/*
  "$GODOT" --path game --write-movie "$TMP/f.png" --fixed-fps 30 res://scenes/tools/engine_audio_test.tscn \
    -- --sweep --quit-at-end --synth-log --cfg="$cfg" > "$TMP/log.txt" 2>&1 || true
  grep -E "SCRIPT ERROR|Parse Error" "$TMP/log.txt" && exit 1
  grep -E "ENGINE_SOUND|EXH_SOUND" "$TMP/log.txt" || true
  # 32-bit estereo 48 kHz -> 16-bit mono 24 kHz (arquivo menor para o repositorio)
  python -P - "$TMP/f.wav" "$OUT/$name.wav" <<'PY'
import sys, wave, numpy as np
with wave.open(sys.argv[1], "rb") as w:
    sw, ch, sr = w.getsampwidth(), w.getnchannels(), w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), dtype="<i%d" % sw).astype(np.float64) / 2 ** (8 * sw - 1)
x = x.reshape(-1, ch).mean(axis=1)
x = 0.5 * (x[0:len(x) // 2 * 2:2] + x[1:len(x) // 2 * 2:2])
with wave.open(sys.argv[2], "wb") as o:
    o.setnchannels(1); o.setsampwidth(2); o.setframerate(sr // 2)
    o.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
PY
  rm -f "$TMP"/*.png
  echo "gravado $OUT/$name.wav"
done
rm -rf "$TMP"
