"""T-329 (etapa 2 da T-323): o PRÉDIO GRANDE ao fundo do menu (IBuilding49 = centro de distribuição da 丸八運輸) e a
GARAGEM NOVA (galpão Warehouse com as 2 portas de enrolar separadas e a oficina por dentro), a partir de
docs/Referencias/Menu - Objetos (liberado pelo Marco; a pasta bruta nunca vai para o Git nem para o APK).

Uso (raiz do projeto; Blender e Godot nunca juntos):
    blender -b --factory-startup -P blender/scripts/build_t329_menu.py -- [--only building,garage]
            [--src "docs/Referencias/Menu - Objetos"] [--preview PASTA_ABS]
Saídas (sem imagem dentro dos .glb: o jogo monta os materiais pelo nome, `MenuStopT329.materials`):
    game/assets/scenery/menu_t329/building.glb + garage.glb + layout.json
    game/assets/textures/menu_t329/building.png (1024), windows.png (256), garage.png (2048 x 1024)
O interior da garagem reaproveita os materiais e o atlas de objetos da T-323 (t323_*; nenhum MB a mais).
Determinístico (mesmas entradas, mesmos pixels e a mesma geometria). Os originais nunca são alterados.
"""
import json
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t323_kit as K  # noqa: E402
from lib import t323_tex as TX  # noqa: E402
from lib import t329_building as B49  # noqa: E402
from lib import t329_garage as GAR  # noqa: E402
from lib import t329_tex as T9  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SCENERY = os.path.join(ROOT, "game", "assets", "scenery", "menu_t329")
TEXTURES = os.path.join(ROOT, "game", "assets", "textures", "menu_t329")


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"only": "building,garage", "src": os.path.join(ROOT, "docs", "Referencias", "Menu - Objetos"), "preview": ""}
    for i, v in enumerate(a):
        if v in ("--only", "--src", "--preview"):
            out[v[2:]] = a[i + 1]
    return out


def props(src):
    """Objetos da T-323 usados na oficina (estantes e caixas do Storage Solutions, tambores do Industrial Map)."""
    U = os.path.join(src, "Industrial+Map", "Industrial Map")
    P = K.read_fbx(os.path.join(src, "Storage_Solutions_FBX", "Storage_Solutions.fbx"), align=True)
    d = K.read_fbx(os.path.join(U, "Barrels", "Barrel_v2", "Source", "Barrel_v2.FBX"), keep="quadro")
    P["drums"] = d[sorted(d)[0]]
    d = K.read_fbx(os.path.join(U, "Barrels", "Barrel_v1", "Source", "Barrel_v1.FBX"), lod="_LD3")
    P["drum_red"] = d[sorted(d)[0]]
    return P


def tris(objs):
    return sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons)


def pivot_bottom(ob):
    """Origem do objeto no centro da base (a porta sobe a partir daí)."""
    vs = [v.co for v in ob.data.vertices]
    c = Vector(((min(v.x for v in vs) + max(v.x for v in vs)) / 2, (min(v.y for v in vs) + max(v.y for v in vs)) / 2,
                min(v.z for v in vs)))
    ob.data.transform(Matrix.Translation(-c))
    ob.location = c
    return K.b2g(tuple(c))


def build_garage(src, props_cells, P):
    wh = os.path.join(src, "Warehouse", "without durt")
    cells = T9.garage(os.path.join(wh, "texture"), os.path.join(TEXTURES, "garage.png"))
    raw = K.read_fbx(os.path.join(wh, "Warehouse.fbx"), drop="pSphere", center=False)
    S = K.Scene({"props": props_cells})
    doors = GAR.shell(S, raw, cells)
    GAR.interior(S, P)
    GAR.outside(S, P)
    objs = S.build("garage")
    gates = {}
    for key in sorted(doors):
        G = K.Scene({})
        GAR.door_scene(G, doors[key])
        go = G.build("Gate_" + key)
        gates[key] = [round(v, 4) for v in pivot_bottom(go[0])]
        objs += go
        print("T329_GATE %s faces=%d pivot=%s" % (key, len(doors[key]), gates[key]))
    K.export(os.path.join(SCENERY, "garage.glb"), objs)
    print("T329_GARAGE tris=%d" % tris(objs))
    return objs, gates


def build_building(src):
    tex = os.path.join(src, "Textures", "Textures")
    T9.building(tex, os.path.join(TEXTURES, "building.png"))
    win = T9.windows(os.path.join(TEXTURES, "windows.png"))
    refl = T9.load_scaled(os.path.join(tex, "IBuilding49_Reflection.png"), 1024)[:, :, 0]

    def glass(u, v):
        return refl[min(1023, max(0, int((1.0 - v) * 1024))), min(1023, max(0, int(u * 1024)))] < 0.6
    raw = K.read_fbx(os.path.join(src, "IBuilding49.fbx"), drop=B49.DROP, center=False)
    S = K.Scene({})
    count = B49.build(S, raw, glass, win)
    objs = S.build("b49")
    K.export(os.path.join(SCENERY, "building.glb"), objs)
    print("T329_BUILDING tris=%d vidros=%s" % (tris(objs), json.dumps(count, sort_keys=True)))
    return objs


