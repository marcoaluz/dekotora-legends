class_name RivalReport
extends RefCounted
## T-314 (editor only): "Congelar rivais". Checks every rival (RivalValidator) and writes docs/REPORT_RIVAIS.md: the
## rivals, which levels are ready, the numbers of each level (mass, torque, 0-100, destaque), the warnings of the level
## ladder and the link with the campaign. After that the editor can leave the build (export_presets.cfg already
## excludes it); the data stays.

const DOC := "../docs/REPORT_RIVAIS.md"            # relative to the game folder (res://)


static func default_path() -> String:
	return ProjectSettings.globalize_path("res://").path_join(DOC).simplify_path()


## Where each rival appears in the campaign: [{"stage": id, "chapter": n, "number": n, "boss": bool, "route": id}].
static func stages_of(id: String) -> Array:
	var out: Array = []
	var c: CampaignDef = CampaignDef.main()
	if c == null:
		return out
	for ch in c.chapters:
		for st in ch.stages:
			var rv: RivalDef = st.rival()
			if rv != null and String(rv.id) == id:
				out.append({"stage": String(st.id), "chapter": ch.number, "number": st.number, "boss": st.boss, "route": String(st.route_id)})
	return out


## Checks everything. {"total", "ready_rivals", "levels_ready", "problems": [texts], "rows": [...]}
static func check_all() -> Dictionary:
	var rows: Array = []
	var problems: Array = []
	var ready_rivals: int = 0
	var levels_ready: int = 0
	var levels_total: int = 0                                     # T-394: a single-level rival counts 1, not 2
	for rv in RivalCatalog.all():
		var id: String = String(rv.id)
		levels_total += rv.level_count()
		var levels: Array = []
		var stats: Dictionary = {}
		var all_ready: bool = true
		for n in range(1, rv.level_count() + 1):              # T-380: single level = only Level 1
			var lv: RivalLevelDef = RivalCatalog.level(id, n)
			var st: String = RivalValidator.status(lv)
			var iss: Array = RivalValidator.issues(lv)
			if st == RivalValidator.READY:
				levels_ready += 1
			else:
				all_ready = false
			if st == RivalValidator.EMPTY:
				problems.append(Tr.t("creator.report.empty_level", [RivalDef.shown_name(rv), n]))
			for i in iss:
				problems.append("%s · %s %d: %s" % [RivalDef.shown_name(rv), Tr.t("creator.level"), n, RivalValidator.text(i)])
			stats[n] = RivalTruck.stats(lv)
			levels.append({"n": n, "status": st, "stats": stats[n], "issues": iss.size()})
		var warns: Array = RivalTruck.ladder_warnings(stats) if rv.level_count() >= 2 else []
		for w in warns:
			problems.append(Tr.t("creator.warn." + String(w["what"]), [RivalDef.shown_name(rv), int(w["level"]), int(w["level"]) - 1]))
		if all_ready:
			ready_rivals += 1
		rows.append({"rival": rv, "levels": levels, "warnings": warns, "stages": stages_of(id)})
	return {"total": rows.size(), "ready_rivals": ready_rivals, "levels_ready": levels_ready, "levels_total": levels_total,
		"problems": problems, "rows": rows}


