extends Control
## T-328: contact sheets of the UI kit for the Marco to approve (needs a window, not --headless):
##   godot --path game --resolution 1920x1080 res://tools_dev/kit_sheet_t328.tscn -- --sheet=kit|marcas --out=ABS.png
## (laid out on a 1280x720 base so every piece fits; the game itself uses 960x540)
## kit    = every kit piece (materials, LEDs, switch, keys, receipt + stamp, frames, title band, ribbon, metal text,
##          counter, neon in 3 powers);
## marcas = the 16 crests (large and small), the logo with its reflection, the short mark CD and the result seals
##          (victory / defeat / time out) with the frames of their entrance.

var sheet: String = "kit"
var out: String = ""
var _frames: int = 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sheet="):
			sheet = a.substr(8)
		elif a.begins_with("--out="):
			out = a.substr(6)
	get_window().content_scale_size = Vector2i(1280, 720)     # more room than the game base (960x540): nothing cut
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = JpPattern.rect(JpPattern.Kind.SEIGAIHA, KitPalette.NIGHT, Color(0.2, 0.25, 0.4, 0.12), KitPalette.GOLD, 40.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var m: MarginContainer = UiKit.screen_margin(16, 12)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var title: Label = KitPalette.label("T-328 · " + ("KIT DE UI" if sheet == "kit" else "MARCAS, BRASÕES E SELOS") + "  (para o Marco aprovar)", KitPalette.display(), 18, KitPalette.GOLD)
	v.add_child(title)
	if sheet == "kit":
		_kit(v)
	else:
		_marks(v)


func _cell(parent: Control, caption: String, child: Control) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 3)
	c.add_child(KitPalette.label(caption, KitPalette.text(), 10, KitPalette.TEXT_DIM))
	c.add_child(child)
	parent.add_child(c)
	return c


