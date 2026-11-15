#!/usr/bin/env python
"""T-422: gera no ElevenLabs as 131 falas dos 7 chefes (docs/audio_falas_chefes_t394.csv), cada uma com a VOZ do chefe
(o nome da voz no ElevenLabs = coluna nome_elevenlabs, a mesma da amostra .mp3 na pasta do personagem).

Uso (raiz do projeto, `python -I tools/gen_falas_chefes_t422.py ...`):
  --check                  saldo e se as 7 vozes existem na conta (nao gasta nada)
  --only id1,id2           so essas falas (ex.: intro_1) ; --voz chefe_01 filtra por voz
  --takes N                versoes por fala (padrao 2); fica a de duracao mais proxima da duracao_alvo_s
  --cap N                  teto de creditos desta rodada (padrao 7000); para ao chegar
  --floor N                para se o saldo restante ficar abaixo disso (padrao 15500: reserva das vozes = 15000)
  --force                  refaz falas que ja tem arquivo
  --clone                  as vozes do chefe nao existem na conta (so a amostra .mp3 na pasta): cria um clone temporario da
                           amostra (Instant Voice Cloning), gera as falas dele e APAGA o clone (so o que o script criou).
                           Precisa de 1 vaga livre de voz propria (Starter = 10). --keep nao apaga o clone.
O escolhido vai para docs/Personagens/<pasta>/voz/<id>.mp3 (o importador tools/importar_vozes_personagem.py faz o resto);
todas as versoes ficam em docs/audio_falas_chefes_t422/takes/. A chave vem de .chaves.env e NUNCA e impressa.
"""
import argparse
import csv
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_audio as ga  # noqa: E402

ROOT = ga.ROOT
CSV = os.path.join(ROOT, "docs", "audio_falas_chefes_t394.csv")
OUT = os.path.join(ROOT, "docs", "audio_falas_chefes_t422")
LEDGER = os.path.join(OUT, "ledger.json")
MODEL = "eleven_v3"
FMT = "mp3_44100_128"        # 128 kbps CBR: duracao = bytes * 8 / 128000


def http(method, path, key, body=None, accept="application/json"):
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(ga.API + path, data=data, method=method,
                                 headers={"xi-api-key": key, "Content-Type": "application/json", "Accept": accept})
    with urllib.request.urlopen(req, timeout=180) as r:
        return r.read()


def remaining(key):
    d = json.loads(http("GET", "/v1/user/subscription", key))
    return int(d["character_limit"]) - int(d["character_count"])


def voices(key):
    d = json.loads(http("GET", "/v1/voices", key))
    return {v["name"]: v["voice_id"] for v in d.get("voices", [])}


def clone(key, name, sample):
    """Instant Voice Cloning da amostra; devolve o voice_id. Nome 'T422 ...' para ninguem confundir com as vozes do jogo."""
    import uuid
    b = uuid.uuid4().hex
    crlf = chr(13) + chr(10)

    def part(n, v):
        return ("--" + b + crlf + 'Content-Disposition: form-data; name="' + n + '"' + crlf + crlf + v + crlf).encode()
    with open(sample, "rb") as f:
        data = f.read()
    head = ("--" + b + crlf + 'Content-Disposition: form-data; name="files"; filename="a.mp3"' + crlf
            + "Content-Type: audio/mpeg" + crlf + crlf).encode()
    body = (part("name", "T422 temporario " + name) + part("description", "clone da amostra do chefe (T-422), apagado ao fim")
            + head + data + crlf.encode() + ("--" + b + "--" + crlf).encode())
    req = urllib.request.Request(ga.API + "/v1/voices/add", data=body, method="POST",
                                 headers={"xi-api-key": key, "Content-Type": "multipart/form-data; boundary=" + b})
    with urllib.request.urlopen(req, timeout=180) as r:
        return json.load(r)["voice_id"]


