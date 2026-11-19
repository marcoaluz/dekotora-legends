extends SceneTree
## T-461: writes docs/VOZES_FALTANDO.md, the list of voice lines still without audio (what Marco generates in
## ElevenLabs): for each player/bot voice, the lines of its race profile without a file (id, file name, text to say,
## subtitle). Voices that are complete are listed at the top. The boss voices are checked too (their own lines).
## Uso: godot --headless --path game -s res://tools_dev/voices_missing_t461.gd



func _initialize() -> void:
	var md: PackedStringArray = []
	md.append("# Vozes que faltam gerar (T-461)")
	md.append("")
	md.append("Gerado por `godot --headless --path game -s res://tools_dev/voices_missing_t461.gd` (não editar à mão).")
	md.append("Uma voz só entra na lista do jogador (cadastro e garagem) e no sorteio dos bots quando TODAS as falas dela têm")
	md.append("arquivo. Arquivo: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg`; depois de gerar, rode")
	md.append("`python tools/gen_voices.py --durations` (grava a duração real; sem isso a voz continua fora da lista).")
	md.append("")
	var done: PackedStringArray = []
	var todo: Array[String] = []
	for vid in VoiceBank.voice_ids() + VoiceBank.ids_of("chefe"):
		if VoiceReady.complete(vid):
			done.append("`%s`" % vid)
		else:
			todo.append(vid)
	md.append("## Completas (%d)" % done.size())
	md.append("")
	md.append(", ".join(done))
	md.append("")
	md.append("## Faltando (%d vozes)" % todo.size())
	md.append("")
	md.append("| Voz | Tipo | Falta | Ids que faltam |")
	md.append("| --- | --- | --- | --- |")
	var total: int = 0
	for vid in todo:
		var miss: Array[String] = VoiceReady.missing(vid)
		total += miss.size()
		md.append("| `%s` | %s, %d anos | %d de %d | %s |" % [vid, VoiceBank.voice(vid).archetype, VoiceBank.voice(vid).age, miss.size(),
			VoiceReady.race_lines(vid).size(), ", ".join(miss)])
	md.append("")
	md.append("Total: **%d falas** em %d vozes." % [total, todo.size()])
	for vid in todo:
		md.append("")
		md.append("### %s" % vid)
		md.append("")
		md.append("| Fala | Arquivo | Japonês (falar) | Legenda (pt) |")
		md.append("| --- | --- | --- | --- |")
		for lid in VoiceReady.missing(vid):
			var t: Dictionary = VoiceBank.text(vid, lid)
			md.append("| %s | `%s` | %s | %s |" % [lid, VoiceBank.file_name(vid, lid), String(t["ja"]), String(t["pt"])])
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../docs/VOZES_FALTANDO.md").simplify_path(),
		FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	print("VOZES_T461 faltando=%d vozes, %d falas" % [todo.size(), total])
	quit(0)
