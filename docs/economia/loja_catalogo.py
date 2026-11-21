"""T-487 (desenho da loja): le TODAS as pecas de game/data/parts e classifica cada uma num tipo de venda proposto.

So le arquivos; nao muda nada no jogo. Saida:
  docs/economia/saida/loja_catalogo.csv        (uma linha por peca, todas as colunas)
  docs/economia/saida/loja_catalogo.md         (tabelas em Markdown para colar no docs/LOJA_PROPOSTA.md)
  docs/economia/saida/loja_kits.json           (pecas exclusivas por chefe, para a secao dos kits)

Rodar (na raiz do projeto):  python -I docs/economia/loja_catalogo.py
No PC do Marco o Python 3.14 de C:\\Python314 esta quebrado; use o 3.13:
  "/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python" -I docs/economia/loja_catalogo.py

Tipos (regras fixas do Marco, T-487):
  SO_IENE      so com ienes. Toda mecanica/desempenho e tudo que e o "ciclo base" (comum, incomum, classica).
  IENE_OU_GEMA a mesma peca da loja; gema = atalho de TEMPO (nunca da algo que o iene nao da).
  SO_GEMA      visual sem equivalente em iene; Destaque limitado ao teto da loja de ienes no mesmo encaixe.
  KIT_CHEFE    exclusiva de um chefe; so depois de vencer o chefe; nunca solta na loja comum.
  PASSE        recompensa do Passe da temporada 1 (conteudo fixo).
"""
from __future__ import annotations

import csv
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GAME = os.path.join(RAIZ, "game")
PARTS = os.path.join(GAME, "data", "parts")
SAIDA = os.path.join(RAIZ, "docs", "economia", "saida")

# Precos em gemas (PROPOSTA). Referencia do Marco (T-456): 100 gemas = US$ 0,99.
# Raridade -> gemas. Gemas gratis de uma temporada (~825, gemas_sim.py) = 1 lendaria + 1 rara.
GEMS_BY_RARITY = {"rara": 250, "lendaria": 450}
# SO_GEMA: preco por raridade "de vitrine" (a peca nao tem preco em iene).
GEMS_ONLY = {"comum": 120, "incomum": 200, "rara": 300, "lendaria": 500, "": 200}
# Kits: preco de cada peca do kit, se vendida dentro do kit (o kit tem desconto sobre a soma; ver o doc).
GEMS_KIT_PART = 200   # peca avulsa NA TELA DO KIT (nunca na loja comum); o kit inteiro sai ~60% da soma

PAINT_SLOTS = {"mural", "rear_paint", "roof_paint"}

BOSS_NAMES = {
    "boss_kanto": "Daigo Tanaka (chefe 1)",
    "boss_punk": "Reika Nakamura (chefe 2)",
    "boss_veteran": "Takeshi Mori (chefe 3)",
    "boss_drift": "Ren Kurogane (chefe 4)",
    "boss_geisha": "Miyuki Kanzaki (chefe 5)",
    "boss_suit": "Renji Kuroda (chefe 6)",
    "boss_oyabun": "Daichi Shirogane (chefe 7)",
}

SLOT_PT = {
    "front_bumper": "para-choque dianteiro", "rear_bumper": "para-choque traseiro", "mural": "mural lateral",
    "rear_paint": "pintura traseira", "roof_paint": "pintura do teto", "andon": "deque/andon", "cargo_sign": "placa do teto",
    "exhaust_stacks": "chaminés", "side_skirts": "saias", "underglow": "neon de chão", "int_seat": "banco",
    "roof_box": "2ª parte do teto", "front_lip": "lábio dianteiro", "fenders": "paralamas", "grille": "grade",
    "int_hang": "enfeite pendurado", "rocket": "foguete", "hubcaps": "rodas/calotas", "aux_lights": "faróis auxiliares",
    "interior": "interior", "visor": "viseira", "ladder": "escada", "mirror_stay": "retrovisor", "int_shift": "câmbio",
    "horn": "buzina", "steps": "degraus", "box_light_l": "luz lateral esq.", "box_light_r": "luz lateral dir.",
    "box_light_top": "luz do topo", "box_light_rear": "luz traseira", "front_trim": "frisos", "plate": "placa traseira",
    "plate_front": "placa dianteira", "int_wheel": "volante", "int_cluster": "painel", "int_console": "console",
}


