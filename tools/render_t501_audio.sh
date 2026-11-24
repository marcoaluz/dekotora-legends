#!/usr/bin/env bash
# T-501: grava o som REAL do jogo (Godot Movie Maker) de cada cabine, no roteiro DIRIGIR (--sweep) da cena de teste do
# motor, todas com o som principal (modo "el", T-404), 6 cil. com turbina simples e escape padrao. "antes_*" = sem cabine
# (o som de hoje, para comparar). Roteiro (26 s): lenta 2,5 s -> pe no fundo trocando as marchas ate 15,5 s -> solta ->
# freia ate parar -> lenta.
# Uso (na raiz): source tools/env.sh && [ONLY=americana] bash tools/render_t501_audio.sh [PASTA]
# Abre UMA janela por vez (o Movie Maker precisa de tela); ~50 s por arquivo. Depois: "$BLENDER" -b -P tools/audio_t501_measure.py
set -e
OUT="${1:-docs/audio_t501}"
GODOT="${GODOT:?defina GODOT (source tools/env.sh)}"
TMP="$(mktemp -d)"
mkdir -p "$OUT"
# nome  cabine  cfg = MOTOR:TURBO:ESCAPE:CARROCERIA:jake|nojake:new|old:out|cab
CFGS=(
  "antes_6cil       -          eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_chata        chata      eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_jac          jac        eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_curta        curta      eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_americana    americana  eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_flat_wide    flat_wide  eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "cab_flat_quad    flat_quad  eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "antes_leve       -          eng_i6_std:turbo_none:exh_std:canter:nojake:new:out"
  "cab_canter       canter     eng_i6_std:turbo_none:exh_std:canter:nojake:new:out"
)
for c in "${CFGS[@]}"; do
  read -r name cab cfg <<< "$c"
  [[ -n "$ONLY" && "$name" != *"$ONLY"* ]] && continue
  find "$TMP" -type f -delete
  "$GODOT" --path game --write-movie "$TMP/f.png" --fixed-fps 30 res://scenes/tools/engine_audio_test.tscn \
    -- --sweep --quit-at-end --synth-log --cfg="$cfg" --mode=el --cab="$cab" > "$TMP/log.txt" 2>&1 || true
  grep -E "SCRIPT ERROR|Parse Error" "$TMP/log.txt" && exit 1
  grep -E "ENGINE_SOUND|EXH_SOUND" "$TMP/log.txt" || true
  # 32-bit estereo 48 kHz -> 16-bit mono 24 kHz (arquivo menor para o repositorio); so biblioteca padrao
  python -I - "$TMP/f.wav" "$OUT/$name.wav" <<'PY'
import sys, wave, array
with wave.open(sys.argv[1], "rb") as w:
    sw, ch, sr, n = w.getsampwidth(), w.getnchannels(), w.getframerate(), w.getnframes()
    raw = w.readframes(n)
a = array.array({2: "h", 4: "i"}[sw]); a.frombytes(raw)
if sys.byteorder != "little":
    a.byteswap()
scale = 2.0 ** (8 * sw - 1)
mono = [sum(a[i * ch:(i + 1) * ch]) / ch / scale for i in range(len(a) // ch)]
out = array.array("h", (int(max(-1.0, min(1.0, 0.5 * (mono[i] + mono[i + 1]))) * 32767) for i in range(0, len(mono) - 1, 2)))
if sys.byteorder != "little":
    out.byteswap()
with wave.open(sys.argv[2], "wb") as o:
    o.setnchannels(1); o.setsampwidth(2); o.setframerate(sr // 2)
    o.writeframes(out.tobytes())
PY
  echo "gravado $OUT/$name.wav"
done
find "$TMP" -type f -delete
