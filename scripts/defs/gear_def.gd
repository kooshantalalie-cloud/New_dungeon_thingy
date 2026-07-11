## Static definition (template) of an equipment piece.
## Player-owned instances are `OwnedGear` (with rolled sub-stats).
class_name GearDef
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var slot: String = "WEAPON"     # WEAPON/ARMOR/RING/ARTIFACT
@export var rarity: String = "COMMON"   # COMMON/RARE/EPIC/LEGENDARY
@export var main_stat_type: String = "atk"
@export var main_stat_base: float = 0.0
@export var main_stat_growth: float = 0.0
@export var possible_substats: Array = []
@export var set_id: String = ""
@export var sprite_path: String = ""


static func from_dict(d: Dictionary) -> GearDef:
	var g := GearDef.new()
	g.id = d.get("id", "")
	g.name = d.get("name", "")
	g.slot = d.get("slot", "WEAPON")
	g.rarity = d.get("rarity", "COMMON")
	g.main_stat_type = d.get("main_stat_type", "atk")
	g.main_stat_base = float(d.get("main_stat_base", 0.0))
	g.main_stat_growth = float(d.get("main_stat_growth", 0.0))
	g.possible_substats = (d.get("possible_substats", []) as Array).duplicate()
	g.set_id = d.get("set_id", "")
	g.sprite_path = d.get("sprite_path", "")
	return g