def read_tres(path: str) -> dict:
    """Le as linhas `chave = valor` da secao [resource] (o suficiente para PartDef/RivalDef)."""
    out: dict = {}
    in_res = False
    buf_key = None
    buf = ""
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("[resource]"):
                in_res = True
                continue
            if not in_res:
                continue
            if buf_key is not None:
                buf += "\n" + line
                if line.startswith("}"):
                    out[buf_key] = buf
                    buf_key = None
                continue
            m = re.match(r"^([A-Za-z_0-9]+) = (.*)$", line)
            if not m:
                continue
            k, v = m.group(1), m.group(2)
            if v == "{":
                buf_key, buf = k, v
                continue
            out[k] = v
    return out


def unq(v: str | None) -> str:
    if v is None:
        return ""
    v = v.strip()
    if v.startswith("&"):
        v = v[1:]
    if v.startswith('"') and v.endswith('"'):
        v = v[1:-1]
    return v


def num(v: str | None, d: float = 0.0) -> float:
    try:
        return float(v) if v is not None else d
    except ValueError:
        return d


def packed(v: str | None) -> list[str]:
    if not v:
        return []
    return re.findall(r'"([^"]*)"', v)


def dict_values(v: str | None) -> dict:
    if not v:
        return {}
    return dict(re.findall(r'"([^"]+)": "([^"]*)"', v))


def retired_ids() -> set[str]:
    src = open(os.path.join(GAME, "scripts", "data", "retired_parts.gd"), encoding="utf-8").read()
    ids = set()
    m = re.search(r"const IDS: Array\[String\] = \[(.*?)\]\n", src, re.S)
    if m:
        ids |= set(re.findall(r'"([^"]+)"', m.group(1)))
    m = re.search(r"const T389: Dictionary = \{(.*?)\n\}", src, re.S)
    if m:
        ids |= set(re.findall(r'^\s*"([^"]+)":', m.group(1), re.M))
    return ids


def i18n() -> dict:
    p = os.path.join(GAME, "data", "i18n", "pt-BR.json")
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return {}


def load_parts() -> list[dict]:
    tr = i18n()
    cat = json.load(open(os.path.join(GAME, "assets", "vehicles", "dekotora", "catalog.json"), encoding="utf-8"))
    acc = cat.get("accessories", {})
    retired = retired_ids()
    out = []
    for f in sorted(os.listdir(PARTS)):
        if not f.endswith(".tres"):
            continue
        r = read_tres(os.path.join(PARTS, f))
        pid = unq(r.get("id")) or f[:-5]
        a = acc.get(unq(r.get("accessory_id")), {}) if isinstance(acc, dict) else {}
        dk = unq(r.get("display_key"))
        out.append({
            "id": pid,
            "nome": tr.get(dk, "") if isinstance(tr, dict) else "",
            "slot": unq(r.get("slot")),
            "rarity": unq(r.get("rarity")),
            "price": int(num(r.get("price"))),
            "fame": int(num(r.get("fame"))),
            "weight": num(r.get("weight_kg")),
            "durability": num(r.get("durability")),
            "fame_required": int(num(r.get("fame_required"))),
            "reward_of": unq(r.get("reward_of")),
            "factory_of": unq(r.get("factory_of")),
            "shop_hidden": unq(r.get("shop_hidden")) == "true",
            "unlock_flag": unq(r.get("unlock_flag")),
            "rival_exclusive": unq(r.get("rival_exclusive")),
            "alt_of": unq(r.get("alt_of")),
            "boss_t399": str(a.get("boss_t399", "")) if isinstance(a, dict) else "",
            "retired": pid in retired,
        })
    return out


def load_rivals() -> dict:
    root = os.path.join(GAME, "data", "rivals")
    out = {}
    for rid in sorted(os.listdir(root)):
        d = os.path.join(root, rid)
        if not os.path.isdir(d):
            continue
        r = read_tres(os.path.join(d, "rival.tres"))
        levels = {}
        for n in (1, 2):
            p = os.path.join(d, "nivel_%d.tres" % n)
            if os.path.exists(p):
                lv = read_tres(p)
                levels[n] = {"body": unq(lv.get("body")), "cab": unq(lv.get("cab")),
                             "installed": dict_values(lv.get("installed"))}
        out[rid] = {
            "name": unq(r.get("display_name")), "boss": unq(r.get("boss")) == "true",
            "body": unq(r.get("body")), "part_ids": packed(r.get("part_ids")),
            "levels_count": int(num(r.get("levels"), 2)), "reward_wins": int(num(r.get("reward_wins"), 2)),
            "win_rewards": packed(r.get("win_rewards")), "planned_stage": unq(r.get("planned_stage")),
            "levels": levels,
        }
    return out


