class_name ShopFlags
extends Resource
## T-489: switches of the shop (gems, boss kits, season pass, VIP, truck slots, real-money purchases). ALL OFF by default
## (res://data/shop/flags.tres). Marco's decision (2026-11-21): in the BETA the shop, VIP, Pass and gems only appear as
## "Em breve" (ShopEntry); the full system stays behind these switches for the real game.
##
## `compra_real` (real money through Google Play) is LOCKED OFF in this phase: is_on("compra_real") is always false,
## whatever the .tres, the tests or the command line say. Turning it on needs the Play Billing integration, the server
## receipt check and the lawyer (docs/LOJA_PROPOSTA.md section 8, docs/TERMOS_LEGAIS.md): PRECISA MARCO.
##
## Sources: command line after `--` (`--shop=all`, `--shop=off`, `--shop=loja_gemas,passe`; only in debug builds) >
## flags.tres. The test runner ignores the command line (EconomyFlags.testing) and can force a set (use_for_tests).

const PATH := "res://data/shop/flags.tres"
const NAMES: Array[String] = ["loja_gemas", "loja_kits_chefes", "passe", "vip", "vagas_caminhao", "compra_real"]
## Switches that can never be on in this phase (see the header).
const LOCKED_OFF: Array[String] = ["compra_real"]

@export var loja_gemas: bool = false          # gems: balance, gem packs, parts by gem (IENE_OU_GEMA / SO_GEMA)
@export var loja_kits_chefes: bool = false    # boss kits (KitDef), bought with gems after beating the boss
@export var passe: bool = false               # season pass (PassDef)
@export var vip: bool = false                 # VIP subscription (VipDef)
@export var vagas_caminhao: bool = false      # extra truck slots (waits for Marco: max 3)
@export var compra_real: bool = false         # real money (Google Play Billing): LOCKED OFF, see LOCKED_OFF

static var _active: ShopFlags = null


static func current() -> ShopFlags:
	if _active == null:
		_active = _build()
	return _active


static func is_on(flag: String) -> bool:
	if flag in LOCKED_OFF or not flag in NAMES or GameEdition.is_demo():   # T-538: a demo nunca vende
		return false
	return bool(current().get(flag))


## Tests: force a set of flags (null = back to the normal sources).
static func use_for_tests(f: ShopFlags) -> void:
	_active = f


static func reset_cache() -> void:
	_active = null


## Every switch on EXCEPT the locked ones (tests and `--shop=all`).
static func all_on() -> ShopFlags:
	var f := ShopFlags.new()
	for n in NAMES:
		f.set(n, not n in LOCKED_OFF)
	return f


static func _base() -> ShopFlags:
	var f: ShopFlags = load(PATH) as ShopFlags if ResourceLoader.exists(PATH) else null
	return f.duplicate() as ShopFlags if f != null else ShopFlags.new()


static func _build() -> ShopFlags:
	if GameEdition.is_demo():                 # T-538: every switch off (is_on checks again, in case the edition changes)
		return ShopFlags.new()
	var f: ShopFlags = _base()
	if EconomyFlags.testing or not OS.is_debug_build():
		return _lock(f)
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--shop="):
			continue
		var v: String = a.substr(7)
		if v == "all":
			f = all_on()
		elif v == "off":
			f = ShopFlags.new()
		else:
			f = ShopFlags.new()
			for n in v.split(",", false):
				if n.strip_edges() in NAMES:
					f.set(n.strip_edges(), true)
	return _lock(f)


static func _lock(f: ShopFlags) -> ShopFlags:
	for n in LOCKED_OFF:
		f.set(n, false)
	return f


## "loja_gemas, passe" (the switches that are on), for logs.
func summary() -> String:
	var on: PackedStringArray = []
	for n in NAMES:
		if bool(get(n)) and not n in LOCKED_OFF:
			on.append(n)
	return ", ".join(on) if not on.is_empty() else "-"
