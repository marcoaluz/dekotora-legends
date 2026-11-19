extends SceneTree
## T-483: audit of the 7 boss voices. Writes the generated part of docs/AUDITORIA_VOZES_CHEFES.md (between the markers
## GERADO:INICIO / GERADO:FIM; the text around them is written by hand) and prints a summary.
##   godot --headless --path game -s res://tools_dev/audit_boss_voices_t483.gd            (writes the doc)
##   godot --headless --path game -s res://tools_dev/audit_boss_voices_t483.gd -- --print (only prints)
## Per boss: voice of the character and of the rival, each own line (text, file, import, APK, length, triggers, the 4
## moments: dialogue before / duel opening / race / victory and defeat screens), the simulated race of the 12 stages
## (tools_dev/boss_voice_sim_t483.gd) and the lists of item 3 (lines without trigger, loose files, names that do not
## match, boss voices leaking to common rivals or to the player).

const Sim := preload("res://tools_dev/boss_voice_sim_t483.gd")
const DOC := "res://../docs/AUDITORIA_VOZES_CHEFES.md"
const BEGIN := "<!-- GERADO:INICIO (tools_dev/audit_boss_voices_t483.gd) -->"
const END := "<!-- GERADO:FIM -->"
const BOSSES: Array[String] = ["daigo_tanaka", "reika_nakamura", "takeshi_mori", "ren_kurogane", "miyuki_kanzaki",
	"renji_kuroda", "daichi_shirogane"]
const PERSONAGENS := "res://../docs/Personagens/"
const EV_LABEL: Dictionary = {"entrada": "Entrada (curta)", "provocacao": "Provocação", "ultrapassar": "Ultrapassar",
	"ser_ultrapassado": "Ser ultrapassado", "batida": "Batida", "batida_transito": "Batida no trânsito",
	"vitoria": "Vitória dele", "derrota": "Derrota dele"}
const MUST_EV: Array[String] = ["entrada", "vitoria", "derrota"]

var _md: PackedStringArray = []
var _issues: Array[String] = []


func _initialize() -> void:
	var only_print: bool = "--print" in OS.get_cmdline_user_args()
	_build()
	var body: String = "\n".join(_md)
	if only_print:
		print(body)
	else:
		_write(body)
	print("AUDIT_T483 problemas=%d" % _issues.size())
	for i in _issues:
		print("AUDIT_T483 ", i)
	quit(0)


func _write(body: String) -> void:
	var path: String = ProjectSettings.globalize_path(DOC)
	var old: String = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	var a: int = old.find(BEGIN)
	var b: int = old.find(END)
	var txt: String
	if a >= 0 and b > a:
		txt = old.substr(0, a) + BEGIN + "\n\n" + body + "\n\n" + old.substr(b)
	else:
		txt = old + "\n" + BEGIN + "\n\n" + body + "\n\n" + END + "\n"
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	print("AUDIT_T483 gravado ", path)


func _p(s: String = "") -> void:
	_md.append(s)


func _stages_of(char_id: String) -> Array:
	var out: Array = []
	for st in CampaignDef.main().all_stages():
		var sd = st.stage_def()
		if sd != null and String(sd.character_id) == char_id:
			out.append(st)
	return out


