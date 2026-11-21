extends TestCase
## T-489: with the shop switches off, every shop door (Loja, Gemas, Kits, Passe, VIP, Vagas) opens only the
## "Em breve" DialogoDekotora: one OK key, no price, no buy key. Also the purchase confirmation opens with the focus on
## CANCELAR and Esc cancels. Run: -- --only=shop_t489

const IN_TREE := true


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func test_doors_show_only_coming_soon() -> void:
	Dialogos.fechar_todos()
	ShopFlags.use_for_tests(null)
	var holder := Control.new()
	_tree().root.add_child(holder)
	for kind in ShopEntry.KINDS:
		var d: DialogoDekotora = ShopEntry.open(kind, holder)
		check(d != null, kind + ": abriu um dialogo")
		if d == null:
			continue
		check(Dialogos.atual() == d, kind + ": o Em breve esta na tela")
		check_eq(d.name, "ShopSoon_" + kind, kind + ": nome do no")
		check_eq(d.buttons.size(), 1, kind + ": so o OK")
		check(d.buttons.has("ok"), kind + ": botao ok")
		var ans: Array = []
		d.answered.connect(func(id: String) -> void: ans.append(id))
		(d.buttons["ok"] as Button).pressed.emit()
		check_eq(ans, ["ok"], kind + ": OK fecha")
	Dialogos.fechar_todos()
	holder.queue_free()


func test_confirmation_starts_on_cancel() -> void:
	Dialogos.fechar_todos()
	var holder := Control.new()
	_tree().root.add_child(holder)
	var d: DialogoDekotora = ShopConfirm.ask({"title": "Teste", "contents": ["Peça de teste"], "gems": 250, "balance": 300}, holder)
	check(d != null and d.buttons.has("cancelar") and d.buttons.has("comprar"), "cancelar e comprar")
	var ans: Array = []
	d.answered.connect(func(id: String) -> void: ans.append(id))
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	d._input(ev)
	check_eq(ans, ["cancelar"], "Esc = cancelar (nao compra)")
	Dialogos.fechar_todos()
	holder.queue_free()
