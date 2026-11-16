class_name GarageShop
extends RefCounted
## Loja de pecas da garagem: cartoes (GarageCards) dos encaixes, PINTURA e ADESIVOS (T-340: LUZES saiu, o modo das luzes
## e de cada peca: GarageDecoStyle.mode_row), e as acoes de comprar,
## instalar, vender e remover. Toda acao passa pelo GameState (que salva o perfil e avisa `profile_changed`; a tela se
## redesenha). T-271: o cartao so mostra miniatura, nome, raridade e preco/estado; os numeros e os botoes ficam na ficha
## unica do painel direito (GarageSheet). Precos, regras e formulas sao os mesmos de antes.

var gs: Node
var preview: Callable          # func(changes: Dictionary) -> Dictionary (com cache na tela)
var flash: Callable            # func(text: String) -> void
var live_decals: Callable      # func(decals: Array) -> void: mostra os adesivos no caminhao sem reconstruir a tela (sliders)
var focus_view: Callable       # func(view: String) -> void: enquadra o caminhao no lugar do adesivo
var on_preview_paint: Callable  # func(hex: String) -> void: cor travada por Fama (so ver)
var previewing: String = ""     # peca ou cor (hex) em previa agora
## Cartoes da lista atual (id -> PanelContainer), para marcar a selecao sem redesenhar.
var cards: Dictionary = {}
## T-352: encaixe da lista aberta ("" = nenhum). Na Segunda parte do teto os deques do 2o nivel sao cartoes normais.
var slot_open: String = ""
var _decals: GarageDecals


func _init(gs_: Node, preview_: Callable, flash_: Callable) -> void:
	gs = gs_
	preview = preview_
	flash = flash_


static func wl(text: String, size: int = 18, color: Color = UiTheme.TEXT, width: float = 120.0) -> Label:
	var l: Label = UiTheme.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


## Grupo da lista (adesivo de um lugar, peca do 2o nivel): vidro escuro do kit; `highlight` forte = anel dourado.
static func card(highlight: Color = Color(1, 1, 1, 0.1)) -> Array:
	var c := PanelContainer.new()
	var st: GarageKitStyle = GarageKit.glass_box(KitPalette.NAVY)
	if highlight.a > 0.5:
		st.ring = KitPalette.GOLD
	c.add_theme_stylebox_override("panel", st.pad(9, 7, 9, 7))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	c.add_child(v)
	return [c, v]


## Diferenca entre duas montagens (GameState.preview): {"mass": kg, "zero100": s, "rating": destaque}.
static func delta(after: Dictionary, before: Dictionary) -> Dictionary:
	return {"mass": roundi(float(after["mass"]) - float(before["mass"])),
		"zero100": float(after["zero100"]) - float(before["zero100"]), "rating": int(after["rating"]) - int(before["rating"])}


func delta_text(after: Dictionary, before: Dictionary) -> String:
	var d: Dictionary = delta(after, before)
	return "%+d kg   %s %+.1f s   %s %+d" % [int(d["mass"]), Tr.t("garage.effect"), float(d["zero100"]), Tr.t("garage.destaque"), int(d["rating"])]


## Tecla de painel pequena (T-333). Texto que nao cabe encolhe (nunca alarga a ficha).
static func small_button(text: String, w: float = 0.0) -> Button:
	var b: Button = GarageKeys.key(text, "", false, 32, 13, false)
	b.custom_minimum_size.x = w
	GarageKeys.fit(b, 13, 10)
	return b


# ---------------------------------------------------------------- pecas (cartoes)

## Estado da peca para o cartao e a ficha (GarageCards.State).
func part_state(d: PartDef) -> int:
	var id: String = String(d.id)
	if GarageDeckStack.is_top_item(slot_open, d):     # T-352: deque do 2o nivel, instalado = posto em cima do deque
		if GarageDeckStack.on_top(gs, id):
			return GarageCards.State.INSTALLED
	elif gs.installed_id(String(d.slot)) == id:
		return GarageCards.State.INSTALLED
	if not gs.part_fits_truck(d):
		return GarageCards.State.UNFIT
	if gs.owns(id):
		return GarageCards.State.OWNED
	if boss_locked(d):                              # T-337: premio do chefe, travado ate vence-lo
		return GarageCards.State.LOCKED
	if gs.fame() < d.fame_required:
		return GarageCards.State.LOCKED
	if gs.money() < EcoGame.part_price(d):         # T-434: curva de preco
		return GarageCards.State.NO_MONEY
	return GarageCards.State.BUY


