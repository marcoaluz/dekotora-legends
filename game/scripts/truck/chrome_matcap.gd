class_name ChromeMatcap
extends RefCounted
## Cromo por matcap (V6): o Compatibility nao tem reflexo de tela e o ceu noturno e quase preto, entao o
## cromo "real" ficava escuro. Aqui o cromo le uma esfera pintada com o ambiente (textures/matcap_chrome_*.png,
## gerada por blender/scripts/build_matcaps.py) pela normal vista da camera: sempre brilha, custa uma textura.
## Modos: "night" (postes de sodio, neon), "day" (ceu azul, sol) e "studio" (garagem, neutro). Troca os materiais "chrome" e "paint_gold".
## Soma ao cromo PBR (nunca fica mais escuro que antes).

const SHADER := """
shader_type spatial;
uniform sampler2D matcap : source_color, filter_linear, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float strength = 1.0;
uniform float seat = 0.001;
// T-526: the box roof (blender/scripts/truck3d/body.py `_box`) has the chrome slab (trim_top) and the steel panel
// (roof_panel) with their tops at EXACTLY the same height: they z-fought (white triangles that changed with the camera).
// Chrome faces turned up (world) get the DEPTH of the same plane 1 mm lower: each vertex slides along its own line of
// sight (so it covers the very same pixels: no crack, no hole, same silhouette) until it lies on the lowered plane. Flush
// non-chrome parts on top of the chrome (the steel roof panel) always win, as the model was drawn. 1 mm, not more: the
// part scripts lift chrome strips 2 mm over the surface (`off=0.002`), a bigger seat would sink them (audit:
// tools_dev/chrome_seat_audit_t526.gd). Grazing views are capped at 8 mm along the ray.
void vertex() {
	float up = step(0.9, normalize(MODEL_NORMAL_MATRIX * NORMAL).y);
	vec3 pv = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;               // view space (camera at the origin)
	vec3 nv = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	vec3 ray = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(0.0, 0.0, -1.0) : normalize(pv);   // orthographic: straight ahead
	float t = up * seat / max(-dot(nv, ray), 0.12);
	VERTEX += transpose(MODELVIEW_NORMAL_MATRIX) * (ray * t);          // view -> model (inverse of the 3x3 part)
}
void fragment() {
	vec3 n = normalize(NORMAL);                    // espaco da camera
	vec2 uv = vec2(n.x, -n.y) * 0.49 + 0.5;
	vec3 m = texture(matcap, uv).rgb * tint;
	ALBEDO = vec3(0.9) * tint;                     // continua PBR: brilho das luzes reais (farois, postes)
	METALLIC = 1.0;
	ROUGHNESS = 0.12;
	EMISSION = m * strength;                       // + o ambiente pintado (cidade a noite / ceu de dia)
}
"""
const TARGETS: Dictionary = {"chrome": Color(1, 1, 1), "paint_gold": Color("#f6c453"), "tank_shell": Color(0.96, 0.97, 1.0)}
## Forca do ambiente pintado por modo. "studio" = garagem (T-138): cinza neutro com softbox, sem o azul da noite.
const STRENGTH: Dictionary = {"night": 2.2, "day": 0.45, "studio": 0.95}

static var _cache: Dictionary = {}


static func material(mode: String, target: String, hall: bool = false) -> ShaderMaterial:
	var key: String = mode + "/" + target + ("/hall" if hall else "")
	if _cache.has(key):
		return _cache[key]
	if hall:                                       # T-522: garage hall (faces turned up reflect the real hall)
		var hm: ShaderMaterial = ChromeHall.material(mode, target,
				load("res://assets/textures/matcap_chrome_%s.png" % mode) as Texture2D,
				TARGETS.get(target, Color.WHITE), float(STRENGTH.get(mode, 0.45)))
		_cache[key] = hm
		return hm
	var sh := Shader.new()
	sh.code = SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.resource_name = target                       # mantem o nome: swap_material("chrome", "steel") continua valendo
	m.set_shader_parameter("matcap", load("res://assets/textures/matcap_chrome_%s.png" % mode))
	m.set_shader_parameter("tint", TARGETS.get(target, Color.WHITE))
	m.set_shader_parameter("strength", float(STRENGTH.get(mode, 0.45)))
	_cache[key] = m
	return m


## Troca os materiais cromados/dourados de todas as malhas abaixo de `root`.
## `hall` (T-522): caminhao dentro do galpao da garagem (ChromeHall: faces viradas para cima refletem o galpao).
static func apply(root: Node, mode: String, hall: bool = false) -> void:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var cur: Material = m.get_active_material(s)
			if cur != null and TARGETS.has(cur.resource_name) and not (cur is ShaderMaterial):
				m.set_surface_override_material(s, material(mode, cur.resource_name, hall))
