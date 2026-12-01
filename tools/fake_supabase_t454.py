"""T-454: FAKE Supabase for `ACCOUNT=1 bash tools/net_test.sh` (local only, standard library only).

Answers the few endpoints the Godot server uses in account mode, keeping the saves in memory:
  GET  /auth/v1/.well-known/jwks.json      -> game/tests/fixtures/jwt_test_jwks.json (throwaway test keys)
  POST /rest/v1/rpc/srv_ensure_profile     -> {"ok": true}
  POST /rest/v1/rpc/srv_get_account        -> name "Teste <first 4 of id>", 1 entitlement, 3 gems, save_rev
  GET  /rest/v1/player_saves?...user_id=eq.<id>
  POST /rest/v1/rpc/srv_put_save           -> compare-and-swap on rev, like the real function
T-542 ("Excluir conta", the calls the GAME makes with the player's token; the token is only read, never checked):
  POST /rest/v1/rpc/request_account_deletion {"p_via": "app"} -> {"ok", "requested_at", "delete_after"}
  POST /rest/v1/rpc/cancel_account_deletion                     -> {"ok", "canceled"}
  GET  /rest/v1/player_profiles?select=friend_code              -> [{"friend_code"}] (own row only, like RLS)
  GET  /rest/v1/account_deletion_requests?select=requested_at&status=eq.pending
  POST /_test/purge {"advance_days": n}  -> the same rule as private.purge_deleted_accounts() of
       docs/conta/migracoes/003_apagar_contas_7_dias.sql (test clock moved n days ahead)
  Tests: tools/test_account_deletion_t542.py.
Requires the header apikey (any value) on /rest/ calls, like the real gateway. Logs one line per request.
Usage: python tools/fake_supabase_t454.py <port> [seed.json]
  seed.json = save every new account already has in the fake database (rev 1), like a `tester` account with money.
"""
import base64
import datetime
import json
import os
import random
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JWKS = open(os.path.join(ROOT, "game", "tests", "fixtures", "jwt_test_jwks.json"), encoding="utf-8").read()
SAVES = {}   # user -> {"rev": int, "profile": dict}
SEED = None
# T-542: accounts and deletion requests (auth.users + player_profiles + account_deletion_requests, in memory)
USERS = {}      # user -> {"friend_code": str, "status": "active" | "deletion_pending"}
REQUESTS = []   # {"request_id", "user_id", "via", "status", "requested_at", "done_at", "canceled_at", "note"}
CLOCK = {"offset_days": 0.0}
GRACE_DAYS = 7
MARGIN_H = 1


def now():
    return datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(days=CLOCK["offset_days"])


def user_of_token(headers):
    """sub of the Bearer token (payload only; the fake never checks the signature)."""
    auth = headers.get("Authorization", "")
    parts = auth[7:].split(".") if auth.startswith("Bearer ") else []
    if len(parts) != 3:
        return ""
    pad = parts[1] + "=" * (-len(parts[1]) % 4)
    try:
        return json.loads(base64.urlsafe_b64decode(pad)).get("sub", "")
    except ValueError:
        return ""


def ensure_user(user):
    if user and user not in USERS:
        alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        USERS[user] = {"friend_code": "".join(random.choice(alphabet) for _ in range(8)), "status": "active"}
    return USERS.get(user)


def pending_of(user):
    return next((r for r in REQUESTS if r["user_id"] == user and r["status"] == "pending"), None)


def request_deletion(user, via):
    """public.request_account_deletion: one pending request per user; marks the profile deletion_pending."""
    if not user:
        return 401, {"message": "JWT required"}
    if via not in ("app", "web"):
        return 400, {"message": "p_via deve ser app ou web"}
    if user not in USERS:
        return 200, {"ok": False, "error": "no_profile"}
    r = pending_of(user)
    if r is None:
        r = {"request_id": len(REQUESTS) + 1, "user_id": user, "via": via, "status": "pending",
             "requested_at": now(), "done_at": None, "canceled_at": None, "note": None}
        REQUESTS.append(r)
    if USERS[user]["status"] == "active":
        USERS[user]["status"] = "deletion_pending"
    after = r["requested_at"] + datetime.timedelta(days=GRACE_DAYS)
    return 200, {"ok": True, "requested_at": r["requested_at"].isoformat(), "delete_after": after.isoformat()}


