#!/usr/bin/env python
"""T-404: gera no ElevenLabs a MATERIA-PRIMA do som novo dos motores (clipes longos por tipo de motor), em lotes
pequenos, com registro de cada geracao (prompt, segundos, creditos medidos) em audio_backup/t404_fontes/lotes.json.

    python -P tools/gen_engine_t404.py --saldo                 # so consulta o saldo (gratis)
    python -P tools/gen_engine_t404.py --list                  # mostra os clipes e o que ja foi gerado
    python -P tools/gen_engine_t404.py --batch 1               # gera o lote 1 (pula o que ja existe)
    python -P tools/gen_engine_t404.py --only i6_idle_a --force

Os clipes NAO vao para o jogo: viram loops em RPM exato com tools/el_engine_t404.py.
GUARDA DE GASTO: para antes de uma geracao se o total da T-404 passaria de --cap (padrao 12000) ou se o saldo que
sobra ficaria abaixo de --reserva (padrao 15000, separado para as vozes dos chefes: 131 falas, ~3.000 caracteres por
tomada). A chave vem de .chaves.env (tools/gen_audio.py) e NUNCA e impressa nem gravada.
"""
import argparse
import json
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio as G  # noqa: E402

ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "audio_backup", "t404_fontes")
LEDGER = os.path.join(OUT, "lotes.json")
MARK_A, MARK_B = "<!-- T-404:LOTES -->", "<!-- T-404:FIM -->"

I6 = "Heavy-duty Japanese cab-over cargo truck, big inline-six turbo diesel engine"
I6T = "Tuned high-performance inline-six diesel truck engine with a free-flowing exhaust, aggressive and raspy"
V8 = "Big displacement V8 truck engine with open headers, loud choppy cammed character, raw and metallic"
I4 = "Small light-duty Japanese delivery truck, 3-liter four-cylinder diesel engine"
TAIL = "real recording, close microphone near the engine and exhaust, dry, no music, no voices, no wind, no road noise"
IDLE = "idling, slow lumpy diesel clatter with every combustion knock clearly audible, steady constant RPM, no revving"
LOW = "pulling a heavy load at steady low RPM, lugging, deep chugging combustion pulses and gritty growl, constant RPM"
HIGH = "at steady high RPM under full power, loud rough hard-edged diesel roar with mechanical clatter, constant RPM"
OFF = ("coasting at medium RPM with the driver's foot off the accelerator, no load, engine spinning down on overrun, "
       "hollow muffled mechanical whirr and soft exhaust burble, quieter, constant RPM")

