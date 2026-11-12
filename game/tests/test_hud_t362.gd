extends TestCase
## T-362 fase 3: HUD menor e fora da pista. As pecas da T-202 continuam (velocimetro, setas, segmentos, relogios,
## radar); mudam tamanho e lugar: nada grande em cima das faixas, o conjunto do celular fica em pe ao lado dos pedais,
## tudo dentro da area segura, em 16:9, 20:9 e tablet, destro e canhoto.


func _layout(hud: Vector2, touch: bool, want: float, ts: float = 1.0, lefty: bool = false, ins: Rect2 = Rect2()) -> HudLayout:
	var l := HudLayout.new()
	l.size = hud
	l.touch = touch
	l.want_scale = want
	l.lefty = lefty
	l.inset_l = ins.position.x
	l.inset_t = ins.position.y
	l.inset_r = ins.size.x
	l.inset_b = ins.size.y
	l.buttons = TouchLayout.build(hud, ts, ins, lefty) if touch else {}
	l.compute()
	return l


func test_pc_pieces_are_smaller() -> void:
	var l: HudLayout = _layout(Vector2(480, 270), false, 1.0)
	check(l.gauge_rect().size.y / 270.0 <= 0.27, "PC: velocimetro ate 27%% da altura (veio %.2f; antes 0,31)" % (l.gauge_rect().size.y / 270.0))
	check(l.clocks_rect().size.x / 480.0 <= 0.24, "PC: relogios ate 24%% da largura (veio %.2f; antes 0,32)" % (l.clocks_rect().size.x / 480.0))
	check(l.clocks_rect().size.y / 270.0 <= 0.25, "PC: relogios ate 25%% da altura (veio %.2f; antes 0,27)" % (l.clocks_rect().size.y / 270.0))
	check(l.gauge_rect().position.x > 480.0 * 0.7, "PC: conjunto continua embaixo a direita")


func test_phone_pieces_are_smaller_and_off_the_lanes() -> void:
	for hud in [Vector2(600, 270), Vector2(480, 270)]:
		var l: HudLayout = _layout(hud, true, 1.25, 1.0, false, Rect2(22, 0, 0, 0))
		var tag: String = str(hud)
		check(l.gauge_rect().size.y / hud.y <= 0.30, "%s: velocimetro ate 30%% da altura (veio %.2f; antes 0,39)" % [tag, l.gauge_rect().size.y / hud.y])
		check(l.clocks_rect().size.x / hud.x <= 0.30 and l.clocks_rect().size.y / hud.y <= 0.31,
				"%s: relogios menores (veio %.2f x %.2f; antes 0,32 x 0,33 em 20:9)" % [tag, l.clocks_rect().size.x / hud.x, l.clocks_rect().size.y / hud.y])
		var lanes := Rect2(hud.x * 0.5 - HudLayout.LANES_HALF_W, hud.y * HudLayout.LANES_TOP, HudLayout.LANES_HALF_W * 2.0, hud.y * (1.0 - HudLayout.LANES_TOP))
		for r in l.cluster_rects():
			check(not r.intersects(lanes), "%s: conjunto fora das faixas da frente (%s)" % [tag, r])
			check(l._clear(r), "%s: conjunto longe dos controles (%s)" % [tag, r])
			check(r.position.x > hud.x * 0.5, "%s: conjunto do lado dos pedais" % tag)
		var st: Rect2 = l.strip_rect()
		var ga: Rect2 = l.gauge_rect()
		var se: Rect2 = l.seg_rect()
		check(st.end.y <= ga.position.y + 0.01 and ga.end.y <= se.position.y + 0.01, "%s: setas em cima, velocimetro, segmentos embaixo" % tag)
		check(l.pos_at.x >= (l.buttons["pause"]["hit"] as Rect2).end.x, "%s: POSICAO ao lado da pausa" % tag)
		check(l.radar.position.y >= (l.buttons["pause"]["hit"] as Rect2).end.y, "%s: radar abaixo da pausa" % tag)


func test_sizes_orientations_and_hands() -> void:
	for hud in [Vector2(480, 270), Vector2(600, 270), Vector2(480, 360)]:
		for ts in [0.6, 0.7, 1.0, 1.3]:
			for lefty in [false, true]:
				for ins in [Rect2(), Rect2(22, 0, 0, 10), Rect2(0, 0, 22, 0)]:
					var l: HudLayout = _layout(hud, true, 1.25 if hud.y < 300.0 else 1.0, ts, lefty, ins)
					var tag: String = "%s x%.1f %s %s" % [hud, ts, "canhoto" if lefty else "destro", ins]
					var safe := Rect2(ins.position.x, ins.position.y, hud.x - ins.position.x - ins.size.x, hud.y - ins.position.y - ins.size.y)
					var rects: Array[Rect2] = [l.gauge_rect(), l.strip_rect(), l.seg_rect(), l.clocks_rect(), l.radar,
							Rect2(l.pos_at, HudLayout.POS * l.s)]
					for i in rects.size():
						check(safe.grow(0.01).encloses(rects[i]), "%s: peca %d dentro da area segura (%s)" % [tag, i, rects[i]])
						check(l._clear(rects[i]), "%s: peca %d longe dos controles" % [tag, i])
						for j in range(i + 1, rects.size()):
							check(not rects[i].intersects(rects[j]), "%s: pecas %d e %d nao se cobrem" % [tag, i, j])
					check(not l.clocks_rect().intersects(l.mirror_rect()), "%s: relogios fora do retrovisor" % tag)
					check((l.gauge_rect().get_center().x > hud.x * 0.5) != lefty, "%s: conjunto do lado dos pedais" % tag)
					check(l.cluster_s >= HudLayout.MIN_SCALE, "%s: escala minima" % tag)


func test_subtitle_and_camera_toast() -> void:
	check(VoiceSubtitle.Y_FRAC >= 0.72, "PC: legenda da fala abaixo do caminhao (era 0,60, em cima dele)")
	check(VoiceSubtitle.Y_FRAC_TOUCH < 0.45, "celular: legenda acima do caminhao")
	var b := RaceCamButton.new()
	check(b._has_point(Vector2(5, 5)), "PC: icone da camera clicavel")
	b.compact = true
	check(not b._has_point(Vector2(5, 5)), "celular: so o nome da camera (o botao de toque troca)")
	b.free()
