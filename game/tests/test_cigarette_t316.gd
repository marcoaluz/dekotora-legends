extends TestCase
## T-316: the boss Daigo Tanaka (RivalFigure "rival1") holds a LIT cigarette between the lips: a LitCigarette on a
## BoneAttachment3D of the head bone (it follows the idle), with the glowing ember and the smoke particles
## (CPUParticles3D, few and short-lived; none on Baixa). Nothing of it in the simulation.

const IN_TREE := true


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _figure(q: int) -> RivalFigure:
	var f: RivalFigure = RivalFigure.create("rival1")
	f.quality = q
	_root().add_child(f)
	return f


func test_cigarette_on_the_head_bone() -> void:
	var f: RivalFigure = _figure(1)
	check(f.cigarette != null, "o chefe tem cigarro")
	check(f.cigarette_mount is BoneAttachment3D, "preso por BoneAttachment3D")
	check(f.cigarette_mount != null and f.cigarette_mount.get_parent() == f.skeleton, "no esqueleto do modelo")
	check_eq(String(f.cigarette_mount.bone_name) if f.cigarette_mount != null else "", "mixamorig_Head", "osso da cabeca")
	check(f.cigarette != null and f.cigarette.get_parent() == f.cigarette_mount, "cigarro filho do osso")
	_root().remove_child(f)
	f.free()


## Filter end between the lips (head-bone space, measured on the model: lips at y 0.02, front at z ~0.105,
## corners at x ~0.022): just behind the lip surface, inside the mouth width; it points out and a little down.
func test_held_between_the_lips() -> void:
	var c: Dictionary = RivalFigure.CIGARETTE["rival1"]
	var p: Vector3 = c["pos"]
	check(absf(p.x) <= 0.022, "dentro da largura da boca (x=%.3f)" % p.x)
	check(absf(p.y - 0.02) <= 0.012, "na altura dos labios (y=%.3f)" % p.y)
	check(p.z > 0.085 and p.z < 0.105, "logo atras da superficie dos labios (z=%.3f)" % p.z)
	var d: Vector3 = (c["dir"] as Vector3).normalized()
	check(d.z > 0.7, "aponta para a frente, para fora da boca")
	check(d.y < 0.0 and d.y > -0.5, "caido um pouco (nao para cima nem pendurado)")
	var f: RivalFigure = _figure(1)
	var tip: Vector3 = f.cigarette.transform * Vector3(0.0, 0.08, 0.0)
	check(tip.z > 0.15, "a ponta fica fora do rosto (z=%.3f)" % tip.z)
	_root().remove_child(f)
	f.free()


func test_lit_ember_and_smoke() -> void:
	var f: RivalFigure = _figure(1)
	var cig: LitCigarette = f.cigarette
	check(cig.ember != null and cig.halo != null, "brasa e brilho na ponta")
	var m: StandardMaterial3D = cig.ember.mesh.surface_get_material(0) as StandardMaterial3D
	check(m != null and m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "brasa sem sombra (acende sozinha)")
	check(m != null and m.albedo_color.r > 1.0, "brasa acima do limite do brilho (HDR, faz glow)")
	check(cig.find_children("*", "Light3D", true, false).is_empty(), "sem luz dinamica (barato)")
	var lo: float = 9.0
	var hi: float = 0.0
	for i in 120:
		cig.t = float(i) * 0.05
		lo = minf(lo, cig.glow_level())
		hi = maxf(hi, cig.glow_level())
	check(lo > 0.5 and hi > lo + 0.3, "brasa pulsa (%.2f .. %.2f)" % [lo, hi])
	check(cig.smoke is CPUParticles3D, "fumaca com CPUParticles3D (Compatibility)")
	check(cig.smoke.amount <= 24 and cig.smoke.lifetime <= 3.0, "poucas particulas, vida curta")
	check(not cig.smoke.local_coords, "fumaca no mundo (sobe reto quando a cabeca vira)")
	check(cig.smoke.gravity.y > 0.0 and cig.smoke.direction.y > 0.9, "a fumaca sobe")
	check(cig.smoke.color_ramp != null and cig.smoke.color_ramp.get_color(cig.smoke.color_ramp.get_point_count() - 1).a == 0.0, "e some no fim")
	check(cig.notifier != null, "so solta fumaca quando esta na tela")
	_root().remove_child(f)
	f.free()


func test_no_smoke_on_low_quality() -> void:
	var low := LitCigarette.create(0)
	_root().add_child(low)
	check(low.smoke == null and low.ember != null, "Baixa: brasa sim, fumaca nao")
	_root().remove_child(low)
	low.free()
	check(DuelIntro.FIGURE_MIN_QUALITY >= 1, "na Baixa nem a figura 3D aparece (retrato 2D)")
