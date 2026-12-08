extends Node3D
## Garagem: galpao 3D com o caminhao na plataforma (arrastar gira, roda do mouse/pinca aproxima).
## T-271: 3 areas (GarageLayout). Esquerda = abas, subcategorias e cartoes com miniatura (2 colunas); centro livre
## para o caminhao; direita = ficha unica do item escolhido (GarageSheet). Embaixo: VOLTAR, CAMERA e CONTROLE.
## Tocar num cartao seleciona o item, mostra a ficha e (peca nao instalada) a PREVIA no caminhao (T-171), sem comprar.

const BODIES: Array = GarageLists.BODIES
const CABS: Array = TruckNode.CABS

var stage: GarageStage
var gs: Node
var shop: GarageShop
var preview := GaragePreview.new()        # peca/cor mostrada no caminhao antes de comprar; nunca entra no perfil
var _tab: String = "model"
var _sub: String = "body"                 # subcategoria da aba (GarageCategories.SUBS)
var _slot: String = ""                    # encaixe aberto (DECORACAO, lugares do caminhao)
var _sel: String = ""                     # item escolhido na lista (id da peca, motor, modelo, cabine, reparo)
var _ui: Dictionary = {}
var _left: VBoxContainer
var _right: VBoxContainer                 # T-592: a ficha inteira (o que rola + a barra de acoes fixa)
var _sheet: VBoxContainer                 # T-592: o que rola na ficha (as fichas escrevem aqui)
var _foot: VBoxContainer                  # T-592: barra de acoes fixa embaixo da ficha (GarageSheet.actions)
var _tag: Label
var _msg: Label
var _tab_buttons: Dictionary = {}
var _cards: Dictionary = {}               # cartoes da lista atual fora das pecas (modelo, mecanica, reparo)
var _stats_cache: Dictionary = {}
var _last_wheel_part: String = "?"        # roda/calota instalada no ultimo redesenho (instalar uma nova liga o giro)
var _flash_n: int = 0
var _slot_list: bool = false              # lista de encaixes aberta (DECORACAO, lugar do caminhao)
var _talk: MechanicTalkBox                # T-368: Oyassan fala (foto dele + texto); o 3D dele anda no palco
var _told_tabs: Dictionary = {}
var _last_line_ms: int = -100000


var _building: bool = false                         # T-462: shaders warming behind the loading screen


func _ready() -> void:
	AudioBus.play_music("garage_chill")
	gs = get_node("/root/GameState")
	var cine: Object = CinemaHook.create(self, "garage")   # T-515: gravacao de video (null no jogo normal)
	shop = GarageShop.new(gs, stats, flash)
	stage = GarageStage.new()
	stage.preview = preview
	add_child(stage)
	shop.live_decals = func(list: Array) -> void: stage.truck.apply_decals(list)
	shop.focus_view = func(view: String) -> void: stage.focus_view(view)
	shop.on_preview_paint = preview_paint
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui = GarageLayout.build(layer)
	_left = _ui["left"]
	_right = _ui["right"]
	_sheet = _ui["sheet"]
	_foot = _ui["sheet_foot"]
	_tag = _ui["tag"]
	_msg = _ui["msg"]
	_wire_bottom()
	_setup_mechanic()
	(_ui["center"] as Control).resized.connect(_frame_truck)
	stage.wheel_spin_changed.connect(func(_on: bool) -> void: _update_controls())
	stage.view_changed.connect(func(_v: String) -> void: _update_controls())
	var dbg: Dictionary = GarageDebug.apply(self, gs, stage, layer)
	dbg.merge(ShopScreen.take_garage_jump(gs), true)   # T-494: a Loja pediu MODELO > VAGAS
	_apply_debug(dbg)
	gs.profile_changed.connect(_refresh)               # depois da depuracao: montar o caminhao demo nao conta como "roda nova"
	_refresh()
	_frame_truck.call_deferred()
	if cine != null:
		add_child(cine as Node)
	var refund: int = gs.take_retired_notice()       # T-215: pecas antigas de teto sairam (aviso uma vez)
	if refund > 0:
		flash(Tr.t("garage.retired_refund", [Tr.yen(refund)]))
	var legacy: Dictionary = gs.take_legacy_notice()  # T-389: classicas viraram a versao da oficina (aviso uma vez)
	if not legacy.is_empty():
		flash(legacy_text(legacy))
	if StagedBuild.wanted(get_tree(), false, OS.get_cmdline_user_args()) and ShaderWarmup.enabled():
		_building = true                              # T-462: the 1st frames (shaders of the shed) behind the loading screen
		_warm_behind_screen.call_deferred()
	ScreenTutorials.garage_opened(self)              # T-630: tutorial guiado (1a vez na garagem)


