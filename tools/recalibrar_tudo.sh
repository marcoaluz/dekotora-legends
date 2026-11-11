#!/usr/bin/env bash
# T-370: "recalibrar tudo". Rode depois de trocar as músicas das fases (arquivos em game/assets/audio/music/ + tools/musicas.csv).
# 1) liga música -> fase (data/stages), 2) importa o áudio novo, 3) acha o comprimento de cada pista para durar a música,
# 4) reescreve docs/CALIBRACAO_PISTAS.md. Uso (raiz do projeto, Git Bash):  bash tools/recalibrar_tudo.sh
set -e
cd "$(dirname "$0")/.."
source tools/env.sh
PYTHONIOENCODING=utf-8 python -I tools/gen_t370_data.py
"$GODOT" --headless --path game --import > /dev/null 2>&1 || true
"$GODOT" --headless --path game -s res://tools_dev/calibrar_pista.gd 2>&1 | grep -E "CALIBRA|SCRIPT" || true
echo "Pronto. Resultado em docs/CALIBRACAO_PISTAS.md"
