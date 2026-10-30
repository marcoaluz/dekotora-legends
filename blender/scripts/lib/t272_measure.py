"""T-272 etapa 4a: medidas da FRENTE por raios na malha real (coordenadas do Godot), para as peças novas:

- `bumper_face`: frente do para-choque de FÁBRICA (sem peça comprada) numa grade x × y de raios vindos da frente:
  z da lataria em cada ponto (null = vão) e se o ponto é luz (farol, lanterna, lente). A extensão do para-choque
  (fit "lip") e os faróis auxiliares (fit "aux") usam a mesma grade; com um para-choque da oficina instalado o JOGO mede
  a peça montada do mesmo jeito (`game/scripts/truck/bumper_face.gd`).
- `trim_lines`: linhas dos frisos frontais (fit "trim"): fileiras de raios entre o para-choque e o para-brisa; uma
  linha vale onde o raio bate em CHAPA (pintura), longe de farol/lanterna/seta e reta (sem degrau); as luzinhas da
  "sobrancelha" de fábrica (que o jogo tira, StockClean) não contam.
- `grille_panel`: grade de FÁBRICA das cabines planas HAYATE (material `vent_slots`, grade larga): a grade nova da
  família HAYATE cobre o painel inteiro, acima dos faróis (antes a caixa ficava entre os faróis, estreita e alta, e a
  grade não combinava: imagem 5 do docx do Marco).
Determinístico (grades fixas de raios).
"""
from __future__ import annotations

import bpy
import numpy as np
from mathutils import Vector

LIGHT_MATS = ("truck_lamp_", "truck_glass_lens")
PAINT_MATS = ("truck_paint_",)
BROW_MATS = ("truck_lamp_yellow", "truck_lamp_amber")   # luzinhas de 7,5 cm da sobrancelha (o jogo tira: StockClean)
BROW_MAX = 0.12                     # m: peça de luz com o maior lado até isto = luzinha de enfeite

FACE_DX, FACE_DY = 0.04, 0.02      # m: passo da grade da frente do para-choque
FACE_FLOOR = 0.10                  # m: a grade começa aqui
FACE_DEPTH = 0.30                  # m: só conta o que fica até isto atrás do nariz (o para-choque, não a cabine)
TRIM_DX, TRIM_DY = 0.02, 0.02      # m: passo das fileiras dos frisos
TRIM_RUN = 0.20                    # m: trecho de friso mais curto que isto não conta
TRIM_STEP = 0.015                  # m: degrau maior que isto entre vizinhos corta o friso
TRIM_GAP = 0.09                    # m: distância mínima entre duas linhas de friso
TRIM_LAMP = 0.03                   # m: folga do friso até farol/lanterna/seta
TRIM_DEPTH = 0.35                  # m: lataria mais de isto atrás da frente da cabine não leva friso
TRIM_MAX = 3                       # linhas guardadas
TRIM_LINE_H = 0.05                 # m: altura reservada a cada linha (o friso mais largo tem 4,5 cm)


def _trees():
    """BVHs separadas: luzes (sem as luzinhas da sobrancelha), chapa pintada e o resto (sem rodas)."""
    import bmesh
    from mathutils.bvhtree import BVHTree
    bms = {"light": bmesh.new(), "paint": bmesh.new(), "other": bmesh.new()}
    for o in sorted(bpy.data.objects, key=lambda o: o.name):
        if o.type != "MESH" or o.name.startswith("wheel_"):
            continue
        base = o.name.split(".")[0]
        kind = "light" if base.startswith(LIGHT_MATS) else ("paint" if base.startswith(PAINT_MATS) else "other")
        me = o.to_mesh()
        me.transform(o.matrix_world)
        tmp = bmesh.new()
        tmp.from_mesh(me)
        o.to_mesh_clear()
        if base.startswith(BROW_MATS):
            _drop_small_islands(tmp)
        me2 = bpy.data.meshes.new("_t272_tmp")
        tmp.to_mesh(me2)
        tmp.free()
        bms[kind].from_mesh(me2)
        bpy.data.meshes.remove(me2)
    out = {}
    for k, bm in bms.items():
        out[k] = BVHTree.FromBMesh(bm)
        bm.free()
    return out


