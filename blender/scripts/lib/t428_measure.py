"""T-428 (T-408 fatia 3a, opção b do Marco): protetor perfurado do escapamento de fábrica da caçamba.

A caçamba (`body_dump`, T-218 `stack_guards`) tem, em volta de cada escapamento de fábrica, um protetor perfurado
(tubo `mesh_perf`), 2 anéis cromados e uma ponta cromada, todos com raio maior que o do escapamento. Nas cabines em que
o encaixe `exhaust_stacks` cai em cima desse escapamento (chata, americana e HAYATE: costas em 8,4 m), o escapamento alto
da oficina ficava dentro do protetor (entrava 8 a 10 cm). Aqui medimos as peças do protetor COAXIAIS ao ponto do
encaixe e gravamos `hide_parts` (caixa + material) no encaixe: com um escapamento alto montado, o jogo tira o protetor
de fábrica daquele lado (TruckNode/StackHide, mesmo caminho do espelho e do para-choque traseiro de fábrica). Sem peça,
o protetor fica como sempre. O tubo do escapamento de fábrica (raio 0,10) e a tampa (0,12) ficam: a peça os cobre.
Determinístico (só lê os vértices do .glb importado).
"""
from __future__ import annotations

from lib import t272e6_measure as T6

AXIS_TOL = 0.06          # m: centro da peça (x, z) até isto do ponto do encaixe = coaxial ao escapamento de fábrica
                         # (americana: costas 3,3 cm antes da chata, o ponto anda junto e o protetor do chassi não)
MIN_DIAM = 0.245         # m: cromo com diâmetro >= isto = anel/ponta do protetor (o tubo de fábrica tem 0,20; a tampa 0,24)
PAD = 0.04               # m: folga da caixa (o LOD simplificado desloca uns cm os vértices do protetor)


def _mat(name: str) -> str:
    """frame_* (chassi do kit, junto da malha truck_* no jogo) -> truck_*."""
    return "truck_" + name[len("frame_"):] if name.startswith("frame_") else name


def stack_hide(sk: dict) -> int:
    """Grava `hide_parts` nos encaixes exhaust_stacks_r/l (só onde há protetor no ponto). Devolve quantas peças."""
    ps = None
    total = 0
    for side in ("r", "l"):
        s = sk.get("exhaust_stacks_" + side)
        if not s:
            continue
        ax, az = float(s["anchor"][0]), float(s["anchor"][2])
        if ps is None:
            ps = T6.pieces()
        out = []
        for p in ps:
            m = _mat(p["m"])
            cx, cz = float(p["lo"][0] + p["hi"][0]) / 2, float(p["lo"][2] + p["hi"][2]) / 2
            if abs(cx - ax) > AXIS_TOL or abs(cz - az) > AXIS_TOL:
                continue
            diam = min(float(p["hi"][0] - p["lo"][0]), float(p["hi"][2] - p["lo"][2]))
            if m.endswith("mesh_perf") or (m == "truck_chrome" and diam >= MIN_DIAM):
                out.append({"b": T6._box(p["lo"], p["hi"], PAD), "m": m})
        if out:
            s["hide_parts"] = sorted(out, key=lambda d: (d["m"], d["b"]))
            total += len(out)
        else:
            s.pop("hide_parts", None)
    return total
