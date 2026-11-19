class_name GarageVoices
extends RefCounted
## T-276: garage, MECHANICS > HORN tab: the player's voice (the race voice button). Men and women, all ages.
## T-461: the list is VoicePickList (only voices with audio; each row = choose + OUVIR, subtitle under the list), the
## same one of the sign-up.


static func build(box: VBoxContainer, gs: Node) -> void:
	box.add_child(GarageKit.engraved(Tr.t("garage.voice_title"), "bolt", 12))
	box.add_child(GarageShop.wl(Tr.t("garage.voice_hint"), 12, UiTheme.TEXT_DIM))
	VoicePickList.build(box, gs, Callable(), 13)


## Kept for old callers: the label of a voice ("Yankii, 35 anos").
static func label(v: VoiceDef) -> String:
	return VoicePickList.label(v)
