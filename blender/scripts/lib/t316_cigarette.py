"""T-316: cigarro aceso entre os lábios do chefe 1 (Daigo Tanaka) (Rival1) nos retratos renderizados.

Mesmos números do jogo (game/scripts/people/rival_figure.gd `CIGARETTE` e lit_cigarette.gd): ponta do filtro no espaço
do osso da cabeça (x = esquerda dele, y = ao longo do osso/para cima, z = para a frente; metros) e a direção do cigarro.
O glTF do Rival1 sai deste mesmo .fbx sem correção de eixo dos ossos, então o espaço do osso é o mesmo nos dois.
Peças: filtro, papel, cinza e brasa (emissiva laranja + halo suave); fumaça = fiapo de esferas translúcidas subindo
da ponta (no mundo: criar de novo depois de posar a cabeça).
"""
import math

import bpy
from mathutils import Matrix, Vector

POS = (0.012, 0.02, 0.097)
DIR = (0.4, -0.22, 0.89)
## Retratos: mesma boca e mesmo lado (esquerda dele), menos para o lado e mais caído; a câmera deles fica do lado
## esquerdo dele e veria o cigarro do jogo de ponta (curtinho).
DIR_PORTRAIT = (0.12, -0.5, 0.86)
FILTER_LEN = 0.024
PAPER_LEN = 0.044
ASH_LEN = 0.005
EMBER_LEN = 0.007
RADIUS = 0.0048
TOTAL = FILTER_LEN + PAPER_LEN + ASH_LEN + EMBER_LEN


def _mat(name, color, rough=0.6, emit=None, strength=0.0, alpha=1.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    b.inputs["Roughness"].default_value = rough
    if emit is not None:
        b.inputs["Emission Color"].default_value = (emit[0], emit[1], emit[2], 1.0)
        b.inputs["Emission Strength"].default_value = strength
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        if hasattr(m, "surface_render_method"):
            m.surface_render_method = "BLENDED"
        elif hasattr(m, "blend_method"):
            m.blend_method = "BLEND"
    return m


def _cyl(name, length, radius, y0, mat, parent):
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=radius, depth=length)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat)
    o.parent = parent
    o.matrix_parent_inverse = Matrix.Identity(4)
    # cylinder along Z -> along the cigarette's +Y
    o.matrix_basis = Matrix.Translation((0.0, y0 + length * 0.5, 0.0)) @ Matrix.Rotation(-math.pi * 0.5, 4, "X")
    return o


def _sphere(name, radius, loc, mat, parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=radius, location=loc)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat)
    if parent is not None:
        o.parent = parent
        o.matrix_parent_inverse = Matrix.Identity(4)
        o.location = loc
    return o


def add(arm, head_name, direction=DIR):
    """Cria o cigarro preso ao osso `head_name` (na pose atual) e devolve o objeto raiz (Empty "Cigarette").
    `direction` (espaço do osso) = DIR do jogo; os retratos podem caí-lo um pouco mais para ler na câmera deles."""
    bpy.context.view_layer.update()
    pb = arm.pose.bones[head_name]
    loc, rot, _scale = (arm.matrix_world @ pb.matrix).decompose()
    y = Vector(direction).normalized()
    x = Vector((0.0, 1.0, 0.0)).cross(y).normalized()
    z = x.cross(y)
    basis = Matrix((x, y, z)).transposed().to_4x4()
    world = Matrix.Translation(loc) @ rot.to_matrix().to_4x4() @ Matrix.Translation(Vector(POS)) @ basis
    root = bpy.data.objects.new("Cigarette", None)
    bpy.context.scene.collection.objects.link(root)
    root.matrix_world = world
    y0 = 0.0
    _cyl("CigFilter", FILTER_LEN, RADIUS, y0, _mat("cig_filter", (0.83, 0.55, 0.28), 0.7), root)
    y0 += FILTER_LEN
    _cyl("CigPaper", PAPER_LEN, RADIUS, y0, _mat("cig_paper", (0.95, 0.94, 0.9), 0.55), root)
    y0 += PAPER_LEN
    _cyl("CigAsh", ASH_LEN, RADIUS * 0.97, y0, _mat("cig_ash", (0.42, 0.4, 0.38), 0.95), root)
    y0 += ASH_LEN
    # T-324: brasa só emissiva (cor-base preta: a luz principal não a clareia para amarelo); vermelho estoura em 1 e o
    # verde fica ~0,2 -> laranja vivo (255, ~125, ~25) no PNG "Standard"
    _cyl("CigEmber", EMBER_LEN, RADIUS * 0.92, y0,
         _mat("cig_ember", (0.0, 0.0, 0.0), 0.9, (1.0, 0.08, 0.005), 2.6), root)
    _sphere("CigHalo", 0.0088, (0.0, TOTAL - EMBER_LEN * 0.3, 0.0),
            _mat("cig_halo", (0.0, 0.0, 0.0), 1.0, (1.0, 0.1, 0.01), 1.3, alpha=0.32), root)
    for o in root.children:                   # the cigarette does not shade the face (nor its own ember light)
        if o.name.startswith(("CigEmber", "CigHalo", "CigAsh")) and hasattr(o, "visible_shadow"):
            o.visible_shadow = False
    bpy.context.view_layer.update()
    root.parent = arm
    root.parent_type = "BONE"
    root.parent_bone = head_name
    root.matrix_world = world
    return root