# id: (lote, segundos, loop, prompt)
CLIPS = {
    # lote 1 = piloto: so o 6 cil. padrao
    "i6_idle_a": (1, 10.0, True, "%s %s, %s" % (I6, IDLE, TAIL)),
    "i6_low_a": (1, 10.0, True, "%s %s, %s" % (I6, LOW, TAIL)),
    "i6_high_a": (1, 10.0, True, "%s %s, %s" % (I6, HIGH, TAIL)),
    "i6_off_a": (1, 10.0, True, "%s %s, %s" % (I6, OFF, TAIL)),
    # lote 3 = outra redacao para o 6 cil. (pulsos de explosao separados em vez de um zumbido continuo)
    "i6_low_b": (3, 10.0, True, "Old heavy diesel cargo truck engine lugging slowly at very low RPM, each cylinder firing as a "
                 "separate deep thump, slow heavy chug chug chug rhythm with clearly separated exhaust pulses, " + TAIL),
    "i6_high_b": (3, 10.0, True, "Heavy diesel cargo truck engine held at high RPM, harsh fast staccato combustion knock like a "
                  "machine gun over a deep growl, rattling injectors and valve clatter, constant RPM, " + TAIL),
    "i6_off_b": (3, 10.0, True, "Heavy diesel cargo truck engine with the driver's foot off the accelerator, engine braking at "
                 "medium RPM, hollow fluttering exhaust pulses, soft bub bub bub burble from the tailpipe, no combustion roar, "
                 "constant RPM, " + TAIL),
    # lote 4 = segunda tentativa dos papeis fracos do lote 2 (zumbido de uma nota so, ou linha grave longe dos giros altos)
    "i6t_off_b": (4, 10.0, True, "Tuned inline-six diesel truck engine decelerating in gear with the throttle closed, "
                  "straight-through exhaust popping and crackling softly, hollow raspy overrun burble, irregular gurgling "
                  "exhaust pulses, no sustained tone, no hum, " + TAIL),
    "i4_on_b": (4, 10.0, True, "Small four-cylinder diesel delivery truck engine revving hard near its redline, strained busy "
                "rattling roar, very fast staccato combustion knock, thin metallic buzz, constant RPM, " + TAIL),
    "i4_off_b": (4, 10.0, True, "Small four-cylinder diesel delivery truck engine decelerating in gear with the throttle closed "
                 "at high RPM, light hollow overrun burble, quick soft fluttering exhaust pulses, no hum, " + TAIL),
    # lote 2 = os outros 3 motores, ja com a redacao que deu pulsos no 6 cil. (lote 3)
    "i6t_idle_a": (2, 10.0, True, "Tuned high-performance inline-six diesel truck engine with a free-flowing straight exhaust "
                   "idling, sharp crisp combustion crackle, every combustion knock clearly audible, lumpy and raspy, steady "
                   "constant RPM, no revving, " + TAIL),
    "i6t_on_a": (2, 10.0, True, "Tuned high-performance inline-six diesel truck engine with a straight-through exhaust held at "
                 "high RPM, hard raspy snarling bark, fast staccato combustion knock like a machine gun, aggressive, constant "
                 "RPM, " + TAIL),
    "i6t_off_a": (2, 10.0, True, "Tuned inline-six diesel truck engine with a straight-through exhaust, driver's foot off the "
                  "accelerator, engine braking at medium RPM, hollow raspy fluttering exhaust pulses, crackly burble from the "
                  "open tailpipe, no combustion roar, constant RPM, " + TAIL),
    "v8_idle_a": (2, 10.0, True, "Big displacement V8 truck engine with open headers idling, loud choppy uneven cammed lope, "
                  "every exhaust pulse clearly audible, raw and metallic, steady RPM, no revving, " + TAIL),
    "v8_on_a": (2, 10.0, True, "Big displacement V8 truck engine with open headers held at high RPM at full throttle, loud raw "
                "hard-edged roar, fast barking exhaust pulses, crackling rasp, constant RPM, " + TAIL),
    "v8_off_a": (2, 10.0, True, "Big displacement V8 truck engine with open headers, driver's foot off the accelerator, engine "
                 "braking at medium RPM, deep fluttering burble and gurgle from the headers, no roar, constant RPM, " + TAIL),
    # lote 5 = T-418: V8 refeito (v8_on_a mediu periodicidade grave 0,18 na T-414: roco largo e ressonancia fora da
    # serie harmonica). Redacao sem "rasp/crackle" e com giro fixo e pulsos regulares; 8 s bastam para um loop de 3,2 s.
    "v8_on_b": (5, 8.0, True, "Big-block V8 truck engine with open headers held at constant high RPM on a dyno at full "
                "throttle, deep thundering rhythmic exhaust pulses in a fast even beat, strong steady bass drone with one clear "
                "pitch, no revving, no gear changes, " + TAIL),
    "v8_on_c": (5, 8.0, True, "Big V8 truck engine pulling a heavy trailer uphill at steady medium RPM, deep chugging V8 "
                "rumble, heavy thumping exhaust pulses clearly separated in a regular rhythm, one constant pitch, no revving, "
                + TAIL),
    # usado: v8_on_c (periodicidade grave 0,75). Medidos e nao usados: v8_on_b (linha limpa, 0,51) e v8_off_b (0,35 < 0,52
    # do v8_off_a, que continua)
    "v8_off_b": (5, 8.0, True, "Big V8 truck engine with open headers decelerating in gear with the throttle closed at steady "
                 "medium RPM, deep hollow rhythmic burble, soft regular exhaust pulses, one constant pitch, no roar, no hum, "
                 + TAIL),
    "i4_idle_a": (2, 10.0, True, "Small light-duty Japanese delivery truck, 3-liter four-cylinder diesel engine idling, light "
                  "tinny diesel clatter, every combustion knock clearly audible, slightly rattly, steady constant RPM, no "
                  "revving, " + TAIL),
    "i4_on_a": (2, 10.0, True, "Small light-duty Japanese delivery truck, 3-liter four-cylinder diesel engine held at high RPM "
                "under full power, busy buzzing rattly small diesel, fast staccato combustion knock, thin and urgent, constant "
                "RPM, " + TAIL),
    "i4_off_a": (2, 10.0, True, "Small light-duty Japanese delivery truck, four-cylinder diesel engine, driver's foot off the "
                 "accelerator, engine braking at medium RPM, light hollow fluttering exhaust pulses, soft burble, no combustion "
                 "roar, constant RPM, " + TAIL),
}


