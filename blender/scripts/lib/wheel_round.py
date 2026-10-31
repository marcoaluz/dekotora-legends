"""T-272 etapa 5: deixa REDONDA e CENTRADA uma peça de roda tirada de modelo de terceiros (aros do JAC e do Fumi).

Convenção dos acessórios de roda: origem = centro da roda (ponto MOUNT_WHEEL_*_FACE_*), eixo da roda = X (+X para
fora), Y frente, Z cima. O jogo gira a peça em volta do eixo X da roda: se o contorno não é um círculo com centro na
origem, ele "respira" (elipse) ou "bamboleia" (fora do centro / aro torto) girando.

`measure(co)` ajusta uma elipse ao aro de fora no plano YZ (centro fora do eixo e meia diferença dos semi-eixos) e
mede a inclinação do aro (plano x = c0 + c1 y + c2 z).
`true_round(objs)` corrige as três coisas (gira o aro para ficar perpendicular a X, desloca o centro para o eixo,
estica/encolhe só no plano da roda para a elipse virar círculo) e aplica a MESMA transformação em todas as malhas.
Determinístico (só numpy).
"""
from __future__ import annotations

import math

import numpy as np

SECTORS = 36         # contorno de fora: 1 vértice (o mais longe do eixo) a cada 10°
RING = 0.85          # aro de fora = vértices com raio > 85% do maior


def _world(objs):
    out = []
    for o in objs:
        n = len(o.data.vertices)
        co = np.empty(n * 3)
        o.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3)
        mw = np.array(o.matrix_world)
        out.append((np.c_[co, np.ones(n)] @ mw.T)[:, :3])
    return out


def measure(co: np.ndarray) -> dict:
    """Medidas do contorno de `co` (N x 3, espaço da peça). Distâncias em m, inclinação em graus.
    Contorno de fora = o vértice mais longe do eixo em cada setor de 10° (o que se vê de lado); elipse ajustada a esses
    pontos por mínimos quadrados (cônica A y² + B yz + C z² + D y + E z = 1). Inclinação: plano dos vértices do aro de
    fora (raio > RING x raio máximo)."""
    y, z = co[:, 1], co[:, 2]
    r = np.hypot(y, z)
    phi = np.arctan2(z, y)
    sec = np.floor((phi + math.pi) / (2 * math.pi) * SECTORS).astype(int) % SECTORS
    pick = []                                     # contorno de fora: o vértice mais longe do eixo em cada setor
    for s_ in range(SECTORS):
        idx = np.nonzero(sec == s_)[0]
        if idx.size:
            pick.append(idx[np.argmax(r[idx])])
    pick = np.array(pick)
    yr, zr = y[pick], z[pick]
    A = np.c_[yr * yr, yr * zr, zr * zr, yr, zr]
    p = np.linalg.lstsq(A, np.ones(yr.size), rcond=None)[0]
    M = np.array([[p[0], p[1] / 2.0], [p[1] / 2.0, p[2]]])
    c = -0.5 * np.linalg.solve(M, p[3:5])
    k = 1.0 + c @ M @ c
    lam, vec = np.linalg.eigh(M)
    axes = np.sqrt(k / lam)                       # semi-eixos (m), na direção das colunas de `vec`
    ring = r > RING * np.percentile(r, 99.5)      # inclinação: todos os vértices do aro de fora
    B = np.c_[np.ones(int(ring.sum())), y[ring], z[ring]]
    tilt = np.linalg.lstsq(B, co[ring, 0], rcond=None)[0]
    return {"r0": float(math.sqrt(axes[0] * axes[1])), "center": (float(c[0]), float(c[1])),
            "axes": (float(axes[0]), float(axes[1])), "dirs": vec, "ellipse": float(abs(axes[1] - axes[0]) / 2.0),
            "tilt": (float(tilt[1]), float(tilt[2])), "tilt_deg": float(math.degrees(math.atan(math.hypot(tilt[1], tilt[2])))),
            "height": float(z.max() - z.min()), "length": float(y.max() - y.min())}


def summary(m: dict) -> str:
    return (f"R0 {m['r0'] * 1000:.1f} mm, centro ({m['center'][0] * 1000:+.1f}, {m['center'][1] * 1000:+.1f}) mm, "
            f"elipse ±{m['ellipse'] * 1000:.1f} mm, aro torto {m['tilt_deg']:.2f}°, "
            f"altura {m['height'] * 1000:.0f} x comprimento {m['length'] * 1000:.0f} mm")


def _step(co: np.ndarray) -> np.ndarray:
    """Matriz 4x4 (espaço da peça) que corrige a medida atual (uma iteração)."""
    m = measure(co)
    # 1) aro perpendicular a X: gira a normal (1, -c1, -c2) para (1, 0, 0) (Rodrigues)
    n = np.array([1.0, -m["tilt"][0], -m["tilt"][1]])
    n /= np.linalg.norm(n)
    x = np.array([1.0, 0.0, 0.0])
    v = np.cross(n, x)
    s, c = np.linalg.norm(v), float(n @ x)
    R = np.eye(3)
    if s > 1e-12:
        k = v / s
        K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
        R = np.eye(3) + s * K + (1 - c) * (K @ K)
    # 2) centro no eixo e 3) elipse -> círculo de mesma área (só no plano YZ)
    cy, cz = m["center"]
    S = np.eye(3)
    for i in range(2):
        e = np.array([0.0, m["dirs"][0, i], m["dirs"][1, i]])
        S += (m["r0"] / m["axes"][i] - 1.0) * np.outer(e, e)
    M = np.eye(4)
    M[:3, :3] = R
    T = np.eye(4)
    T[1, 3], T[2, 3] = -cy, -cz
    Sm = np.eye(4)
    Sm[:3, :3] = S
    return Sm @ T @ M


def true_round(objs, iters: int = 3) -> tuple[dict, dict]:
    """Corrige as malhas `objs` (no lugar). Devolve (medida antes, medida depois)."""
    cos = _world(objs)
    allc = np.vstack(cos)
    before = measure(allc)
    total = np.eye(4)
    for _ in range(iters):
        X = _step(allc)
        allc = (np.c_[allc, np.ones(len(allc))] @ X.T)[:, :3]
        total = X @ total
    for o, co in zip(objs, cos):
        mw = np.array(o.matrix_world)
        new = (np.c_[co, np.ones(len(co))] @ total.T)
        loc = (new @ np.linalg.inv(mw).T)[:, :3]
        o.data.vertices.foreach_set("co", loc.ravel())
        o.data.update()
    return before, measure(allc)
