class_name Pkce
extends RefCounted
## T-456: PKCE (RFC 7636) for the browser login with Supabase (provider Google): the game keeps a random `verifier`,
## sends only its SHA-256 (`challenge`) in the login address and later trades the returned `code` + the verifier for
## the session (POST /auth/v1/token?grant_type=pkce). Somebody who steals the code cannot use it without the verifier.

var verifier: String = ""
var challenge: String = ""


static func create(raw: PackedByteArray = PackedByteArray()) -> Pkce:
	var p := Pkce.new()
	var bytes: PackedByteArray = raw if raw.size() >= 32 else Crypto.new().generate_random_bytes(32)
	p.verifier = JwkKey.b64url_encode(bytes)                  # 43 chars of [A-Za-z0-9-_]
	p.challenge = challenge_of(p.verifier)
	return p


static func challenge_of(verifier_: String) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(verifier_.to_utf8_buffer())
	return JwkKey.b64url_encode(h.finish())


## Random path piece of the local return address (only the browser login that we started is accepted).
static func nonce() -> String:
	return Crypto.new().generate_random_bytes(12).hex_encode()


## Query string with every value percent-encoded.
static func query(params: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in params:
		parts.append("%s=%s" % [String(k).uri_encode(), String(params[k]).uri_encode()])
	return "&".join(parts)


## Address of the Supabase login page (the browser opens it; Supabase sends the player on to Google).
static func authorize_url(auth_url: String, provider: String, redirect_to: String, challenge_: String) -> String:
	return auth_url + "/authorize?" + query({"provider": provider, "redirect_to": redirect_to,
			"code_challenge": challenge_, "code_challenge_method": "s256"})


## Address that asks Supabase for the "link identity" page of a logged user (answer = JSON {url}).
static func link_url(auth_url: String, provider: String, redirect_to: String, challenge_: String) -> String:
	return auth_url + "/user/identities/authorize?" + query({"provider": provider, "redirect_to": redirect_to,
			"code_challenge": challenge_, "code_challenge_method": "s256", "skip_http_redirect": "true"})
