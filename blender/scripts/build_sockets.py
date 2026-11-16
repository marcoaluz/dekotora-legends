"""Encaixes e zonas protegidas de TODOS os caminhões (T-211): mede cada .glb do jogo e grava
`game/assets/vehicles/dekotora/truck/sockets/<modelo>.json` (coordenadas do Godot).

Uso (na raiz do projeto):
  blender -b --factory-startup -P blender/scripts/build_sockets.py -- [--only base_chata,canter] [--preview PASTA_ABS]

- Caixa-limite de cada encaixe (deque, viseira, retrovisor, para-choques, grade, escapamentos, escada, foguete,
  contorno do baú, saias) e zonas protegidas (para-brisa, faróis, lanternas, setas, placas, portas, rodas).
- Confere as regras de projeto (encaixes não se cruzam; nenhum encaixe entra em zona protegida) e para com ERRO se
  falhar. O teste do jogo (`game/tests/test_part_fit.gd`) confere as PEÇAS dentro dessas caixas.
- `--preview`: desenha cada caminhão com as caixas (azul = encaixe, vermelho = zona protegida) para conferência.
Determinístico (só lê os vértices dos .glb).
"""
import argparse
import glob
import json
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import paint_measure as PM, socket_rules as R, t234_measure as T234, t272b_measure as T4B, t272e6_measure as T6, truck_measure as TM  # noqa: E402
from lib import t283_measure as T283  # noqa: E402
from lib import t339_cargo_sign as T339  # noqa: E402
from lib import t428_measure as T428  # noqa: E402
from lib import t429_steps as T429  # noqa: E402

TRUCK_DIR = "game/assets/vehicles/dekotora/truck"
OUT_DIR = TRUCK_DIR + "/sockets"
OUT = [OUT_DIR]                                         # T-272 e6: --out PASTA grava em outro lugar (conferir antes)
# Iguais ao TruckNode do jogo (LENGTH_DELTA e extra_mounts): onde ficam os escapamentos altos.
LENGTH_DELTA = {"base": 0.0, "leve": -2.8, "longo": 1.6, "carreta": 5.5, "canter": -4.6, "graneleira": 0.0}
# Carrocerias abertas (sem baú fechado; T-218: lona, tanque e caçamba).
OPEN_BODIES = ("graneleira", "tarp", "tanker", "dump")
# T-240: combinações montadas pelo jogo a partir de truck/kit/ (TruckKit): homenagens x todas as cabines e as cabines
# HAYATE nos baús antigos. O nome é o "virtual" do jogo (dekotora_truck_<bau>_<cabine>); o arquivo não existe.
KIT_DIR = TRUCK_DIR + "/kit"
CABS = ("chata", "jac", "curta", "americana", "flat_wide", "flat_quad")
KIT_COMBOS = [(b, c) for b in ("alubox", "tarp", "pinkbox", "tanker", "dump") for c in CABS] +     [(b, c) for b in ("base", "leve", "longo", "graneleira") for c in ("flat_wide", "flat_quad")]


def kit_meta(name: str) -> dict:
    p = os.path.join(KIT_DIR, name + ".json")
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}


def kit_ext(body: str, cab: str) -> float:
    """T-251: quanto a carga estica para encostar na cabine (igual a TruckKit.stretch)."""
    b, c = kit_meta("body_" + body), kit_meta("cab_" + cab)
    if not b or not c or not b.get("stretch", True):
        return 0.0
    e = c["back"] - b["gap"] - b["front"]
    return e if e > 0.01 else 0.0


CAB_REF_BACK = 8.425                                   # igual a TruckKit.CAB_REF_BACK


def kit_shift(body: str, cab: str) -> float:
    """T-251: o que fica na frente da carga (escapamentos) acompanha as costas da cabine (TruckKit.front_shift)."""
    b, c = kit_meta("body_" + body), kit_meta("cab_" + cab)
    if not b or not c or not b.get("stretch", True):
        return 0.0
    return c["back"] - CAB_REF_BACK


