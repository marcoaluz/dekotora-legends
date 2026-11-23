class_name ShopClient
extends RefCounted
## T-489: the client side of the shop. The client only ASKS: it never changes the wallet or the parts itself. Online it
## sends the request to the server (c_action, ShopActions validates and answers with s_profile); offline gems are never
## spent (docs/LOJA_PROPOSTA.md 8.2: the last copy from the server is only for showing). Real money goes through a
## PurchaseProvider and the server check; while `compra_real` is locked off nothing is sent.


## Asks the server to buy `offer` ("part:<id>" | "kit:<id>") paying with "gem" or "yen".
## Returns {ok, reason}: reason "sent" | "soon" (switch off) | "offline".
static func request_buy(gs: Node, offer: String, pay: String) -> Dictionary:
	var flag: String = "loja_kits_chefes" if offer.begins_with("kit:") else ("loja_gemas" if pay == "gem" else "")
	if offer.begins_with("slot:"):                   # T-493: truck slots have their own switch
		flag = "vagas_caminhao"
	if flag != "" and not ShopFlags.is_on(flag):
		return {"ok": false, "reason": "soon"}
	if not online():
		return {"ok": false, "reason": "offline"}
	gs._act("shop_buy", JSON.stringify({"offer": offer, "pay": pay}))
	return {"ok": true, "reason": "sent"}


## Real money: what to do with the store's answer. cancelled / failed = nothing at all (no charge, no delivery);
## purchased / pending = send the token to the server, which is refused while compra_real is off.
## Returns "nothing" | "real_off" | "offline" | "sent".
static func on_store_result(gs: Node, result: Dictionary) -> String:
	var st: String = String(result.get("state", ""))
	if not st in ["purchased", "pending"] or String(result.get("token", "")) == "":
		return "nothing"
	if not ShopFlags.is_on("compra_real"):
		return "real_off"
	if not online():
		return "offline"                             # the store keeps it; restore sends it on the next connection
	gs._act("shop_receipt", JSON.stringify({"token": result["token"], "product": result.get("product", "")}))
	return "sent"


static func online() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var net: Node = tree.root.get_node_or_null("Net") if tree != null else null
	return net != null and bool(net.get("online"))
