## Definition of a passive or ultimate ability.
## In Phase 0 `effects` is stored as a raw Array of dictionaries; a typed
## Effect class + AbilityRunner arrive in Phase 1 (combat).
class_name AbilityDef
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var type: String = "PASSIVE"   # PASSIVE / ULTIMATE
@export var target: String = "SELF"
@export var description: String = ""
@export var effects: Array = []        # raw effect dicts, typed in Phase 1


static func from_dict(d: Dictionary) -> AbilityDef:
	var a := AbilityDef.new()
	a.id = d.get("id", "")
	a.name = d.get("name", "")
	a.type = d.get("type", "PASSIVE")
	a.target = d.get("target", "SELF")
	a.description = d.get("description", "")
	a.effects = (d.get("effects", []) as Array).duplicate(true)
	return a
