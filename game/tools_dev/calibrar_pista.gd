extends SceneTree
## T-370 / T-380: CALIBRAÇÃO DA PISTA (sem gráficos). Para cada fase (data/stages/): lê a duração da música (AudioStream.get_length()),
## calcula o tempo de referência (duração + margem, padrão 5 s) e acha quantos metros acrescentar ao fim da rota (ou cortar) para
## que o bot de referência (caminhão médio, comportamento neutro, o MESMO para todas as fases) leve esse tempo, com erro de ±2 s.
## Grava o resultado na fase (extra_length_m...: por FASE, o RouteDef compartilhado não muda), escreve docs/CALIBRACAO_PISTAS.md
## e a coluna duracao_s de tools/musicas.csv (lida do arquivo, nunca digitada).
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/calibrar_pista.gd -- [--only=id1,id2] [--dry]
## Tudo de uma vez depois de trocar músicas ("recalibrar tudo"): bash tools/recalibrar_tudo.sh

const DOC := "res://../docs/CALIBRACAO_PISTAS.md"
const CSV := "res://../tools/musicas.csv"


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
		print("CALIBRA %-4s música %s (%s) ref %s | rota %.2f km -> %.2f km (%+.0f m) | bot %s | erro %+.2f s | %d tentativas, %.1f s%s" % [
			s.id, s.music.get_file(), s.duration_text(), StageDef.mmss(float(res["ref_s"])), float(res["base_length_m"]) / 1000.0,
			float(res["length_m"]) / 1000.0, float(res["extra_m"]), StageDef.mmss(float(res["time_s"])), float(res["error_s"]),
			int(res["iterations"]), float(Time.get_ticks_msec() - t0) / 1000.0, "" if bool(res["ok"]) else "  FORA DA TOLERANCIA"])
		if not bool(res["ok"]):
			bad += 1
		if s.duration() < StageDef.MIN_OK_S or s.duration() > StageDef.MAX_OK_S:
			print("CALIBRA %s: AVISO duração %s fora de 2:30 a 6:00" % [s.id, s.duration_text()])
		if not dry:
			StageCalibrator.apply(s, res)
			var err: int = StageCatalog.save(s)
			if err != OK:
				push_error("não gravou a fase %s (erro %d)" % [s.id, err])
		rows.append({"stage": s, "res": res})
	if only.is_empty():
		_write_doc(rows)
		if not dry:
			_write_csv_durations()
	print("CALIBRA fim: %d fase(s), %d fora da tolerância%s" % [rows.size(), bad, " (modo --dry: nada gravado)" if dry else ""])
	quit(1 if bad > 0 else 0)


## tools/musicas.csv: preenche duracao_s (lida do arquivo pelo Godot) sem mexer nas outras colunas.
func _write_csv_durations() -> void:
	var path: String = ProjectSettings.globalize_path(CSV)
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var lines: PackedStringArray = f.get_as_text().replace("\r\n", "\n").split("\n")
	f.close()
	if lines.is_empty():
		return
	var head: PackedStringArray = lines[0].split(",")
	var i_id: int = head.find("fase")
	var i_dur: int = head.find("duracao_s")
	if i_id < 0 or i_dur < 0:
		return
	var out: PackedStringArray = [lines[0]]
	for k in range(1, lines.size()):
		var ln: String = lines[k]
		if ln.strip_edges() == "":
			continue
		var cols: Array = _csv_split(ln)
		var s: StageDef = StageCatalog.find(String(cols[i_id]))
		if s != null and s.has_music() and cols.size() > i_dur:
			cols[i_dur] = "%.2f" % s.duration()
		out.append(",".join(cols.map(func(c: Variant) -> String:
			var t: String = String(c)
			return "\"%s\"" % t.replace("\"", "\"\"") if t.contains(",") or t.contains("\"") else t)))
	var w: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	w.store_string("\n".join(out) + "\n")
	w.close()
	print("CALIBRA csv: ", path)


