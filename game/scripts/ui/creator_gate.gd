class_name CreatorGate
extends RefCounted
## T-314: who may open the RIVAL EDITOR ("Modo Criador", only the game's owner). It opens when:
##   - the game runs with `-- --creator` (command line), or
##   - in a DEBUG build, after the code Marco defined in Opcoes > Avancado > Modo Criador is typed (this session only);
## and only if the editor is in this build: the scene exists AND the build is the Godot editor binary (running from the
## project) or an export with the feature tag "creator". The release presets (Android, Windows) exclude
## scenes/creator/ and scripts/creator/ (export_presets.cfg) and keep data/rivals/. Docs: docs/EDITOR_RIVAIS.md.
## This file stays in every build (it only reads flags); no release code names a class of scripts/creator/.

const EDITOR_SCENE := "res://scenes/creator/rival_editor.tscn"
const GARAGE_SCENE := "res://scenes/creator/rival_garage.tscn"
const FLAG := "--creator"
const FEATURE := "creator"
const MIN_CODE: int = 4
const SALT := "chrome-dynasty-t314"

static var unlocked: bool = false              # code typed in this session (never saved)


static func flag_on(args: PackedStringArray = OS.get_cmdline_user_args()) -> bool:
	return FLAG in args


## The editor is part of this build?
static func shipped() -> bool:
	return (OS.has_feature("editor") or OS.has_feature(FEATURE)) and ResourceLoader.exists(EDITOR_SCENE)


## The "Modo Criador" item appears in Opcoes > Avancado (debug build with the editor in it).
static func menu_item_visible() -> bool:
	return DevAccess.allowed() and shipped()      # T-538


static func allowed(args: PackedStringArray = OS.get_cmdline_user_args()) -> bool:
	return DevAccess.allowed() and shipped() and (flag_on(args) or unlocked)


static func hash_code(code: String) -> String:
	return (SALT + ":" + code.strip_edges()).sha256_text()


## A code was already defined (settings.cfg keeps only the hash, never the code)?
static func has_code(stored_hash: String) -> bool:
	return stored_hash != ""


## The typed code matches the stored hash? Unlocks the session.
static func try_unlock(code: String, stored_hash: String) -> bool:
	unlocked = stored_hash != "" and code.strip_edges().length() >= MIN_CODE and hash_code(code) == stored_hash
	return unlocked
