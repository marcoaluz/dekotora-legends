"""T-373 parte 1: tabelas da auditoria das pecas a partir de docs/capturas/pecas/medidas_t373.json.

Uso (raiz do projeto): PYTHONIOENCODING=utf-8 python -I tools/report_t373.py [--json=ARQ] [--out=ARQ.md]
Gera docs/capturas/pecas/medidas_t373.md (tabelas completas, sem edicao a mao) e imprime o resumo no console.
O relatorio comentado (o que fazer com cada caso) e docs/AUDITORIA_PECAS.md.
"""
import json
import os
import statistics
import sys
from collections import Counter, defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PJSON = os.path.join(ROOT, "docs", "capturas", "pecas", "medidas_t373.json")
PMD = os.path.join(ROOT, "docs", "capturas", "pecas", "medidas_t373.md")
CABS = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]
# encaixes onde a peca e feita para ficar dentro/por cima de outra coisa (o veredito vira "por projeto")
BY_DESIGN = {
    "hubcaps": "calota/roda vai por cima da roda de fabrica (a roda de fabrica continua la dentro)",
    "interior": "fica dentro da cabine, colada no para-brisa",
}


def worst(rows):
    """Pior veredito de uma lista de registros da matriz (ordem de gravidade)."""
    rank = {"enterrada": 5, "solta": 4, "cruza": 3, "nao_montou": 6, "sem_malha": 6, "encosta": 1, "ok": 0, "nao_cabe": -1}
    best = None
    for r in rows:
        k = rank.get(r.get("verdict"), 0) * 10 + (1 if r.get("severity") == "grave" else 0)
        if best is None or k > best[0]:
            best = (k, r)
    return best[1] if best else None


def status_of(r):
    v = r.get("verdict")
    if v == "enterrada":
        return "enterrada_" + (r.get("severity") or "leve")
    return v


