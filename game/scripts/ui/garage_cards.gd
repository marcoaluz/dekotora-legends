class_name GarageCards
extends RefCounted
## Grade de cartoes da garagem (T-271), 2 colunas: miniatura, nome, raridade, preco ou estado, selecao.
## Estados nunca so por cor: cada um tem icone e texto ("✔ INSTALADA", "POSSUI", preco, cadeado + Fama, "NAO CABE").
## O cartao e tocavel do jeito da previa (GaragePreviewUi.make_tappable: arrastar rola a lista, toque parado seleciona).

## Estado do item. BUY = disponivel para compra; NO_MONEY = a venda, sem saldo; LOCKED = falta Fama;
## UNFIT = indisponivel neste caminhao; OWNED = comprado, guardado; INSTALLED = no caminhao.
enum State { BUY, NO_MONEY, LOCKED, UNFIT, OWNED, INSTALLED }

const COLS: int = 2
const THUMB_H: float = 58.0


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
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	var dim: bool = st == State.LOCKED or st == State.UNFIT
	var th: PanelContainer = PartThumbs.frame(String(info.get("kind", "parts")), String(info.get("thumb", id)),
			String(info.get("fallback", "other")), THUMB_H, dim)
	v.add_child(th)
	var over := HBoxContainer.new()                 # por cima da miniatura: raridade (esq.) e selo do estado (dir.)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	th.add_child(over)
	if info.has("rarity"):
		over.add_child(GarageStyle.rarity_tag(String(info["rarity"]), 9))
	over.add_child(UiKit.spacer())
	var badge: String = {State.INSTALLED: "circle-check", State.LOCKED: "lock", State.UNFIT: "info"}.get(st, "")
	if badge != "":
		var col: Color = GarageStyle.PINK if st == State.INSTALLED else GarageStyle.DIM
		over.add_child(UiKit._icon_rect(badge, 15, col))
	var nm: Label = GarageStyle.text(String(info.get("name", id)), 11, GarageStyle.TEXT)
	nm.name = "Name"
	nm.max_lines_visible = 2
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.custom_minimum_size = Vector2(40, 27)
	nm.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	v.add_child(nm)
	v.add_child(status_line(st, int(info.get("price", 0)), int(info.get("fame", 0)), String(info.get("status", "")),
			info.get("status_color", Color(0, 0, 0, 0))))
	apply_style(c, bool(info.get("selected", false)))
	GaragePreviewUi.make_tappable(c, func() -> void: on_tap.call(id), on_accept)
	c.add_theme_stylebox_override("focus", GarageStyle.box(Color(0, 0, 0, 0), GarageStyle.CYAN, 2, 9, 6))
	return c


## Linha de baixo do cartao: icone + texto do estado (ou o preco).
static func status_line(st: int, price: int, fame: int, custom: String = "", custom_col: Color = Color(0, 0, 0, 0)) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Status"
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_name: String = "coins"
	var txt: String = Tr.yen(price) if price > 0 else Tr.t("garage.free")
	var col: Color = GarageStyle.GOLD
	match st:
		State.INSTALLED:
			icon_name = "check"
			txt = Tr.t("garage.installed")
			col = GarageStyle.PINK.lightened(0.25)
		State.OWNED:
			icon_name = "package"
			txt = Tr.t("garage.owned")
			col = GarageStyle.TEXT
		State.LOCKED:
			icon_name = "lock"
			txt = Tr.t("garage.fame_short", [fame])
			col = GarageStyle.DIM
		State.UNFIT:
			icon_name = "info"
			txt = Tr.t("garage.unfit")
			col = GarageStyle.DIM
		State.NO_MONEY:
			col = GarageStyle.BAD
	if custom != "":
		txt = custom
	if custom_col.a > 0.0:
		col = custom_col
	h.add_child(UiKit._icon_rect(icon_name, 13, col))
	var l: Label = UiKit.heading(txt, 13, col, false)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return h


## Fundo/borda do cartao: selecionado = ciano (2 px), instalado = rosa fino, resto = grafite.
static func apply_style(c: PanelContainer, selected: bool) -> void:
	var st: int = int(c.get_meta("state", State.BUY))
	var edge: Color = GarageStyle.CYAN if selected else (Color(GarageStyle.PINK, 0.7) if st == State.INSTALLED else GarageStyle.EDGE)
	var bg: Color = Color(GarageStyle.CYAN, 0.10) if selected else Color(GarageStyle.PANEL2, 0.95)
	c.add_theme_stylebox_override("panel", GarageStyle.box(bg, edge, 2 if selected else 1, 9, 6))
	c.set_meta("selected", selected)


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
