class_name GarageDebug
extends RefCounted
## Argumentos de depuracao da garagem (capturas): --demo (monta um caminhao cheio de pecas; --noparts = sem pecas;
## --cab=<estilo>; --body=<modelo>; --parts=a,b), --damage, --decals, --lights=<padrao>, --hideui, --day,
## --top=<peca> (T-215: 2o nivel do deque), --view=<vista> (T-391: inside = ver por dentro), --interior-parts=all|hybrid|ids (T-391), --spin (rodas em movimento), --zoom=<z>, --tab=model|parts|mech|repair, --slot=<slot>,
## --deco=parts|paint|decals (secao da DECORACAO, T-177; T-340: lights saiu), --paint-filter=all|pinturas|wallpapers (T-266),
## --shot=ARQUIVO.png (depois de 6 s; --shot-pair = mais um quadro seguido), --preview=<peca> e
## --preview-paint=<#hex> (T-171: previa antes de comprar), --cat=<subcategoria> (T-271: body|cab|engine|turbo|...),
## --shot-size=WxH (T-271: janela sem borda exatamente desse tamanho, para o print sair com a resolucao certa),
## --t273=<passo> (T-273: GarageDebugT273, troca de cabine/carga e modelos salvos), --left-scroll=end|N e
## --right-scroll=end|N (T-338: rola a lista da esquerda / a ficha da direita antes do print), --part-mode=id:modo,...
## e --part-light=id:led|neon:luz,... (T-340: modo/cor das luzes de pecas do perfil de teste; so com --demo) e
## --shot-seq=N:ms (T-340: N prints com ms entre eles, ARQ_1.png ... ARQ_N.png: a onda do sequencial).
## O --demo grava em user://demo_profile.json, NUNCA no perfil real do jogador.

## T-272 etapa 3: sem as pecas que sairam do jogo (asa dourada, ornamentos, mural raios, lanternas, para-barro).
const DEMO_PARTS: Array[String] = ["fb_wrap_chrome", "visor_lamp_row", "deck_led_box", "skirt_neon_twin",
		"rb_chrome", "mural_ryu_nami", "hub_chrome", "grille_bars_led", "aux_round_lamps_pair", "rocket_led",
		"boxlight_dash_r", "boxlight_dash_l", "fender_extension", "rearpaint_hoo"]


