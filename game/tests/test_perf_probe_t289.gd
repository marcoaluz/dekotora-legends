extends TestCase
## T-289: performance meter of the phone test (debug builds only): numbers of the report and the files it writes.


func test_stats_of_known_frames() -> void:
	var f := PackedFloat32Array()
	for i in 990:
		f.append(16.0)
	for i in 10:
		f.append(50.0)                         # 1% of the frames are 50 ms hitches
	var st: Dictionary = PerfProbe.stats(f, [62.0, 58.0, 40.0])
	check_eq(int(st.frames), 1000, "frame count")
	check_near(float(st.ms_avg), 16.34, 0.01, "average frame time")
	check_near(float(st.fps_avg), 1000.0 / 16.34, 0.1, "average FPS = 1000 / average ms")
	check_near(float(st.fps_low1), 20.0, 0.01, "1% low = FPS of the slowest 1% (50 ms)")
	check_near(float(st.ms_p50), 16.0, 0.001, "median")
	check_near(float(st.ms_p99), 16.0, 0.001, "p99 is still the 990th frame")
	check_near(float(st.ms_max), 50.0, 0.001, "worst frame")
	check_eq(int(st.jank), 10, "frames above 33 ms")
	check_eq(int(st.hitch), 0, "50 ms is not ABOVE 50 ms")
	check_near(float(st.fps_min_1s), 40.0, 0.001, "worst whole second")
	check_eq(int(PerfProbe.stats(PackedFloat32Array()).frames), 0, "empty list")


func test_off_by_default_and_saved_in_settings() -> void:
	check(not Settings.perf_probe or OS.is_debug_build(), "never on in a release build")
	var path: String = "user://test_settings_t289.cfg"
	var before: bool = Settings.perf_probe
	Settings.perf_probe = true
	Settings.save_settings(path)
	var cfg := ConfigFile.new()
	cfg.load(path)
	check_eq(bool(cfg.get_value("advanced", "perf_probe", false)), true, "saved under [advanced]")
	Settings.perf_probe = before
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_report_files() -> void:
	var p := PerfProbe.new()
	p.route_id = "kanto_test_route"
	p.time_id = "night"
	p.dir = "user://test_perf_t289"
	for i in 200:                               # feed frames without the tree: corrida after the warm-up
		p._phase_age["corrida"] = 10.0
		p._process(0.02)
	var path: String = p.write_report("teste")
	check(path != "" and FileAccess.file_exists(path), "full report written")
	var txt: String = FileAccess.get_file_as_string(path)
	check("Rota: kanto_test_route" in txt, "route in the report")
	check("FPS medio" in txt and "1% pior" in txt and "Memoria" in txt, "FPS, 1% low and memory lines")
	check(FileAccess.get_file_as_string(p.dir + "/resumo.txt").contains("kanto_test_route"), "summary line appended")
	check(PerfProbe.all_reports_text(p.dir).contains("RESUMO"), "copy-all text has the summary")
	check_eq(p.write_report("de novo"), "", "written only once")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.dir + "/resumo.txt"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.dir))
	p.free()


func test_sim_does_not_know_about_it() -> void:
	for f in DirAccess.get_files_at("res://scripts/sim"):
		if f.ends_with(".gd"):
			check(not FileAccess.get_file_as_string("res://scripts/sim/" + f).contains("PerfProbe"), "sim untouched: " + f)
