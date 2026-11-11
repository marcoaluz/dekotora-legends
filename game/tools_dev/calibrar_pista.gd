extends SceneTree
## T-370: CALIBRAÇÃO DA PISTA (sem gráficos). Para cada fase (data/stages/): lê a duração da música, calcula o tempo de referência
## (duração - margem) e acha quantos metros acrescentar ao fim da rota (ou cortar) para que o bot de referência (caminhão médio,
## comportamento neutro, o mesmo para todas as fases) leve esse tempo, com erro de +-3%. Grava o resultado na fase
## (extra_length_m...) e escreve docs/CALIBRACAO_PISTAS.md.
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/calibrar_pista.gd -- [--only=id1,id2] [--dry]
## Tudo de uma vez depois de trocar músicas: bash tools/recalibrar_tudo.sh

const DOC := "res://../docs/CALIBRACAO_PISTAS.md"


func _initialize() -> void:
	var only: PackedStringArray = PackedStringArray()
	var dry: bool = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7).split(",")
		elif a == "--dry":
			dry = true
	StageDef.clear_cache()
	var rows: Array[Dictionary] = []
	var bad: int = 0
	for s in StageCatalog.all():
		if not only.is_empty() and not only.has(String(s.id)):
			continue
		if not s.has_music() or s.route() == null:
			print("CALIBRA %s: sem música ou sem rota, pulada" % s.id)
			rows.append({"stage": s, "res": {}})
			bad += 1
			continue
		var t0: int = Time.get_ticks_msec()
		var res: Dictionary = StageCalibrator.calibrate(s)
		print("CALIBRA %-18s música %s (%s) ref %s | rota %.2f km -> %.2f km (%+.0f m) | bot %s | erro %+.1f%% | %d tentativas, %.1f s%s" % [
			s.id, s.music.get_file(), s.duration_text(), StageDef.mmss(float(res["ref_s"])), float(res["base_length_m"]) / 1000.0,
			float(res["length_m"]) / 1000.0, float(res["extra_m"]), StageDef.mmss(float(res["time_s"])), float(res["error"]) * 100.0,
			int(res["iterations"]), float(Time.get_ticks_msec() - t0) / 1000.0, "" if bool(res["ok"]) else "  FORA DA TOLERANCIA"])
		if not bool(res["ok"]):
			bad += 1
		if not dry:
			StageCalibrator.apply(s, res)
			var err: int = StageCatalog.save(s)
			if err != OK:
				push_error("não gravou a fase %s (erro %d)" % [s.id, err])
		rows.append({"stage": s, "res": res})
	if only.is_empty():
		_write_doc(rows)
	print("CALIBRA fim: %d fase(s), %d fora da tolerância%s" % [rows.size(), bad, " (modo --dry: nada gravado)" if dry else ""])
	quit(1 if bad > 0 else 0)


func _write_doc(rows: Array[Dictionary]) -> void:
	var L: PackedStringArray = PackedStringArray()
	L.append("# Calibração das pistas (T-370)")
	L.append("")
	L.append("Cada fase dura o mesmo que a sua música. O bot de referência (caminhão médio, comportamento neutro, o mesmo para todas as fases) corre a pista na simulação sem gráficos; a ferramenta ajusta o comprimento (acrescenta ou corta trecho no FIM da rota, repetindo trechos simples dela) até o tempo dele bater o **tempo de referência = duração da música − margem (12 s)**, com erro de no máximo ±3%.")
	L.append("")
	L.append("Gerado por `godot --headless --path game -s res://tools_dev/calibrar_pista.gd` (ou `bash tools/recalibrar_tudo.sh`). Não edite à mão: troque a música em `tools/musicas.csv` e rode de novo.")
	L.append("")
	L.append("| Fase | Música | Duração | Referência | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |")
	L.append("|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		var s: StageDef = r["stage"]
		var res: Dictionary = r["res"]
		if res.is_empty():
			L.append("| %s | %s | — | — | — | — | — | — | sem música ou sem rota |" % [s.id, s.music.get_file() if s.music != "" else "—"])
			continue
		L.append("| %s | %s | %s | %s | %.2f | %.2f | %+.0f | %s | %+.1f%%%s |" % [s.id, s.music.get_file(), s.duration_text(),
			StageDef.mmss(float(res["ref_s"])), float(res["base_length_m"]) / 1000.0, float(res["length_m"]) / 1000.0, float(res["extra_m"]),
			StageDef.mmss(float(res["time_s"])), float(res["error"]) * 100.0, "" if bool(res["ok"]) else " (fora de ±3%)"])
	L.append("")
	L.append("## Quanto cada rota aguenta")
	L.append("")
	L.append("A rota não pode ficar menor do que depois do seu último túnel, ponte, trecho de 2 faixas ou evento fixo. Por isso cada rota tem uma duração mínima de música (o bot de referência na rota cortada ao máximo) e uma natural (a rota como está). Música MAIS CURTA que o mínimo não fecha dentro de ±3% (a ferramenta avisa); mais longa sempre fecha (acrescenta trecho no fim).")
	L.append("")
	L.append("| Rota | Comprimento natural (km) | Bot na rota natural | Comprimento mínimo (km) | Bot na rota mínima | Música mínima (bot + 12 s) |")
	L.append("|---|---|---|---|---|---|")
	var seen: Dictionary = {}
	for r in rows:
		var rt: RouteDef = (r["stage"] as StageDef).route()
		if rt == null or seen.has(String(rt.id)):
			continue
		seen[String(rt.id)] = true
		var tn: float = ReferenceBot.time_for(rt)
		var mn: float = RouteStretch.min_length(rt)
		var tm: float = ReferenceBot.time_for(RouteStretch.extended(rt, mn - rt.length_m()))
		L.append("| %s | %.2f | %s | %.2f | %s | %s |" % [rt.id, rt.length_m() / 1000.0, StageDef.mmss(tn), mn / 1000.0, StageDef.mmss(tm),
			StageDef.mmss(tm + StageDef.DEFAULT_MARGIN_S)])
	L.append("")
	L.append("Tempo limite da corrida de cada fase = tempo de referência × 1,25 (configuração da fase, `time_limit_mult`; não liga a nenhuma regra de economia).")
	var path: String = ProjectSettings.globalize_path(DOC)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("não abriu " + path)
		return
	f.store_string("\n".join(L) + "\n")
	f.close()
	print("CALIBRA doc: ", path)
