## Replays a CombatResult produced by CombatResolver. It renders no logic of its
## own — it steps a virtual tick clock and applies the recorded events, so the
## visualization is a faithful (and skippable) playback of the decided fight.
extends Control

const UnitViewScene := preload("res://combat_scene/unit_view.tscn")
const DamageNumberScene := preload("res://combat_scene/damage_number.tscn")

@onready var _enemy_row: HBoxContainer = $Layout/EnemyRow
@onready var _hero_row: HBoxContainer = $Layout/HeroRow
@onready var _room_label: Label = $Layout/TopBar/RoomLabel
@onready var _speed_label: Label = $Layout/TopBar/SpeedLabel
@onready var _fx: Control = $FX

var _result: CombatResult
var _log: Array = []
var _ev: int = 0
var _vtick: float = 0.0
var _speed: float = 1.0
var _paused: bool = false
var _finished: bool = false

var _hero_views: Dictionary = {}   # id -> unit_view instance
var _enemy_views: Dictionary = {}  # id -> unit_view instance (rebuilt each room)


func _ready() -> void:
	_result = RunService.last_result
	if _result == null:
		_goto_victory()
		return
	_log = _result.event_log
	for v in _result.heroes_view:
		var uv = UnitViewScene.instantiate()
		_hero_row.add_child(uv)
		uv.setup(v)
		_hero_views[v["id"]] = uv

	$Layout/Controls/Speed1.pressed.connect(func(): _set_speed(1.0))
	$Layout/Controls/Speed2.pressed.connect(func(): _set_speed(2.0))
	$Layout/Controls/Speed3.pressed.connect(func(): _set_speed(3.0))
	$Layout/Controls/PauseBtn.pressed.connect(_toggle_pause)
	$Layout/Controls/SkipBtn.pressed.connect(_skip)
	_set_speed(1.0)


func _process(delta: float) -> void:
	if _finished or _paused:
		return
	_vtick += delta * _speed * float(GameConfig.TICKS_PER_SECOND)
	while _ev < _log.size() and int(_log[_ev].get("tick", 0)) <= int(_vtick):
		_apply_event(_log[_ev])
		_ev += 1
	if _ev >= _log.size():
		_finish()


func _apply_event(ev: Dictionary) -> void:
	match ev.get("t", ""):
		"room_start": _on_room_start(ev)
		"dmg": _on_hit(ev, false)
		"heal": _on_hit(ev, true)
		"death": _on_death(ev)
		"ult": _on_ult(ev)


func _on_room_start(ev: Dictionary) -> void:
	_room_label.text = "Room %d%s" % [int(ev.get("room", 0)) + 1, "  —  BOSS" if ev.get("boss", false) else ""]
	for c in _enemy_row.get_children():
		c.queue_free()
	_enemy_views.clear()
	for v in ev.get("enemies", []):
		var uv = UnitViewScene.instantiate()
		_enemy_row.add_child(uv)
		uv.setup(v)
		_enemy_views[v["id"]] = uv


func _on_hit(ev: Dictionary, heal: bool) -> void:
	var uv = _view_for(ev.get("dst", ""))
	if uv == null:
		return
	uv.set_hp(float(ev.get("dst_hp", 0.0)), float(ev.get("dst_max", 1.0)))
	uv.flash()
	_pop_number(uv, int(ev.get("amt", 0)), bool(ev.get("crit", false)), heal)


func _on_death(ev: Dictionary) -> void:
	var uv = _view_for(ev.get("id", ""))
	if uv != null:
		uv.die()


func _on_ult(ev: Dictionary) -> void:
	var uv = _view_for(ev.get("src", ""))
	if uv != null:
		uv.flash(2.0)


func _view_for(id: String):
	if _hero_views.has(id):
		return _hero_views[id]
	return _enemy_views.get(id, null)


func _pop_number(uv: Control, amount: int, crit: bool, heal: bool) -> void:
	var dn = DamageNumberScene.instantiate()
	_fx.add_child(dn)
	dn.position = uv.global_position + Vector2(uv.size.x * 0.5, 0.0)
	dn.show_amount(amount, crit, heal)


func _set_speed(s: float) -> void:
	_speed = s
	_speed_label.text = "x%d" % int(s)


func _toggle_pause() -> void:
	_paused = not _paused
	$Layout/Controls/PauseBtn.text = "Resume" if _paused else "Pause"


func _skip() -> void:
	# Fast-forward: apply all remaining events instantly, then finish.
	while _ev < _log.size():
		_apply_event(_log[_ev])
		_ev += 1
	_finish()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	await get_tree().create_timer(0.6).timeout
	_goto_victory()


func _goto_victory() -> void:
	get_tree().change_scene_to_file("res://ui/screens/victory/victory.tscn")
