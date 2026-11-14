"""T-390: texturas dos modelos da Meshy gravadas (bake no Cycles) da malha ORIGINAL para a malha leve.

Por que bake: reduzir 200 a 800 vezes com a UV da Meshy (centenas de ilhas) rasga a arte em cacos (teste da lata,
2026-11-14). Então a malha leve ganha UV nova (Smart UV) e recebe, da malha alta:
  - cor      (passe EMIT com a cor ligada na emissão; vira sRGB e JPEG qualidade 88);
  - ORM      (R = 1, G = rugosidade, B = metálico; PNG). Metal todo zero = só G; rugosidade quase constante e sem
              metal = nenhuma textura (número no material);
  - normal   (passe NORMAL em espaço tangente; inclui a forma perdida na redução + a normal da Meshy; PNG);
  - emissão  só quando a tabela pede (`emit`: lâmpadas); senão descartada.
Os mapas de origem (cor 4096, normal 4096, metálico/rugosidade/emissão 2048) são lidos em 2048 para o bake.
Determinístico: Cycles na CPU, semente fixa, mesmas amostras.
"""
from __future__ import annotations

import glob
import os

import bpy
import numpy as np

METAL_MIN = 0.06         # abaixo disto o metálico é zero
ROUGH_FLAT = 0.03        # desvio padrão abaixo disto = rugosidade constante
SRC_PX = 2048            # tamanho em que os mapas de origem são lidos


def find_maps(folder: str) -> dict:
    """Arquivos de textura soltos ao lado do .fbx (nomes fixos da Meshy)."""
    out = {}
    for p in sorted(glob.glob(os.path.join(folder, "*.png"))):
        b = os.path.basename(p).lower()
        for k in ("normal", "metallic", "roughness", "emission"):
            if b.endswith("_%s.png" % k):
                out[k] = p
        if "image-to-3d-texture" in b:
            out["base"] = p
    return out


def _load(path: str, non_color: bool):
    im = bpy.data.images.load(path)
    if non_color:
        im.colorspace_settings.name = "Non-Color"
    src = list(im.size)
    if im.size[0] > SRC_PX:
        im.scale(SRC_PX, SRC_PX)
    return im, src


def _px(im) -> np.ndarray:
    w, h = im.size
    a = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(a)
    return a.reshape(h, w, 4)


def _to_srgb(c: np.ndarray) -> np.ndarray:
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055)


def _write(name: str, arr: np.ndarray, path: str, fmt: str, non_color: bool):
    h, w = arr.shape[:2]
    im = bpy.data.images.new(name, w, h, alpha=False)
    if non_color:
        im.colorspace_settings.name = "Non-Color"
    a = np.array(arr, dtype=np.float32)
    a[..., 3] = 1.0
    im.pixels.foreach_set(np.clip(a, 0, 1).ravel())
    im.filepath_raw = path
    im.file_format = fmt
    if fmt == "JPEG":
        im.save(filepath=path, quality=88)
    else:
        im.save()
    bpy.data.images.remove(im)
    out = bpy.data.images.load(path)
    if non_color:
        out.colorspace_settings.name = "Non-Color"
    out.name = name
    return out


