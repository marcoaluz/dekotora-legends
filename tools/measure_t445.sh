#!/usr/bin/env bash
# T-445: tempo de cada transicao (menu -> Campanha -> dialogo -> corrida -> resultado -> menu; menu -> garagem -> menu)
# no PC imitando o celular (Compatibility, qualidade media, sem vida do cenario, janela 1280x576).
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/measure_t445.sh [campaign|garage] [extras...]
: "${GODOT:?defina GODOT (tools/env.sh)}"
FLOW="${1:-campaign}"
shift || true
"$GODOT" --path game --rendering-method gl_compatibility --resolution 1280x576 -s res://tools_dev/measure_load_t445.gd -- \
    --flow="$FLOW" --quality=1 --life=off --no-rain "$@" 2>&1 \
    | grep -E "FLOW_T445|LOAD_T208|ABERTURA:|SCRIPT ERROR|ERROR:" | grep -v "pico quadro" | head -120 || true
