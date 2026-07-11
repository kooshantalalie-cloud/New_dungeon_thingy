## A single playable dungeon stage within a chapter, at a difficulty tier.
class_name DungeonDef
extends Resource

@export var id: String = ""
@export var chapter_id: String = ""
@export var stage_number: int = 1
@export var difficulty: String = "NORMAL"   # NORMAL/HARD/NIGHTMARE
@export var room_count_min: int = 5
@export var room_count_max: int = 8
@export var recommended_power: int = 0
@export var energy_cost: int = 1
@export var loot_table_id: String = ""
@export var boss_loot_table_id: String = ""


static func from_dict(d: Dictionary) -> DungeonDef:
	var dn := DungeonDef.new()
	dn.id = d.get("id", "")
	dn.chapter_id = d.get("chapter_id", "")
	dn.stage_number = int(d.get("stage_number", 1))
	dn.difficulty = d.get("difficulty", "NORMAL")
	dn.room_count_min = int(d.get("room_count_min", 5))
	dn.room_count_max = int(d.get("room_count_max", 8))
	dn.recommended_power = int(d.get("recommended_power", 0))
	dn.energy_cost = int(d.get("energy_cost", 1))
	dn.loot_table_id = d.get("loot_table_id", "")
	dn.boss_loot_table_id = d.get("boss_loot_table_id", "")
	return dn