func _build() -> void:
	_p("## 1. Registro: voz de cada chefe")
	_p()
	_p("| Chefe | Fases | `voice_id` do personagem | Voz do rival (`RivalDef.voice`) | Voz existe em `data/voices/` | `used_by` da voz | Falas próprias | Com arquivo |")
	_p("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for cid in BOSSES:
		var c = CharacterRegistry.find(cid)
		var vid: String = String(c.voice_id) if c != null else ""
		var rv = RivalCatalog.find(String(c.rival_id)) if c != null else null
		var v = VoiceBank.voice(vid)
		var stages: Array = _stages_of(cid)
		var st_ids: PackedStringArray = []
		for st in stages:
			st_ids.append(String(st.id))
			var info: Dictionary = Sim.stage_info(st)
			if String(info["voice"]) != vid:
				_issues.append("%s %s: a fase usa a voz %s, o personagem tem %s" % [cid, st.id, info["voice"], vid])
		var own_ids: Array[String] = VoiceBank.own_ids(vid)
		var with_file: int = 0
		for lid in own_ids:
			if VoiceBank.audio_path(vid, lid) != "":
				with_file += 1
		var rv_voice: String = String(rv.voice) if rv != null else "-"
		var used: String = ", ".join(v.used_by) if v != null else "-"
		if rv_voice != vid:
			_issues.append("%s: personagem %s x rival %s" % [cid, vid, rv_voice])
		if v == null or not cid in v.used_by:
			_issues.append("%s: used_by da voz %s nao lista o personagem" % [cid, vid])
		_p("| %s | %s | `%s` | `%s` %s | %s | %s | %d | %d %s |" % [c.display_name if c != null else cid, ", ".join(st_ids), vid,
			rv_voice, "✅" if rv_voice == vid else "❌", "✅ `%s/voz.tres` (uso %s)" % [vid, v.uso] if v != null else "❌",
			used, own_ids.size(), with_file, "✅" if with_file == own_ids.size() else "❌"])
	_p()
	for cid in BOSSES:
		_boss_lines(cid)
	_simulation()
	_item3()
	_missing_audio()


## Which dialogue moments of the boss's stages use each line: {line id: [labels]}.
func _moments(vid: String, stages: Array) -> Dictionary:
	var out: Dictionary = {}
	for st in stages:
		var ctx: String = CampaignVoice.context_of(st)
		for g in CampaignVoice.GROUPS:
			var lines: Array[Dictionary] = CampaignVoice.lines_of(st, g)
			var ids: Array[String] = CampaignVoice.dialogue(vid, lines, g, ctx)
			var where: String = {"intro": "antes", "outro_win": "vit", "reaction_win": "vit", "outro_lose": "der",
				"reaction_lose": "der"}[g]
			for lid in ids:
				if lid == "":
					continue
				if not out.has(lid):
					out[lid] = {}
				var key: String = "%s:%s" % [where, st.id]
				(out[lid] as Dictionary)[key] = true
	return out


func _boss_lines(cid: String) -> void:
	var c = CharacterRegistry.find(cid)
	var vid: String = String(c.voice_id)
	var stages: Array = _stages_of(cid)
	var mom: Dictionary = _moments(vid, stages)
	var contexts: Dictionary = {}
	for st in stages:
		contexts[String(Sim.stage_info(st)["context"])] = true
	_p("## 2.%d %s (`%s`)" % [BOSSES.find(cid) + 1, c.display_name, vid])
	_p()
	_p("Momentos: **Antes** = diálogo antes da fase (Campanha); **Abertura** = fala da entrada do duelo na corrida; **Corrida** = gatilhos durante a corrida; **Vitória**/**Derrota** = tela de resultado (reação) e diálogo de depois, do ponto de vista do JOGADOR (vitória do jogador = derrota do chefe). APK = `.import` + importado carrega + OGG de verdade (não ponteiro do LFS) + nenhum filtro dos presets Android/Windows tira.")
	_p()
	_p("| Fala | Situação | Japonês / legenda | Arquivo esperado | Existe | Importa | APK | Duração | Gatilho | Antes | Abertura | Corrida | Vitória | Derrota |")
	_p("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	var v = VoiceBank.voice(vid)
	for ol in VoiceBank.own(vid).lines:
		var lid: String = ol.id
		var path: String = VoiceBank.audio_path(vid, lid)
		var imp: Dictionary = _import_check(path)
		var dur: String = "%.2f s" % float(v.audio_durations[lid]) if v.audio_durations.has(lid) else "—"
		var trig: String = " ".join(ol.triggers) if not ol.triggers.is_empty() else "(abertura: %s)" % ol.situation
		var m: Dictionary = mom.get(lid, {})
		var antes: PackedStringArray = []
		var vit: PackedStringArray = []
		var der: PackedStringArray = []
		for k in m:
			var parts: PackedStringArray = String(k).split(":")
			match parts[0]:
				"antes":
					antes.append(parts[1])
				"vit":
					vit.append(parts[1])
				"der":
					der.append(parts[1])
		antes.sort()
		vit.sort()
		der.sort()
		var opening: String = "—"
		if ol.situation == "intro" and contexts.has(""):
			opening = "1º encontro"
		elif ol.situation in VoiceOwnLine.OPENING_ONLY and contexts.has(ol.situation):
			opening = "revanche" if ol.situation == "rematch" else "último chefe"
		elif ol.situation in VoiceOwnLine.OPENING_ONLY:
			opening = "❌ nenhuma fase"
			_issues.append("%s %s: abertura %s sem fase" % [vid, lid, ol.situation])
		var race: String = "✅" if not ol.triggers.is_empty() and not "duel_start" in ol.triggers else ("abertura" if "duel_start" in ol.triggers else "—")
		if path == "":
			_issues.append("%s %s: sem arquivo" % [vid, lid])
		_p("| `%s` | %s | %s<br>%s | `%s` | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |" % [lid, ol.situation, ol.ja, ol.pt,
			VoiceBank.file_name(vid, lid), "✅" if path != "" else "❌", "✅" if bool(imp["import"]) else "❌",
			"✅" if bool(imp["apk"]) else "❌", dur, trig, ", ".join(antes) if not antes.is_empty() else "—", opening, race,
			", ".join(vit) if not vit.is_empty() else "—", ", ".join(der) if not der.is_empty() else "—"])
		if not bool(imp["import"]) or not bool(imp["apk"]):
			_issues.append("%s %s: import=%s apk=%s %s" % [vid, lid, imp["import"], imp["apk"], imp["why"]])
	_p()


## The file the APK takes: .import -> .godot/imported/... that loads as audio; source is a real OGG; no export filter.
func _import_check(src: String) -> Dictionary:
	var out: Dictionary = {"import": false, "apk": false, "why": ""}
	if src == "":
		out["why"] = "sem arquivo"
		return out
	var cf := ConfigFile.new()
	if cf.load(src + ".import") != OK:
		out["why"] = "sem .import"
		return out
	var imported: String = String(cf.get_value("remap", "path", ""))
	var s: AudioStream = ResourceLoader.load(imported, "", ResourceLoader.CACHE_MODE_IGNORE) as AudioStream if FileAccess.file_exists(imported) else null
	out["import"] = s != null and s.get_length() > 0.3
	var real: bool = true
	if src.ends_with(".ogg"):
		var f: FileAccess = FileAccess.open(src, FileAccess.READ)
		real = f != null and f.get_buffer(4).get_string_from_ascii() == "OggS"
	var filtered: bool = false
	var presets := ConfigFile.new()
	presets.load("res://export_presets.cfg")
	var rel: String = src.trim_prefix("res://")
	for sec in presets.get_sections():
		if not sec.begins_with("preset.") or sec.contains("options") or String(presets.get_value(sec, "platform", "")) == "Linux":
			continue
		if String(presets.get_value(sec, "export_filter", "")) != "all_resources":
			filtered = true
		for pat in String(presets.get_value(sec, "exclude_filter", "")).split(",", false):
			if rel.match(pat.strip_edges()):
				filtered = true
	out["apk"] = bool(out["import"]) and real and not filtered
	out["why"] = "" if bool(out["apk"]) else ("ponteiro LFS" if not real else ("filtro de exportacao" if filtered else "nao carrega"))
	return out


func _cell(ev: String, r: Dictionary, mild: Dictionary) -> String:
	var pct: int = int(round(float(r["rate"]) * 100.0))
	if not (r["bad"] as Array).is_empty():
		return "❌ fala errada/sem arquivo (%s)" % ", ".join(r["bad"])
	if not bool(r["requested"]):
		return "❌ gatilho não pedido"
	if pct == 0:
		return "❌ 0%"
	var lines: String = ", ".join(r["lines"])
	if ev in MUST_EV:
		return ("✅ 100%% (%s)" % lines) if pct == 100 else ("⚠️ %d%% (%s)" % [pct, lines])
	if float(mild["rate"]) == 0.0:
		return "⚠️ %d%% (%s); com Falas fortes desligada: mudo" % [pct, lines]
	return "✅ %d%% (%s)" % [pct, lines]


func _simulation() -> void:
	_p("## 3. Corrida simulada (12 fases, chefe + jogador, eventos forçados)")
	_p()
	_p("`tools_dev/boss_voice_sim_t483.gd`: a mesma `VoiceDirector` da corrida, com o chefe (bot) e o jogador; cada evento forçado em %d sementes. A porcentagem é quantas vezes a fala do chefe saiu COM arquivo e da situação certa. Entrada, vitória e derrota têm de dar 100%%; nos outros gatilhos a porcentagem é a chance configurada (`voice_rules.tres` × `chatty` da voz), de propósito. Abertura cheia = fala do 1º encontro (`VoiceBank.opening_line`, tocada pela `VoiceRace`)." % Sim.SEEDS)
	_p()
	var head: String = "| Fase | Chefe | Contexto | Abertura cheia"
	var sep: String = "| --- | --- | --- | ---"
	for ev in Sim.EVENTS:
		head += " | " + String(EV_LABEL[ev])
		sep += " | ---"
	_p(head + " | Vitória 2 s depois de outra fala | Derrota 2 s depois de outra fala | Regra de 8 s no resto |")
	_p(sep + " | --- | --- | --- |")
	for st in CampaignDef.main().all_stages():
		var info: Dictionary = Sim.stage_info(st)
		var rv = info["rival"]
		var ctx: String = String(info["context"])
		var row: String = "| %s | %s | %s" % [st.id, rv.display_name if rv != null else "-", {"": "1º encontro", "rematch": "revanche", "final": "último chefe"}[ctx]]
		var op: Dictionary = Sim.opening(st)
		row += " | " + (("✅ 100%% (%s)" % ", ".join(op["lines"])) if float(op["rate"]) == 1.0 else ("❌ %d%%" % int(float(op["rate"]) * 100.0)))
		if float(op["rate"]) < 1.0:
			_issues.append("%s: abertura cheia %.0f%%" % [st.id, float(op["rate"]) * 100.0])
		for ev in Sim.EVENTS:
			var r: Dictionary = Sim.rate(st, ev, true)
			var mild: Dictionary = Sim.rate(st, ev, false)
			var cell: String = _cell(ev, r, mild)
			if cell.begins_with("❌") or (ev in MUST_EV and not cell.begins_with("✅")):
				_issues.append("%s %s: %s" % [st.id, ev, cell])
			row += " | " + cell
		for ev2 in ["vitoria", "derrota"]:
			var a: Dictionary = Sim.after_recent_line(st, ev2, 2.0)
			var ok: bool = String(a["said"]) != ""
			if not ok:
				_issues.append("%s %s cortada pela regra de 8 s" % [st.id, ev2])
			row += " | " + (("✅ %s (%.1f s)" % [a["said"], float(a["at"])]) if ok else "❌ cortada pela regra de 8 s")
		var kept: String = Sim.non_must_after_recent_line(st, 2.0)
		row += " | " + ("✅ calado" if kept == "" else "❌ falou %s" % kept)
		_p(row + " |")
	_p()
	_p("Prioridade sobre rival comum (corrida com o chefe e um rival comum `anego_f30` falando quando a corrida acaba):")
	_p()
	_p("| Fase | Vitória do chefe | Derrota do chefe |")
	_p("| --- | --- | --- |")
	for st in CampaignDef.main().all_stages():
		var cells: PackedStringArray = []
		for ev in ["vitoria", "derrota"]:
			var b: Dictionary = Sim.boss_over_common(st, ev)
			var ok: bool = String(b["boss_line"]) != "" and float(b["at"]) <= 0.05
			if not ok:
				_issues.append("%s %s: chefe nao passou na frente do rival comum (%s)" % [st.id, ev, b])
			cells.append(("✅ %s na hora" % b["boss_line"]) if ok else (("⚠️ %s depois de %.1f s" % [b["boss_line"], float(b["at"])]) if String(b["boss_line"]) != "" else "❌ cortada"))
		_p("| %s | %s | %s |" % [st.id, cells[0], cells[1]])
	_p()


func _item3() -> void:
	_p("## 4. Conferências do item 3")
	_p()
	# lines with a file but no trigger (and never used by a dialogue nor by an opening)
	var orphan: PackedStringArray = []
	var loose: PackedStringArray = []
	var names: PackedStringArray = []
	for cid in BOSSES:
		var c = CharacterRegistry.find(cid)
		var vid: String = String(c.voice_id)
		var stages: Array = _stages_of(cid)
		var mom: Dictionary = _moments(vid, stages)
		var contexts: Dictionary = {}
		for st in stages:
			contexts[String(Sim.stage_info(st)["context"])] = true
		var ids: Array[String] = VoiceBank.own_ids(vid)
		for ol in VoiceBank.own(vid).lines:
			var reach: bool = not ol.triggers.is_empty() or mom.has(ol.id) or contexts.has(ol.situation)
			if VoiceBank.audio_path(vid, ol.id) != "" and not reach:
				orphan.append("`%s` `%s`" % [vid, ol.id])
		var dir: String = VoiceBank.AUDIO_DIR + vid + "/"
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".import"):
				continue
			var stem: String = f.get_basename()
			var lid: String = stem.trim_prefix(vid + "_")
			if not lid in ids:
				loose.append("`%s%s`" % [dir.trim_prefix("res://"), f])
				for want in ids:
					if want.to_lower() == lid.to_lower() or want.to_lower().replace("_", "") == lid.to_lower().replace("_", "").replace(" ", ""):
						names.append("`%s` deveria ser `%s`" % [f, VoiceBank.file_name(vid, want).get_file()])
			if f != f.to_lower() or not f.is_valid_filename() or f.to_ascii_buffer().size() != f.to_utf8_buffer().size():
				names.append("`%s%s`: maiúscula, acento ou caractere estranho" % [dir.trim_prefix("res://"), f])
		var v = VoiceBank.voice(vid)
		var src: String = ProjectSettings.globalize_path(PERSONAGENS) + String(v.sample_path).get_base_dir().get_file() + "/voz/"
		if DirAccess.dir_exists_absolute(src):
			var have: Dictionary = {}
			for f2 in DirAccess.get_files_at(src):
				var stem2: String = f2.get_basename().split(" ")[0]
				have[stem2] = true
				if not stem2 in ids:
					loose.append("`docs/Personagens/%s/voz/%s` (mp3 de origem sem fala)" % [src.get_base_dir().get_base_dir().get_file(), f2])
				if stem2 != stem2.to_lower():
					names.append("`docs/Personagens/.../voz/%s`: maiúscula" % f2)
			for want2 in ids:
				if not have.has(want2):
					names.append("`%s`: falta o mp3 de origem `%s.mp3` em docs/Personagens" % [vid, want2])
	_p("- **Falas com arquivo mas sem gatilho** (nem gatilho de corrida, nem abertura de alguma fase, nem diálogo): %s" % (", ".join(orphan) if not orphan.is_empty() else "nenhuma ✅"))
	_p("- **Arquivos soltos nas pastas dos chefes** (sem fala ligada): %s" % (", ".join(loose) if not loose.is_empty() else "nenhum ✅ (as 7 pastas `game/assets/audio/voices/chefe_0N/` e as 7 `docs/Personagens/<chefe>/voz/` só têm arquivos de falas ligadas)"))
	_p("- **Nomes que não batem** (typo, maiúscula/minúscula, acento, mp3 de origem faltando): %s" % (", ".join(names) if not names.is_empty() else "nenhum ✅"))
	for x in orphan + loose + names:
		_issues.append("item3: " + x)
	# boss voices leaking
	var leaks: PackedStringArray = []
	for rv in RivalCatalog.all():
		if rv == null:
			continue
		var bv = VoiceBank.voice(String(rv.voice))
		if bv != null and bv.uso == "chefe" and not rv.boss:
			leaks.append("rival comum `%s` com voz de chefe `%s`" % [rv.id, rv.voice])
	for cid2 in CharacterRegistry.ids():
		var c2 = CharacterRegistry.find(cid2)
		var bv2 = VoiceBank.voice(String(c2.voice_id))
		if bv2 != null and bv2.uso == "chefe" and String(c2.role) != "boss":
			leaks.append("personagem `%s` (%s) com voz de chefe" % [cid2, c2.role])
	for vid2 in VoiceReady.ids():
		if VoiceBank.voice(vid2).uso != "jogador":
			leaks.append("voz `%s` na lista do jogador/bots" % vid2)
	for s in 300:
		for i in 6:
			var bv3: String = VoiceBank.bot_voice(s, i)
			if VoiceBank.voice(bv3).uso != "jogador" and not leaks.has("bot com " + bv3):
				leaks.append("bot com " + bv3)
	for vid3 in VoiceBank.ids_of("chefe"):
		if VoiceReady.selectable(vid3):
			leaks.append("voz de chefe `%s` escolhível pelo jogador" % vid3)
	var boss_by_voice: Dictionary = {}
	for rv2 in RivalCatalog.all():
		if rv2 != null and rv2.boss:
			if not boss_by_voice.has(rv2.voice):
				boss_by_voice[rv2.voice] = []
			(boss_by_voice[rv2.voice] as Array).append(String(rv2.id))
	var shared: PackedStringArray = []
	for k in boss_by_voice:
		if (boss_by_voice[k] as Array).size() > 1:
			shared.append("`%s` em %s" % [k, ", ".join(boss_by_voice[k])])
	_p("- **Voz de chefe em rival comum ou no jogador** (rivais, personagens, lista do jogador/cadastro/garagem, sorteio dos bots, servidor): %s" % (", ".join(leaks) if not leaks.is_empty() else "nenhuma ✅"))
	_p("- Mesma voz em mais de um RivalDef de chefe: %s" % (", ".join(shared) if not shared.is_empty() else "nenhuma"))
	for x2 in leaks:
		_issues.append("vazamento: " + x2)
	var dups: PackedStringArray = []
	for vid4 in VoiceBank.ids_of("chefe"):
		var txt: String = FileAccess.get_file_as_string("res://data/voices/%s/voz.tres" % vid4)
		var seen: Dictionary = {}
		for ln in txt.split("\n"):
			var key: String = ln.get_slice(" = ", 0)
			if ln.contains(" = ") and not ln.begins_with("\"") and not ln.begins_with("["):
				if seen.has(key):
					dups.append("`%s` `%s`" % [vid4, key])
				seen[key] = true
	_p("- **Campos repetidos nos `voz.tres` dos chefes** (o Godot fica com o último): %s" % (", ".join(dups) if not dups.is_empty() else "nenhum ✅"))
	for x3 in dups:
		_issues.append("voz.tres repetido: " + x3)
	_p()


func _missing_audio() -> void:
	_p("## 5. Falas ligadas sem arquivo (Gerar no ElevenLabs)")
	_p()
	var n: int = 0
	for vid in VoiceBank.ids_of("chefe"):
		var v = VoiceBank.voice(vid)
		for ol in VoiceBank.own(vid).lines:
			if VoiceBank.audio_path(vid, ol.id) == "":
				n += 1
				_p("- `%s` (ElevenLabs `%s`): `%s` → texto `%s` → salvar como `%s`" % [vid, v.elevenlabs_name, ol.id, ol.eleven_text, ol.file])
	if n == 0:
		_p("Nenhuma: as 131 falas próprias dos 7 chefes têm arquivo no jogo.")
	_p()