def cancel_deletion(user):
    if not user:
        return 401, {"message": "JWT required"}
    r = pending_of(user)
    if r is not None:
        r["status"], r["canceled_at"] = "canceled", now()
    if user in USERS and USERS[user]["status"] == "deletion_pending":
        USERS[user]["status"] = "active"
    return 200, {"ok": True, "canceled": r is not None}


def purge():
    """private.purge_deleted_accounts(): pending requests whose 7 days end within the margin are marked done and the
    user goes away (cascade: profile, save); the request stays without an owner (user_id None)."""
    out = {"ok": True, "deleted": 0, "already_gone": 0, "failed": 0}
    limit = now() + datetime.timedelta(hours=MARGIN_H)
    for r in sorted(REQUESTS, key=lambda x: x["requested_at"]):
        if r["status"] != "pending" or r["requested_at"] + datetime.timedelta(days=GRACE_DAYS) > limit:
            continue
        r["status"], r["done_at"] = "done", now()
        user = r["user_id"]
        if user in USERS:
            del USERS[user]
            SAVES.pop(user, None)
            out["deleted"] += 1
        else:
            out["already_gone"] += 1
        r["user_id"] = None
    return out


def save_of(user):
    if user not in SAVES and SEED is not None:
        SAVES[user] = {"rev": 1, "profile": dict(SEED)}
    return SAVES.get(user)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def _send(self, code, obj):
        body = (obj if isinstance(obj, str) else json.dumps(obj)).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
        print("FAKE_SUPABASE %s %s -> %d" % (self.command, self.path.split("?")[0], code), flush=True)

    def do_GET(self):
        if self.path == "/auth/v1/.well-known/jwks.json":
            return self._send(200, JWKS)
        if not self.headers.get("apikey"):
            return self._send(401, {"message": "no apikey"})
        if self.path.startswith("/rest/v1/player_profiles?") or self.path.startswith("/rest/v1/account_deletion_requests?"):
            user = user_of_token(self.headers)
            if not user:
                return self._send(401, {"message": "JWT required"})
            if self.path.startswith("/rest/v1/player_profiles?"):
                u = ensure_user(user)
                return self._send(200, [{"friend_code": u["friend_code"]}])
            r = pending_of(user)
            return self._send(200, [] if r is None else [{"requested_at": r["requested_at"].isoformat()}])
        if self.path.startswith("/rest/v1/player_saves?"):
            user = self.path.split("user_id=eq.")[-1]
            s = save_of(user)
            return self._send(200, [] if s is None else [{"rev": s["rev"], "save_version": 2, "profile": s["profile"]}])
        return self._send(404, {"message": "not found"})

    def do_POST(self):
        if not self.headers.get("apikey"):
            return self._send(401, {"message": "no apikey"})
        args = json.loads(self.rfile.read(int(self.headers.get("Content-Length", "0"))) or b"{}")
        if self.path == "/_test/purge":
            CLOCK["offset_days"] += float(args.get("advance_days", 0))
            return self._send(200, purge())
        fn = self.path.split("/rest/v1/rpc/")[-1]
        if fn == "request_account_deletion":
            user = user_of_token(self.headers)
            ensure_user(user)
            return self._send(*request_deletion(user, args.get("p_via", "app")))
        if fn == "cancel_account_deletion":
            return self._send(*cancel_deletion(user_of_token(self.headers)))
        user = args.get("p_user", "")
        if fn == "srv_ensure_profile":
            return self._send(200, {"ok": True})
        if fn == "srv_get_account":
            return self._send(200, {"ok": True, "display_name": "Teste " + user[:4], "name_tag": 1234,
                                    "friend_code": "TESTE234", "role": "player", "status": "active", "onboarded": False,
                                    "save_rev": (save_of(user) or {}).get("rev", 0), "entitlements": ["cab:americana"],
                                    "gems": 3, "deletion_pending": False})
        if fn == "srv_put_save":
            cur = (save_of(user) or {}).get("rev", 0)
            if cur != args["p_base_rev"]:
                return self._send(200, {"ok": False, "error": "rev_conflict", "rev": cur})
            prof = dict(args["p_profile"])
            prof.pop("entitlements", None)
            SAVES[user] = {"rev": cur + 1, "profile": prof}
            print("FAKE_SUPABASE_SAVE %s rev=%d money=%s" % (user[:8], cur + 1, prof.get("money")), flush=True)
            return self._send(200, {"ok": True, "rev": cur + 1})
        return self._send(404, {"message": "not found"})


if __name__ == "__main__":
    SEED = json.load(open(sys.argv[2], encoding="utf-8")) if len(sys.argv) > 2 else None
    ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
