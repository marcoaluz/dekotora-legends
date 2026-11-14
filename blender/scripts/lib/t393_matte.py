"""T-393: tira o fundo liso (cinza em degradê, "vinheta") dos retratos de personagem feitos na Meshy.

Só numpy (o Python do Blender abre/salva o PNG; nada de Pillow). Determinístico: mesma imagem, mesmos bytes.

Como funciona (valores em níveis de 0 a 255, imagem sRGB):
1. Modelo do fundo B(x, y): polinômio 2D por canal ajustado de forma robusta nas bordas de cima e dos lados,
   depois em todo pixel liso parecido com o fundo e ligado à borda; por fim o resíduo é suavizado só sobre o fundo
   (corrige a vinheta fina perto do personagem).
2. Fundo = pixels lisos (gradiente baixo) com diferença |I - B| pequena, em pedaços LIGADOS À BORDA da imagem
   (conectividade); buracos fechados (ex.: entre o braço e o corpo) só entram se forem grandes, lisos e iguais ao
   fundo. Assim roupa preta / cabelo preto sobre fundo escuro não vira buraco: o que não encosta no fundo é personagem.
3. Borda suave: numa faixa de poucos pixels a partir do fundo, alfa = |I - B| / (maior avanço do personagem vizinho
   na mesma direção de cor). Fios de cabelo e bordas ficam semitransparentes na medida certa; para dentro da faixa
   a opacidade sobe até 1 (nunca abre buraco no meio da roupa).
4. Sem halo: a cor da borda é "descontaminada" (tira-se a parte do fundo: C = B + (I - B) / alfa, com a cor do
   vizinho mais forte quando o alfa é pequeno). Nos pixels transparentes a cor da borda é espalhada para fora,
   para que redimensionar/filtrar no Godot não traga franja escura.
"""
from __future__ import annotations

import numpy as np


# ------------------------------------------------------------------------------------------------ filtros
def box(a: np.ndarray, r: int) -> np.ndarray:
    """Média numa janela (2r+1)^2, normalizada na borda (2D ou 3D com canais no fim)."""
    if r <= 0:
        return a.astype(np.float32, copy=True)

    def along(x: np.ndarray, axis: int) -> np.ndarray:
        n = x.shape[axis]
        c = np.cumsum(x, axis=axis, dtype=np.float64)
        pad = list(x.shape)
        pad[axis] = 1
        c = np.concatenate([np.zeros(pad), c], axis=axis)
        idx = np.arange(n)
        hi = np.minimum(idx + r + 1, n)
        lo = np.maximum(idx - r, 0)
        s = np.take(c, hi, axis=axis) - np.take(c, lo, axis=axis)
        shp = [1] * x.ndim
        shp[axis] = n
        return (s / (hi - lo).astype(np.float64).reshape(shp)).astype(np.float32)

    return along(along(a, 0), 1)


def gauss(a: np.ndarray, sigma: float) -> np.ndarray:
    """Aproximação de gaussiana com 3 passadas de média."""
    r = max(1, int(round((np.sqrt(4.0 * sigma * sigma / 3.0 + 1.0) - 1.0) / 2.0)))
    out = a
    for _ in range(3):
        out = box(out, r)
    return out


def norm_conv(val: np.ndarray, w: np.ndarray, sigma: float) -> tuple[np.ndarray, np.ndarray]:
    """Média ponderada suave (só conta onde w > 0). Devolve (valor, peso_suavizado)."""
    wf = w.astype(np.float32)
    den = gauss(wf, sigma)
    num = gauss(val * wf[..., None], sigma) if val.ndim == 3 else gauss(val * wf, sigma)
    d = np.maximum(den, 1e-6)
    return (num / d[..., None] if val.ndim == 3 else num / d), den


def dilate(m: np.ndarray, r: int = 1) -> np.ndarray:
    """Dilatação 4-vizinhos r vezes (fora da imagem não conta)."""
    out = m.copy()
    for _ in range(r):
        o = out.copy()
        o[1:] |= out[:-1]
        o[:-1] |= out[1:]
        o[:, 1:] |= out[:, :-1]
        o[:, :-1] |= out[:, 1:]
        out = o
    return out


