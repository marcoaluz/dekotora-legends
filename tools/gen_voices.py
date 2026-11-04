#!/usr/bin/env python
"""T-277: gera as vozes dos rivais no ElevenLabs a partir de docs/audio_vozes.csv (fonte: tools/gen_voice_data_t276.py).

Uso (na raiz do projeto, Python do sistema SEM -I: precisa do numpy do usuário; o pós-processo roda no Blender):
    python tools/gen_voices.py --status                      # créditos, o que falta e o custo estimado
    python tools/gen_voices.py --design yankii_m35            # Voice Design: 3 prévias, escolhe pelo tom, salva a voz
    python tools/gen_voices.py --design anego_f30 --pick 2    # salva a prévia 2 (em vez da escolha automática)
    python tools/gen_voices.py --design boss_m50 --previews-only   # T-292: só as 3 prévias (ouvir/analisar antes)
    python tools/gen_voices.py --adopt boss_m50 --pick 3      # cria a voz com a prévia 3 já salva (sem novo Voice Design)
    python tools/gen_voices.py --only yankii_m35_01,oyaji_m60_30   # gera estas falas
    python tools/gen_voices.py --voice anego_f30 --takes 2    # gera as que faltam da voz (2 tomadas, fica a melhor)
    python tools/gen_voices.py --wave 1 --force               # regrava a leva 1 inteira
    python tools/gen_voices.py --check                        # mede a duração dos .ogg que existem (Blender)
    python tools/gen_voices.py --only a,b --verify            # + transcreve no ElevenLabs (idioma e texto)
    python tools/gen_voices.py --durations                    # T-280: grava a duração real de cada .ogg nos dados
                                                              # (audio_durations.json -> VoiceDef.audio_durations)
    python tools/gen_voices.py --candidate --only rookie_m18_01,rookie_m18_17 --takes 2 --verify
                                  # T-294: amostras da CANDIDATA (cfg["candidates"], outro falante da biblioteca) em
                                  # game/assets/audio/voices_v2/<voz>/ (não toca na voz em uso nem nos dados do jogo)

A chave vem de .chaves.env (ELEVENLABS_API_KEY) pelo tools/gen_audio.py e NUNCA é impressa. Os voice_ids (não são
segredo) ficam em game/data/voices/elevenlabs_voices.json. Tomadas brutas (MP3) e prévias ficam em audio_src/voices/
(fora do Git). Cada fala final: game/assets/audio/voices/<voz>/<voz>_<fala>.ogg, mono 44,1 kHz, silêncio cortado,
volume igualado (tools/voice_post.py). A tomada escolhida é a que fica dentro de 0,6–2,5 s e mais perto da duração alvo.
"""
import argparse
import base64
import csv
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import uuid
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio  # noqa: E402  (load_key, usage)

ROOT = os.path.dirname(HERE)
CSV = os.path.join(ROOT, "docs", "audio_vozes.csv")
VOICES_JSON = os.path.join(ROOT, "game", "data", "voices", "elevenlabs_voices.json")
VOICE_TRES = os.path.join(ROOT, "game", "data", "voices", "voices", "%s.tres")
OUT = os.path.join(ROOT, "game", "assets", "audio", "voices")
OUT_V2 = os.path.join(ROOT, "game", "assets", "audio", "voices_v2")  # T-294: candidates, heard side by side
RAW = os.path.join(ROOT, "audio_src", "voices")
POST = os.path.join(HERE, "voice_post.py")
DURATIONS_JSON = os.path.join(ROOT, "game", "data", "voices", "audio_durations.json")
GEN_DATA = os.path.join(HERE, "gen_voice_data_t276.py")
API = gen_audio.API
MIN_S, MAX_S = 0.6, 2.5
TTS_FORMAT = "mp3_44100_192"
DESIGN_MODEL = "eleven_ttv_v3"
# Pitch the auto pick aims for (median F0 of the preview, Hz) and whether a rough voice is preferred.
F0_TARGET = {"m60": 85.0, "m40": 100.0, "m35": 110.0, "m30": 120.0, "m20": 135.0, "m19": 140.0,
             "f60": 170.0, "f30": 185.0, "f32": 200.0, "f22": 230.0, "f18": 260.0}
