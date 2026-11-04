#!/usr/bin/env python
"""T-294: other SPEAKERS from the ElevenLabs Voice Library (shared voices), so each character is a different person and
not the same designed timbre in another mood.

    python tools/voice_library.py --fetch            # listing (language=ja) + free previews, decoded to WAV (no credits)
    python tools/voice_library.py --add rookie_m18=<library voice_id>   # adds it to the account as a CANDIDATE (_v2)
    python tools/voice_library.py --list             # candidates saved in elevenlabs_voices.json
    python tools/voice_library.py --export           # game/assets/audio/voices_v2/candidates.json (voice test scene)

Only voices that are usable for the game are downloaded: locale ja-JP, credit rate 1.0 (no surcharge), no live
moderation (it can block the aggressive race lines), notice period >= 365 days (how long the account keeps the voice
if its owner removes it from the library). The account is a paid plan (Creator), which is what gives commercial rights
to the generated audio under the ElevenLabs Terms, Prohibited Use Policy and Voice Library Addendum; see
docs/AUDIO_FONTES.md. Names and descriptions of library voices are NOT copied into the game or docs (they can be a real
person's name): only the voice_id, the owner id and the library labels. Previews: audio_src/voices/library/ (outside Git).
Candidates go to cfg["candidates"][<voice>] and never replace the voice in use (cfg["voices"]) until Marco approves.
"""
import argparse
import json
import os
import sys
import time
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio  # noqa: E402
from gen_voices import RAW, load_cfg, request, run_post, save_cfg  # noqa: E402

LIB = os.path.join(RAW, "library")
LISTING = os.path.join(LIB, "listing.json")
SKIP_WORDS = ("impression", "imitat", "parody", "like the", "sounds like", "そっくり", "モノマネ", "ものまね", "風の声")


def usable(v):
    desc = (v.get("description") or "").lower() + " " + (v.get("name") or "").lower()
    for neg in ("not an actor's impression", "not an actor’s impression", "not an impression", "no impression"):
        desc = desc.replace(neg, "")  # a voice that says it is NOT an impersonation is fine
    return (v.get("locale") == "ja-JP" and float(v.get("rate") or 1.0) == 1.0 and not v.get("live_moderation_enabled")
            and (v.get("notice_period") or 0) >= 365 and not any(w in desc for w in SKIP_WORDS))


def labels(v):
    return {k: v.get(k) for k in ("gender", "age", "accent", "descriptive", "use_case", "category", "locale")}


def fetch(key):
    os.makedirs(os.path.join(LIB, "mp3"), exist_ok=True)
    allv = {}
    for gender in ("male", "female"):
        for page in range(20):
            q = urllib.parse.urlencode({"language": "ja", "gender": gender, "page_size": 100, "page": page})
            r = json.loads(request("/v1/shared-voices?" + q, key))
            for v in r["voices"]:
                allv[v["voice_id"]] = v
            if not r.get("has_more"):
                break
    rows = sorted(allv.values(), key=lambda v: v["voice_id"])
    with open(LISTING, "w", encoding="utf-8") as f:
        json.dump(rows, f, ensure_ascii=False, indent=1)
    keep = [v for v in rows if usable(v)]
    print("biblioteca: %d vozes em japonês, %d usáveis (ja-JP, custo 1x, sem moderação, aviso >= 365 dias)"
          % (len(rows), len(keep)))
    jobs = []
    for n, v in enumerate(keep, 1):
        mp3 = os.path.join(LIB, "mp3", v["voice_id"] + ".mp3")
        wav = os.path.join(LIB, "wav", v["voice_id"] + ".wav")
        if not os.path.exists(mp3) and v.get("preview_url"):
            try:
                with urllib.request.urlopen(v["preview_url"], timeout=60) as r:  # free static preview, no key
                    data = r.read()
                with open(mp3, "wb") as f:
                    f.write(data)
                time.sleep(0.1)
            except Exception as e:  # noqa: BLE001
                print("  prévia %s falhou: %s" % (v["voice_id"], e))
                continue
        if os.path.exists(mp3) and not os.path.exists(wav):
            jobs.append({"src": mp3, "dst": wav, "wav": True})
        if n % 50 == 0:
            print("  %d/%d prévias" % (n, len(keep)))
    for i in range(0, len(jobs), 80):
        run_post(jobs[i:i + 80])
    print("prévias em WAV: %d" % len([v for v in keep if os.path.exists(os.path.join(LIB, "wav", v["voice_id"] + ".wav"))]))


