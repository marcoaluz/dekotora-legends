class_name MirrorLed
extends RefCounted
## T-272 etapa 4a (pedido do Marco: "retrovisores ficaram excelentes, so queria ter a opcao de colocar LED neles"; P13 a):
## opcao comprada NA PROPRIA haste do retrovisor. O desenho da haste nao muda: o LED e um .glb a parte
## (`led_option.model` do catalogo, blender/scripts/accessories/mirror_led_t272.py), no MESMO espaco da peca, montado
## como filho dela (segue a escala e o espelho da haste). Os LEDs usam o material `deco_led`: a cor da luz e a de LED da
## peca (separada da cor da estrutura), acendem a noite e apagam com a peca quebrada, como os outros LEDs.
## Estilo da peca: "ledopt" = 1 ligado, 0 comprado e desligado (sem a chave = nunca comprado).

const NODE_NAME := "led_option"


static func has_option(entry: Dictionary) -> bool:
	return (entry.get("led_option", {}) as Dictionary).has("model")


static func price(entry: Dictionary) -> int:
	return int((entry.get("led_option", {}) as Dictionary).get("price", 0))


static func is_on(style: Dictionary) -> bool:
	return int(style.get("ledopt", 0)) == 1


## Monta (ou tira) o LED da haste `n` conforme o estilo. Chamar ANTES do DecoStyle/brilho (TruckNode._finish_part).
static func apply(n: Node3D, entry: Dictionary, style: Dictionary) -> void:
	var old: Node = n.get_node_or_null(NODE_NAME)
	if old != null:
		n.remove_child(old)
		old.queue_free()
	if not has_option(entry) or not is_on(style):
		return
	var ps: PackedScene = load(String(entry["led_option"]["model"])) as PackedScene
	if ps == null:
		return
	var led: Node3D = ps.instantiate() as Node3D
	led.name = NODE_NAME
	n.add_child(led)
	var fade: float = float(entry.get("fade_end", 0.0))
	if fade > 0.0:
		for mi in led.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			m.visibility_range_end = fade
			m.visibility_range_end_margin = 10.0
			m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
