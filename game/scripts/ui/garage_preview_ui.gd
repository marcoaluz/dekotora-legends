class_name GaragePreviewUi
extends RefCounted
## Pedacos de tela da previa da garagem (T-171): cartao que vira "toque para ver no caminhao", a faixa
## etiqueta no alto. T-271: as acoes da previa (COMPRAR E INSTALAR / INSTALAR / VOLTAR AO ATUAL) ficam na ficha unica
## do painel direito (GarageSheet); a antiga faixa PREVIA saiu.
##
## Toque e mouse: o toque do Android chega como clique de mouse emulado, entao so o clique conta. Soltar perto
## de onde apertou (< TAP_SLOP) e sem a lista ter rolado (TouchScroll.scrolling()) = toque; senao o dedo estava
## rolando a lista e nada acontece.
## Teclado/controle: o cartao recebe foco (setas/Tab); foco no cartao = previa; Enter/A leva o foco ao botao
## principal da faixa.

## Distancia maxima (unidades da tela base) entre apertar e soltar para contar como toque.
const TAP_SLOP: float = 12.0
const PREVIEW_COLOR: Color = Color("#21e6ff")


## Deixa `card` tocavel: `on_tap.call()` no toque/clique (sem arrastar), no foco por teclado e no Enter/A
## (que tambem chama `on_accept`). Toque que comeca num botao do cartao fica com o botao.
static func make_tappable(card: Control, on_tap: Callable, on_accept: Callable) -> void:
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_filter = Control.MOUSE_FILTER_STOP              # o TouchScroll troca para PASS (rolagem continua)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.add_theme_stylebox_override("focus", GarageStyle.box(Color(0, 0, 0, 0), PREVIEW_COLOR, 2, 10, 10))
	var st: Dictionary = {"down": false, "pos": Vector2.ZERO, "ptr": false}
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb: InputEventMouseButton = ev
			st["ptr"] = mb.pressed
			if mb.pressed:
				st["down"] = not _on_button(card, mb.global_position)
				st["pos"] = mb.global_position
			elif bool(st["down"]):
				st["down"] = false
				var list: TouchScroll = TouchScroll.of(card)       # T-177: o dedo rolou a lista = nao e toque
				if mb.global_position.distance_to(st["pos"]) <= TAP_SLOP and (list == null or not list.scrolling()):
					on_tap.call()
		elif ev.is_action_pressed("ui_accept"):
			card.accept_event()
			on_tap.call()
			on_accept.call())
	card.focus_entered.connect(func() -> void:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):      # clique/toque: decide ao soltar (pode ser rolagem)
			return
		# T-177: o foco chega antes do clique no cartao; decide no fim do quadro, quando ja se sabe se foi clique
		var cid: int = card.get_instance_id()                   # id, nao o no: o cartao pode sumir antes
		(func() -> void:
			var c: Control = instance_from_id(cid) as Control
			if c != null and c.is_inside_tree() and c.has_focus() and not bool(st["ptr"]):
				on_tap.call()).call_deferred())


## true se `pos` (tela) cai num botao dentro de `card`.
static func _on_button(card: Control, pos: Vector2) -> bool:
	for b in card.find_children("*", "BaseButton", true, false):
		var bb: BaseButton = b as BaseButton
		if bb.is_visible_in_tree() and bb.get_global_rect().has_point(pos):
			return true
	return false


## Borda e etiqueta do cartao em previa (ciano) por cima do estilo normal.
static func mark_card(card: PanelContainer, on: bool, installed: bool) -> void:
	var edge: Color = PREVIEW_COLOR if on else (UiTheme.PINK if installed else Color(1, 1, 1, 0.1))
	var bg: Color = Color(0.13, 0.9, 1, 0.12) if on else Color(1, 1, 1, 0.04)
	card.add_theme_stylebox_override("panel", UiTheme.box(bg, edge, 2 if on else 1, 10, 10))
	var tag: Node = card.find_child("PreviewTag", true, false)
	if tag != null:
		(tag as CanvasItem).visible = on


## Etiqueta "PREVIA" (escondida ate o cartao entrar em previa).
static func preview_tag() -> Label:
	var l: Label = GarageStyle.heading(Tr.t("garage.preview_tag"), 13, PREVIEW_COLOR)
	l.name = "PreviewTag"
	l.visible = false
	return l


## Etiqueta pequena "PREVIA · nome" no alto do meio da tela (nao cobre o caminhao; nao recebe toque).
static func update_tag(tag: Label, gs: Node, pv: GaragePreview) -> void:
	tag.visible = pv.active()
	if not pv.active():
		return
	var nm: String = Tr.t("part." + pv.part_id) if pv.part_id != "" else Tr.t("garage.paint")
	for pp in StyleCatalog.PAINTS:
		if pv.part_id == "" and String(pp["hex"]).to_lower() == pv.paint_hex:
			nm = Tr.t("paint." + String(pp["id"]))
	if nm.length() > 30:                                       # T-271: a etiqueta tem a largura do texto (nao corta)
		nm = nm.substr(0, 29) + "…"
	tag.text = "%s · %s" % [Tr.t("garage.preview_tag"), nm]     # T-333: a lampada ciana fica no canto da etiqueta
