"""T-348: the modules of the cab interior kit (sober factory look; the game paints each region).

Each builder returns (parts, occluders, meta). Parts are joined into one object; occluders are only there while the
ambient occlusion is baked (the dash under the instrument cowl, the wall behind the door handle, the floor under the
seat) and are never exported. Godot coordinates (see t348_geo). Sizes in metres; frames documented per module and
mirrored in game/scripts/road3d/cockpit/cockpit_props.gd.
"""
from __future__ import annotations

import math

from . import t348_geo as G

# CockpitDials (game): face 1024x384 px = 0.56 x 0.21 m; dial centres in px.
FACE_PX = (1024.0, 384.0)
FACE_M = (0.56, 0.21)
DIALS = {"speed": ((300, 200), 150), "tacho": ((724, 200), 150), "fuel": ((70, 112), 56), "temp": ((70, 282), 56),
         "turbo": ((954, 112), 56), "air": ((954, 282), 56)}


def _face(px, py):
    return ((px / FACE_PX[0] - 0.5) * FACE_M[0], -(py / FACE_PX[1] - 0.5) * FACE_M[1])


def _ctx(name, size, loc, rot=(0, 0, 0)):
    return G.rbox("CTX_" + name, size, loc, "ctx", bevel=0.0, rot=rot)


# ---------------------------------------------------------------- instrument cowl (frame = dial face, +z to the eye)
def cowl():
    """Binnacle: trim fascia with holes, a deep tube in front of each big dial (chrome lip), slim hood, cheeks."""
    P = []
    plate = G.rbox("cowl_plate", (0.61, 0.226, 0.012), (0, -0.002, 0.008), "trim", bevel=0.004, seg=2)
    holes = []
    for k, ((px, py), rpx) in DIALS.items():
        x, y = _face(px, py)
        r = rpx / FACE_PX[1] * FACE_M[1] + 0.0025
        holes.append((k, x, y, r))
        G.cut(plate, G.cyl("hole_" + k, r, 0.06, (x, y, 0.008), "ctx", seg=40 if r > 0.05 else 24))
    G.cut(plate, G.rbox("hole_mid", (0.062, 0.196, 0.06), (0, -0.004, 0.008), "ctx", bevel=0.006))
    P.append(plate)
    for k, x, y, r in holes:
        if r > 0.05:                                    # deep tube with a chrome lip (the sun stays off the dial)
            tube = G.cyl("tube_" + k, r + 0.011, 0.034, (x, y, 0.029), "dash_top", seg=40)
            G.cut(tube, G.cyl("tube_in_" + k, r + 0.002, 0.06, (x, y, 0.029), "ctx", seg=40))
            P.append(tube)
            P.append(G.torus("lip_" + k, r + 0.0065, 0.0032, (x, y, 0.046), "chrome", seg=40, tseg=6))
        else:
            P.append(G.torus("bezel_" + k, r + 0.0015, 0.0024, (x, y, 0.0145), "chrome", seg=24, tseg=6))
    P.append(G.rbox("hood", (0.66, 0.024, 0.12), (0, 0.118, 0.04), "dash_top", bevel=0.011, seg=3, rot=(-10, 0, 0)))
    for s in (-1, 1):
        P.append(G.rbox("cheek%d" % s, (0.03, 0.235, 0.11), (s * 0.322, 0.0, 0.018), "dash_top", bevel=0.012, seg=3))
    P.append(G.rbox("housing", (0.64, 0.25, 0.10), (0, -0.005, -0.052), "dash_top", bevel=0.03, seg=3))
    P.append(G.rbox("lip", (0.63, 0.02, 0.045), (0, -0.124, 0.012), "dash_top", bevel=0.008, seg=2))
    occ = [_ctx("face", (0.6, 0.24, 0.002), (0, 0, -0.001)), _ctx("dash", (1.2, 0.002, 0.8), (0, -0.16, 0.0))]
    meta = {"frame": "face", "holes": [[k, round(x, 4), round(y, 4), round(r, 4)] for k, x, y, r in holes]}
    return P, occ, meta


