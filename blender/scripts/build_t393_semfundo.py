"""T-393: retratos dos personagens SEM FUNDO (PNG com transparência), a partir das imagens da Meshy em docs/Personagens.

Uso (raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_t393_semfundo.py -- [--only boss_suit,mechanic]
          [--out PASTA_ABS] [--sheet PASTA_ABS]

- Lê docs/Personagens/**/<nome>.png (pula a pasta "Pintura do caminhão" e os *_semfundo.png).
- Grava <nome>_semfundo.png AO LADO do original (mesmo tamanho, RGBA). O original nunca é alterado.
  --out PASTA grava lá em vez de ao lado (para testar sem mexer em nada).
- --sheet PASTA: folhas de contato (tabuleiro claro e escuro) + medidas em semfundo_t393.json.
- Depois, para o jogo: godot --headless --path game -s res://tools_dev/make_portraits_t366.gd (usa os _semfundo).
"""
from __future__ import annotations

import json
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import t393_matte as M  # noqa: E402
from lib import t393_sheet as S  # noqa: E402
from lib.export import save_png  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "docs", "Personagens")
SKIP_DIRS = ("Pintura do caminh",)
SUFFIX = "_semfundo"

# Ajustes por imagem (nome sem .png, ou prefixo terminado em "*"). Corpo inteiro (1152x1536): chão e sombra viram fundo.
# Mecânico e terno: o vão entre o braço e o tronco (fundo na sombra do corpo, encostado embaixo) tem um granulado
# parecido com tecido; nesses dois a roupa não é cinza do tom do fundo (jaqueta vinho / camiseta clara; terno bem mais
# escuro, camisa branca), então a regra pode ser mais solta sem comer roupa.
OPTS: dict[str, dict] = {
    "mechanic*": {"shadow_g": 3.0},
    # este é de corpo inteiro em 896x1200: chão é fundo (borda de baixo vale), mas SEM a regra da sombra no chão
    # (a calça cinza dele tem o tom do chão)
    "mechanic": {"shadow_g": 1.3, "border_sides": "tlrb"},
    "boss_suit*": {"shadow_g": 3.0},
    # T-617: rivais comuns, corpo inteiro em 896x1200 num fundo de estúdio com textura: chão vira fundo e só fica
    # o pedaço ligado ao corpo (o fundo granulado deixava manchas soltas perto do cabelo e dos braços).
    "trovao_rosa": {"shadow": True, "border_sides": "tlrb", "keep_main": True},
    "dragao_aco": {"shadow": True, "border_sides": "tlrb", "keep_main": True},
    "lua_cromada": {"shadow": True, "border_sides": "tlrb", "keep_main": True},
}


def keep_main(rgba: np.ndarray) -> np.ndarray:
    """T-617: zera o alfa de tudo que não está ligado ao maior pedaço opaco (o personagem)."""
    solid = rgba[..., 3] > 0.5
    lab, n = M.label(M.dilate(solid, 2))
    if n < 2:
        return rgba
    sizes = np.bincount(lab.ravel())
    sizes[0] = 0
    main = lab == int(sizes.argmax())
    out = rgba.copy()
    out[..., 3] = np.where(main, out[..., 3], 0.0)
    return out


def opts_for(name: str, w: int) -> dict:
    o: dict = {}
    if w >= 1100:                      # corpo inteiro: os pés não encostam embaixo, o chão é fundo
        o["shadow"] = True
        o["border_sides"] = "tlrb"
    for k, v in OPTS.items():
        if name == k or (k.endswith("*") and name.startswith(k[:-1])):
            o.update(v)
    if "--debug" in sys.argv:
        o["debug"] = True
    return o


def sources(only: list[str]) -> list[str]:
    out = []
    for d, _dirs, files in os.walk(SRC):
        if any(k in d for k in SKIP_DIRS):
            continue
        for f in files:
            if not f.lower().endswith(".png") or f[:-4].endswith(SUFFIX):
                continue
            if only and not any(k in f for k in only):
                continue
            out.append(os.path.join(d, f))
    return sorted(out)


def load_rgb(path: str) -> np.ndarray:
    img = bpy.data.images.load(path, check_existing=False)
    try:
        img.colorspace_settings.name = "Non-Color"
        w, h = img.size
        buf = np.empty(w * h * 4, np.float32)
        img.pixels.foreach_get(buf)
    finally:
        bpy.data.images.remove(img)
    return np.ascontiguousarray(buf.reshape(h, w, 4)[::-1, :, :3] * 255.0)


def group_of(path: str) -> str:
    rel = os.path.relpath(path, SRC)
    parts = rel.replace("\\", "/").split("/")
    if len(parts) > 1:
        return parts[0]
    stem = parts[0][:-4]
    for k in ("_angry", "_lose", "_neutral", "_talk", "_win"):
        if stem.endswith(k):
            stem = stem[: -len(k)]
    return stem


def main() -> None:
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    only: list[str] = []
    out_dir = ""
    sheet_dir = ""
    for i, a in enumerate(argv):
        if a == "--only":
            only = argv[i + 1].split(",")
        elif a == "--out":
            out_dir = argv[i + 1]
        elif a == "--sheet":
            sheet_dir = argv[i + 1]
    report: dict = {}
    groups: dict[str, list] = {}
    for p in sources(only):
        name = os.path.basename(p)[:-4]
        rgb = load_rgb(p)
        rgba, info = M.matte(rgb, opts_for(name, rgb.shape[1]))
        if opts_for(name, rgb.shape[1]).get("keep_main"):
            rgba = keep_main(rgba)
        dst_dir = out_dir or os.path.dirname(p)
        dst = os.path.join(dst_dir, name + SUFFIX + ".png")
        save_png(rgba, dst)
        info["src"] = os.path.relpath(p, ROOT).replace("\\", "/")
        info["dst"] = os.path.relpath(dst, ROOT).replace("\\", "/") if not out_dir else dst
        report[name] = info
        print("SEMFUNDO %-34s opaco %.3f transp %.3f parcial %.4f buracos %d ruido %.2f" % (
            name, info["opaque"], info["transparent"], info["partial"], info["holes"], info["bg_noise"]))
        if sheet_dir:
            groups.setdefault(group_of(p), []).append((name, rgba))
    if sheet_dir:
        os.makedirs(sheet_dir, exist_ok=True)
        rows = []
        for g in sorted(groups):
            items = sorted(groups[g], key=lambda t: (not t[0].endswith("_neutral"), t[0]))
            rows.append((g, [im for _, im in items]))
        for dark in (False, True):
            tag = "escuro" if dark else "claro"
            for i in range(0, len(rows), 3):
                part = rows[i:i + 3]
                sh, legend = S.sheet(part, dark)
                f = os.path.join(sheet_dir, "contact_sheet_%s_%d.png" % (tag, i // 3 + 1))
                save_png(sh, f)
                with open(f + ".txt", "w", encoding="utf-8") as fh:
                    fh.write("\n".join(legend) + "\n")
                print("SHEET", f)
        with open(os.path.join(sheet_dir, "semfundo_t393.json"), "w", encoding="utf-8") as fh:
            json.dump(report, fh, ensure_ascii=False, indent=1, sort_keys=True)


main()
