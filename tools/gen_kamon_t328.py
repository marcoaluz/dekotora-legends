#!/usr/bin/env python
"""T-328: the game's crests (kamon) as our own SVG, WITHOUT letters (docs/DIRECAO_UI.md section 6).

Usage (project root):  python -I tools/gen_kamon_t328.py [--out DIR]
Writes game/assets/ui/kamon/<name>_s.svg (thick strokes, for 16-28 px, 48 px canvas) and <name>_l.svg (with detail,
for 40 px and up, 128 px canvas). White shapes (the game tints them with modulate); secondary detail of the large
version at lower opacity, so a single tint still reads as engraved metal. Deterministic (same input, same files).
Names must match KamonIcon.NAMES (game/scripts/ui/kit/kamon_icon.gd); the test compares them.
"""
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "ui", "kamon")
W = "#ffffff"


def f(v):
    return ("%.2f" % v).rstrip("0").rstrip(".")


def circle(cx, cy, r, sw=0.0, fill=True, op=1.0):
    if fill:
        return '<circle cx="%s" cy="%s" r="%s" fill="%s" opacity="%s"/>' % (f(cx), f(cy), f(r), W, f(op))
    return '<circle cx="%s" cy="%s" r="%s" fill="none" stroke="%s" stroke-width="%s" opacity="%s"/>' % (f(cx), f(cy), f(r), W, f(sw), f(op))


def line(x0, y0, x1, y1, sw, op=1.0, cap="round"):
    return '<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="%s" opacity="%s"/>' % (
        f(x0), f(y0), f(x1), f(y1), W, f(sw), cap, f(op))


def poly(pts, op=1.0, sw=0.0):
    d = " ".join("%s,%s" % (f(x), f(y)) for x, y in pts)
    if sw > 0.0:
        return '<polygon points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" opacity="%s"/>' % (d, W, f(sw), f(op))
    return '<polygon points="%s" fill="%s" opacity="%s"/>' % (d, W, f(op))


def path(d, op=1.0, sw=0.0, evenodd=False):
    if sw > 0.0:
        return '<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round" opacity="%s"/>' % (d, W, f(sw), f(op))
    rule = ' fill-rule="evenodd"' if evenodd else ""
    return '<path d="%s" fill="%s"%s opacity="%s"/>' % (d, W, rule, f(op))


def arc_d(cx, cy, r, a0, a1):
    """SVG arc path from angle a0 to a1 (degrees, 0 = right, clockwise on screen)."""
    x0, y0 = cx + r * math.cos(math.radians(a0)), cy + r * math.sin(math.radians(a0))
    x1, y1 = cx + r * math.cos(math.radians(a1)), cy + r * math.sin(math.radians(a1))
    large = 1 if (a1 - a0) % 360 > 180 else 0
    return "M%s %s A%s %s 0 %d 1 %s %s" % (f(x0), f(y0), f(r), f(r), large, f(x1), f(y1))


def ring(big, gaps=None):
    """Outer ring of a crest ("maru ni ..."); gaps = list of (start, end) degrees left open (cracked)."""
    sw = 5.0 if big else 8.0
    if not gaps:
        out = [circle(50, 50, 45, sw, False)]
        if big:
            out.append(circle(50, 50, 39.5, 1.6, False, 0.55))
        return out
    out = []
    edges = sorted(gaps)
    a = edges[-1][1]
    for g0, g1 in edges:
        out.append(path(arc_d(50, 50, 45, a, g0 + (360 if g0 < a else 0)), 1.0, sw))
        a = g1
    return out


def polar(r, deg, c=50.0):
    return c + r * math.cos(math.radians(deg)), c + r * math.sin(math.radians(deg))


def star_pts(r_out, r_in, n=5, rot=-90.0):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        pts.append(polar(r, rot + i * 180.0 / n))
    return pts


# ------------------------------------------------------------------ crests (big = large version)

def wheel(big):
    out = ring(big)
    out.append(circle(50, 50, 30, 5 if big else 7, False))
    out.append(circle(50, 50, 9 if big else 11))
    for i in range(8):
        x0, y0 = polar(9, i * 45)
        x1, y1 = polar(29, i * 45)
        out.append(line(x0, y0, x1, y1, 4 if big else 6))
    if big:
        for i in range(5):
            x, y = polar(15, -90 + i * 72)
            out.append(circle(x, y, 2.2, 0, True, 0.6))
        for i in range(16):
            x0, y0 = polar(33, i * 22.5)
            x1, y1 = polar(36.5, i * 22.5)
            out.append(line(x0, y0, x1, y1, 2.2, 0.55, "butt"))
    return out