# ---------------------------------------------------------------- centre stack "wing" (back plane z = 0, +z to the eye)
def stack():
    """Raised panel beside the binnacle, turned to the driver (like the reference cabs): multimedia screen, side vents,
    radio strip, two rows of rocker switches, climate knobs; the housing behind sinks into the dash."""
    P = []
    P.append(G.rbox("bezel", (0.36, 0.40, 0.03), (0, 0, 0.015), "trim", bevel=0.009, seg=2))
    P.append(G.rbox("housing", (0.38, 0.42, 0.14), (0, -0.01, -0.07), "dash_top", bevel=0.03, seg=3))
    P.append(G.rbox("scr_frame", (0.21, 0.13, 0.014), (0, 0.12, 0.034), "rubber", bevel=0.005, seg=2))
    P.append(G.rect_decal("screen", (0, 0.12, 0.0415), 0.196, 0.116, "screen"))
    for s in (-1, 1):
        x = s * 0.145
        P.append(G.rbox("vback%d" % s, (0.05, 0.12, 0.006), (x, 0.12, 0.031), "rubber", bevel=0.004, seg=1))
        for k in range(6):
            P.append(G.rbox("slat%d_%d" % (s, k), (0.046, 0.003, 0.016), (x, 0.073 + k * 0.019, 0.04), "rubber",
                            bevel=0.001, seg=1, rot=(-15, 0, 0)))
        P.append(G.rbox("tab%d" % s, (0.008, 0.012, 0.01), (x, 0.12, 0.048), "chrome", bevel=0.002, seg=1))
    P.append(G.rbox("radio", (0.25, 0.05, 0.02), (0, 0.025, 0.036), "rubber", bevel=0.004, seg=2))
    P.append(G.rect_decal("radio_face", (0, 0.025, 0.0465), 0.24, 0.044, "radio"))
    for row, y in enumerate((-0.035, -0.083)):
        for k in range(6):
            x = -0.125 + k * 0.05
            P.append(G.rbox("rocker%d_%d" % (row, k), (0.04, 0.036, 0.012), (x, y, 0.036), "rubber", bevel=0.003, seg=1,
                            rot=(8 if (k + row) % 2 else -8, 0, 0)))
            cell = "hazard" if (row == 1 and k == 2) else "sw_%d" % ((k + row * 3) % 6)
            P.append(G.rect_decal("rocker_icon%d_%d" % (row, k), (x, y, 0.0435), 0.032, 0.028, cell))
    for k, cell in enumerate(("knob_fan", "knob_temp", "knob_air")):
        x = -0.095 + k * 0.095
        P.append(G.cyl("knob%d" % k, 0.021, 0.018, (x, -0.145, 0.039), "rubber", seg=24, bevel=0.002))
        P.append(G.disc_decal("knobtop%d" % k, (x, -0.145, 0.0485), 0.019, cell))
    occ = [_ctx("wall", (0.9, 0.9, 0.002), (0, 0, -0.15))]
    return P, occ, {"frame": "stack", "size": [0.36, 0.40, 0.06]}


# ---------------------------------------------------------------- round side vent (+z to the cab)
def vent_round():
    P = [G.cyl("cup", 0.046, 0.03, (0, 0, -0.006), "rubber", seg=28),
         G.torus("ring", 0.05, 0.0075, (0, 0, 0.009), "trim", seg=32, tseg=8)]
    for k in range(4):
        P.append(G.rbox("vane%d" % k, (0.085, 0.003, 0.016), (0, -0.027 + k * 0.018, 0.004), "rubber", bevel=0.001,
                        seg=1, rot=(-20, 0, 0)))
    P.append(G.cyl("knob", 0.009, 0.014, (0, 0, 0.012), "trim", seg=14))
    return P, [_ctx("wall", (0.3, 0.3, 0.002), (0, 0, -0.022))], {"frame": "vent", "r": 0.058}


# ---------------------------------------------------------------- right door hardware (wall x = 0, cab at -x)
def door_hw():
    P = [G.rbox("armrest", (0.078, 0.046, 0.42), (-0.039, -0.023, 0.0), "door_insert", bevel=0.019, seg=3),
         G.rbox("arm_under", (0.04, 0.10, 0.37), (-0.02, -0.09, 0.0), "door", bevel=0.012, seg=2),
         G.tube("pull", [(0.0, 0.03, -0.27), (-0.035, 0.052, -0.29), (-0.042, 0.058, -0.35), (-0.035, 0.052, -0.41),
                         (0.0, 0.03, -0.43)], 0.011, "door", seg=10),
         G.rbox("sw_pod", (0.052, 0.02, 0.10), (-0.04, 0.009, 0.10), "rubber", bevel=0.006, seg=2, rot=(0, 0, 0)),
         G.rect_decal("sw_icons", (-0.04, 0.0195, 0.10), 0.046, 0.09, "doorsw", normal="y"),
         G.rbox("rel_recess", (0.012, 0.05, 0.11), (-0.004, 0.15, -0.43), "rubber", bevel=0.004, seg=1),
         G.rbox("rel_lever", (0.012, 0.016, 0.075), (-0.012, 0.15, -0.425), "chrome", bevel=0.004, seg=2)]
    return P, [_ctx("wall", (0.002, 0.8, 1.0), (0.001, 0, -0.1))], {"frame": "door_r", "len": 0.43}


