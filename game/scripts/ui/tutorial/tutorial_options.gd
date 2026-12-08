class_name TutorialOptions
extends RefCounted
## T-630: the Options entry of the guided tutorial (Opções > Controles, under REVER CONTROLES).

## "Rever o tutorial": every part of Oyassan's guided tutorial shows again the next time the player reaches it.
static func add_review(p: Control, g: VBoxContainer) -> void:
	var gs: Node = p.get_node_or_null("/root/GameState")
	if gs == null:
		return
	var tb: Button = GarageKeys.key(Tr.t("tutorial.review"), "", false, OptionsKit.ROW_H, 15, false)
	tb.name = "ReviewTutorial"
	tb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tb.custom_minimum_size.x = 260
	g.add_child(tb)
	OptionsKit.hint(g, Tr.t("tutorial.review_hint"))
	tb.pressed.connect(func() -> void:
		TutorialProgress.reset(gs.profile)
		gs.save_profile_cache_only()
		tb.text = Tr.t("tutorial.review_done")
		tb.disabled = true)