class Source:
    """Material da malha alta com os mapas da Meshy, trocável entre os passes do bake."""

    def __init__(self, folder: str, mat_name: str):
        self.maps = find_maps(folder)
        self.info: dict = {"source_maps": {}}
        self.img: dict = {}
        for k in ("base", "roughness", "metallic", "normal", "emission"):
            if k in self.maps:
                self.img[k], self.info["source_maps"][k] = _load(self.maps[k], k != "base" and k != "emission")
        m = self.img.get("metallic")
        r = self.img.get("roughness")
        self.metal_max = float(_px(m)[..., 0].max()) if m else 0.0
        rp = _px(r)[..., 0] if r else None
        self.rough_mean = float(rp.mean()) if rp is not None else 0.5
        self.rough_flat = rp is None or float(rp.std()) < ROUGH_FLAT
        self.mat = bpy.data.materials.new(mat_name)
        self.mat.use_nodes = True

    def _reset(self):
        nt = self.mat.node_tree
        for n in list(nt.nodes):
            nt.nodes.remove(n)
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        return nt, out

    def emit(self, key: str) -> None:
        """Superfície = só emissão com o mapa `key` (cor, metal, rugosidade ou emissão)."""
        nt, out = self._reset()
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = self.img[key]
        e = nt.nodes.new("ShaderNodeEmission")
        e.inputs["Strength"].default_value = 1.0
        nt.links.new(t.outputs["Color"], e.inputs["Color"])
        nt.links.new(e.outputs["Emission"], out.inputs["Surface"])

    def normal(self) -> None:
        nt, out = self._reset()
        b = nt.nodes.new("ShaderNodeBsdfPrincipled")
        nt.links.new(b.outputs["BSDF"], out.inputs["Surface"])
        if "normal" in self.img:
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = self.img["normal"]
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(t.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])

    def free(self) -> None:
        for im in self.img.values():
            bpy.data.images.remove(im)
        self.img = {}


def setup_cycles(samples: int = 2) -> None:
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    sc.cycles.seed = 390
    sc.cycles.use_denoising = False
    if sc.world is None:
        sc.world = bpy.data.worlds.new("bake_world")
    sc.render.bake.margin = 8
    sc.render.bake.margin_type = "EXTEND"


def _bake(kind: str, hi, low, size: int, cage: float, ray: float) -> np.ndarray:
    img = bpy.data.images.new("__bake", size, size, alpha=False, float_buffer=True)
    img.colorspace_settings.name = "Non-Color"
    nt = low.data.materials[0].node_tree
    node = nt.nodes.get("__bake") or nt.nodes.new("ShaderNodeTexImage")
    node.name = "__bake"
    node.image = img
    nt.nodes.active = node
    bpy.ops.object.select_all(action="DESELECT")
    hi.select_set(True)
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    kw = dict(type=kind, use_selected_to_active=True, cage_extrusion=cage, max_ray_distance=ray, margin=8)
    if kind == "NORMAL":
        kw.update(normal_space="TANGENT", normal_r="POS_X", normal_g="POS_Y", normal_b="POS_Z")
    bpy.ops.object.bake(**kw)
    a = _px(img).copy()
    nt.nodes.remove(node)
    bpy.data.images.remove(img)
    return a


