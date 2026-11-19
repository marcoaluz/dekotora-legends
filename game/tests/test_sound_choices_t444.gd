extends TestCase
## T-444: Marco's sound choices (T-421, `docs/audio_t414/README.md`, "ESCOLHAS FINAIS DO MARCO") -> file in the game ->
## trigger. Start = 01_largada_A (RaceStartSound, at the countdown), finish = 05_chegada_B (FinishSlam, on the line),
## signature = 08_assinatura_B (ChromeSignature, the OPENING of the game: first main menu of the session, then the menu
## music). Before T-444 the signature was in the right file but nothing played it (only `-- --play-signature`).
## Runs in the tree (the AudioBus has its players).

const IN_TREE := true
const DOCS: String = "../docs/audio_t414/"
## Chosen variant -> game file (the WAVs are byte-for-byte copies of the chosen source).
const CHOSEN_WAV: Dictionary = {
	"01_largada_A_enxurrada_com_batida": "res://assets/audio/sfx/ui/race_start.wav",
	"05_chegada_B_passagem_longa": "res://assets/audio/sfx/ui/race_finish.wav",
}
const NOT_CHOSEN: Dictionary = {
	"res://assets/audio/sfx/ui/race_start.wav": ["02_largada_B_crescendo_suave", "03_largada_C_curta_e_seca"],
	"res://assets/audio/sfx/ui/race_finish.wav": ["04_chegada_A_passagem_e_impacto", "06_chegada_C_passagem_curta"],
}
const SIG_OGG: String = "res://assets/audio/music/chrome_dynasty_signature.ogg"
## SHA-256 of the OGG encoded from 08_assinatura_B (T-444 check with Blender's decoder: loudness envelope of the OGG vs
## the sources, correlation 1.0000 with 08_B, 0.89 with 07_A, 0.00 with 09_C). A new encode must update this on purpose.
const SIG_SHA256: String = "89495d08b929cc26371cdd5daea17a04f0c2c7be71b5801cae16a0251938b9f4"


