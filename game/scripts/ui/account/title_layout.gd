class_name TitleLayout
extends RefCounted
## T-521: pure rules of the title screen (no nodes, testable headless).
## - `art_rect`: where the key art (assets/ui/title/title_truck_pc.png, 1672x941, logo painted in) goes on any screen.
##   16:9 = plain cover (the whole picture). Wider screens (20:9 phones): the truck top and the logo must stay above
##   the button row, so the picture may be a bit smaller than "cover": the thin side gaps are filled by a darker
##   cover copy behind it (TitleScreen). Never stretched (one scale for x and y).
## - `should_show`: the title shows on EVERY opening of the game (first main menu of the session), never in headless
##   runs, screenshots of other screens or debug entries. `--title` forces it (captures), `--no-title` skips it.

const ART_PATH := "res://assets/ui/title/title_truck_pc.png"
## Rows of the picture (in its own pixels) that must always be visible: the top lamps of the truck ...
const TRUCK_TOP_Y: float = 20.0
## ... and the bottom of the logo in the bottom-right area where the buttons go (the red/chrome swoosh ends here).
const LOGO_BOTTOM_Y: float = 714.0
## Smallest picture width on a wide screen, as a fraction of the screen width (side gaps stay thin).
const MIN_WIDTH_FRAC: float = 0.9

## Debug entries that skip the title (they open a screen directly or take a picture of another screen).
const SKIP_PREFIXES: Array[String] = ["--shot=", "--screen=", "--demo-body=", "--campaign-demo=", "--menu-tour",
		"--menu-focus=", "--no-welcome", "--onboarding", "--no-title", "--profile-demo", "--cinema", "--legal"]


## Rect (screen units) of the picture for a screen of `view` units, a picture of `tex` pixels and `reserve` units at
## the bottom kept for the buttons (only the logo/truck band has to fit above it).
static func art_rect(view: Vector2, tex: Vector2, reserve: float) -> Rect2:
	if view.x <= 0.0 or view.y <= 0.0 or tex.x <= 0.0 or tex.y <= 0.0:
		return Rect2()
	var cover: float = maxf(view.x / tex.x, view.y / tex.y)
	var fit: float = (view.y - reserve) / (LOGO_BOTTOM_Y - TRUCK_TOP_Y)
	var s: float = minf(cover, maxf(fit, view.x / tex.x * MIN_WIDTH_FRAC))
	var size := tex * s
	var x: float = (view.x - size.x) * 0.5                    # centred (gaps on both sides or the same crop)
	var y: float = clampf(-TRUCK_TOP_Y * s, view.y - size.y, 0.0)   # truck top first; never a gap at the bottom
	if size.y < view.y:                                        # (only when even the width-limited scale is short)
		y = (view.y - size.y) * 0.5
	return Rect2(x, y, size.x, size.y)


## The darker copy behind the picture: plain cover, aligned like the picture (fills the side gaps).
static func back_rect(view: Vector2, tex: Vector2) -> Rect2:
	if view.x <= 0.0 or view.y <= 0.0 or tex.x <= 0.0 or tex.y <= 0.0:
		return Rect2()
	var s: float = maxf(view.x / tex.x, view.y / tex.y)
	var size := tex * s
	return Rect2((view.x - size.x) * 0.5, clampf(-TRUCK_TOP_Y * s, view.y - size.y, 0.0), size.x, size.y)


## Screen y of a picture row inside `rect` (tests and the layout check).
static func row_y(rect: Rect2, tex: Vector2, row: float) -> float:
	return rect.position.y + row * rect.size.y / tex.y


## True when the title must show now (`shown_this_session` = it already showed since the game opened).
static func should_show(args: PackedStringArray, headless: bool, shown_this_session: bool) -> bool:
	if "--title" in args:
		return true
	if headless or shown_this_session:
		return false
	for a in args:
		for p in SKIP_PREFIXES:
			if a.begins_with(p):
				return false
	return true
