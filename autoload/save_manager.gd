## Persists / restores the PlayerProfile. Wraps SaveIO (atomic writes + signature)
## and SaveMigrations. Autoload singleton "SaveManager".
##
## File layout in user://save/:
##   profile.sav      -> live save   {"v":N,"data":"<json>","sig":"<sha256>"}
##   profile.sav.bak  -> previous good save (auto-rollback target)
## The signed payload stores `data` as an exact JSON *string*, so the signature
## verifies byte-for-byte with no float-formatting ambiguity.
extends Node

const SAVE_PATH: String = "user://save/profile.sav"
const BAK_PATH: String = "user://save/profile.sav.bak"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BAK_PATH)


func save_profile(profile: PlayerProfile) -> bool:
	profile.last_seen = TimeService.now()
	var data_text := JSON.stringify(profile.to_dict())
	var payload := {
		"v": GameConfig.SAVE_VERSION,
		"data": data_text,
		"sig": SaveIO.compute_sig(data_text),
	}
	var ok := SaveIO.write_atomic(SAVE_PATH, JSON.stringify(payload))
	if ok:
		EventBus.save_written.emit()
	else:
		push_error("[SaveManager] save failed")
	return ok


## Returns a PlayerProfile, or null if no valid save exists anywhere.
func load_profile() -> PlayerProfile:
	var p := _try_load(SAVE_PATH)
	if p == null:
		p = _try_load(BAK_PATH)
		if p != null:
			push_warning("[SaveManager] primary save unreadable; restored from backup")
			EventBus.save_restored_from_backup.emit()
	return p


func _try_load(path: String) -> PlayerProfile:
	var text := SaveIO.read_text(path)
	if text == "":
		return null
	var outer: Variant = JSON.parse_string(text)
	if typeof(outer) != TYPE_DICTIONARY:
		push_warning("[SaveManager] corrupt outer payload: %s" % path)
		return null
	var data_text: Variant = outer.get("data", "")
	if typeof(data_text) != TYPE_STRING or data_text == "":
		return null
	var expected := SaveIO.compute_sig(data_text)
	if outer.get("sig", "") != expected:
		# Phase 0: don't brick the player on mismatch (could be a legit restore);
		# flag it and continue with sanity clamps happening in services.
		push_warning("[SaveManager] signature mismatch (tampered/corrupt): %s" % path)
		EventBus.save_tamper_detected.emit()
	var data: Variant = JSON.parse_string(data_text)
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("[SaveManager] corrupt inner data: %s" % path)
		return null
	data = SaveMigrations.migrate(data)
	return PlayerProfile.from_dict(data)
