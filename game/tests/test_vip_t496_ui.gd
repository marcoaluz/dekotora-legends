extends TestCase
## T-496: the VIP screens. Switch off = no new key anywhere (garage FOTO, Profile VIP, repair voucher); switch on = the
## VIP screen over the garage / Profile (9 benefits, price R$ 14,99, badge switch, test keys of the fake store in debug
## builds), the garage FOTO key (photo mode with VIP; the VIP screen without), the share card layout and files, the
## voucher key of the REPARO sheet and the VIP badge in the Profile.
## Run: godot --headless --path game -s res://tests/run_tests.gd -- --only=vip_t496

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _flags(vip_on: bool, eco: Array = []) -> void:
	var f := ShopFlags.new()
	f.vip = vip_on
	ShopFlags.use_for_tests(f)
	var e := EconomyFlags.new()
	for n in eco:
		e.set(String(n), true)
	EconomyFlags.use_for_tests(e)
	TimeProvider.fake_now = 1_800_000_000
	TimeProvider.fake_ticks = 0
	ClockGuard.reset_session()
	Dialogos.fechar_todos()
	_gs().new_profile()


func _done() -> void:
	Dialogos.fechar_todos()
	for m in ["vip_test_store", "vip_test_token"]:
		if _gs().has_meta(m):
			_gs().remove_meta(m)
	_gs().new_profile()
	ShopFlags.use_for_tests(null)
	EconomyFlags.reset_cache()
	TimeProvider.reset_fakes()
	ClockGuard.reset_session()


func _garage() -> Node:
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	_sort(scene)
	return scene


func _texts(n: Node) -> String:
	var out: PackedStringArray = []
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for b in n.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return " | ".join(out)


func _vip_screen(n: Node) -> VipScreen:
	for c in n.get_children():
		if c is VipScreen:
			return c
	return null


func test_switch_off_adds_no_key() -> void:
	_flags(false, ["reparo_tempo"])
	var g: Node = _garage()
	check(not g._ui.has("photo"), "garagem sem a tecla FOTO")
	check(g.find_child("Photo", true, false) == null, "nenhum no Photo")
	var holder := Control.new()
	Engine.get_main_loop().root.add_child(holder)
	check(ShopEntry.open("vip", holder) != null, "porta do VIP = Em breve (como antes)")
	check(_vip_screen(holder) == null, "sem tela do VIP")
	var box := VBoxContainer.new()
	holder.add_child(box)
	VipRepairUi.add(box, g, [{"id": "fb_basic", "left_s": 60, "ready_at": 0, "bay": 0}])
	check_eq(box.get_child_count(), 0, "oficina sem nada do VIP")
	var ps := ProfileScreen.new()
	ps.setup(_gs(), null, null)
	check(not ps.ui.has("vip_key"), "perfil sem a tecla VIP")
	check(not (ps.ui["vip_box"] as Control).visible, "perfil sem selo")
	ps.free()
	holder.free()
	g.free()
	_done()


func test_vip_screen_with_and_without_vip() -> void:
	_flags(true)
	var holder := Control.new()
	Engine.get_main_loop().root.add_child(holder)
	check(ShopEntry.open("vip", holder, "photo_mode") == null, "com o interruptor abre a tela (sem dialogo)")
	var s: VipScreen = _vip_screen(holder)
	check(s != null, "tela do VIP sobre a tela atual")
	if s == null:
		holder.free()
		_done()
		return
	var list: VBoxContainer = s.ui["list"]
	check_eq(list.get_child_count(), VipState.def().benefits.size(), "uma linha por beneficio (9)")
	var txt: String = _texts(s)
	check(txt.contains(Tr.t("vip.status.none")), "nao assinante")
	check(txt.contains("R$ 14,99"), "preco R$ 14,99")
	check(txt.contains(Tr.t("vip.benefit.photo_mode").to_upper()), "linha do modo foto")
	check_eq(String((s.ui["main"] as Node).get_meta("action")), "subscribe", "neon = ASSINAR")
	check(not s.ui.has("badge"), "sem VIP: sem a chave do selo")
	if VipUi.debug_keys_allowed():
		check(s.ui.has("test_on"), "build de depuracao offline: tecla do VIP de teste")
		(s.ui["test_on"] as Button).pressed.emit()
		check(VipState.active(_gs().profile), "VIP de teste ligado pela loja falsa")
		check(_texts(s).contains(Tr.t("vip.status.active_until", ["13/02"]).get_slice(" ", 0)), "estado ATIVA")
		check(s.ui.has("badge"), "chave do selo aparece")
		check_eq(String((s.ui["main"] as Node).get_meta("action")), "claim", "neon = RECEBER VISUAL")
		(s.ui["main"] as Button).pressed.emit()
		var pid: String = VipState.monthly_item(TimeProvider.now())
		check(_gs().owns(pid), "visual do mes recebido (teste local)")
		check_eq(String((s.ui["main"] as Node).get_meta("action")), "manage", "depois: COMO CANCELAR")
		(s.ui["badge"] as MetalSwitch).toggled.emit(false)
		check(VipState.badge_hidden(_gs().profile), "selo escondido")
		(s.ui["test_off"] as Button).pressed.emit()
		check(not VipState.active(_gs().profile), "teste encerrado")
		check(_gs().owns(pid), "o visual recebido fica")
	(s.ui["back"] as Button).pressed.emit()
	check(s.is_queued_for_deletion(), "VOLTAR fecha")
	holder.free()
	_done()


