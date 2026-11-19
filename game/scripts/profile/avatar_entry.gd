class_name AvatarEntry
extends Resource
## T-485: one avatar of the Profile gallery (game/data/profile/avatars.tres). Data only.
##  - `id`: what the profile saves and what goes to the server in multiplayer (never a file of the player).
##  - `gender`: "m" | "f" (the two rows of the gallery).
##  - `image`: res:// of the picture (SVG or PNG). To use Marco's own art, point this to the new file (or overwrite the
##    file with the same name): no code changes.
##  - `face_crop`: true = a tall portrait (the protagonists' 4:5 busts): the game cuts the square of the face
##    (same cut as StageCard.face_crop); false = the picture is already square.

@export var id: String = ""
@export var gender: String = "m"
@export_file("*.svg", "*.png", "*.jpg", "*.webp") var image: String = ""
@export var face_crop: bool = false
