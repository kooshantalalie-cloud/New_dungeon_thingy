## Low-level, autoload-free save file I/O: crash-safe atomic writes plus an
## integrity signature. Kept as a static class so it is unit-testable without
## the SaveManager autoload (see docs/07_SAVE_SYSTEM.md §3, §6).
class_name SaveIO
extends RefCounted

# Obfuscation salt for the integrity signature. NOTE: an offline client can
# never keep a secret perfectly; this only deters casual save-editing. True
# validation is the (future) server's job for competitive features.
const SIG_SALT: String = "dungeon_daddy_sig_v1"


## SHA-256 over (text + salt), hex-encoded. Deterministic.
static func compute_sig(text: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update((text + SIG_SALT).to_utf8_buffer())
	return ctx.finish().hex_encode()


static func ensure_dir(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)


## Atomically write `text` to `final_path`:
##   write .tmp -> verify readback -> rotate existing to .bak -> rename .tmp.
## A crash at any step leaves the previous good file (or its .bak) intact.
static func write_atomic(final_path: String, text: String) -> bool:
	ensure_dir(final_path.get_base_dir())
	var tmp := final_path + ".tmp"
	var bak := final_path + ".bak"

	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveIO: cannot open tmp for write: %s (err %d)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(text)
	f.flush()
	f.close()

	# Verify the temp file reads back byte-for-byte before we touch the live file.
	var check := FileAccess.open(tmp, FileAccess.READ)
	if check == null:
		return false
	var read_back := check.get_as_text()
	check.close()
	if read_back != text:
		push_error("SaveIO: tmp verification mismatch")
		return false

	# Rotate the current live file to backup, then swap tmp -> live.
	if FileAccess.file_exists(final_path):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(final_path, bak)
	DirAccess.rename_absolute(tmp, final_path)
	return true


static func read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var t := f.get_as_text()
	f.close()
	return t
