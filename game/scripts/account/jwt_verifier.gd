class_name JwtVerifier
extends RefCounted
## T-454: checks a Supabase access token (JWT) locally, without network: signature with the project's public keys
## (JWKS, ES256 today; RS256 also works), expiry, audience, issuer and role. Pure code (runs in tests and the server).
## Result of verify(): {"ok": true, "claims": {...}} or {"ok": false, "error": "<code>"}. Error codes:
##   malformed, too_long, alg_not_allowed, unknown_kid, bad_signature, expired, not_yet_valid,
##   bad_audience, bad_issuer, bad_role, no_subject

const MAX_TOKEN_LENGTH: int = 8192
const ALLOWED_ALGS: Array[String] = ["ES256", "RS256"]

var audience: String = "authenticated"
var issuer: String = ""                  # "<SUPABASE_URL>/auth/v1"; "" = not checked
var required_role: String = "authenticated"
var leeway_s: float = 10.0               # clock difference tolerated on exp/nbf/iat
var keys: Dictionary = {}                # kid -> {"alg": String, "key": CryptoKey}

var _crypto := Crypto.new()


## Replaces the key set with the usable keys of a JWKS document. Returns how many were loaded.
func load_jwks(jwks: Variant) -> int:
	keys = {}
	if not (jwks is Dictionary) or not ((jwks as Dictionary).get("keys", null) is Array):
		return 0
	for k in (jwks as Dictionary)["keys"]:
		if not (k is Dictionary):
			continue
		var kid: String = String((k as Dictionary).get("kid", ""))
		var made: Dictionary = JwkKey.from_jwk(k)
		if kid != "" and not made.is_empty():
			keys[kid] = made
	return keys.size()


func has_keys() -> bool:
	return not keys.is_empty()


## Header and payload of a token WITHOUT checking anything (logs/tests only). {} if malformed.
static func peek(token: String) -> Dictionary:
	var parts: PackedStringArray = token.split(".")
	if parts.size() != 3:
		return {}
	var header: Variant = _json_of(parts[0])
	var payload: Variant = _json_of(parts[1])
	if not (header is Dictionary) or not (payload is Dictionary):
		return {}
	return {"header": header, "payload": payload}


func verify(token: String, now_unix: float) -> Dictionary:
	if token.length() > MAX_TOKEN_LENGTH:
		return _fail("too_long")
	var parts: PackedStringArray = token.split(".")
	if parts.size() != 3:
		return _fail("malformed")
	var header: Variant = _json_of(parts[0])
	var claims: Variant = _json_of(parts[1])
	var sig: PackedByteArray = JwkKey.b64url_decode(parts[2])
	if not (header is Dictionary) or not (claims is Dictionary) or sig.is_empty():
		return _fail("malformed")
	var alg: String = String((header as Dictionary).get("alg", ""))
	if not (alg in ALLOWED_ALGS):                     # "none", HS256 (alg confusion) etc. are refused
		return _fail("alg_not_allowed")
	var kid: String = String((header as Dictionary).get("kid", ""))
	if not keys.has(kid):
		return _fail("unknown_kid")
	var entry: Dictionary = keys[kid]
	if String(entry["alg"]) != alg:
		return _fail("alg_not_allowed")
	if not _signature_ok(alg, parts[0] + "." + parts[1], sig, entry["key"]):
		return _fail("bad_signature")
	return _check_claims(claims, now_unix)


func _signature_ok(alg: String, signing_input: String, sig: PackedByteArray, key: CryptoKey) -> bool:
	var digest: PackedByteArray = signing_input.sha256_buffer()
	if alg == "ES256":
		var der: PackedByteArray = JwkKey.ecdsa_raw_to_der(sig)
		return not der.is_empty() and _crypto.verify(HashingContext.HASH_SHA256, digest, der, key)
	return _crypto.verify(HashingContext.HASH_SHA256, digest, sig, key)


func _check_claims(c: Dictionary, now: float) -> Dictionary:
	var exp: Variant = c.get("exp", null)
	if not (exp is float or exp is int):
		return _fail("expired")                          # a token without expiry is never accepted
	if now > float(exp) + leeway_s:
		return _fail("expired")
	var nbf: Variant = c.get("nbf", null)
	if (nbf is float or nbf is int) and now + leeway_s < float(nbf):
		return _fail("not_yet_valid")
	var iat: Variant = c.get("iat", null)
	if (iat is float or iat is int) and now + leeway_s < float(iat):
		return _fail("not_yet_valid")
	if audience != "" and not _aud_has(c.get("aud", null), audience):
		return _fail("bad_audience")
	if issuer != "" and String(c.get("iss", "")) != issuer:
		return _fail("bad_issuer")
	if required_role != "" and String(c.get("role", "")) != required_role:
		return _fail("bad_role")
	if not is_uuid(String(c.get("sub", ""))):
		return _fail("no_subject")
	return {"ok": true, "claims": c}


static func _aud_has(aud: Variant, want: String) -> bool:
	if aud is String:
		return String(aud) == want
	if aud is Array:
		for a in aud:
			if String(a) == want:
				return true
	return false


## Supabase user ids are UUIDs; they also go into URLs/queries, so nothing else is accepted.
static func is_uuid(s: String) -> bool:
	if s.length() != 36:
		return false
	for i in 36:
		var ch: String = s[i]
		if i in [8, 13, 18, 23]:
			if ch != "-":
				return false
		elif not ("0123456789abcdefABCDEF".contains(ch)):
			return false
	return true


static func _json_of(part: String) -> Variant:
	var raw: PackedByteArray = JwkKey.b64url_decode(part)
	if raw.is_empty():
		return null
	var j := JSON.new()
	if j.parse(raw.get_string_from_utf8()) != OK:
		return null
	return j.data


static func _fail(code: String) -> Dictionary:
	return {"ok": false, "error": code}