def door_pocket():
    bin_ = G.rbox("bin", (0.06, 0.15, 0.46), (-0.03, -0.075, -0.23), "door", bevel=0.012, seg=2)
    G.cut(bin_, G.rbox("bin_cut", (0.042, 0.16, 0.43), (-0.032, -0.05, -0.23), "ctx", bevel=0.008))
    return [bin_], [_ctx("wall", (0.002, 0.5, 0.8), (0.001, -0.1, -0.23))], {"frame": "door_r"}


def speaker():
    P = [G.cyl("cup", 0.074, 0.012, (0, 0, -0.004), "rubber", seg=32),
         G.torus("ring", 0.073, 0.0055, (0, 0, 0.003), "door", seg=36, tseg=6),
         G.disc_decal("grille", (0, 0, 0.0035), 0.069, "speaker", seg=24)]
    return P, [_ctx("wall", (0.3, 0.3, 0.002), (0, 0, -0.011))], {"frame": "speaker", "r": 0.08}


# ---------------------------------------------------------------- seat (origin = floor under its centre, faces -z)
def seat():
    P = [G.rbox("pedestal", (0.34, 0.18, 0.34), (0, 0.09, 0.02), "metal", bevel=0.012, seg=2)]
    for k, y in enumerate((0.195, 0.228, 0.261)):
        P.append(G.rbox("bellow%d" % k, (0.37, 0.03, 0.37), (0, y, 0.02), "rubber", bevel=0.013, seg=2))
    P.append(G.rbox("frame", (0.48, 0.03, 0.46), (0, 0.295, 0.0), "metal", bevel=0.008, seg=1))
    cush = G.rbox("cushion", (0.30, 0.10, 0.46), (0, 0.365, 0.0), "seat", bevel=0.03, seg=3)
    for z in (-0.075, 0.095):
        G.cut(cush, G.rbox("cgroove", (0.32, 0.03, 0.007), (0, 0.42, z), "ctx", bevel=0.0))
    P.append(cush)
    for s in (-1, 1):
        P.append(G.rbox("bolster%d" % s, (0.10, 0.13, 0.48), (s * 0.20, 0.375, 0.0), "seat_side", bevel=0.045, seg=3))
    P.append(G.rbox("roll", (0.50, 0.08, 0.08), (0, 0.345, -0.225), "seat_side", bevel=0.038, seg=3))
    # backrest (leans back 12 degrees about its foot)
    back = []
    bc = G.rbox("back_c", (0.30, 0.62, 0.10), (0, 0.33, 0.0), "seat", bevel=0.03, seg=3)
    for y in (0.20, 0.44):
        G.cut(bc, G.rbox("bgroove", (0.32, 0.007, 0.03), (0, y, 0.05), "ctx", bevel=0.0))
    back.append(bc)
    for s in (-1, 1):
        back.append(G.rbox("bbol%d" % s, (0.10, 0.64, 0.14), (s * 0.20, 0.33, 0.012), "seat_side", bevel=0.045, seg=3))
    back.append(G.rbox("head", (0.27, 0.16, 0.10), (0, 0.775, 0.0), "seat", bevel=0.045, seg=3))
    for s in (-1, 1):
        back.append(G.cyl("post%d" % s, 0.0065, 0.07, (s * 0.08, 0.675, 0.0), "chrome", axis="y", seg=10))
    from mathutils import Matrix
    lean = Matrix.Translation((0, 0.40, 0.235)) @ Matrix.Rotation(math.radians(-12), 4, "X")
    for o in back:
        o.matrix_basis = lean @ o.matrix_basis
    P += back
    P.append(G.rbox("armrest", (0.06, 0.06, 0.30), (0.272, 0.56, 0.0), "seat_side", bevel=0.025, seg=3))
    P.append(G.tube("belt", [(-0.27, 1.12, 0.36), (-0.275, 0.85, 0.30), (-0.278, 0.56, 0.20), (-0.27, 0.43, 0.08)],
                    0.006, "rubber", seg=6))
    P.append(G.rbox("buckle", (0.03, 0.065, 0.022), (0.175, 0.45, 0.17), "metal", bevel=0.006, seg=1, rot=(-20, 0, 0)))
    P.append(G.cyl("lever", 0.008, 0.12, (-0.20, 0.27, -0.24), "rubber", axis="x", seg=8))
    return P, [_ctx("floor", (1.6, 0.002, 1.6), (0, -0.001, 0))], {"frame": "seat", "h": 1.0}


