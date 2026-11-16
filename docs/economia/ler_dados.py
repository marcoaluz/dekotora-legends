# -*- coding: utf-8 -*-
"""T-432: le os dados REAIS do jogo (game/data/*.tres e as constantes do codigo) para o simulador da economia.

So biblioteca padrao (rodar com `python -I`). Nao altera nada no jogo: so le.
Uso direto: python -I docs/economia/ler_dados.py  -> grava docs/economia/saida/dados_jogo.json (resumo dos numeros).
"""
import json
import os
import re

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.normpath(os.path.join(AQUI, "..", ".."))
GAME = os.path.join(RAIZ, "game")
DATA = os.path.join(GAME, "data")

_LINE = re.compile(r'^([a-z_][a-z0-9_]*) = (.*)$')


def _value(raw):
    raw = raw.strip()
    if raw in ("true", "false"):
        return raw == "true"
    m = re.match(r'^&?"(.*)"$', raw)
    if m:
        return m.group(1)
    m = re.match(r'^PackedStringArray\((.*)\)$', raw)
    if m:
        return re.findall(r'"([^"]*)"', m.group(1))
    try:
        if re.match(r'^-?\d+$', raw):
            return int(raw)
        return float(raw)
    except ValueError:
        return raw


def read_tres(path):
    """Campos simples (uma linha) da secao [resource] de um .tres. Listas de varias linhas ficam de fora."""
    out = {}
    inside = False
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("[resource]"):
                inside = True
                continue
            if not inside:
                continue
            m = _LINE.match(line)
            if m:
                out[m.group(1)] = _value(m.group(2))
    return out


def read_dir(sub):
    d = os.path.join(DATA, sub)
    out = {}
    for name in sorted(os.listdir(d)):
        if name.endswith(".tres"):
            r = read_tres(os.path.join(d, name))
            out[r.get("id", name[:-5])] = r
    return out


def _gd(path):
    with open(os.path.join(GAME, path), encoding="utf-8") as f:
        return f.read()


def _const(src, name, kind=float):
    m = re.search(r'const %s(?::\s*[\w\[\]]+)?\s*:?=\s*([-\d._]+)' % name, src)
    return kind(m.group(1).replace("_", "")) if m else None


def _const_list(src, name):
    m = re.search(r'const %s[^=]*=\s*\[([^\]]*)\]' % name, src)
    return [float(x) for x in m.group(1).split(",")] if m else []


def _string_list(src, name):
    m = re.search(r'const %s[^=]*=\s*\[(.*?)\]' % name, src, re.S)
    return re.findall(r'"([^"]+)"', m.group(1)) if m else []


def retired_ids():
    src = _gd("scripts/data/retired_parts.gd")
    ids = set(_string_list(src, "IDS"))
    m = re.search(r'const T389[^=]*=\s*\{(.*?)\n\}', src, re.S)
    if m:
        ids |= set(re.findall(r'^\s*"([^"]+)":', m.group(1), re.M))
    return ids


def code_constants():
    rules = _gd("scripts/sim/race_rules.gd")
    gs = _gd("scripts/autoload/game_state.gd")
    ts = _gd("scripts/sim/truck_sim.gd")
    combo = _gd("scripts/sim/style_combo.gd")
    scene = _gd("scripts/road3d/race_scene_3d.gd")
    contracts = _gd("scripts/data/contracts.gd")
    sys_m = re.search(r'SYSTEM_REPAIR_PRICE: Dictionary = \{"engine": (\d+), "steering": (\d+)\}', gs)
    return {
        "position_bonus": _const_list(rules, "POSITION_BONUS"),
        "fame_factor": _const_list(rules, "FAME_FACTOR"),
        "fame_per_overtake": _const(rules, "FAME_PER_OVERTAKE"),
        "fame_to_yen": _const(rules, "FAME_TO_YEN", int),
        "max_cargo_loss": _const(ts, "MAX_CARGO_LOSS"),
        "start_money": _const(gs, "START_MONEY", int),
        "repair_factor": _const(gs, "REPAIR_FACTOR"),
        "repaint_factor": _const(gs, "REPAINT_FACTOR"),
        "system_repair_price": {"engine": int(sys_m.group(1)), "steering": int(sys_m.group(2))} if sys_m else {},
        "sell_factor": 0.5,
        "combo_yen_per_point": _const(combo, "BONUS_PER_POINT", int),
        "combo_max": _const(combo, "BONUS_MAX", int),
        "quick_freight": _const(scene, "QUICK_FREIGHT", int),
        "contracts_per_route": _const(contracts, "PER_ROUTE", int),
        "perishable_deadline": _const(contracts, "PERISHABLE_DEADLINE"),
        "default_parts": _string_list(gs, "DEFAULT_PARTS"),
    }