def kit_files(body: str, cab: str) -> list:
    """Carroceria (esticada até a cabine, T-251) e cabine (anda com o comprimento do baú: leve/longo), como no jogo."""
    ext = kit_ext(body, cab)
    b = kit_meta("body_" + body)
    sh = kit_shift(body, cab)
    st = (b["y0"], b["front"], ext, sh) if ext > 0.0 or abs(sh) > 0.001 else None
    return [(os.path.join(KIT_DIR, f"body_{body}.glb"), 0.0, st),
            (os.path.join(KIT_DIR, f"cab_{cab}.glb"), LENGTH_DELTA.get(body, 0.0))]


def source_of(path: str):
    """Caminho do .glb, ou [carroceria, cabine] do kit quando o nome é de uma combinação montada (T-240)."""
    if os.path.exists(path):
        return path
    body, cab = parse_name(os.path.splitext(os.path.basename(path))[0])
    return kit_files(body, cab)


def parse_name(stem: str):
    """dekotora_truck_<bau>_<cabine> | dekotora_truck_canter | dekotora_truck_carreta -> (bau, cabine)."""
    rest = stem.replace("dekotora_truck_", "")
    if rest in ("canter", "carreta"):
        return rest, ("canter" if rest == "canter" else "carreta")
    body, cab = rest.split("_", 1)
    return body, cab


def stacks(body: str, cab: str) -> list:
    d = LENGTH_DELTA.get(body, 0.0)
    p = (1.3, 8.3 + d, 0.9)
    if body == "canter":
        p = (1.25, 5.09, 0.75)
    elif (body, cab) in KIT_COMBOS:
        p = (p[0], p[1] + kit_shift(body, cab), p[2])            # T-240/T-251: acompanham as costas da cabine
    elif cab == "curta":
        p = (1.4, 9.47 + d, 0.9)
    elif cab == "jac":
        p = (1.3, 9.15 + d, 0.9)
    g = [p[0], p[2], -p[1]]
    return [g, [-g[0], g[1], g[2]]]