def main():
    pj, pm = PJSON, PMD
    for a in sys.argv[1:]:
        if a.startswith("--json="):
            pj = a.split("=", 1)[1]
        elif a.startswith("--out="):
            pm = a.split("=", 1)[1]
    d = json.load(open(pj, encoding="utf-8"))
    sp = d.get("static_parts", {})
    sm = d.get("static_models", {})
    L = ["# Medidas da auditoria das peças (T-373, gerado)", "",
         "Gerado por `python -I tools/report_t373.py` a partir de `medidas_t373.json` "
         "(`godot --headless --path game -s res://tools_dev/audit_parts_t373.gd`). Não edite à mão.", ""]

    # ---- matriz: por peca (pior caso entre as cabines) ----
    by_part = defaultdict(list)
    for r in d.get("matrix", []):
        by_part[r["part"]].append(r)
    slot_of = {pid: sp.get(pid, {}).get("slot", "?") for pid in by_part}
    for pid, rows in by_part.items():
        for r in rows:
            if r.get("slot"):
                slot_of[pid] = r["slot"]
    part_status = {}
    for pid, rows in by_part.items():
        fitted = [r for r in rows if r.get("verdict") != "nao_cabe"]
        part_status[pid] = status_of(worst(fitted)) if fitted else "nao_cabe"
    cnt = Counter(part_status.values())
    L += ["## Resumo da matriz (cada peça sozinha em cada cabine; vale o PIOR caso entre as cabines)", ""]
    L += ["| Situação | Peças |", "| --- | --- |"]
    for k in ["ok", "encosta", "enterrada_leve", "enterrada_grave", "cruza", "solta", "nao_montou", "sem_malha", "nao_cabe"]:
        L.append("| %s | %d |" % (k, cnt.get(k, 0)))
    L.append("")
    # combinacoes
    cc = Counter(status_of(r) for r in d.get("matrix", []))
    L += ["Combinações cabine × peça: " + ", ".join("%s %d" % (k, v) for k, v in sorted(cc.items())), ""]

    # por slot
    per_slot = defaultdict(Counter)
    for pid, st in part_status.items():
        per_slot[slot_of[pid]][st] += 1
    L += ["## Por encaixe (peças pelo pior caso)", "",
          "| Encaixe | Peças | ok | encosta | enterrada leve | enterrada grave | cruza | solta | não montou |",
          "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for slot in sorted(per_slot):
        c = per_slot[slot]
        L.append("| %s | %d | %d | %d | %d | %d | %d | %d | %d |" % (slot, sum(c.values()), c["ok"], c["encosta"],
                 c["enterrada_leve"], c["enterrada_grave"], c["cruza"], c["solta"], c["nao_montou"] + c["sem_malha"]))
    L.append("")

    # tabela peca x cabine para as que tem problema
    L += ["## Peças com problema × cabine", "",
          "Célula = situação na cabine (prof. = quanto entra em m; folga = distância até a lataria em m). "
          "`—` = não cabe nessa cabine (regra da loja).", "",
          "| Peça | Encaixe | " + " | ".join(CABS) + " |", "| --- | --- | " + " | ".join("---" for _ in CABS) + " |"]
    for pid in sorted(by_part, key=lambda p: (slot_of[p], p)):
        if part_status[pid] in ("ok", "encosta", "nao_cabe"):
            continue
        cells = []
        for cab in CABS:
            r = next((x for x in by_part[pid] if x["cab"] == cab), None)
            if r is None or r.get("verdict") == "nao_cabe":
                cells.append("—")
                continue
            st = status_of(r)
            txt = {"enterrada_grave": "**GRAVE** %.3f" % max(r.get("depth", 0), r.get("cross_depth", 0)), "enterrada_leve": "leve %.3f" % max(r.get("depth", 0), r.get("cross_depth", 0)),
                   "solta": "solta %s" % ("%.3f" % r["gap"] if r.get("gap", -1) >= 0 else ">0.04"), "cruza": "cruza %d" % r.get("cross", 0),
                   "encosta": "encosta", "ok": "ok"}.get(st, st)
            if r.get("zones"):
                txt += " Z"
            cells.append(txt)
        note = BY_DESIGN.get(slot_of[pid], "")
        L.append("| `%s`%s | %s | %s |" % (pid, " (*)" if note else "", slot_of[pid], " | ".join(cells)))
    L += ["", "Z = toca zona protegida (ver tabela de zonas). (*) = encaixe que fica por cima/dentro de outra coisa por projeto.", ""]

    # cargas
    bd = d.get("bodies", [])
    if bd:
        bodies = sorted({r["body"] for r in bd})
        byp = defaultdict(dict)
        for r in bd:
            byp[r["part"]][r["body"]] = r
        L += ["## Peças da carga/lateral/traseira em cada carga (cabine chata; Canter no Canter)", "",
              "Só as peças com algum problema em alguma carga. A carga `base` está na tabela de cima.", "",
              "| Peça | " + " | ".join(bodies) + " |", "| --- | " + " | ".join("---" for _ in bodies) + " |"]
        for pid in sorted(byp, key=lambda p: (slot_of.get(p, ""), p)):
            sts = [status_of(r) for r in byp[pid].values()]
            if all(x in ("ok", "encosta") for x in sts):
                continue
            cells = []
            for b in bodies:
                r = byp[pid].get(b)
                if r is None:
                    cells.append("—")
                    continue
                st = status_of(r)
                cells.append({"enterrada_grave": "**GRAVE** %.3f" % max(r.get("depth", 0), r.get("cross_depth", 0)), "enterrada_leve": "leve %.3f" % max(r.get("depth", 0), r.get("cross_depth", 0)),
                              "solta": "solta %s" % ("%.3f" % r["gap"] if r.get("gap", -1) >= 0 else ">0.04"),
                              "cruza": "cruza %d" % r.get("cross", 0)}.get(st, st))
            L.append("| `%s` | %s |" % (pid, " | ".join(cells)))
        L += ["", "Combinações peça × carga: " + ", ".join("%s %d" % kv for kv in sorted(Counter(status_of(r) for r in bd).items())), ""]

    # zonas
    L += ["## Zonas protegidas tocadas (3+ pontos da peça dentro da zona)", "", "| Peça | Cabine | Zonas (pontos) |", "| --- | --- | --- |"]
    for r in sorted(d.get("matrix", []), key=lambda r: (r["part"], r["cab"])):
        if r.get("zones"):
            L.append("| `%s` | %s | %s |" % (r["part"], r["cab"], ", ".join(r["zones"])))
    L.append("")

    # tamanho
    ratios = defaultdict(list)
    for r in d.get("matrix", []):
        if r.get("ratio", -1) and r.get("ratio", -1) > 0:
            ratios[r.get("slot", "?")].append(r)
    L += ["## Tamanho (largura ou comprimento da peça ÷ o da cabine/carga) fora da família do encaixe", "",
          "Mediana do encaixe e as peças a mais de 0,15 dela (ou acima de 1,20).", "",
          "| Encaixe | Mediana | Peça | Cabine | Razão |", "| --- | --- | --- | --- | --- |"]
    for slot, rows in sorted(ratios.items()):
        med = statistics.median(x["ratio"] for x in rows)
        for x in sorted(rows, key=lambda r: (r["part"], r["cab"])):
            if abs(x["ratio"] - med) > 0.15 or x["ratio"] > 1.2:
                L.append("| %s | %.2f | `%s` | %s | %.2f |" % (slot, med, x["part"], x["cab"], x["ratio"]))
    L.append("")

    # aleatorias
    rnd = d.get("random", [])
    pc = Counter()
    pair_slots = defaultdict(list)
    for c in rnd:
        slots = {p["part"]: p.get("slot", "?") for p in c["parts"]}
        for p in c["pairs"]:
            st = p["verdict"] + ("_" + p["severity"] if p.get("severity") else "")
            pc[st] += 1
            if p["verdict"] == "enterrada":
                key = " × ".join(sorted([slots.get(p["a"], "?"), slots.get(p["b"], "?")]))
                pair_slots[key].append((c["tag"], c["body"], c["cab"], p))
    L += ["## 200 montagens aleatórias (semente 373): peça × peça", "",
          "Pares que se tocam: " + ", ".join("%s %d" % kv for kv in sorted(pc.items())), "",
          "| Encaixes | Pares enterrados (graves) | Pior | Exemplo |", "| --- | --- | --- | --- |"]
    for key, lst in sorted(pair_slots.items(), key=lambda kv: -len(kv[1])):
        graves = sum(1 for x in lst if x[3].get("severity") == "grave")
        w = max(lst, key=lambda x: x[3]["depth"])
        L.append("| %s | %d (%d) | %.3f m | `%s` × `%s` em %s/%s (%s) |" % (key, len(lst), graves, w[3]["depth"], w[3]["a"],
                 w[3]["b"], w[2], w[1], w[0]))
    L.append("")
    rs = Counter()
    for c in rnd:
        for p in c["parts"]:
            rs[status_of(p)] += 1
    L += ["Peça × caminhão dentro das montagens: " + ", ".join("%s %d" % kv for kv in sorted(rs.items())), ""]

    # estatico
    L += ["## Conferência estática (arquivos)", ""]
    iss_p = {k: v for k, v in sp.items() if v.get("issues")}
    L += ["### Peças (.tres, nomes, slot × encaixe): %d de %d com aviso" % (len(iss_p), len(sp)), ""]
    for k in sorted(iss_p):
        L.append("- `%s`%s: %s" % (k, " (retirada)" if sp[k].get("retired") else "", "; ".join(iss_p[k]["issues"])))
    same = [(k, v["same_look"]) for k, v in sp.items() if v.get("same_look")]
    L += ["", "### Mesma peça com outro nome (mesmo modelo e mesma variante de cor)", ""]
    done = set()
    for k, others in sorted(same):
        grp = tuple(sorted([k] + others))
        if grp in done:
            continue
        done.add(grp)
        L.append("- " + ", ".join("`%s`%s" % (g, " (retirada)" if sp.get(g, {}).get("retired") else "") for g in grp))
    L += ["", "### Modelos com geometria idêntica e ids diferentes", ""]
    for grp in d.get("same_geometry", []):
        L.append("- " + ", ".join("`%s`" % g for g in grp))
    iss_m = {k: v for k, v in sm.items() if v.get("issues")}
    L += ["", "### Modelos (.glb): %d de %d com aviso" % (len(iss_m), len(sm)), ""]
    kinds = Counter()
    for v in iss_m.values():
        for i in v["issues"]:
            kinds[i.split(" (")[0].split(":")[0].lstrip("0123456789 ")] += 1
    L += ["| Tipo de aviso | Modelos |", "| --- | --- |"]
    for k, n in kinds.most_common():
        L.append("| %s | %d |" % (k, n))
    L.append("")
    for k in sorted(iss_m):
        L.append("- `%s` (%d tri): %s" % (k, iss_m[k].get("tris", 0), "; ".join(iss_m[k]["issues"])))
    L.append("")
    mo = d.get("mounted", {})
    L += ["### Peça montada (já esticada/encaixada, numa cabine): z-fighting e normais", "",
          "zf = pares de faces da peça no mesmo plano com materiais diferentes; rep = faces repetidas (mesmo material); "
          "lataria = faces da peça coladas na lataria (< 1 mm, mesma frente); virados = triângulos com a luz invertida.", "",
          "| Peça | Cabine | zf | rep | lataria | virados | Materiais que brigam |", "| --- | --- | --- | --- | --- | --- | --- |"]
    for k in sorted(mo):
        v = mo[k]
        if v.get("zfight") or v.get("dup_faces") or v.get("zfight_body") or v.get("flipped"):
            L.append("| `%s` | %s | %d | %d | %d | %d | %s |" % (k, v["cab"], v["zfight"], v["dup_faces"], v["zfight_body"],
                     v["flipped"], ", ".join("%s (%d)" % kv for kv in v.get("by_mat", {}).items())))
    L.append("")
    col = [k for k, v in sm.items() if v.get("collision", 0) > 0]
    L += ["Modelos com nó de colisão (CollisionShape/StaticBody): %d. Sem textura: as peças usam cor sólida por "
          "material (decisão do pipeline), então \"sem textura\" só é problema quando o material deveria ter arte." % len(col), ""]
    open(pm, "w", encoding="utf-8").write("\n".join(L))
    print("resumo matriz (pecas):", dict(cnt))
    print("combinacoes:", dict(cc))
    print("pares aleatorios:", dict(pc))
    print("estatico: pecas com aviso %d/%d, modelos com aviso %d/%d" % (len(iss_p), len(sp), len(iss_m), len(sm)))
    print("gravado", pm)


if __name__ == "__main__":
    main()
