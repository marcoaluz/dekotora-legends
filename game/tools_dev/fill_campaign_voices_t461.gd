extends SceneTree
## T-461: writes in data/campaign/fNN.tres the audio line of every rival line of the dialogues (intro, outro_win,
## outro_lose, reaction_win, reaction_lose): a line of the stage boss's OWN voice (intro_1, taunt_2, lose_1...) for the
## mood of the moment (CampaignVoice.situations), never repeating inside one dialogue while there are others. The old
## ids of the common bank ("07", "19") did not exist in the boss voices (T-460: 0 of 55 played).
## Only the "voice" values change (text edit, the rest of the file stays byte for byte).
## Uso: godot --headless --path game -s res://tools_dev/fill_campaign_voices_t461.gd [-- --check]
##   --check = only prints how many lines would play (nothing is written).

const HEADS: Array[String] = ["intro", "outro_win", "outro_lose", "reaction_win", "reaction_lose"]


func _initialize() -> void:
	var check: bool = "--check" in OS.get_cmdline_user_args()
	var total: int = 0
	var voiced: int = 0
	for st in CampaignDef.main().all_stages():
		var rv: RivalDef = st.rival()
		var vid: String = rv.voice if rv != null else ""
		var ctx: String = CampaignVoice.context_of(st)
		var plan: Dictionary = {}                     # group -> Array[String]
		for g in HEADS:
			var fresh: Array[Dictionary] = []
			for ln in CampaignVoice.lines_of(st, g):
				var c: Dictionary = (ln as Dictionary).duplicate()
				c["voice"] = ""                       # choose again from the mood (ignore the old bank ids)
				fresh.append(c)
			plan[g] = CampaignVoice.dialogue(vid, fresh, g, ctx)
			for i in fresh.size():
				if String(fresh[i].get("who", "rival")) != "player":
					total += 1
					voiced += 1 if String((plan[g] as Array)[i]) != "" else 0
		print("FILL_T461 fase=%s voz=%s contexto=%s %s" % [st.id, vid, ctx if ctx != "" else "-", JSON.stringify(plan)])
		if not check:
			_write("res://data/campaign/%s.tres" % st.id, plan)
	print("FILL_T461 falas do rival=%d com voz=%d %s" % [total, voiced, "(so conferencia)" if check else "(gravado)"])
	quit(0 if voiced == total else 1)


## Rewrites only the `"voice": "..."` lines, in file order inside each group.
func _write(path: String, plan: Dictionary) -> void:
	var abs_path: String = ProjectSettings.globalize_path(path)
	var src: PackedStringArray = FileAccess.get_file_as_string(abs_path).split("\n")
	var group: String = ""
	var idx: int = 0
	for i in src.size():
		var line: String = src[i]
		for g in HEADS:
			if line.begins_with(g + " = "):
				group = g
				idx = 0
		if group != "" and line.strip_edges().begins_with("\"voice\":"):
			var ids: Array = plan.get(group, [])
			var lid: String = String(ids[idx]) if idx < ids.size() else ""
			var tail: String = "," if line.strip_edges().ends_with(",") else ""
			src[i] = "\"voice\": \"%s\"%s" % [lid, tail]
			idx += 1
		if not line.begins_with(" ") and not line.begins_with("\"") and not line.begins_with("}") and not line.begins_with("{") \
				and line.contains(" = ") and not line.begins_with(group + " = "):
			group = ""
	var f: FileAccess = FileAccess.open(abs_path, FileAccess.WRITE)
	f.store_string("\n".join(src))
	f.close()