def build_one(path: str) -> dict:
    stem = os.path.splitext(os.path.basename(path))[0]
    body, cab = parse_name(stem)
    data = TM.import_truck(source_of(path))
    m = TM.measure(data, body)
    m["open_body"] = body in OPEN_BODIES
    if m.get("box"):
        m["rear"] = T6.rear_mount(m)                            # T-272 e6: para-choque traseiro ligado ao chassi, placa
    m["surf"] = TM.surfaces(m)                                  # T-214: teto e testa medidos por raios
    m["edges"] = TM.box_edges(data, m)                          # T-231: traseira, foguete e contorno do baú
    m["front"] = TM.front_side(data, m)                         # T-233: frente, retrovisor e saias
    st = stacks(body, cab)
    # T-263: escada na lateral da cabine, logo atrás da porta (antes dos escapamentos e do baú); serve em todas as cargas
    z_lim = min(min(p[2] for p in st) - 0.15 - 0.02, m["box"]["front_z"] - 0.02 if m.get("box") else 99.0)
    trees = TM._pillar_trees([])
    for side, sx in (("r", 1), ("l", -1)):
        m["ladder_" + side] = TM.ladder_side(m, trees, sx, z_lim)
    if cab in TM.CARGO_LADDER_CABS and m.get("box"):
        # T-267 (Marco, opção b): americana e Canter (porta até o fim da cabine) levam a escada na quina da frente da
        # carga, por fora do contorno de LED e atrás dos escapamentos (caixa deles + 2 cm)
        edge_min = max(min(p[2] + 0.15, m["box"]["front_z"] - 0.01) for p in st) + 0.021
        ct = TM._cargo_trees()
        for side, sx in (("r", 1), ("l", -1)):
            strips = [] if body in OPEN_BODIES else m["edges"].get("led_strips", {}).get("box_light_" + side, [])   # T-272 4b
            m["ladder_" + side] = TM.ladder_cargo(m, ct, sx, strips, edge_min)
    m["fenders"] = T4B.fenders(data, TM._bvh())               # T-272 4b: para-lamas por eixo (raios)
    zones = R.protected_zones(m, cab, st)
    m["paint"] = PM.paint_faces(data, m, m["edges"], zones["rear_doors"]["box"]) if "rear_doors" in zones else {}   # T-232
    m["open_faces"] = T283.faces(data, m, body)                 # T-283 (T-272 e8): cacamba, graneleira e lona verde
    sk = R.sockets(m, st)
    sk.update(T283.sockets(m, body, R.strip_box))
    T283.clear_ladders(sk, R.strip_box)
    R.clear_mirror(sk, zones)                                   # T-233: haste por fora da viseira/lanterna da quina
    R.lot5(sk, zones, m, T234.measure(m))                       # T-234: grade, buzina e interior (raios)
    R.clear_mirror(sk, zones)                                   # T-263: de novo (a buzina entrou depois)
    R.t272(sk, zones, m, data)                                  # T-272 e4a: grade HAYATE, frisos, extensão, faróis aux.
    T339.add(sk)                                                # T-339: placas em pé no teto da carga (frente e trás)
    st429 = T429.add(sk, zones, m)                              # T-429: degraus embaixo da porta (depois de todos)
    print(f"[sockets] {stem:34s} T-429 degraus " + (f"{st429['mode']} topo {st429['yt']:.3f} desce {st429['drop']:.2f}"
          f" costas {st429['x_b']:.3f} sai {st429['out']:.2f} z {st429['za']:.2f}..{st429['zb']:.2f}" if st429 else "SEM LUGAR"))
    n428 = T428.stack_hide(sk) if body == "dump" else 0         # T-428: protetor perfurado sai com escapamento alto
    if n428:
        print(f"[sockets] {stem:34s} T-428 protetor do escapamento: {n428} pecas somem com escapamento alto")
    probs = R.check(sk, zones)
    probs += [f"{k}: {v['problem']}" for k, v in sk.items() if "problem" in v]
    out = {
        "model": stem, "body": body, "cab": cab, "version": 1,
        "units": "metros; Godot: x direita, y cima, frente = -z, traseira do bau em z = 0",
        "scale_limits": [R.SCALE_MIN, R.SCALE_MAX],
        "measure": {k: v for k, v in m.items() if k not in ("mounts", "surf", "edges", "paint", "front", "ladder_r", "ladder_l", "fenders", "rear", "open_faces")},
        "sockets": sk, "protected": zones, "design_problems": probs,
        "surfaces": stem + ".surf.json",
    }
    os.makedirs(OUT[0], exist_ok=True)
    with open(os.path.join(OUT[0], stem + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    # grades de apoio (T-214) num arquivo a parte, compacto (milhares de numeros)
    with open(os.path.join(OUT[0], stem + ".surf.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(m["surf"], f, ensure_ascii=False, separators=(",", ":"))
    c = m["cab"]
    an, vi = sk["andon"], sk["visor"]
    print(f"[sockets] {stem:34s} deque y {an['anchor'][1]:.3f} z {an['anchor'][2]:.3f} larg util {an['width']:.2f}"
          f" | viseira y {vi['anchor'][1]:.3f} z {vi['anchor'][2]:.3f} incl {vi.get('lean', 0):.3f}")
    print(f"[sockets] {stem:34s} cabine larg {2 * c['half_w']:.2f} teto y {c['roof_y']:.2f} z {c['roof_front_z']:.2f}..{c['roof_back_z']:.2f}"
          f" para-brisa topo {c['windshield'][1][1]:.2f} viseira z {c['visor_back_z']:.2f} | {len(sk)} encaixes, {len(zones)} zonas,"
          f" {len(probs)} problemas")
    rb = sk.get("rear_bumper", {})
    txt = f"para-choque tras larg {rb.get('width', 0):.2f} topo {rb.get('anchor', [0, 0])[1]:.3f} z {rb.get('anchor', [0, 0, 0])[2]:.3f}"
    rq = rb.get("rear", {})
    print(f"[sockets] {stem:34s} T-272e6 fundo {rq.get('sill_y')} longarinas {rq.get('rails')} fim {rq.get('rail_end_z')}"
          f" | fabrica some {len(rq.get('hide_parts', []))} pecas, solto {m.get('rear', {}).get('stock_loose')}"
          f" suportes {[(b['kind'], b['b']) for b in rq.get('stock_braces', [])]} | placa {rq.get('plate')} | peca {m.get('rear', {}).get('part')}")
    for k in ("rocket_r", "rocket_l"):
        if k in sk:
            txt += f" | {k} faixa {sk[k]['band']:.2f} compr {sk[k]['length']:.2f}"
    for k in ("box_light_r", "box_light_l", "box_light_top"):
        if k in sk:
            tot = sum(sum((g["b"][i] - g["a"][i]) ** 2 for i in range(3)) ** 0.5 for g in sk[k]["strips"])
            txt += f" | {k} {len(sk[k]['strips'])} trechos {tot:.1f} m"
    print(f"[sockets] {stem:34s} {txt}")
    fb, mr, sr = sk.get("front_bumper", {}), sk.get("mirror_stay_r", {}), sk.get("side_skirts_r", {})
    print(f"[sockets] {stem:34s} T-233 para-choque altura {fb.get('height', 0):.2f} costas z {fb.get('anchor', [0, 0, 0])[2]:.2f}"
          f" | retrovisor lado x {mr.get('anchor', [0])[0]:.2f} vidro {mr.get('window_h', 0):.2f} m espelho de fabrica {'sim' if mr.get('hide') else 'nao'}"
          f" | saia dir {[r for r in sr.get('runs', [])]} | escada {sk.get('ladder_r', {}).get('anchor')}")
    wf = m["front"]
    sr2 = wf.get("skirt_r") or {}
    print(f"[sockets] {stem:34s} T-265 saia dir x {sr2.get('x_in')}..{sr2.get('x_out')} y {sr2.get('y')} arcos {sr2.get('arcs')}"
          f" | bloqueado {sr2.get('blocked')} | caixas {len(sr.get('boxes', []))}")
    print(f"[sockets] {stem:34s} T-264 aba dir {wf['wrap_r']} | esq {wf['wrap_l']} | encaixe {fb.get('wrap')}")
    for k in ("mural_r", "mural_l", "rear_paint", "roof_paint", "gate_r", "gate_l", "gate_rear"):
        r = sk.get(k, {}).get("rect")
        if r:
            print(f"[sockets] {stem:34s} {k} {r['w']:.2f} x {r['h']:.2f} m centro {r['c']}")
    g, hn, it = sk.get("grille", {}), sk.get("horn_r", {}), sk.get("interior", {}).get("rect", {})
    print(f"[sockets] {stem:34s} T-234 grade {g.get('width', 0):.2f} x {g.get('height', 0):.2f} frente z {g.get('face_z', 0):.3f}"
          f" | buzina {('y %.2f z %.2f' % (hn['anchor'][1], hn['anchor'][2])) if hn.get('anchor') else 'nao cabe'}"
          f" | interior {('%.2f x %.2f' % (it['w'], it['h'])) if it else 'sem vidro'}")
    ft = sk.get("front_trim", {}).get("lines", [])
    print(f"[sockets] {stem:34s} T-272e4a frisos {[(l['y'], l['len']) for l in ft]} | grade {g.get('family', '-')}"
          f" {g.get('box')} | frente do para-choque {sk.get('front_lip', {}).get('face', {}).get('y')}")
    fl = [(a["zc"], a["r_in"], sum(1 for q in a["room"] if q is None or q >= a["r_in"] + 0.03)) for a in sk.get("fenders_r", {}).get("axles", [])]
    print(f"[sockets] {stem:34s} T-272e4b para-lamas dir (z, r_in, raios livres) {fl} | escada {sk.get('ladder_r', {}).get('width')}"
          f" topo {sk.get('ladder_r', {}).get('height')} | contorno {[len(sk.get(k, {}).get('strips', [])) for k in ('box_light_r', 'box_light_l', 'box_light_top')]}")
    for p in probs:
        print("   PROBLEMA:", p)
    return out


def _box_obj(name, b, mat):
    (x0, y0, z0), (x1, y1, z1) = b
    bpy.ops.mesh.primitive_cube_add(size=1.0)
    o = bpy.context.active_object
    o.name = name
    o.scale = ((x1 - x0), (z1 - z0), (y1 - y0))                     # Godot -> Blender: (x, -z, y)
    o.location = ((x0 + x1) / 2, -(z0 + z1) / 2, (y0 + y1) / 2)
    o.data.materials.append(mat)
    return o


def _mat(name, rgba):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = rgba
    em.inputs["Strength"].default_value = 1.0
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    mix.inputs[0].default_value = rgba[3]
    nt.links.new(tr.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs[0])
    if hasattr(m, "surface_render_method"):
        m.surface_render_method = "BLENDED"
    return m


def preview(path: str, data: dict, out_dir: str) -> list:
    """Caminhão + caixas: frente 3/4 e lado. Azul = encaixe; vermelho = zona protegida."""
    from lib import preview as P
    TM.import_truck(source_of(path))
    blue, red = _mat("sock", (0.1, 0.5, 1.0, 0.35)), _mat("zone", (1.0, 0.1, 0.1, 0.30))
    objs = [o for o in bpy.data.objects if o.type == "MESH"]
    for k, v in data["sockets"].items():
        for i, b in enumerate(R.boxes_of(v)):
            if v.get("fit") != "face":
                objs.append(_box_obj(f"S_{k}_{i}", b, blue))
    for k, v in data["protected"].items():
        objs.append(_box_obj("Z_" + k, v["box"], red))
    c = data["measure"]["cab"]
    cz = -(c["front_z"] + 1.6)
    views = {"frente34": (28, 14, 9.0, (0.0, cz, 2.0)), "lado": (90, 4, 9.5, (0.0, cz + 1.0, 1.7)),
             "topo": (8, 55, 8.0, (0.0, cz + 0.6, 2.6))}
    prefix = os.path.join(out_dir, data["model"])
    P.render_views(prefix, objs, size=(800, 520), views=views)
    return [f"{prefix}_{v}.png" for v in views]


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="", help="lista de modelos sem o prefixo, ex.: base_chata,canter")
    ap.add_argument("--preview", default="", help="pasta ABSOLUTA para as imagens de conferência")
    ap.add_argument("--out", default="", help="pasta ABSOLUTA para gravar os JSON (padrão: o jogo)")
    ap.add_argument("--steps-only", action="store_true", help="T-429: só os degraus nos JSON que já existem")
    args = ap.parse_args(argv)
    if args.out:
        OUT[0] = args.out
    files = sorted(glob.glob(os.path.join(TRUCK_DIR, "dekotora_truck_*.glb")) +
                   [os.path.join(TRUCK_DIR, f"dekotora_truck_{b}_{c}.glb") for b, c in KIT_COMBOS])
    if args.only:
        want = {"dekotora_truck_" + s for s in args.only.split(",")}
        files = [f for f in files if os.path.splitext(os.path.basename(f))[0] in want]
    bad = 0
    sheets = []
    if args.steps_only:                                         # T-429: os outros encaixes ficam como estão
        for f in files:
            stem = os.path.splitext(os.path.basename(f))[0]
            os.makedirs(OUT[0], exist_ok=True)
            b = T429.update_json(os.path.join(OUT_DIR, stem + ".json"), source_of(f), os.path.join(OUT[0], stem + ".json"))
            print(f"[sockets] {stem:34s} T-429 degraus " + (f"{b['mode']} topo {b['yt']:.3f} desce {b['drop']:.2f} costas"
                  f" {b['x_b']:.3f} sai {b['out']:.2f} z {b['za']:.2f}..{b['zb']:.2f}" if b else "SEM LUGAR"))
        print(f"OK build_sockets --steps-only: {len(files)} caminhoes")
        return
    for f in files:
        d = build_one(f)
        if d["design_problems"] and d["body"] != "carreta":     # a carreta está guardada (não jogável): só avisa
            bad += 1
        if args.preview:
            os.makedirs(args.preview, exist_ok=True)
            sheets += preview(f, d, args.preview)
    if args.preview and sheets:
        from lib import preview as P
        P.contact_sheet(sheets, os.path.join(args.preview, "sockets_sheet.png"), cols=3)
    if bad:
        raise SystemExit(f"ERRO: {bad} caminhao(oes) com problemas de projeto nos encaixes")
    print(f"OK build_sockets: {len(files)} caminhoes")


main()