def tip_world(root, ahead=0.0):
    """Ponta acesa no mundo; `ahead` m além dela, ao longo do cigarro (lugar da luz da brasa, fora da malha)."""
    bpy.context.view_layer.update()
    return root.matrix_world @ Vector((0.0, TOTAL + ahead, 0.0))


def _puff_mat(name, alpha, glow=1.1):
    """Disco macio (gradiente esférico -> transparente), auto-iluminado cinza-azulado: fumaça sem textura."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    coord = nt.nodes.new("ShaderNodeTexCoord")
    grad = nt.nodes.new("ShaderNodeTexGradient")
    grad.gradient_type = "SPHERICAL"
    soft = nt.nodes.new("ShaderNodeMath")
    soft.operation = "POWER"
    soft.inputs[1].default_value = 1.8
    amt = nt.nodes.new("ShaderNodeMath")
    amt.operation = "MULTIPLY"
    amt.inputs[1].default_value = alpha
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs["Color"].default_value = (0.8, 0.82, 0.88, 1.0)
    emit.inputs["Strength"].default_value = glow
    clear = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(coord.outputs["Object"], grad.inputs["Vector"])
    nt.links.new(grad.outputs["Fac"], soft.inputs[0])
    nt.links.new(soft.outputs[0], amt.inputs[0])
    nt.links.new(amt.outputs[0], mix.inputs["Fac"])
    nt.links.new(clear.outputs[0], mix.inputs[1])
    nt.links.new(emit.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    if hasattr(m, "surface_render_method"):
        m.surface_render_method = "BLENDED"
    elif hasattr(m, "blend_method"):
        m.blend_method = "BLEND"
    return m


def smoke(root, drift=(1.0, 0.0), alpha=0.5, glow=1.1, curl=0.06):
    """Fiapo de fumaça subindo da brasa (mundo, +Z para cima), discos macios virados para a frente (-Y, a câmera dos
    retratos) que crescem e somem; `drift` = para onde a fumaça é levada (x, y do mundo; padrão: para a esquerda dele,
    longe do rosto); `alpha` = densidade no começo do fiapo, `glow` = auto-iluminação, `curl` = quanto o fiapo se
    afasta (m, no alto). Apaga o anterior. Determinístico."""
    for o in [o for o in bpy.data.objects if o.name.startswith("CigSmoke")]:
        bpy.data.objects.remove(o)
    tip = tip_world(root)
    n = 30
    for i in range(n):
        u = i / (n - 1)
        r = 0.007 + 0.03 * u
        side = curl * u ** 1.4 + 0.008 * math.sin(u * 7.0)
        p = tip + Vector((drift[0] * side, drift[1] * side - 0.01, 0.006 + 0.2 * u))
        bpy.ops.mesh.primitive_plane_add(size=2.0, location=p, rotation=(math.pi * 0.5, 0.0, u * 2.3))
        o = bpy.context.active_object
        o.name = "CigSmoke%02d" % i
        o.scale = (r, r, r)
        if hasattr(o, "visible_shadow"):
            o.visible_shadow = False
        o.data.materials.append(_puff_mat("cig_smoke_%02d" % i, alpha * (1.0 - u) ** 1.2 + 0.05, glow))