def load_rows():
    with open(CSV, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def load_ledger():
    if os.path.exists(LEDGER):
        with open(LEDGER, encoding="utf-8") as f:
            return json.load(f)
    return {"spent": 0, "takes": {}}


def save_ledger(led):
    os.makedirs(OUT, exist_ok=True)
    with open(LEDGER, "w", encoding="utf-8") as f:
        json.dump(led, f, ensure_ascii=False, indent=1)


def dur(path):
    return os.path.getsize(path) * 8 / 128000.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--only", default="")
    ap.add_argument("--voz", default="")
    ap.add_argument("--takes", type=int, default=2)
    ap.add_argument("--cap", type=int, default=7000)
    ap.add_argument("--floor", type=int, default=15500)
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--clone", action="store_true")
    ap.add_argument("--keep", action="store_true")
    a = ap.parse_args()
    key = ga.load_key()
    rows = load_rows()
    rem = remaining(key)
    names = sorted({r["nome_elevenlabs"] for r in rows})
    vmap = voices(key)
    missing = [n for n in names if n not in vmap]
    print("saldo restante: %d creditos | falas: %d | caracteres: %d" % (rem, len(rows), sum(len(r["texto_elevenlabs"]) for r in rows)))
    print("vozes na conta: %d/%d%s" % (len(names) - len(missing), len(names), (" | FALTAM: " + ", ".join(missing)) if missing else ""))
    if a.check:
        return 0 if not missing else 2
    if missing and not a.clone:
        print("PARE: ha voz que nao existe na conta (nome exato). Use --clone (precisa de vaga de voz) ou crie-as no ElevenLabs.")
        return 2
    only = {x for x in a.only.split(",") if x}
    led = load_ledger()
    start_spent = led["spent"]
    done = 0
    cloned = {}
    for r in rows:
        fid, voz = r["id"], r["voz"]
        if only and fid not in only and ("%s_%s" % (voz, fid)) not in only:
            continue
        if a.voz and voz != a.voz:
            continue
        dest = os.path.join(ROOT, r["arquivo_esperado"].replace("/", os.sep))
        key_id = "%s/%s" % (voz, fid)
        if os.path.exists(dest) and not a.force:
            continue
        text = r["texto_elevenlabs"]
        cost = len(text) * a.takes
        if led["spent"] - start_spent + cost > a.cap:
            print("PARE: teto da rodada (%d) atingido em %s" % (a.cap, key_id))
            break
        if rem - cost < a.floor:
            print("PARE: o saldo cairia abaixo de %d (reserva das vozes) em %s; saldo %d" % (a.floor, key_id, rem))
            break
        name = r["nome_elevenlabs"]
        if name not in vmap:
            sample = os.path.join(os.path.dirname(os.path.dirname(dest)), name + ".mp3")
            if not os.path.exists(sample):
                print("PARE: sem amostra %s" % sample)
                return 2
            vmap[name] = clone(key, name, sample)
            cloned[name] = vmap[name]
            print("clone temporario criado para %s" % name)
        takes = []
        for k in range(1, a.takes + 1):
            body = {"text": text, "model_id": MODEL, "language_code": "ja"}
            path = "/v1/text-to-speech/%s?output_format=%s" % (vmap[r["nome_elevenlabs"]], FMT)
            try:
                audio = http("POST", path, key, body, accept="audio/mpeg")
            except urllib.error.HTTPError as e:
                print("ERRO %s take %d: HTTP %d %s" % (key_id, k, e.code, e.read()[:200]))
                save_ledger(led)
                return 3
            tp = os.path.join(OUT, "takes", voz, "%s_t%d.mp3" % (fid, k))
            os.makedirs(os.path.dirname(tp), exist_ok=True)
            with open(tp, "wb") as f:
                f.write(audio)
            takes.append(tp)
            led["spent"] += len(text)
            rem -= len(text)
            time.sleep(0.3)
        target = float(r["duracao_alvo_s"] or 2.0)
        best = min(takes, key=lambda p: abs(dur(p) - target))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(best, "rb") as fi, open(dest, "wb") as fo:
            fo.write(fi.read())
        led["takes"][key_id] = {"escolhido": os.path.basename(best), "alvo": target,
                                "duracoes": [round(dur(p), 2) for p in takes], "creditos": len(text) * a.takes}
        save_ledger(led)
        done += 1
        print("%s: ok (alvo %.2fs, versoes %s) -> %s" % (key_id, target, [round(dur(p), 2) for p in takes], os.path.basename(best)))
    if cloned and not a.keep:
        for n, vid in cloned.items():
            try:
                http("DELETE", "/v1/voices/" + vid, key)
                print("clone temporario apagado: %s" % n)
            except urllib.error.HTTPError as e:
                print("AVISO: nao consegui apagar o clone %s (%d); apague no ElevenLabs" % (n, e.code))
    print("gerados nesta rodada: %d | creditos gastos nesta rodada: %d | total do registro: %d | saldo restante: %d"
          % (done, led["spent"] - start_spent, led["spent"], rem))
    return 0


if __name__ == "__main__":
    sys.exit(main())