## T-313/T-337: peca exclusiva do chefe que o jogador ainda nao ganhou (o modo de teste do Marco libera).
func boss_locked(d: PartDef) -> bool:
	return d.reward_of != "" and not gs.owns(String(d.id)) and not Settings.dev_unlock


func part_info(d: PartDef, sel: String) -> Dictionary:
	var info: Dictionary = {"id": String(d.id), "name": Tr.t("part." + String(d.id)), "kind": "parts", "thumb": String(d.id),
		"fallback": GarageCategories.sub_of_slot(String(d.slot)), "rarity": String(d.rarity), "state": part_state(d),
		"price": EcoGame.part_price(d), "fame": d.fame_required, "selected": String(d.id) == sel}
	if boss_locked(d):                              # cadeado + "Venca <chefe>" no lugar do preco
		info["status"] = BossRewards.lock_text(d, true)   # T-397: pintura de chefe = "Vença X pela 2ª vez"
	elif d.rival_exclusive != "" and not gs.owns(String(d.id)):   # T-382: "Exclusiva de <rival>" (editor de rivais)
		info["status"] = RivalExclusive.label(d)
	return info


## Cartoes do encaixe `slot` (com o filtro Todos/Pinturas/Wallpapers nos encaixes de pintura, T-258).
func build_slot_cards(box: VBoxContainer, slot: String, sel: String, on_tap: Callable, on_accept: Callable) -> void:
	cards.clear()
	slot_open = slot
	var plist: Array[PartDef] = gs.parts_for_slot(slot)
	if slot == RoofBox.SLOT:                         # T-352: os deques que cabem em cima do deque, como pecas normais
		plist.append_array(GarageDeckStack.candidates(gs))
	if slot in PaintFit.GROUP_SLOTS:
		var holder := VBoxContainer.new()
		holder.name = "PaintList"
		box.add_child(_group_bar(slot, plist, holder, sel, on_tap, on_accept))
		box.add_child(holder)
		_fill_cards(holder, filter_paints(plist, paint_filter), sel, on_tap, on_accept)
	else:
		_fill_cards(box, plist, sel, on_tap, on_accept)


func _fill_cards(box: Control, plist: Array[PartDef], sel: String, on_tap: Callable, on_accept: Callable) -> void:
	for n in box.get_children():
		box.remove_child(n)
		n.queue_free()
	cards.clear()
	if plist.is_empty():
		box.add_child(wl(Tr.t("garage.paint_group.empty"), 12, GarageStyle.DIM))
		return
	var g: GridContainer = GarageCards.grid()
	box.add_child(g)
	for d in plist:
		var c: PanelContainer = GarageCards.card(part_info(d, sel), on_tap, on_accept)
		g.add_child(c)
		cards[String(d.id)] = c


# ---------------------------------------------------------------- acoes (chamadas pela ficha)

## COMPRAR E INSTALAR: paga e ja poe no caminhao.
func buy_install(d: PartDef) -> bool:
	if d != null and gs.buy(d):
		gs.install(String(d.id))
		AudioBus.play_ui("ui_buy")
		flash.call(Tr.t("garage.bought", [Tr.t("part." + String(d.id))]))
		return true
	AudioBus.play_ui("ui_error")
	return false


## SO COMPRAR (fica guardada).
func buy_only(d: PartDef) -> bool:
	if d != null and gs.buy(d):
		AudioBus.play_ui("ui_buy")
		flash.call(Tr.t("garage.bought", [Tr.t("part." + String(d.id))]))
		return true
	AudioBus.play_ui("ui_error")
	return false


# ---------------------------------------------------------------- decoracao (resumo, pintura, adesivos)

## T-273: parte que a PINTURA pinta agora ("body" = carga | "cab" = cabine). Vale ate trocar de novo.
static var paint_part: String = "body"


