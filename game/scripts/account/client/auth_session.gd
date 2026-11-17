class_name AuthSession
extends RefCounted
## T-456: one Supabase Auth session of this device (what /auth/v1/signup and /auth/v1/token answer).
## access_token = JWT of ~1 h (goes to the account server in c_hello); refresh_token = renews it (single use: Supabase
## rotates it on every refresh, so the new one must be stored at once). Never printed (see describe()).

var access_token: String = ""
var refresh_token: String = ""
var expires_at: float = 0.0              # unix seconds
var user_id: String = ""
var anonymous: bool = true
var provider: String = ""                # "anonymous" | "google" | ...


## From a GoTrue token answer. null if it is not a usable session.
static func from_token_response(j: Variant, now_unix: float) -> AuthSession:
	if not (j is Dictionary):
		return null
	var d: Dictionary = j
	var s := AuthSession.new()
	s.access_token = String(d.get("access_token", ""))
	s.refresh_token = String(d.get("refresh_token", ""))
	var exp_at: float = float(d.get("expires_at", 0.0))
	s.expires_at = exp_at if exp_at > 0.0 else now_unix + float(d.get("expires_in", 3600.0))
	var u: Variant = d.get("user", {})
	if u is Dictionary:
		s._read_user(u as Dictionary)
	if s.user_id == "":                      # some answers carry the user only inside the token
		var peek: Dictionary = JwtVerifier.peek(s.access_token)
		var claims: Dictionary = peek.get("payload", {})
		s.user_id = String(claims.get("sub", ""))
		s.anonymous = bool(claims.get("is_anonymous", s.anonymous))
	if s.access_token == "" or s.refresh_token == "" or not JwtVerifier.is_uuid(s.user_id):
		return null
	return s


func _read_user(u: Dictionary) -> void:
	user_id = String(u.get("id", ""))
	anonymous = bool(u.get("is_anonymous", anonymous))
	var meta: Variant = u.get("app_metadata", {})
	if meta is Dictionary:
		provider = String((meta as Dictionary).get("provider", provider))
		var provs: Variant = (meta as Dictionary).get("providers", [])
		if provs is Array and "google" in (provs as Array):
			provider = "google"
	if anonymous:
		provider = "anonymous"


func expires_in(now_unix: float) -> float:
	return expires_at - now_unix


func to_dict() -> Dictionary:
	return {"access_token": access_token, "refresh_token": refresh_token, "expires_at": expires_at,
			"user_id": user_id, "anonymous": anonymous, "provider": provider}


static func from_dict(d: Variant) -> AuthSession:
	if not (d is Dictionary):
		return null
	var s := AuthSession.new()
	s.access_token = String(d.get("access_token", ""))
	s.refresh_token = String(d.get("refresh_token", ""))
	s.expires_at = float(d.get("expires_at", 0.0))
	s.user_id = String(d.get("user_id", ""))
	s.anonymous = bool(d.get("anonymous", true))
	s.provider = String(d.get("provider", ""))
	if s.refresh_token == "" or not JwtVerifier.is_uuid(s.user_id):
		return null
	return s


## Safe to print: no token, only the kind of account and a piece of the id.
func describe() -> String:
	return "%s %s..." % ["convidado" if anonymous else provider, user_id.substr(0, 8)]