## Aplica os argumentos na tela da garagem. Devolve {"tab": ..., "slot": ...} quando pedidos.
static func apply(screen: Node, gs: Node, stage: GarageStage, ui_layer: CanvasLayer) -> Dictionary:
	var out: Dictionary = {}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if "--demo" in args:
		Settings.dev_unlock = false                  # T-271: modo de teste do Marco desligado SO na memoria (prints iguais)
		gs.save_path = "user://demo_profile.json"
		gs.new_profile()
		gs.profile["money"] = 900000
		gs.profile["fame"] = 500
		if not ("--noparts" in args):                 # sem pecas: so o caminhao de fabrica (capturas da cabine)
			for id in DEMO_PARTS:
				var d: PartDef = gs.part(id)
				if d != null and gs.buy(d):
					gs.install(id)
	var won_boss: String = "boss_kanto_02" if "--boss-won" in args else ""   # T-337: perfil de teste que ja venceu o Chefe 1
	for a in args:                                    # T-397: --boss-won=<rival> (ex.: boss_punk = Reika Nakamura), todas as fases dele
		if a.begins_with("--boss-won="):
			won_boss = a.substr(11)
	if won_boss != "" and "--demo" in args:
		for s in CampaignDef.main().all_stages():
			if s.boss and String(s.rival_id) == won_boss:
				gs.pending_stage = s
				gs.apply_campaign_result({"outcome": "win", "position": 1, "time": 180.0})
				gs.campaign_outro = {}
	if "--retired-demo" in args and "--demo" in args:   # T-272 e3: perfil de teste com pecas que sairam (aviso do reembolso)
		for id in ["fb_gold_wing", "rear_lamp_cluster", "side_box_decor"]:
			gs.add_owned(gs.part(id))
		gs.profile["installed"]["front_bumper"] = "fb_gold_wing"
		var rf: int = int(gs.profile.get("retired_notice", 0))
		gs.migrate_profile()
		rf = int(gs.profile.get("retired_notice", 0)) - rf
		# o aviso de verdade aparece ao abrir (2,4 s); o print sai aos 6 s: repete o mesmo aviso antes do print
		screen.get_tree().create_timer(4.6).timeout.connect(func() -> void: screen.flash(Tr.t("garage.retired_refund", [Tr.yen(rf)])))
	for a in args:
		if a.begins_with("--fame=") and "--demo" in args:    # T-171: Fama baixa (cores travadas)
			gs.profile["fame"] = int(a.substr(7))
	if "--damage" in args:
		for id in gs.profile["owned"]:
			var d2: PartDef = gs.part(String(id))
			if d2.durability > 0.0:
				gs.profile["owned"][id]["dur"] = d2.durability * 0.4
		if gs.profile["owned"].has("rb_chrome"):
			gs.profile["owned"]["rb_chrome"]["broken"] = true
		gs.profile["systems"]["engine"] = 55.0
	for a in args:
		if a == "--decals":
			gs.profile["decals"] = [
				{"id": "kanji_bakusou", "slot": "side_l", "x": -0.5, "y": 0.0, "size": 0.5, "color": "#f5cc5a"},
				{"id": "estrela", "slot": "side_r", "x": 0.3, "y": 0.0, "size": 0.45, "color": "#ff2e88"},
				{"id": "raio", "slot": "rear", "x": 0.0, "y": 0.0, "size": 0.7, "color": "#21e6ff"},
				{"id": "sol", "slot": "cab", "x": 0.0, "y": 0.1, "size": 0.5, "color": "#ffffff"}]
			stage.refresh_truck()
		elif a.begins_with("--lights="):
			gs.profile["light_pattern"] = a.substr(9)
			stage.refresh_truck()
			stage.truck.set_light_pattern(a.substr(9))
		elif a == "--hideui":
			ui_layer.visible = false
		elif a == "--day":
			stage.set_daytime(true)
		elif a.begins_with("--view="):
			stage.focus_view(a.substr(7))
		elif a.begins_with("--cab=") and "--demo" in args:    # so com --demo (perfil de teste, nunca o real)
			stage.set_cab(a.substr(6))
		elif a.begins_with("--body=") and "--demo" in args:   # --body=canter (T-125)
			if not gs.body_owned(a.substr(7)):               # T-218: modelo pago: compra no perfil de teste (cor de fabrica)
				var keep: Dictionary = (gs.profile["installed"] as Dictionary).duplicate()
				gs.buy_body(a.substr(7))
				for slot in keep:                            # T-273: a compra comeca a carga de fabrica; a demo mantem as pecas
					if not (gs.profile["installed"] as Dictionary).has(slot):
						gs.profile["installed"][slot] = keep[slot]
			stage.set_body(a.substr(7))
		elif a.begins_with("--parts=") and "--demo" in args:  # --parts=kw_bumper,fumi_wing (T-126): compra e instala
			for pid in a.substr(8).split(","):
				var pd: PartDef = gs.part(pid)
				if pd != null and (gs.owns(pid) or gs.buy(pd)):
					gs.install(pid)
			stage.refresh_truck()
		elif a.begins_with("--inside-look="):                # T-391: --inside-look=GIRO,INCL (graus) na vista por dentro
			var yp: PackedStringArray = a.substr(14).split(",")
			screen.get_tree().create_timer(0.5).timeout.connect(func() -> void:
				stage.interior.yaw_deg = float(yp[0])
				stage.interior.pitch_deg = float(yp[1]) if yp.size() > 1 else 0.0)
		elif a.begins_with("--interior-parts=") and "--demo" in args:   # T-391: pecas de interior (fora da loja) so no perfil de teste
			var fit: Dictionary = InteriorParts.forced_from_args(PackedStringArray([a]))
			for slot in fit:
				gs.add_owned(gs.part(String(fit[slot])))
				gs.profile["installed"][slot] = String(fit[slot])
			stage.refresh_truck()
		elif (a.begins_with("--part-mode=") or a.begins_with("--part-light=")) and "--demo" in args:   # T-340
			for item in a.get_slice("=", 1).split(","):
				var q: PackedStringArray = item.split(":")
				if a.begins_with("--part-mode=") and q.size() == 2:
					gs.set_part_pattern(q[0], q[1])
				elif q.size() == 3:
					gs.set_part_light(q[0], q[1], q[2])
			stage.refresh_truck()
		elif a.begins_with("--top=") and "--demo" in args:    # T-215: --top=deck_led_box compra e poe no 2o nivel do deque
			var td: PartDef = gs.part(a.substr(6))
			if td != null and (gs.owns(String(td.id)) or gs.buy(td)):
				gs.install_top(String(td.id))
			stage.refresh_truck()
		elif a.begins_with("--zoom="):                      # aproxima a camera (capturas de detalhe)
			var z: float = float(a.substr(7))
			screen.get_tree().create_timer(1.0).timeout.connect(func() -> void: stage.set_zoom(z))   # depois do layout
		elif a.begins_with("--shot="):          # captura de tela depois de 6 s (camera assentada) e fecha
			var path: String = a.substr(7)
			screen.get_tree().create_timer(6.0).timeout.connect(func() -> void: _take_shot(screen, path))
		elif a.begins_with("--preview=") and screen.has_method("preview_part"):   # T-171: peca em previa
			out["tab"] = "parts"
			var pp: PartDef = gs.part(a.substr(10))
			if pp != null:
				out["slot"] = String(pp.slot)
				screen.preview_part(a.substr(10))
		elif a.begins_with("--preview-pos=") and screen.has_method("preview_part"):   # T-282: POR CIMA/POR BAIXO em previa
			var pid: String = screen.preview.part_id
			if pid != "":
				var pv: String = a.substr(14)
				screen.get_tree().create_timer(0.5).timeout.connect(func() -> void:
					if pv in CargoSign.POSITIONS:              # T-339: placa do teto da carga (frente/tras/as duas)
						GarageCargoSign.pick(screen, pid, pv)
					else:
						GarageRoofBox.pick(screen, pid, pv))
		elif a.begins_with("--preview-paint=") and screen.has_method("preview_paint"):   # cor travada so para ver
			out["tab"] = "parts"
			screen.preview_paint(a.substr(16))
		elif a.begins_with("--cat="):                       # T-271: subcategoria da aba
			out["cat"] = a.substr(6)
		elif a.begins_with("--sel="):                       # T-592: item escolhido na lista (ficha dele nas capturas)
			out["sel"] = a.substr(6)
		elif a == "--slot-list":                            # T-272 e3: lista de encaixes do lugar aberta (capturas)
			out["slot_list"] = true
		elif a.begins_with("--left-scroll=") or a.begins_with("--right-scroll="):   # T-338: rola a lista/ficha antes do print
			var side: String = "_left" if a.begins_with("--left") else "_sheet"   # T-592: o que rola na ficha
			var val: String = a.get_slice("=", 1)
			var px: int = 100000 if val == "end" else int(val)
			screen.get_tree().create_timer(4.0).timeout.connect(func() -> void:
				var sc: ScrollContainer = (screen.get(side) as Control).get_parent() as ScrollContainer
				if sc != null:
					sc.scroll_vertical = px)
		elif a.begins_with("--shot-size="):                 # T-271: janela sem borda do tamanho exato do print
			var wh: PackedStringArray = a.substr(12).split("x")
			var win: Window = screen.get_window()
			win.borderless = true
			var want := Vector2i(int(wh[0]), int(wh[1]))
			screen.get_tree().create_timer(0.3).timeout.connect(func() -> void:
				win.position = Vector2i.ZERO
				win.size = want)
		elif a.begins_with("--tab="):
			out["tab"] = a.substr(6)
		elif a == "--perf-flags" and "--demo" in args:     # T-600: Oficina ligada so nesta captura (vale tambem na demo, que ignora --eco=)
			var pf: EconomyFlags = EconomyFlags.current().duplicate() as EconomyFlags
			pf.progressao_desempenho = true
			pf.progressao_travas_campanha = true
			EconomyFlags.use_for_tests(pf)
		elif a.begins_with("--perf=") and "--demo" in args:   # T-600: niveis da Oficina no perfil de teste ("tires:2,engine:3")
			for kv in a.substr(7).split(",", false):
				var pr: PackedStringArray = kv.split(":")
				if pr.size() == 2 and PerfCatalog.is_category(pr[0]):
					PerfProfile.set_level(gs.profile, pr[0], int(pr[1]))
		elif a.begins_with("--perf-money=") and "--demo" in args:   # T-600: dinheiro do perfil de teste (MELHORAR aceso)
			gs.profile["money"] = int(a.substr(13))
		elif a.begins_with("--perf-won=") and "--demo" in args:   # T-600: fases vencidas (destrava N3/N4/N5: "f03,f06")
			for sid in a.substr(11).split(",", false):
				var st: CampaignStageDef = CampaignDef.main().stage(sid)
				if st != null:
					CampaignProgress.record(gs.profile, st, {"outcome": "win", "position": 1, "time": 230.0})
		elif a.begins_with("--deco="):                     # T-177: secao da DECORACAO (parts|paint|lights|decals)
			out["tab"] = "parts"
			out["deco"] = a.substr(7)
		elif a.begins_with("--paint-filter="):             # T-266: seletor de pintura em all|pinturas|wallpapers
			GarageShop.paint_filter = a.substr(15)
		elif a.begins_with("--t273=") and "--demo" in args:   # T-273: troca de cabine/carga e modelos salvos (capturas)
			out.merge(GarageDebugT273.run(a.substr(7), gs, stage), true)
		elif a.begins_with("--t493=") and "--demo" in args:   # T-493: vagas de caminhao (com --shop=vagas_caminhao)
			out.merge(GarageDebugT493.run(a.substr(7), gs), true)
		elif a.begins_with("--t500=") and "--demo" in args:   # T-500: cabine + bau, editar qualquer caminhao, mecanica por caminhao
			out.merge(GarageDebugT500.run(a.substr(7), gs), true)
		elif a.begins_with("--t496=") and "--demo" in args:   # T-496: VIP (tela, oficina, modelos, modo foto; --shop=vip)
			out.merge(GarageDebugT496.run(a.substr(7), gs, screen), true)
		elif a.begins_with("--t506=") and "--demo" in args:   # T-506: sons de motor "comprados[,..][:cartao]" (o 1o fica em uso)
			out.merge(_t506(a.substr(7), gs), true)
		elif a.begins_with("--vip=") and "--demo" in args:    # T-496: VIP de teste ligado/encerrado (loja falsa)
			VipUi.apply_debug_args(gs)
		elif a.begins_with("--slot="):
			out["tab"] = "parts"
			out["slot"] = a.substr(7)
			stage.focus_slot(a.substr(7))
	if "--spin" in args:                            # rodas em movimento (depois da vista: trocar de vista desliga)
		stage.set_wheel_spin(true)
	return out