## Secao PINTURA (cada cor soma destaque; as travadas por Fama so dao para ver). T-273: CARGA / CABINE no alto.
func build_paint(box: VBoxContainer) -> void:
	var parts := HBoxContainer.new()
	parts.name = "PaintParts"
	parts.add_theme_constant_override("separation", 4)
	box.add_child(parts)
	for k in ["body", "cab"]:
		var pk: String = String(k)
		var pb: Button = GarageKeys.key(Tr.t("garage.paint_part." + pk).to_upper(), "package" if pk == "body" else "car_front", pk == paint_part, 32, 13, false)
		pb.name = "PaintPart_" + pk
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sw: Panel = GarageSheet.paint_chip("Swatch", Color(gs.paint_of(pk)), 14.0)   # cor atual da parte, ao lado do nome
		sw.anchor_left = 1.0                         # presa ao canto direito da face da tecla
		sw.anchor_right = 1.0
		sw.anchor_top = 0.5
		sw.anchor_bottom = 0.5
		sw.offset_left = -30.0
		sw.offset_right = -12.0
		sw.offset_top = -10.0
		sw.offset_bottom = 4.0
		pb.add_child(sw)
		pb.pressed.connect(func() -> void:
			if paint_part != pk:
				paint_part = pk
				AudioBus.play_ui("ui_select")
				if focus_view.is_valid():
					focus_view.call("front" if pk == "cab" else "side")
				gs.profile_changed.emit())
		parts.add_child(pb)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	var cur_hex: String = gs.paint_of(paint_part).to_lower()
	for p in StyleCatalog.PAINTS:
		var hex: String = String(p["hex"])
		var locked: bool = gs.fame() < int(p["fame_required"])
		var sel: bool = hex.to_lower() == cur_hex or hex.to_lower() == previewing
		var col: Color = Color(hex)
		if locked:
			col = col.darkened(0.7)
		var b: Button = GarageKeys.swatch(col, sel, Vector2(40, 38))   # amostra de laca; escolhida = anel dourado + visto
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = ("" if hex.to_lower() == cur_hex else "+%d" % int(p["points"])) if not locked else "F%d" % int(p["fame_required"])
		if locked:
			b.icon = UiKit.icon("lock")
		b.tooltip_text = "%s · %s +%d" % [Tr.t("paint." + String(p["id"])), Tr.t("garage.destaque"), int(p["points"])]
		b.disabled = locked and not on_preview_paint.is_valid()   # travada: so ver no caminhao (T-171)
		b.pressed.connect(func() -> void:
			if locked:
				AudioBus.play_ui("ui_select")
				on_preview_paint.call(hex)
				return
			AudioBus.play_ui("ui_select")
			gs.set_paint(paint_part, hex))             # T-273: cor da parte escolhida (acao de rede)
		grid.add_child(b)
	box.add_child(wl(Tr.t("garage.paint_hint"), 12, GarageStyle.DIM))
	box.add_child(wl(Tr.t("garage.paint_part_hint"), 11, GarageStyle.DIM))


## Secao ADESIVOS (GarageDecals, arquivo proprio). O objeto fica guardado: os botoes chamam metodos dele.
func build_decals(box: VBoxContainer) -> void:
	_decals = GarageDecals.new(gs, live_decals, focus_view)
	_decals.build(box)


# ---------------------------------------------------------------- grupos das pinturas (T-258)

## Filtro atual do seletor de pintura ("all" | "pinturas" | "wallpapers"); vale para mural, traseira e teto.
static var paint_filter: String = "all"


## Pecas do grupo `filter` ("all" = todas), na ordem da lista.
static func filter_paints(plist: Array[PartDef], filter: String) -> Array[PartDef]:
	if filter == "all":
		return plist
	var c: AccessoryCatalog = AccessoryCatalog.get_instance()
	var out: Array[PartDef] = []
	for d in plist:
		if PaintFit.group_of(c.entry(d.accessory_id)) == filter:
			out.append(d)
	return out


func _group_bar(slot: String, plist: Array[PartDef], list: VBoxContainer, sel: String, on_tap: Callable, on_accept: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "PaintGroups_" + slot
	row.add_theme_constant_override("separation", 4)
	for g in ["all"] + Array(PaintFit.GROUPS):
		var key: String = String(g)
		var n: int = filter_paints(plist, key).size()
		var b: Button = GarageStyle.chip_button("%s (%d)" % [Tr.t("garage.paint_group." + key).to_upper(), n], "", key == paint_filter, 28)
		GarageKeys.fit(b, 12, 9)
		b.name = "Group_" + key
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.button_pressed = key == paint_filter
		b.pressed.connect(func() -> void:
			paint_filter = key
			for o in row.get_children():
				(o as Button).button_pressed = String(o.name) == "Group_" + key
				GarageStyle.style_chip(o as Button, String(o.name) == "Group_" + key)
			_fill_cards(list, filter_paints(plist, key), sel, on_tap, on_accept)
			GarageStyle.fade_in(list))
		row.add_child(b)
	return row