func _docs(name: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join(DOCS + name + ".wav")


func _bus() -> Node:
	return Engine.get_main_loop().root.get_node("AudioBus")


## Runs the tweens of the tree (the tests run inside one frame: the music swap of the AudioBus is a tween).
func _step_tweens() -> void:
	for tw in (Engine.get_main_loop() as SceneTree).get_processed_tweens():
		tw.custom_step(2.0)


func test_readme_records_the_choices() -> void:
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://").path_join(DOCS + "README.md"), FileAccess.READ)
	if f == null:                                    # exported build: no docs/
		return
	var txt: String = f.get_as_text()
	var at: int = txt.find("ESCOLHAS FINAIS DO MARCO")
	check(at >= 0, "README tem a secao das escolhas finais")
	var sec: String = txt.substr(at, 1500)
	for chosen in ["01_largada_A", "05_chegada_B_passagem_longa", "08_assinatura_B_atmosfera_e_entrada"]:
		check(sec.contains(chosen), "escolha registrada: " + chosen)


func test_chosen_wavs_are_the_game_files() -> void:
	for src in CHOSEN_WAV:
		var game: String = String(CHOSEN_WAV[src])
		var g: String = FileAccess.get_sha256(game)
		check(g != "", "arquivo do jogo existe: " + game)
		if not FileAccess.file_exists(_docs(src)):
			continue
		check_eq(g, FileAccess.get_sha256(_docs(src)), "%s = escolha %s" % [game.get_file(), src])
		for other in NOT_CHOSEN[game]:
			check(g != FileAccess.get_sha256(_docs(String(other))), "%s nao e a variacao %s" % [game.get_file(), other])


func test_signature_is_08_b() -> void:
	check_eq(FileAccess.get_sha256(SIG_OGG), SIG_SHA256, "OGG da assinatura = 08_assinatura_B (o codificado e conferido)")
	var st: AudioStream = load(SIG_OGG) as AudioStream
	check(st is AudioStreamOggVorbis and not (st as AudioStreamOggVorbis).loop, "OGG Vorbis sem repetir")
	if st != null and FileAccess.file_exists(_docs("08_assinatura_B_atmosfera_e_entrada")):
		check_near(st.get_length(), 14.05, 0.05, "mesma duracao da 08_B (14,05 s)")


func test_triggers_load_the_chosen_files() -> void:
	var bus: Node = _bus()
	for pair in [[RaceStartSound.SOUND, "res://assets/audio/sfx/ui/race_start.wav"],
			[FinishSlam.SOUND, "res://assets/audio/sfx/ui/race_finish.wav"],
			[ChromeSignature.SOUND, SIG_OGG]]:
		var s: AudioStream = bus.call("stream", String(pair[0]))
		check(s != null and s.resource_path == String(pair[1]), "gatilho %s carrega %s" % [pair[0], pair[1]])


func test_opening_plays_the_signature_once_then_the_menu_music() -> void:
	var bus: Node = _bus()
	var was_pending: bool = ChromeSignature.opening_pending()
	ChromeSignature.reset_opening()
	check(ChromeSignature.play_opening("menu_citypop"), "jogo aberto: a abertura toca")
	_step_tweens()
	var player: AudioStreamPlayer = bus.call("music_player")
	check_eq(String(bus.call("music_name")), ChromeSignature.SOUND, "a musica pedida e a assinatura")
	check(player.stream == bus.call("stream", ChromeSignature.SOUND), "o player da musica esta com a assinatura")
	check(player.playing, "tocando")
	check_eq(String(player.bus), "Music", "barramento da musica (volume de Musica das Opcoes)")
	check_near(player.volume_db, AudioMixDef.current().music_player_db + MusicGainDef.gain_db(ChromeSignature.SOUND), 0.01,
			"volume das musicas das telas (T-463: player + ganho da faixa)")
	player.finished.emit()                          # the 14 s ended
	_step_tweens()
	check_eq(String(bus.call("music_name")), "menu_citypop", "ao terminar, entra a musica do menu")
	check(player.stream == bus.call("stream", "menu_citypop"), "o player trocou para a musica do menu")
	check(not ChromeSignature.play_opening("menu_citypop"), "uma vez por sessao")
	_cleanup(bus, was_pending)


func test_leaving_the_menu_during_the_opening_keeps_that_screen_music() -> void:
	var bus: Node = _bus()
	var was_pending: bool = ChromeSignature.opening_pending()
	ChromeSignature.reset_opening()
	ChromeSignature.play_opening("menu_citypop")
	_step_tweens()
	bus.call("play_music", "garage_chill")         # went to the garage before the 14 s ended
	_step_tweens()
	var player: AudioStreamPlayer = bus.call("music_player")
	player.finished.emit()
	_step_tweens()
	check_eq(String(bus.call("music_name")), "garage_chill", "a musica da garagem continua")
	_cleanup(bus, was_pending)


func test_main_menu_scene_starts_the_opening() -> void:
	var bus: Node = _bus()
	var was_pending: bool = ChromeSignature.opening_pending()
	var scene: PackedScene = load("res://scenes/menu/main_menu.tscn") as PackedScene
	check(scene != null, "cena do menu")
	if scene == null:
		return
	ChromeSignature.reset_opening()
	bus.call("stop_music", 0.0)
	_step_tweens()
	var root: Node = (Engine.get_main_loop() as SceneTree).root
	var menu: Node = scene.instantiate()
	root.add_child(menu)
	check_eq(String(bus.call("music_name")), ChromeSignature.SOUND, "1a abertura do menu: toca a assinatura 08 B")
	menu.free()
	menu = scene.instantiate()
	root.add_child(menu)
	check_eq(String(bus.call("music_name")), "menu_citypop", "voltando ao menu na mesma sessao: direto a musica do menu")
	menu.free()
	_cleanup(bus, was_pending)


func _cleanup(bus: Node, was_pending: bool) -> void:
	bus.call("stop_music", 0.0)
	_step_tweens()
	var player: AudioStreamPlayer = bus.call("music_player")
	player.stop()
	player.stream = null                            # lets the playback go (no leak warning at exit)
	for c in player.finished.get_connections():     # the chained menu music of an opening that did not end
		player.finished.disconnect(c["callable"])
	if was_pending:
		ChromeSignature.reset_opening()