func test_garage_photo_key() -> void:
	_flags(true)
	var g: Node = _garage()
	check(g._ui.has("photo"), "tecla FOTO com o interruptor")
	(g._ui["photo"] as Button).pressed.emit()
	var s: VipScreen = _vip_screen(g)
	check(s != null, "sem VIP: abre a tela do VIP")
	if s != null:
		check_eq(s.focus_benefit, "photo_mode", "apontando o modo foto")
		s.free()
	VipUi.debug_subscribe(_gs())
	(g._ui["photo"] as Button).pressed.emit()
	var pm: PhotoMode = null
	for c in g.get_children():
		if c is PhotoMode:
			pm = c
	check(pm != null, "com VIP: modo foto")
	if pm != null:
		var hidden: int = 0
		for c in g.get_children():
			if c is CanvasLayer and c != pm and not (c as CanvasLayer).visible:
				hidden += 1
		check(hidden >= 1, "a interface da garagem some")
		check((pm.ui["shoot"] as Control).visible, "TIRAR FOTO a vista")
		(pm.ui["back"] as Button).pressed.emit()
		pm.free()
		var shown: bool = true
		for c in g.get_children():
			if c is CanvasLayer and not (c as CanvasLayer).visible and not c is DialogoDekotora:
				shown = false
		check(shown, "saindo, a interface volta")
	g.free()
	_done()


func test_card_layout_and_files() -> void:
	check_eq(PhotoCapture.photo_size(Vector2(960, 540)), Vector2i(3840, 2160), "16:9 = 3840x2160")
	check_eq(PhotoCapture.photo_size(Vector2(2400, 1080)), Vector2i(3840, 1728), "20:9 = 3840x1728")
	var img := Image.create(64, 36, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.3, 0.5))
	var root: Control = PhotoCard.layout(ImageTexture.create_from_image(img),
		{"name": "Tigre de Osaka", "truck": "Cabine · Baú", "destaque": 123, "fame": 456, "vip": true})
	check_eq(root.size, Vector2(PhotoCard.SIZE), "cartao 1920x1080")
	check((root.find_child("Name", true, false) as GoldText).text == "Tigre de Osaka", "nome no cartao")
	check((root.find_child("Num_destaque", true, false) as Label).text == "123", "Destaque no cartao")
	check(root.find_child("Vip", true, false) != null, "selo VIP no cartao")
	root.free()
	var r: Dictionary = PhotoCapture.save(img, img, 1_800_000_000)
	check(FileAccess.file_exists(String(r["photo"])), "foto salva em user://photos")
	check(String(r["card"]).ends_with("_cartao.png") and FileAccess.file_exists(String(r["card"])), "cartao salvo")
	for k in ["photo", "card"]:
		DirAccess.remove_absolute(String(r[k]))


func test_repair_voucher_key_and_badge() -> void:
	_flags(true, ["reparo_tempo"])
	var gs: Node = _gs()
	VipUi.debug_subscribe(gs)
	for id in ["fb_basic", "rb_basic"]:
		(gs.profile["owned"][id] as Dictionary)["dur"] = gs.part(id).durability * 0.5
		gs.repair_part_free(id)
	var jobs: Array = EcoGame.shop_jobs(gs)
	check_eq(int(jobs[0]["bay"]) + int(jobs[1]["bay"]), 1, "as 2 pecas com mecanicos diferentes")
	var g: Node = _garage()
	var box := VBoxContainer.new()
	g.add_child(box)
	VipRepairUi.add(box, g, jobs)
	var key: Button = box.find_child("VipVoucher", true, false) as Button
	check(key != null and not key.disabled, "tecla do vale ligada")
	if key != null and VipUi.debug_keys_allowed():
		var target: String = VipRepairUi.voucher_target(gs, jobs)
		key.pressed.emit()
		check(not EcoGame.in_shop(gs, target), "vale usado: a peca voltou")
	var ps := ProfileScreen.new()
	ps.setup(gs, null, null)
	check(ps.ui.has("vip_key"), "perfil com a tecla VIP")
	check((ps.ui["vip_box"] as Control).visible, "selo VIP no perfil")
	ps.free()
	g.free()
	_done()
