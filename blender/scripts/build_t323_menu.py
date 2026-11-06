"""T-323: peças do menu principal feitas a partir de docs/Referencias/Menu - Objetos (4 pacotes liberados pelo Marco em
2026-11-06) e de docs/Modelos/Homem: a casinha de Fretes detalhada com o atendente e a fachada da loja com as estantes
atrás da mesa do mapa (Campanha).

Uso (raiz do projeto):
    blender -b --factory-startup -P blender/scripts/build_t323_menu.py -- [--only clerk,scenery]
            [--src "docs/Referencias/Menu - Objetos"] [--man docs/Modelos/Homem] [--preview PASTA_ABS]
Saídas (sem imagem dentro dos .glb: o jogo monta os materiais pelo nome, `MenuStopT323.material`):
    game/assets/people/clerk/clerk.glb + clerk_body.jpg      atendente (~9 mil tri, 3 clipes: idle, greet, bow)
    game/assets/scenery/menu_t323/*.glb                       casinha, objetos do pátio, loja (estantes) e terraço
    game/assets/textures/menu_t323/*.png                      atlas dos objetos, parede de chapa, madeira, decalques
Determinístico (mesmas entradas, mesmos pixels e a mesma geometria). Os originais nunca são alterados.
"""
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t323_booth as BOOTH  # noqa: E402
from lib import t323_clerk as CL  # noqa: E402
from lib import t323_kit as K  # noqa: E402
from lib import t323_store as STORE  # noqa: E402
from lib import t323_tex as TX  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PEOPLE = os.path.join(ROOT, "game", "assets", "people", "clerk")
SCENERY = os.path.join(ROOT, "game", "assets", "scenery", "menu_t323")
TEXTURES = os.path.join(ROOT, "game", "assets", "textures", "menu_t323")


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"only": "clerk,scenery", "src": os.path.join(ROOT, "docs", "Referencias", "Menu - Objetos"),
           "man": os.path.join(ROOT, "docs", "Modelos", "Homem"), "preview": ""}
    for i, v in enumerate(a):
        if v in ("--only", "--src", "--man", "--preview"):
            out[v[2:]] = a[i + 1]
    return out


def export_clerk(arm, body):
    os.makedirs(PEOPLE, exist_ok=True)
    path = os.path.join(PEOPLE, "clerk.glb")
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_animations=True,
                              export_animation_mode="NLA_TRACKS", export_apply=False, export_yup=True,
                              export_image_format="NONE", export_cameras=False, export_lights=False)
    tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
    print("T323_CLERK %s tris=%d bones=%d bytes=%d" % (path, tris, len(arm.data.bones), os.path.getsize(path)))


