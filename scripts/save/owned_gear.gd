## A player-owned equipment instance (mutable, persisted). References a GearDef
## by id; carries its rolled main-stat value and random sub-stats.
class_name OwnedGear
extends RefCounted

var uid: String = ""
var def_id: String = ""
var level: int = 1
var main_stat_value: float = 0.0
var substats: Array = []          # Array of {"type": String, "value": float}
var locked: bool = false
var equipped_by: String = ""      # OwnedHero.uid, or "" if unequipped


static func from_dict(d: Dictionary) -> OwnedGear:
	var g := OwnedGear.new()
	g.uid = d.get("uid", "")
	g.def_id = d.get("def_id", "")
	g.level = int(d.get("level", 1))
	g.main_stat_value = float(d.get("main_stat_value", 0.0))
	g.substats = (d.get("substats", []) as Array).duplicate(true)
	g.locked = bool(d.get("locked", false))
	g.equipped_by = d.get("equipped_by", "")
	return g


func to_dict() -> Dictionary:
	return {
		"uid": uid,
		"def_id": def_id,
		"level": level,
		"main_stat_value": main_stat_value,
		"substats": substats.duplicate(true),
		"locked": locked,
		"equipped_by": equipped_by,
	}
