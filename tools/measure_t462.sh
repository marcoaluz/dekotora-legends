#!/usr/bin/env bash
# T-462: corrida no PC imitando o celular (Compatibility, qualidade media, sem vida do cenario, sem chuva, 1280x576),
# piloto automatico, --fps-log. Imprime a montagem (LOAD_T208), os picos (PICO / pico quadro) e o FPS a cada 5 s.
# Uso (raiz do projeto, Git Bash): GODOT=... bash tools/measure_t462.sh [rota] [quadros] [extras...]
#   rota padrao kanto_2_viaduct (o trecho mais pesado); quadros padrao 4800 (~90 s a 50 FPS + montagem)
: "${GODOT:?defina GODOT (tools/env.sh)}"
ROUTE="${1:-kanto_2_viaduct}"
FRAMES="${2:-4800}"
shift 2 || shift $# || true
"$GODOT" --path game --rendering-method gl_compatibility --resolution 1280x576 --quit-after "$FRAMES" -- \
    --goto=res://scenes/race/race3d.tscn --route="$ROUTE" --autoplay --fps-log --quality=1 --life=off --no-rain "$@" 2>&1 \
    | grep -E "LOAD_T208|LOAD_T473|PICO|FPS medio|AQUECIMENTO|ABERTURA|SCRIPT ERROR|ERROR:|T462" | head -200 || true
