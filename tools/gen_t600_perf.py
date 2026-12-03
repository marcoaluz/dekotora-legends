"""T-600 (PROMPT 31, Parte 2): writes the workshop data (docs/PROGRESSAO.md, approved by Marco on 2026-12-03).

game/data/performance/<category>_n<level>.tres (PerfLevelDef), tuning.tres (PerfTuning) and the 4 new engines/turbos of
levels 2 and 4 (eng_i6_plus, eng_i6_race, turbo_small, turbo_big). The numbers below are THE source: change them here and
run again (python -I tools/gen_t600_perf.py). Same output for the same input.
"""
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "data")
PERF = os.path.join(ROOT, "performance")
ENG = os.path.join(ROOT, "engines")

# Base price of each level (curva_preco x4 = 26.000 / 66.000 / 158.000 / 330.000, PROGRESSAO.md 4.1) and the stage
# that unlocks it (5.1).
PRICE = [0, 6500, 16500, 39500, 82500]
LOCK = ["", "", "f03", "f06", "f10"]

LEVELS = {
    "tires": [{"grip_mult": g} for g in (1.0, 1.06, 1.12, 1.19, 1.25)],
    "engine": [{"engine_id": e} for e in ("eng_i6_std", "eng_i6_plus", "eng_i6_tuned", "eng_i6_race", "eng_v8")],
    "turbo": [{"turbo_id": t} for t in ("turbo_none", "turbo_small", "turbo_single", "turbo_big", "turbo_twin")],
    "brakes": [{"brake_mult": b, "jake": j} for b, j in ((1.0, False), (1.06, True), (1.12, True), (1.19, True), (1.25, True))],
    # suspension s = 0 .. 1 (N1 .. N5): loses the lane at 1,30 + 0,10 s; slides and feels the weight 30% s less
    "suspension": [{"escape_add": round(0.10 * s, 4), "slide_mult": round(1.0 - 0.30 * s, 4), "lane_exp_mult": round(1.0 - 0.30 * s, 4)}
                   for s in (0.0, 0.25, 0.5, 0.75, 1.0)],
    "chassis": [{"damage_mult": d} for d in (1.0, 0.94, 0.88, 0.81, 0.75)],
}
# Old items that a profile from before the workshop turns into the level (migration; the best one counts).
LEGACY = {("tires", 3): ["tires_sport"], ("engine", 3): ["eng_i6_tuned"], ("engine", 5): ["eng_v8"],
          ("turbo", 3): ["turbo_single"], ("turbo", 5): ["turbo_twin"], ("brakes", 2): ["jake_brake"]}

NEW_ENGINES = [  # id, torque N.m, redline rpm, extra kg, sound set (reuses the nearest existing loop set)
    ("eng_i6_plus", 1550.0, 2400.0, 40.0, "eng_i6_std"),
    ("eng_i6_race", 1950.0, 2600.0, 160.0, "eng_i6_tuned"),
]
NEW_TURBOS = [  # id, gain, lag s, min rpm
    ("turbo_small", 0.10, 0.6, 1500.0),
    ("turbo_big", 0.24, 0.9, 1400.0),
]
BOSS_BAND = {"f01": (1, 2), "f02": (1, 2), "f03": (1, 2), "f04": (1, 3), "f05": (2, 3), "f06": (2, 4), "f07": (2, 4),
             "f08": (2, 4), "f09": (3, 5), "f10": (3, 5), "f11": (3, 5), "f12": (3, 5)}


def num(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, float):
        s = repr(v)
        return s
    return str(v)


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def level_file(cat, n, fields):
    lines = ['[gd_resource type="Resource" script_class="PerfLevelDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/perf_level_def.gd" id="1_perf"]', "", "[resource]",
             'script = ExtResource("1_perf")', 'category = &"%s"' % cat, "level = %d" % n,
             'name_key = "perf.%s.n%d"' % (cat, n), "price = %d" % PRICE[n - 1]]
    if LOCK[n - 1]:
        lines.append('lock_stage = "%s"' % LOCK[n - 1])
    for k, v in fields.items():
        if isinstance(v, str):
            lines.append('%s = "%s"' % (k, v))
        else:
            lines.append("%s = %s" % (k, num(v)))
    leg = LEGACY.get((cat, n))
    if leg:
        lines.append("legacy_ids = PackedStringArray(%s)" % ", ".join('"%s"' % x for x in leg))
    return "\n".join(lines) + "\n"


def main():
    os.makedirs(PERF, exist_ok=True)
    for cat, rows in LEVELS.items():
        for i, fields in enumerate(rows):
            write(os.path.join(PERF, "%s_n%d.tres" % (cat, i + 1)), level_file(cat, i + 1, fields))
    band = ", ".join('"%s": Vector2i(%d, %d)' % (k, a, b) for k, (a, b) in BOSS_BAND.items())
    write(os.path.join(PERF, "tuning.tres"), "\n".join([
        '[gd_resource type="Resource" script_class="PerfTuning" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/data/perf_tuning.gd" id="1_pt"]', "", "[resource]",
        'script = ExtResource("1_pt")',
        'categories = PackedStringArray("tires", "engine", "turbo", "brakes", "suspension", "chassis")',
        "max_level = 5", "equal_room_level = 3", "boss_follow = -1", "boss_difficulty_add = PackedInt32Array(-1, 0, 1)",
        "boss_band = {%s}" % band, "rival_follow = -1", "rival_min = 1", "stat_curve = 1.3"]) + "\n")
    for i, (eid, tq, red, kg, snd) in enumerate(NEW_ENGINES):
        price = PRICE[1] if "plus" in eid else PRICE[3]
        write(os.path.join(ENG, eid + ".tres"), "\n".join([
            '[gd_resource type="Resource" script_class="EngineDef" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/data/engine_def.gd" id="1_eng"]', "", "[resource]",
            'script = ExtResource("1_eng")', 'id = &"%s"' % eid, 'display_key = "engine.%s"' % eid, "weight_kg = %s" % num(kg),
            "max_torque_nm = %s" % num(tq), "redline_rpm = %s" % num(red), "price = %d" % price, 'sound_set = "%s"' % snd]) + "\n")
    for tid, gain, lag, rpm in NEW_TURBOS:
        price = PRICE[1] if "small" in tid else PRICE[3]
        write(os.path.join(ENG, tid + ".tres"), "\n".join([
            '[gd_resource type="Resource" script_class="TurboDef" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/data/turbo_def.gd" id="1_tur"]', "", "[resource]",
            'script = ExtResource("1_tur")', 'id = &"%s"' % tid, 'display_key = "turbo.%s"' % tid, "torque_gain = %s" % num(gain),
            "min_rpm = %s" % num(rpm), "lag_s = %s" % num(lag), "price = %d" % price]) + "\n")
    print("T600_GEN ok: %d levels" % sum(len(r) for r in LEVELS.values()))


if __name__ == "__main__":
    main()
