## Visual representation of one combatant during the replay. Placeholder art
## (a colored body tinted by element + name + HP bar); real sprites arrive later.
extends VBoxContainer

@onready var _body: ColorRect = $Body
@onready var _hp: ProgressBar = $HP
@onready var _name: Label = $Name

var unit_id: String = ""

const ELEMENT_COLORS := {
	"FIRE": Color(0.90, 0.35, 0.20),
	"WATER": Color(0.25, 0.55, 0.95),
	"NATURE": Color(0.35, 0.75, 0.35),
	"LIGHT": Color(0.95, 0.90, 0.55),
	"DARK": Color(0.55, 0.35, 0.70),
}


func setup(view: Dictionary) -> void:
	unit_id = view.get("id", "")
	_name.text = view.get("name", "?")
	_body.color = ELEMENT_COLORS.get(view.get("element", "FIRE"), Color.GRAY)
	_hp.max_value = 100.0
	_hp.value = 100.0


func set_hp(cur: float, maxv: float) -> void:
	_hp.value = (cur / maxv * 100.0) if maxv > 0.0 else 0.0


func flash(strength := 1.4) -> void:
	var t := create_tween()
	_body.modulate = Color(strength, strength, strength)
	t.tween_property(_body, "modulate", Color(1, 1, 1), 0.15)


func die() -> void:
	modulate = Color(0.3, 0.3, 0.3, 0.4)
