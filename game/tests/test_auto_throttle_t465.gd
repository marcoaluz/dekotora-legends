extends TestCase
## T-465: acelerar automatico (Opcoes > Controles). Gratis offline (Campanha, fretes, corrida rapida); no online so com
## VIP (o direito `vip` que veio do SERVIDOR); interruptor `vip` desligado = o online nao oferece. O freio solta o
## acelerador. So muda o comando local (LocalInput): a simulacao e o protocolo continuam iguais.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=auto_throttle_t465

const IN_TREE := true
const TEST_CFG := "user://test_settings_t465.cfg"


func _flags(vip_on: bool) -> void:
	var f := ShopFlags.new()
	f.vip = vip_on
	ShopFlags.use_for_tests(f)
	ShopCatalog.use_for_tests(null)


func _end() -> void:
	ShopFlags.use_for_tests(null)
	ShopCatalog.use_for_tests(null)


## A profile whose wallet has the VIP entitlement in `state` (the server's copy).
func _profile(state: String = "") -> Dictionary:
	var p: Dictionary = {}
	if state != "":
		(Wallet.ensure(p)["ent"] as Dictionary)[VipDef.ENTITLEMENT] = {"state": state, "until": 0}
	return p


func _st() -> Node:
	return Engine.get_main_loop().root.get_node("Settings")


# ---------------------------------------------------------------- the rule

func test_throttle_shape() -> void:
	check_eq(AutoThrottle.throttle(0.0, 0.0, false), 0.0, "desligado: o pedal do jogador (solto)")
	check_eq(AutoThrottle.throttle(0.6, 0.0, false), 0.6, "desligado: o pedal do jogador (progressivo)")
	check_eq(AutoThrottle.throttle(0.7, 1.0, false), 0.7, "desligado: acelerar e frear juntos continua como antes")
	check_eq(AutoThrottle.throttle(0.0, 0.0, true), 1.0, "ligado: acelera sozinho no fundo")
	check_eq(AutoThrottle.throttle(0.5, 0.0, true), 1.0, "ligado: o pedal nao tira forca")
	check_eq(AutoThrottle.throttle(1.0, 1.0, true), 0.0, "ligado: o freio solta o acelerador")
	check_eq(AutoThrottle.throttle(0.0, AutoThrottle.BRAKE_LIFT, true), 0.0, "ligado: freio leve tambem solta")
	check_eq(AutoThrottle.throttle(0.0, AutoThrottle.BRAKE_LIFT * 0.5, true), 1.0, "ligado: ruido do gatilho nao solta")


func test_offline_is_free_for_everyone() -> void:
	for vip_on in [false, true]:
		_flags(vip_on)
		for st in ["", "active", "expired", "revoked"]:
			check_eq(AutoThrottle.access(false, _profile(st)), AutoThrottle.OK, "offline: liberado (vip=%s, %s)" % [vip_on, st])
			check(AutoThrottle.active(true, false, _profile(st)), "offline com a opcao ligada: acelera sozinho")
			check(not AutoThrottle.active(false, false, _profile(st)), "opcao desligada: nunca")
	_end()


func test_online_needs_vip() -> void:
	_flags(true)
	check_eq(AutoThrottle.access(true, _profile()), AutoThrottle.ONLINE_VIP, "online sem VIP: bloqueado (so VIP)")
	check_eq(AutoThrottle.access(true, _profile("active")), AutoThrottle.OK, "online com VIP: liberado")
	check_eq(AutoThrottle.access(true, _profile("expired")), AutoThrottle.ONLINE_VIP, "VIP acabou: bloqueado")
	check_eq(AutoThrottle.access(true, _profile("revoked")), AutoThrottle.ONLINE_VIP, "VIP estornado: bloqueado")
	check(AutoThrottle.active(true, true, _profile("active")), "online + VIP + opcao: acelera sozinho")
	check(not AutoThrottle.active(true, true, _profile()), "online sem VIP: nao acelera sozinho")
	var lapsed: Dictionary = _profile("active")
	(Wallet.ensure(lapsed)["ent"] as Dictionary)[VipDef.ENTITLEMENT] = {"state": "active", "until": TimeProvider.now() - 10}
	check_eq(AutoThrottle.access(true, lapsed), AutoThrottle.ONLINE_VIP, "periodo vencido: bloqueado")
	_end()


