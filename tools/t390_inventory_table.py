"""T-390: monta a tabela (Markdown) dos modelos da Meshy convertidos, lendo os .json gravados por
blender/scripts/build_t390_meshy.py. Só biblioteca padrão.

Uso (raiz do projeto):  python -I tools/t390_inventory_table.py [SAIDA.md]
Sem SAIDA, imprime na tela.
"""
import glob
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIRS = ["game/assets/vehicles/dekotora/interior/meshy", "game/assets/vehicles/dekotora/accessories/meshy",
        "game/assets/props/workshop"]


def tex(t):
    if not t:
        return "-"
    return "%d" % t[0]


def main():
    rows = []
    for d in DIRS:
        for p in sorted(glob.glob(os.path.join(ROOT, d, "*.json"))):
            with open(p, encoding="utf-8") as fh:
                rows.append((d, json.load(fh)))
    out = ["| id | modelo Meshy | classe | triângulos (orig. → jogo) | LOD1 | tamanho L x A x P (m) | pivô | "
           "cor / ORM / normal / emissão (px) | .glb (KB) |",
           "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for d, j in rows:
        t = j["textures"]
        s = j["size_m"]
        lod = str(j["lod1"]["tris"]) if "lod1" in j else "-"
        out.append("| `%s` | %s | %s | %s → %s | %s | %.2f x %.2f x %.2f | %s | %s / %s / %s / %s | %d |" % (
            j["id"], j["source_name"], j["class"], "{:,}".format(j["source_tris"]).replace(",", "."),
            "{:,}".format(j["tris"]).replace(",", "."), lod, s[0], s[1], s[2], j["pivot"], tex(t.get("albedo")),
            tex(t.get("orm")), tex(t.get("normal")), tex(t.get("emission")), j.get("glb_bytes", 0) // 1024))
    text = "\n".join(out) + "\n"
    if len(sys.argv) > 1:
        with open(sys.argv[1], "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text)
    else:
        sys.stdout.buffer.write(text.encode("utf-8"))


main()
