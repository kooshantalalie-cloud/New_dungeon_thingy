## Minimal Phase 1 dungeon-select: shows the dungeon, team vs recommended power,
## energy, and enters a run. Expands into the full chapter carousel later.
extends Control

const DUNGEON_ID := "dungeon_crypt_1"

@onready var _title: Label = $Panel/VBox/Title
@onready var _info: Label = $Panel/VBox/Info
@onready var _power: Label = $Panel/VBox/Power
@onready var _energy: Label = $Panel/VBox/Energy
@onready var _msg: Label = $Panel/VBox/Message
@onready var _enter: Button = $Panel/VBox/EnterButton


func _ready() -> void:
	_enter.pressed.connect(_on_enter)
	EventBus.energy_changed.connect(func(_v: int): _refresh())
	EventBus.currency_changed.connect(func(_k: String, _v: int): _refresh())
	_refresh()


func _refresh() -> void:
	var d: DungeonDef = ContentDB.get_dungeon(DUNGEON_ID)
	var p := PlayerData.profile
	var chapter: ChapterDef = ContentDB.chapters.get(d.chapter_id, null)
	_title.text = "%s — Stage %d" % [chapter.name if chapter else "Dungeon", d.stage_number]
	_info.text = "Difficulty: %s     Energy cost: %d" % [d.difficulty, d.energy_cost]
	_power.text = "Team Power %d   /   Recommended %d" % [RunService.team_power(p), d.recommended_power]
	_energy.text = "Energy %d/%d      Gold %d      Gems %d" % [p.current_energy, GameConfig.ENERGY_MAX, p.get_currency("gold"), p.get_currency("gems")]
	_msg.text = ""


func _on_enter() -> void:
	var res := RunService.start_run(DUNGEON_ID)
	if not res.get("ok", false):
		_msg.text = _reason_text(res.get("reason", "unknown"))
		return
	get_tree().change_scene_to_file("res://combat_scene/combat.tscn")


func _reason_text(reason: String) -> String:
	match reason:
		"not_enough_energy": return "Not enough energy — come back after it regenerates."
		"no_team": return "You have no heroes in your formation."
		_: return "Cannot start run (%s)." % reason
