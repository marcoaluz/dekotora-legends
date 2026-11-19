#!/usr/bin/env python
"""T-485: the gallery of player avatars (Profile > FOTO) as our own flat-vector SVG busts, in the style of the UI kit.

Usage (project root):  python -I tools/gen_avatars_t485.py [--out DIR]
Writes game/assets/ui/avatars/<id>.svg (256 x 256): a coloured background with a Japanese pattern (seigaiha, kikko,
asanoha, sakura, ichimatsu, waves) and a soft light behind the head, and a road-culture driver bust (happi coat,
jumpsuit, jacket, hoodie...) with a hair style and one accessory. Flat colours, dark outline, light from the top left
(same rule as the kit). No letters, no logos, no flags. Deterministic (same input, same files).

The ids must match game/data/profile/avatars.tres (the test compares them). These are PLACEHOLDER art made by code:
Marco can replace any file with his own art (same name, or point the .tres entry to a new path) without touching code.
"""
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "assets", "ui", "avatars")
LINE = "#07080c"
SW = 3.2


def f(v):
    return ("%.1f" % v).rstrip("0").rstrip(".")


def path(d, fill, stroke=True, op=1.0, sw=SW, extra=""):
    s = ' stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"' % (LINE, f(sw)) if stroke else ""
    o = ' opacity="%s"' % f(op) if op < 1.0 else ""
    return '<path d="%s" fill="%s"%s%s%s/>' % (d, fill, s, o, extra)


def ell(cx, cy, rx, ry, fill, stroke=True, op=1.0, sw=SW, rot=0.0):
    s = ' stroke="%s" stroke-width="%s"' % (LINE, f(sw)) if stroke else ""
    o = ' opacity="%s"' % f(op) if op < 1.0 else ""
    t = ' transform="rotate(%s %s %s)"' % (f(rot), f(cx), f(cy)) if rot else ""
    return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"%s%s%s/>' % (f(cx), f(cy), f(rx), f(ry), fill, s, o, t)


def stroke(d, col, sw, op=1.0):
    o = ' opacity="%s"' % f(op) if op < 1.0 else ""
    return '<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"%s/>' % (
        d, col, f(sw), o)


def shade(col, k):
    """Darker (k < 0) or lighter (k > 0) version of a #rrggbb colour."""
    r, g, b = int(col[1:3], 16), int(col[3:5], 16), int(col[5:7], 16)
    if k < 0:
        r, g, b = [int(c * (1.0 + k)) for c in (r, g, b)]
    else:
        r, g, b = [int(c + (255 - c) * k) for c in (r, g, b)]
    return "#%02x%02x%02x" % (max(0, min(255, r)), max(0, min(255, g)), max(0, min(255, b)))


# ---------------------------------------------------------------- background

