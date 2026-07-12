## Post-run reward screen. Reads the last run/rewards from RunService.
extends Control

@onready var _title: Label = $Panel/VBox/Title
@onready var _summary: Label = $Panel/VBox/Summary
@onready var _rewards: Label = $Panel/VBox/Rewards
@onready var _continue: Button = $Panel/VBox/ContinueButton


func _ready() -> void:
	var res: CombatResult = RunService.last_result
	var rewards: Array = RunService.last_rewards

	var won := res != null and res.is_win()
	_title.text = "★ VICTORY ★" if won else "DEFEAT"
	if res != null:
		_summary.text = "Rooms cleared: %d / %d%s" % [res.rooms_cleared, res.total_rooms, "     Boss slain!" if res.boss_defeated else ""]
	else:
		_summary.text = ""

	var lines: Array[String] = []
	for r in rewards:
		var ref: String = r.get("ref_id", "")
		var suffix := "  (%s)" % ref if ref != "" else ""
		lines.append("+ %d  %s%s" % [int(r.get("qty", 0)), r.get("pool", "?"), suffix])
	_rewards.text = "\n".join(lines) if not lines.is_empty() else "No rewards this time."

	_continue.pressed.connect(func(): get_tree().change_scene_to_file("res://ui/screens/battle_select/battle_select.tscn"))
