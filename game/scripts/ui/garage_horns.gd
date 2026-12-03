class_name GarageHorns
extends RefCounted
## Garage, MECHANICS tab (T-173): horn choice (free, sound only) and the "LISTEN" previews of engine/turbo/exhaust.
## Kept out of GarageShop so the shop file stays small; the layout only adds a section at the end of the tab.


## Engine rev of the current truck with `changes` ({"engine"|"turbo"|"exhaust": id}) applied.
static func preview_engine(gs: Node, changes: Dictionary) -> void:
	var desc: Dictionary = {"engine": gs.effective_mech("engine"), "turbo": gs.effective_mech("turbo"), "exhaust": String(gs.profile["exhaust"]),   # T-600
		"parts": [{"id": gs.installed_id(ExhaustSound.OUTLET_SLOT)}],      # T-347: o escapamento alto montado tambem soa
		"body": String(gs.profile.get("body", "")),                         # o Canter tem o motor leve dele
		"engine_sound": EngineSoundShop.playing(gs.profile, gs.dev_unlock())}   # T-506: som comprado do caminhao em edicao
	desc.merge(changes, true)
	SoundPreview.engine(gs.get_node("/root/AudioBus"), EngineSounds.from_descriptor(desc, EngineSounds.player_legacy()))


## Row: the card's main button (expands) + a small LISTEN button.
static func with_listen(main: Button, on_listen: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(main)
	var lb: Button = GarageShop.small_button(Tr.t("garage.listen"), 86)
	lb.pressed.connect(on_listen)
	row.add_child(lb)
	return row


## HORN section: one button per horn; pressing it picks the horn and plays it.
static func build(box: VBoxContainer, gs: Node) -> void:
	box.add_child(GarageKit.engraved(Tr.t("garage.horn_title"), "bolt", 12))
	box.add_child(GarageShop.wl(Tr.t("garage.horn_hint"), 12, UiTheme.TEXT_DIM))
	var cur: String = String(gs.profile.get("horn", HornCatalog.AUTO))
	if not HornCatalog.is_valid(cur):
		cur = HornCatalog.AUTO
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	var ids: Array[String] = [HornCatalog.AUTO]
	ids.append_array(HornCatalog.IDS)
	for id in ids:
		var on: bool = id == cur
		var b: Button = GarageKeys.choice(Tr.t(HornCatalog.label_key(id)), on, 0.0, 36)   # lampada acesa = a buzina atual
		b.name = "Horn_" + id
		b.pressed.connect(func() -> void:
			if not on:
				gs.set_horn(id)
			SoundPreview.horn(gs.get_node("/root/AudioBus"), gs.installed_horn()))
		grid.add_child(b)
	GarageVoices.build(box, gs)                    # T-276: voz do jogador (botao de voz na corrida)