def coin(big):
    out = ring(big)
    hole = 9 if big else 11
    d = "M50 18 A32 32 0 1 1 49.99 18 Z M%s %s H%s V%s H%s Z" % (f(50 - hole), f(50 - hole), f(50 + hole), f(50 + hole), f(50 - hole))
    out.append(path(d, 1.0, 0.0, True))
    if big:
        out.append(circle(50, 50, 27, 1.6, False, 0.0))
        out.append('<circle cx="50" cy="50" r="26" fill="none" stroke="#000000" stroke-width="1.6" opacity="0.35"/>')
        for i in range(4):
            x, y = polar(18.5, -90 + i * 90)
            out.append('<circle cx="%s" cy="%s" r="3" fill="#000000" opacity="0.35"/>' % (f(x), f(y)))
    return out


def star(big):
    out = ring(big)
    out.append(poly(star_pts(32, 13)))
    if big:
        out.append(poly(star_pts(19, 8), 0.0))
        out.append('<polygon points="%s" fill="#000000" opacity="0.3"/>' % " ".join("%s,%s" % (f(x), f(y)) for x, y in star_pts(17, 7)))
        for i in range(5):
            x0, y0 = polar(16, -54 + i * 72)
            x1, y1 = polar(33, -54 + i * 72)
            out.append(line(x0, y0, x1, y1, 1.6, 0.55))
    return out


def clock(big):
    out = ring(big)
    out.append(circle(50, 50, 31, 4 if big else 6, False))
    n = 12 if big else 4
    for i in range(n):
        x0, y0 = polar(23 if (i % 3 == 0 or not big) else 26, -90 + i * 360.0 / n)
        x1, y1 = polar(29, -90 + i * 360.0 / n)
        out.append(line(x0, y0, x1, y1, 3 if big else 5))
    out.append(line(50, 50, 50, 30, 4 if big else 6))
    out.append(line(50, 50, 63, 56, 4 if big else 6))
    out.append(circle(50, 50, 4 if big else 5))
    return out


def cargo(big):
    out = ring(big)
    out.append(path("M24 36 L50 24 L76 36 L76 66 L50 78 L24 66 Z", 1.0, 4.5 if big else 7))
    out.append(path("M24 36 L50 48 L76 36 M50 48 L50 78", 1.0, 3.5 if big else 6))
    if big:
        out.append(path("M37 30 L63 42 L63 54", 0.6, 3.0))
    return out


def _wrench(cx, cy, ang, big):
    """One wrench along `ang` (degrees): handle + open-jaw head at both ends."""
    out = []
    hw = 3.6 if big else 5.0
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))

    def tp(x, y):
        return cx + x * ca - y * sa, cy + x * sa + y * ca
    out.append(poly([tp(-24, -hw), tp(24, -hw), tp(24, hw), tp(-24, hw)]))
    for end in (-1, 1):
        hx = 27 * end
        jaw = [tp(hx - 7 * end, -10), tp(hx + 6 * end, -10), tp(hx + 6 * end, -3.5), tp(hx - 1 * end, -3.5),
               tp(hx - 1 * end, 3.5), tp(hx + 6 * end, 3.5), tp(hx + 6 * end, 10), tp(hx - 7 * end, 10)]
        out.append(poly(jaw))
    return out


def wrench(big):
    out = ring(big)
    out += _wrench(50, 50, 45, big)
    out += _wrench(50, 50, -45, big)
    if big:
        out.append(circle(50, 50, 4, 0, True, 1.0))
        out.append('<circle cx="50" cy="50" r="2" fill="#000000" opacity="0.4"/>')
    return out


