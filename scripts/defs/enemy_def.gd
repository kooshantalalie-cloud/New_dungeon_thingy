## Static definition of an enemy (or boss). Reuses the same combat components
## as heroes; archetype maps to shared AI in Phase 1.
class_name EnemyDef
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var archetype: String = "BRUTE"   # BRUTE/SHOOTER/CASTER/SWARM/HEALER
@export var element: String = "FIRE"
@export var base_stats: StatBlock
@export var ability_ids: Array = []
@export var is_boss: bool = false
@export var boss_phases: Array = []       # raw phase dicts, used in Phase 1
@export var sprite_path: String = ""


static func from_dict(d: Dictionary) -> EnemyDef:
	var e := EnemyDef.new()
	e.id = d.get("id", "")
	e.name = d.get("name", "")
	e.archetype = d.get("archetype", "BRUTE")
	e.element = d.get("element", "FIRE")
	e.base_stats = StatBlock.from_dict(d.get("base_stats", {}))
	e.ability_ids = (d.get("ability_ids", []) as Array).duplicate()
	e.is_boss = bool(d.get("is_boss", false))
	e.boss_phases = (d.get("boss_phases", []) as Array).duplicate(true)
	e.sprite_path = d.get("sprite_path", "")
	return e
