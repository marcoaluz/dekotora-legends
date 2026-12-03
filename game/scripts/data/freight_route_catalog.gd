class_name FreightRouteCatalog
extends RefCounted
## T-513: where the freight routes live (data/freight_routes/<id>.tres, FreightRouteDef). Pure (no scene tree). Exported
## builds list "<name>.tres.remap". Ids in order r01, r02...

const DIR := "res://data/freight_routes/"

## Root folder (tests point it to user://; the game never changes it).
static var root: String = DIR


static func path_of(id: String) -> String:
	return root + id + ".tres"


static func exists(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_of(id))


static func find(id: String) -> FreightRouteDef:
	return load(path_of(id)) as FreightRouteDef if exists(id) else null


static func ids() -> Array[String]:
	var out: Array[String] = []
	if DirAccess.open(root) == null:
		return out
	for f in DirAccess.get_files_at(root):
		var name: String = f.trim_suffix(".remap")
		if name.ends_with(".tres"):
			out.append(name.get_basename())
	out.sort()
	return out


static func all() -> Array[FreightRouteDef]:
	var out: Array[FreightRouteDef] = []
	for id in ids():
		var r: FreightRouteDef = find(id)
		if r != null:
			out.append(r)
	return out


## Freight routes whose base stretch is `route_id` (in id order).
static func of_stretch(route_id: String) -> Array[FreightRouteDef]:
	var out: Array[FreightRouteDef] = []
	for r in all():
		if String(r.route_id) == route_id:
			out.append(r)
	return out


## T-584: the routes of `route_id` the freight market shows in the running edition (the demo hides routes without music).
static func shown_of_stretch(route_id: String) -> Array[FreightRouteDef]:
	var out: Array[FreightRouteDef] = []
	var ed: EditionDef = GameEdition.current()
	for r in of_stretch(route_id):
		if ed.allows_freight(r):
			out.append(r)
	return out


static func save(r: FreightRouteDef) -> int:
	var err: int = ResourceSaver.save(r, path_of(String(r.id)))
	if err == OK:
		r.take_over_path(path_of(String(r.id)))
	return err