func test_online_with_vip_switch_off_is_not_offered() -> void:
	_flags(false)
	check_eq(AutoThrottle.access(true, _profile("active")), AutoThrottle.ONLINE_OFF, "interruptor desligado: o online nao oferece")
	check(not AutoThrottle.active(true, true, _profile("active")), "nem com a assinatura na carteira")
	_end()


func test_the_lock_reads_the_servers_copy() -> void:
	_flags(true)
	var client: Dictionary = _profile("active")              # a client that wrote the entitlement by itself
	var server: Dictionary = _profile()                      # the server says: no VIP
	Wallet.keep_server_copy(client, server)
	check_eq(AutoThrottle.access(true, client), AutoThrottle.ONLINE_VIP, "direito escrito pelo cliente nao vale")
	Wallet.keep_server_copy(client, _profile("active"))
	check_eq(AutoThrottle.access(true, client), AutoThrottle.OK, "direito vindo do servidor vale")
	_end()


func test_texts_follow_the_state() -> void:
	_flags(false)
	check_eq(AutoThrottle.options_hint_key(_profile("active")), "options.auto_throttle_hint", "desligado: so offline")
	check_eq(AutoThrottle.notice_key(true, true, _profile()), "hud.auto_throttle_offline_only", "online sem interruptor: aviso so offline")
	_flags(true)
	check_eq(AutoThrottle.options_hint_key(_profile()), "options.auto_throttle_hint_locked", "sem VIP: aviso so VIP no online")
	check_eq(AutoThrottle.options_hint_key(_profile("active")), "options.auto_throttle_hint_vip", "VIP: no online tambem")
	check_eq(AutoThrottle.notice_key(false, true, _profile()), "", "opcao desligada: nenhum aviso")
	check_eq(AutoThrottle.notice_key(true, false, _profile()), "hud.auto_throttle_on", "offline: aviso de ligado")
	check_eq(AutoThrottle.notice_key(true, true, _profile()), "hud.auto_throttle_vip", "online sem VIP: aviso so VIP")
	check_eq(AutoThrottle.notice_key(true, true, _profile("active")), "hud.auto_throttle_on", "online com VIP: ligado")
	for lang in ["pt-BR", "en"]:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang))
		for k in ["options.auto_throttle", "options.auto_throttle_hint", "options.auto_throttle_hint_vip",
				"options.auto_throttle_hint_locked", "options.auto_throttle_vip_key", "hud.auto_tag", "hud.auto_throttle_on",
				"hud.auto_throttle_vip", "hud.auto_throttle_offline_only", "hint.throttle_auto"]:
			check(d.has(k) and String(d[k]) != "", "%s tem %s" % [lang, k])
	_end()


# ---------------------------------------------------------------- the input

func test_local_input_holds_the_throttle() -> void:
	var input := LocalInput.new()
	check_eq(input.poll().throttle, 0.0, "desligado e sem dedo: nao acelera")
	input.auto_throttle = true
	var c: Commands = input.poll()
	check_eq(c.throttle, 1.0, "ligado: acelera sem tocar em nada")
	check_eq(c.brake, 0.0, "e nao freia")
	input.touch_brake = 1.0
	c = input.poll()
	check_eq(c.throttle, 0.0, "freio na tela: o acelerador solta")
	check_eq(c.brake, 1.0, "e o freio vale inteiro")
	input.touch_brake = 0.0
	input.touch_steer = 1.0
	c = input.poll()
	check_eq(c.throttle, 1.0, "soltou o freio: volta ao fundo")
	check_eq(c.steer, 1.0, "a direcao continua do jogador")
	input.auto_throttle = false
	input.touch_steer = 0.0
	check_eq(input.poll().throttle, 0.0, "desligou: volta ao manual")


