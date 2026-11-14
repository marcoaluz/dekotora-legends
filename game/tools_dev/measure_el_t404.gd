extends SceneTree
## T-404: what the GAME's own decoder plays at the wrap of each new engine loop (el_*.ogg): mixes two turns of the loop
## through AudioStreamPlayback.mix_audio and compares the sample steps around the wrap with the rest of the loop.
##   godot --headless --path game -s res://tools_dev/measure_el_t404.gd
## Prints one line per loop: EL_SEAM name frames_per_turn wrap_step/p999 (<= 1 = no step larger than the loop's own).


func _init() -> void:
	var dir: String = "res://assets/audio/engines/"
	var rate: float = AudioServer.get_mix_rate()
	for f in DirAccess.get_files_at(dir):
		if not (f.begins_with("el_") and f.ends_with(".ogg")):
			continue
		var s: AudioStreamOggVorbis = load(dir + f) as AudioStreamOggVorbis
		s.loop = true
		var pb: AudioStreamPlayback = s.instantiate_playback()
		pb.start(0.0)
		var turn: int = int(round(s.get_length() * rate))
		var buf: PackedVector2Array = pb.mix_audio(1.0, turn * 2 + 64)
		var steps: Array[float] = []
		for i in range(1, turn - 64):
			steps.append(absf(buf[i].x - buf[i - 1].x))
		steps.sort()
		var p999: float = steps[int(steps.size() * 0.999)]
		var worst: float = 0.0
		for i in range(turn - 48, turn + 48):
			worst = maxf(worst, absf(buf[i].x - buf[i - 1].x))
		print("EL_SEAM %s %d %.3f len=%.4f" % [f.get_basename(), turn, worst / maxf(p999, 1e-9), s.get_length()])
	quit()
