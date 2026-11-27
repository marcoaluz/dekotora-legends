#!/usr/bin/env bash
# T-370 / T-380: "recalibrar tudo". Rode depois de trocar a música de qualquer fase:
#   1) mude a linha da fase em tools/musicas.csv (pasta_origem, arquivo_original, arquivo_final; provisoria = sim/vazio);
#   2) rode este script (raiz do projeto, Git Bash):  bash tools/recalibrar_tudo.sh
# Ele: converte as músicas novas de docs/Personagens/ para .ogg (Blender), liga música -> fase (data/stages), importa o áudio,
# acha o comprimento de cada pista para o bot de referência levar "música + 5 s" (±2 s), reescreve docs/CALIBRACAO_PISTAS.md e a
# coluna duracao_s do CSV (lida do arquivo pelo Godot).
# T-513: também as 10 ROTAS DE FRETE (linhas rNN do CSV; originais em docs/Fretes/, .ogg em game/assets/audio/music/frete/):
# referência = música + 2 s. Música nova muda o volume: rode depois tools/music_loudness_t463.py -- --write (ver o fim).
set -e
cd "$(dirname "$0")/.."
source tools/env.sh
"$BLENDER" -b --factory-startup --python tools/converter_musicas_t380.py 2>&1 | grep -E "MUSICA" || true
PYTHONIOENCODING=utf-8 python -I tools/gen_t370_data.py
PYTHONIOENCODING=utf-8 python -I tools/gen_t513_fretes.py --no-texts
"$GODOT" --headless --path game --import > /dev/null 2>&1 || true
"$GODOT" --headless --path game -s res://tools_dev/calibrar_pista.gd 2>&1 | grep -E "CALIBRA|SCRIPT" || true
echo "Pronto. Resultado em docs/CALIBRACAO_PISTAS.md"
echo "Música nova? Ajuste o volume: \"\$BLENDER\" -b --factory-startup -P tools/music_loudness_t463.py -- --write (~6 min)"