def preview_clerk(arm, body, out_dir):
    """4 poses x 2 vistas numa folha (Eevee): idle 0 s, idle 2,5 s, greet 0,9 s, bow 0,7 s."""
    from mathutils import Vector
    import numpy as np
    from lib import paint2d as P2
    os.makedirs(out_dir, exist_ok=True)
    sc = bpy.context.scene
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            sc.render.engine = eng
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = "Standard"
    mat = body.data.materials[0]
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tn = nt.nodes.new("ShaderNodeTexImage")
    tn.image = bpy.data.images.load(os.path.join(PEOPLE, "clerk_body.jpg"))
    nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.75
    w = bpy.data.worlds.new("w")
    w.color = (0.18, 0.18, 0.2)
    sc.world = w
    for name, loc, e in (("k", (1.5, -2.6, 2.4), 300), ("f", (-2.2, -1.8, 1.4), 120), ("r", (0.4, 2.6, 2.2), 200)):
        d = bpy.data.lights.new(name, "AREA")
        d.energy = e
        d.size = 1.5
        o = bpy.data.objects.new(name, d)
        sc.collection.objects.link(o)
        o.location = loc
        o.rotation_euler = (Vector((0, 0, 1.2)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    cd = bpy.data.cameras.new("c")
    cd.lens = 55
    cam = bpy.data.objects.new("c", cd)
    sc.collection.objects.link(cam)
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = 360, 520
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "PNG"
    tiles = []
    for clip, t in (("idle", 0.0), ("idle", 2.5), ("greet", 0.9), ("bow", 0.7)):
        CL.pose_at(arm, clip, t)
        for loc, tgt in (((0.0, -3.4, 1.25), (0, 0, 1.05)), ((1.6, -2.2, 1.55), (0, 0, 1.25)), ((0.35, -1.0, 1.62), (0, 0, 1.56))):
            cam.location = loc
            cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
            p = os.path.join(out_dir, "clerk_%s_%.1f_%d.png" % (clip, t, len(tiles) % 3))
            sc.render.filepath = p
            bpy.ops.render.render(write_still=True)
            im = bpy.data.images.load(p)
            a = np.zeros(im.size[0] * im.size[1] * 4, np.float32)
            im.pixels.foreach_get(a)
            tiles.append(a.reshape(im.size[1], im.size[0], 4)[::-1, :, :3])
            bpy.data.images.remove(im)
    rows = [np.concatenate(tiles[i:i + 6], 1) for i in range(0, len(tiles), 6)]
    sheet = np.concatenate(rows, 0)
    P2.save_png(sheet, os.path.join(out_dir, "clerk_sheet.png"))
    print("T323_PREVIEW", os.path.join(out_dir, "clerk_sheet.png"))


def read_props(src):
    """Só os modelos usados, com a origem no centro da base (coordenadas Godot)."""
    U = os.path.join(src, "Industrial+Map", "Industrial Map")
    P = {}

    def one(path, keep=None, lod=None):
        d = K.read_fbx(path, keep=keep, lod=lod)
        return d[sorted(d)[0]]

    P["aircon"] = one(os.path.join(U, "Other_props", "Conditioners", "Conditioner_v1", "Source", "Conditioner_v1.FBX"))
    P["ebox"] = one(os.path.join(U, "Other_props", "Electric_box", "Electric_box_v1", "Source", "Electric_box_v1.FBX"))
    P["dumpster"] = one(os.path.join(U, "Dumpsters", "Dumpsters_v1", "Source", "Dumpsters_v1.FBX"), keep="garbadge")
    pal = K.read_fbx(os.path.join(U, "Other_props", "Palets", "Palet_v1", "Source", "Palet_v1.FBX"))
    P["pallets"] = pal["Palet_v1_set"]
    P["pallet_single"] = pal["Palet_v1_single"]
    P["bags"] = one(os.path.join(U, "Other_props", "Palets", "Bags_on_pallet_v1", "Source", "Bags_on_pallet_v1_1.FBX"))
    P["drums"] = one(os.path.join(U, "Barrels", "Barrel_v2", "Source", "Barrel_v2.FBX"), keep="quadro")
    P["drum_red"] = one(os.path.join(U, "Barrels", "Barrel_v1", "Source", "Barrel_v1.FBX"), lod="_LD3")
    box = K.read_fbx(os.path.join(U, "Boxes", "Wooden_box_v1", "Source", "Wooden_box_v1.FBX"), lod="_LD2")
    P["crate_long"] = box["Wooden_box_v1_LD2"]
    P["crate_sq"] = box["Wooden_box_v1_LD2square"]
    P.update(K.read_fbx(os.path.join(src, "Storage_Solutions_FBX", "Storage_Solutions.fbx"), align=True))
    for k, v in sorted(P.items()):
        print("T323_PROP %-20s tris=%5d size=%s" % (k, sum(len(p[0]) - 2 for p in v), tuple(round(x, 2) for x in K.size_of(v))))
    return P


def build_scenery(a):
    import json
    cells = TX.build_all(a["src"], TEXTURES)
    P = read_props(a["src"])
    S = K.Scene(cells)
    BOOTH.build(S, P)
    booth = S.build("booth")
    K.export(os.path.join(SCENERY, "freight_booth.glb"), booth)
    S2 = K.Scene(cells)
    spots = STORE.build(S2, P)
    store = S2.build("store")
    K.export(os.path.join(SCENERY, "store_front.glb"), store)
    layout = {"clerk": list(BOOTH.CLERK_AT), "booth_size": [BOOTH.W, BOOTH.WALL_TOP, BOOTH.D],
              "window": list(BOOTH.WIN), "smoke": [round(v, 4) for v in spots["smoke"]],
              "table": [round(v, 4) for v in spots["table"]]}
    with open(os.path.join(SCENERY, "layout.json"), "w", newline="\n") as f:
        json.dump(layout, f, indent=1, sort_keys=True)
        f.write("\n")
    return booth, store


def preview_scenery(objs_by, out_dir):
    """Prévia rápida (Eevee) com as texturas e a cor por vértice: casinha de frente/3/4 e a loja com a mesa."""
    from mathutils import Vector
    os.makedirs(out_dir, exist_ok=True)
    sc = bpy.context.scene
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            sc.render.engine = eng
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "PNG"
    tex = {"t323_siding": "siding.png", "t323_wood": "wood.png", "t323_props": "props.png", "t323_decal": "decals.png",
           "t323_decal_glow": "decals.png"}
    for m in bpy.data.materials:
        if not m.name.startswith("t323"):
            continue
        if hasattr(m, "use_nodes") and not m.use_nodes:
            m.use_nodes = True
        nt = m.node_tree
        b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        at = nt.nodes.new("ShaderNodeVertexColor")
        at.layer_name = "Col"
        col = at.outputs["Color"]
        if m.name in tex:
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(os.path.join(TEXTURES, tex[m.name]), check_existing=True)
            mix = nt.nodes.new("ShaderNodeMix")
            mix.data_type = "RGBA"
            mix.blend_type = "MULTIPLY"
            mix.inputs[0].default_value = 1.0
            nt.links.new(t.outputs["Color"], mix.inputs[6])
            nt.links.new(col, mix.inputs[7])
            col = mix.outputs[2]
        nt.links.new(col, b.inputs["Base Color"])
        if "glow" in m.name or "tube" in m.name:
            nt.links.new(col, b.inputs["Emission Color"])
            b.inputs["Emission Strength"].default_value = 3.0
        if m.name == "t323_glass":
            b.inputs["Alpha"].default_value = 0.15
        b.inputs["Metallic"].default_value = 0.5 if m.name == "t323_metal" else 0.0
        b.inputs["Roughness"].default_value = 0.4 if m.name == "t323_metal" else 0.75
    w = bpy.data.worlds.new("w")
    w.color = (0.35, 0.36, 0.4)
    sc.world = w
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3.0
    sun.rotation_euler = (0.9, 0.2, 0.6)
    sc.collection.objects.link(sun)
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
    booth, store = objs_by
    shot("booth_front", booth, (0.8, 1.7, -7.5), (-0.6, 1.4, 1.0))
    shot("booth_34", booth, (6.5, 2.2, -6.0), (0.0, 1.2, 1.0))
    shot("booth_window", booth, (-0.6, 1.6, -2.4), (-0.6, 1.5, 1.5))
    shot("store_table", store, (5.0, 2.6, -4.2), (1.0, 1.0, -4.5))
    shot("store_wide", store, (9.0, 2.5, 1.0), (-1.0, 1.4, -1.0))
    print("T323_PREVIEW_SCENERY", out_dir)


def main():
    a = args()
    only = a["only"].split(",")
    if "clerk" in only:
        arm, body = CL.build(a["man"], PEOPLE)
        export_clerk(arm, body)
        if a["preview"]:
            preview_clerk(arm, body, a["preview"])
    if "scenery" in only:
        if "clerk" in only:
            bpy.ops.wm.read_factory_settings(use_empty=True)
        objs = build_scenery(a)
        if a["preview"]:
            preview_scenery(objs, a["preview"])
    print("OK")


main()
