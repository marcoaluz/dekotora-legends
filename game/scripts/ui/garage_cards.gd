class_name GarageCards
extends RefCounted
## Grade de cartoes da garagem (T-271), 2 colunas: miniatura, nome, raridade, preco ou estado, selecao.
## Estados nunca so por cor: cada um tem icone e texto ("✔ INSTALADA", "POSSUI", preco, cadeado + Fama, "NAO CABE").
## O cartao e tocavel do jeito da previa (GaragePreviewUi.make_tappable: arrastar rola a lista, toque parado seleciona).

## Estado do item. BUY = disponivel para compra; NO_MONEY = a venda, sem saldo; LOCKED = falta Fama;
## UNFIT = indisponivel neste caminhao; OWNED = comprado, guardado; INSTALLED = no caminhao.
enum State { BUY, NO_MONEY, LOCKED, UNFIT, OWNED, INSTALLED }

const COLS: int = 2
## T-382 (pedido do Marco): raridades com moldura de neon no cartao (so visual) e a cor do neon.
const NEON_RARITIES: Dictionary = {"rara": Color(1.0, 0.25, 0.75)}
const THUMB_H: float = 58.0
const THUMB_H_COMPACT: float = 44.0             # T-586: celular com interface grande (UiScale.compact): cabe 1 linha inteira


static func grid() -> GridContainer:
	var g := GridContainer.new()
	g.name = "Cards"
	g.columns = COLS
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	return g


## Cartao. `info`: {id, name, kind (pasta da miniatura), thumb (id da miniatura), fallback (icone), rarity, state,
## price, fame (Fama pedida, estado LOCKED), selected}. `on_tap.call(id)` no toque/foco.
static func card(info: Dictionary, on_tap: Callable, on_accept: Callable) -> PanelContainer:
	var id: String = String(info["id"])
	var st: int = int(info.get("state", State.BUY))
	var c := PanelContainer.new()
	c.name = "Card_" + id
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.set_meta("item_id", id)
	c.set_meta("state", st)
	c.set_meta("rarity", String(info.get("rarity", "")))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	var dim: bool = st == State.LOCKED or st == State.UNFIT
	var th: PanelContainer = PartThumbs.frame(String(info.get("kind", "parts")), String(info.get("thumb", id)),
			String(info.get("fallback", "other")), THUMB_H_COMPACT if UiScale.compact() else THUMB_H, dim)
	v.add_child(th)
	var over := HBoxContainer.new()                 # por cima da miniatura: raridade (esq.) e selo do estado (dir.)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	th.add_child(over)
	if info.has("rarity"):
		over.add_child(GarageStyle.rarity_tag(String(info["rarity"]), 9))
	over.add_child(UiKit.spacer())
	var badge: String = {State.LOCKED: "lock", State.UNFIT: "info"}.get(st, "")   # instalada = lampada verde do cartao
	if badge != "":
		var bi: TextureRect = UiKit._icon_rect(badge, 14, GarageStyle.DIM)
		bi.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		over.add_child(bi)
	var nm: Label = GarageStyle.text(String(info.get("name", id)), 12, GarageStyle.TEXT)
	nm.name = "Name"
	nm.max_lines_visible = 2
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_constant_override("line_spacing", -3)
	nm.custom_minimum_size = Vector2(40, 28)
	nm.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v.add_child(nm)
	v.add_child(status_line(st, int(info.get("price", 0)), int(info.get("fame", 0)), String(info.get("status", "")),
			info.get("status_color", Color(0, 0, 0, 0))))
	apply_style(c, bool(info.get("selected", false)))
	GaragePreviewUi.make_tappable(c, func() -> void: on_tap.call(id), on_accept)
	c.add_theme_stylebox_override("focus", _focus_ring())
	return c


## Linha de baixo do cartao: icone + texto do estado (ou o preco).
static func status_line(st: int, price: int, fame: int, custom: String = "", custom_col: Color = Color(0, 0, 0, 0)) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Status"
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_name: String = "coins"
	var txt: String = Tr.yen(price) if price > 0 else Tr.t("garage.free")
	var col: Color = KitPalette.LED_AMBER
	var digits: bool = price > 0                    # preco = numero de painel; estados = letras do kit
	match st:
		State.INSTALLED:
			icon_name = "check"
			txt = Tr.t("garage.installed")
			col = KitPalette.LED_GREEN
			digits = false
		State.OWNED:
			icon_name = "package"
			txt = Tr.t("garage.owned")
			col = GarageStyle.TEXT
			digits = false
		State.LOCKED:
			icon_name = "lock"
			txt = Tr.t("garage.fame_short", [fame])
			col = GarageStyle.DIM
			digits = false
		State.UNFIT:
			icon_name = "info"
			txt = Tr.t("garage.unfit")
			col = GarageStyle.DIM
			digits = false
		State.NO_MONEY:
			col = KitPalette.LED_RED
	if custom != "":
		txt = custom
		digits = false
	if custom_col.a > 0.0:
		col = GarageKit.led_colour(custom_col)
	var ic: TextureRect = UiKit._icon_rect(icon_name, 13, col)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var l: Label = KitPalette.label(txt, KitPalette.mono() if digits else KitPalette.display(), 14 if digits else 13, col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return h


## Fundo do cartao (T-333): vidro escuro do kit; escolhido = anel dourado e vidro mais claro; instalado = lampada
## verde acesa no canto (alem do texto INSTALADA embaixo: nunca so a cor).
static func apply_style(c: PanelContainer, selected: bool) -> void:
	var st: int = int(c.get_meta("state", State.BUY))
	var s: GarageKitStyle = GarageKit.glass_box(KitPalette.NAVY.lightened(0.06) if selected else KitPalette.NAVY)
	if selected:
		s.ring = KitPalette.GOLD
	var rar: String = String(c.get_meta("rarity", ""))
	if NEON_RARITIES.has(rar):
		s.neon = NEON_RARITIES[rar]
	if st == State.INSTALLED:
		s.led = KitPalette.LED_GREEN
		s.led_on = true
	c.add_theme_stylebox_override("panel", s.pad(5, 5, 5, 4))
	c.set_meta("selected", selected)


static func _focus_ring() -> StyleBoxFlat:
	var r := StyleBoxFlat.new()
	r.draw_center = false
	r.border_color = GarageKit.FOCUS
	r.set_border_width_all(2)
	r.set_corner_radius_all(4)
	r.expand_margin_left = 2
	r.expand_margin_right = 2
	r.expand_margin_top = 2
	r.expand_margin_bottom = 2
	return r


## Marca o cartao `id` como selecionado (e desmarca os outros) sem redesenhar a grade (foco e rolagem ficam).
static func select(cards: Dictionary, id: String) -> void:
	for k in cards:
		var c: PanelContainer = cards[k]
		if not is_instance_valid(c):
			continue
		var on: bool = String(k) == id
		if bool(c.get_meta("selected", false)) != on:
			apply_style(c, on)
			if on:
				GarageStyle.pulse(c, 0.3, 0.22)