ROUGH = {"yankii_m35", "yankii_m20", "yankii_f22", "oyaji_f60", "oyaji_m60", "aniki_m40"}
# T-278: the road-shouting aniki_m40 is designed loud, so its preview sits high. T-280: the calm reigi_f32 (the sultry
# T-278 version was rejected) aims at a natural adult woman, neither low and smoky nor girlish; no rough bonus.
F0_VOICE = {"reigi_f32": 195.0, "aniki_m40": 175.0,
            # T-292: the six original dramatic voices (deep villain, low flat leader, bright young shouter; calm low
            # woman, clear strong young woman, soft young girl)
            "boss_m50": 85.0, "leader_m35": 105.0, "rookie_m18": 150.0,
            "cool_f30": 180.0, "fierce_f20": 235.0, "gentle_f18": 250.0}
ROUGH.add("boss_m50")
# T-292: pitch spread preference (+1 = lively, wide melody; -1 = flat, monotone). The score adds -0.03 * pref * IQR of
# the preview's F0 in semitones, so the monotone leader picks the flattest preview and the rookie the liveliest one.
SPREAD_PREF = {"leader_m35": -1.0, "cool_f30": -1.0, "boss_m50": -0.5, "rookie_m18": 1.0, "fierce_f20": 1.0}
# T-292: TTS settings saved with the voice (v3 stability is 0.0 creative / 0.5 natural / 1.0 robust; speed 0.7..1.2).
DESIGN_SETTINGS = {"boss_m50": {"speed": 0.92}, "leader_m35": {"stability": 1.0}, "cool_f30": {"stability": 1.0},
                   "gentle_f18": {"speed": 0.95}}


def blender_exe():
    return os.environ.get("BLENDER") or r"D:\Blender\blender.exe"