def bake_all(src: Source, hi, low, mid: str, spec: dict, tmp: str, span: float, cage_ray=None) -> tuple:
    """Grava os mapas na `low` (UV já feita) e devolve (material final, info). cage_ray = (gaiola, raio) em
    metros; padrão 2 % e 5 % do maior lado."""
    hi.data.materials.clear()
    hi.data.materials.append(src.mat)
    bmat = bpy.data.materials.new("__bake_target")
    bmat.use_nodes = True
    low.data.materials.clear()
    low.data.materials.append(bmat)
    cage, ray = cage_ray if cage_ray else (span * 0.02, span * 0.05)
    info = dict(src.info)
    info["metal_max"] = round(src.metal_max, 3)
    info["rough_mean"] = round(src.rough_mean, 3)
    files = {}
    src.emit("base")
    col = _bake("EMIT", hi, low, spec["base"], cage, ray)
    col[..., :3] = _to_srgb(col[..., :3])
    files["albedo"] = _write(mid + "_albedo", col, os.path.join(tmp, mid + "_albedo.jpg"), "JPEG", False)
    info["albedo"] = [spec["base"], spec["base"], "RGB", "jpg"]
    has_metal = src.metal_max >= METAL_MIN
    info["orm"] = None
    if has_metal or not src.rough_flat:
        n = spec["orm"]
        orm = np.ones((n, n, 4), dtype=np.float32)
        if "roughness" in src.img:
            src.emit("roughness")
            orm[..., 1] = _bake("EMIT", hi, low, n, cage, ray)[..., 0]
        else:
            orm[..., 1] = 0.5
        orm[..., 2] = 0.0
        if has_metal:
            src.emit("metallic")
            orm[..., 2] = _bake("EMIT", hi, low, n, cage, ray)[..., 0]
        files["orm"] = _write(mid + "_orm", orm, os.path.join(tmp, mid + "_orm.png"), "PNG", True)
        info["orm"] = [n, n, "R=1 G=rugosidade B=metal" if has_metal else "R=1 G=rugosidade", "png"]
    info["normal"] = None
    if spec.get("normal"):
        src.normal()
        nrm = _bake("NORMAL", hi, low, spec["normal"], cage, ray)
        files["normal"] = _write(mid + "_nrm", nrm, os.path.join(tmp, mid + "_nrm.png"), "PNG", True)
        info["normal"] = [spec["normal"], spec["normal"], "tangente OpenGL (+Y)", "png"]
    info["emission"] = None
    if spec.get("emit") and "emission" in src.img:
        src.emit("emission")
        e = _bake("EMIT", hi, low, spec["emit_px"], cage, ray)
        e[..., :3] = _to_srgb(e[..., :3])
        files["emission"] = _write(mid + "_emit", e, os.path.join(tmp, mid + "_emit.jpg"), "JPEG", False)
        info["emission"] = [spec["emit_px"], spec["emit_px"], "RGB", "jpg"]
    low.data.materials.clear()
    bpy.data.materials.remove(bmat)
    mat = final_material(mid, files, src, has_metal)
    low.data.materials.append(mat)
    return mat, info


def final_material(mid: str, files: dict, src: Source, has_metal: bool):
    mat = bpy.data.materials.new(mid)
    mat.use_nodes = True
    nt = mat.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = files["albedo"]
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    nt.nodes.active = t                         # a prévia (Workbench) usa a imagem ativa
    b.inputs["Metallic"].default_value = 0.0
    b.inputs["Roughness"].default_value = round(src.rough_mean, 3)
    if "orm" in files:
        o = nt.nodes.new("ShaderNodeTexImage")
        o.image = files["orm"]
        sep = nt.nodes.new("ShaderNodeSeparateColor")
        nt.links.new(o.outputs["Color"], sep.inputs["Color"])
        nt.links.new(sep.outputs["Green"], b.inputs["Roughness"])
        if has_metal:
            nt.links.new(sep.outputs["Blue"], b.inputs["Metallic"])
    if "normal" in files:
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = files["normal"]
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    if "emission" in files:
        e = nt.nodes.new("ShaderNodeTexImage")
        e.image = files["emission"]
        nt.links.new(e.outputs["Color"], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = 1.0
    nt.nodes.active = t
    return mat


def lod_material(mid: str, src: Source, hi, low, size: int, tmp: str, span: float):
    """Material do LOD: só a cor (gravada da malha alta na UV do LOD), rugosidade fixa, sem metal."""
    bmat = bpy.data.materials.new("__bake_target")
    bmat.use_nodes = True
    low.data.materials.clear()
    low.data.materials.append(bmat)
    src.emit("base")
    col = _bake("EMIT", hi, low, size, span * 0.02, span * 0.05)
    col[..., :3] = _to_srgb(col[..., :3])
    im = _write(mid + "_albedo", col, os.path.join(tmp, mid + "_albedo.jpg"), "JPEG", False)
    low.data.materials.clear()
    bpy.data.materials.remove(bmat)
    m = bpy.data.materials.new(mid)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = im
    m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
    m.node_tree.nodes.active = t
    b.inputs["Roughness"].default_value = round(src.rough_mean, 3)
    b.inputs["Metallic"].default_value = 0.0
    low.data.materials.append(m)
    return m