def _drop_small_islands(bm):
    """Tira as peças soltas pequenas (luzinhas da sobrancelha), como o StockClean faz no jogo."""
    seen = set()
    dead = []
    for f in bm.faces:
        if f.index in seen:
            continue
        isl, stack = [], [f]
        seen.add(f.index)
        while stack:
            g = stack.pop()
            isl.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        co = np.array([v.co[:] for g in isl for v in g.verts])
        if float((co.max(0) - co.min(0)).max()) <= BROW_MAX:
            dead += isl
    if dead:
        import bmesh
        bmesh.ops.delete(bm, geom=dead, context="FACES")


def _hit(trees, x, y, zf):
    """Primeiro ponto vindo da frente em (x, y): (z Godot, tipo) ou (None, None)."""
    best = (None, None)
    for k, t in trees.items():
        h = t.ray_cast(Vector((x, -zf, y)), Vector((0, -1, 0)))
        if h[0] is not None:
            z = -h[0].y
            if best[0] is None or z < best[0]:
                best = (z, k)
    return best


def bumper_face(trees, m: dict, nose: dict) -> dict:
    """Grade da frente do para-choque de fábrica: x de -(meia largura do nariz) a +, y de FACE_FLOOR até o topo do
    encaixe do para-choque (3 cm abaixo do farol mais baixo). z = null onde o raio não bate ou bate mais de FACE_DEPTH
    atrás do nariz; `lit` = 1 onde o primeiro ponto é luz. Mesmo formato do jogo (BumperFace)."""
    hw = nose["half_w"]
    top = nose["top_y"]
    nx = int(round(2 * hw / FACE_DX))
    ny = max(2, int(round((top - FACE_FLOOR) / FACE_DY)))
    xs = np.linspace(-hw, hw, nx + 1)
    ys = np.linspace(FACE_FLOOR, top, ny + 1)
    zf = nose["z"] - 3.0
    z, lit = [], []
    for y in ys:
        for x in xs:
            hz, kind = _hit(trees, float(x), float(y), zf)
            ok = hz is not None and hz <= nose["z"] + FACE_DEPTH
            z.append(round(hz, 4) if ok else None)
            lit.append(1 if ok and kind == "light" else 0)
    return {"x": [round(float(-hw), 4), round(float(hw), 4)], "y": [round(FACE_FLOOR, 4), round(float(top), 4)],
            "nx": nx, "ny": ny, "z": z, "lit": lit}