def load_rows():
    with open(CSV, encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    for r in rows:
        r["name"] = "%s_%s" % (r["voz"], r["id_fala"])
        r["dur"] = float(r["duracao_alvo_s"])
    return rows


def load_cfg():
    if os.path.exists(VOICES_JSON):
        with open(VOICES_JSON, encoding="utf-8") as f:
            return json.load(f)
    return {"_about": "T-277: vozes do ElevenLabs por voz do jogo (voice_id NÃO é segredo; a chave fica em .chaves.env). "
                      "Gerado por tools/gen_voices.py --design.",
            "tts_model": "eleven_v3", "language": "ja", "voices": {}}


def save_cfg(cfg):
    os.makedirs(os.path.dirname(VOICES_JSON), exist_ok=True)
    with open(VOICES_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(cfg, f, ensure_ascii=False, indent=2)
        f.write("\n")


def design_prompt(vid):
    with open(VOICE_TRES % vid, encoding="utf-8") as f:
        m = re.search(r'^design_prompt = "(.*)"\s*$', f.read(), re.M)
    return m.group(1).replace('\\"', '"')


def request(path, key, body=None, accept="application/json", timeout=300, raw_body=None, ctype="application/json"):
    data = raw_body if raw_body is not None else (json.dumps(body).encode("utf-8") if body is not None else None)
    for attempt in range(6):
        req = urllib.request.Request(API + path, data=data, method="POST" if data is not None else "GET",
                                     headers={"xi-api-key": key, "Content-Type": ctype, "Accept": accept})
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code in (409, 429, 503) and attempt < 5:
                time.sleep(4 * (attempt + 1))
                continue
            raise RuntimeError("HTTP %d %s" % (e.code, e.read()[:300].decode("utf-8", "replace"))) from None


def credits(key):
    used, limit = gen_audio.usage(key)
    return used, limit


# ---------- Voice Design ----------

def f0_stats(pcm, rate):
    """Median F0 (Hz), aperiodicity (YIN dip; higher = rougher/breathier) and pitch spread (IQR of F0 in semitones;
    low = monotone) of the voiced 40 ms frames (YIN)."""
    import numpy as np
    x = np.frombuffer(pcm, dtype="<i2").astype(np.float64) / 32768.0
    w, hop = int(rate * 0.04), int(rate * 0.01)
    tmin, tmax = int(rate / 500), int(rate / 60)
    starts = range(0, len(x) - w - tmax, hop)
    en = np.array([np.sqrt(np.mean(x[i:i + w] ** 2)) for i in starts])
    if en.size == 0:
        return 0.0, 0.0, 0.0
    f0s, ap = [], []
    for i, e in zip(starts, en):
        if e < en.max() * 0.12:
            continue
        f = x[i:i + w + tmax]
        d = np.array([np.sum((f[:w] - f[t:t + w]) ** 2) for t in range(tmax + 1)])
        c = np.ones_like(d)
        c[1:] = d[1:] * np.arange(1, tmax + 1) / np.maximum(np.cumsum(d[1:]), 1e-12)
        idx = np.nonzero(c[tmin:] < 0.15)[0]
        if idx.size == 0:
            continue
        t = tmin + int(idx[0])
        while t + 1 < len(c) and c[t + 1] < c[t]:
            t += 1
        f0s.append(rate / t)
        ap.append(c[t])
    if not f0s:
        return 0.0, 0.0, 0.0
    st = 12.0 * np.log2(np.array(f0s) / np.median(f0s))
    return float(np.median(f0s)), float(np.median(ap)), float(np.percentile(st, 75) - np.percentile(st, 25))


# Calm in-character preview (the designed voice keeps the preview's manner, so no shouting here: the v3 tags of
# each line add the shouting later). Register = rough male / rough female / veteran m / veteran f / polite (keigo).
PREVIEW = {
    "rough_m": "おう、俺は毎晩この高速を走ってんだ。デコトラの電飾は俺の誇りよ。遅えトラックは後ろで指くわえて見てな。"
               "エンジンの音を聞きゃあ、俺の本気がわかるだろ。今夜も峠を一番で抜けてやるぜ。文句があるなら、ついてこいよ。",
    "rough_f": "あたしは毎晩この高速を走ってるの。デコトラの電飾はあたしの誇りよ。遅いトラックは後ろで見てなさい。"
               "エンジンの音を聞けば、本気だってわかるでしょ。今夜も峠を一番で抜けてみせるわ。文句があるなら、ついてきな。",
    "veteran_m": "この道を走って、もう四十年になる。若い連中はすぐに飛ばしたがるが、峠は焦った者から落ちていくもんだ。"
                 "デコトラの灯りは、仲間への挨拶よ。わしの後ろを走るなら、よく見て、よく覚えておけ。勝負はそれからだ。",
    "veteran_f": "この道を走って、もう四十年になるわね。若い子たちはすぐに飛ばしたがるけど、峠は焦った者から落ちていくの。"
                 "デコトラの灯りは、仲間への挨拶よ。あたしの後ろを走るなら、よく見て覚えておきなさい。勝負はそれからよ。",
    "polite": "本日はよろしくお願いいたします。私はこの道を十年走ってまいりました。デコトラの電飾は、私にとって大切な誇りです。"
              "ですが、勝負となれば手加減はいたしません。遅れた方は、どうぞ後ろからご覧ください。最後までついてきてくださいね。",
    # T-280: calm, firm, courteous professional (the T-278 sultry onee-san preview was rejected by Marco: "estranho")
    "calm_polite_f": "本日はよろしくお願いいたします。私はこの国道を十年、毎晩走ってまいりました。荷物は時間どおりに、必ずお届けします。"
                     "デコトラの灯りは、私にとって大切な誇りです。勝負となれば、手加減はいたしません。どうぞ、最後までついてきてください。",
    # T-278: road trucker talking loud over the diesel and the wind (raised voice in full sentences, not bare shouts:
    # a preview made only of shouts came out in the wrong language in T-277)
    "road_loud_m": "おーい、聞こえるか！エンジンがうるせえから、でけえ声で言うぞ！俺は二十年、この国道を走りっぱなしだ！"
                   "喉なんかとっくに潰れちまったよ！雨でも雪でも、荷物は必ず届けるんだ！遅えやつは、さっさと道を空けやがれ！",
    # T-292: one in-character preview per original dramatic voice (full sentences, no bare shouts)
    "somber_m": "ふん…この峠を、俺より速く走れる者などいない。貴様らのトラックは、ただの鉄くずだ。デコトラの光も、俺の前では色あせて見える。"
                "せいぜい後ろで、俺の背中を眺めているがいい。力の差というものを、ゆっくりと教えてやろう。",
    "leader_m": "俺はこの車団を率いている。感情で走る者は、すぐに道を誤る。必要なのは、冷静な判断だけだ。"
                "命令には従え。遅れる者は置いていく。今夜の峠も、予定どおりに抜ける。デコトラの灯りは、仲間の位置を示す印にすぎない。それだけだ。",
    # T-292 (2nd design): fewer exclamations, the 1st preview (all shouts) came out 270-350 Hz, boyish
    "rookie_m": "俺はまだ新人だけど、走りには自信があるんだ。先輩たちには、毎晩この峠で負けてばかりさ。"
                "でも、何回負けたって、また走るだけだ。今夜こそ一番になってやる！デコトラの電飾を光らせて、全員まとめて抜いてやるぜ！",
    "cool_f": "私はこの国道を、毎晩ひとりで走っているわ。焦る必要はないの。道はいつも、静かに答えを教えてくれる。"
              "デコトラの灯りは、私にとって大切な誇り。勝負となれば、手加減はしない。ついてこられるなら、どうぞ。最後まで、静かに見ていてあげる。",
    "fierce_f": "ちょっと、あたしをなめないでよね！この峠は、あたしが一番速いんだから！デコトラの電飾だって、誰にも負けないわ。"
                "邪魔する人は、まとめて抜いてあげる。文句があるなら、かかってきなさいよ！あたしは逃げも隠れもしないから！",
    # T-292 (2nd design): calmer and longer sentences, the 1st preview came out 420-450 Hz, childish
    "gentle_f": "あの…はじめまして。私は、まだトラックに乗って一年なんです。夜の国道で見たデコトラの灯りが、とてもきれいで…"
                "それで、この道を走ることにしました。少し怖いですけど、自分のペースでがんばります。今夜は、どうぞよろしくお願いします。",
}
PREVIEW_VOICE = {"reigi_f32": "calm_polite_f", "aniki_m40": "road_loud_m", "boss_m50": "somber_m",
                 "leader_m35": "leader_m", "rookie_m18": "rookie_m", "cool_f30": "cool_f", "fierce_f20": "fierce_f",
                 "gentle_f18": "gentle_f"}


def preview_text(vid):
    if vid in PREVIEW_VOICE:
        return PREVIEW[PREVIEW_VOICE[vid]]
    arch, band = vid.split("_")[0], vid.split("_")[1]
    female = band.startswith("f")
    if arch == "reigi":
        return PREVIEW["polite"]
    if arch == "oyaji":
        return PREVIEW["veteran_f" if female else "veteran_m"]
    return PREVIEW["rough_f" if female else "rough_m"]


def delete_voice(voice_id, key):
    req = urllib.request.Request(API + "/v1/voices/" + voice_id, method="DELETE", headers={"xi-api-key": key})
    with urllib.request.urlopen(req, timeout=60) as r:
        r.read()


def design_previews(vid, key, cfg, seed=None, force=False):
    """Voice Design: 3 previews of `vid` (~115 credits), saved with their analysis in audio_src/voices/design/<vid>/
    (preview_N.wav + design_response.json). Nothing is created in the account yet (see adopt)."""
    old = cfg["voices"].get(vid, {}).get("elevenlabs_voice_id")
    if old and not force:
        sys.exit("%s já tem voz (%s); use --force para apagar e criar outra" % (vid, old))
    prompt = design_prompt(vid)
    text = preview_text(vid)
    body = {"voice_description": prompt, "model_id": DESIGN_MODEL, "text": text, "guidance_scale": 5.0}
    if seed is not None:
        body["seed"] = seed
    res = json.loads(request("/v1/text-to-voice/design?output_format=pcm_24000", key, body))
    ddir = os.path.join(RAW, "design", vid)
    os.makedirs(ddir, exist_ok=True)
    band = vid.split("_")[1][:3]
    target = F0_VOICE.get(vid, F0_TARGET.get(band, 150.0))
    pref = SPREAD_PREF.get(vid, 0.0)
    stats = []
    for i, p in enumerate(res["previews"], 1):
        pcm = base64.b64decode(p["audio_base_64"])
        import wave
        with wave.open(os.path.join(ddir, "preview_%d.wav" % i), "wb") as wv:
            wv.setnchannels(1)
            wv.setsampwidth(2)
            wv.setframerate(24000)
            wv.writeframes(pcm)
        f0, ap, spread = f0_stats(pcm, 24000)
        score = abs(math.log(max(f0, 1.0) / target)) - (1.5 * ap if vid in ROUGH else 0.0) - 0.03 * pref * spread
        stats.append({"n": i, "f0_hz": round(f0, 1), "aperiodicity": round(ap, 3), "spread_st": round(spread, 2),
                      "score": round(score, 3), "language": p.get("language"), "secs": p.get("duration_secs"),
                      "generated_voice_id": p["generated_voice_id"]})
        print("  prévia %d: F0 %.0f Hz (alvo %.0f)  aspereza %.3f  melodia %.1f st  idioma %s  %.1f s  nota %.3f"
              % (i, f0, target, ap, spread, p.get("language"), p.get("duration_secs") or 0, score))
    with open(os.path.join(ddir, "design_response.json"), "w", encoding="utf-8") as f:  # ids survive a crash
        json.dump({"voice": vid, "prompt": prompt, "text": res.get("text") or text, "target_f0": target,
                   "spread_pref": pref, "previews": stats}, f, ensure_ascii=False, indent=1)
    best_n = min(stats, key=lambda s: s["score"])["n"]
    print("  melhor nota: prévia %d (ouça em %s)" % (best_n, os.path.relpath(ddir, ROOT)))
    return best_n


def adopt(vid, key, cfg, pick=0, force=False):
    """Creates the voice in the account from the saved previews (pick = preview number; 0 = best score)."""
    ddir = os.path.join(RAW, "design", vid)
    with open(os.path.join(ddir, "design_response.json"), encoding="utf-8") as f:
        saved = json.load(f)
    stats = saved["previews"]
    old = cfg["voices"].get(vid, {}).get("elevenlabs_voice_id")
    if old and not force:
        sys.exit("%s já tem voz (%s); use --force para apagar e criar outra" % (vid, old))
    chosen = next(s for s in stats if s["n"] == pick) if pick else min(stats, key=lambda s: s["score"])
    if old:
        delete_voice(old, key)
        print("  voz antiga apagada no ElevenLabs: %s" % old)
    others = [s["generated_voice_id"] for s in stats if s is not chosen]
    prompt = saved.get("prompt") or design_prompt(vid)
    made = json.loads(request("/v1/text-to-voice", key, {
        "voice_name": "Kaido Bakuso %s" % vid, "voice_description": prompt,
        "generated_voice_id": chosen["generated_voice_id"], "labels": {"project": "kaido-bakuso", "game_voice": vid},
        "played_not_selected_voice_ids": others}))
    shutil.copyfile(os.path.join(ddir, "preview_%d.wav" % chosen["n"]), os.path.join(ddir, "chosen.wav"))
    settings = {"stability": 0.5, "similarity_boost": 0.75, "style": 0.0, "use_speaker_boost": True}
    settings.update(DESIGN_SETTINGS.get(vid, {}))
    cfg["voices"][vid] = {
        "elevenlabs_voice_id": made["voice_id"], "name": made.get("name"), "source": "voice_design " + DESIGN_MODEL,
        "design_prompt": prompt, "preview_text": saved.get("text") or preview_text(vid), "picked_preview": chosen["n"],
        "auto_pick": not pick, "previews": [{k: v for k, v in s.items() if k != "generated_voice_id"} for s in stats],
        "voice_settings": settings, "created": time.strftime("%Y-%m-%d")}
    save_cfg(cfg)
    print("  voz salva: %s = prévia %d (voice_id em %s)" % (vid, chosen["n"], os.path.relpath(VOICES_JSON, ROOT)))


def design(vid, key, cfg, pick=0, seed=None, force=False, previews_only=False):
    design_previews(vid, key, cfg, seed, force)
    if not previews_only:
        adopt(vid, key, cfg, pick, force)


# ---------- Text to speech ----------

CANDIDATE = False  # T-294 --candidate: every TTS step uses cfg["candidates"][voice] and writes to voices_v2/


def voice_cfg(cfg, vid):
    return cfg["candidates"][vid] if CANDIDATE else cfg["voices"][vid]


def out_path(r):
    return os.path.join(OUT_V2 if CANDIDATE else OUT, r["voz"], r["name"] + ".ogg")


def raw_dir(vid):
    return os.path.join(RAW, vid + "_v2" if CANDIDATE else vid)


PREFIX = ""  # --prefix: extra v3 tag before the text of the new takes (ex.: "[quickly]" for lines that run long)


def tts_text(r, cfg):
    """Text sent to ElevenLabs: the CSV text, or cfg["text_overrides"][line], with the voice's "tag_map" applied
    (ex.: the sultry reigi_f32 says [teasing] where the shared table says [coldly]). Spoken words never change."""
    v = voice_cfg(cfg, r["voz"])
    if CANDIDATE and r["id_fala"] in v.get("sample_text", {}):  # T-294: the candidate's own wording + tags
        t = v["sample_text"][r["id_fala"]]["v3"]
        return (PREFIX + " " + t) if PREFIX else t
    t = cfg.get("text_overrides", {}).get(r["name"], r["texto_elevenlabs"])
    for a, b in v.get("tag_map", {}).items():
        t = t.replace("[%s]" % a, "[%s]" % b)
    return (PREFIX + " " + t) if PREFIX else t


def tts(r, key, cfg, take, model):
    v = voice_cfg(cfg, r["voz"])
    model = v.get("tts_model", model)
    body = {"text": tts_text(r, cfg), "model_id": model, "language_code": "ja",
            "voice_settings": v.get("voice_settings", {"stability": 0.5}),
            "seed": (zlib.crc32(r["name"].encode()) + 7919 * take) % 4294967295}
    data = request("/v1/text-to-speech/%s?output_format=%s" % (v["elevenlabs_voice_id"], TTS_FORMAT), key, body,
                   accept="audio/mpeg")
    p = os.path.join(raw_dir(r["voz"]), "%s_t%d.mp3" % (r["name"], take))
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "wb") as f:
        f.write(data)
    return p


def run_post(jobs):
    """Runs tools/voice_post.py in Blender; returns its result list."""
    if not jobs:
        return []
    tmp = tempfile.mkdtemp(prefix="voices_")
    jp, rp = os.path.join(tmp, "jobs.json"), os.path.join(tmp, "result.json")
    with open(jp, "w", encoding="utf-8") as f:
        json.dump(jobs, f)
    cp = subprocess.run([blender_exe(), "-b", "--factory-startup", "-P", POST, "--", jp, rp],
                        capture_output=True, text=True, encoding="utf-8", errors="replace")
    if not os.path.exists(rp):
        print(cp.stdout[-2000:], cp.stderr[-2000:])
        raise RuntimeError("voice_post.py falhou")
    with open(rp, encoding="utf-8") as f:
        res = json.load(f)
    shutil.rmtree(tmp, ignore_errors=True)
    return res


def best(takes, target):
    """Take inside 0.6..2.5 s closest to the target duration (else the one closest to the range)."""
    def cost(t):
        d = t["dur"]
        out = max(0.0, MIN_S - d, d - MAX_S)
        return (out > 0, out, abs(d - target))
    return min(takes, key=cost)


def raw_takes(r):
    d = raw_dir(r["voz"])
    if not os.path.isdir(d):
        return []
    pat = re.compile(re.escape(r["name"]) + r"_t(\d+)\.mp3$")
    found = [(int(m.group(1)), os.path.join(d, f)) for f in os.listdir(d) for m in [pat.match(f)] if m]
    return [p for _, p in sorted(found)]


def place(rows, takes, picks=None):
    """Post-process the takes of each line (one Blender run), copy the best one into the game, print a report.
    picks = cfg["take_picks"] {line: take number} chosen by ear/transcription; it wins over the duration rule."""
    picks = picks or {}
    jobs = [{"src": p, "dst": p[:-4] + ".ogg"} for r in rows for p in takes.get(r["name"], [])]
    res = {t["src"]: t for t in run_post(jobs)}
    for n, r in enumerate(rows, 1):
        got = [res[p] for p in takes.get(r["name"], []) if p in res]
        if not got:
            print("[%d/%d] SEM TOMADA %s" % (n, len(rows), r["name"]))
            continue
        b = best(got, r["dur"])
        forced = [t for t in got if t["src"].endswith("_t%d.mp3" % picks.get(r["name"], -1))]
        if forced:
            b = forced[0]
        os.makedirs(os.path.dirname(out_path(r)), exist_ok=True)
        shutil.copyfile(b["dst"], out_path(r))
        ok = MIN_S <= b["dur"] <= MAX_S
        print("[%d/%d] %s %-16s %.2f s (alvo %.1f; tomadas %s; fica %s)" % (
            n, len(rows), "OK  " if ok else "FORA", r["name"], b["dur"], r["dur"],
            " ".join("%.2f" % t["dur"] for t in got), os.path.basename(b["src"])))


def write_durations(rows):
    """T-280: measures every generated .ogg (one Blender run), writes game/data/voices/audio_durations.json and
    regenerates the .tres (tools/gen_voice_data_t276.py), so the director holds the channel for the real length
    of the long takes. No API call, no credits. Rerun after any new or regenerated line."""
    have = [r for r in rows if os.path.exists(out_path(r))]
    res = run_post([{"src": out_path(r), "measure": True} for r in have])
    voices = {}
    for r, t in zip(have, res):
        voices.setdefault(r["voz"], {})[r["id_fala"]] = round(float(t["dur"]), 3)
    data = {"_about": "T-280: duração real (s) de cada .ogg gerado, medida por `python tools/gen_voices.py --durations` "
                      "(não edite à mão). Vai para VoiceDef.audio_durations; o diretor de falas segura o canal por "
                      "max(duração alvo, real).",
            "voices": {v: dict(sorted(d.items())) for v, d in sorted(voices.items())}}
    with open(DURATIONS_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    longer = [(r, t["dur"]) for r, t in zip(have, res) if t["dur"] > r["dur"] + 1e-3]
    over = [x for x in longer if x[1] > MAX_S]
    for r, d in sorted(longer, key=lambda x: -x[1]):
        print("%s %-16s real %.3f s > alvo %.1f s" % ("ACIMA 2,5" if d > MAX_S else "         ", r["name"], d, r["dur"]))
    print("%d arquivos medidos; %d mais longos que o alvo (%d acima de %.1f s)" % (len(have), len(longer), len(over), MAX_S))
    cp = subprocess.run([sys.executable, "-I", GEN_DATA], capture_output=True, text=True, encoding="utf-8")
    print(cp.stdout.strip() or cp.stderr[-1000:])
    if cp.returncode != 0:
        raise RuntimeError("gen_voice_data_t276.py falhou")


def transcribe(path, key):
    """ElevenLabs speech-to-text (Scribe): returns (language_code, probability, text)."""
    bnd = uuid.uuid4().hex
    with open(path, "rb") as f:
        audio = f.read()
    body = (("--%s\r\nContent-Disposition: form-data; name=\"model_id\"\r\n\r\nscribe_v1\r\n" % bnd).encode()
            + ("--%s\r\nContent-Disposition: form-data; name=\"tag_audio_events\"\r\n\r\nfalse\r\n" % bnd).encode()
            + ("--%s\r\nContent-Disposition: form-data; name=\"file\"; filename=\"%s\"\r\n"
               "Content-Type: audio/ogg\r\n\r\n" % (bnd, os.path.basename(path))).encode() + audio
            + ("\r\n--%s--\r\n" % bnd).encode())
    res = json.loads(request("/v1/speech-to-text", key, raw_body=body, ctype="multipart/form-data; boundary=" + bnd))
    return res.get("language_code"), res.get("language_probability"), res.get("text", "")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser()
    ap.add_argument("--status", action="store_true")
    ap.add_argument("--design", default="", help="vozes (separadas por vírgula) para criar no Voice Design")
    ap.add_argument("--pick", type=int, default=0, help="com --design: número da prévia a salvar (1..3); 0 = automático")
    ap.add_argument("--seed", type=int, default=None, help="com --design: semente do Voice Design")
    ap.add_argument("--previews-only", action="store_true",
                    help="com --design: só gera e analisa as 3 prévias (ouvir antes); depois --adopt VOZ [--pick N]")
    ap.add_argument("--adopt", default="", help="vozes: cria a voz a partir das prévias já salvas (sem gastar Voice Design)")
    ap.add_argument("--only", default="", help="falas: yankii_m35_01,oyaji_m60_30 ...")
    ap.add_argument("--voice", default="", help="todas as falas destas vozes")
    ap.add_argument("--wave", type=int, default=0, help="todas as falas das vozes desta leva")
    ap.add_argument("--force", action="store_true", help="regrava o que já existe")
    ap.add_argument("--takes", type=int, default=1, help="tomadas por fala (fica a de melhor duração)")
    ap.add_argument("--model", default="", help="modelo de fala (padrão: tts_model do json, eleven_v3)")
    ap.add_argument("--max-credits", type=int, default=6000, help="para se gastar mais que isso nesta execução")
    ap.add_argument("--check", action="store_true", help="mede a duração dos .ogg que existem")
    ap.add_argument("--verify", action="store_true", help="transcreve as falas geradas (confere o japonês)")
    ap.add_argument("--prefix", default="", help='marcação extra antes do texto das tomadas novas (ex.: "[quickly]")')
    ap.add_argument("--repost", action="store_true", help="refaz o corte/volume das tomadas já baixadas (sem gastar)")
    ap.add_argument("--durations", action="store_true", help="grava a duração real dos .ogg nos dados (sem gastar)")
    ap.add_argument("--candidate", action="store_true",
                    help="T-294: usa a candidata da voz (cfg candidates) e grava em game/assets/audio/voices_v2/")
    args = ap.parse_args()
    global PREFIX, CANDIDATE
    PREFIX = args.prefix
    CANDIDATE = args.candidate
    if CANDIDATE and (args.durations or args.design or args.adopt):
        sys.exit("--candidate só gera/mede falas (as candidatas não entram nos dados do jogo antes da aprovação)")
    rows = load_rows()
    cfg = load_cfg()
    model = args.model or cfg.get("tts_model", "eleven_v3")

    sel = rows
    if args.only:
        want = set(args.only.split(","))
        sel = [r for r in rows if r["name"] in want]
        missing = want - {r["name"] for r in sel}
        if missing:
            sys.exit("falas desconhecidas: %s" % ", ".join(sorted(missing)))
    elif args.voice:
        want = set(args.voice.split(","))
        sel = [r for r in rows if r["voz"] in want]
    elif args.wave:
        sel = [r for r in rows if int(r["onda"]) == args.wave]

    if args.durations:
        write_durations(rows)  # always every voice and line (the json is the whole bank)
        return

    if args.check:
        have = [r for r in sel if os.path.exists(out_path(r))]
        res = run_post([{"src": out_path(r), "measure": True} for r in have])
        bad = 0
        for r, t in zip(have, res):
            ok = MIN_S <= t["dur"] <= MAX_S
            bad += not ok
            print("%s %-16s %.2f s (alvo %.1f)" % ("OK  " if ok else "FORA", r["name"], t["dur"], r["dur"]))
        print("%d medidos, %d fora de %.1f–%.1f s, %d faltando" % (len(have), bad, MIN_S, MAX_S, len(sel) - len(have)))
        return

    key = gen_audio.load_key()
    if args.status or not (args.design or args.adopt or args.only or args.voice or args.wave):
        used, limit = credits(key)
        todo = [r for r in rows if not os.path.exists(out_path(r))]
        for w in sorted({int(r["onda"]) for r in rows}):
            t = [r for r in todo if int(r["onda"]) == w]
            print("leva %d: %d faltando, %d caracteres por tomada" % (w, len(t), sum(len(r["texto_elevenlabs"]) for r in t)))
        print("vozes criadas: %s" % (", ".join(sorted(cfg["voices"])) or "nenhuma"))
        print("créditos usados %d de %d (livres %d)" % (used, limit, limit - used))
        return

    if args.design:
        for vid in args.design.split(","):
            before, _ = credits(key)
            print("Voice Design %s:" % vid)
            design(vid, key, cfg, args.pick, args.seed, args.force, args.previews_only)
            after, limit = credits(key)
            print("  créditos gastos: %d (livres %d)" % (after - before, limit - after))
        return

    if args.adopt:
        for vid in args.adopt.split(","):
            print("Voz %s a partir das prévias salvas:" % vid)
            adopt(vid, key, cfg, args.pick, args.force)
        return

    picks = cfg.get("take_picks")
    if CANDIDATE:
        picks = {k: v for c in cfg.get("candidates", {}).values() for k, v in c.get("take_picks", {}).items()}
    if args.repost:  # re-run the post-process on every downloaded take (no API call, no credits)
        takes = {r["name"]: raw_takes(r) for r in sel}
        place([r for r in sel if takes[r["name"]]], takes, picks)
        return

    todo = [r for r in sel if args.force or not os.path.exists(out_path(r))]
    lacking = sorted({r["voz"] for r in todo if r["voz"] not in cfg.get("candidates" if CANDIDATE else "voices", {})})
    if lacking:
        sys.exit("vozes sem voice_id (rode --design antes): %s" % ", ".join(lacking))
    start, limit = credits(key)
    models = sorted({voice_cfg(cfg, r["voz"]).get("tts_model", model) for r in todo}) or [model]
    print("modelo %s, %d falas × %d tomada(s); créditos usados %d de %d" % ("/".join(models), len(todo), args.takes, start, limit))
    takes, done = {}, []
    for n, r in enumerate(todo, 1):
        if n % 6 == 0:
            used, _ = credits(key)
            if used - start > args.max_credits:
                print("limite de créditos desta execução atingido; parando")
                break
        k0 = len(raw_takes(r))  # new takes get new numbers (and so new seeds)
        for k in range(k0 + 1, k0 + max(1, args.takes) + 1):
            try:
                takes.setdefault(r["name"], []).append(tts(r, key, cfg, k, model))
                print("[%d/%d] %s tomada %d baixada" % (n, len(todo), r["name"], k))
            except Exception as e:  # noqa: BLE001
                print("[%d/%d] ERRO %s tomada %d: %s" % (n, len(todo), r["name"], k, e))
            time.sleep(0.5)
        if r["name"] in takes:
            done.append(r)
    place(done, takes, picks if not args.force else None)
    end, _ = credits(key)
    print("créditos gastos nesta execução: %d (livres %d; o contador do ElevenLabs atualiza com atraso)"
          % (end - start, limit - end))
    if args.verify and done:
        for r in done:
            lang, prob, text = transcribe(out_path(r), key)
            want = r["japones"]
            if CANDIDATE:
                want = voice_cfg(cfg, r["voz"]).get("sample_text", {}).get(r["id_fala"], {}).get("ja", want)
            print("  transcrição %s: idioma=%s (%.2f) \"%s\"  (texto: %s)" % (r["name"], lang, prob or 0, text, want))
        fin, _ = credits(key)
        print("créditos da transcrição: %d" % (fin - end))


if __name__ == "__main__":
    main()
