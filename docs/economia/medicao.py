# -*- coding: utf-8 -*-
"""T-432: resume as corridas medidas no Godot (game/tools_dev/measure_economy_t432.gd) em numeros por corrida:
chance de quebrar / desgaste medio por ZONA de dano, perda dos sistemas, carga, ultrapassagens, combo, batidas laterais.
So biblioteca padrao."""
import glob
import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))


def _rows(pattern):
    rows = []
    for p in sorted(glob.glob(os.path.join(AQUI, "saida", pattern))):
        with open(p, encoding="utf-8") as f:
            rows += [json.loads(l) for l in f if l.strip()]
    return rows


def resumo(parts_all, pattern="medicao_decorado_*.jsonl"):
    rows = _rows(pattern)
    if not rows:
        raise SystemExit("sem medicao: rode game/tools_dev/measure_economy_t432.gd (ver README.md)")
    sig = {}                                   # assinatura de zonas ("front", "left+right"...) -> contagem
    for r in rows:
        for p in r["parts"]:
            d = parts_all.get(p["id"], {})
            if p["max"] <= 0:
                continue
            key = "+".join(sorted(d.get("zones", []) or ["roof"]))
            miss = 1.0 if p["broken"] else 1.0 - p["dur"] / p["max"]
            s = sig.setdefault(key, {"n": 0, "broken": 0, "miss_ok": 0.0, "n_ok": 0})
            s["n"] += 1
            if p["broken"]:
                s["broken"] += 1
            else:
                s["miss_ok"] += miss
                s["n_ok"] += 1
    zones = {z: {"p_quebra": s["broken"] / s["n"], "desgaste": (s["miss_ok"] / s["n_ok"]) if s["n_ok"] else 0.0,
                 "amostras": s["n"]} for z, s in sig.items()}
    if "left" in zones and "right" in zones:   # o grid poe o rival sempre a esquerda: um lado so = media dos dois lados
        a, b = zones["left"], zones["right"]
        n2 = a["amostras"] + b["amostras"]
        side = {k: (a[k] * a["amostras"] + b[k] * b["amostras"]) / n2 for k in ("p_quebra", "desgaste")}
        side["amostras"] = n2
        zones["left"] = dict(side)
        zones["right"] = dict(side)
    n = len(rows)
    by_route = {}
    for r in rows:
        b = by_route.setdefault(r["route"], {"n": 0, "win": 0})
        b["n"] += 1
        b["win"] += r["outcome"] == "win"
    return {
        "corridas": n,
        "zonas": zones,
        "motor_perda": sum(100.0 - r["systems"]["engine"] for r in rows) / n,
        "direcao_perda": sum(100.0 - r["systems"]["steering"] for r in rows) / n,
        "perda_carga": sum(0.4 * (1.0 - r["cargo"]) for r in rows) / n,
        "ultrapassagens": sum(r["overtakes"] for r in rows) / n,
        "combo": sum(r["style_best"] for r in rows) / n,
        # T-436: o risco do mural segue side_scuff (encosto entre caminhoes risca pouco); medicoes antigas: side_hits
        "batidas_laterais": sum(r.get("side_scuff", r["side_hits"]) for r in rows) / n,
        "vitorias_bot": {k: v["win"] / v["n"] for k, v in by_route.items()},
        "tempo_sobre_prazo": sum(r["time"] / r["deadline"] for r in rows) / n,
    }