def usage(key):
    """Saldo (usados, limite), com repeticao: uma consulta que estoura o tempo nao pode derrubar o lote no meio."""
    for attempt in range(6):
        try:
            return G.usage(key)
        except Exception:  # noqa: BLE001
            time.sleep(5 * (attempt + 1))
    return G.usage(key)


def read_ledger():
    if os.path.exists(LEDGER):
        with open(LEDGER, encoding="utf-8") as f:
            return json.load(f)
    return {"task": "T-404", "generations": []}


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
    ap.add_argument("--tabela", action="store_true", help="imprime o registro em Markdown (para docs/AUDIO_ELEVENLABS.md)")
    ap.add_argument("--batch", type=int, default=0)
    ap.add_argument("--only", default="")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--influence", type=float, default=0.6)
    ap.add_argument("--cap", type=int, default=12000, help="teto de creditos da T-404 inteira")
    ap.add_argument("--reserva", type=int, default=15000, help="saldo que tem de sobrar (vozes dos chefes)")
    ap.add_argument("--rate", type=float, default=10.0, help="creditos por segundo para a previsao (medido em 2026-11-14: 10)")
    a = ap.parse_args()
    led = read_ledger()
    if a.tabela:                                             # regrava o bloco marcado em docs/AUDIO_ELEVENLABS.md
        rows = ["| Lote | Id | Duração | Créditos | Prompt |", "| --- | --- | --- | --- | --- |"]
        for g in led["generations"]:
            rows.append("| %d | %s | %g s | %d | %s |" % (g["batch"], g["id"], g["seconds"], g["credits"], g["prompt"]))
        rows += ["", "Total da T-404: **%d créditos** em %d gerações (10 créditos por segundo de som)." % (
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
        for cid, (lot, sec, loop, prompt) in CLIPS.items():
            have = os.path.exists(os.path.join(OUT, cid + ".mp3"))
            print("%s lote %d  %-12s %4.1f s  %s" % ("OK   " if have else "FALTA", lot, cid, sec, prompt[:90]))
        print("gasto registrado da T-404: %d creditos em %d geracoes" % (spent(led), len(led["generations"])))
        return
    key = G.load_key()
    used, limit = usage(key)
    print("saldo: usados %d de %d, restam %d" % (used, limit, limit - used))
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
            print("PAROU: %s passaria do teto da T-404 (%d + %d > %d)" % (cid, spent(led), guess, a.cap))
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
            code = getattr(e, "code", "")
            print("ERRO %s: %s %s" % (cid, type(e).__name__, code))
            break
        os.makedirs(OUT, exist_ok=True)
        with open(os.path.join(OUT, cid + ".mp3"), "wb") as f:
            f.write(data)
        cost = 0
        for _try in range(12):                               # o contador da conta atualiza com alguns segundos de atraso
            time.sleep(3.0)
            after, _ = usage(key)
            cost = after - used
            if cost > 0:
                break
        if sec > 0 and cost > 0:
            rate = cost / sec                                # previsao das proximas = o custo medido
        led["generations"].append({"id": cid, "batch": lot, "file": cid + ".mp3", "seconds": sec, "loop": loop,
                                   "influence": a.influence, "prompt": prompt, "credits": cost,
                                   "utc": time.strftime("%Y-%m-%d %H:%M", time.gmtime())})
        write_ledger(led)
        print("%-12s %4.1f s  %3d KB  %d creditos (%.1f por segundo)  total T-404 %d" % (
            cid, sec, len(data) // 1024, cost, cost / sec, spent(led)))
    time.sleep(8.0)
    used, limit = usage(key)
    zero = [g for g in led["generations"] if int(g["credits"]) == 0]
    left = (used - start_used) - (spent(led) - start_spent)
    if zero and left > 0:                                    # contador atrasado: divide o que faltou pelo tempo de cada clipe
        tot = sum(float(g["seconds"]) for g in zero)
        for g in zero:
            g["credits"] = int(round(left * float(g["seconds"]) / tot))
            g["note"] = "custo lido depois (contador da conta com atraso)"
        write_ledger(led)
    print("saldo: usados %d de %d, restam %d; T-404 gastou %d" % (used, limit, limit - used, spent(led)))


if __name__ == "__main__":
    main()
