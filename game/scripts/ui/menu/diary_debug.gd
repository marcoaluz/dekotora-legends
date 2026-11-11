class_name DiaryDebug
extends RefCounted
## T-335: depuracao/capturas do Diario de direcao (tools/capture_t335.sh). So mexe no perfil de DEMONSTRACAO
## (user://demo_profile.json, criado por --demo-body= ou --campaign-demo= no menu); nunca no perfil do jogador.
## Nada e gravado em disco (o diario so le o perfil).
##   --diary-demo=records  trecho 1 vencido (1o, 3:04,37), trecho 2 com corrida perdida (3o, sem tempo), o resto como esta
##   --diary-demo=all      todos os trechos vencidos, com tempos e posicoes diferentes
##   --diary-demo=career   abre a confirmacao de NOVA CARREIRA (como se a tecla fosse apertada)

const DEMO_PATH := "user://demo_profile.json"


static func arg() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--diary-demo="):
			return a.substr(13)
	return ""


## Antes de montar a tela: recordes de demonstracao no perfil de teste.
static func before(gs: Node) -> void:
	var kind: String = arg()
	if kind == "" or String(gs.get("save_path")) != DEMO_PATH:
		return
	var done: Dictionary = gs.profile["routes_done"]
	var routes: Array[RouteDef] = FreightMarket.all_routes()
	if kind == "records" and routes.size() >= 2:
		done[String(routes[0].id)] = {"won": true, "best_time": 184.37, "best_position": 1, RaceRecord.LEN_KEY: RaceRecord.route_length(String(routes[0].id))}   # T-354
		done[String(routes[1].id)] = {"best_position": 3}
	elif kind == "all":
		for i in routes.size():
			done[String(routes[i].id)] = {"won": true, "best_time": 184.37 + 41.6 * float(i), "best_position": [1, 2, 1][i % 3],
				RaceRecord.LEN_KEY: RaceRecord.route_length(String(routes[i].id))}   # T-354


## Depois de montar a tela: --diary-demo=career aperta a tecla NOVA CARREIRA (a tampa abre e a confirmacao aparece).
static func after(d: Control) -> void:
	if arg() != "career" or not is_instance_valid(d):
		return
	for i in 3:
		await d.get_tree().process_frame
	if is_instance_valid(d):
		var k: Button = (d.get("ui") as Dictionary).get("career") as Button
		if k != null:
			k.pressed.emit()
