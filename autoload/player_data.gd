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
	var is_new := p == null
	if is_new:
		p = PlayerProfile.new_default(TimeService.now())
	profile = p

	# Ensure the account always has its starter team. This covers brand-new
	# profiles AND older saves created before starter heroes existed (backfill),
	# so an empty roster can never soft-lock the player out of running dungeons.
	var backfilled := false
	if profile.heroes.is_empty():
		profile.grant_starter_team()
		backfilled = true

	if is_new:
		SaveManager.save_profile(profile)
		EventBus.profile_created.emit()
		print("[PlayerData] created new profile %s with starter team" % profile.player_id)
	else:
		var gained := profile.apply_energy_regen(TimeService.now())
		if gained > 0:
			EventBus.energy_changed.emit(profile.current_energy)
		if backfilled:
			SaveManager.save_profile(profile)
			print("[PlayerData] backfilled starter team into existing profile %s" % profile.player_id)
		EventBus.profile_loaded.emit()
		print("[PlayerData] loaded profile %s (%d heroes)" % [profile.player_id, profile.heroes.size()])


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
