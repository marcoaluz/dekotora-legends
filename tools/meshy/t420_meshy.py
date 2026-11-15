"""T-420: cliente da API da Meshy para os lotes 2, 3 e 4 da parte 4 do 23F (placas, detalhes de caminhão, objetos de fase).

A chave vem de .chaves.env (MESHY_API_KEY) e só vai para os.environ; nunca é impressa nem gravada.
Regra de créditos do Marco: gastar só até (saldo atual - 150). Cada pedido confere o saldo antes (grátis) e PARA se
o saldo depois do pedido ficaria abaixo de 150.

Uso (raiz do projeto, Git Bash):
    python -I tools/meshy/t420_meshy.py balance
    python -I tools/meshy/t420_meshy.py preview <lote> <nome> <polys> "<prompt>"      # smart-topology meshy-t2.5, 5 créditos
    python -I tools/meshy/t420_meshy.py refine <lote> <nome> <preview_id> "<texture_prompt>"   # textura PBR 2K, 10 créditos
    python -I tools/meshy/t420_meshy.py wait <task_id> [<task_id> ...]
    python -I tools/meshy/t420_meshy.py download <task_id> <pasta>
    python -I tools/meshy/t420_meshy.py batch <jobs.json>        # [{"kind": "preview"|"refine", ...campos acima...}]
Registro de cada tarefa criada (sem a chave): docs/Referencias/Meshy t420/tasks.json (fora do Git).
"""
from __future__ import annotations

import json
import os
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORK = os.path.join(ROOT, "docs", "Referencias", "Meshy t420")
API = "https://api.meshy.ai"
RESERVE = 150
COST = {"preview": 5, "refine": 10}


def _key() -> str:
    if not os.environ.get("MESHY_API_KEY"):
        with open(os.path.join(ROOT, ".chaves.env"), encoding="utf-8") as fh:
            for line in fh:
                k, _, v = line.strip().partition("=")
                if k.strip() == "MESHY_API_KEY":
                    os.environ["MESHY_API_KEY"] = v.strip().strip('"').strip("'")
    k = os.environ.get("MESHY_API_KEY", "")
    if not k:
        raise SystemExit("ERRO: MESHY_API_KEY ausente")
    return k


def _req(method: str, path: str, body: dict | None = None) -> dict:
    data = json.dumps(body).encode("utf-8") if body is not None else None
    r = urllib.request.Request(API + path, data=data, method=method)
    r.add_header("Authorization", "Bearer " + _key())
    r.add_header("Content-Type", "application/json")
    r.add_header("User-Agent", "t420-client")
    try:
        with urllib.request.urlopen(r, timeout=120) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        raise SystemExit("ERRO HTTP %d em %s %s: %s" % (e.code, method, path, e.read().decode("utf-8", "replace")[:500]))


def balance() -> int:
    return int(_req("GET", "/openapi/v1/balance").get("balance", -1))


