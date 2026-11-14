"""T-407 (lote 1 da parte 4 do 23F): dados das 6 rodas novas da Meshy.

Gera, a partir da tabela blender/scripts/lib/t407_wheels_table.py e dos .json do build (build_t407_wheels.py):
  - game/data/parts/<id>.tres  (PartDef: encaixe hubcaps, fora da loja com a flag "wheels_t407" do editor de rivais,
    raridade comum, SEM preço, SEM destaque/Fama, sem prêmio nem fábrica; peso e durabilidade = PROPOSTA abaixo);
  - as entradas destas 6 rodas no catalog.json (acrescenta no fim ou troca as mesmas ids; o resto do arquivo fica igual,
    byte a byte: o catálogo é escrito com json.dump(indent=2), igual aos outros geradores);
  - os textos (nome + descrição, pt-BR e en, sem exclamação) logo depois de "part.hub_deco_renji.desc" (troca as linhas
    se já existirem; não mexe em mais nada do arquivo).

Uso (raiz do projeto):  python -I tools/gen_t407_data.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTS_DIR = os.path.join(ROOT, "game", "data", "parts")
I18N = os.path.join(ROOT, "game", "data", "i18n")
CATALOG = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "catalog.json")
DIR_RES = "res://assets/vehicles/dekotora/accessories/meshy/wheels_t407"
DIR_FS = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "accessories", "meshy", "wheels_t407")
FLAG = "wheels_t407"
ANCHOR = '"part.hub_deco_renji.desc"'
LOD_M = 12.0          # metros: até aqui a roda cheia (LOD0); dali até 60 m o LOD1 (aba + disco com a textura)
OUTER_WHEELS = 6      # pior caso de rodas de fora visíveis num caminhão (catálogo "triangles" = por roda x 6)
LICENSE = "Meshy AI, plano pago (autorizado pelo Marco; T-407 lote 1, 2026-11-14); guardar o comprovante do plano"

# id -> (peso kg, durabilidade) PROPOSTA (perto das calotas da loja: hub_chrome 40/60, jac_steel_rims 50/80)
STATS = {"wheel_chrome_spokes": (45, 60), "wheel_deep_dish": (55, 65), "wheel_star": (45, 60),
         "wheel_turbine": (50, 55), "wheel_neon": (45, 50), "wheel_rusty_work": (60, 80)}

TEXTS = {
    "wheel_chrome_spokes": ("Oito raios largos de cromo espelhado em volta de um cubo cromado com as porcas à mostra.",
                            "Eight wide mirror chrome spokes around a chrome hub with the lug nuts showing."),
    "wheel_deep_dish": ("Aba larga cromada com rebites e quatorze raios pretos recuados no fundo do prato.",
                        "Wide chrome lip with rivets and fourteen black spokes set deep in the dish."),
    "wheel_star": ("Estrela dourada de cinco pontas no miolo, cubo cromado e aba de cromo.",
                   "Golden five pointed star in the center, chrome hub and a chrome lip."),
    "wheel_turbine": ("Vinte pás curvas de cromo girando em volta do cubo, como uma turbina.",
                      "Twenty curved chrome blades swirling around the hub, like a turbine."),
    "wheel_neon": ("Roda preta de raios finos com um anel de neon na aba, que acende à noite.",
                   "Black wheel with thin spokes and a neon ring on the lip that lights up at night."),
    "wheel_rusty_work": ("Roda de aço de trabalho, pintura vermelha gasta e muita ferrugem: história de estrada.",
                         "Steel work wheel with worn red paint and heavy rust: a road story."),
}


def table() -> list:
    ns: dict = {}
    path = os.path.join(ROOT, "blender", "scripts", "lib", "t407_wheels_table.py")
    with open(path, encoding="utf-8") as fh:
        exec(compile(fh.read(), path, "exec"), ns)
    return ns["WHEELS"]


def tres(w: dict) -> str:
    kg, dur = STATS[w["id"]]
    return "\n".join([
        '[gd_resource type="Resource" script_class="PartDef" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]', "",
        "[resource]", 'script = ExtResource("1_pd")',
        'id = &"%s"' % w["id"], 'display_key = "part.%s"' % w["id"], 'slot = &"hubcaps"',
        'zones = PackedStringArray("wheels")', "weight_kg = %.1f" % kg, "durability = %.1f" % dur,
        'accessory_id = "%s"' % w["id"], 'rarity = &"comum"', "shop_hidden = true", 'unlock_flag = &"%s"' % FLAG, ""])


def entry(w: dict, j: dict) -> dict:
    lo, hi = j["aabb_min"], j["aabb_max"]
    return {
        "id": w["id"], "name": w["name_pt"], "category": "sides",
        "model": "%s/%s.glb" % (DIR_RES, w["id"]),
        "model_lod": "%s/lod/%s_lod1.glb" % (DIR_RES, w["id"]), "lod_m": LOD_M,
        "dimensions_m": {"x": round(hi[0] - lo[0], 3), "y": round(hi[1] - lo[1], 3), "z": round(hi[2] - lo[2], 3)},
        "bounds_godot": [[round(v, 3) for v in lo], [round(v, 3) for v in hi]],
        "triangles": int(j["tris"]) * OUTER_WHEELS, "triangles_lod": int(j["lod1_tris"]) * OUTER_WHEELS,
        "triangles_one": int(j["tris"]), "triangles_lod_one": int(j["lod1_tris"]),
        "compatibility": ["todos (encaixe por caminhão: truck/sockets/*.json)"],
        "materials_used": sorted(set(j["materials"]) | set(j["lod1_materials"])), "materials_available": {},
        "customizable": None, "preview": "res://assets/vehicles/dekotora/previews/t407_%s_day.png" % w["id"],
        "license": LICENSE, "fit_warnings": [], "tier": "oficina",
        "captures": "pedido do Marco (T-407, lote 1 da parte 4 do 23F, 2026-11-14): rodas novas geradas na Meshy",
        "meshy": {"task": w["task"], "preview_task": w["preview_task"], "source": w["src"]},
        "has_sign": False, "sign_cell": -1, "pods": 0, "stack": None, "rare": True, "t407": "wheels",
        "mount_point": "MOUNT_WHEEL_FRONT_FACE_R", "mount_point_left": "MOUNT_WHEEL_FRONT_FACE_L",
        "mirror_for_left": True, "socket": "hubcaps", "fit": "wheel", "nominal_w": 1.0, "wheel_r": 0.52,
        "broken_tilt": [0.0, 0.0],
    }


def write_catalog(entries: list) -> None:
    with open(CATALOG, encoding="utf-8", newline="") as fh:
        text = fh.read()
    data = json.loads(text)
    if json.dumps(data, ensure_ascii=False, indent=2) != text:
        raise SystemExit("ERRO: o catalog.json não está no formato json.dump(indent=2); não regravo (evita mexer no resto)")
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
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(data, ensure_ascii=False, indent=2))
    print("catalogo:", len(out), "acessorios;", len(entries), "da T-407")


def write_i18n(wheels: list) -> None:
    for lang, k in (("pt-BR", 0), ("en", 1)):
        path = os.path.join(I18N, lang + ".json")
        with open(path, encoding="utf-8", newline="") as fh:
            lines = fh.read().split("\n")
        cr = chr(13) if lines and lines[0].endswith(chr(13)) else ""     # mesmo fim de linha do arquivo (CRLF no Windows)
        mine = set()
        new = []
        for w in wheels:
            name = w["name_pt"] if k == 0 else w["name_en"]
            desc = TEXTS[w["id"]][k]
            assert "!" not in name + desc
            new.append(' "part.%s": %s,%s' % (w["id"], json.dumps(name, ensure_ascii=False), cr))
            new.append(' "part.%s.desc": %s,%s' % (w["id"], json.dumps(desc, ensure_ascii=False), cr))
            mine |= {'"part.%s"' % w["id"], '"part.%s.desc"' % w["id"]}
        lines = [ln for ln in lines if ln.strip().split(":")[0] not in mine]
        at = next(i for i, ln in enumerate(lines) if ln.strip().startswith(ANCHOR))
        if not lines[at].rstrip().endswith(","):
            raise SystemExit("ERRO: âncora é a última linha do %s" % lang)
        lines[at + 1:at + 1] = new
        text = "\n".join(lines)
        json.loads(text)                               # continua JSON válido
        with open(path, "w", encoding="utf-8", newline="") as fh:
            fh.write(text)
        print("textos", lang, len(new))


def main() -> None:
    wheels = table()
    entries = []
    for w in wheels:
        with open(os.path.join(DIR_FS, w["id"] + ".json"), encoding="utf-8") as fh:
            j = json.load(fh)
        entries.append(entry(w, j))
        with open(os.path.join(PARTS_DIR, w["id"] + ".tres"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(tres(w))
    write_catalog(entries)
    write_i18n(wheels)


main()
