extends SceneTree
## T-460 (diagnostico, so leitura): para cada fase da Campanha, quantas falas dos dialogos (intro, fim, reacao) tem
## id de voz e quantas acham arquivo de audio na voz do rival da fase. Tambem: vozes de jogador/bots sem audio.
## Uso: godot --headless --path game -s res://tools_dev/diag_voices_t460.gd


func _initialize() -> void:
	for st in CampaignDef.main().all_stages():
		var rv: RivalDef = st.rival()
		var vid: String = rv.voice if rv != null else ""
		var tot: int = 0
		var with_id: int = 0
		var with_audio: int = 0
		var miss: PackedStringArray = []
		for group in [st.intro, st.outro_win, st.outro_lose, st.reaction_win, st.reaction_lose]:
			for ln in group:
				if String(ln.get("who", "rival")) == "player":
					continue
				tot += 1
				var lid: String = String(ln.get("voice", ""))
				if lid == "":
					continue
				with_id += 1
				if VoiceBank.audio_path(vid, lid) != "":
					with_audio += 1
				else:
					miss.append(lid)
		print("DIAG_T460 fase=%s rival=%s voz=%s falas_do_rival=%d com_id=%d com_audio=%d sem_arquivo=%s" % [
			st.id, rv.id if rv != null else "-", vid, tot, with_id, with_audio, ",".join(miss)])
	for v in VoiceBank.all_ids():
		var n: int = 0
		var ids: Array[String] = VoiceBank.spoken_ids(v)
		for lid in ids:
			if VoiceBank.audio_path(v, lid) != "":
				n += 1
		var vd: VoiceDef = VoiceBank.voice(v)
		print("DIAG_T460 voz=%s uso=%s falas=%d com_audio=%d" % [v, vd.uso, ids.size(), n])
	quit(0)
