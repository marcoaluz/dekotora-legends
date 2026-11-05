#!/usr/bin/env bash
# T-298: grava o som REAL do jogo (Godot Movie Maker) no roteiro DIRIGIR (--sweep) da cena de teste do motor:
# marcha lenta 2,5 s -> pe no fundo trocando as marchas ate 15,5 s -> solta (freio-motor) -> freia ate parar -> lenta.
# Uma gravacao por caminhao/escapamento dos favoritos do Marco.
# Uso (na raiz): GODOT=... [ONLY=v8] bash tools/render_t298_audio.sh antes|depois|eleven [PASTA]   (padrao docs/audio_t298)
#   antes  = padrao ANTES da T-298 (gravacao real "rec"; o V8 nao tem gravacao e toca os loops) + loops T-197 do 6 cil.
#   depois = padrao DEPOIS da T-298 (sem --mode: o que o jogo toca sem mexer em Opcoes).
#   eleven = som antigo (ElevenLabs), para comparar com o novo.
# Abre UMA janela por vez (o Movie Maker precisa de tela); ~50 s por arquivo.
set -e
TAG="${1:?antes|depois|eleven}"
OUT="${2:-docs/audio_t298}"
GODOT="${GODOT:?defina GODOT (source tools/env.sh)}"
TMP="$(mktemp -d)"
mkdir -p "$OUT"
# nome  cfg = MOTOR:TURBO:ESCAPE:CARROCERIA:jake|nojake:new|old:out|cab
CFGS=(
  "6cil_padrao        eng_i6_std:turbo_single:exh_std:-:nojake:new:out"
  "6cil_prep_reto     eng_i6_tuned:turbo_single:exh_straight:-:nojake:new:out"
  "6cil_estalos       eng_i6_std:turbo_none:exh_chrome_cut:-:nojake:new:out"
  "6cil_cabine        eng_i6_std:turbo_single:exh_std:-:nojake:new:cab"
  "v8_chamines_jake   eng_v8:turbo_twin:exh_stack:-:jake:new:out"
  "leve_canter        eng_i6_std:turbo_none:exh_std:canter:nojake:new:out"
)
JOBS=()
for c in "${CFGS[@]}"; do
  read -r name cfg <<< "$c"
  case "$TAG" in
    antes)  JOBS+=("antes_${name} ${cfg} --mode=rec") ;;
    depois) JOBS+=("depois_${name} ${cfg} -") ;;
    eleven) JOBS+=("eleven_${name} ${cfg/:new:/:old:} -") ;;
    *) echo "TAG invalida: $TAG"; exit 1 ;;
  esac
done
[[ "$TAG" == "antes" ]] && JOBS+=("antes_loops_6cil_padrao eng_i6_std:turbo_single:exh_std:-:nojake:new:out --mode=loops")
for j in "${JOBS[@]}"; do
  read -r name cfg extra <<< "$j"
  [[ -n "$ONLY" && "$name" != *"$ONLY"* ]] && continue
  [[ "$extra" == "-" ]] && extra=""
  rm -f "$TMP"/*
  # shellcheck disable=SC2086
  "$GODOT" --path game --write-movie "$TMP/f.png" --fixed-fps 30 res://scenes/tools/engine_audio_test.tscn \
    -- --sweep --quit-at-end --synth-log --cfg="$cfg" $extra > "$TMP/log.txt" 2>&1 || true
  grep -E "SCRIPT ERROR|Parse Error" "$TMP/log.txt" && exit 1
  grep -E "ENGINE_SOUND" "$TMP/log.txt" || true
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