def pattern(kind, col):
    """Pattern lines over the background (one tone lighter), clipped to the canvas."""
    c = shade(col, 0.16)
    out = []
    if kind == "seigaiha":
        for row in range(-1, 11):
            for i in range(-1, 10):
                cx = i * 32 + (16 if row % 2 else 0)
                cy = row * 16 + 8
                for r in (15, 10, 5):
                    out.append('<path d="M%s %s A%s %s 0 0 1 %s %s" fill="none" stroke="%s" stroke-width="2"/>' % (
                        f(cx - r), f(cy), r, r, f(cx + r), f(cy), c))
    elif kind == "kikko":
        s = 18.0
        h = s * math.sqrt(3) / 2.0
        for row in range(-1, 12):
            for i in range(-1, 10):
                cx = i * s * 1.5 * 2 + (s * 1.5 if row % 2 else 0)
                cy = row * h
                pts = [(cx + s * math.cos(math.radians(a)), cy + s * math.sin(math.radians(a))) for a in range(0, 360, 60)]
                out.append('<polygon points="%s" fill="none" stroke="%s" stroke-width="2"/>' % (
                    " ".join("%s,%s" % (f(x), f(y)) for x, y in pts), c))
    elif kind == "asanoha":
        s = 32.0
        for row in range(0, 9):
            for i in range(0, 9):
                x0, y0 = i * s, row * s
                cx, cy = x0 + s / 2, y0 + s / 2
                for (ax, ay) in ((x0, y0), (x0 + s, y0), (x0, y0 + s), (x0 + s, y0 + s), (cx, y0), (cx, y0 + s), (x0, cy), (x0 + s, cy)):
                    out.append('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.6"/>' % (
                        f(cx), f(cy), f(ax), f(ay), c))
    elif kind == "sakura":
        for row in range(0, 7):
            for i in range(0, 7):
                cx = i * 40 + (20 if row % 2 else 0)
                cy = row * 40 + 12
                for k in range(5):
                    a = math.radians(k * 72 - 90)
                    out.append(ell(cx + 6 * math.cos(a), cy + 6 * math.sin(a), 4.2, 6, c, False, 0.9, rot=k * 72))
    elif kind == "ichimatsu":
        s = 32
        for row in range(0, 8):
            for i in range(0, 8):
                if (row + i) % 2 == 0:
                    out.append('<rect x="%d" y="%d" width="%d" height="%d" fill="%s" opacity="0.55"/>' % (i * s, row * s, s, s, c))
    elif kind == "waves":
        for row in range(0, 14):
            y = row * 20 + 6
            d = "M-10 %s" % f(y)
            for i in range(0, 14):
                x = -10 + i * 20
                d += " Q%s %s %s %s" % (f(x + 5), f(y - 6), f(x + 10), f(y)) + " Q%s %s %s %s" % (f(x + 15), f(y + 6), f(x + 20), f(y))
            out.append('<path d="%s" fill="none" stroke="%s" stroke-width="2"/>' % (d, c))
    return out


def background(a):
    col = a["bg"]
    out = ['<rect width="256" height="256" fill="%s"/>' % col]
    out += pattern(a["pattern"], col)
    out.append('<defs><radialGradient id="glow" cx="0.5" cy="0.42" r="0.5"><stop offset="0" stop-color="%s" stop-opacity="0.55"/>'
               '<stop offset="1" stop-color="%s" stop-opacity="0"/></radialGradient></defs>' % (a["glow"], a["glow"]))
    out.append('<rect width="256" height="256" fill="url(#glow)"/>')
    return out


# ---------------------------------------------------------------- body

SHOULDERS = "M18 262 C22 222 44 204 82 194 L108 186 L148 186 L174 194 C212 204 234 222 238 262 Z"


def body(a):
    j = a["jacket"]
    j2 = a.get("trim", shade(j, 0.35))
    kind = a["body"]
    out = [path(SHOULDERS, j)]
    out.append(path("M160 196 C196 204 222 220 232 256 L238 262 L200 262 C196 232 182 210 160 196 Z", shade(j, -0.28), False))
    if kind == "happi":                 # happi coat: two wide collar bands in a V
        out.append(path("M104 186 L124 262 L100 262 L82 194 Z", j2))
        out.append(path("M152 186 L132 262 L156 262 L174 194 Z", j2))
        out.append(stroke("M93 214 L101 246 M163 214 L155 246", shade(j2, -0.35), 2.0))
    elif kind == "jacket":              # jacket with lapels over a shirt
        out.append(path("M108 186 L128 236 L148 186 Z", a.get("shirt", "#e9eef5")))
        out.append(path("M104 186 L128 240 L112 262 L86 262 L84 196 Z", j2))
        out.append(path("M152 186 L128 240 L144 262 L170 262 L172 196 Z", shade(j2, -0.15)))
    elif kind == "tsunagi":             # work jumpsuit: collar points and a zip
        out.append(path("M106 186 L128 204 L150 186 L156 200 L128 214 L100 200 Z", j2))
        out.append(stroke("M128 214 L128 262", shade(j, -0.45), 3.0))
        out.append(path("M150 222 L170 222 L170 238 L150 238 Z", shade(j, -0.18), True, 1.0, 2.2))
    elif kind == "hoodie":              # hood bump behind the neck and two strings
        out.insert(0, path("M78 200 C80 168 176 168 178 200 Z", shade(j, -0.2)))
        out.append(path("M106 186 C112 204 144 204 150 186 Z", shade(j, -0.3)))
        out.append(stroke("M116 200 L114 232 M140 200 L142 232", a.get("trim", "#e9eef5"), 3.0))
    elif kind == "kimono":              # crossed collar, the left panel over the right (a "y" seen from the front)
        out.append(path("M150 186 L106 262 L86 262 L84 200 L104 186 Z", shade(j2, -0.1)))
        out.append(path("M106 186 L160 262 L176 262 L172 196 L152 186 Z", j2))
        out.append(stroke("M106 186 L160 262", LINE, SW))
    elif kind == "racing":              # racing jacket: high collar and a side stripe
        out.append(path("M104 184 L152 184 L156 200 L128 206 L100 200 Z", j2))
        out.append(path("M60 214 L74 206 L94 262 L78 262 Z", a.get("stripe", "#ff2e88"), True, 1.0, 2.2))
        out.append(path("M196 214 L182 206 L162 262 L178 262 Z", a.get("stripe", "#ff2e88"), True, 1.0, 2.2))
    if a.get("towel"):                  # towel around the neck
        out.append(path("M92 190 C100 206 156 206 164 190 L170 200 C156 220 100 220 86 200 Z", a["towel"]))
        out.append(path("M150 206 L162 236 L150 240 L142 210 Z", a["towel"]))
    if a.get("choker"):
        out.append(path("M112 176 L144 176 L144 182 L112 182 Z", LINE, False))
    return out