func test_touch_pedal_shows_auto() -> void:
	var input := LocalInput.new()
	var tc := TouchControls.new()
	tc.target = input
	tc.force = InputDevice.Overlay.ALWAYS
	Engine.get_main_loop().root.add_child(tc)
	check(not tc.auto_on(), "sem a opcao: pedal normal")
	input.auto_throttle = true
	check(tc.auto_on(), "com a opcao: pedal com AUTO")
	var b: Dictionary = tc.buttons()
	tc._input(_touch_ev(0, b["brake"]["center"], true))
	var c: Commands = input.poll()
	check_eq(c.throttle, 0.0, "dedo no freio da tela solta o automatico")
	check_eq(c.brake, 1.0, "e freia")
	tc._input(_touch_ev(0, b["brake"]["center"], false))
	check_eq(input.poll().throttle, 1.0, "soltou o freio: acelera de novo")
	tc._input(_touch_ev(1, b["throttle"]["center"], true))
	check_eq(input.poll().throttle, 1.0, "dedo no acelerador nao muda nada")
	tc._input(_touch_ev(1, b["throttle"]["center"], false))
	tc.free()


func _touch_ev(idx: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	return e


func test_hint_row_says_auto() -> void:
	check_eq(ControlsHint.label("throttle"), Tr.t("hint.throttle"), "sem a opcao: ACELERA")
	check_eq(ControlsHint.label("throttle", true), Tr.t("hint.throttle_auto"), "com a opcao: AUTO")
	check_eq(ControlsHint.label("brake", true), Tr.t("hint.brake"), "o freio continua FREIA")


# ---------------------------------------------------------------- settings, options, VIP screen

func test_setting_saved_and_off_by_default() -> void:
	var st: Node = _st()
	var was: bool = bool(st.auto_throttle)
	st.auto_throttle = true
	st.save_settings(TEST_CFG)
	st.auto_throttle = false
	st.load_settings(TEST_CFG)
	check(bool(st.auto_throttle), "gravado e lido em [controls]")
	st.auto_throttle = was
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CFG))
	var fresh: Node = (load("res://scripts/autoload/settings.gd") as GDScript).new()
	check(not bool(fresh.auto_throttle), "desligado por padrao")
	fresh.free()


func _options(prof_state: String, vip_on: bool) -> Dictionary:
	_flags(vip_on)
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var keep: Variant = gs.profile.get(Wallet.KEY, null)
	var tmp: Dictionary = _profile(prof_state)
	if tmp.has(Wallet.KEY):
		gs.profile[Wallet.KEY] = tmp[Wallet.KEY]
	else:
		gs.profile.erase(Wallet.KEY)
	OptionsKit.save_path = TEST_CFG
	var holder := Control.new()
	holder.size = Vector2(960, 540)
	Engine.get_main_loop().root.add_child(holder)
	var op := OptionsPanel.new()
	holder.add_child(op)
	op._show("controls")
	var hint: Label = op.find_child("AutoThrottleHint", true, false) as Label
	var out: Dictionary = {"hint": hint.text if hint != null else "", "amber": hint != null and hint.get_theme_color("font_color") == KitPalette.LED_AMBER,
		"vip_key": op.find_child("AutoThrottleVip", true, false) != null}
	Engine.get_main_loop().root.remove_child(holder)
	holder.free()
	OptionsKit.save_path = ""
	if keep == null:
		gs.profile.erase(Wallet.KEY)
	else:
		gs.profile[Wallet.KEY] = keep
	_end()
	return out


func test_options_row_and_vip_warning() -> void:
	var off: Dictionary = _options("active", false)
	check_eq(off["hint"], Tr.t("options.auto_throttle_hint"), "interruptor desligado: texto so offline")
	check(not off["vip_key"] and not off["amber"], "sem aviso de VIP nem tecla")
	var locked: Dictionary = _options("", true)
	check_eq(locked["hint"], Tr.t("options.auto_throttle_hint_locked"), "sem VIP: avisa 'no online: so VIP'")
	check(locked["amber"], "aviso em ambar")
	check(locked["vip_key"], "tecla CONHECER O VIP")
	var vip: Dictionary = _options("active", true)
	check_eq(vip["hint"], Tr.t("options.auto_throttle_hint_vip"), "VIP: vale no online tambem")
	check(not vip["vip_key"] and not vip["amber"], "VIP: sem aviso")


func test_vip_screen_item_is_built() -> void:
	check(VipUi.PENDING.is_empty(), "nenhum beneficio 'em breve': o acelerar online foi construido")
	var d: VipDef = load("res://data/shop/vip.tres") as VipDef
	check(d.benefits.has(AutoThrottle.BENEFIT), "vip.tres lista o acelerar automatico online")
	check(AutoThrottle.BENEFIT in VipDef.BENEFITS, "id conhecido do VipDef")
