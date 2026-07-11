## A value object holding a full set of combat stats.
## Reused by heroes (base + per-level growth) and enemies.
class_name StatBlock
extends Resource

@export var hp: float = 0.0
@export var atk: float = 0.0
@export var defense: float = 0.0        # "DEF" in design docs (defense is a clearer identifier)
@export var atk_speed: float = 1.0
@export var crit_chance: float = 0.05
@export var crit_dmg: float = 1.5
@export var ult_charge_rate: float = 1.0


static func from_dict(d: Dictionary) -> StatBlock:
	var s := StatBlock.new()
	s.hp = float(d.get("hp", 0.0))
	s.atk = float(d.get("atk", 0.0))
	s.defense = float(d.get("def", d.get("defense", 0.0)))
	s.atk_speed = float(d.get("atk_speed", 1.0))
	s.crit_chance = float(d.get("crit_chance", 0.05))
	s.crit_dmg = float(d.get("crit_dmg", 1.5))
	s.ult_charge_rate = float(d.get("ult_charge_rate", 1.0))
	return s


func to_dict() -> Dictionary:
	return {
		"hp": hp,
		"atk": atk,
		"def": defense,
		"atk_speed": atk_speed,
		"crit_chance": crit_chance,
		"crit_dmg": crit_dmg,
		"ult_charge_rate": ult_charge_rate,
	}