# ---------------------------------------------------------------- head and face

HEAD = "M90 108 C90 66 166 66 166 108 C166 142 152 166 128 168 C104 166 90 142 90 108 Z"


def head(a):
    s = a["skin"]
    sd = shade(s, -0.22)
    out = [path("M112 150 L144 150 L146 192 C134 198 122 198 110 192 Z", sd)]       # neck
    out.append(path("M110 170 C120 178 136 178 146 170 L146 182 C134 188 122 188 110 182 Z", shade(s, -0.35), False))
    out.append(ell(90, 114, 7.5, 11, s))                                              # ears
    out.append(ell(166, 114, 7.5, 11, sd))
    out.append(path(HEAD, s))
    out.append('<defs><clipPath id="hc"><path d="%s"/></clipPath></defs>' % HEAD)
    out.append('<g clip-path="url(#hc)">' + path("M144 60 C176 90 170 150 128 172 L170 172 L170 60 Z", sd, False, 0.55) + '</g>')
    return out


def face(a):
    s = a["skin"]
    fem = a["g"] == "f"
    out = []
    if a.get("glasses") == "shades":
        out.append(path("M100 106 C100 98 124 98 124 106 C124 120 102 122 100 106 Z", "#14171f", True, 1.0, 2.6))
        out.append(path("M132 106 C132 98 156 98 156 106 C156 122 134 120 132 106 Z", "#14171f", True, 1.0, 2.6))
        out.append(stroke("M124 104 L132 104", LINE, 3.0))
        out.append(stroke("M104 104 L114 102", "#8a93a8", 2.4, 0.9))
        out.append(stroke("M136 104 L146 102", "#8a93a8", 2.4, 0.9))
    elif a.get("glasses") == "aviator":
        out.append(path("M98 104 L124 104 L122 118 C118 124 104 124 100 118 Z", "#3b2a1a", True, 0.92, 2.4))
        out.append(path("M132 104 L158 104 L156 118 C152 124 138 124 134 118 Z", "#3b2a1a", True, 0.92, 2.4))
        out.append(stroke("M124 106 L132 106 M96 104 L160 104", "#cf8a4c", 2.0))
    else:
        ey = 112
        rx, ry = (4.6, 5.8) if fem else (4.0, 5.0)
        out.append(ell(113, ey, rx, ry, a.get("eyes", "#1d1410"), False))
        out.append(ell(143, ey, rx, ry, a.get("eyes", "#1d1410"), False))
        out.append(ell(114.5, ey - 2, 1.5, 1.7, "#ffffff", False))
        out.append(ell(144.5, ey - 2, 1.5, 1.7, "#ffffff", False))
        if fem:
            out.append(stroke("M106 107 Q113 102 120 107 L123 104", LINE, 2.2))
            out.append(stroke("M136 107 Q143 102 150 107 L153 104", LINE, 2.2))
            out.append(ell(106, 130, 7, 4, "#ff6f8f", False, 0.28))
            out.append(ell(150, 130, 7, 4, "#ff6f8f", False, 0.28))
        bw = 2.4 if fem else 4.2
        bcol = a.get("brow", a.get("hair", LINE))
        out.append(stroke("M104 %s Q113 %s 121 %s" % (f(100 if fem else 101), f(96 if fem else 98), f(100)), shade(bcol, -0.3), bw))
        out.append(stroke("M135 100 Q143 %s 152 %s" % (f(96 if fem else 98), f(100 if fem else 101)), shade(bcol, -0.3), bw))
        if a.get("frown"):
            out[-2] = stroke("M104 98 L121 103", shade(bcol, -0.3), bw)
            out[-1] = stroke("M135 103 L152 98", shade(bcol, -0.3), bw)
    out.append(stroke("M129 118 Q125 128 127 132 L132 132", shade(s, -0.4), 2.2))                   # nose
    if a.get("mustache"):
        out.append(path("M112 140 C120 134 136 134 144 140 C138 144 132 142 128 140 C124 142 118 144 112 140 Z",
                        a["mustache"], True, 1.0, 2.0))
    if a.get("beard"):
        out.append(path("M98 128 C100 156 112 168 128 168 C144 168 156 156 158 128 C152 146 140 150 128 150 C116 150 104 146 98 128 Z",
                        a["beard"], False, 0.85))
    if fem:
        out.append(path("M119 143 Q128 149 137 143 Q128 152 119 143 Z", a.get("lips", "#c8202f"), False, 0.9))
    elif a.get("smirk"):
        out.append(stroke("M119 145 Q130 148 138 141", shade(s, -0.5), 2.4))
    else:
        out.append(stroke("M120 145 Q128 149 136 145", shade(s, -0.5), 2.4))
    if a.get("earring"):
        out.append('<circle cx="90" cy="128" r="5" fill="none" stroke="%s" stroke-width="2.4"/>' % a["earring"])
        out.append('<circle cx="166" cy="128" r="5" fill="none" stroke="%s" stroke-width="2.4"/>' % a["earring"])
    return out


