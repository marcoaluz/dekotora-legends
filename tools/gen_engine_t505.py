#!/usr/bin/env python
"""T-505: gera no ElevenLabs a MATERIA-PRIMA do som do motor de CADA CABINE (o motor padrao recriado com o caracter de
cada caminhao), no mesmo metodo da T-404: clipes longos por papel (lenta, carga, pe fora) que depois viram loops em RPM
exato com tools/el_cab_t505.py. A cara chata (padrao) continua com os loops da T-404 (el_i6_*): nada a gerar.

    python -P tools/gen_engine_t505.py --saldo                 # so consulta o saldo (gratis)
    python -P tools/gen_engine_t505.py --list                  # clipes, o que ja existe e a estimativa
    python -P tools/gen_engine_t505.py --batch 1               # gera o lote 1 (prova: uma cabine; pula o que existe)
    python -P tools/gen_engine_t505.py --only jac_on_a --force
    python -P tools/gen_engine_t505.py --tabela                # regrava a tabela em docs/AUDIO_ELEVENLABS.md

GUARDA DE GASTO: para antes de uma geracao se o total da T-505 passaria de --cap (padrao 4000) ou se o saldo que sobra
ficaria abaixo de --reserva (padrao 15000, separado para as vozes dos chefes). A chave vem de .chaves.env
(tools/gen_audio.py) e NUNCA e impressa nem gravada. Registro de cada geracao: audio_backup/t505_fontes/lotes.json.
"""
import argparse
import json
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio as G  # noqa: E402
from gen_engine_t404 import usage  # noqa: E402  (consulta do saldo com repeticao)

ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "audio_backup", "t505_fontes")
LEDGER = os.path.join(OUT, "lotes.json")
MARK_A, MARK_B = "<!-- T-505:LOTES -->", "<!-- T-505:FIM -->"

# Same tail as T-404 (it gave the clips with the clearest pulses): dry, close, nothing but the engine.
TAIL = "real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise"
IDLE = "steady constant RPM, no revving, every combustion knock clearly audible"
HOLD = "constant RPM, no revving, no gear changes"

# Per cab: what truck it is and what its engine/exhaust sounds like (docs/audio_t501/perfis.md, personalities).
TRUCK = {
    # Japanese high modern cab: thin, quick, clean, turbo audible
    "jac": "Modern Japanese high-roof cab-over heavy truck, refined smooth 13-liter inline-six turbo diesel engine",
    # short Japanese cab: nervous, nasal, honking midrange
    "curta": "Short-wheelbase Japanese cab-over truck, small high-revving inline-six diesel with a short nasal exhaust pipe",
    # American long-nose: deep, hoarse, rumbling V8
    "americana": "American long-nose conventional semi truck, huge big-bore V8 diesel engine with tall chrome stacks",
    # wide flat cab: round, wide, full highway bass, no rasp
    "flat_wide": "Wide flat-faced Japanese long-haul highway truck, big smooth low-revving inline-six diesel engine",
    # flat 4-headlight: old work truck, metallic, raspy midrange, ringing pipe
    "flat_quad": "Old 1970s Japanese flat-nose construction dump truck, worn inline-six diesel engine with a ringing steel exhaust pipe",
    # Canter: light, buzzy, tin cab resonance, hiss on top
    "canter": "Small Japanese light-duty cab-over delivery truck, little 4-cylinder diesel engine under a thin tin cab",
}
ROLE = {
    "jac": {
        "idle": "idling, quick light clean diesel tick, tight and refined, faint turbo whistle, %s" % IDLE,
        "on": "held at high RPM under full power, fast smooth buzzing diesel with a clean higher-pitched tone, crisp quick "
              "staccato knock, turbo whistle on top, %s" % HOLD,
        "off": "driver's foot off the accelerator, engine braking at medium RPM, light clean fluttering exhaust pulses, soft "
               "hollow whirr, %s" % HOLD,
    },
    "curta": {
        "idle": "idling, nervous fast nasal diesel chatter, hollow honking midrange from the short pipe, %s" % IDLE,
        "on": "revving high at steady RPM under load, nasal honking buzzy snarl, quick sharp staccato knock, urgent, %s" % HOLD,
        "off": "driver's foot off the accelerator at medium RPM, quick nasal popping burble, fast hollow exhaust pulses, %s" % HOLD,
    },
    "americana": {
        "idle": "idling, deep rough rumbling lope, gravelly hoarse throaty exhaust pulses, %s" % IDLE,
        "on": "pulling a heavy trailer at steady medium-high RPM, deep hoarse growling roar, heavy thumping exhaust pulses in a "
              "regular rhythm, one constant low pitch, %s" % HOLD,
        "off": "driver's foot off the accelerator, engine braking at medium RPM, deep gurgling hoarse burble from the tall "
               "stacks, regular rhythm, %s" % HOLD,
    },
    "flat_wide": {
        "idle": "idling, deep round mellow diesel thrum, smooth even pulses, no rattle, %s" % IDLE,
        "on": "cruising under load at steady high RPM, deep round smooth roar, full warm bass drone with even pulses, no rasp, "
              "%s" % HOLD,
        "off": "driver's foot off the accelerator at medium RPM, soft deep round burble, smooth even exhaust pulses, %s" % HOLD,
    },
    "flat_quad": {
        "idle": "idling, rattly metallic diesel clatter, loose valve tick, tinny ringing pipe resonance, %s" % IDLE,
        "on": "at steady high RPM under full load, harsh metallic raspy midrange growl, ringing singing exhaust pipe, "
              "mechanical clatter, %s" % HOLD,
        "off": "driver's foot off the accelerator at medium RPM, metallic hollow rattling burble, the exhaust pipe ringing, "
               "%s" % HOLD,
    },
    "canter": {
        "idle": "idling, light buzzy whirring small diesel, thin tin cab rattle, slight hiss on top, %s" % IDLE,
        "on": "revving high at steady RPM, buzzing zippy small diesel, thin tinny drone with a whine, hissy top, fast "
              "staccato knock, %s" % HOLD,
        "off": "driver's foot off the accelerator at medium RPM, light whirring buzz, soft quick fluttering exhaust pulses, "
               "%s" % HOLD,
    },
}
# seconds per role: idle 10 s (slow period; T-404), load and lifted 8 s (T-418: enough for a 3.2 s loop)
SECONDS = {"idle": 10.0, "on": 8.0, "off": 8.0}
# batch 1 = the proof cab; batch 2 = the other five
BATCH = {"americana": 1, "jac": 2, "curta": 2, "flat_wide": 2, "flat_quad": 2, "canter": 2}