## Text of the report (Markdown, pt-BR).
static func markdown(r: Dictionary, date: String) -> String:
	var md: PackedStringArray = []
	md.append("# REPORT_RIVAIS — rivais congelados (T-314)")
	md.append("")
	md.append("Gerado pelo editor de rivais (\"Congelar rivais\") em %s. Fonte: `game/data/rivals/<id>/` (rival.tres + nivel_1.tres + nivel_2.tres)." % date)
	md.append("Regra de aparição (T-375): 1º encontro = Nível 1; do 2º em diante = Nível 2. A fase pode forçar o nível: fases 1 a 5 = Nível 1, 6 a 10 = Nível 2, 11 e 12 = nível único (Renji Kuroda e Daichi Shirogane têm 1 só caminhão, já no nível final; T-380). O contador de encontros fica no save (`rival_encounters`).")
	md.append("")
	md.append("- Rivais: **%d** · com todos os níveis prontos: **%d** · níveis prontos: **%d de %d** (rival de nível único conta 1)" % [int(r["total"]),
		int(r["ready_rivals"]), int(r["levels_ready"]), int(r.get("levels_total", int(r["total"]) * RivalCatalog.LEVELS))])
	md.append("- Problemas: **%d**" % (r["problems"] as Array).size())
	md.append("")
	md.append("## Rivais")
	md.append("")
	var ncols: PackedStringArray = []
	var nsep: PackedStringArray = []
	for n in range(1, RivalCatalog.LEVELS + 1):
		ncols.append("N%d" % n)
		nsep.append("---")
	md.append("| Pos. | Rival | Id | Chefe | Dificuldade | Voz | Campanha | %s |" % " | ".join(ncols))
	md.append("| --- | --- | --- | --- | --- | --- | --- | %s |" % " | ".join(nsep))
	for row in r["rows"]:
		var rv: RivalDef = row["rival"]
		var where: PackedStringArray = []
		for s in row["stages"]:
			where.append("cap. %d etapa %d%s (`%s`)" % [int(s["chapter"]), int(s["number"]), " chefe" if bool(s["boss"]) else "", String(s["stage"])])
		var forced: PackedStringArray = []
		for k in rv.stage_levels:
			forced.append("`%s` = N%d" % [String(k), int(rv.stage_levels[k])])
		var camp: String = ", ".join(where) if not where.is_empty() else ("planejado `%s`" % rv.planned_stage if rv.planned_stage != "" else "—")
		if not forced.is_empty():
			camp += " · forçado: " + ", ".join(forced)
		var st: PackedStringArray = []
		for lv in row["levels"]:
			st.append(_status_word(String(lv["status"])))
		while st.size() < RivalCatalog.LEVELS:
			st.append("nível único")                       # T-380: the rival has only one truck
		var vtxt: String = rv.voice if rv.voice != "" else "sorteio"
		if VoiceBank.voice(rv.voice) != null and VoiceBank.voice(rv.voice).uso == "jogador" and rv.voice != "":
			vtxt += " (provisória)"                    # T-375: player voice until Marco says which voice is whose
		md.append("| %d | %s | `%s` | %s | %s | %s | %s | %s |" % [rv.slot, RivalDef.shown_name(rv), String(rv.id),
			("sim (chefe %d)" % rv.boss_rank) if rv.boss else "não", ["fácil", "normal", "difícil"][clampi(rv.difficulty, 0, 2)],
			vtxt, camp, " | ".join(st)])
	md.append("")
	md.append("## Poder de cada nível")
	md.append("")
	md.append("| Rival | Nível | Status | Modelo | Peças | Massa (t) | Torque (N·m) | 0–100 (s) | Destaque |")
	md.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	for row in r["rows"]:
		var rv2: RivalDef = row["rival"]
		for lv in row["levels"]:
			var s2: Dictionary = lv["stats"]
			var def: RivalLevelDef = RivalCatalog.level(String(rv2.id), int(lv["n"]))
			var model: String = "—" if def == null or def.is_empty() else "%s + %s" % [def.body, def.cab if def.cab != "" else "padrão"]
			md.append("| %s | %d | %s | %s | %d | %s | %s | %s | %d |" % [RivalDef.shown_name(rv2), int(lv["n"]), _status_word(String(lv["status"])), model,
				int(s2["parts"]), _num(float(s2["mass"]) / 1000.0, 1), _num(float(s2["torque"]), 0), _num(float(s2["zero100"]), 1), int(s2["destaque"])])
	md.append("")
	md.append_array(RivalMigration.report_lines())     # T-375: what the 3 -> 2 migration left out
	md.append("## Problemas e avisos")
	md.append("")
	if (r["problems"] as Array).is_empty():
		md.append("Nenhum: todos os rivais estão prontos.")
	for p in r["problems"]:
		md.append("- " + String(p))
	md.append("")
	md.append("Depois de congelar, o editor pode sair do build (já fica fora dos presets Android/Windows); os dados ficam. Ver `docs/EDITOR_RIVAIS.md`.")
	return "\n".join(md) + "\n"


static func _status_word(s: String) -> String:
	return {"ready": "pronto", "incomplete": "incompleto", "empty": "vazio"}.get(s, s)


static func _num(v: float, dec: int) -> String:
	return (("%." + str(dec) + "f") % v).replace(".", ",") if v > 0.0 else "—"


## Writes the report. {"ok", "path", "result"}
static func freeze(path: String = default_path()) -> Dictionary:
	var r: Dictionary = check_all()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "path": path, "result": r}
	f.store_string(markdown(r, Time.get_datetime_string_from_system(false, true)))
	f.close()
	return {"ok": true, "path": path, "result": r}
