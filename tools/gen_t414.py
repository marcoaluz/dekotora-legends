#!/usr/bin/env python
"""T-414: gera no ElevenLabs a identidade sonora (largada, chegada, assinatura musical) e guarda os ORIGINAIS.

Reaproveita a logica de chave/chamada de tools/gen_audio.py (a chave vem de .chaves.env e NUNCA e impressa).
Uso (raiz do projeto):
    python tools/gen_t414.py --credits                      # mostra creditos usados/limite
    python tools/gen_t414.py --gen start_a:start:1          # id : tipo : numero da variacao (prompts em PROMPTS)
    python tools/gen_t414.py --probe-format sfx             # testa formatos de saida (sem gastar se falhar)
Cada geracao grava docs/audio_t414/originais/<id>.<ext> + <id>.json (prompt, duracao pedida, custo medido).
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio as ga  # noqa: E402

OUT = os.path.join(ga.ROOT, "docs", "audio_t414", "originais")
PROMPTS = os.path.join(HERE, "t414_prompts.json")


def credits(key):
    req = urllib.request.Request(ga.API + "/v1/user/subscription", headers={"xi-api-key": key})
    with urllib.request.urlopen(req, timeout=30) as r:
        d = json.load(r)
    return int(d["character_count"]), int(d["character_limit"])


def call(path, body, key, fmt_accept="audio/mpeg"):
    req = urllib.request.Request(ga.API + path, data=json.dumps(body).encode("utf-8"), method="POST",
                                 headers={"xi-api-key": key, "Content-Type": "application/json", "Accept": fmt_accept})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def gen_one(item, key, fmt):
    """item: {id, kind: sfx|music, prompt, seconds, influence}. Devolve (bytes, ext)."""
    if item["kind"] == "sfx":
        body = {"text": item["prompt"], "duration_seconds": item["seconds"],
                "prompt_influence": item.get("influence", 0.6), "model_id": "eleven_text_to_sound_v2"}
        path = "/v1/sound-generation?output_format=" + fmt
    else:
        body = {"prompt": item["prompt"], "music_length_ms": int(item["seconds"] * 1000), "force_instrumental": True}
        path = "/v1/music?output_format=" + fmt
    data = call(path, body, key)
    return data, ("wav" if fmt.startswith("wav") else "mp3" if fmt.startswith("mp3") else "pcm")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--credits", action="store_true")
    ap.add_argument("--gen", default="", help="ids separados por virgula (de t414_prompts.json)")
    ap.add_argument("--format", default="mp3_44100_192")
    ap.add_argument("--stop-at", type=int, default=8000, help="teto de creditos desta tarefa (gastos acima disso: para)")
    args = ap.parse_args()
    key = ga.load_key()
    if args.credits:
        u, l = credits(key)
        print("creditos usados %d de %d (restam %d)" % (u, l, l - u))
        return
    items = {i["id"]: i for i in json.load(open(PROMPTS, encoding="utf-8"))}
    base, limit = credits(key)
    state = os.path.join(OUT, "_gasto.json")
    spent_total = json.load(open(state))["spent"] if os.path.exists(state) else 0
    for iid in [x for x in args.gen.split(",") if x]:
        it = items[iid]
        if spent_total >= args.stop_at:
            print("TETO atingido (%d); parando antes de %s" % (spent_total, iid))
            break
        before, _ = credits(key)
        try:
            data, ext = gen_one(it, key, args.format)
        except urllib.error.HTTPError as e:
            print("FALHOU %s: HTTP %d %s" % (iid, e.code, e.read()[:300].decode("utf-8", "replace")))
            continue
        after, _ = credits(key)
        cost = after - before
        spent_total += cost
        with open(os.path.join(OUT, iid + "." + ext), "wb") as f:
            f.write(data)
        meta = dict(it, cost_credits=cost, format=args.format, bytes=len(data))
        json.dump(meta, open(os.path.join(OUT, iid + ".json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
        json.dump({"spent": spent_total}, open(state, "w"))
        print("OK %s: %d bytes, custo %d creditos (total tarefa %d, conta %d/%d)" % (iid, len(data), cost, spent_total, after, limit))


if __name__ == "__main__":
    main()
