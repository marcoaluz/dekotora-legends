import json, os, sys
ROOT = r"D:\DEV\dekotora-legends\dekotora-legends"
OUT = os.path.join(ROOT, "tools", "cinema", "shots")
PH = os.path.join(ROOT, "video", "raw", "fotos_chefes").replace("\\", "/")
TRUCKS = [("01", "boss_kanto_02", [1, 2]), ("02", "boss_punk", [1, 2]), ("03", "boss_veteran", [1, 2]),
          ("04", "boss_drift", [1, 2]), ("05", "boss_geisha", [1, 2]), ("06", "boss_suit", [1]), ("07", "boss_oyabun", [1])]
CAM34 = {"do": "frame", "az": -36.0, "el": 13.0, "fov": 28.0, "mx": 0.84, "my": 0.74}
CAMSIDE = {"do": "frame", "az": -90.0, "el": 4.0, "fov": 28.0, "mx": 0.86, "my": 0.7}

def build(check_only):
    ev = [{"at": 0.2, "do": "night", "on": True}, {"at": 0.4, "do": "ui", "on": False}]
    t = 1.0
    for num, rid, levels in TRUCKS:
        for n in levels:
            spec = "%s:%d" % (rid, n)
            ev.append({"at": t, "do": "truck", "id": spec})
            ev.append(dict(CAM34, at=t + 0.3))
            ev.append(dict(CAM34, at=t + 2.4))
            ev.append({"at": t + 2.6, "do": "check", "id": spec})
            if not check_only:
                ev.append({"at": t + 3.2, "do": "photo", "file": "%s/boss-truck-%s-n%d.png" % (PH, num, n)})
                ev.append(dict(CAMSIDE, at=t + 3.5))
                ev.append({"at": t + 4.2, "do": "photo", "file": "%s/lateral/boss-truck-%s-n%d-lateral.png" % (PH, num, n)})
            t += 5.0
    name = "d00_checagem_chefes" if check_only else "d01_fotos_chefes"
    d = {"name": name, "scene": "garage", "title": "Pre-checagem dos 12 caminhoes dos chefes" if check_only else
         "Fotos dos 12 caminhoes dos chefes (garagem a noite, 3/4 frontal e lateral)",
         "truck": "boss_kanto_02:1", "res": "1600x900", "no_movie": True, "settle_s": 2.0, "duration_s": t + 1.0,
         "quiet_mechanic": True, "events": ev}
    with open(os.path.join(OUT, name + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)

build(True)
build(False)
print("ok")
