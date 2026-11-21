extends Control
## T-466: prints of every DialogoDekotora of the game, the real code of each one, over a stand-in screen (a steel plate
## with keys, the way a screen of the game looks behind the shade). Opened by tools/capture_t466.sh:
##   godot --path game --resolution 960x540 res://tools_dev/dialogos_demo_t466.tscn -- --dlg-case=career --shot=ABS.png
## Cases: career, reset, preset, fuel, reward, picker, vip, retrato, kanji, info; T-489: shop_loja, shop_gemas,
## shop_kits, shop_passe, shop_vip, shop_vagas ("Em breve" of the shop) and shop_confirm. Works with --lang=en, --reduce-ui-fx.
## Uses a demo profile (user://demo_profile.json): the player's profile is never touched.

var case_id: String = "career"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dlg-case="):
			case_id = a.substr(11)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop()
	var gs: Node = get_node("/root/GameState")
	gs.save_path = "user://demo_profile.json"
	gs.new_profile()
	_open.call_deferred(gs)
	DebugShot.arm(self, 1.2)


func _backdrop() -> void:
	var bg := ColorRect.new()
	bg.color = KitPalette.NAVY
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 24
	row.offset_top = 24
	row.offset_right = -24
	row.offset_bottom = -24
	for i in 2:
		var p: MetalPlate = MetalPlate.make(KitPalette.STEEL_DARK, 6)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		p.add_child(v)
		var band: TitleBand = TitleBand.make()
		band.row.add_child(GoldText.make(Tr.t("menu.garage") if i == 0 else Tr.t("menu.options"), 22))
		v.add_child(band)
		for k in 4:
			var key: Keycap = Keycap.make(Tr.t("menu.back") if k == 3 else "%s %d" % [Tr.t("menu.campaign"), k + 1], "", Vector2(0, 44))
			key.focus_mode = Control.FOCUS_NONE
			v.add_child(key)


func _open(gs: Node) -> void:
	match case_id:
		"career":
			CareerConfirm.ask(self)
		"reset":
			OptionsPages.ask_reset(self)
		"preset":
			GaragePresets.ask_delete(self, "Exposição de Atami")
		"fuel":
			for i in 6:
				EcoGame.before_race(gs, "freight")
			EcoUi.fuel_notice(self, gs, func() -> void: pass)
		"reward":
			var parts: PackedStringArray = []
			for s in gs.campaign().all_stages():
				for pid in Array((s as CampaignStageDef).reward_parts()) + BossRewards.unlocked_by(s, gs.campaign()):
					if parts.size() < 2 and gs.part(String(pid)) != null and not parts.has(String(pid)):
						parts.append(String(pid))
			CampaignBriefing.reward_dialog(gs, {"money": 80000, "fame": 120, "part": ",".join(parts)}, self)
		"picker":
			ProtagonistPicker.ask(self)
		"vip":
			Dialogos.vip_em_breve("", {"pai": self})
		"retrato", "kanji":
			Dialogos.kanji_on = case_id == "kanji"
			var st: CampaignStageDef = gs.campaign().stage("f06")
			var line: String = Tr.t(String(st.intro[0].get("key", ""))) if st != null and not st.intro.is_empty() else "..."
			Dialogos.aviso(Tr.t("campaign.boss_n", [6]), line, Tr.t("menu.continue"), {"pai": self, "retrato": "daigo_tanaka",
				"fase": 6, "falante": RivalDef.shown_name(st.rival()) if st != null else "", "kanji": String.chr(0x9244), "icone": "road"})
		"info":
			Dialogos.aviso(Tr.t("eco.fuel"), Tr.t("eco.soon_hint"), "", {"pai": self, "icone": "gauge"})
		"shop_loja", "shop_gemas", "shop_kits", "shop_passe", "shop_vip", "shop_vagas":   # T-489: "Em breve" da loja
			ShopEntry.open(case_id.substr(5), self)
		"shop_confirm":                                # T-489: confirmacao de compra (ainda sem tela que a chame)
			ShopConfirm.ask({"title": "Cromado envolvente", "contents": ["Para-choque dianteiro Cromado envolvente (lendária)"],
				"gems": 450, "balance": 640}, self)