def gauge(big):
    out = ring(big)
    out.append(path(arc_d(50, 56, 28, 160, 380), 1.0, 5 if big else 7))
    n = 9 if big else 5
    for i in range(n):
        a = 160 + i * 220.0 / (n - 1)
        x0, y0 = polar(20, a, 50)
        x1, y1 = polar(25, a, 50)
        out.append(line(x0, y0 + 6, x1, y1 + 6, 2.6 if big else 4.5, 1.0 if (i % 2 == 0 or not big) else 0.55))
    x1, y1 = polar(24, -40, 50)
    out.append(line(50, 56, x1, y1 + 6, 4 if big else 6))
    out.append(circle(50, 56, 5 if big else 6))
    return out


def bolt(big):
    out = ring(big)
    out.append(poly([(56, 16), (30, 54), (47, 54), (40, 84), (70, 42), (52, 42), (60, 16)]))
    if big:
        out.append(poly([(55, 22), (37, 50), (48, 50)], 0.0))
        out.append('<polygon points="54,24 38,48 46,48" fill="#000000" opacity="0.25"/>')
    return out


def wave(big):
    out = ring(big)
    rows = [(50, 62), (32, 74), (68, 74), (50, 86)] if big else [(50, 66), (30, 80), (70, 80)]
    out.append('<clipPath id="c"><circle cx="50" cy="50" r="40"/></clipPath><g clip-path="url(#c)">')
    for cx, cy in rows:
        for j, r in enumerate([22, 15, 8] if big else [22, 12]):
            out.append(path(arc_d(cx, cy, r, 180, 360), 1.0 if j == 0 else (0.75 if big else 1.0), 3.6 if big else 6))
    out.append("</g>")
    return out


def laurel(big):
    """Victory: two laurel branches around a small truck wheel."""
    out = ring(big)
    out.append(circle(50, 47, 13, 3.5 if big else 5.5, False))
    out.append(circle(50, 47, 4 if big else 5))
    for i in range(6 if big else 4):
        x0, y0 = polar(4, i * (60 if big else 90), 0)
        x1, y1 = polar(12, i * (60 if big else 90), 0)
        out.append(line(50 + x0, 47 + y0, 50 + x1, 47 + y1, 2.6 if big else 4))
    leaves = 6 if big else 4
    rx, ry = (7.5, 3.4) if big else (8.5, 4.6)
    for i in range(leaves):
        a = 112.0 + i * (100.0 / (leaves - 1))       # left branch: from the bottom up to the upper left
        x, y = polar(31, a)
        rot = a + 90.0 + 28.0                        # along the stem, tilted outwards
        for mx, mr in ((x, rot), (100.0 - x, 180.0 - rot)):   # right branch = mirror
            out.append('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" transform="rotate(%s %s %s)" fill="%s"/>' % (
                f(mx), f(y), f(rx), f(ry), f(mr), f(mx), f(y), W))
    out.append(path(arc_d(50, 50, 31, 108, 214), 1.0, 2.0 if big else 3.0))
    out.append(path(arc_d(50, 50, 31, 326, 432), 1.0, 2.0 if big else 3.0))
    out.append(poly([(44, 76), (50, 70), (56, 76), (50, 82)], 1.0))
    return out


def cracked(big):
    """Defeat: the ring broken in two places, a crack through a small wheel."""
    out = ring(big, [(-70, -58), (110, 124)])
    out.append(circle(50, 50, 22, 4.5 if big else 7, False))
    out.append(circle(50, 50, 6 if big else 8))
    for i in range(6):
        x0, y0 = polar(6, 15 + i * 60)
        x1, y1 = polar(21, 15 + i * 60)
        out.append(line(x0, y0, x1, y1, 3.2 if big else 5))
    crack = "M38 10 L46 30 L40 42 L56 58 L50 70 L62 90"
    out.append(path(crack, 1.0, 6.5 if big else 9))
    out.append('<path d="%s" fill="none" stroke="#000000" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round" opacity="0.75"/>' % (crack, f(3.0 if big else 4.5)))
    return out


def road(big):
    out = ring(big)
    out.append(poly([(41, 18), (59, 18), (82, 80), (18, 80)], 1.0))
    out.append('<polygon points="47,22 53,22 70,76 30,76" fill="#000000" opacity="0.0"/>')
    for i, (y0, y1) in enumerate([(22, 30), (36, 48), (54, 72)] if big else [(24, 36), (46, 70)]):
        w0 = 1.2 + (y0 - 18) * 0.06
        w1 = 1.2 + (y1 - 18) * 0.06
        out.append('<polygon points="%s,%s %s,%s %s,%s %s,%s" fill="#000000" opacity="0.6"/>' % (
            f(50 - w0), f(y0), f(50 + w0), f(y0), f(50 + w1), f(y1), f(50 - w1), f(y1)))
    return out