def listing():
    with open(LISTING, encoding="utf-8") as f:
        return {v["voice_id"]: v for v in json.load(f)}


def add(key, cfg, vid, lib_id, model="eleven_v4"):
    v = listing()[lib_id]
    if not usable(v):
        sys.exit("%s não passa no filtro de uso (locale/custo/moderação/aviso)" % lib_id)
    cand = cfg.setdefault("candidates", {})
    if vid in cand and cand[vid].get("library_voice_id") == lib_id:
        print("%s já é candidata de %s" % (lib_id, vid))
        return
    res = json.loads(request("/v1/voices/add/%s/%s" % (v["public_owner_id"], lib_id), key,
                             {"new_name": "Kaido Bakuso %s_v2" % vid}))
    sub = json.loads(request("/v1/user/subscription", key))
    cand[vid] = {
        "elevenlabs_voice_id": res.get("voice_id", lib_id), "source": "voice_library", "library_voice_id": lib_id,
        "public_owner_id": v["public_owner_id"], "labels": labels(v), "tts_model": model,
        "license": {"plan": sub.get("tier"), "rate": v.get("rate"), "live_moderation": bool(v.get("live_moderation_enabled")),
                    "notice_period_days": v.get("notice_period"), "free_users_allowed": v.get("free_users_allowed"),
                    "terms": "ElevenLabs Terms of Service + Prohibited Use Policy + Voice Library Addendum (paid plan: "
                             "commercial use of the generated audio)"},
        "voice_settings": {"stability": 0.5, "similarity_boost": 0.75, "style": 0.0, "use_speaker_boost": True},
        "added": time.strftime("%Y-%m-%d")}
    if vid in cfg["voices"] and cfg["voices"][vid].get("tag_map"):
        cand[vid]["tag_map"] = dict(cfg["voices"][vid]["tag_map"])
    save_cfg(cfg)
    print("candidata %s_v2 = biblioteca %s (%s) adicionada; voice_id %s" % (vid, lib_id, labels(v), cand[vid]["elevenlabs_voice_id"]))


def export(cfg):
    """candidates.json for the voice test scene (VoiceCandidates): label + the candidate's own wording per line."""
    out = {"_about": "T-294: candidatas (outro falante) para o Marco ouvir na cena voice_test (botão NOVA). Gerado por "
                     "tools/voice_library.py --export; não edite à mão.", "voices": {}}
    for vid, c in sorted(cfg.get("candidates", {}).items()):
        out["voices"][vid] = {"label": c.get("label_pt", ""), "library_voice_id": c["library_voice_id"],
                              "lines": {lid: {k: t[k] for k in ("ja", "romaji", "pt")}
                                        for lid, t in sorted(c.get("sample_text", {}).items())}}
    d = os.path.join(os.path.dirname(HERE), "game", "assets", "audio", "voices_v2")
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "candidates.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print("candidates.json: %d candidatas" % len(out["voices"]))


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--fetch", action="store_true")
    ap.add_argument("--add", default="", help="voz=voice_id_da_biblioteca[,voz=...]")
    ap.add_argument("--model", default="eleven_v4", help="modelo de fala da candidata (padrão eleven_v4)")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--export", action="store_true")
    args = ap.parse_args()
    cfg = load_cfg()
    if args.list:
        for vid, c in sorted(cfg.get("candidates", {}).items()):
            print("%-12s %s %s %s" % (vid, c["library_voice_id"], c["tts_model"], c["labels"]))
        return
    if args.export:
        export(cfg)
        return
    key = gen_audio.load_key()
    if args.fetch:
        fetch(key)
    for pair in [p for p in args.add.split(",") if p]:
        vid, lib_id = pair.split("=")
        add(key, cfg, vid, lib_id, args.model)


if __name__ == "__main__":
    main()
