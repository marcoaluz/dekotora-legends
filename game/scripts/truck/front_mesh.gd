class_name FrontMesh
extends SkirtMesh
## T-272 etapa 4a: malhas feitas no jogo (uma por material) para a extensao do para-choque, os farois auxiliares e os
## frisos frontais. Igual a SkirtMesh, com quadrilatero de UV escolhido (LED: UV 0..1 = a lente do shader das luzes) e
## triangulo solto (tampas das pontas).


## Quadrilatero a-b-c-d com a frente para o lado de `n` (a ordem dos vertices e corrigida se vier ao contrario).
func quad_n(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	if (b - a).cross(d - a).dot(n) < 0.0:
		var t: Vector3 = b
		b = d
		d = t
		if uvs.size() == 4:
			uvs = PackedVector2Array([uvs[0], uvs[3], uvs[2], uvs[1]])
	if uvs.size() != 4:
		quad(mat, a, b, c, d, n)
		return
	if (b - a).cross(d - a).length() < 1e-9 and (c - b).cross(d - b).length() < 1e-9:
		return
	var g: Dictionary = _g(mat)
	var v: PackedVector3Array = g["v"]
	var nn: PackedVector3Array = g["n"]
	var uv: PackedVector2Array = g["uv"]
	var ii: PackedInt32Array = g["i"]
	var base: int = v.size()
	for k in 4:
		v.append([a, b, c, d][k])
		nn.append(n)
		uv.append(uvs[k])
	ii.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	g["v"] = v
	g["n"] = nn
	g["uv"] = uv
	g["i"] = ii
	tris += 2


## Triangulo com a frente para o lado de `n`.
func tri_n(mat: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	if (b - a).cross(c - a).length() < 1e-9:
		return
	if (b - a).cross(c - a).dot(n) < 0.0:
		var t: Vector3 = b
		b = c
		c = t
	var g: Dictionary = _g(mat)
	var v: PackedVector3Array = g["v"]
	var nn: PackedVector3Array = g["n"]
	var uv: PackedVector2Array = g["uv"]
	var ii: PackedInt32Array = g["i"]
	var base: int = v.size()
	for p in [a, b, c]:
		v.append(p)
		nn.append(n)
		uv.append(Vector2(p.x + p.z, p.y) * 2.0)
	ii.append_array([base, base + 2, base + 1])
	g["v"] = v
	g["n"] = nn
	g["uv"] = uv
	g["i"] = ii
	tris += 1


## LED quadrado de lado `s` no ponto `c`, virado para `n` (UV 0..1: o shader das luzes desenha a lente).
func led(mat: String, c: Vector3, n: Vector3, s: float) -> void:
	var u: Vector3 = Vector3.UP.cross(n).normalized() if absf(n.y) < 0.9 else Vector3.RIGHT
	var w: Vector3 = n.cross(u).normalized()
	var h: float = s * 0.5
	quad_n(mat, c - u * h - w * h, c + u * h - w * h, c + u * h + w * h, c - u * h + w * h, n,
			PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]))