def dist_from(region: np.ndarray, inside: np.ndarray, k: int) -> np.ndarray:
    """Distância (passos 4-vizinhos, 1..k; k+1 = mais longe) de cada pixel de `inside` até `region`."""
    d = np.full(region.shape, k + 1, np.int16)
    cur = region.copy()
    for i in range(1, k + 1):
        nxt = dilate(cur)
        ring = nxt & ~cur & inside
        d[ring] = i
        cur = nxt
    d[~inside] = 0
    return d


def shift(a: np.ndarray, dy: int, dx: int, fill=0) -> np.ndarray:
    """a deslocado: out[y, x] = a[y + dy, x + dx] (fora = fill)."""
    out = np.full_like(a, fill)
    h, w = a.shape[:2]
    ys0, ys1 = max(0, -dy), min(h, h - dy)
    xs0, xs1 = max(0, -dx), min(w, w - dx)
    out[ys0:ys1, xs0:xs1] = a[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx]
    return out


# ------------------------------------------------------------------------------------------------ componentes
def label(mask: np.ndarray) -> tuple[np.ndarray, int]:
    """Componentes 4-conexos por "corridas" (run-length) + união-busca. Rótulos 1..n, 0 = fora."""
    h, w = mask.shape
    m8 = mask.astype(np.int8)
    runs_y: list[int] = []
    runs_s: list[int] = []
    runs_e: list[int] = []
    row_first: list[int] = []
    zero = np.zeros((h, 1), np.int8)
    d = np.diff(np.concatenate([zero, m8, zero], axis=1), axis=1)
    for y in range(h):
        row_first.append(len(runs_y))
        st = np.flatnonzero(d[y] == 1)
        en = np.flatnonzero(d[y] == -1)
        runs_y.extend([y] * len(st))
        runs_s.extend(st.tolist())
        runs_e.extend(en.tolist())
    row_first.append(len(runs_y))
    n = len(runs_y)
    parent = list(range(n))

    def find(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for y in range(1, h):
        a0, a1 = row_first[y - 1], row_first[y]
        b0, b1 = row_first[y], row_first[y + 1]
        i, j = a0, b0
        while i < a1 and j < b1:
            if runs_s[i] < runs_e[j] and runs_s[j] < runs_e[i]:
                ri, rj = find(i), find(j)
                if ri != rj:
                    parent[max(ri, rj)] = min(ri, rj)
            if runs_e[i] < runs_e[j]:
                i += 1
            else:
                j += 1
    lab = np.zeros((h, w), np.int32)
    roots: dict[int, int] = {}
    for k in range(n):
        r = find(k)
        if r not in roots:
            roots[r] = len(roots) + 1
        lab[runs_y[k], runs_s[k]:runs_e[k]] = roots[r]
    return lab, len(roots)


# ------------------------------------------------------------------------------------------------ fundo
def _terms(h: int, w: int, deg: int, ys=None, xs=None) -> np.ndarray:
    if ys is None:
        yy, xx = np.mgrid[0:h, 0:w]
        ys, xs = yy.ravel(), xx.ravel()
    yn = ys.astype(np.float64) / max(h - 1, 1) * 2.0 - 1.0
    xn = xs.astype(np.float64) / max(w - 1, 1) * 2.0 - 1.0
    cols = []
    for i in range(deg + 1):
        for j in range(deg + 1 - i):
            cols.append((xn ** i) * (yn ** j))
    return np.stack(cols, axis=1)


def fit_poly(rgb: np.ndarray, mask: np.ndarray, deg: int, iters: int = 4, step: int = 3) -> np.ndarray:
    """Ajuste robusto (descarta resíduos grandes a cada volta) de um polinômio por canal. Devolve (h, w, 3)."""
    h, w = mask.shape
    sub = np.zeros_like(mask)
    sub[::step, ::step] = True
    keep = mask & sub
    ys, xs = np.nonzero(keep)
    vals = rgb[ys, xs].astype(np.float64)
    ok = np.ones(len(ys), bool)
    coef = None
    for _ in range(iters):
        X = _terms(h, w, deg, ys[ok], xs[ok])
        coef, *_ = np.linalg.lstsq(X, vals[ok], rcond=None)
        res = np.abs(_terms(h, w, deg, ys, xs) @ coef - vals).max(axis=1)
        med = np.median(res[ok])
        ok = res < max(3.0, 4.0 * med)
    X = _terms(h, w, deg)
    return (X @ coef).reshape(h, w, 3).astype(np.float32)


def smoothstep(e0: float, e1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


# ------------------------------------------------------------------------------------------------ principal
DEFAULTS = {
    "t_bg": 5.0,        # |I - B| (média 3x3) abaixo disto = parece fundo
    "g_bg": 1.6,        # gradiente abaixo disto = liso como o fundo
    "hole_area": 0.0006,  # buraco fechado: área mínima (fração da imagem)
    "hole_d": 3.2,      # buraco fechado: |I - B| médio máximo
    "hole_g": 1.1,      # buraco fechado: gradiente médio máximo
    "t_gap": 4.0,       # bolsão perto da silhueta: |I - B| abaixo disto
    "gap_area": 900.0,  # bolsão: área máxima (px a 896 de largura)
    "gap_ring": 18.0,   # bolsão: contraste médio (|I - B|) dos 2 px em volta, mínimo (fios em volta)
    "gap_min": 8.0,    # bolsão: área mínima (px a 896); menor que isso pode ser coincidência na roupa
    "band": 6.0,       # largura da borda suave dentro do personagem (px a 896 de largura)
    "win": 7.0,        # raio da janela que procura o vizinho mais "personagem" (px a 896)
    "min_contrast": 7.0,  # abaixo disto (|F - B|) o alfa calculado não é confiável: usa a máscara dura
    "haze": 16.0,       # zona de fios: profundidade máxima a partir da silhueta (px a 896)
    "haze_cross": 2.0,  # zona de fios: atravessa fios de até ~2x isto de largura
    "hair_lum": 55.0,   # zona de fios só quando o fundo é mais claro que isto (0..255)
    "g_hair": 5.0,      # cabelo solto: gradiente médio (janela 7x7) acima disto
    "shadow_g": 1.3,    # fundo na sombra do corpo: gradiente do miolo até mg_fundo * isto (por imagem, ver OPTS)
    "shadow": False,  # imagens de corpo inteiro: sombra lisa no chão vira fundo
    "border_sides": "tlr",  # bordas que valem como semente do fundo (t, l, r, b)
}


def matte(rgb: np.ndarray, opts: dict | None = None) -> tuple[np.ndarray, dict]:
    """rgb (h, w, 3) float32 0..255, linha 0 = topo. Devolve (rgba float32 0..1, info)."""
    o = dict(DEFAULTS)
    o.update(opts or {})
    h, w = rgb.shape[:2]
    s = w / 896.0
    img = rgb.astype(np.float32)
    gray = img.mean(axis=2)
    gs = box(gray, 1)
    gx = np.zeros_like(gs)
    gy = np.zeros_like(gs)
    gx[:, 1:-1] = (gs[:, 2:] - gs[:, :-2]) * 0.5
    gy[1:-1, :] = (gs[2:, :] - gs[:-2, :]) * 0.5
    G = np.sqrt(gx * gx + gy * gy)

    # 1. fundo: bordas -> polinômio grau 2 -> pixels parecidos ligados à borda -> grau 4 -> resíduo suave
    bw = max(8, int(0.04 * w))
    seed = np.zeros((h, w), bool)
    sides = o["border_sides"]
    if "t" in sides:
        seed[:bw, :] = True
    if "l" in sides:
        seed[:, :bw] = True
    if "r" in sides:
        seed[:, -bw:] = True
    if "b" in sides:
        seed[-bw:, :] = True
    seed &= G < o["g_bg"]
    P = fit_poly(img, seed, 2)
    for deg in (3, 4):
        cand = (np.abs(img - P).max(axis=2) < 8.0) & (G < o["g_bg"])
        lab, n = label(cand)
        touch = _border_labels(lab, sides)
        cand = np.isin(lab, touch) & (lab > 0)
        P = fit_poly(img, cand, deg)

    def classify(B: np.ndarray):
        D = np.sqrt(((img - B) ** 2).sum(axis=2))
        Ds = box(D, 1)
        cand = (Ds < o["t_bg"]) & (G < o["g_bg"])
        if o["shadow"]:
            cand |= _shadow(img, B, G, h)
        lab, n = label(cand)
        area = np.bincount(lab.ravel(), minlength=n + 1)
        md = np.bincount(lab.ravel(), weights=Ds.ravel(), minlength=n + 1) / np.maximum(area, 1)
        mg = np.bincount(lab.ravel(), weights=G.ravel(), minlength=n + 1) / np.maximum(area, 1)
        # fundo principal: pedaços que encostam na borda de cima, ou nas laterais na metade de cima (no busto, a
        # roupa preta que encosta na lateral embaixo NÃO é semente)
        top = lab.copy()
        top[h // 2:] = 0
        anchor = set(_border_labels(top, o["border_sides"].replace("b", "")).tolist())
        if "b" in o["border_sides"]:
            anchor |= set(_border_labels(lab, "b").tolist())
        good = np.zeros(n + 1, bool)
        for k in anchor:
            good[k] = area[k] > 150 * s * s
        main = good[lab]
        md0 = float(Ds[main].mean()) if main.any() else 1.0
        mg0 = float(G[main].mean()) if main.any() else 0.5
        holes = 0
        for k in range(1, n + 1):
            if good[k]:
                continue
            # outros pedaços (buraco fechado, ou canto encostado embaixo): grandes, lisos e iguais ao fundo principal
            ok = (area[k] > o["hole_area"] * h * w and md[k] < min(o["hole_d"], md0 * 1.5 + 0.4)
                  and mg[k] < min(o["hole_g"], mg0 * 1.6 + 0.25))
            # vão enorme e liso (entre as pernas no corpo inteiro): a vinheta ali escapa do modelo por poucos níveis
            ok = ok or (area[k] > 0.015 * h * w and md[k] < 7.0 and mg[k] < mg0 * 1.3 + 0.1)
            if ok:
                good[k] = True
                holes += 1
            if o.get("debug") and area[k] > 300:
                ys, xs = np.nonzero(lab == k)
                print("  pedaço %s area %d d %.2f g %.2f (principal d %.2f g %.2f) em y %d x %d" % (
                    "ACEITO" if ok else "recusado", area[k], md[k], mg[k], md0, mg0, ys.mean(), xs.mean()))
        bgm = good[lab]
        # fundo na sombra do corpo (vão entre o braço e o tronco que encosta na borda de baixo): liso como o fundo,
        # cinza como ele, só um pouco mais escuro; roupa preta sobre fundo quase preto fica de fora pela razão de brilho
        ratio = img.mean(axis=2) / np.maximum(B.mean(axis=2), 1.0)
        chroma = np.abs((img - img.mean(axis=2, keepdims=True)) - (B - B.mean(axis=2, keepdims=True))).max(axis=2)
        Gs = box(G, 2)                             # granulado da imagem não pode picotar o pedaço
        sh = ~bgm & (Gs < o["g_bg"]) & (box(chroma, 2) < 5.0) & (ratio > 0.45) & (ratio < 1.15)
        slab, sn = label(sh)
        sarea = np.bincount(slab.ravel(), minlength=sn + 1)
        inner = sh & ~dilate(~sh, 3)               # miolo do pedaço (a borda tem o gradiente do contorno)
        icnt = np.bincount(slab[inner], minlength=sn + 1)
        smg = np.bincount(slab[inner], weights=G[inner], minlength=sn + 1) / np.maximum(icnt, 1)
        sb = set(_border_labels(slab, "lrb").tolist())
        sok = np.zeros(sn + 1, bool)
        for k in sb:
            sok[k] = (sarea[k] > o["hole_area"] * h * w and icnt[k] > max(80.0, 0.08 * sarea[k])
                      and smg[k] < mg0 * o["shadow_g"] + 0.12)
            if o.get("debug") and sarea[k] > 300:
                ys, xs = np.nonzero(slab == k)
                print("  sombra %s area %d miolo %d g %.2f (fundo g %.2f x %.1f) em y %d x %d" % (
                    "ACEITA" if sok[k] else "recusada", sarea[k], icnt[k], smg[k], mg0, o["shadow_g"], ys.mean(), xs.mean()))
        bgm |= sok[slab]
        # o gradiente "espalha" a borda 1-2 px: cresce o fundo até os pixels de cor de fundo encostados nele
        for _ in range(max(2, int(round(3 * s)))):
            bgm = bgm | (dilate(bgm) & (D < o["t_bg"]))
        # bolsões pequenos com a cor do fundo perto da silhueta (entre fios de cabelo, cachos, dedos): também fundo,
        # mesmo sem ser lisos (o gradiente alto vem dos fios ao redor)
        # pedaço a pedaço (cada pixel com a cor do fundo), até `haze` px da silhueta
        near = dilate(bgm, max(2, int(round(o["haze"] * s))))
        gap = ~bgm & (D < o["t_gap"])
        glab, gn = label(gap)
        garea = np.bincount(glab.ravel(), minlength=gn + 1)
        gnear = np.bincount(glab.ravel(), weights=near.ravel().astype(np.float64), minlength=gn + 1)
        # em volta de um bolsão de verdade há fios de contraste alto; roupa escura sobre fundo escuro não tem
        ring_lab = glab.copy()
        for _ in range(2):
            grow = ring_lab.copy()
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                sh = shift(ring_lab, dy, dx)
                put = (grow == 0) & (sh > 0)
                grow[put] = sh[put]
            ring_lab = grow
        ring = (glab == 0) & (ring_lab > 0)
        rl = ring_lab[ring]
        rsum = np.bincount(rl, weights=D[ring], minlength=gn + 1)
        rcnt = np.bincount(rl, minlength=gn + 1)
        rmean = rsum / np.maximum(rcnt, 1)
        contrast = rmean > o["gap_ring"]
        gok = (garea >= max(4.0, o["gap_min"] * s * s)) & (garea < o["gap_area"] * s * s) & (gnear > 0) & contrast
        # bolsão grande em qualquer lugar (fundo entre braço e corpo com fios cruzando): só se a cor for igual ao
        # fundo dentro do ruído da própria imagem
        noise = float(np.median(D[bgm])) if bgm.any() else 1.5
        graw = np.bincount(glab.ravel(), weights=D.ravel(), minlength=gn + 1) / np.maximum(garea, 1)
        gok |= (garea >= o["gap_area"] * s * s) & (graw < noise * 1.35 + 0.4) & (rmean > o["gap_ring"] * 0.6)
        gok |= (garea >= o["gap_area"] * s * s) & (gnear > 0) & (graw < noise * 1.5 + 0.8) & contrast
        gok[0] = False
        bgm = bgm | gok[glab]
        for _ in range(2):
            bgm = bgm | (dilate(bgm) & (D < o["t_bg"]))
        return bgm, D, holes

    bg, D, holes = classify(P)
    R = img - P
    Rs, den = norm_conv(R, bg, 18.0 * s)
    B = P + Rs * np.clip(den / 0.25, 0.0, 1.0)[..., None]
    bg, D, holes = classify(B)

    fg = ~bg
    # pontinhos soltos no fundo (ruído) somem; fios soltos de verdade (contraste alto) ficam
    flab, fn = label(fg)
    farea = np.bincount(flab.ravel(), minlength=fn + 1)
    fmax = np.zeros(fn + 1, np.float32)
    np.maximum.at(fmax, flab.ravel(), D.ravel())
    tiny = (farea < 40 * s * s) & (fmax < 20.0)
    tiny[0] = False
    fg &= ~tiny[flab]
    bg = ~fg

    # 2. alfa na faixa da borda
    W = max(2, int(round(o["band"] * s)))
    din = dist_from(bg, fg, W)
    E = img - B
    nE = np.sqrt((E * E).sum(axis=2))
    u = E / np.maximum(nE, 1e-3)[..., None]
    best = nE.copy()
    Fb = img.copy()
    rr = max(1, int(round(o["win"] * s)))
    # zona de fios: pixels com a cor do fundo que chegam ao fundo atravessando só fios finos (fechamento
    # morfológico da máscara "parece fundo"), até `haze` px da silhueta. Ali o alfa segue a cor (fios ficam,
    # o fundo entre eles some). Mais fundo que isso, nada some (cabelo preto sobre fundo preto não vira buraco).
    haze = np.zeros_like(fg)
    hz = max(W + 1, int(round(o["haze"] * s)))
    dz = dist_from(bg, fg, hz)
    # fundo escuro: cabelo/roupa escura se confundem com ele; ali a zona de fios fica desligada (o que sobra é
    # cinza-escuro sobre a interface escura, invisível) para não abrir buraco na roupa preta
    bg_lum = float(B[bg].mean()) if bg.any() else 0.0
    soft_hair = bg_lum >= o["hair_lum"]
    if o["haze"] > 0 and soft_hair:
        k = max(1, int(round(o["haze_cross"] * s)))
        like = box(D, 1) < o["t_gap"]
        closed = ~dilate(~dilate(like, k), k)
        lab, n = label(closed | bg)
        keep = np.zeros(n + 1, bool)
        keep[np.unique(lab[bg])] = True
        keep[0] = False
        haze = keep[lab] & closed & fg & (dz <= hz)
    # cabelo solto mais para dentro (muitos fios, gradiente alto em volta): o fundo que aparece entre os fios
    # também some, mas só o que for quase só fundo (alfa calculado bem baixo)
    hairy = fg & (din > W) & (dz <= hz) & (box(G, 3) > o["g_hair"]) & soft_hair
    band = fg & ((din <= W) | haze | hairy)
    # só os pixels da faixa: para cada um, o vizinho (personagem) que mais avança na direção da sua cor
    by, bx = np.nonzero(band)
    Eb = E[by, bx]
    ub = u[by, bx]
    bb = nE[by, bx].copy()
    fy, fx = by.copy(), bx.copy()
    for dy in range(-rr, rr + 1):
        for dx in range(-rr, rr + 1):
            if dy == 0 and dx == 0 or dy * dy + dx * dx > rr * rr + rr:
                continue
            yy = np.clip(by + dy, 0, h - 1)
            xx = np.clip(bx + dx, 0, w - 1)
            p = (E[yy, xx] * ub).sum(axis=1)
            upd = fg[yy, xx] & (p > bb)
            bb[upd] = p[upd]
            fy[upd] = yy[upd]
            fx[upd] = xx[upd]
    best[by, bx] = bb
    Fb[by, bx] = img[fy, fx]
    del Eb
    ap = np.clip((nE / np.maximum(best, 1e-3) - 0.06) / 0.86, 0.0, 1.0)
    rel = np.clip((best - o["min_contrast"]) / 8.0, 0.0, 1.0)
    hard = box(fg.astype(np.float32), 1)
    ramp0 = np.clip(din.astype(np.float32) / max(W, 1), 0.0, 1.0)
    a = rel * ap + (1.0 - rel) * hard * smoothstep(1.5, 4.0, nE) * np.maximum(ramp0, smoothstep(6.0, 12.0, nE))
    ramp = np.clip((din.astype(np.float32) - 1.0) / max(W - 1, 1), 0.0, 1.0)
    # na faixa, só fica opaco à força o que já é "mais personagem que fundo" (mistura fio + fundo segue a cor)
    a = np.maximum(a, ramp * smoothstep(0.2, 0.55, a))
    a = np.where(fg, a, 0.0)
    a = np.where(fg & (din > W), 1.0, a)
    a = np.where(haze, np.where(best >= o["min_contrast"], ap, 0.0), a)
    a = np.where(hairy & (best > 30.0), np.minimum(a, np.maximum(ap, smoothstep(0.1, 0.35, ap))), a)
    a = np.where(fg, a, 0.0).astype(np.float32)
    a_raw = a
    # alisa só a faixa (ruído de 1 pixel no alfa); a cor usa o alfa antes de alisar
    a_s = box(a, 1)
    a = np.where(band, 0.65 * a + 0.35 * a_s, a)
    a = np.where(fg, a, 0.0).astype(np.float32)

    # 3. descontaminação da cor
    asafe = np.maximum(a_raw, 0.05)[..., None]
    Csolve = B + E / asafe
    wgt = smoothstep(0.12, 0.55, a_raw)[..., None]
    C = wgt * Csolve + (1.0 - wgt) * Fb
    C = np.where((a >= 0.999)[..., None], img, C)
    C = np.clip(C, 0.0, 255.0)
    # espalha a cor da borda para os pixels transparentes (sem franja ao redimensionar)
    vis = a > 0.5
    fill = C.copy()
    filled = vis.copy()
    for sg in (2.0 * s, 6.0 * s, 20.0 * s, 60.0 * s):
        val, den = norm_conv(C, vis, sg)
        put = ~filled & (den > 1e-3)
        fill[put] = val[put]
        filled |= put
    if (~filled).any():
        fill[~filled] = C[vis].mean(axis=0) if vis.any() else 0.0
    C = np.where((a > 0.0)[..., None], C, fill)

    if o.get("dump"):
        np.savez_compressed(o["dump"], bg=bg, din=din, haze=haze, a_raw=a_raw, best=best, nE=nE, G=G, D=D, B=B)
    rgba = np.concatenate([C / 255.0, a[..., None]], axis=2).astype(np.float32)
    info = {
        "w": w, "h": h,
        "opaque": float((a >= 0.999).mean()),
        "transparent": float((a <= 0.001).mean()),
        "partial": float(((a > 0.001) & (a < 0.999)).mean()),
        "holes": int(holes),
        "bg_lum": round(bg_lum, 1),
        "soft_hair": bool(soft_hair),
        "bg_rgb_top": [round(float(v), 1) for v in B[: h // 8].reshape(-1, 3).mean(axis=0)],
        "bg_noise": round(float(np.median(D[bg])) if bg.any() else 0.0, 2),
    }
    return rgba, info


def _border_labels(lab: np.ndarray, sides: str) -> np.ndarray:
    parts = []
    if "t" in sides:
        parts.append(lab[0])
    if "b" in sides:
        parts.append(lab[-1])
    if "l" in sides:
        parts.append(lab[:, 0])
    if "r" in sides:
        parts.append(lab[:, -1])
    u = np.unique(np.concatenate(parts))
    return u[u > 0]


def _shadow(img: np.ndarray, B: np.ndarray, G: np.ndarray, h: int) -> np.ndarray:
    """Chão e sombra no chão (só no quinto de baixo): mesma cor do fundo, mais escuro, liso."""
    ratio = img.mean(axis=2) / np.maximum(B.mean(axis=2), 1.0)
    chroma = np.abs((img - img.mean(axis=2, keepdims=True)) - (B - B.mean(axis=2, keepdims=True))).max(axis=2)
    yy = np.arange(h)[:, None] >= int(h * 0.80)
    return yy & (ratio > 0.3) & (ratio < 1.05) & (chroma < 6.0) & (G < 4.0)
