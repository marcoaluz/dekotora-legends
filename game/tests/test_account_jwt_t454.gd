extends TestCase
## T-454: local check of Supabase access tokens (JwtVerifier + JwkKey), without network.
## The keys in tests/fixtures/jwt_test_* are THROWAWAY test keys made with openssl for these tests only;
## they have nothing to do with the Supabase project (whose keys are never in the repository).

const FIX := "res://tests/fixtures/"
const ISS := "https://example-ref.supabase.co/auth/v1"
const USER := "7b0c3c55-1f8e-4c1e-9a55-3f6d2b9a0e11"
const NOW := 1_800_000_000.0


static func es_key(file: String = "jwt_test_es256_private.pem") -> CryptoKey:
	var k := CryptoKey.new()
	k.load_from_string(FileAccess.get_file_as_string(FIX + file), false)
	return k


static func claims(extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {"sub": USER, "aud": "authenticated", "role": "authenticated", "iss": ISS,
			"iat": NOW - 60.0, "exp": NOW + 3600.0, "is_anonymous": true}
	c.merge(extra, true)
	return c


## Signs like Supabase Auth: ES256 = ECDSA P-256 over SHA-256, signature as r||s (64 bytes).
static func token(c: Dictionary, key: CryptoKey = null, kid: String = "test-es256", alg: String = "ES256") -> String:
	var k: CryptoKey = key if key != null else es_key()
	var head: String = JwkKey.b64url_encode(JSON.stringify({"alg": alg, "kid": kid, "typ": "JWT"}).to_utf8_buffer())
	var body: String = JwkKey.b64url_encode(JSON.stringify(c).to_utf8_buffer())
	var der: PackedByteArray = Crypto.new().sign(HashingContext.HASH_SHA256, (head + "." + body).sha256_buffer(), k)
	var sig: PackedByteArray = JwkKey.ecdsa_der_to_raw(der) if alg == "ES256" else der
	return head + "." + body + "." + JwkKey.b64url_encode(sig)


static func jwks() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIX + "jwt_test_jwks.json"))


static func verifier() -> JwtVerifier:
	var v := JwtVerifier.new()
	v.issuer = ISS
	v.load_jwks(jwks())
	return v


func test_jwks_keys_load() -> void:
	var v := JwtVerifier.new()
	check_eq(v.load_jwks(jwks()), 2, "ES256 and RS256 test keys")
	check_eq(String(v.keys["test-es256"]["alg"]), "ES256", "alg of the EC key")
	check_eq(v.load_jwks({"keys": [{"kty": "oct", "kid": "x", "k": "abc"}]}), 0, "symmetric key in JWKS is ignored")
	check_eq(v.load_jwks("lixo"), 0, "garbage JWKS")


func test_valid_es256_token() -> void:
	var r: Dictionary = verifier().verify(token(claims()), NOW)
	check(bool(r["ok"]), "valid token accepted: %s" % str(r))
	if bool(r["ok"]):
		check_eq(String(r["claims"]["sub"]), USER, "user id from sub")
		check(bool(r["claims"]["is_anonymous"]), "anonymous flag kept")


func test_valid_rs256_token() -> void:
	var k := CryptoKey.new()
	k.load_from_string(FileAccess.get_file_as_string(FIX + "jwt_test_rs256_private.pem"), false)
	var r: Dictionary = verifier().verify(token(claims(), k, "test-rs256", "RS256"), NOW)
	check(bool(r["ok"]), "RS256 accepted: %s" % str(r))


func test_expired_token() -> void:
	var v := verifier()
	check_eq(v.verify(token(claims({"exp": NOW - 60.0})), NOW)["error"], "expired", "expired 1 min ago")
	check(bool(v.verify(token(claims({"exp": NOW - 5.0})), NOW)["ok"]), "5 s late is inside the clock leeway")
	var no_exp: Dictionary = claims()
	no_exp.erase("exp")
	check_eq(v.verify(token(no_exp), NOW)["error"], "expired", "token without exp is refused")
	check_eq(v.verify(token(claims({"iat": NOW + 600.0})), NOW)["error"], "not_yet_valid", "issued in the future")


func test_wrong_signature() -> void:
	var v := verifier()
	var other: CryptoKey = es_key("jwt_test_es256_other_private.pem")
	check_eq(v.verify(token(claims(), other), NOW)["error"], "bad_signature", "signed by another key, same kid")
	var good: String = token(claims())
	var parts: PackedStringArray = good.split(".")
	var forged: String = JwkKey.b64url_encode(JSON.stringify(claims({"sub": "00000000-0000-4000-8000-000000000000"})).to_utf8_buffer())
	check_eq(v.verify(parts[0] + "." + forged + "." + parts[2], NOW)["error"], "bad_signature", "payload swapped")


func test_wrong_audience_issuer_role() -> void:
	var v := verifier()
	check_eq(v.verify(token(claims({"aud": "anon"})), NOW)["error"], "bad_audience", "audience anon")
	check(bool(v.verify(token(claims({"aud": ["x", "authenticated"]})), NOW)["ok"]), "audience as a list")
	check_eq(v.verify(token(claims({"iss": "https://other.supabase.co/auth/v1"})), NOW)["error"], "bad_issuer", "other project")
	check_eq(v.verify(token(claims({"role": "service_role"})), NOW)["error"], "bad_role", "role must be authenticated")
	check_eq(v.verify(token(claims({"sub": "abc"})), NOW)["error"], "no_subject", "sub must be a UUID")


func test_alg_and_format_attacks() -> void:
	var v := verifier()
	var head_none: String = JwkKey.b64url_encode(JSON.stringify({"alg": "none", "kid": "test-es256"}).to_utf8_buffer())
	var body: String = JwkKey.b64url_encode(JSON.stringify(claims()).to_utf8_buffer())
	check_eq(v.verify(head_none + "." + body + ".AAAA", NOW)["error"], "alg_not_allowed", "alg none")
	check_eq(v.verify(token(claims(), null, "test-es256", "RS256"), NOW)["error"], "alg_not_allowed", "alg differs from the key")
	check_eq(v.verify(token(claims(), null, "kid-desconhecido"), NOW)["error"], "unknown_kid", "unknown key id")
	check_eq(v.verify("abc.def", NOW)["error"], "malformed", "2 parts")
	check_eq(v.verify("a.b.c", NOW)["error"], "malformed", "not base64 JSON")
	check_eq(v.verify("x".repeat(9000), NOW)["error"], "too_long", "huge token")


func test_der_round_trip() -> void:
	var raw := PackedByteArray()
	for i in 64:
		raw.append((i * 37 + 200) % 256)                  # top bits set: DER needs the 0x00 pad
	raw[32] = 0
	raw[33] = 0x05                                        # leading zero in s: DER trims it
	check_eq(JwkKey.ecdsa_der_to_raw(JwkKey.ecdsa_raw_to_der(raw)), raw, "r||s -> DER -> r||s")
	check(JwkKey.ecdsa_raw_to_der(PackedByteArray([1, 2])).is_empty(), "wrong size refused")
	check(JwkKey.b64url_decode("a+b/").is_empty(), "base64 (not url) refused")
