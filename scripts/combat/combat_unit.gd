## A runtime combatant in the deterministic simulation. Built from a hero's
## computed stats or an enemy spec. Holds live HP, ult charge and attack
## cooldown. Pure data (no scene/node) so the sim is headless-testable.
class_name CombatUnit
extends RefCounted

const TEAM_HEROES := 0
const TEAM_ENEMIES := 1

var id: String = ""
var display_name: String = ""
var team: int = TEAM_HEROES
var element: String = "FIRE"

var max_hp: float = 1.0
var hp: float = 1.0
var atk: float = 0.0
var defense: float = 0.0
var atk_speed: float = 1.0
var crit_chance: float = 0.05
var crit_dmg: float = 1.5
var ult_charge_rate: float = 1.0

var ult_charge: float = 0.0
var cooldown: int = 0
var passive: AbilityDef = null
var ultimate: AbilityDef = null


func is_alive() -> bool:
	return hp > 0.0


func hp_fraction() -> float:
	return hp / max_hp if max_hp > 0.0 else 0.0


static func from_stats(unit_id: String, name: String, team_: int, element_: String, sb: StatBlock) -> CombatUnit:
	var u := CombatUnit.new()
	u.id = unit_id
	u.display_name = name
	u.team = team_
	u.element = element_
	u.max_hp = sb.hp
	u.hp = sb.hp
	u.atk = sb.atk
	u.defense = sb.defense
	u.atk_speed = sb.atk_speed
	u.crit_chance = sb.crit_chance
	u.crit_dmg = sb.crit_dmg
	u.ult_charge_rate = sb.ult_charge_rate
	return u


## Lightweight snapshot for the visualizer to draw this unit.
func to_view() -> Dictionary:
	return {"id": id, "name": display_name, "element": element, "team": team, "max_hp": max_hp}
