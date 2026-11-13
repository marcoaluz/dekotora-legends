"""T-324: luz dos retratos do chefe 1 (Daigo Tanaka) (Rival1) sem estourar o rosto, com o cigarro e a brasa legíveis.

Antes (T-301/T-313/T-316) a luz principal vinha quase do lado da câmera, grande e forte (240–420 W a ~2,7 m), mais um
preenchimento de 50–70 W: o rosto ficava chapado e passava do branco (pele clara da textura do Meshy + "Standard"), e o
cigarro branco e a brasa sumiam no queixo claro. Agora é um retrato "low key" (referência de fotografia de retrato:
proporção principal/preenchimento de 4:1 a 8:1, luz curta/Rembrandt, contraluz para separar do fundo):

- principal: menor (0,6 m), alta (~40°) e do lado de LÁ do rosto (direita dele; a câmera fica à esquerda dele) =
  "luz curta": o lado perto da câmera fica na meia-sombra, com o triângulo de luz da bochecha, e o rosto ganha volume;
- preenchimento: grande, fraco e frio, perto da câmera (as sombras não ficam pretas);
- contraluz ciano (o neon do jogo) atrás, dos dois lados: recorta o cabelo, o ombro e o lado escuro do rosto;
- brasa: luz pontual laranja minúscula na ponta do cigarro (ilumina os lábios e o queixo por baixo, como no cinema).

Cada expressão mantém a cor da T-313: provocando = principal quente, furioso = vermelha por baixo, confiante = dourada.
Determinístico (só números fixos). Usada por build_t313_boss_portraits.py e build_t301_rival1.py (retrato normal).
"""
import bpy
from mathutils import Vector

# (posição relativa à cabeça em metros: x = esquerda dele (+X), y = para trás (+Y; a frente dele é -Y), z = cima)
# luz: (nome, tipo, energia W, cor linear, tamanho m, posição)
_WARM = (1.0, 0.84, 0.66)
_GOLD = (1.0, 0.74, 0.36)
_RED = (1.0, 0.16, 0.1)
_CYAN = (0.25, 0.9, 1.0)
_FILL = (0.72, 0.76, 0.95)

LIGHTS = {
    "normal": [("Key", 72.0, _WARM, 0.6, (-1.2, -1.6, 0.95)),
               ("Fill", 18.0, _FILL, 2.0, (1.2, -2.0, 0.05)),
               ("Rim", 260.0, _CYAN, 1.0, (-0.6, 1.8, 0.6)),
               ("RimL", 60.0, _CYAN, 0.8, (1.0, 1.9, 0.5))],
    "taunt": [("Key", 70.0, _WARM, 0.6, (-1.2, -1.6, 0.95)),
              ("Fill", 17.0, _FILL, 2.0, (1.2, -2.0, 0.05)),
              ("Rim", 260.0, _CYAN, 1.0, (-0.6, 1.8, 0.6)),
              ("RimL", 60.0, _CYAN, 0.8, (1.0, 1.9, 0.5))],
    # furioso: vermelha de baixo (a cabeça baixa recebe a luz por baixo do queixo), contraluz vermelha
    "angry": [("Key", 112.0, _RED, 0.6, (-1.2, -1.6, -0.95)),
              ("Fill", 10.0, (0.7, 0.5, 0.55), 2.0, (1.2, -2.0, 0.05)),
              ("Rim", 260.0, (1.0, 0.1, 0.05), 1.0, (-0.6, 1.8, 0.6)),
              ("RimL", 60.0, (1.0, 0.1, 0.05), 0.8, (1.0, 1.9, 0.5))],
    "confident": [("Key", 70.0, _GOLD, 0.6, (-1.2, -1.6, 0.95)),
                  ("Fill", 18.0, _FILL, 2.0, (1.2, -2.0, 0.05)),
                  ("Rim", 260.0, _CYAN, 1.0, (-0.6, 1.8, 0.6)),
                  ("RimL", 60.0, _CYAN, 0.8, (1.0, 1.9, 0.5))],
}
EMBER_LIGHT = (0.06, (1.0, 0.36, 0.08))      # W, cor (luz pontual na ponta do cigarro)


def _area(scene, name, energy, color, size, loc, target):
    d = bpy.data.lights.new(name, "AREA")
    d.energy = energy
    d.color = color
    d.size = size
    o = bpy.data.objects.new(name, d)
    scene.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (target - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return o


def studio(scene, head, mood, lights=None):
    """Põe as luzes de `mood` em volta de `head` (Vector do mundo). Apaga as luzes antigas. Filme transparente,
    "Standard" sem exposição extra, mundo quase preto. `lights` troca a tabela (testes de variação)."""
    for o in [o for o in scene.collection.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(o)
    for name, energy, color, size, rel in (lights or LIGHTS)[mood]:
        _area(scene, name, energy, color, size, head + Vector(rel), head)
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    if scene.world is None:
        scene.world = bpy.data.worlds.new("W")
    scene.world.color = (0.012, 0.012, 0.02)


def ember_light(scene, tip, energy=None, color=None):
    """Luz pontual minúscula na brasa (`tip` = ponta do cigarro no mundo): esquenta os lábios e o queixo."""
    for o in [o for o in scene.collection.objects if o.name.startswith("EmberLight")]:
        bpy.data.objects.remove(o)
    d = bpy.data.lights.new("EmberLight", "POINT")
    d.energy = EMBER_LIGHT[0] if energy is None else energy
    d.color = EMBER_LIGHT[1] if color is None else color
    d.shadow_soft_size = 0.004
    o = bpy.data.objects.new("EmberLight", d)
    scene.collection.objects.link(o)
    o.location = tip
    return o


def _variant(dx_key=None, k_key=1.0, k_fill=1.0):
    out = {}
    for mood, ls in LIGHTS.items():
        row = []
        for name, energy, color, size, rel in ls:
            if name == "Key":
                energy *= k_key
                if dx_key is not None:
                    rel = (dx_key, rel[1], rel[2])
            elif name == "Fill":
                energy *= k_fill
            row.append((name, energy, color, size, rel))
        out[mood] = row
    return out


## Variações para a folha de comparação (`--variant`): "curta" = a do jogo; "ampla" = principal do lado da câmera
## (mais parecida com a antiga, sem estourar); "forte" = curta com mais contraste (preenchimento pela metade);
## "clara" = curta com a principal 33% mais forte (a 1a tentativa: o vermelho da pele já batia no teto em ~35% do rosto).
VARIANTS = {"curta": LIGHTS, "ampla": _variant(dx_key=1.45), "forte": _variant(k_key=1.15, k_fill=0.5),
            "clara": _variant(k_key=1.33)}
SMOKE_ALPHA = 0.5
SMOKE_GLOW = 0.7          # fumaça menos auto-iluminada que antes (1,1): não vira uma faixa de luz no rosto
SMOKE_CURL = 0.13
SMOKE_DRIFT = (1.0, -0.35)   # para a esquerda dele (direita da tela) e um pouco para a frente, longe do rosto
