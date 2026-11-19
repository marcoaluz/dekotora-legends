class_name Dialogos
extends RefCounted
## T-466: the ONE way to open a dialog in the game (docs/DIALOGOS.md). Every warning, confirmation and modal choice is a
## DialogoDekotora (scenes/ui/kit/DialogoDekotora.tscn): riveted steel plate, title on a lacquer band, kit fonts, neon
## for the main action, keycaps for the others. Static service (no autoload): call it from any script.
##
##   var d := Dialogos.confirmar(Tr.t("x.q"), Tr.t("x.text"), Tr.t("x.yes"), Tr.t("menu.cancel"), true)
##   d.answered.connect(func(id: String) -> void: if id == "sim": ...)     # or: var id: String = await d.answered
##
## Spec of `mostrar` (all optional except the texts you want to show):
##   titulo, texto, alerta (red-lamp line in a dark window), botoes: [{id, texto, estilo, nome, desligado, dica}],
##   estilo = "primario" (neon, one per dialog) | "secundario" | "cancelar" | "perigo" (wine key, never neon);
##   cancelar = id answered by Esc / Android Back ("" = Back does nothing; default: the "cancelar" button);
##   foco = id focused first; tom = "normal" | "perigo"; icone = kamon name (assets/ui/kamon) or line icon;
##   kanji = seal on the band, only shown while `kanji_on` (T-309 rule, Marco decides); retrato = CharacterDef id
##   (BossPortrait of T-479, generic frame for non-bosses) or a Texture2D; falante = name over the text; fase = stage
##   number for the boss frame; expr = portrait expression; corpo = a Control shown under the text; nome = node name;
##   pai = parent node (default: the current scene, so the dialog dies with its screen); largura = plate width;
##   som = false (no metal clank); animar / reduzir = force the entry animation / "Reduzir efeitos" (tests, prints).
## Dialogs never overlap: a second one waits in a queue and opens when the first closes.

const SCENE_PATH := "res://scenes/ui/kit/DialogoDekotora.tscn"

## Kanji seal on the band (docs/DIRECAO_UI.md section 9 / T-309: no Japanese in the interface). Off until Marco decides.
static var kanji_on: bool = false

static var _queue: Array[DialogoDekotora] = []
static var _current: DialogoDekotora = null


static func mostrar(spec: Dictionary) -> DialogoDekotora:
	var d: DialogoDekotora = (load(SCENE_PATH) as PackedScene).instantiate() as DialogoDekotora
	d.spec = spec
	var parent: Node = spec.get("pai", null) as Node
	if parent == null:
		parent = _default_parent()
	d.target = weakref(parent)
	if aberto():
		_queue.append(d)
	else:
		_open(d)
	return d


## Warning with one button (OK). Esc / Back = OK. Answers "ok".
static func aviso(titulo: String, texto: String, ok_texto: String = "", extra: Dictionary = {}) -> DialogoDekotora:
	var spec: Dictionary = {"titulo": titulo, "texto": texto, "cancelar": "ok", "foco": "ok",
		"botoes": [{"id": "ok", "texto": ok_texto if ok_texto != "" else Tr.t("dlg.ok"), "estilo": "primario"}]}
	spec.merge(extra, true)
	return mostrar(spec)


## Yes / no. Answers "sim" or "nao" (Esc / Back = "nao"). `perigo` = the yes button erases something: wine key, no neon,
## focus starts on the safe key and the band turns wine (like NOVA CARREIRA).
static func confirmar(titulo: String, texto: String, sim_texto: String, nao_texto: String, perigo: bool = false,
		extra: Dictionary = {}) -> DialogoDekotora:
	var spec: Dictionary = {"titulo": titulo, "texto": texto, "cancelar": "nao", "foco": "nao" if perigo else "sim",
		"tom": "perigo" if perigo else "normal",
		"botoes": [{"id": "nao", "texto": nao_texto, "estilo": "cancelar"},
			{"id": "sim", "texto": sim_texto, "estilo": "perigo" if perigo else "primario"}]}
	spec.merge(extra, true)
	return mostrar(spec)


## "Recurso VIP — em breve" (ready for T-465: VIP features that do not exist yet). `recurso` = the feature's name
## already translated ("" = generic text). Only informs: nothing is sold or granted. Answers "ok".
static func vip_em_breve(recurso: String = "", extra: Dictionary = {}) -> DialogoDekotora:
	var txt: String = Tr.t("dlg.vip_soon_named", [recurso]) if recurso != "" else Tr.t("dlg.vip_soon")
	var spec: Dictionary = {"icone": "star", "nome": "VipSoon"}
	spec.merge(extra, true)
	return aviso(Tr.t("dlg.vip_title"), txt, "", spec)


## The dialog on screen now (null = none).
static func atual() -> DialogoDekotora:
	return _current if aberto() else null


static func aberto() -> bool:
	if _current == null or not is_instance_valid(_current) or _current.finished:
		return false
	var n: Node = _current                            # its screen is being freed (queue_free): already gone for us
	while n != null:
		if n.is_queued_for_deletion():
			return false
		n = n.get_parent()
	return true


static func na_fila() -> int:
	_queue = _queue.filter(func(q: DialogoDekotora) -> bool: return is_instance_valid(q))
	return _queue.size()


## Closes everything without answering (tests; a screen that is going away).
static func fechar_todos() -> void:
	for q in _queue:
		if is_instance_valid(q):
			q.free()
	_queue.clear()
	if aberto():
		_current.dismiss()
	_current = null


# ------------------------------------------------------------------ internal

## Called by the dialog when it is gone (answered or freed with its screen): the next one in the queue opens.
static func _closed(d: DialogoDekotora) -> void:
	if d == _current or not aberto():
		_current = null
		_next()


static func _next() -> void:
	while not _queue.is_empty():
		var d: DialogoDekotora = _queue.pop_front()
		if is_instance_valid(d) and _open(d):
			return


static func _open(d: DialogoDekotora) -> bool:
	var parent: Node = d.target.get_ref() as Node if d.target != null else null
	if parent == null or not is_instance_valid(parent) or parent.is_queued_for_deletion():
		d.free()                                     # its screen is gone: never shows on another one
		return false
	_current = d
	parent.add_child(d)
	return true


static func _default_parent() -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.current_scene if loop.current_scene != null else loop.root
