class_name SessionStore
extends RefCounted
## T-456: keeps the Supabase session of this device between runs, ENCRYPTED (FileAccess.open_encrypted_with_pass).
## The password mixes OS.get_unique_id() with a random salt of this install (user://account/device.salt), so a copy of
## the file does not open on another device. It is not a vault against root/admin access of the same device (nothing
## in an app is); it keeps the tokens out of plain text, backups read by people, and other machines.
## Only the session (tokens, id, kind of account). Never a key: the publishable key comes from AuthClientConfig.

const DIR := "user://account/"
const FILE := "session.dat"
const SALT := "device.salt"
const CHECK := "session.chk"
const PEPPER := "chrome-dynasty/t456/session"

var dir: String = DIR


func _init(dir_: String = DIR) -> void:
	dir = dir_ if dir_.ends_with("/") else dir_ + "/"


func save(s: AuthSession) -> bool:
	if s == null:
		clear()
		return true
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = dir + FILE + ".tmp"
	var f: FileAccess = FileAccess.open_encrypted_with_pass(tmp, FileAccess.WRITE, _password())
	if f == null:
		push_warning("conta: nao consegui gravar a sessao (%d)" % FileAccess.get_open_error())
		return false
	f.store_string(JSON.stringify(s.to_dict()))
	f.close()
	var chk: FileAccess = FileAccess.open(dir + CHECK, FileAccess.WRITE)
	if chk != null:
		chk.store_string(_check_value())
		chk.close()
	return DirAccess.rename_absolute(tmp, dir + FILE) == OK      # atomic: never half a session on disk


func load_session() -> AuthSession:
	if not FileAccess.file_exists(dir + FILE):
		return null
	if FileAccess.get_file_as_string(dir + CHECK).strip_edges() != _check_value():
		return null                          # other device / other install: skip it quietly (no engine error)
	var f: FileAccess = FileAccess.open_encrypted_with_pass(dir + FILE, FileAccess.READ, _password())
	if f == null:
		return null                          # other device / other install / damaged: as if there were none
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return AuthSession.from_dict(parsed)


func clear() -> void:
	for f in [FILE, CHECK]:
		if FileAccess.file_exists(dir + f):
			DirAccess.remove_absolute(dir + f)


func has_file() -> bool:
	return FileAccess.file_exists(dir + FILE)


## Hash of the password (not the password): tells at once whether this device can open the file.
func _check_value() -> String:
	return (_password() + "|check").sha256_text()


func _password() -> String:
	return (PEPPER + "|" + OS.get_unique_id() + "|" + _salt()).sha256_text()


func _salt() -> String:
	var path: String = dir + SALT
	if FileAccess.file_exists(path):
		var s: String = FileAccess.get_file_as_string(path).strip_edges()
		if s.length() >= 32:
			return s
	DirAccess.make_dir_recursive_absolute(dir)
	var salt: String = Crypto.new().generate_random_bytes(24).hex_encode()
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(salt)
		f.close()
	return salt
