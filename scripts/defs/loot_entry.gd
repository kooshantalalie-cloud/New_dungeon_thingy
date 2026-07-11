## One weighted entry in a loot table. The single reward primitive reused by
## loot tables, quests, shop, battle pass and events (see docs/06_DATABASE.md §2.9).
class_name LootEntry
extends Resource

@export var pool: String = "GOLD"      # GOLD/GEMS/GEAR/HERO_SHARD/HERO_XP/EVENT_TOKEN/CHEST/DUST
@export var ref_id: String = ""        # specific item id (for GEAR / HERO_SHARD / CHEST)
@export var weight: float = 1.0
@export var min_qty: int = 1
@export var max_qty: int = 1
@export var drop_condition: String = "ALWAYS"   # ALWAYS/BOSS/MINI_BOSS/FIRST_CLEAR/RARE_ROLL
@export var pity_group: String = ""


static func from_dict(d: Dictionary) -> LootEntry:
	var e := LootEntry.new()
	e.pool = d.get("pool", "GOLD")
	e.ref_id = d.get("ref_id", "")
	e.weight = float(d.get("weight", 1.0))
	e.min_qty = int(d.get("min_qty", 1))
	e.max_qty = int(d.get("max_qty", 1))
	e.drop_condition = d.get("drop_condition", "ALWAYS")
	e.pity_group = d.get("pity_group", "")
	return e


func to_dict() -> Dictionary:
	return {
		"pool": pool,
		"ref_id": ref_id,
		"weight": weight,
		"min_qty": min_qty,
		"max_qty": max_qty,
		"drop_condition": drop_condition,
		"pity_group": pity_group,
	}