def gear(big):
    out = ring(big)
    teeth = 10 if big else 8
    pts = []
    for i in range(teeth * 4):
        a = i * 360.0 / (teeth * 4) - 90
        r = 33 if (i % 4 in (1, 2)) else 26
        pts.append(polar(r, a))
    d = "M" + " L".join("%s %s" % (f(x), f(y)) for x, y in pts) + " Z M50 40 A10 10 0 1 0 50.01 40 Z"
    out.append(path(d, 1.0, 0.0, True))
    if big:
        out.append(circle(50, 50, 16, 1.6, False, 0.55))
    return out


def book(big):
    out = ring(big)
    out.append(path("M50 30 C42 24 30 24 22 28 L22 72 C30 68 42 68 50 74 Z", 1.0))
    out.append(path("M50 30 C58 24 70 24 78 28 L78 72 C70 68 58 68 50 74 Z", 1.0))
    if big:
        for i in range(4):
            y = 38 + i * 8
            out.append('<path d="M28 %s C34 %s 40 %s 45 %s" fill="none" stroke="#000000" stroke-width="1.6" opacity="0.4"/>' % (y, y - 2, y - 2, y + 1))
            out.append('<path d="M55 %s C60 %s 66 %s 72 %s" fill="none" stroke="#000000" stroke-width="1.6" opacity="0.4"/>' % (y + 1, y - 2, y - 2, y))
    out.append(poly([(60, 25), (66, 25), (66, 44), (63, 40), (60, 44)], 1.0))
    return out


def ring_mark(big):
    """Ornamental ring of the brand mark (BrandMark draws the disc and the CD letters inside)."""
    out = [circle(50, 50, 47, 3.5 if big else 5, False), circle(50, 50, 38, 2.0 if big else 3.5, False)]
    n = 16 if big else 8
    for i in range(n):
        a = i * 360.0 / n
        x, y = polar(42.5, a)
        s = 3.6 if big else 5.0
        pts = [polar(s, a, 0), polar(s * 0.55, a + 90, 0), polar(s, a + 180, 0), polar(s * 0.55, a + 270, 0)]
        out.append(poly([(x + px, y + py) for px, py in pts]))
    return out


def receipt(big):
    out = ring(big)
    zig = " ".join("L%s %s" % (f(68 - i * 6), f(76 if i % 2 == 0 else 71)) for i in range(7))
    out.append(path("M32 22 L68 22 L68 76 %s Z" % zig, 1.0))
    for i in range(4 if big else 3):
        y = 32 + i * (9 if big else 12)
        out.append('<line x1="38" y1="%s" x2="%s" y2="%s" stroke="#000000" stroke-width="%s" opacity="0.5"/>' % (y, 62 if i < 3 else 54, y, "2.6" if big else "4"))
    return out


CRESTS = {
    "wheel": wheel, "coin": coin, "star": star, "clock": clock, "cargo": cargo, "wrench": wrench, "gauge": gauge,
    "bolt": bolt, "wave": wave, "laurel": laurel, "cracked": cracked, "road": road, "gear": gear, "book": book,
    "ring": ring_mark, "receipt": receipt,
}


def svg(name, big):
    size = 128 if big else 48
    body = "\n  ".join(CRESTS[name](big))
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 100 100">\n'
            '  <!-- Chrome Dynasty kamon "%s" (%s), T-328, generated by tools/gen_kamon_t328.py -->\n  %s\n</svg>\n') % (
        size, size, name, "large" if big else "small", body)


def main():
    out = OUT
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    os.makedirs(out, exist_ok=True)
    n = 0
    for name in CRESTS:
        for big in (False, True):
            p = os.path.join(out, "%s_%s.svg" % (name, "l" if big else "s"))
            with open(p, "w", encoding="utf-8", newline="\n") as fh:
                fh.write(svg(name, big))
            n += 1
    print("kamon: %d arquivos em %s" % (n, out))


if __name__ == "__main__":
    main()
