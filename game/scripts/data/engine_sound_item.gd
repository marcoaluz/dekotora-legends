class_name EngineSoundItem
extends Resource
## T-506: one ENGINE SOUND sold in the garage (MECÂNICA > SOM DO MOTOR). Only a look for the ears: no Destaque, no
## weight, nothing in the simulation. Every truck plays the standard sound (the T-404 "el" engine; the Canter its light
## one) until the player buys one of these and equips it on that truck. One file per sound:
## game/data/engine_sounds/<id>.tres. Rules: EngineSoundShop (scripts/shop/engine_sound_shop.gd).
##
## `id` is also the sound profile (CabSound / CabSoundDef, data/audio/cabsnd_<id>.tres) whose own loops play
## (el_cab_<id>_<on|off>_<rpm>.ogg, recreated in ElevenLabs in T-505). Texts: i18n "esnd.<id>.name" / "esnd.<id>.desc".

@export var id: StringName
## Position in the garage list (after "Padrão").
@export var order: int = 0
## Sale type of docs/LOJA_PROPOSTA.md 1.1 (ShopCatalog.SO_IENE / IENE_OU_GEMA / SO_GEMA). IENE_OU_GEMA = yen in the
## garage, or the same item for gems (time shortcut) when the gem shop is on.
@export var sale_type: String = "iene_ou_gema"
## Rarity used for the gem price (ShopCatalog.gem_price_by_rarity / gem_only_price_by_rarity) and the price curve.
@export var rarity: String = "rara"
## Yen price today (curva_preco off); with the curve it scales like a part of the same rarity (EcoGame).
@export var yen: int = 0
## Colour of the card's sound signature (thumbnail) and of the sheet accents.
@export var accent: Color = Color(0.8, 0.8, 0.8, 1.0)
