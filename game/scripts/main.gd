extends Node
## Ponto de entrada. Decide entre modo cliente (vai para o menu) e modo servidor (--server).
## Argumentos do servidor: --server [--port=24600]; --delete-profile=CODIGO apaga um perfil e sai (T-542).
## Argumentos de teste do cliente:
##   --bot-client --join=<codigo> --ip=<ip> --port=<porta> --name=<nome> --create  (cliente automatico headless)

const MENU_SCENE := "res://scenes/menu/main_menu.tscn"

var is_server: bool = false


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--delete-profile="):  # T-542: apaga um perfil do servidor por codigo e sai (server/README.md)
			var res: String = ProfileStore.new().delete_profile(a.substr(17))
			print("DELETE_PROFILE %s" % res)
			get_tree().quit(0 if res in ["deleted", "not_found"] else 1)
			return
	is_server = "--server" in args
	if is_server:
		var port: int = Protocol.DEFAULT_PORT
		for a in args:
			if a.begins_with("--port="):
				port = int(a.substr(7))
		var err: int = Net.start_server(port)
		if err != OK:
			get_tree().quit(1)
		return
	if "--bot-client" in args:
		var bot := BotClient.new()
		bot.name = "BotClient"
		add_child(bot)
		return
	var target: String = MENU_SCENE
	if CreatorGate.allowed(args):             # T-314: -- --creator abre o editor de rivais (so com o editor nesta build)
		target = CreatorGate.EDITOR_SCENE
	elif CreatorGate.flag_on(args):
		print("CREATOR_T314 editor de rivais fora desta build (feature tag 'creator' ou rodar pelo projeto)")
	for a in args:
		if a.begins_with("--goto="):          # depuracao de builds exportadas: --goto=res://scenes/race/race3d.tscn
			target = a.substr(7)
			LoadClock.go()                    # T-208: mede o carregamento (LOAD_T208)
	var tree: SceneTree = get_tree()
	# T-595: after the boot splash (game name) the company logo covers the first ~2 s; the menu loads under it
	var logo: bool = target == MENU_SCENE and CompanySplash.wanted(args)
	(func() -> void:
		if logo:
			CompanySplash.open(tree)
		SceneFader.go(tree, target)).call_deferred()   # T-473: opening of the game with the loading screen
