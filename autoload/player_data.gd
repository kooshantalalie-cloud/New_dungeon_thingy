## Owns the live PlayerProfile and mediates load/create/save. UI and services
## read state through here (never touch the save file directly).
## Autoload singleton "PlayerData".
extends Node

var profile: PlayerProfile

# Debounced autosave: batch rapid changes into at most one write per interval.
const AUTOSAVE_DEBOUNCE_SEC: float = 3.0
var _dirty: bool = false
var _debounce_accum: float = 0.0


func _ready() -> void:
	_load_or_create()


func _process(delta: float) -> void:
	if _dirty:
		_debounce_accum += delta
		if _debounce_accum >= AUTOSAVE_DEBOUNCE_SEC:
			_flush()


func _load_or_create() -> void:
	var p := SaveManager.load_profile()
	if p == null:
		profile = PlayerProfile.new_default(TimeService.now())
		profile.grant_starter_team()
		SaveManager.save_profile(profile)
		EventBus.profile_created.emit()
		print("[PlayerData] created new profile %s with starter team" % profile.player_id)
	else:
		profile = p
		var gained := profile.apply_energy_regen(TimeService.now())
		if gained > 0:
			EventBus.energy_changed.emit(profile.current_energy)
		EventBus.profile_loaded.emit()
		print("[PlayerData] loaded profile %s" % profile.player_id)


## Mark state changed; a save is flushed after the debounce window.
func mark_dirty() -> void:
	_dirty = true


## Force an immediate save (call on app pause/quit and after critical actions).
func save_now() -> bool:
	return _flush()


func _flush() -> bool:
	_dirty = false
	_debounce_accum = 0.0
	return SaveManager.save_profile(profile)


func _notification(what: int) -> void:
	# Guarantee a flush when the OS backgrounds or closes the app.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		if profile != null and _dirty:
			_flush()
