class_name HornClear
extends RefCounted
## T-408 (auditoria, secao 15): buzina x viseira. No Canter o encaixe da buzina fica em cima do teto da cabine, na mesma
## faixa da viseira; a buzina desce ate o teto (PartSnap) e a viseira, que sobe ate 5 cm acima dele, entrava nas cornetas
## (horn_ship x visor_v_band 4,8 cm, horn_twin_long x visor_chrome_v 4,9 cm). Com viseira montada, a buzina que fica em
## cima dela sobe ate apoiar no topo da viseira (folga GAP). Sem viseira (ou viseira longe) nada muda.

const GAP: float = 0.004               # m: folga entre o fundo da buzina e o topo da viseira
const MAX_LIFT: float = 0.10           # m: mais que isto nao e "apoiar na viseira" (encaixe errado): nao mexe
const META := "visor_lift"


## `horns` / `visors`: nos montados (filhos dos SOCKET_*). Devolve quantas buzinas subiram.
static func apply(model: Node3D, horns: Array, visors: Array) -> int:
	if horns.is_empty() or visors.is_empty():
		return 0
	var vboxes: Array[AABB] = []
	for v in visors:
		if v is Node3D and is_instance_valid(v):
			var b: AABB = PartFit.aabb_in(v as Node3D, model)
			if b.size != Vector3.ZERO:
				vboxes.append(b)
	var moved: int = 0
	for h in horns:
		if not (h is Node3D) or not is_instance_valid(h):
			continue
		var node: Node3D = h as Node3D
		var lift: float = lift_for(PartFit.aabb_in(node, model), vboxes)
		if lift <= 0.0:
			continue
		var parent: Node3D = node.get_parent() as Node3D
		var up: Vector3 = Vector3(0.0, lift, 0.0)
		if parent != null and parent != model:
			up = PartFit.rel_xform(parent, model).basis.inverse() * up
		node.position += up
		node.set_meta(META, lift)
		moved += 1
	return moved


## Quanto a buzina (caixa `hb`, espaco do modelo) sobe para ficar por cima das viseiras `vboxes` (0 = nao precisa).
static func lift_for(hb: AABB, vboxes: Array[AABB]) -> float:
	var need: float = 0.0
	for vb in vboxes:
		var xz: bool = hb.position.x < vb.end.x and vb.position.x < hb.end.x and hb.position.z < vb.end.z \
			and vb.position.z < hb.end.z
		if not xz or vb.end.y <= hb.position.y - GAP or vb.position.y >= hb.end.y:
			continue
		need = maxf(need, vb.end.y + GAP - hb.position.y)
	return need if need <= MAX_LIFT else 0.0