# ---------------------------------------------------------------- hair (back layer + front layer)

def hair_back(a):
    h = a["hair"]
    st = a["hair_style"]
    if st == "bob":
        return [path("M84 104 C80 54 176 54 172 104 L176 160 C160 170 148 164 146 150 L110 150 C108 164 96 170 80 160 Z", shade(h, -0.15))]
    if st == "long":
        return [path("M86 100 C80 48 176 48 170 100 C178 150 188 196 196 236 C170 246 156 226 150 200 L106 200 C100 226 86 246 60 236 C68 196 78 150 86 100 Z",
                     shade(h, -0.15))]
    if st == "straight":
        return [path("M86 98 C84 52 172 52 170 98 L184 238 C164 244 152 232 148 210 L108 210 C104 232 92 244 72 238 Z", shade(h, -0.15))]
    if st == "ponytail":
        return [path("M150 76 C196 70 214 110 204 170 C196 196 178 202 172 186 C188 160 184 112 160 98 Z", shade(h, -0.1))]
    if st == "bun":
        return [ell(128, 52, 24, 20, shade(h, -0.08)), stroke("M148 34 L170 22", "#f5cc5a", 4.0), ell(172, 21, 4, 4, "#c8202f", True, 1.0, 1.8)]
    return []


def hair_front(a):
    h = a["hair"]
    hl = shade(h, 0.35)
    st = a["hair_style"]
    out = []
    if st == "spiky":
        out.append(path("M86 112 C82 70 92 52 104 50 L108 38 L118 48 L126 32 L134 47 L146 36 L150 52 L164 46 L162 62 C172 74 172 96 170 112 "
                        "C164 92 158 84 146 82 C132 90 112 90 98 84 C92 92 90 102 86 112 Z", h))
        out.append(stroke("M114 58 L120 50 M134 56 L142 46", hl, 2.6))
    elif st == "pompadour":             # yankii regent: slicked sides + a big roll swept forward over the forehead
        out.append(path("M88 110 C86 74 104 60 128 60 C152 60 170 74 168 110 C162 92 156 84 146 82 C130 86 110 86 98 82 C94 90 90 100 88 110 Z", h))
        out.append(path("M92 84 C84 62 100 40 128 38 C158 36 178 50 176 66 C174 80 160 82 148 76 C132 70 110 72 96 86 Z", h))
        out.append(stroke("M104 56 C118 46 144 44 164 52 M100 68 C116 58 142 56 160 64", hl, 2.6))
        out.append(stroke("M92 100 C94 90 98 84 104 80 M164 100 C162 90 158 84 152 80", hl, 2.0, 0.7))
    elif st == "short_gray":
        out.append(path("M88 108 C86 70 104 56 128 56 C152 56 170 70 168 108 C164 90 154 80 140 78 C124 84 108 82 98 80 C92 88 90 98 88 108 Z", h))
        out.append(stroke("M108 66 C120 60 140 60 150 66", hl, 2.4))
    elif st == "buzz":
        out.append(path("M90 100 C90 66 112 58 128 58 C144 58 166 66 166 100 C160 84 148 76 128 76 C108 76 96 84 90 100 Z", h, True, 0.95))
    elif st == "bob":
        out.append(path("M88 108 C86 64 106 54 128 54 C150 54 170 64 168 108 C164 100 160 94 156 90 L150 100 L142 88 L134 98 L126 86 "
                        "L118 98 L110 88 L102 100 L98 92 C94 96 90 102 88 108 Z", h))
        out.append(stroke("M108 64 C120 58 138 58 150 64", hl, 2.4))
    elif st == "long":
        out.append(path("M88 110 C84 64 106 52 130 52 C156 52 172 66 168 110 C162 86 150 74 134 70 C126 86 108 94 92 98 C90 102 89 106 88 110 Z", h))
        out.append(stroke("M140 62 C152 66 160 76 164 88", hl, 2.4))
    elif st == "straight":
        out.append(path("M88 112 C84 62 108 52 128 52 C148 52 172 62 168 112 C166 96 162 86 156 80 L128 74 L100 80 C94 88 90 100 88 112 Z", h))
        out.append(stroke("M128 54 L128 74", shade(h, -0.25), 2.0))
        out.append(stroke("M108 62 C116 58 122 58 126 60 M132 60 C138 58 146 58 152 62", hl, 2.4))
    elif st == "ponytail":
        out.append(path("M88 110 C84 66 106 54 128 54 C150 54 172 66 168 110 C162 90 150 80 136 78 C122 84 106 86 96 84 C92 92 90 100 88 110 Z", h))
    elif st == "bun":
        out.append(path("M88 108 C86 64 106 56 128 56 C150 56 170 64 168 108 C164 88 152 78 128 76 C104 78 92 88 88 108 Z", h))
        out.append(path("M90 104 C86 120 88 136 94 146 C96 132 96 118 98 106 Z", h, True, 1.0, 2.2))
        out.append(path("M166 104 C170 120 168 136 162 146 C160 132 160 118 158 106 Z", h, True, 1.0, 2.2))
    elif st == "short_tuft":
        out.append(path("M88 112 C86 84 96 70 108 66 L104 56 L116 62 L118 52 L128 60 L130 50 L140 60 L150 56 L148 66 C160 72 170 86 168 112 "
                        "C164 96 156 88 146 86 C132 92 112 92 100 88 C94 94 90 102 88 112 Z", h))
    return out