def rivals():
    d = os.path.join(DATA, "rivals")
    out = {}
    for name in sorted(os.listdir(d)):
        p = os.path.join(d, name, "rival.tres")
        if os.path.isfile(p):
            r = read_tres(p)
            out[r.get("id", name)] = {"min_fame": r.get("min_fame", 0), "min_destaque": r.get("min_destaque", 0),
                                      "reward_wins": r.get("reward_wins", 2), "difficulty": r.get("difficulty", 1)}
    return out


def campaign_stages():
    stages = read_dir("campaign")
    out = []
    for sid in sorted(k for k in stages if re.match(r'^f\d\d$', str(k))):
        s = stages[sid]
        out.append({k: s.get(k, d) for k, d in [("id", sid), ("number", 0), ("boss", False), ("route_id", ""),
                    ("rival_id", ""), ("fame_required", 0), ("reward_money", 0), ("reward_fame", 0),
                    ("reward_part", ""), ("requires", [])]})
    return out


def shop_parts(parts, retired):
    """Pecas que se COMPRAM na loja (mesma regra de GameState.all_parts + can_buy, sem o encaixe por caminhao)."""
    out = []
    for pid, p in parts.items():
        if pid in retired or p.get("shop_hidden", False) or p.get("reward_of", "") or p.get("factory_of", ""):
            continue
        if int(p.get("price", 0)) <= 0:
            continue
        out.append(p)
    out.sort(key=lambda p: (p.get("slot", ""), p.get("price", 0)))
    return out


def load_all():
    parts = read_dir("parts")
    retired = retired_ids()
    data = {
        "const": code_constants(),
        "routes": read_dir("routes"),
        "cargo": read_dir("cargo"),
        "bodies": read_dir("bodies"),
        "engines": read_dir("engines"),
        "upgrades": read_dir("upgrades"),
        "deco_colors": read_dir("deco_colors"),
        "deco_lights": read_dir("deco_lights"),
        "rivals": rivals(),
        "stages": campaign_stages(),
        "parts_all": parts,
        "retired": sorted(retired),
    }
    data["shop"] = shop_parts(parts, retired)
    return data


def _summary(d):
    shop = d["shop"]
    by_slot = {}
    for p in shop:
        s = by_slot.setdefault(p.get("slot", "?"), {"n": 0, "min": 10**9, "max": 0, "sum": 0})
        s["n"] += 1
        s["min"] = min(s["min"], p["price"])
        s["max"] = max(s["max"], p["price"])
        s["sum"] += p["price"]
    by_rarity = {}
    for p in shop:
        r = p.get("rarity", "") or "classica"
        s = by_rarity.setdefault(r, {"n": 0, "min": 10**9, "max": 0, "sum": 0})
        s["n"] += 1
        s["min"] = min(s["min"], p["price"])
        s["max"] = max(s["max"], p["price"])
        s["sum"] += p["price"]
    return {
        "const": d["const"],
        "routes": {k: {f: v.get(f) for f in ("freight", "fame_required", "deadline_s", "rival_id")} for k, v in d["routes"].items()},
        "cargo": {k: {f: v.get(f) for f in ("weight_min_t", "weight_max_t", "pay_mult", "fragility", "trait_kind", "needs")} for k, v in d["cargo"].items()},
        "bodies": {k: {f: v.get(f, 0) for f in ("price", "fame_required", "capacity_t", "cargo_kind")} for k, v in d["bodies"].items()},
        "mech": {k: {f: v.get(f, 0) for f in ("price", "fame")} for k, v in list(d["engines"].items()) + list(d["upgrades"].items())},
        "deco_colors": {k: v.get("price", 0) for k, v in d["deco_colors"].items()},
        "deco_lights": {k: v.get("price", 0) for k, v in d["deco_lights"].items()},
        "rivals": d["rivals"],
        "stages": d["stages"],
        "shop_count": len(shop),
        "shop_total_yen": sum(p["price"] for p in shop),
        "parts_files": len(d["parts_all"]),
        "by_slot": by_slot,
        "by_rarity": by_rarity,
    }


if __name__ == "__main__":
    d = load_all()
    os.makedirs(os.path.join(AQUI, "saida"), exist_ok=True)
    path = os.path.join(AQUI, "saida", "dados_jogo.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(_summary(d), f, ensure_ascii=False, indent=1)
    s = _summary(d)
    print("pecas (.tres):", s["parts_files"], "| na loja:", s["shop_count"], "| soma da loja:", s["shop_total_yen"])
    print("constantes:", json.dumps(s["const"], ensure_ascii=False))
    print("gravado:", path)