static func _csv_split(line: String) -> Array:
	var out: Array = []
	var cur: String = ""
	var q: bool = false
	var i: int = 0
	while i < line.length():
		var c: String = line[i]
		if q:
			if c == "\"" and i + 1 < line.length() and line[i + 1] == "\"":
				cur += "\""
				i += 1
			elif c == "\"":
				q = false
			else:
				cur += c
		elif c == "\"":
			q = true
		elif c == ",":
			out.append(cur)
			cur = ""
		else:
			cur += c
		i += 1
	out.append(cur)
	return out


func _write_doc(rows: Array[Dictionary]) -> void:
	var L: PackedStringArray = PackedStringArray()
	L.append("# Calibração das pistas (T-370, refeita na T-380)")
	L.append("")
	L.append("Cada fase dura a sua música **+ 5 s**. O bot de referência (caminhão médio, comportamento neutro, o mesmo para todas as fases) corre a pista na simulação sem gráficos; a ferramenta ajusta o comprimento (acrescenta ou corta trecho no FIM da rota, repetindo trechos simples da própria rota: as retas e a densidade de curvas são as dela, túneis, pontes e eventos não mudam de lugar) até o tempo dele bater o **tempo de referência = duração da música + margem (5 s)**, com erro de no máximo **±2 s**.")
	L.append("")
	L.append("A calibração é **por fase** (`extra_length_m` em `game/data/stages/fNN.tres`): a mesma rota serve a várias fases com músicas diferentes (montanha = f01, f04, f06, f09, f12) e o arquivo da rota (`game/data/routes/`) nunca é alterado.")
	L.append("")
	L.append("Gerado por `godot --headless --path game -s res://tools_dev/calibrar_pista.gd` (ou `bash tools/recalibrar_tudo.sh`). Não edite à mão: troque a música em `tools/musicas.csv` e rode de novo.")
	L.append("")
	L.append("| Fase | Música | Duração | Referência (música + 5 s) | Rota base (km) | Comprimento (km) | Acréscimo (m) | Tempo do bot | Erro |")
	L.append("|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		var s: StageDef = r["stage"]
		var res: Dictionary = r["res"]
		if res.is_empty():
			L.append("| %s | %s | — | — | — | — | — | — | sem música ou sem rota |" % [s.id, s.music.get_file() if s.music != "" else "—"])
			continue
		L.append("| %s | %s%s | %s (%.2f s) | %s | %.2f | %.2f | %+.0f | %s (%.2f s) | %+.2f s%s |" % [s.id, s.music.get_file(),
			" (provisória)" if s.music_provisional else "", s.duration_text(), s.duration(), StageDef.mmss(float(res["ref_s"])),
			float(res["base_length_m"]) / 1000.0, float(res["length_m"]) / 1000.0, float(res["extra_m"]), StageDef.mmss(float(res["time_s"])),
			float(res["time_s"]), float(res["error_s"]), "" if bool(res["ok"]) else " (fora de ±2 s)"])
	L.append("")
	L.append("## Quanto cada rota aguenta")
	L.append("")
	L.append("A rota não pode ficar menor do que depois do seu último túnel, ponte, trecho de 2 faixas ou evento fixo. Por isso cada rota tem uma duração mínima de música (o bot na rota cortada ao máximo, menos 5 s). Música mais curta que o mínimo não fecha em ±2 s (a ferramenta avisa); mais longa sempre fecha (acrescenta trecho no fim).")
	L.append("")
	L.append("| Rota | Comprimento natural (km) | Bot na rota natural | Comprimento mínimo (km) | Bot na rota mínima | Música mínima (bot − 5 s) |")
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
			StageDef.mmss(maxf(tm - StageDef.DEFAULT_MARGIN_S, 0.0))])
	L.append("")
	L.append("Aviso de duração: só quando a música fica fora de 2:30 a 6:00. Tempo limite da corrida de cada fase = tempo de referência × 1,25 (configuração da fase, `time_limit_mult`; não liga a nenhuma regra de economia).")
	var path: String = ProjectSettings.globalize_path(DOC)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("não abriu " + path)
		return
	f.store_string("\n".join(L) + "\n")
	f.close()
	print("CALIBRA doc: ", path)
