## A player-owned hero instance (mutable, persisted). References a HeroDef by id.
class_name OwnedHero
extends RefCounted

var uid: String = ""
var def_id: String = ""
var level: int = 1
var stars: int = 1
var equipped_gear: Dictionary = {}   # slot -> gear uid


static func from_dict(d: Dictionary) -> OwnedHero:
	var o := OwnedHero.new()
	o.uid = d.get("uid", "")
	o.def_id = d.get("def_id", "")
	o.level = int(d.get("level", 1))
	o.stars = int(d.get("stars", 1))
	o.equipped_gear = (d.get("equipped_gear", {}) as Dictionary).duplicate()
	return o


func to_dict() -> Dictionary:
	return {
		"uid": uid,
		"def_id": def_id,
		"level": level,
		"stars": stars,
		"equipped_gear": equipped_gear.duplicate(),
	}