func _warm_behind_screen() -> void:
	await ShaderWarmup.warm_behind_screen(stage, 0.62, 0.99)
	_building = false


## T-500: saindo da garagem, o caminhao em edicao volta a ser o principal (o das corridas). Sem o redesenho: a tela ja
## esta saindo da arvore.
func _exit_tree() -> void:
	if gs != null and gs.profile_changed.is_connected(_refresh):
		gs.profile_changed.disconnect(_refresh)
	if gs != null:
		gs.fleet_end_edit()


## T-462: the fader keeps the loading screen while this is true.
func is_building() -> bool:
	return _building


## T-389: texto do aviso das classicas (reembolso e/ou trocas; "" se nada).
static func legacy_text(n: Dictionary) -> String:
	var parts: Array[String] = []
	if int(n.get("swapped", 0)) > 0:
		parts.append(Tr.t("garage.legacy_swap", [int(n["swapped"])]))
	if int(n.get("refund", 0)) > 0:
		parts.append(Tr.t("garage.legacy_refund", [Tr.yen(int(n["refund"]))]))
	return " ".join(parts)


func _apply_debug(dbg: Dictionary) -> void:
	_tab = String(dbg.get("tab", _tab))
	_sub = GarageCategories.default_sub(_tab)
	var deco: String = String(dbg.get("deco", ""))
	if deco in ["paint", "decals"]:                  # T-340: "lights" saiu (modo das luzes na ficha da peca)
		_sub = deco
	if dbg.has("cat") and GarageCategories.has_sub(_tab, String(dbg["cat"])):
		_sub = String(dbg["cat"])
	_slot = String(dbg.get("slot", ""))
	if _slot != "":
		_sub = GarageCategories.sub_of_slot(_slot)
	elif _tab == "parts" and _sub in GarageCategories.AREA_SUBS:
		_slot = _first_slot(_sub)
	_slot_list = bool(dbg.get("slot_list", false))   # T-272 e3: lista de encaixes aberta (capturas)
	if dbg.has("sel"):                              # T-273: modelo salvo escolhido (capturas)
		_sel = String(dbg["sel"])
	if preview.part_id != "":
		_sel = preview.part_id
	elif _tab == "model" and _sub == "cab":
		stage.focus_view("front")


func _wire_bottom() -> void:
	GarageLayout.wire_bottom(self)


func _frame_truck() -> void:
	GarageLayout.frame_truck(_ui, stage)


func _update_controls() -> void:
	GarageLayout.update_controls(_ui, stage)


# ---------------------------------------------------------------- navegacao

func set_tab(t: String) -> void:
	_tab = t
	_set_sub(GarageCategories.default_sub(t), false)
	if ScreenTutorials.garage_tab(self, t):            # T-630: 1a vez na MECANICA = a parte do tutorial (no lugar da fala)
		_told_tabs[t] = true
	if not _told_tabs.has(t):                          # T-368: Oyassan comenta cada aba na primeira vez
		_told_tabs[t] = true
		mechanic_say("tab_" + t)


