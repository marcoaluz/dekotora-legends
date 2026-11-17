class_name JwkKey
extends RefCounted
## T-454: turns a public JWK (from Supabase's /auth/v1/.well-known/jwks.json) into a Godot CryptoKey, and the small
## DER helpers that need. Supported: EC P-256 (ES256, what the project uses) and RSA (RS256). Pure code, no network.

## SubjectPublicKeyInfo prefix of an uncompressed P-256 key (id-ecPublicKey + prime256v1, BIT STRING, 0x04).
const EC_P256_SPKI_PREFIX: PackedByteArray = [
	0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01,
	0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00, 0x04]
## AlgorithmIdentifier of rsaEncryption (OID 1.2.840.113549.1.1.1 + NULL).
const RSA_ALG_ID: PackedByteArray = [
	0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00]


## Returns {"alg": "ES256"|"RS256", "key": CryptoKey} or {} when the JWK is not usable for signature checks.
static func from_jwk(jwk: Dictionary) -> Dictionary:
	var kty: String = String(jwk.get("kty", ""))
	var use: String = String(jwk.get("use", "sig"))
	if use != "sig":
		return {}
	var der := PackedByteArray()
	var alg: String = String(jwk.get("alg", ""))
	if kty == "EC" and String(jwk.get("crv", "")) == "P-256":
		var x: PackedByteArray = b64url_decode(String(jwk.get("x", "")))
		var y: PackedByteArray = b64url_decode(String(jwk.get("y", "")))
		if x.size() != 32 or y.size() != 32:
			return {}
		der = EC_P256_SPKI_PREFIX.duplicate()
		der.append_array(x)
		der.append_array(y)
		alg = "ES256" if alg == "" else alg
	elif kty == "RSA":
		var n: PackedByteArray = b64url_decode(String(jwk.get("n", "")))
		var e: PackedByteArray = b64url_decode(String(jwk.get("e", "")))
		if n.size() < 256 or e.is_empty():                     # 2048 bits minimum
			return {}
		var rsa_pub: PackedByteArray = der_seq(der_int(n) + der_int(e))
		var bits := PackedByteArray([0x00])
		bits.append_array(rsa_pub)
		der = der_seq(RSA_ALG_ID + der_tlv(0x03, bits))
		alg = "RS256" if alg == "" else alg
	else:
		return {}
	if not (alg in ["ES256", "RS256"]) or (alg == "ES256") != (kty == "EC"):
		return {}
	var key := CryptoKey.new()
	if key.load_from_string(pem_public(der), true) != OK:
		return {}
	return {"alg": alg, "key": key}


static func pem_public(der: PackedByteArray) -> String:
	var b64: String = Marshalls.raw_to_base64(der)
	var out: String = "-----BEGIN PUBLIC KEY-----\n"
	for i in range(0, b64.length(), 64):
		out += b64.substr(i, 64) + "\n"
	return out + "-----END PUBLIC KEY-----\n"


## Base64url without padding (JWT/JWK). Returns an empty array on any invalid character.
static func b64url_decode(s: String) -> PackedByteArray:
	if s == "" or not _is_b64url(s):
		return PackedByteArray()
	var b: String = s.replace("-", "+").replace("_", "/")
	match b.length() % 4:
		1:
			return PackedByteArray()
		2:
			b += "=="
		3:
			b += "="
	return Marshalls.base64_to_raw(b)


static func b64url_encode(raw: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(raw).replace("+", "-").replace("/", "_").replace("=", "")


static func _is_b64url(s: String) -> bool:
	for i in s.length():
		var c: int = s.unicode_at(i)
		var ok: bool = (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 45 or c == 95
		if not ok:
			return false
	return true


# ---------------------------------------------------------------- DER

static func der_len(n: int) -> PackedByteArray:
	if n < 0x80:
		return PackedByteArray([n])
	if n < 0x100:
		return PackedByteArray([0x81, n])
	return PackedByteArray([0x82, (n >> 8) & 0xff, n & 0xff])


static func der_tlv(tag: int, body: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray([tag])
	out.append_array(der_len(body.size()))
	out.append_array(body)
	return out


static func der_seq(body: PackedByteArray) -> PackedByteArray:
	return der_tlv(0x30, body)


## Unsigned big-endian bytes -> DER INTEGER (leading zeros trimmed, 0x00 added when the top bit is set).
static func der_int(unsigned_be: PackedByteArray) -> PackedByteArray:
	var start: int = 0
	while start < unsigned_be.size() - 1 and unsigned_be[start] == 0:
		start += 1
	var body: PackedByteArray = unsigned_be.slice(start)
	if body.is_empty():
		body = PackedByteArray([0])
	if body[0] & 0x80:
		var padded := PackedByteArray([0])
		padded.append_array(body)
		body = padded
	return der_tlv(0x02, body)


## JWT ES256 signature (r||s, 32+32 bytes) -> DER ECDSA-Sig-Value, the format mbedTLS (Crypto.verify) expects.
static func ecdsa_raw_to_der(raw: PackedByteArray) -> PackedByteArray:
	if raw.size() != 64:
		return PackedByteArray()
	return der_seq(der_int(raw.slice(0, 32)) + der_int(raw.slice(32, 64)))


## DER ECDSA-Sig-Value (what Crypto.sign returns) -> r||s (32+32). Used by tests to build ES256 tokens.
static func ecdsa_der_to_raw(der: PackedByteArray) -> PackedByteArray:
	if der.size() < 8 or der[0] != 0x30:
		return PackedByteArray()
	var i: int = 2 if der[1] < 0x80 else 3
	var out := PackedByteArray()
	for _k in 2:
		if i + 2 > der.size() or der[i] != 0x02:
			return PackedByteArray()
		var n: int = der[i + 1]
		var v: PackedByteArray = der.slice(i + 2, i + 2 + n)
		while v.size() > 32 and v[0] == 0:
			v = v.slice(1)
		if v.size() > 32:
			return PackedByteArray()
		var pad := PackedByteArray()
		pad.resize(32 - v.size())
		pad.fill(0)
		out.append_array(pad + v)
		i += 2 + n
	return out