def headwear(a):
    w = a.get("headwear")
    out = []
    if w == "hachimaki":
        col = a.get("band", "#f1e8d2")
        out.append(path("M88 90 C104 82 152 82 168 90 L168 102 C152 94 104 94 88 102 Z", col))
        out.append(path("M166 92 L190 80 L186 96 Z", col, True, 1.0, 2.4))
        out.append(path("M166 98 L194 104 L182 112 Z", col, True, 1.0, 2.4))
        out.append(ell(128, 91, 5, 5, a.get("band_dot", "#f5cc5a"), True, 1.0, 1.8))
    elif w == "cap":
        col = a.get("cap", "#c8202f")
        out.append(path("M86 98 C84 50 172 50 170 98 Z", col))
        out.append(path("M84 96 C104 88 152 88 172 96 C190 98 204 104 206 110 C182 108 168 104 150 104 C120 102 100 104 84 108 Z", shade(col, -0.25)))
        out.append(ell(128, 74, 9, 9, "#f5cc5a", True, 1.0, 2.0))
        out.append(stroke("M128 52 L128 66", shade(col, -0.3), 2.0))
    elif w == "cap_back":
        col = a.get("cap", "#21e6ff")
        out.append(path("M88 96 C86 54 170 54 168 96 Z", col))
        out.append(path("M150 64 C164 56 180 58 184 66 C176 70 166 72 156 72 Z", shade(col, -0.25)))
        out.append(path("M100 96 L156 96 L156 88 C140 84 116 84 100 88 Z", shade(col, -0.35), False))
    elif w == "bandana":
        col = a.get("band", "#5a0f22")
        out.append(path("M86 100 C82 52 174 52 170 100 C150 90 106 90 86 100 Z", col))
        for x, y in ((106, 72), (128, 64), (150, 72), (118, 86), (140, 86)):
            out.append(ell(x, y, 3, 3, "#f1e8d2", False, 0.8))
        out.append(path("M166 92 L192 104 L178 118 L172 104 Z", col, True, 1.0, 2.4))
        out.append(path("M168 98 L186 126 L170 128 Z", shade(col, -0.2), True, 1.0, 2.4))
    if a.get("shades_up"):
        out.append(path("M102 70 C102 64 124 64 124 70 C124 78 104 80 102 70 Z", "#14171f", True, 1.0, 2.4))
        out.append(path("M132 70 C132 64 154 64 154 70 C154 80 134 78 132 70 Z", "#14171f", True, 1.0, 2.4))
        out.append(stroke("M124 68 L132 68", LINE, 2.6))
    return out