def _log(rec: dict) -> None:
    os.makedirs(WORK, exist_ok=True)
    p = os.path.join(WORK, "tasks.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else []
    data.append(rec)
    with open(p, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)


def _guard(kind: str) -> int:
    b = balance()
    if b - COST[kind] < RESERVE:
        raise SystemExit("PARADO: saldo %d; um %s (%d) deixaria abaixo da reserva %d" % (b, kind, COST[kind], RESERVE))
    return b


def preview(lot: str, name: str, polys: int, prompt: str) -> str:
    b = _guard("preview")
    body = {"mode": "preview", "prompt": prompt, "model_type": "smart-topology", "ai_model": "meshy-t2.5",
            "target_polycount": int(polys), "target_formats": ["glb"]}
    tid = _req("POST", "/openapi/v2/text-to-3d", body).get("result", "")
    _log({"lot": lot, "name": name, "kind": "preview", "ai_model": "meshy-t2.5 smart-topology", "polys": int(polys),
          "prompt": prompt, "task_id": tid, "balance_before": b, "created": time.strftime("%Y-%m-%d %H:%M:%S")})
    print("PREVIEW", lot, name, tid, "saldo antes", b, flush=True)
    return tid


def refine(lot: str, name: str, preview_id: str, tprompt: str) -> str:
    b = _guard("refine")
    body = {"mode": "refine", "preview_task_id": preview_id, "ai_model": "meshy-6", "enable_pbr": True,
            "texture_resolution": "2k", "remove_lighting": True, "target_formats": ["glb"]}
    if tprompt:
        body["texture_prompt"] = tprompt
    tid = _req("POST", "/openapi/v2/text-to-3d", body).get("result", "")
    _log({"lot": lot, "name": name, "kind": "refine", "preview_task_id": preview_id, "texture_prompt": tprompt,
          "task_id": tid, "balance_before": b, "created": time.strftime("%Y-%m-%d %H:%M:%S")})
    print("REFINE", lot, name, tid, "saldo antes", b, flush=True)
    return tid


def task(tid: str) -> dict:
    return _req("GET", "/openapi/v2/text-to-3d/" + tid)


def wait(ids: list) -> None:
    left = list(ids)
    t0 = time.time()
    while left and time.time() - t0 < 1500:
        for tid in list(left):
            t = task(tid)
            st = t.get("status")
            if st in ("SUCCEEDED", "FAILED", "CANCELED"):
                print("FIM", tid, st, "creditos", t.get("consumed_credits"), (t.get("task_error") or {}).get("message", ""),
                      flush=True)
                left.remove(tid)
        if left:
            time.sleep(15)
    for tid in left:
        print("AINDA", tid, task(tid).get("progress"), flush=True)


def _get(url: str, path: str) -> None:
    r = urllib.request.Request(url, headers={"User-Agent": "t420-client"})
    with urllib.request.urlopen(r, timeout=300) as resp, open(path, "wb") as fh:
        fh.write(resp.read())


def download(tid: str, folder: str) -> None:
    t = task(tid)
    if t.get("status") != "SUCCEEDED":
        raise SystemExit("ERRO: %s está %s" % (tid, t.get("status")))
    os.makedirs(folder, exist_ok=True)
    meta = {k: t.get(k) for k in ("id", "type", "prompt", "texture_prompt", "status", "consumed_credits", "created_at",
                                  "finished_at", "preceding_tasks")}
    url = (t.get("model_urls") or {}).get("glb")
    if url:
        _get(url, os.path.join(folder, "model.glb"))
    for i, tex in enumerate(t.get("texture_urls") or []):
        for k, u in tex.items():
            if u:
                _get(u, os.path.join(folder, "tex%d_%s.png" % (i, k)))
    if t.get("thumbnail_url"):
        _get(t["thumbnail_url"], os.path.join(folder, "thumb.png"))
    with open(os.path.join(folder, "task.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=2)
    print("BAIXADO", tid, "->", folder, sorted(os.listdir(folder)), flush=True)


def batch(path: str) -> None:
    jobs = json.load(open(path, encoding="utf-8"))
    ids = {}
    for j in jobs:
        if j["kind"] == "preview":
            ids[j["name"]] = preview(j["lot"], j["name"], j.get("polys", 3000), j["prompt"])
        else:
            ids[j["name"]] = refine(j["lot"], j["name"], j["preview_id"], j.get("texture_prompt", ""))
    out = os.path.splitext(path)[0] + "_ids.json"
    with open(out, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(ids, fh, ensure_ascii=False, indent=2)
    print("IDS", out, flush=True)


def main() -> None:
    a = sys.argv[1:]
    if not a:
        raise SystemExit(__doc__)
    cmd = a[0]
    if cmd == "balance":
        print("SALDO", balance())
    elif cmd == "preview":
        preview(a[1], a[2], int(a[3]), a[4])
    elif cmd == "refine":
        refine(a[1], a[2], a[3], a[4] if len(a) > 4 else "")
    elif cmd == "wait":
        wait(a[1:])
    elif cmd == "download":
        download(a[1], a[2])
    elif cmd == "batch":
        batch(a[1])
    elif cmd == "show":
        t = task(a[1])
        print(json.dumps({k: t.get(k) for k in ("id", "status", "progress", "consumed_credits", "model_urls")}, indent=1))
    else:
        raise SystemExit(__doc__)


main()
