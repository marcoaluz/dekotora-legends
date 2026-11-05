#!/usr/bin/env python
"""T-295: transcribes (ElevenLabs Scribe, ~6 credits per file) the lines in the game and picks the take by the
transcription: when the kept take does not say the text, the other take(s) are transcribed and the best one wins
(written to cfg["take_picks"] and copied into the game). Lines no take says right are listed for regeneration.

    python tools/voice_verify_t295.py --voice aniki_m40,oyaji_m60 [--skip 01,17,30]

Comparison: punctuation, long-vowel marks and small kana dropped, katakana -> hiragana, then difflib ratio of the
kana-ish strings (kanji in the text are compared as written, so a different kanji for the same sound lowers the
score a little: the threshold is low, and the report shows both texts for a human look). No numpy needed.
"""
import argparse
import csv
import difflib
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio  # noqa: E402
import gen_voices as gv  # noqa: E402

REPORT = os.path.join(gv.RAW, "verify_t295.json")
DROP = re.compile(r"[\s、。！？!?…・「」『』（）()ー〜~ァィゥェォッャュョヮっゃゅょぁぃぅぇぉ,.\-']")


def norm(t):
    t = re.sub(r"\[[^\]]*\]", "", t)
    t = "".join(chr(ord(c) - 0x60) if "ァ" <= c <= "ヶ" else c for c in t)
    return DROP.sub("", t)


def score(heard, want):
    a, b = norm(heard), norm(want)
    return difflib.SequenceMatcher(None, a, b).ratio() if a and b else 0.0


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--voice", default="")
    ap.add_argument("--skip", default="01,17,30", help="falas já conferidas (amostras da T-294)")
    ap.add_argument("--only", default="", help="só estas falas (voz_fala, ...)")
    ap.add_argument("--min", type=float, default=0.55, help="nota mínima da transcrição")
    args = ap.parse_args()
    key = gen_audio.load_key()
    cfg = gv.load_cfg()
    rows = [r for r in gv.load_rows() if r["voz"] in args.voice.split(",") and r["id_fala"] not in args.skip.split(",")]
    if args.only:
        rows = [r for r in gv.load_rows() if r["name"] in args.only.split(",")]
    rep = json.load(open(REPORT, encoding="utf-8")) if os.path.exists(REPORT) else {}
    u0, _ = gv.credits(key)
    bad = []
    for r in rows:
        if not os.path.exists(gv.out_path(r)):
            continue
        want = r["japones"]
        lang, prob, heard = gv.transcribe(gv.out_path(r), key)
        sc = score(heard, want)
        entry = {"kept": {"heard": heard, "score": round(sc, 2), "lang": lang}}
        if sc < args.min:
            # try the other takes (already post-processed next to the mp3 by place())
            best = (sc, None, heard)
            for mp3 in gv.raw_takes(r):
                ogg = mp3[:-4] + ".ogg"
                if not os.path.exists(ogg):
                    continue
                if open(ogg, "rb").read() == open(gv.out_path(r), "rb").read():
                    continue
                l2, p2, h2 = gv.transcribe(ogg, key)
                s2 = score(h2, want)
                entry.setdefault("others", {})[os.path.basename(mp3)] = {"heard": h2, "score": round(s2, 2)}
                if s2 > best[0]:
                    best = (s2, mp3, h2)
            if best[1]:
                shutil.copyfile(best[1][:-4] + ".ogg", gv.out_path(r))
                n = int(re.search(r"_t(\d+)\.mp3$", best[1]).group(1))
                cfg.setdefault("take_picks", {})[r["name"]] = n
                entry["picked"] = n
                sc, heard = best[0], best[2]
        entry["final_score"] = round(sc, 2)
        rep[r["name"]] = entry
        flag = "OK  " if sc >= args.min else "RUIM"
        if sc < args.min:
            bad.append(r["name"])
        print("%s %-16s %.2f ouvido: %s | texto: %s%s" % (flag, r["name"], sc, heard, want,
                                                       "  (trocou p/ t%d)" % entry["picked"] if "picked" in entry else ""))
    gv.save_cfg(cfg)
    with open(REPORT, "w", encoding="utf-8") as f:
        json.dump(rep, f, ensure_ascii=False, indent=1)
    u1, _ = gv.credits(key)
    print("ruins (regerar): %s" % (",".join(bad) or "nenhuma"))
    print("créditos da transcrição: %d (o contador atrasa)" % (u1 - u0))


if __name__ == "__main__":
    main()