def slot_caps(parts: list[dict]) -> dict:
    """Maior Destaque e faixa de peso de cada encaixe entre as pecas que se compram com iene hoje."""
    caps: dict = {}
    for p in parts:
        if p["retired"] or p["shop_hidden"] or p["reward_of"] or p["factory_of"] or p["rival_exclusive"]:
            continue
        c = caps.setdefault(p["slot"], {"fame": 0, "wmin": 1e9, "wmax": 0.0})
        c["fame"] = max(c["fame"], p["fame"])
        c["wmin"] = min(c["wmin"], p["weight"])
        c["wmax"] = max(c["wmax"], p["weight"])
    return caps


def classify(p: dict, caps: dict, kit_owner: str) -> tuple[str, int, int, str]:
    """-> (tipo, preco_iene, preco_gema, motivo). Precos em iene = os de HOJE do arquivo (a curva T-434 multiplica)."""
    r = p["rarity"] or ""
    if kit_owner:
        who = BOSS_NAMES.get(kit_owner, kit_owner)
        if p["reward_of"]:
            return "KIT_CHEFE", 0, 0, ("pintura-prêmio de %s: continua GRÁTIS na vitória (T-397); a tela do kit mostra "
                                       "como incluída" % who)
        why = "exclusiva de %s: só na tela do kit, depois de vencer o chefe" % who
        if p["alt_of"]:
            why += " (kit alternativo; troca de `%s`)" % p["alt_of"]
        return "KIT_CHEFE", 0, GEMS_KIT_PART, why
    if p["factory_of"]:
        return "SO_IENE", 0, 0, "peça de fábrica do modelo %s: vem com o modelo comprado com ¥" % p["factory_of"]
    if p["unlock_flag"] == "interior_t391":
        return "SO_GEMA", 0, GEMS_ONLY.get(r, 250), "interior da cabine (só se vê por dentro); sem preço hoje; Destaque cortado ao teto do encaixe"
    if p["unlock_flag"] == "rare_roofs_t382":
        return "PASSE", 0, 0, "teto raro fora da loja (T-382): prêmio fixo da faixa Premium do Passe da temporada 1"
    if p["unlock_flag"] == "wheels_t407":
        return "PASSE", 0, 0, "roda da Meshy fora da loja (T-407): prêmio fixo do Passe (2 grátis, 4 Premium)"
    if p["shop_hidden"]:
        return "SO_GEMA", 0, GEMS_ONLY.get(r, 250), "fora da loja hoje; vira item de gema com Destaque cortado ao teto do encaixe"
    # Pecas da loja comum (decoracao com Destaque, peso e durabilidade).
    if r in ("rara", "raro", "lendaria"):
        rr = "rara" if r == "raro" else r
        return "IENE_OU_GEMA", p["price"], GEMS_BY_RARITY[rr], "decoração cara (5 a 18 vitórias na curva nova): gema = atalho de tempo, mesma peça"
    if r == "":
        return "SO_IENE", p["price"], 0, "clássica barata: ciclo base correr → ganhar → decorar"
    return "SO_IENE", p["price"], 0, "%s: ciclo base correr → ganhar → decorar" % r


def kit_owner_of(p: dict) -> str:
    if p["reward_of"].startswith("boss_"):
        return p["reward_of"]
    if p["rival_exclusive"].startswith("boss_"):
        return p["rival_exclusive"]
    if p["boss_t399"].startswith("boss_"):
        return p["boss_t399"]
    return ""