def trim_lines(trees, m: dict, zones: dict, y_lo: float, keep_out: list) -> list:
    """Linhas dos frisos frontais: fileiras (passo TRIM_DY) de y_lo até 4 cm abaixo do para-brisa; em cada fileira, os
    trechos (passo TRIM_DX) onde o raio bate na CHAPA pintada até TRIM_DEPTH atrás da frente da cabine, fora das luzes
    (zonas de farol/lanterna/seta + TRIM_LAMP) e das caixas `keep_out` (retrovisor), sem degrau maior que TRIM_STEP.
    Escolhe até TRIM_MAX fileiras pela maior soma de trechos, afastadas TRIM_GAP. Cada linha: {y, runs: [{x: [x0, x1],
    z: [z de cada ponto]}]} (z da chapa; o friso fica na frente dela)."""
    c = m["cab"]
    hw = c["half_w"] + 0.02
    y_hi = c["windshield"][0][1] - 0.04
    zf = c["front_z"] - 3.0
    lamps = [v["box"] for k, v in zones.items() if k.startswith(("headlight", "blinker_front"))]
    n = int(round(2 * hw / TRIM_DX))
    xs = np.linspace(-hw, hw, n + 1)                 # simétrico: o ponto i e o n - i são espelhos
    rows = []
    y = y_lo + TRIM_LINE_H / 2
    while y <= y_hi - TRIM_LINE_H / 2 + 1e-6:
        vals = []
        for x in xs:
            blocked = any(b[0][0] - TRIM_LAMP < x < b[1][0] + TRIM_LAMP and b[0][1] - TRIM_LAMP - TRIM_LINE_H / 2 < y < b[1][1] + TRIM_LAMP + TRIM_LINE_H / 2
                          for b in lamps + keep_out)
            hz, kind = (None, None) if blocked else _hit(trees, float(x), float(y), zf)
            ok = hz is not None and kind == "paint" and hz <= c["front_z"] + TRIM_DEPTH
            if ok:                                    # a linha inteira (altura do friso) na mesma chapa
                for dy in (-TRIM_LINE_H / 2, TRIM_LINE_H / 2):
                    hz2, k2 = _hit(trees, float(x), float(y + dy), zf)
                    if hz2 is None or k2 != "paint" or abs(hz2 - hz) > 0.03:
                        ok = False
                        break
            vals.append(hz if ok else None)
        # simétrico: só onde há chapa dos dois lados (o friso é igual na esquerda e na direita)
        vals = [v if v is not None and vals[n - i] is not None else None for i, v in enumerate(vals)]
        runs, cur = [], []
        for i, v in enumerate(vals):
            if v is not None and cur and abs(v - vals[i - 1]) > TRIM_STEP:
                runs.append(cur)
                cur = []
            if v is not None:
                cur.append(i)
            elif cur:
                runs.append(cur)
                cur = []
        if cur:
            runs.append(cur)
        # folga de TRIM_LAMP nas pontas (luz ou degrau ao lado)
        cut = int(round(TRIM_LAMP / TRIM_DX))
        runs = [r[cut:len(r) - cut] for r in runs if len(r) > 2 * cut]
        keep = [r for r in runs if (len(r) - 1) * TRIM_DX >= TRIM_RUN]
        score = sum((len(r) - 1) * TRIM_DX for r in keep)
        if keep:
            rows.append((score, round(float(y), 3), [{"x": [round(float(xs[r[0]]), 3), round(float(xs[r[-1]]), 3)],
                                                       "z": [round(float(vals[i]), 4) for i in r]} for r in keep]))
        y += TRIM_DY
    rows.sort(key=lambda r: (-round(r[0], 2), r[1]))
    out = []
    for score, yy, runs in rows:
        if all(abs(yy - o["y"]) >= TRIM_GAP for o in out):
            out.append({"y": yy, "len": round(score, 3), "runs": runs})
        if len(out) >= TRIM_MAX:
            break
    out.sort(key=lambda o: -o["y"])                  # de cima para baixo
    return out


def grille_panel(trees, data: dict, m: dict) -> list | None:
    """Painel da grade de fábrica das cabines HAYATE (`truck_vent_slots`), só a parte ACIMA dos faróis e entre as
    lanternas das quinas (luzes achadas por raios, sem as luzinhas da sobrancelha que o jogo tira): caixa
    [[x0, y0], [x1, y1]] (Godot) ou None (outras cabines)."""
    v = data["objs"].get("truck_vent_slots")
    if v is None or not len(v):
        return None
    c = m["cab"]
    v = v[v[:, 2] <= c["front_z"] + 0.6]
    if not len(v):
        return None
    x1 = float(np.abs(v[:, 0]).max())
    y0, y1 = float(v[:, 1].min()), float(v[:, 1].max())
    zf = c["front_z"] - 3.0
    lit = []
    for y in np.arange(y0, y1 + 1e-6, 0.02):
        for x in np.arange(0.0, x1 + 1e-6, 0.02):
            if _hit(trees, float(x), float(y), zf)[1] == "light":
                lit.append((float(x), float(y)))
    low = [p for p in lit if p[1] < y0 + 0.4 * (y1 - y0)]      # faróis embaixo do painel (plana de 4 faróis)
    if low:
        y0 = max(p[1] for p in low) + 0.04
    for x, y in lit:                                  # lanternas nas quinas do painel
        if y >= y0:
            x1 = min(x1, x - 0.03)
    return [[round(-x1, 3), round(y0, 3)], [round(x1, 3), round(y1, 3)]]