# ---------------------------------------------------------------- sun visor (hinge along x, hangs along -y; face +z)
def visor():
    P = [G.rbox("panel", (0.44, 0.19, 0.024), (0, -0.103, 0), "liner", bevel=0.011, seg=3),
         G.rbox("pad", (0.40, 0.15, 0.028), (0, -0.103, 0), "liner", bevel=0.012, seg=2),
         G.cyl("rod", 0.0075, 0.47, (0, 0, 0), "rubber", axis="x", seg=10),
         G.rbox("pivot", (0.03, 0.03, 0.03), (-0.235, 0.0, 0.0), "rubber", bevel=0.006, seg=1),
         G.rbox("clip", (0.022, 0.022, 0.022), (0.235, 0.0, 0.0), "rubber", bevel=0.005, seg=1),
         G.rbox("strap", (0.30, 0.018, 0.004), (0.0, -0.075, 0.0155), "rubber", bevel=0.001, seg=1),
         G.rect_decal("card", (0.09, -0.11, 0.0158), 0.12, 0.08, "card"),
         G.rect_decal("label", (-0.13, -0.10, 0.0158), 0.07, 0.07, "visor_label")]
    return P, [], {"frame": "visor", "h": 0.19}


# ---------------------------------------------------------------- interior mirror (origin = ceiling mount; glass +z)
def mirror_in():
    P = [G.rbox("mount", (0.045, 0.02, 0.055), (0, -0.01, 0), "rubber", bevel=0.006, seg=1),
         G.tube("stem", [(0, -0.015, 0), (0, -0.05, 0.006), (0, -0.075, 0.012)], 0.0065, "rubber", seg=8),
         G.rbox("body", (0.25, 0.075, 0.03), (0, -0.105, 0.012), "rubber", bevel=0.013, seg=3),
         G.decal("glass", [(-0.117, -0.135, 0.0275), (0.117, -0.135, 0.0275), (0.117, -0.075, 0.0275),
                           (-0.117, -0.075, 0.0275)], "plain_dark", key="mirror_in")]
    for d, uv in zip(P[-1].data.uv_layers[0].data, [(0, 0), (1, 0), (1, 1), (0, 1)]):
        d.uv = uv                                   # the mirror shader wants the whole 0..1 square
    return P, [_ctx("ceil", (0.6, 0.002, 0.6), (0, 0.001, 0))], {"frame": "mirror_in", "glass_y": -0.105}


def charm():
    """Omamori (traffic-safety amulet) on a gold cord; origin = where it hangs (it swings in the game)."""
    P = [G.tube("cord", [(0, 0, 0), (0.004, -0.03, 0), (0.0, -0.055, 0.0)], 0.0013, "gold", seg=5),
         G.sphere("knot", 0.0045, (0, -0.058, 0), "gold", seg=8, rings=5)]
    body = G.rbox("pouch", (0.034, 0.054, 0.007), (0, -0.09, 0), "atlas", bevel=0.003, seg=1)
    P.append(G.solid(body, "c_red"))
    P.append(G.rect_decal("front", (0, -0.09, 0.0037), 0.032, 0.052, "omamori"))
    return P, [], {"frame": "charm", "len": 0.12}


# ---------------------------------------------------------------- things on the dash top (origin = bottom centre)
def tissue():
    box = G.rbox("box", (0.23, 0.062, 0.115), (0, 0.031, 0), "door_insert", bevel=0.008, seg=2)
    P = [box, G.rect_decal("top", (0, 0.0625, 0), 0.20, 0.09, "tissue", normal="y")]
    puff = G.sphere("puff", 0.05, (0.0, 0.075, 0.0), "atlas", scale=(1.25, 0.55, 0.55), seg=12, rings=6)
    import random
    rnd = random.Random(348)
    for v in puff.data.vertices:
        v.co.x += rnd.uniform(-0.012, 0.012)
        v.co.y += rnd.uniform(-0.01, 0.014)
        v.co.z += rnd.uniform(-0.008, 0.008)
    P.append(G.solid(puff, "c_white"))
    return P, [_ctx("floor", (0.6, 0.002, 0.6), (0, -0.001, 0))], {"frame": "flat"}


def clipboard():
    board = G.solid(G.rbox("board", (0.23, 0.006, 0.32), (0, 0.003, 0), "atlas", bevel=0.002, seg=1), "c_board")
    P = [board, G.rect_decal("paper", (0, 0.0068, 0.012), 0.21, 0.285, "paper", normal="y"),
         G.rbox("clip", (0.09, 0.012, 0.03), (0, 0.011, -0.145), "chrome", bevel=0.004, seg=1)]
    return P, [_ctx("floor", (0.6, 0.002, 0.6), (0, -0.001, 0))], {"frame": "flat"}


