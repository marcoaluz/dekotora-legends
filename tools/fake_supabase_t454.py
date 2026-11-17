"""T-454: FAKE Supabase for `ACCOUNT=1 bash tools/net_test.sh` (local only, standard library only).

Answers the few endpoints the Godot server uses in account mode, keeping the saves in memory:
  GET  /auth/v1/.well-known/jwks.json      -> game/tests/fixtures/jwt_test_jwks.json (throwaway test keys)
  POST /rest/v1/rpc/srv_ensure_profile     -> {"ok": true}
  POST /rest/v1/rpc/srv_get_account        -> name "Teste <first 4 of id>", 1 entitlement, 3 gems, save_rev
  GET  /rest/v1/player_saves?...user_id=eq.<id>
  POST /rest/v1/rpc/srv_put_save           -> compare-and-swap on rev, like the real function
Requires the header apikey (any value) on /rest/ calls, like the real gateway. Logs one line per request.
Usage: python tools/fake_supabase_t454.py <port> [seed.json]
  seed.json = save every new account already has in the fake database (rev 1), like a `tester` account with money.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JWKS = open(os.path.join(ROOT, "game", "tests", "fixtures", "jwt_test_jwks.json"), encoding="utf-8").read()
SAVES = {}   # user -> {"rev": int, "profile": dict}
SEED = json.load(open(sys.argv[2], encoding="utf-8")) if len(sys.argv) > 2 else None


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
        if self.path.startswith("/rest/v1/player_saves?"):
            user = self.path.split("user_id=eq.")[-1]
            s = save_of(user)
            return self._send(200, [] if s is None else [{"rev": s["rev"], "save_version": 2, "profile": s["profile"]}])
        return self._send(404, {"message": "not found"})

    def do_POST(self):
        if not self.headers.get("apikey"):
            return self._send(401, {"message": "no apikey"})
        args = json.loads(self.rfile.read(int(self.headers.get("Content-Length", "0"))) or b"{}")
        fn = self.path.split("/rest/v1/rpc/")[-1]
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
    ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
