class_name GateFit
extends RefCounted
## T-283 (T-272 etapa 8, D3 do Marco): tampas da graneleira e da Lona verde personalizaveis de forma independente. Cada
## tampa (lugares `gate_r`, `gate_l`, `gate_rear`; retangulos medidos por raios: blender/scripts/lib/t283_measure.py) leva
## uma peca gratis "Tampa ..." cujo estilo `img` diz o que aparece nela:
##  - "color" = cor lisa (a cor L/R da peca, DecoStyle);
##  - "factory" = o mural de fabrica da graneleira (sol, montanha e ondas; peca de fabrica gratis e removivel, como a gueixa);
##  - id de um mural (tampas dos lados: a arte daquele lado) ou de uma pintura da traseira (tampa de tras) que o jogador TEM;
##  - sem escolha = cor lisa (T-339, Marco: "as imagens da carroceria nao estao vazias como padrao"; antes era o mural de
##    fabrica na graneleira, que continua escolhivel na ficha).
## A cobertura de lona nao muda. Pecas montadas aqui (nao pelo AccessoryCatalog.attach: dependem do estilo).

const FIT := "gate"
const SLOTS: Dictionary = {"gate_r": "R", "gate_l": "L", "gate_rear": "R"}
## De onde vem a imagem de cada tampa (lugar das pecas de pintura).
const ART_SLOT: Dictionary = {"gate_r": "mural", "gate_l": "mural", "gate_rear": "rear_paint"}
const FACTORY_ART: Dictionary = {"graneleira": {"tex": "res://assets/vehicles/dekotora/truck/kit/body_graneleira_tex_mural.png",
		"aspect": 4.0}}


static func handles(entry: Dictionary) -> bool:
	return String(entry.get("fit", "")) == FIT


## Imagem que vale para a tampa: a do estilo ou o padrao da carga.
static func image_of(style: Dictionary, body: String) -> String:
	var img: String = String(style.get("img", ""))
	if img == "factory" and not FACTORY_ART.has(body):
		return "color"
	if img != "":
		return img
	return "color"                                  # T-339: padrao limpo (o mural de fabrica so se o jogador escolher)


## A imagem `img` serve para a tampa `slot`? (`owns` = Callable(id) -> bool)
static func image_ok(img: String, slot: String, owns: Callable) -> bool:
	if img == "color" or img == "factory":
		return true
	var d: PartDef = TruckConfig.part_def(img)
	return d != null and String(d.slot) == String(ART_SLOT.get(slot, "")) and bool(owns.call(img))


## Monta a tampa no modelo (filha do SOCKET_<lugar>). null se o caminhao nao tem essa tampa.
static func attach(model: Node3D, d: PartDef, entry: Dictionary, style: Dictionary, body: String) -> Node3D:
	var sock: String = String(entry.get("socket", ""))
	var mount: Node = model.find_child("SOCKET_" + sock, true, false)
	if mount == null:
		return null
	var data: Dictionary = mount.get_meta("sockets", {})
	var rect: Dictionary = TruckSockets.socket(data, sock).get("rect", {})
	if rect.is_empty():
		return null
	var img: String = image_of(style, body)
	var node: Node3D = null
	if img == "factory":
		node = PaintFit.build(data, {"socket": sock, "paint": {"R": [FACTORY_ART[body]]}}, "R")
	elif img != "color":
		var pd: PartDef = TruckConfig.part_def(img)
		if pd != null:
			var pe: Dictionary = AccessoryCatalog.get_instance().entry(pd.accessory_id).duplicate(true)
			pe["socket"] = sock
			pe.erase("socket_left")
			node = PaintFit.build(data, pe, String(SLOTS.get(sock, "R")))
	if node == null:
		img = "color"
		node = _color_panel(rect)
	node.name = "acc_%s_R" % String(d.id)
	node.set_meta("gate_img", img)
	mount.add_child(node)
	return node


## Tampa de cor lisa: o retangulo com o material `deco_body` (o DecoStyle pinta na cor L/R da peca).
static func _color_panel(rect: Dictionary) -> Node3D:
	var c := Vector3(float(rect["c"][0]), float(rect["c"][1]), float(rect["c"][2]))
	var u: Vector3 = Vector3(float(rect["u"][0]), float(rect["u"][1]), float(rect["u"][2])) * float(rect["w"]) * 0.5
	var v: Vector3 = Vector3(float(rect["v"][0]), float(rect["v"][1]), float(rect["v"][2])) * float(rect["h"]) * 0.5
	var n := Vector3(float(rect["n"][0]), float(rect["n"][1]), float(rect["n"][2]))
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, PaintFit._surface(c, u, v, n, Rect2(0, 0, 1, 1), []))
	var mat := StandardMaterial3D.new()
	mat.resource_name = "deco_body"
	mat.roughness = 0.4
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "gate_color"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var node := Node3D.new()
	node.add_child(mi)
	node.set_meta("gate_color", true)
	node.set_meta("paint", true)                     # (tinta: nao amassa nem cai)
	return node
