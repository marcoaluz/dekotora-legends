"""T-423: dados das 4 peças externas da Meshy (T-390) que viram peças da LOJA.

Gera, a partir de blender/scripts/lib/t423_parts_table.py e dos .json do build (build_t423_parts.py):
  - game/data/parts/<id>.tres (PartDef da loja: raridade incomum, preço/Destaque/fama mínima = faixa "incomum" do
    mesmo encaixe na loja, PROPOSTA para o Marco; economia congelada);
  - as 4 entradas no catalog.json (troca as mesmas ids ou acrescenta no fim; o resto do arquivo fica igual byte a
    byte: o catálogo é escrito com json.dumps(indent=2), igual aos outros geradores, e o script confere isso antes);
  - os textos (nome + descrição, pt-BR e en, sem exclamação) logo depois de "part.fb_bullbar_led.desc" (troca as
    linhas se já existirem; não mexe em mais nada do arquivo).

Uso (raiz do projeto):  python -I tools/gen_t423_data.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
CATALOG = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "catalog.json")
DIR_RES = "res://assets/vehicles/dekotora/accessories/meshy_t423"
DIR_FS = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "accessories", "meshy_t423")
ANCHOR = '"part.fb_bullbar_led.desc"'
OUTER_WHEELS = 6          # aro: catálogo "triangles" = por roda x 6 (como as rodas da T-407)
LOD_M_WHEEL = 12.0
LOD_M = 15.0
CAPS = "pedido do Marco (T-423, 2026-11-15, \"tudo entra\"): peças externas da Meshy da T-390 na loja"


def table() -> tuple:
    ns: dict = {}
    path = os.path.join(ROOT, "blender", "scripts", "lib", "t423_parts_table.py")
    with open(path, encoding="utf-8") as fh:
        exec(compile(fh.read(), path, "exec"), ns)
    return ns["PARTS"], ns["ORDER"], ns["LICENSE"]


def tres(pid: str, p: dict) -> str:
    z = ", ".join('"%s"' % x for x in p["zones"])
    lines = ['[gd_resource type="Resource" script_class="PartDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "", "[resource]",
             'script = ExtResource("1_pd")', 'id = &"%s"' % pid, 'display_key = "part.%s"' % pid,
             'slot = &"%s"' % p["slot"], "zones = PackedStringArray(%s)" % z, "weight_kg = %.1f" % p["weight"],
             "durability = %.1f" % p["dur"], "fame = %d" % p["fame"], "price = %d" % p["price"],
             'accessory_id = "%s"' % pid, 'rarity = &"incomum"', "fame_min = %d" % p["fame_min"]]
    if p.get("fit_cabs"):
        lines.append("fit_cabs = PackedStringArray(%s)" % ", ".join('"%s"' % c for c in p["fit_cabs"]))
    return "\n".join(lines) + "\n"


def _dims(lo: list, hi: list) -> dict:
    return {"x": round(hi[0] - lo[0], 3), "y": round(hi[1] - lo[1], 3), "z": round(hi[2] - lo[2], 3)}


def entry(pid: str, p: dict, j: dict, lic: str) -> dict:
    lo, hi = j["aabb_min"], j["aabb_max"]
    mats = sorted(set(j.get("materials", [])) | set(j.get("lod1_materials", [])))
    e = {"id": pid, "name": p["name_pt"], "category": "sides" if p["kind"] in ("rim", "stack") else "front",
         "model": "%s/%s.glb" % (DIR_RES, pid), "dimensions_m": _dims(lo, hi),
         "bounds_godot": [[round(v, 3) for v in lo], [round(v, 3) for v in hi]], "triangles": int(j["tris"]),
         "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"], "materials_used": mats,
         "materials_available": {}, "customizable": None,
         "preview": "res://assets/vehicles/dekotora/previews/t423_%s_day.png" % pid, "license": lic,
         "fit_warnings": [], "tier": "oficina", "captures": CAPS, "has_sign": False, "sign_cell": -1, "pods": 0,
         "stack": None, "rare": False, "t423": "meshy"}
    if int(j.get("lod1_tris", 0)) > 0:
        e.update({"model_lod": "%s/lod/%s_lod1.glb" % (DIR_RES, pid), "lod_m": LOD_M, "triangles_lod": int(j["lod1_tris"])})
    kind = p["kind"]
    if kind == "rim":
        e.update({"triangles": int(j["tris"]) * OUTER_WHEELS, "triangles_lod": int(j["lod1_tris"]) * OUTER_WHEELS,
                  "triangles_one": int(j["tris"]), "triangles_lod_one": int(j["lod1_tris"]), "lod_m": LOD_M_WHEEL,
                  "mount_point": "MOUNT_WHEEL_FRONT_FACE_R", "mount_point_left": "MOUNT_WHEEL_FRONT_FACE_L",
                  "mirror_for_left": True, "socket": "hubcaps", "fit": "wheel", "nominal_w": 1.0, "wheel_r": 0.52,
                  "broken_tilt": [0.0, 0.0]})
    elif kind == "stack":
        d = e["dimensions_m"]
        e.update({"fit": "stack", "nominal_w": round(d["x"], 3), "nominal": [round(d["x"], 3), round(d["y"], 3), round(d["z"], 3)],
                  "broken_tilt": [2.0, 5.0], "mount_point": "SOCKET_exhaust_stacks_r", "socket": "exhaust_stacks_r",
                  "mount_point_left": "SOCKET_exhaust_stacks_l", "mirror_for_left": True,
                  "socket_left": "exhaust_stacks_l"})
    elif kind == "grille":
        e.update({"mount_point": "SOCKET_grille", "mount_point_left": None, "mirror_for_left": False, "socket": "grille",
                  "fit": "grille", "nominal": [1.3, 0.8, 0.09], "nominal_w": 1.3, "broken_tilt": [2.0, 5.0]})
    else:
        ht, hm, hb = p["heights"]
        e.update({"mount_point": "SOCKET_front_bumper", "mount_point_left": None, "mirror_for_left": False,
                  "socket": "front_bumper", "fit": "bumper", "nominal_w": p["width"],
                  "vfit": {"top": ht, "mid": hm, "bot": hb, "target": p["target"]}, "broken_tilt": [2.0, 4.0]})
    return e


def write_catalog(entries: list) -> None:
    with open(CATALOG, encoding="utf-8", newline="") as fh:
        text = fh.read()
    data = json.loads(text)
    if json.dumps(data, ensure_ascii=False, indent=2) != text:
        raise SystemExit("ERRO: o catalog.json não está no formato json.dumps(indent=2); não regravo (evita mexer no resto)")
    by = {e["id"]: e for e in entries}
    out, seen = [], set()
    for e in data["accessories"]:
        if e["id"] in by:
            out.append(by[e["id"]])
            seen.add(e["id"])
        else:
            out.append(e)
    out += [e for e in entries if e["id"] not in seen]
    data["accessories"] = out
    with open(CATALOG, "w", encoding="utf-8", newline="") as fh:
        fh.write(json.dumps(data, ensure_ascii=False, indent=2))
    print("catalogo:", len(out), "acessorios;", len(entries), "da T-423")


def write_i18n(parts: dict, order: list) -> None:
    for lang, k in (("pt-BR", "pt"), ("en", "en")):
        path = os.path.join(I18N, lang + ".json")
        with open(path, encoding="utf-8", newline="") as fh:
            raw = fh.read()
        nl = "\r\n" if "\r\n" in raw else "\n"
        mine = set()
        new = []
        for pid in order:
            p = parts[pid]
            name, desc = p["name_" + k], p["desc_" + k]
            assert "!" not in name + desc
            new.append(' "part.%s": %s,' % (pid, json.dumps(name, ensure_ascii=False)))
            new.append(' "part.%s.desc": %s,' % (pid, json.dumps(desc, ensure_ascii=False)))
            mine |= {'"part.%s"' % pid, '"part.%s.desc"' % pid}
        lines = [ln for ln in raw.split(nl) if ln.strip().split(":")[0] not in mine]
        at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(ANCHOR + ":"))
        if not lines[at].rstrip().endswith(","):
            raise SystemExit("ERRO: âncora é a última linha do %s" % lang)
        lines[at + 1:at + 1] = new
        text = nl.join(lines)
        json.loads(text)
        with open(path, "w", encoding="utf-8", newline="") as fh:
            fh.write(text)
        print("textos", lang, len(new))


def main() -> None:
    parts, order, lic = table()
    entries = []
    done = []
    for pid in order:
        js = os.path.join(DIR_FS, pid + ".json")
        if not os.path.exists(js):
            print("pulada (sem modelo ainda):", pid)
            continue
        with open(js, encoding="utf-8") as fh:
            j = json.load(fh)
        if "aabb_min" not in j:
            raise SystemExit("ERRO: %s sem medidas" % js)
        entries.append(entry(pid, parts[pid], j, lic))
        with open(os.path.join(PARTS_DIR, pid + ".tres"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(tres(pid, parts[pid]))
        done.append(pid)
    write_catalog(entries)
    write_i18n(parts, done)


if __name__ == "__main__":
    main()
