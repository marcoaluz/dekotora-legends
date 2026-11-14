#!/usr/bin/env bash
# T-404: grava o som REAL do jogo (Godot Movie Maker) no roteiro DIRIGIR (--sweep) da cena de teste do motor, o mesmo
# caminhao em dois modos de som: antes = "loops" (padrao de hoje) e novo = "el" (ElevenLabs afinado pelo giro).
# Roteiro (26 s): lenta 2,5 s -> pe no fundo trocando as marchas ate 15,5 s -> solta (freio-motor, estalos) ->
# freia ate parar -> lenta.
# Uso (na raiz): source tools/env.sh && [ONLY=padrao] bash tools/render_t404_audio.sh antes|novo [PASTA]
# Abre UMA janela por vez (o Movie Maker precisa de tela); ~50 s por arquivo.
set -e
TAG="${1:?antes|novo}"
OUT="${2:-docs/audio_t404}"
GODOT="${GODOT:?defina GODOT (source tools/env.sh)}"
MODE="loops"
[[ "$TAG" == "novo" ]] && MODE="el"
TMP="$(mktemp -d)"
mkdir -p "$OUT"
# nome  cfg = MOTOR:TURBO:ESCAPE:CARROCERIA:jake|nojake:new|old:out|cab[:ESCAPAMENTO_ALTO|-[:tunnel]]
CFGS=(
  "6cil_padrao        eng_i6_std:turbo_single:exh_std:-:nojake:new:out:-"
  "6cil_reto          eng_i6_std:turbo_single:exh_straight:-:nojake:new:out:-"
  "6cil_chamines      eng_i6_std:turbo_single:exh_stack:-:nojake:new:out:-"
  "6cil_cromado       eng_i6_std:turbo_single:exh_chrome_cut:-:nojake:new:out:-"
  "6cil_cabine        eng_i6_std:turbo_single:exh_std:-:nojake:new:cab:-"
  "6cil_prep_reto     eng_i6_tuned:turbo_single:exh_straight:-:nojake:new:out:-"
  "v8_chamines_jake   eng_v8:turbo_twin:exh_stack:-:jake:new:out:-"
  "leve_canter        eng_i6_std:turbo_none:exh_std:canter:nojake:new:out:-"
)
for c in "${CFGS[@]}"; do
  read -r name cfg <<< "$c"
  [[ -n "$ONLY" && "$name" != *"$ONLY"* ]] && continue
  find "$TMP" -type f -delete
  "$GODOT" --path game --write-movie "$TMP/f.png" --fixed-fps 30 res://scenes/tools/engine_audio_test.tscn \
    -- --sweep --quit-at-end --synth-log --cfg="$cfg" --mode="$MODE" > "$TMP/log.txt" 2>&1 || true
  grep -E "SCRIPT ERROR|Parse Error" "$TMP/log.txt" && exit 1
  grep -E "ENGINE_SOUND|EXH_SOUND" "$TMP/log.txt" || true
  # 32-bit estereo 48 kHz -> 16-bit mono 24 kHz (arquivo menor para o repositorio)
  python -P - "$TMP/f.wav" "$OUT/${TAG}_$name.wav" <<'PY'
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
  echo "gravado $OUT/${TAG}_$name.wav"
done
find "$TMP" -type f -delete