## T-368: Oyassan na garagem. A foto dele (imagem, nao o 3D) aparece falando no centro, embaixo; no palco o 3D dele para,
## vira e fala junto (gesto antes, quando a fala tem). Reage a peca instalada, pintura, compra e remocao; puxa assunto de vez em quando.
func _setup_mechanic() -> void:
	if not CharacterPortrait.has("mechanic") or OS.get_cmdline_user_args().has("--no-mechanic-talk"):
		return
	_talk = MechanicTalkBox.new()
	var center: Control = _ui["center"]
	center.add_child(_talk)
	center.move_child(_talk, (_ui["msg"] as Control).get_index())
	_talk.line_started.connect(_on_mech_line_started)
	_talk.line_ended.connect(func() -> void:
		if stage.mechanic != null:
			stage.mechanic.stop_speaking())
	gs.action_performed.connect(_on_mech_action)
	var chat := Timer.new()
	chat.wait_time = 34.0
	chat.timeout.connect(func() -> void: mechanic_say("chat"))
	add_child(chat)
	chat.start()
	var first: String = "enter"
	var wait: float = 1.4
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mech-say="):                # captura: a fala pedida, ainda na tela aos 6 s do --shot
			first = a.substr(11)
			wait = 3.2
	get_tree().create_timer(wait).timeout.connect(func() -> void: mechanic_say(first, true))


## Diz a proxima fala do contexto (sem atropelar a que esta na tela; pausa de 2,5 s entre falas, exceto `force`).
func mechanic_say(ctx: String, force: bool = false) -> void:
	if _talk == null or ScreenTutorials.busy(self):     # T-630: calado enquanto o tutorial fala
		return
	var now: int = Time.get_ticks_msec()
	if not force and (_talk.busy() or now - _last_line_ms < 2500):
		return
	if _talk.say(ctx, force) != "":
		_last_line_ms = now


func _on_mech_line_started(duration: float, ctx: String) -> void:
	if stage.mechanic != null:
		stage.mechanic.speak(duration, String(MechanicLines.GESTURE.get(ctx, "")), MechanicLines.ABOUT_TRUCK.has(ctx))


func _on_mech_action(action: String, _arg: String) -> void:
	match action:
		"install", "install_top", "select_body", "select_cab":
			mechanic_say("install")
		"set_paint", "set_part_color":
			mechanic_say("paint")
		"uninstall":
			mechanic_say("remove")
		"buy_mech", "buy_new", "buy_body":
			mechanic_say("buy")


## Compatibilidade (testes e chamadas antigas).
func _set_tab(t: String) -> void:
	set_tab(t)


func _set_sub(s: String, sound: bool = true) -> void:
	if sound:
		AudioBus.play_ui("ui_select")
	_sub = s
	_sel = ""
	_slot_list = false
	GarageFleet.picking = -1                  # T-493: saiu da escolha do caminhao da vaga
	preview.clear()
	_slot = _first_slot(s) if _tab == "parts" and s in GarageCategories.AREA_SUBS else ""
	if _tab == "parts" and GarageCategories.AREA_VIEW.has(s):
		stage.focus_view(String(GarageCategories.AREA_VIEW[s]))
	elif _tab == "model" and (s == "cab" or (s == "saved" and GaragePresets.kind == "cab")):
		stage.focus_view("front")
	else:
		stage.focus_default()
	_refresh()
	_scroll_top(_left)
	GarageStyle.fade_in(_left)


func _first_slot(sub: String) -> String:
	var list: Array[String] = GarageCategories.slots_of(gs, sub)
	return list[0] if not list.is_empty() else ""


## Escolhe o encaixe (cartoes dele na lista). `keep` = sempre abre (setas e lista); sem `keep`, tocar no aberto fecha.
func _pick_slot(slot: String, keep: bool = false) -> void:
	AudioBus.play_ui("ui_select")
	preview.clear()
	_sel = ""
	_slot_list = false
	_slot = "" if (_slot == slot and not keep) else slot
	if _slot != "":
		_sub = GarageCategories.sub_of_slot(_slot)
		stage.focus_slot(_slot)
	_refresh()
	_scroll_top(_left)
	GarageStyle.fade_in(_left, 0.14)


