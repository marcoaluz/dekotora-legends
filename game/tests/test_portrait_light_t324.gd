extends TestCase
## T-324: the portraits of the boss Daigo Tanaka (rival1*.png, blender/scripts/build_t313_boss_portraits.py with the low-key
## light of lib/t324_portrait_light.py) must not blow the face out again (Marco: "muito estourada, parece que esta
## com luz na cara dele, nem da para ver o cigarro"), the lit ember must read orange, and the dialogue box tint of a
## mood never brightens the portrait (the confident one was 1.08 in red).

const PORTRAITS: Array[String] = ["res://assets/ui/portraits/rival1.png", "res://assets/ui/portraits/rival1_taunt.png",
	"res://assets/ui/portraits/rival1_angry.png", "res://assets/ui/portraits/rival1_confident.png"]


## (before T-324: 2-5% white, skin 159-161, 0-1 ember px; after: < 0.2%, 136-143, 13-18 px)
## Light of the head area (top of the portrait, rows 60..330): % of opaque pixels blown to white (all channels >=
## 235), mean brightness of the skin-like pixels (r > g > b) and the number of ember pixels (bright orange).
static func head_light(img: Image) -> Dictionary:
	var opaque: int = 0
	var white: int = 0
	var skin: int = 0
	var skin_lum: float = 0.0
	var ember: int = 0
	for y in range(60, mini(330, img.get_height()), 2):
		for x in range(0, img.get_width(), 2):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.9:
				continue
			opaque += 1
			if minf(c.r, minf(c.g, c.b)) >= 235.0 / 255.0:
				white += 1
			if c.r > c.g and c.g > c.b and c.r > 0.3:
				skin += 1
				skin_lum += c.get_luminance()
			if c.r > 0.9 and c.g > 0.25 and c.g < 0.68 and c.b < 0.3:
				ember += 1
	return {"white": 100.0 * white / maxf(opaque, 1.0), "skin": 255.0 * skin_lum / maxf(skin, 1.0), "ember": ember}


func test_face_not_blown_and_ember_reads() -> void:
	for p in PORTRAITS:
		var tex: Texture2D = load(p) as Texture2D
		check(tex != null, "retrato existe: %s" % p)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		if img.is_compressed():
			img.decompress()
		var s: Dictionary = head_light(img)
		var f: String = p.get_file()
		check(float(s["white"]) < 1.0, "%s: rosto sem branco estourado (%.1f%%)" % [f, s["white"]])
		check(float(s["skin"]) < 152.0, "%s: pele com sombra, nao chapada (brilho medio %.0f)" % [f, s["skin"]])
		check(int(s["ember"]) >= 3, "%s: brasa laranja visivel (%d px)" % [f, s["ember"]])


func test_dialogue_tint_never_brightens() -> void:
	for e in ["taunt", "angry", "confident", "normal"]:
		var c: Color = DialogueBox.mood_tint(e)
		check(c.r <= 1.0 and c.g <= 1.0 and c.b <= 1.0, "tom de %s nao clareia (%s)" % [e, c])
	check(DialogueBox.mood_tint("confident").b < 0.95, "confiante continua dourado")
	check(DialogueBox.mood_tint("angry").g < 0.9, "furioso continua avermelhado")
	check_eq(DialogueBox.mood_tint("angry", true), Color.WHITE, "jogador sem tom")
