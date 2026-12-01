"""T-542: checks the "Excluir conta" flow against the FAKE Supabase (tools/fake_supabase_t454.py), with the same
URLs, headers and bodies the game sends (game/scripts/account/client/account_deletion.gd), and the rule of the
database routine (docs/conta/migracoes/003_apagar_contas_7_dias.sql) mirrored in fake_supabase.purge().
Local only (127.0.0.1, random port), standard library only. Usage (project root): python -I tools/test_account_deletion_t542.py
Exit code 0 = everything passed.
"""
import base64
import json
import os
import sys
import threading
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fake_supabase_t454 as fake  # noqa: E402

FAILS = []


def check(cond, msg):
    print(("  ok    " if cond else "  FALHA ") + msg)
    if not cond:
        FAILS.append(msg)


def token(user):
    enc = lambda d: base64.urlsafe_b64encode(json.dumps(d).encode()).decode().rstrip("=")
    return "%s.%s.sig" % (enc({"alg": "ES256"}), enc({"sub": user, "role": "authenticated"}))


def call(base, method, path, user=None, body=None):
    headers = {"apikey": "sb_publishable_TEST_ONLY", "Content-Type": "application/json", "Accept": "application/json"}
    if user:
        headers["Authorization"] = "Bearer " + token(user)
    data = json.dumps(body).encode() if body is not None else (b"{}" if method == "POST" else None)
    req = urllib.request.Request(base + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return r.status, json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"null")


def main():
    srv = fake.ThreadingHTTPServer(("127.0.0.1", 0), fake.Handler)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = "http://127.0.0.1:%d" % srv.server_address[1]
    ana, beto = "00000000-0000-0000-0000-00000000a542", "00000000-0000-0000-0000-00000000b542"

    code, rows = call(base, "GET", "/rest/v1/player_profiles?select=friend_code&limit=1", ana)
    check(code == 200 and len(rows) == 1 and len(rows[0]["friend_code"]) == 8, "codigo de amigo da propria conta")
    friend = rows[0]["friend_code"]
    code, _ = call(base, "POST", "/rest/v1/rpc/request_account_deletion", None, {"p_via": "app"})
    check(code == 401, "sem token: recusado")
    code, r = call(base, "POST", "/rest/v1/rpc/request_account_deletion", ana, {"p_via": "app"})
    check(code == 200 and r["ok"] and "delete_after" in r, "pedido registrado com a data de fim")
    code, r2 = call(base, "POST", "/rest/v1/rpc/request_account_deletion", ana, {"p_via": "app"})
    check(r2["requested_at"] == r["requested_at"], "pedir de novo nao cria outro pedido")
    code, rows = call(base, "GET", "/rest/v1/account_deletion_requests?select=requested_at&status=eq.pending&limit=1", ana)
    check(len(rows) == 1, "pendente aparece para a propria conta")
    code, rows = call(base, "GET", "/rest/v1/account_deletion_requests?select=requested_at&status=eq.pending&limit=1", beto)
    check(rows == [], "outra conta nao ve o pedido")
    code, r = call(base, "POST", "/rest/v1/rpc/cancel_account_deletion", ana)
    check(r == {"ok": True, "canceled": True}, "desistir cancela")
    check(fake.USERS[ana]["status"] == "active", "perfil volta a active")
    code, r = call(base, "POST", "/rest/v1/rpc/cancel_account_deletion", ana)
    check(r["canceled"] is False, "desistir sem pedido: nada a cancelar")

    call(base, "POST", "/rest/v1/rpc/request_account_deletion", ana, {"p_via": "app"})
    call(base, "GET", "/rest/v1/player_profiles?select=friend_code&limit=1", beto)
    code, r = call(base, "POST", "/_test/purge", body={"advance_days": 6})
    check(r["deleted"] == 0 and ana in fake.USERS, "6 dias depois: ainda nao apaga")
    code, r = call(base, "POST", "/_test/purge", body={"advance_days": 0.96})
    check(r["deleted"] == 1 and ana not in fake.USERS, "7 dias (menos a margem de 1 h): apaga a conta")
    check(beto in fake.USERS, "a conta sem pedido continua")
    done = [x for x in fake.REQUESTS if x["status"] == "done"]
    check(len(done) == 1 and done[0]["user_id"] is None, "o pedido fica como feito e sem dono (prova do pedido)")
    check(friend not in [u["friend_code"] for u in fake.USERS.values()], "o codigo de amigo some junto")
    code, r = call(base, "POST", "/_test/purge", body={"advance_days": 1})
    check(r["deleted"] == 0 and r["already_gone"] == 0, "rodar de novo nao faz nada")
    srv.shutdown()
    print("\n%d falhas" % len(FAILS))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