def phone():
    P = [G.cyl("cup", 0.034, 0.012, (0, 0.006, 0), "rubber", axis="y", seg=20, r2=0.028),
         G.tube("arm", [(0, 0.012, 0), (0, 0.06, 0.012), (0, 0.10, 0.03)], 0.0065, "rubber", seg=8),
         G.sphere("ball", 0.011, (0, 0.105, 0.034), "rubber", seg=10, rings=6)]
    cradle = [G.rbox("cradle", (0.086, 0.165, 0.014), (0, 0.0, 0.0), "rubber", bevel=0.008, seg=2),
              G.rect_decal("screen", (0, 0.0, 0.0072), 0.072, 0.148, "phone")]
    from mathutils import Matrix
    m = Matrix.Translation((0, 0.17, 0.045)) @ Matrix.Rotation(math.radians(-14), 4, "X")
    for o in cradle:
        o.matrix_basis = m @ o.matrix_basis
    return P + cradle, [_ctx("floor", (0.5, 0.002, 0.5), (0, -0.001, 0))], {"frame": "flat"}


def cup():
    P = [G.torus("holder", 0.036, 0.006, (0, 0.045, 0), "rubber", axis="y", seg=24, tseg=6),
         G.rbox("bracket", (0.02, 0.05, 0.03), (0, 0.025, -0.04), "rubber", bevel=0.005, seg=1)]
    can = G.cyl("can", 0.026, 0.105, (0, 0.0575, 0), "atlas", axis="y", seg=20)
    can["atlas"] = True
    me = can.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uvl = me.uv_layers[0].data
    for p in me.polygons:
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co   # local (before the axis rotation): z along the can
            if abs(p.normal.z) > 0.7:
                uvl[li].uv = G.cell_uv("c_grey", 0.5, 0.5)
            else:
                a = 1.0 - (math.atan2(co.y, co.x) / math.tau) % 1.0      # reads left to right from outside
                uvl[li].uv = G.cell_uv("can", a, 0.5 - co.z / 0.105)
    P.append(can)
    return P, [_ctx("floor", (0.4, 0.002, 0.4), (0, -0.001, 0))], {"frame": "flat"}


def grab():
    """Grab handle on the A-pillar (origin = mount centre, handle along y, sticks out along +z)."""
    P = [G.tube("bar", [(0, -0.15, 0.0), (0, -0.14, 0.035), (0, -0.10, 0.046), (0, 0.10, 0.046), (0, 0.14, 0.035),
                        (0, 0.15, 0.0)], 0.0125, "dash", seg=10)]
    for s in (-1, 1):
        P.append(G.rbox("foot%d" % s, (0.04, 0.03, 0.012), (0, s * 0.15, 0.004), "dash", bevel=0.005, seg=1))
    return P, [_ctx("wall", (0.2, 0.5, 0.002), (0, 0, -0.003))], {"frame": "grab", "len": 0.32}


def cb():
    """CB radio under the dash (origin = top centre, front +z) with the microphone on its hook."""
    P = [G.rbox("body", (0.18, 0.05, 0.15), (0, -0.025, 0), "metal", bevel=0.005, seg=2),
         G.rect_decal("face", (0, -0.025, 0.0755), 0.164, 0.042, "cb"),
         G.rbox("hook", (0.012, 0.03, 0.012), (0.105, -0.02, 0.07), "chrome", bevel=0.003, seg=1),
         G.rbox("mic", (0.046, 0.072, 0.026), (0.115, -0.075, 0.085), "rubber", bevel=0.011, seg=3)]
    pts = []
    for i in range(41):
        t = i / 40.0
        a = t * math.tau * 9
        base = (0.0 + (0.11 - 0.0) * t, -0.045 - 0.1 * math.sin(t * math.pi) - 0.02 * t, 0.075 + 0.01 * t)
        pts.append((base[0] + 0.006 * math.cos(a), base[1] + 0.006 * math.sin(a), base[2]))
    P.append(G.tube("cord", pts, 0.0022, "rubber", seg=5))
    return P, [_ctx("dash", (0.5, 0.002, 0.5), (0, 0.001, 0))], {"frame": "cb"}


MODULES = {
    "cowl": cowl, "stack": stack, "vent_round": vent_round, "door_hw": door_hw, "door_pocket": door_pocket,
    "speaker": speaker, "seat": seat, "visor": visor, "mirror_in": mirror_in, "charm": charm, "tissue": tissue,
    "clipboard": clipboard, "phone": phone, "cup": cup, "grab": grab, "cb": cb,
}
