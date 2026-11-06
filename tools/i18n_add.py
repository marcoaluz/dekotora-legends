#!/usr/bin/env python
"""Adds (or updates) keys in game/data/i18n/pt-BR.json without reformatting the file (T-308).

Usage (project root):  python -I tools/i18n_add.py AFTER_KEY NEW_KEYS.json [--lang en]
NEW_KEYS.json = {"key": "text", ...} (UTF-8). New keys go right after AFTER_KEY, in the given order; a key that
already exists has its text replaced in place. The result is checked with json.loads before writing.
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, "game", "data", "i18n", "pt-BR.json")


def line(k, v):
    return " %s: %s," % (json.dumps(k, ensure_ascii=False), json.dumps(v, ensure_ascii=False))


def main(after, keys_path, lang="pt-BR"):
    global PATH
    PATH = os.path.join(ROOT, "game", "data", "i18n", lang + ".json")
    new = json.load(open(keys_path, encoding="utf-8"))
    with open(PATH, encoding="utf-8", newline="") as f:
        lines = f.read().split("\n")
    index = {}
    for i, l in enumerate(lines):
        s = l.strip()
        if s.startswith('"') and '":' in s:
            index[json.loads(s.split('":', 1)[0] + '"')] = i
    if after not in index:
        sys.exit("chave nao encontrada: " + after)
    insert = []
    for k, v in new.items():
        if k in index:
            i = index[k]
            end = "," if lines[i].rstrip().endswith(",") else ""
            lines[i] = line(k, v)[:-1] + end
        else:
            insert.append(line(k, v))
    at = index[after] + 1
    if not lines[index[after]].rstrip().endswith(","):
        lines[index[after]] += ","
        if insert:
            insert[-1] = insert[-1][:-1]
    lines[at:at] = insert
    text = "\n".join(lines)
    json.loads(text)
    with open(PATH, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print("i18n: %d novas, %d trocadas" % (len(insert), len(new) - len(insert)))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[sys.argv.index("--lang") + 1] if "--lang" in sys.argv else "pt-BR")