func _scroll_top(box: Control) -> void:
	var sc: ScrollContainer = box.get_parent() as ScrollContainer
	if sc != null:
		sc.scroll_vertical = 0


func _clear(c: Control) -> void:
	for n in c.get_children():
		c.remove_child(n)
		n.queue_free()


# ---------------------------------------------------------------- redesenho

func _refresh() -> void:
	_stats_cache.clear()
	preview.settle(gs)                        # peca da previa instalada / cor aplicada: a previa acaba
	shop.previewing = preview.part_id if preview.part_id != "" else preview.paint_hex
	stage.refresh_truck()
	_check_new_wheels()
	GarageLayout.fill_chips(_ui["chips"], gs)
	GarageLayout.fill_fleet_tag(_ui, gs)                 # T-500: qual caminhao esta em edicao
	GarageCategories.build_tabs(_ui["tabs"], _tab, func(t: String) -> void:
		if t != _tab:
			set_tab(t), _tab_buttons)
	GarageCategories.build_subs(_ui["subs"], _tab, _sub, func(s: String) -> void:
		if s != _sub:
			_set_sub(s))
	if _sel == "":
		_sel = _default_sel()
	_clear(_left)
	_clear(_ui["left_fixed"])
	_build_left()
	_build_sheet()
	_reveal_selected.call_deferred()
	_update_controls()
	GaragePreviewUi.update_tag(_tag, gs, preview)


func _default_sel() -> String:
	if GarageCategories.is_moved_mech(_tab, _sub):      # T-600: escape/som/buzina na decoracao
		return _mech_default_sel()
	match _tab:
		"model":
			if _sub == "saved":                         # T-273: nenhum modelo salvo escolhido = ficha de ajuda
				return ""
			if _sub == "slots":                         # T-493: vagas de caminhao = a vaga do principal
				return GarageFleet.default_sel(self)
			return String(gs.profile.get("body", "base")) if _sub == "body" else CabCatalog.normalize(gs.profile.get("cab", ""))
		"parts":
			if _slot == RoofBox.SLOT and gs.installed_id(_slot) == "" and gs.stack_ok():   # T-352: deque no 2o nivel
				return gs.top_id()
			return gs.installed_id(_slot) if _slot != "" else ""
		"mech":
			return _mech_default_sel()
		"perf":                                         # T-600: Oficina = a 1a categoria (Pneus)
			return GaragePerf.default_sel()
	return ""


func _mech_default_sel() -> String:
	if _sub == "sound":                                 # T-506: som de motor que o caminhao em edicao toca
		return GarageSounds.current_card(gs)
	return GarageLists.installed_mech(gs, _sub) if _sub != "horn" else ""


func _build_left() -> void:
	match _tab:
		"model":
			if _sub == "slots":                         # T-493: vagas de caminhao (so com vagas_caminhao)
				GarageFleet.build(_ui["left_fixed"], _left, self, _sel, _cards)
			elif _sub == "cab":
				GarageLists.build_cabs(_left, gs, _sel, _select, _focus_primary, _cards)
			elif _sub == "saved":
				GaragePresets.build(_ui["left_fixed"], _left, self, _sel, _cards)
			else:
				GarageLists.build_bodies(_left, gs, _sel, _select, _focus_primary, _cards)
		"parts":
			match _sub:
				"paint":
					shop.build_paint(_left)
				"decals":
					shop.build_decals(_left)
				"exhaust", "sound", "horn":             # T-600: com a Oficina ligada (so visual e som)
					_build_mech_left()
				_:
					_build_slots()
		"mech":
			_build_mech_left()
		"perf":                                         # T-600: Oficina com niveis
			GaragePerf.build(_left, self, _sel, _cards)
		"repair":
			GarageLists.build_repair(_left, gs, _sel, _select, _focus_primary, _cards)