CLIPS = {}
for _cab, _roles in ROLE.items():
    for _role, _txt in _roles.items():
        CLIPS["%s_%s_a" % (_cab, _role)] = (BATCH[_cab], SECONDS[_role], True, "%s %s, %s" % (TRUCK[_cab], _txt, TAIL))
# second takes (only generated when the first one measured bad; listed here so the ledger keeps the prompt)
RETAKES = {
    # lote 3: first takes measured too dark once retuned (tools/el_cab_t505.py): flat_wide_on_a centre 74-92 Hz (only
    # bass, no engine note); the curta's three clips 250-380 Hz (deep and lopey, the cab must be the nasal, nervous one)
    "flat_wide_on_b": (3, 8.0, True, "Wide flat-faced Japanese long-haul highway truck, big inline-six diesel engine cruising "
                       "under load at steady high RPM, full round warm growl with clearly audible fast even combustion "
                       "pulses, smooth mellow mid-range engine roar, no rasp, %s, %s" % (HOLD, TAIL)),
    "curta_idle_b": (3, 10.0, True, "Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight "
                     "exhaust, idling fast and nervous, bright nasal honking exhaust tone, quick crisp combustion ticks, tinny "
                     "midrange, %s, %s" % (IDLE, TAIL)),
    "curta_on_b": (3, 8.0, True, "Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight "
                   "exhaust revving high at steady RPM, nasal honking midrange snarl like a trumpet, fast sharp staccato "
                   "combustion knock like a machine gun, bright and urgent, %s, %s" % (HOLD, TAIL)),
    "curta_off_b": (3, 8.0, True, "Short-wheelbase Japanese cab-over truck, small inline-six diesel with a short straight "
                    "exhaust, driver's foot off the accelerator at medium-high RPM, quick nasal crackling exhaust pops, fast "
                    "hollow bub bub bub burble, bright, %s, %s" % (HOLD, TAIL)),
    # lote 4: canter_off_a centre 67 Hz (only bass, like i4_off_a / i4_off_b in T-404)
    "canter_off_b": (4, 8.0, True, "Small four-cylinder diesel delivery truck engine decelerating in gear with the throttle "
                     "closed at medium RPM, light buzzy overrun whirr, quick fluttering exhaust pulses, tinny cab rattle, no "
                     "deep bass, no hum, %s, %s" % (HOLD, TAIL)),
}
CLIPS.update(RETAKES)


def read_ledger():
    if os.path.exists(LEDGER):
        with open(LEDGER, encoding="utf-8") as f:
            return json.load(f)
    return {"task": "T-505", "generations": []}


def write_ledger(led):
    os.makedirs(OUT, exist_ok=True)
    with open(LEDGER, "w", encoding="utf-8") as f:
        json.dump(led, f, ensure_ascii=False, indent=1)
        f.write("\n")