def preview(objs_g, objs_b, out_dir):
    """Prévia (Eevee) com as texturas: garagem de frente (portas abertas), por dentro, e o prédio em 3/4."""
    os.makedirs(out_dir, exist_ok=True)
    sc = bpy.context.scene
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            sc.render.engine = eng
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = "Standard"
    tex = {"t329_wh": os.path.join(TEXTURES, "garage.png"), "t329_b49": os.path.join(TEXTURES, "building.png"),
           "t329_win": os.path.join(TEXTURES, "windows.png"),
           "t323_props": os.path.join(ROOT, "game", "assets", "textures", "menu_t323", "props.png"),
           "t323_wood": os.path.join(ROOT, "game", "assets", "textures", "menu_t323", "wood.png")}
    for m in bpy.data.materials:
        if not (m.name.startswith("t329") or m.name.startswith("t323")):
            continue
        nt = m.node_tree
        b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        vc = nt.nodes.new("ShaderNodeVertexColor")
        vc.layer_name = "Col"
        col = vc.outputs["Color"]
        if m.name in tex:
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(tex[m.name], check_existing=True)
            mix = nt.nodes.new("ShaderNodeMix")
            mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
            mix.inputs[0].default_value = 1.0
            nt.links.new(t.outputs["Color"], mix.inputs[6])
            nt.links.new(col, mix.inputs[7])
            col = mix.outputs[2]
        nt.links.new(col, b.inputs["Base Color"])
        if m.name in ("t329_win", "t323_glow"):
            nt.links.new(col, b.inputs["Emission Color"])
            b.inputs["Emission Strength"].default_value = 2.0
    w = bpy.data.worlds.new("w")
    w.color = (0.32, 0.34, 0.4)
    sc.world = w
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 2.5
    sun.rotation_euler = (0.9, 0.2, 2.4)
    sc.collection.objects.link(sun)
    lamp = bpy.data.objects.new("in", bpy.data.lights.new("in", "POINT"))
    lamp.data.energy = 3000
    lamp.location = K.g2b((0.0, 4.2, 0.0))
    sc.collection.objects.link(lamp)
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
    cam.data.lens = 28
    sc.collection.objects.link(cam)
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = 960, 540

    def shot(name, show, loc_g, tgt_g):
        for o in bpy.data.objects:
            if o.type == "MESH":
                o.hide_render = o not in show
        cam.location = K.g2b(loc_g)
        cam.rotation_euler = (Vector(K.g2b(tgt_g)) - Vector(K.g2b(loc_g))).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(out_dir, name + ".png")
        bpy.ops.render.render(write_still=True)
    if objs_g:
        open_g = [o for o in objs_g if not o.name.startswith("Gate_")]
        shot("garage_closed", objs_g, (-3.0, 3.0, -26.0), (-2.5, 2.5, 0.0))
        shot("garage_open", open_g, (-3.0, 3.0, -24.0), (-2.5, 2.2, 0.0))
        shot("garage_inside", open_g, (0.97, 2.0, -9.5), (-1.0, 1.6, 6.0))
    if objs_b:
        lamp.hide_render = True
        shot("building_34", objs_b, (32.0, 8.0, -40.0), (0.0, 4.0, 0.0))
        shot("building_front", objs_b, (0.0, 5.0, -45.0), (0.0, 5.0, 0.0))
    print("T329_PREVIEW", out_dir)


def main():
    a = args()
    only = a["only"].split(",")
    objs_g, objs_b = [], []
    if "garage" in only:
        tmp = os.path.join(bpy.app.tempdir or os.environ.get("TEMP", "."), "t329_props_cells.png")
        props_cells = TX.props_atlas(a["src"], tmp)          # mesmas células do props.png da T-323 (determinístico)
        P = props(a["src"])
        objs_g, gates = build_garage(a["src"], props_cells, P)
        layout = {"doors": {k: {"x": list(GAR.DOORS[k]), "pivot": gates[k]} for k in gates}, "door_h": GAR.DOOR_H,
                  "door_z": GAR.DOOR_Z, "inside": [GAR.IN_X[0], GAR.IN_X[1], GAR.IN_Z[0], GAR.IN_Z[1], GAR.CEIL]}
    if "building" in only:
        objs_b = build_building(a["src"])
    lay_path = os.path.join(SCENERY, "layout.json")
    old = json.load(open(lay_path)) if os.path.exists(lay_path) else {}
    if "garage" in only:
        old["garage"] = layout
    if "building" in only:
        old["building"] = {"top": B49.TOP, "sign": B49.SIGN}
    os.makedirs(SCENERY, exist_ok=True)
    with open(lay_path, "w", newline="\n") as f:
        json.dump(old, f, indent=1, sort_keys=True)
        f.write("\n")
    if a["preview"]:
        preview(objs_g, objs_b, a["preview"])
    print("OK")


main()