func _build_mech_left() -> void:
	if _sub == "horn":
		GarageHorns.build(_left, gs)
	elif _sub == "sound":                               # T-506: sons de motor compraveis
		GarageSounds.build(_ui["left_fixed"], _left, gs, _sel, _select, _focus_primary, _cards)
	else:
		var hint: String = "garage.look_only_hint" if GarageCategories.is_moved_mech(_tab, _sub) else "garage.mech_hint"
		_left.add_child(GarageStyle.text(Tr.t(hint), 12, GarageStyle.DIM))
		GarageLists.build_mech(_left, gs, _sub, _sel, _select, _focus_primary, _cards)


func _build_slots() -> void:
	GarageSlotPicker.build(self)


func _build_sheet() -> void:
	_clear(_sheet)
	_clear(_foot)
	if not (_tab == "model" and _sub == "slots"):
		stage.set_fleet_view({})                     # T-493: fora das vagas o palco mostra sempre o principal
	match _tab:
		"model":
			if _sub == "slots":
				GarageFleet.sheet(_sheet, self, _sel)
			elif _sub == "cab":
				GarageSheetMore.cab(_sheet, self, _sel)
			elif _sub == "saved":
				GaragePresets.sheet(_sheet, self, _sel)
			else:
				GarageSheetMore.body(_sheet, self, _sel)
		"parts":
			if GarageCategories.is_moved_mech(_tab, _sub):   # T-600: escape/som/buzina na decoracao
				_build_mech_sheet()
			elif preview.paint_hex != "":
				GarageSheet.paint_preview(_sheet, self)
			elif _sub in GarageCategories.AREA_SUBS:
				var d: PartDef = gs.part(_sel) if _sel != "" else null
				if d != null:
					GarageSheet.part(_sheet, self, d)
				elif _slot != "":
					GarageSheet.empty_slot(_sheet, self, _slot)
				else:
					GarageSheet.deco_summary(_sheet, self)
			else:
				_sheet.add_child(GarageKit.engraved(Tr.t("garage.cat." + _sub), "star", 12))
				GarageSheet.current_style(_sheet, self, _sub)
				GarageSheet.deco_summary(_sheet, self)
		"mech":
			_build_mech_sheet()
		"perf":                                          # T-600: ficha da categoria (barras antes/depois, MELHORAR)
			GaragePerf.sheet(_sheet, self, _sel)
		"repair":
			var c: Control = _cards.get(_sel)
			if _sel != "" and c != null:
				GarageSheetMore.repair_item(_sheet, self, String(c.get_meta("repair_kind", "part")), _sel)
			else:
				GarageSheetMore.repair_summary(_sheet, self)
	_foot.visible = _foot.get_child_count() > 0     # T-592: sem acao (modelo em uso, resumo) = sem barra
	GarageStyle.fade_in(_sheet, 0.14)
	if _foot.visible:
		GarageStyle.fade_in(_foot, 0.14)


func _build_mech_sheet() -> void:
	if _sub == "horn":
		_sheet.add_child(GarageKit.engraved(Tr.t("garage.horn_title"), "bolt", 12))
		_sheet.add_child(GarageStyle.text(Tr.t("garage.horn_hint"), 12, GarageStyle.DIM))
	elif _sub == "sound":
		GarageSounds.sheet(_sheet, self, _sel)
	else:
		GarageSheetMore.mech(_sheet, self, _sub, _sel)


## Cartoes da lista aberta (pecas da decoracao = os da loja; o resto = _cards).
func _card_dict() -> Dictionary:
	return shop.cards if _tab == "parts" and not GarageCategories.is_moved_mech(_tab, _sub) else _cards


## Toque/foco num cartao: escolhe o item, troca a ficha e (peca nao instalada) mostra a previa no caminhao.
func _select(id: String) -> void:
	if _tab == "perf":                                   # T-600: categoria da Oficina (linhas + ficha; Oyassan comenta)
		if _sel != id:
			AudioBus.play_ui("ui_select")
			_sel = id
			mechanic_say("perf_locked" if PerfOps.block(gs, id) == "lock" else "perf_" + id)
			_refresh()
		return
	if _tab == "parts" and not GarageCategories.is_moved_mech(_tab, _sub):
		var d: PartDef = gs.part(id)
		if d != null and not _shown_installed(d):
			preview_part(id)
			return
		if preview.active():
			preview.clear()
			stage.refresh_truck()
			GaragePreviewUi.update_tag(_tag, gs, preview)
	if _sel == id:
		return
	AudioBus.play_ui("ui_select")
	_sel = id
	GarageCards.select(_card_dict(), id)
	_build_sheet()


