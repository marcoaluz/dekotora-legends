extends SceneTree
## T-600: final table of the workshop (levels, prices, gains) measured with the GAME code (PerfApply + PerfStats), for
## docs/PROGRESSAO.md section 13 and docs/BALANCEAMENTO.md. Each line changes only one category (the others N1); "tudo" = every category at N.
## Usage: godot --headless --path game -s res://tools_dev/perf_table_t600.gd [-- --out=ABS.md]

func _initialize() -> void:
	var out_path: String = ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.substr(6)
	var desc: Dictionary = TruckConfig.bot_descriptor(3, "base", CabCatalog.DEFAULT)
	desc["body"] = "base"
	var lines: PackedStringArray = ["| Categoria | Nível | Nome | Preço base (.tres) | Preço com a curva nova (×4) | Trava | 0–100 | 60–120 | 100–0 | Aderência | Curva fechada | Dano |",
		"| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
	var cats: Array = Array(PerfCatalog.categories()) + ["tudo"]
	for c in cats:
		for n in range(1, PerfCatalog.data_max() + 1):
			var lv: Dictionary = PerfCatalog.uniform(1)
			if c == "tudo":
				lv = PerfCatalog.uniform(n)
			else:
				lv[c] = n
			var d: Dictionary = desc.duplicate(true)
			d["perf"] = lv
			var s: Dictionary = PerfStats.measure(d)
			var def: PerfLevelDef = PerfCatalog.level_def(String(c), n) if c != "tudo" else null
			var base: int = def.price if def != null else 0
			lines.append("| %s | N%d | %s | %s | %s | %s | %.1f s | %.1f s | %.1f m | %d%% | %d km/h | %d%% |" % [
				String(c), n, Tr.t(def.name_key) if def != null else "-", str(base) if def != null else "-",
				str(Economy.mech_price(base, load("res://data/economy/params.tres") as EconomyParams)) if def != null else "-",
				def.lock_stage if def != null and def.lock_stage != "" else "-",
				float(s["zero100"]), float(s["r60_120"]), float(s["brake_m"]), roundi(float(s["grip"]) * 100.0),
				roundi(float(s["curve_kmh"])), roundi(float(s["damage_pct"]))])
	var txt: String = "\n".join(lines) + "\n"
	print(txt)
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(txt)
		f.close()
	quit(0)