def main() -> int:
    os.makedirs(SAIDA, exist_ok=True)
    parts = load_parts()
    rivals = load_rivals()
    caps = slot_caps(parts)
    rows = []
    kits: dict = {b: [] for b in BOSS_NAMES}
    for p in parts:
        if p["retired"]:
            rows.append({**p, "tipo": "RETIRADA", "yen": 0, "gems": 0, "motivo": "saiu do jogo (RetiredParts): não vende"})
            continue
        owner = kit_owner_of(p)
        t, y, g, why = classify(p, caps, owner)
        cap = caps.get(p["slot"], {}).get("fame", 0)
        over = (t in ("SO_GEMA", "PASSE", "KIT_CHEFE")) and cap and p["fame"] > cap
        rows.append({**p, "tipo": t, "yen": y, "gems": g, "motivo": why, "teto_destaque": cap,
                     "acima_do_teto": "sim" if over else ""})
        if owner:
            kits.setdefault(owner, []).append({"id": p["id"], "nome": p["nome"], "slot": p["slot"], "rarity": p["rarity"],
                                               "fame": p["fame"], "reward_of": p["reward_of"], "alt_of": p["alt_of"],
                                               "cap": cap})
    cols = ["id", "nome", "slot", "rarity", "tipo", "price", "yen", "gems", "fame", "teto_destaque", "acima_do_teto",
            "weight", "durability", "fame_required", "reward_of", "rival_exclusive", "unlock_flag", "shop_hidden",
            "factory_of", "alt_of", "retired", "motivo"]
    with open(os.path.join(SAIDA, "loja_catalogo.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        for r in rows:
            w.writerow(r)

    # ---- resumo
    from collections import Counter
    cnt = Counter(r["tipo"] for r in rows)
    yen_sum = Counter()
    for r in rows:
        yen_sum[r["tipo"]] += r["yen"]
    order = ["SO_IENE", "IENE_OU_GEMA", "SO_GEMA", "KIT_CHEFE", "PASSE", "RETIRADA"]
    md = []
    md.append("Gerado por `python -I docs/economia/loja_catalogo.py` a partir de `game/data/parts/*.tres` "
              "(%d arquivos). Preço ¥ = o de HOJE no arquivo (com a curva da T-434 ligada, multiplique: comum ×2, "
              "incomum ×4,5, rara ×8, lendária ×11). Preço 💎 = PROPOSTA." % len(parts))
    md.append("")
    md.append("| Tipo | Peças | Soma ¥ (hoje) |")
    md.append("| --- | --- | --- |")
    for t in order:
        md.append("| %s | %d | %s |" % (t, cnt.get(t, 0), f"{yen_sum.get(t, 0):,}".replace(",", ".")))
    md.append("| **Total** | **%d** | |" % len(rows))
    md.append("")
    for t in order:
        sel = [r for r in rows if r["tipo"] == t]
        if not sel:
            continue
        sel.sort(key=lambda r: (r["slot"], -(r["yen"] or 0), r["id"]))
        md.append("#### %s (%d)" % (t, len(sel)))
        md.append("")
        md.append("| Peça | Nome | Slot | Raridade | Destaque | Preço ¥ | Preço 💎 | Motivo |")
        md.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
        for r in sel:
            fame = str(r["fame"]) + (" ⚠" if r.get("acima_do_teto") else "")
            md.append("| `%s` | %s | %s | %s | %s | %s | %s | %s |" % (
                r["id"], r["nome"] or "—", SLOT_PT.get(r["slot"], r["slot"]), r["rarity"] or "clássica", fame,
                f"{r['yen']:,}".replace(",", ".") if r["yen"] else "—", r["gems"] or "—", r["motivo"]))
        md.append("")
    with open(os.path.join(SAIDA, "loja_catalogo.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")

    # ---- kits: exclusivas + o caminhao do chefe (o que e da loja e o que e exclusivo)
    kit_out = {}
    excl_ids = {r["id"] for r in rows if r["tipo"] == "KIT_CHEFE"}
    for b, nm in BOSS_NAMES.items():
        rv = rivals.get(b, {})
        truck = rv.get("levels", {}).get(rv.get("levels_count", 2)) or rv.get("levels", {}).get(1)
        installed = list(truck["installed"].values()) if truck else list(rv.get("part_ids", []))
        kit_out[b] = {
            "name": nm, "truck_source": ("nivel_%d.tres" % rv.get("levels_count", 2)) if truck else "rival.tres (part_ids, legado)",
            "body": (truck or {}).get("body") or rv.get("body", ""), "cab": (truck or {}).get("cab", ""),
            "reward_wins": rv.get("reward_wins", 2), "win_rewards": rv.get("win_rewards", []),
            "truck_parts": installed,
            "truck_exclusive": [i for i in installed if i in excl_ids],
            "truck_shop": [i for i in installed if i not in excl_ids],
            "exclusives": kits.get(b, []),
        }
    with open(os.path.join(SAIDA, "loja_kits.json"), "w", encoding="utf-8") as f:
        json.dump(kit_out, f, ensure_ascii=False, indent=1)

    print("pecas lidas:", len(parts))
    for t in order:
        print("  %-13s %4d   soma ¥ hoje %s" % (t, cnt.get(t, 0), yen_sum.get(t, 0)))
    for b, k in kit_out.items():
        print("kit %-12s exclusivas=%2d  (no caminhao: %d exclusivas, %d da loja) fonte=%s" % (
            b, len(k["exclusives"]), len(k["truck_exclusive"]), len(k["truck_shop"]), k["truck_source"]))
    over = [r["id"] for r in rows if r.get("acima_do_teto")]
    print("acima do teto de Destaque do encaixe:", len(over), over[:40])
    return 0


if __name__ == "__main__":
    sys.exit(main())