## A peca esta no caminhao do jeito que a lista aberta a mostra? (T-352: deque do 2o nivel = posto em cima do deque.)
func _shown_installed(d: PartDef) -> bool:
	if GarageDeckStack.is_top_item(_slot, d):
		return GarageDeckStack.on_top(gs, String(d.id))
	return gs.installed_id(String(d.slot)) == String(d.id)


## Rola a lista ate o cartao escolhido (ex.: a peca instalada fica la embaixo da lista do encaixe).
func _reveal_selected() -> void:
	await get_tree().process_frame                   # T-506: com o layout assentado (antes rolava a lista pela altura da dica)
	if not is_inside_tree():
		return
	var c: Control = _card_dict().get(_sel)
	var sc: ScrollContainer = _left.get_parent() as ScrollContainer
	if c != null and is_instance_valid(c) and c.is_inside_tree() and sc != null:
		sc.ensure_control_visible(c)


## Enter/A num cartao: o foco vai ao botao principal da ficha.
func _focus_primary() -> void:
	var b: Node = _right.find_child("Primary", true, false)
	if b == null:
		b = _right.find_child("PreviewBack", true, false)
	if b is Button and not (b as Button).disabled:
		(b as Button).grab_focus.call_deferred()


## Roda/calota nova instalada: mostra a roda e liga o giro para o jogador ver a peca em movimento.
func _check_new_wheels() -> void:
	var cur: String = gs.installed_id("hubcaps")
	if _last_wheel_part != "?" and cur != _last_wheel_part and cur != "":
		stage.focus_view("wheel")
		stage.set_wheel_spin(true)
	_last_wheel_part = cur


## Numeros de uma montagem hipotetica (GameState.preview), com cache ate o proximo redesenho.
func stats(changes: Dictionary) -> Dictionary:
	var key: String = JSON.stringify(changes)
	if not _stats_cache.has(key):
		_stats_cache[key] = gs.preview(changes)
	return _stats_cache[key]


func flash(text: String) -> void:
	_flash_n += 1
	var n: int = _flash_n
	_msg.text = text
	_msg.visible = text != ""
	GarageStyle.pulse(_msg, 0.6, 0.35)
	get_tree().create_timer(2.4).timeout.connect(func() -> void:
		if n == _flash_n and is_instance_valid(_msg):
			_msg.visible = false)


# ---------------------------------------------------------------- previa (T-171) e acoes

## Mostra a peca `id` no caminhao (sem comprar), leva a camera para a vista dela e liga o giro nas rodas/calotas.
func preview_part(id: String) -> void:
	var d: PartDef = gs.part(id)
	if d == null:
		return
	var top: bool = GarageDeckStack.is_top_item(_slot, d)   # T-352: deque do 2o nivel aparece EM CIMA do deque
	if preview.part_id != id or preview.top != top:
		AudioBus.play_ui("ui_select")
		preview.set_part(id, top)
		var slot: String = RoofBox.SLOT if top else String(d.slot)
		stage.focus_slot(slot)
		if slot == "hubcaps":
			stage.set_wheel_spin(true)
	_sel = id
	_show_preview()


## Cor travada por Fama: so ver no caminhao (a liberada continua aplicando direto, e gratis).
func preview_paint(hex: String) -> void:
	if preview.paint_hex == hex.to_lower():
		return
	preview.set_paint(hex, GarageShop.paint_part)   # T-273: na parte escolhida (carga ou cabine)
	stage.focus_view("front" if GarageShop.paint_part == "cab" else "side")
	_show_preview()


