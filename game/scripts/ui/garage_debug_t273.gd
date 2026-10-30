class_name GarageDebugT273
extends RefCounted
## Depuracao/capturas da T-273 (so com --demo, perfil de teste): `--t273=<passo>` faz a sequencia com as mesmas
## funcoes do jogo (GameState.select_cab/select_body/save_preset/load_preset/set_paint) e abre a tela no lugar certo.
## Passos: cab_chata, cab_jac, cab_back, body_leve, body_back, paint2, preset_list, preset_load.
## Script dos prints: tools/capture_t273.sh.


static func run(step: String, gs: Node, stage: GarageStage) -> Dictionary:
	var out: Dictionary = {"tab": "model", "cat": "cab"}
	gs.set_paint("cab", "#1d3f8a")                   # cabine azul e carga vermelha: da para ver o que e de quem
	gs.set_paint("body", "#c8202f")
	match step:
		"cab_chata":
			pass
		"cab_jac":
			gs.select_cab("jac")
		"cab_back":
			gs.select_cab("jac")
			gs.select_cab("chata")
		"body_leve":
			gs.select_body("leve")
			out["cat"] = "body"
		"body_back":
			gs.select_body("leve")
			gs.select_body("base")
			out["cat"] = "body"
		"paint2":
			out = {"tab": "parts", "deco": "paint"}
		"preset_list", "preset_load":
			gs.save_preset("cab", "Exposição")
			gs.save_preset("body", "Baú de festa")
			gs.select_cab("jac")
			GaragePresets.kind = "cab"
			out = {"tab": "model", "cat": "saved", "sel": GaragePresets.sel_id("cab", "Exposição")}
			if step == "preset_load":
				gs.sell("front_crest_ornament")          # uma peca vendida: aparece em "O que falta"
				gs.load_preset("cab", "Exposição")
	stage.refresh_truck()
	return out
