class_name FreightDebug
extends RefCounted
## T-334: depuracao/capturas do mercado de fretes (tools/capture_t334.sh). So mexem no perfil de DEMONSTRACAO
## (user://demo_profile.json, criado por --demo-body= ou --campaign-demo= no menu); nunca no perfil do jogador.
##   --market-demo=done   poe um frete entregue no historico (o visor ULTIMO ENTREGUE do rodape aparece)
##   --market-scroll=end  rola o quadro ate o fim (trechos bloqueados)
##   --market-pick=N      escolhe a etiqueta N (0 = a primeira; -1 = a ultima) da rota aberta para mostrar a folha dela
##   --market-route=r05   T-518: abre a rota r05 (as cargas dela embaixo do cartao)
##   --market-demo=played T-518: rotas ja jogadas no perfil de demonstracao (r01 2 entregas, r03 1 derrota, r05 1 entrega)

const DEMO_PATH := "user://demo_profile.json"


## Antes de montar a tela.
static func before(gs: Node) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if String(gs.get("save_path")) != DEMO_PATH:
		return
	if "--market-demo=played" in args and FreightPlays.played_count(gs.profile, ["r01", "r03", "r05"]) == 0:
		for run in [["r01", "win", 241.0], ["r01", "win", 236.4], ["r03", "lose", 120.0], ["r05", "win", 239.9]]:
			FreightPlays.note(gs.profile, {"froute": run[0]}, {"outcome": run[1], "time": run[2]})
	if not "--market-demo=done" in args:
		return
	var done: Array = gs.contracts_state()["done"]
	if done.is_empty():
		done.append({"route": "kanto_1_coast", "origin": "Chigasaki", "destination": "Atami", "paid": 18700})


## Depois de montar a tela (o layout fica pronto em alguns quadros).
static func after(fm: FreightMarket) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var pick: String = ""
	var route: String = ""
	for a in args:
		if a.begins_with("--market-pick="):
			pick = a.substr(14)
		elif a.begins_with("--market-route="):
			route = a.substr(15)
	if pick == "" and route == "" and not "--market-scroll=end" in args:
		return
	for i in 4:                                        # depois do foco do teclado na 1a etiqueta (que tambem escolhe)
		await fm.get_tree().process_frame
	if not is_instance_valid(fm):
		return
	if route != "":
		fm._open(route, false)
		fm._reveal(route)
	if pick != "" and not fm._rows.is_empty():
		fm._select(fm._rows[posmod(int(pick), fm._rows.size())], false)
	var scroll: ScrollContainer = fm.ui.get("scroll") as ScrollContainer
	if "--market-scroll=end" in args and scroll != null:
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