## Sai da previa: o caminhao volta ao que esta equipado (o perfil nunca mudou).
func end_preview() -> void:
	if not preview.active():
		return
	preview.clear()
	_show_preview()


## Atualiza caminhao, cartoes e ficha sem redesenhar a lista (foco e rolagem ficam onde estao).
func _show_preview() -> void:
	shop.previewing = preview.part_id if preview.part_id != "" else preview.paint_hex
	stage.refresh_truck()
	if _tab == "parts" and not GarageCategories.is_moved_mech(_tab, _sub):
		GarageCards.select(shop.cards, _sel)
	_build_sheet()
	GaragePreviewUi.update_tag(_tag, gs, preview)


## COMPRAR E INSTALAR a peca `id` (a da previa, se nada for passado).
func buy_install(id: String = "") -> void:
	var d: PartDef = gs.part(id if id != "" else preview.part_id)
	if GarageDeckStack.is_top_item(_slot, d):            # T-352: deque do 2o nivel: compra e poe em cima do deque
		if GarageDeckStack.buy_install(self, d):
			GarageStyle.pulse(_right, 0.35, 0.4)
			var tc: Control = shop.cards.get(String(d.id))
			GarageStyle.pulse(tc, 0.6, 0.45)
		return
	var pos: String = preview.pos_override if d != null and preview.part_id == String(d.id) else ""   # T-282: o que viu
	if shop.buy_install(d):
		if pos != "" and gs.owns(String(d.id)):
			gs.set_part_pos(String(d.id), pos)
		GarageStyle.pulse(_right, 0.35, 0.4)
		var c: Control = shop.cards.get(String(d.id))
		GarageStyle.pulse(c, 0.6, 0.45)


## Compatibilidade (T-171): COMPRAR E EQUIPAR da previa.
func _preview_buy_install() -> void:
	buy_install()


## Escolhe o modelo; se ainda nao foi comprado, compra (preco e Fama do BodyDef, T-218) ou avisa o que falta.
## T-500 (vagas ligadas): baú pago que esta em outro caminhao = comprar mais um (a cabine fica).
func pick_body(kind: String) -> void:
	if not gs.body_owned(kind) or FleetOps.needs_unit(gs, TruckUnits.BODY, kind):
		var why: String = gs.can_buy_body(kind)
		if why != "":
			flash(why)
			AudioBus.play_ui("ui_error")
			return
		_sel = kind
		gs.buy_body(kind)                           # tambem pinta na cor de fabrica do modelo (carga nova de fabrica)
		AudioBus.play_ui("ui_buy")
		flash(Tr.t("garage.body_bought"))
	AudioBus.play_ui("ui_select")
	_sel = kind
	if not gs.select_body(kind) and TruckFleet.on():   # T-273: a carga que sai guarda a montagem dela; a nova volta como estava
		flash(gs.refusal_reason("select_body", kind))   # T-500: baú pago em outro caminhao
		AudioBus.play_ui("ui_error")
	_refresh()


func pick_cab(kind: String) -> void:
	_sel = kind
	if FleetOps.needs_unit(gs, TruckUnits.CAB, kind):   # T-500: cabine paga em outro caminhao = comprar outra
		var why: String = gs.fleet_do("fleet_buy", "cab:" + kind)
		if why != "":
			flash(FleetOps.text(why))
			AudioBus.play_ui("ui_error")
		else:
			AudioBus.play_ui("ui_buy")
		_refresh()
		return
	AudioBus.play_ui("ui_select")
	if not gs.select_cab(kind) and TruckFleet.on():  # T-273: idem para a cabine
		flash(gs.refusal_reason("select_cab", kind))
		AudioBus.play_ui("ui_error")
	_refresh()


## Esc / B do controle durante a previa: volta ao equipado.
func _unhandled_input(event: InputEvent) -> void:
	if preview.active() and event.is_action_pressed("ui_cancel"):
		end_preview()
		get_viewport().set_input_as_handled()
