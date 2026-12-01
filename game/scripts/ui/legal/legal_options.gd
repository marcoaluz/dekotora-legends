class_name LegalOptions
extends RefCounted
## T-541: Opções > Conta > "Idade e termos": the band and where it came from, whether the terms / the guardian's
## authorization were accepted, the links to the legal pages, Painel do responsável (minors, with the PIN) or the
## authorization screen (minors without it), the one free correction of the date (first 24 h) and, only in Marco's
## build (DevAccess), "Refazer a tela de idade (teste)". Opções > Gráficos > Conforto has "Ver aviso de luzes".
## T-542: "Créditos e licenças" (CreditsView) next to the links.


static func build(p: OptionsPanel, box: VBoxContainer) -> void:
	var g: VBoxContainer = OptionsKit.group(box, Tr.t("options.grp.legal"))
	var st: LegalState = LegalGate.state()
	var b: String = LegalGate.band()
	var line: Label = OptionsKit.hint(g, status_text())
	line.name = "LegalState"
	var links := GridContainer.new()
	links.columns = 2
	links.add_theme_constant_override("h_separation", 6)
	links.add_theme_constant_override("v_separation", 6)
	g.add_child(links)
	for page in LegalLinks.PAGES:
		var k: Button = GarageKeys.key(Tr.t("legal.link." + page), "info", false, OptionsKit.ROW_H, 14, false)
		k.name = "Link_" + page
		k.custom_minimum_size.x = 250
		k.pressed.connect(LegalLinks.open.bind(page))
		links.add_child(k)
	var cr: Button = GarageKeys.key(Tr.t("credits.key"), "list", false, OptionsKit.ROW_H, 14, false)   # T-542
	cr.name = "Credits"
	cr.custom_minimum_size.x = 250
	cr.pressed.connect(func() -> void: CreditsView.open(p))
	links.add_child(cr)
	if AgeRules.is_minor(b):
		var auth: bool = AgeRules.authorized(st.consent)
		var gk: Button = _key(g, Tr.t("legal.opt.panel" if auth else "legal.opt.authorize"), "shield")
		gk.name = "GuardianPanel" if auth else "GuardianAuthorize"
		gk.pressed.connect(func() -> void: _open(p, "pin" if auth else "guardian"))
	if st.can_correct(LegalGate.now()):
		var fx: Button = _key(g, Tr.t("legal.opt.fix"), "rotate-ccw")
		fx.name = "FixAge"
		fx.pressed.connect(func() -> void: _open(p, "fix"))
	if DevAccess.allowed():                               # T-538 rule: only Marco's build
		var redo: Button = _key(g, Tr.t("legal.opt.redo"), "rotate-ccw")
		redo.name = "RedoAge"
		var msg: Label = OptionsKit.message(g)
		redo.pressed.connect(func() -> void:
			LegalGate.redo()
			msg.text = Tr.t("legal.opt.redo_done"))
		OptionsKit.hint(g, Tr.t("legal.opt.redo_hint"))


## "Ver aviso de luzes" (Opções > Gráficos > Conforto).
static func lights_key(p: OptionsPanel, g: VBoxContainer) -> void:
	var k: Button = _key(g, Tr.t("legal.opt.lights"), "zap")
	k.name = "LightWarning"
	k.pressed.connect(func() -> void: _open(p, "lights"))


## One line about the age and the terms of this device.
static func status_text() -> String:
	var st: LegalState = LegalGate.state()
	if not st.has_age():
		return Tr.t("legal.opt.no_age")
	var b: String = LegalGate.band()
	var out: String = Tr.t("legal.opt.age", [Tr.t("legal.band_name." + b), Tr.t("legal.source." + st.source)])
	if b == AgeRules.ADULT:
		out += " " + (Tr.t("legal.opt.terms_ok", [st.terms_version]) if st.terms_version != "" else Tr.t("legal.opt.terms_no"))
	elif AgeRules.is_minor(b):
		var c: Dictionary = st.consent
		out += " " + (Tr.t("legal.opt.authorized", [String(c.get("version", ""))]) if AgeRules.authorized(c)
				else Tr.t("legal.opt.not_authorized"))
	return out


static func _open(p: OptionsPanel, step: String) -> void:
	var f: LegalFlow = LegalFlow.open_over(p, step, true)
	f.finished.connect(func(_ok: bool) -> void:
		if is_instance_valid(p) and p.is_inside_tree():
			p._show.call_deferred(p.current))


static func _key(g: VBoxContainer, txt: String, icon_name: String) -> Button:
	var b: Button = GarageKeys.key(txt, icon_name, false, OptionsKit.ROW_H, 15, false)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size.x = 300
	g.add_child(b)
	return b