func _row(parent: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	parent.add_child(h)
	return h


func _kit(v: VBoxContainer) -> void:
	var r1: HBoxContainer = _row(v)
	var plate: MetalPlate = MetalPlate.make(KitPalette.STEEL_DARK, 8)
	plate.custom_minimum_size = Vector2(250, 120)
	var pv := VBoxContainer.new()
	plate.add_child(pv)
	pv.add_child(EngravedTag.make("Desempenho", 12))
	var well: PanelContainer = MetalPlate.well()
	var wl := HBoxContainer.new()
	well.add_child(wl)
	var lab: Label = KitPalette.label("Tempo", KitPalette.text(), 13, KitPalette.TEXT_DIM)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wl.add_child(lab)
	wl.add_child(CountUpLabel.make(184.37, CountUpLabel.Fmt.CLOCK, 15))
	pv.add_child(well)
	_cell(r1, "MetalPlate (aço, 8 rebites) + EngravedTag + poço de LCD", plate)
	var tags := VBoxContainer.new()
	tags.add_child(EngravedTag.make("1º lugar", 14))
	tags.add_child(EngravedTag.make("Condição", 12, KitPalette.STEEL))
	tags.add_child(EngravedTag.make("Danos", 12, KitPalette.BRONZE))
	_cell(r1, "EngravedTag (latão, aço, bronze)", tags)
	var leds := HBoxContainer.new()
	for s in [StatusLed.State.OK, StatusLed.State.WARN, StatusLed.State.BAD, StatusLed.State.OFF]:
		leds.add_child(StatusLed.make(s, 7.0))
	_cell(r1, "StatusLed (ok, atenção, ruim, apagado)", leds)
	var bars := VBoxContainer.new()
	bars.custom_minimum_size = Vector2(260, 0)
	for p in [[Tr.t("result.sys_engine").capitalize(), 92], [Tr.t("result.sys_steering").capitalize(), 71], [Tr.t("result.sys_cargo").capitalize(), 38]]:
		bars.add_child(LedBar.make(String(p[0]), int(p[1])))
	_cell(r1, "LedBar segmentada", bars)
	var r2: HBoxContainer = _row(v)
	var sws := VBoxContainer.new()
	sws.add_child(MetalSwitch.make("Chuva", true))
	sws.add_child(MetalSwitch.make("Pausa dramática", false))
	_cell(r2, "MetalSwitch (liga/desliga)", sws)
	var keys := VBoxContainer.new()
	keys.add_child(Keycap.make("Garagem", "wheel"))
	var kd: Keycap = Keycap.make("Voltar")
	keys.add_child(kd)
	kd.add_theme_stylebox_override("normal", kd.get_theme_stylebox("pressed"))
	_cell(r2, "Keycap (normal com brasão / apertada)", keys)
	var neons := VBoxContainer.new()
	for k in [0.0, 0.5, 1.0]:
		var nb: NeonButton = NeonButton.make("Continuar", Vector2(220, 46))
		nb.set_power(k)
		neons.add_child(nb)
	_cell(r2, "NeonButton (apagado, acendendo, aceso)", neons)
	var paper: PaperSlip = PaperSlip.make()
	paper.custom_minimum_size = Vector2(250, 0)
	paper.add_title("Recibo de frete", "FINANCEIRO")
	paper.add_line("Frete", Tr.yen(48000))
	paper.add_line("Perda de carga", "-" + Tr.yen(2880), KitPalette.STAMP)
	paper.add_line("Bônus de posição", "+" + Tr.yen(24000))
	paper.add_line("Bônus de Fama (+118)", "+" + Tr.yen(5900))
	paper.add_rule()
	paper.add_total("Pagamento recebido", Tr.yen(75020))
	var hk: Hanko = Hanko.make(PackedStringArray(["PAGO"]), 70.0)
	_cell(r2, "PaperSlip (recibo) + Hanko", ResultKitCards._overlay(paper, hk, Vector2(0.92, 0.05)))
	var hks := VBoxContainer.new()
	hks.add_child(Hanko.make(PackedStringArray(["NÃO", "PAGO"]), 70.0))
	var hr: Hanko = Hanko.make(PackedStringArray(["ENTREGUE"]), 96.0, Hanko.Shape.RECT)
	hr.turn_deg = 6.0
	hks.add_child(hr)
	hks.add_child(Hanko.make(PackedStringArray(["CD"]), 50.0))
	_cell(r2, "Hanko (redondo, retangular, iniciais)", hks)
	var r3: HBoxContainer = _row(v)
	var grades := HBoxContainer.new()
	for g in 4:
		var gp := ResultGradePlate.new()
		gp.setup(g)
		grades.add_child(gp)
	_cell(r3, "GoldFrame nas notas S / A / B / C", grades)
	var band: TitleBand = TitleBand.make(KitPalette.NAVY_LIGHT)
	band.row.add_child(KamonIcon.make("laurel", 34, KitPalette.GOLD))
	band.row.add_child(GoldText.make("VITÓRIA", 40))
	_cell(r3, "TitleBand + KamonIcon + GoldText (ouro)", band)
	var band2: TitleBand = TitleBand.make(KitPalette.WINE, KitPalette.STEEL)
	band2.row.add_child(KamonIcon.make("cracked", 34, KitPalette.CHROME))
	band2.row.add_child(GoldText.make("DERROTA", 40, GoldText.Metal.RED))
	_cell(r3, "TitleBand vinho + GoldText (laca vermelha)", band2)
	var metals := VBoxContainer.new()
	metals.add_child(GoldText.make("CROMO", 26, GoldText.Metal.CHROME))
	metals.add_child(GoldText.make("AÇO", 26, GoldText.Metal.STEEL))
	_cell(r3, "GoldText cromo / aço", metals)
	var rib := VBoxContainer.new()
	rib.add_child(RibbonBanner.make("1º lugar", 16))
	rib.add_child(RibbonBanner.make("Prêmio", 14, KitPalette.NAVY_LIGHT))
	_cell(r3, "RibbonBanner", rib)


func _marks(v: VBoxContainer) -> void:
	var r1: HBoxContainer = _row(v)
	var big := GridContainer.new()
	big.columns = 8
	big.add_theme_constant_override("h_separation", 10)
	big.add_theme_constant_override("v_separation", 2)
	for n in KamonIcon.NAMES:
		var c := VBoxContainer.new()
		c.add_theme_constant_override("separation", 0)
		c.add_child(KamonIcon.make(String(n), 88, KitPalette.GOLD))
		var l: Label = KitPalette.label(String(n), KitPalette.mono(), 10, KitPalette.TEXT_DIM)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		big.add_child(c)
	_cell(r1, "Brasões grandes (_l), 88 px, ouro: roda, moeda, estrela, relógio, carga, chaves, velocímetro, raio, onda, louro, anel rachado, estrada, engrenagem, livro, anel da marca, recibo", big)
	var r2: HBoxContainer = _row(v)
	var small := GridContainer.new()
	small.columns = 16
	small.add_theme_constant_override("h_separation", 8)
	for px in [24, 18]:
		for n in KamonIcon.NAMES:
			small.add_child(KamonIcon.make(String(n), px, KitPalette.GOLD if px == 24 else KitPalette.CHROME))
	_cell(r2, "Brasões pequenos (_s) em 24 px (ouro) e 18 px (cromo)", small)
	var marks := HBoxContainer.new()
	marks.add_theme_constant_override("separation", 12)
	for px in [96.0, 64.0, 40.0]:
		marks.add_child(BrandMark.make(px))
	_cell(r2, "Marca curta CD (anel gira devagar)", marks)
	var r3: HBoxContainer = _row(v)
	var logo := ChromeLogo.new(0.9, true)
	logo.reflect = true
	_cell(r3, "Logo com reflexo (selo neon mantido)", logo)
	var seals := HBoxContainer.new()
	seals.add_theme_constant_override("separation", 16)
	seals.add_child(ResultSeal.make(true, Tr.t("result.position", [1])))
	seals.add_child(ResultSeal.make(false, Tr.t("result.position", [2])))
	seals.add_child(ResultSeal.make(false, Tr.t("result.headline_timeout")))
	_cell(r3, "Selos de vitória / derrota / tempo esgotado", seals)
	var gap := Control.new()                      # the first frame of the seal is 1.8 x bigger: room above it
	gap.custom_minimum_size = Vector2(0, 26)
	v.add_child(gap)
	var r4: HBoxContainer = _row(v)
	var anim := HBoxContainer.new()
	anim.add_theme_constant_override("separation", 6)
	for k in [0.25, 0.5, 0.75, 1.0]:
		var s: ResultSeal = ResultSeal.make(true, Tr.t("result.position", [1]))
		s.set_k(k)
		anim.add_child(s)
	_cell(r4, "Entrada do selo (k = 0,25 · 0,5 · 0,75 · 1): a medalha cai girando e a fita abre", anim)
	var neons := HBoxContainer.new()
	neons.add_theme_constant_override("separation", 8)
	var hl := ResultHighlight.new()
	hl.setup([{"kind": "record_time", "old": 191.12, "new": 184.37}])
	neons.add_child(hl)
	var hl2 := ResultHighlight.new()
	hl2.setup([{"kind": "first_win", "new": 184.37}])
	neons.add_child(hl2)
	_cell(r4, "Letreiro neon do recorde (brasão relógio / louro)", neons)


func _process(_dt: float) -> void:
	_frames += 1
	if _frames == 20 and out != "":
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png(out)
		print("KIT_SHEET_T328 ", out, " ", img.get_size())
		get_tree().quit()