def spent(led):
    return sum(int(g["credits"]) for g in led["generations"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--saldo", action="store_true")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--tabela", action="store_true")
    ap.add_argument("--batch", type=int, default=0)
    ap.add_argument("--only", default="")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--influence", type=float, default=0.6)
    ap.add_argument("--cap", type=int, default=4000, help="teto de creditos da T-505 inteira")
    ap.add_argument("--reserva", type=int, default=15000, help="saldo que tem de sobrar (vozes dos chefes)")
    ap.add_argument("--rate", type=float, default=10.0, help="creditos por segundo (medido na T-404: 10)")
    a = ap.parse_args()
    led = read_ledger()
    if a.tabela:
        rows = ["| Lote | Id | Duração | Créditos | Usado | Prompt |", "| --- | --- | --- | --- | --- | --- |"]
        for g in led["generations"]:
            rows.append("| %d | %s | %g s | %d | %s | %s |" % (g["batch"], g["id"], g["seconds"], g["credits"],
                                                            g.get("used", "?"), g["prompt"]))
        rows += ["", "Total da T-505: **%d créditos** em %d gerações (10 créditos por segundo de som)." % (
            spent(led), len(led["generations"]))]
        doc = os.path.join(ROOT, "docs", "AUDIO_ELEVENLABS.md")
        with open(doc, encoding="utf-8", newline="") as f:
            txt = f.read()
        i0, i1 = txt.index(MARK_A) + len(MARK_A), txt.index(MARK_B)
        with open(doc, "w", encoding="utf-8", newline="") as f:
            f.write(txt[:i0] + "\n" + "\n".join(rows) + "\n" + txt[i1:])
        print("docs/AUDIO_ELEVENLABS.md: %d linhas, %d creditos" % (len(led["generations"]), spent(led)))
        return
    if a.list or not (a.saldo or a.batch or a.only):
        tot = 0.0
        for cid, (lot, sec, _loop, prompt) in CLIPS.items():
            have = os.path.exists(os.path.join(OUT, cid + ".mp3"))
            tot += 0.0 if have else sec
            print("%s lote %d  %-16s %4.1f s  %s" % ("OK   " if have else "FALTA", lot, cid, sec, prompt[:80]))
        print("falta gerar: %.0f s = ~%d creditos; gasto registrado da T-505: %d creditos em %d geracoes" % (
            tot, int(tot * a.rate), spent(led), len(led["generations"])))
        return
    key = G.load_key()
    used, limit = usage(key)
    print("saldo: usados %d de %d, restam %d (acima da reserva: %d)" % (used, limit, limit - used, limit - used - a.reserva))
    if a.saldo:
        return
    start_used, start_spent = used, spent(led)
    wanted = set(a.only.split(",")) if a.only else None
    todo = [c for c, v in CLIPS.items() if (wanted and c in wanted) or (not wanted and v[0] == a.batch)]
    todo = [c for c in todo if a.force or not os.path.exists(os.path.join(OUT, c + ".mp3"))]
    rate = a.rate
    for cid in todo:
        lot, sec, loop, prompt = CLIPS[cid]
        used, limit = usage(key)
        guess = int(sec * rate + 0.5)
        if spent(led) + guess > a.cap:
            print("PAROU: %s passaria do teto da T-505 (%d + %d > %d)" % (cid, spent(led), guess, a.cap))
            break
        if limit - used - guess < a.reserva:
            print("PAROU: %s deixaria o saldo abaixo da reserva (%d - %d < %d)" % (cid, limit - used, guess, a.reserva))
            break
        body = {"text": prompt, "duration_seconds": sec, "prompt_influence": a.influence, "model_id": "eleven_text_to_sound_v2"}
        if loop:
            body["loop"] = True
        try:
            data = G.post("/v1/sound-generation?output_format=mp3_44100_128", body, key)
        except Exception as e:  # noqa: BLE001
            print("ERRO %s: %s %s" % (cid, type(e).__name__, getattr(e, "code", "")))
            break
        os.makedirs(OUT, exist_ok=True)
        with open(os.path.join(OUT, cid + ".mp3"), "wb") as f:
            f.write(data)
        cost = 0
        for _try in range(12):                               # the account counter lags a few seconds
            time.sleep(3.0)
            after, _ = usage(key)
            cost = after - used
            if cost > 0:
                break
        if sec > 0 and cost > 0:
            rate = cost / sec
        led["generations"].append({"id": cid, "batch": lot, "file": cid + ".mp3", "seconds": sec, "loop": loop,
                                   "influence": a.influence, "prompt": prompt, "credits": cost,
                                   "utc": time.strftime("%Y-%m-%d %H:%M", time.gmtime())})
        write_ledger(led)
        print("%-16s %4.1f s  %3d KB  %d creditos  total T-505 %d" % (cid, sec, len(data) // 1024, cost, spent(led)))
    time.sleep(8.0)
    used, limit = usage(key)
    zero = [g for g in led["generations"] if int(g["credits"]) == 0]
    left = (used - start_used) - (spent(led) - start_spent)
    if zero and left > 0:
        tot = sum(float(g["seconds"]) for g in zero)
        for g in zero:
            g["credits"] = int(round(left * float(g["seconds"]) / tot))
            g["note"] = "custo lido depois (contador da conta com atraso)"
        write_ledger(led)
    print("saldo: usados %d de %d, restam %d; T-505 gastou %d" % (used, limit, limit - used, spent(led)))


if __name__ == "__main__":
    main()