# ---------------------------------------------------------------- the 12 avatars

SKIN = {"light": "#f2c9a8", "fair": "#e8b58e", "medium": "#c98d62", "tan": "#a86c45", "deep": "#7a4a2e"}
AVATARS = [
    # ---- male
    {"id": "av_m01", "g": "m", "bg": "#14234a", "glow": "#21e6ff", "pattern": "seigaiha", "skin": SKIN["fair"], "hair": "#17120f",
     "hair_style": "spiky", "headwear": "hachimaki", "body": "happi", "jacket": "#0b1222", "trim": "#f1e8d2", "smirk": True},
    {"id": "av_m02", "g": "m", "bg": "#2a120c", "glow": "#f5cc5a", "pattern": "kikko", "skin": SKIN["light"], "hair": "#1b1b22",
     "hair_style": "pompadour", "glasses": "shades", "body": "jacket", "jacket": "#16161c", "trim": "#8a5a12", "shirt": "#f5cc5a", "smirk": True},
    {"id": "av_m03", "g": "m", "bg": "#1b2233", "glow": "#ff2e88", "pattern": "ichimatsu", "skin": SKIN["medium"], "hair": "#2b1d14",
     "hair_style": "buzz", "headwear": "cap", "cap": "#c8202f", "body": "jacket", "jacket": "#2f4f7a", "trim": "#3c6496", "shirt": "#e9eef5",
     "beard": "#2b1d14"},
    {"id": "av_m04", "g": "m", "bg": "#2f3b26", "glow": "#ffb347", "pattern": "asanoha", "skin": SKIN["fair"], "hair": "#9aa3b0",
     "hair_style": "short_gray", "body": "tsunagi", "jacket": "#3f6b3a", "trim": "#4f8048", "towel": "#e9eef5", "mustache": "#8a8f99",
     "frown": True},
    {"id": "av_m05", "g": "m", "bg": "#5a0f22", "glow": "#ff2e88", "pattern": "waves", "skin": SKIN["tan"], "hair": "#120d0b",
     "hair_style": "buzz", "headwear": "bandana", "band": "#14234a", "body": "hoodie", "jacket": "#1a1a20", "trim": "#e9eef5",
     "beard": "#120d0b", "smirk": True},
    {"id": "av_m06", "g": "m", "bg": "#0b1222", "glow": "#f5cc5a", "pattern": "sakura", "skin": SKIN["deep"], "hair": "#0d0a09",
     "hair_style": "buzz", "glasses": "aviator", "body": "jacket", "jacket": "#5b3420", "trim": "#7a4a2e", "shirt": "#1b2233",
     "beard": "#0d0a09"},
    # ---- female
    {"id": "av_f01", "g": "f", "bg": "#14234a", "glow": "#ff2e88", "pattern": "sakura", "skin": SKIN["light"], "hair": "#15100e",
     "hair_style": "ponytail", "headwear": "hachimaki", "band": "#ff2e88", "band_dot": "#f1e8d2", "body": "happi", "jacket": "#5a0f22",
     "trim": "#f1e8d2"},
    {"id": "av_f02", "g": "f", "bg": "#2a120c", "glow": "#21e6ff", "pattern": "ichimatsu", "skin": SKIN["fair"], "hair": "#3a2318",
     "hair_style": "bob", "body": "racing", "jacket": "#e9eef5", "trim": "#c8cfdc", "stripe": "#ff2e88", "choker": True, "lips": "#b0233a"},
    {"id": "av_f03", "g": "f", "bg": "#5a0f22", "glow": "#f5cc5a", "pattern": "seigaiha", "skin": SKIN["medium"], "hair": "#7a2a14",
     "hair_style": "long", "shades_up": True, "body": "jacket", "jacket": "#a8343f", "trim": "#c8202f", "shirt": "#14171f", "lips": "#8e1c2c"},
    {"id": "av_f04", "g": "f", "bg": "#1b2233", "glow": "#ffb347", "pattern": "kikko", "skin": SKIN["tan"], "hair": "#140f0c",
     "hair_style": "short_tuft", "headwear": "cap_back", "cap": "#21a7c4", "body": "tsunagi", "jacket": "#d9661f", "trim": "#f08a3c",
     "earring": "#f5cc5a", "lips": "#8e2a2a"},
    {"id": "av_f05", "g": "f", "bg": "#0b1222", "glow": "#ff2e88", "pattern": "asanoha", "skin": SKIN["light"], "hair": "#0f0c10",
     "hair_style": "bun", "body": "kimono", "jacket": "#14234a", "trim": "#f5cc5a", "lips": "#c8202f"},
    {"id": "av_f06", "g": "f", "bg": "#2f2440", "glow": "#21e6ff", "pattern": "waves", "skin": SKIN["deep"], "hair": "#e8d27a",
     "hair_style": "straight", "glasses": "shades", "body": "hoodie", "jacket": "#ff2e88", "trim": "#f1e8d2", "lips": "#7a1c2c"},
]


def svg(a):
    parts = background(a)
    parts += hair_back(a)
    parts += body(a)
    parts += head(a)
    parts += face(a)
    parts += hair_front(a)
    parts += headwear(a)
    head_ = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">\n'
             '  <!-- Chrome Dynasty player avatar "%s" (%s), T-485, generated by tools/gen_avatars_t485.py: placeholder art -->\n'
             % (a["id"], "female" if a["g"] == "f" else "male"))
    return head_ + "\n".join("  " + p for p in parts) + "\n</svg>\n"


def main():
    out = OUT
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    os.makedirs(out, exist_ok=True)
    for a in AVATARS:
        with open(os.path.join(out, a["id"] + ".svg"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(svg(a))
    print("AVATARS_T485 %d arquivos em %s" % (len(AVATARS), out))


if __name__ == "__main__":
    main()