static func _take_shot(screen: Node, path: String) -> void:
	await RenderingServer.frame_post_draw
	screen.get_viewport().get_texture().get_image().save_png(path)
	print("CAPTURA: ", path)
	for a in OS.get_cmdline_user_args():                # T-340: sequencia de prints espacados (onda do sequencial)
		if a.begins_with("--shot-seq="):
			var nm: PackedStringArray = a.substr(11).split(":")
			for k in range(1, int(nm[0]) + 1):
				var pk: String = "%s_%d.png" % [path.get_basename(), k]
				screen.get_viewport().get_texture().get_image().save_png(pk)
				print("CAPTURA: ", pk)
				await screen.get_tree().create_timer(float(nm[1]) / 1000.0).timeout
				await RenderingServer.frame_post_draw
	if "--shot-pair" in OS.get_cmdline_user_args():     # T-133: mais um quadro seguido (rodas girando)
		await RenderingServer.frame_post_draw
		var p2: String = path.get_basename() + "_2.png"
		screen.get_viewport().get_texture().get_image().save_png(p2)
		print("CAPTURA: ", p2)
	screen.get_tree().quit()


## T-506: perfil de teste com sons de motor comprados ("flat_quad,jac:americana" = compra os dois, usa o 1o e abre a
## ficha da americana). Abre MECANICA > SOM.
static func _t506(v: String, gs: Node) -> Dictionary:
	var parts: PackedStringArray = v.split(":")
	var owned: PackedStringArray = parts[0].split(",", false)
	gs.profile["money"] = maxi(int(gs.profile.get("money", 0)), 900000)   # sobra para o COMPRAR aparecer aceso
	for id in owned:
		EngineSoundShop.buy_yen(gs, id)
	if not owned.is_empty():
		EngineSoundShop.equip(gs, owned[0])
	var out: Dictionary = {"tab": "mech", "cat": "sound"}
	if parts.size() > 1:
		out["sel"] = GarageSounds.card_id(parts[1] if parts[1] != "standard" else "")
	return out
