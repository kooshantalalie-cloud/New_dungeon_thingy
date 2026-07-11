## Loads all static content from res://data/**/*.json into id-keyed dictionaries
## at boot and validates cross-references. Read-only at runtime.
## Autoload singleton "ContentDB".
##
## Content is authored as JSON (not .tres) so it can be edited/added without the
## Godot editor and, later, driven by remote config. See docs/DECISIONS.md.
extends Node

var heroes: Dictionary = {}
var enemies: Dictionary = {}
var abilities: Dictionary = {}
var gear: Dictionary = {}
var chapters: Dictionary = {}
var dungeons: Dictionary = {}
var loot_tables: Dictionary = {}

var _errors: Array[String] = []


func _ready() -> void:
	load_all()
	var errs := validate()
	if errs.is_empty():
		print("[ContentDB] loaded OK: %d heroes, %d enemies, %d abilities, %d gear, %d chapters, %d dungeons, %d loot tables" % [
			heroes.size(), enemies.size(), abilities.size(), gear.size(),
			chapters.size(), dungeons.size(), loot_tables.size()])
	else:
		push_warning("[ContentDB] loaded with %d validation error(s)" % errs.size())


func load_all() -> void:
	# Each def type is parsed via its static `from_dict`, passed as a Callable.
	heroes = _load_dir("res://data/heroes", HeroDef.from_dict)
	enemies = _load_dir("res://data/enemies", EnemyDef.from_dict)
	abilities = _load_dir("res://data/abilities", AbilityDef.from_dict)
	gear = _load_dir("res://data/gear", GearDef.from_dict)
	chapters = _load_dir("res://data/chapters", ChapterDef.from_dict)
	dungeons = _load_dir("res://data/dungeons", DungeonDef.from_dict)
	loot_tables = _load_dir("res://data/loot_tables", LootTableDef.from_dict)


func _load_dir(path: String, parser: Callable) -> Dictionary:
	var out: Dictionary = {}
	var dir := DirAccess.open(path)
	if dir == null:
		push_warning("[ContentDB] missing data dir: %s" % path)
		return out
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".json"):
			var full := path + "/" + fname
			var text := FileAccess.get_file_as_string(full)
			var parsed: Variant = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY:
				var def = parser.call(parsed)
				if def.id == "":
					push_warning("[ContentDB] empty id in %s" % full)
				else:
					out[def.id] = def
			else:
				push_warning("[ContentDB] invalid JSON: %s" % full)
		fname = dir.get_next()
	dir.list_dir_end()
	return out


## Returns a list of dangling-reference / integrity errors (empty == clean).
func validate() -> Array[String]:
	_errors.clear()

	for h in heroes.values():
		if h.passive_id != "" and not abilities.has(h.passive_id):
			_err("hero '%s' references missing passive '%s'" % [h.id, h.passive_id])
		if h.ultimate_id != "" and not abilities.has(h.ultimate_id):
			_err("hero '%s' references missing ultimate '%s'" % [h.id, h.ultimate_id])

	for e in enemies.values():
		for aid in e.ability_ids:
			if not abilities.has(aid):
				_err("enemy '%s' references missing ability '%s'" % [e.id, aid])

	for c in chapters.values():
		for eid in c.enemy_pool:
			if not enemies.has(eid):
				_err("chapter '%s' references missing enemy '%s'" % [c.id, eid])
		if c.boss_id != "" and not enemies.has(c.boss_id):
			_err("chapter '%s' references missing boss '%s'" % [c.id, c.boss_id])
		if c.mini_boss_id != "" and not enemies.has(c.mini_boss_id):
			_err("chapter '%s' references missing mini_boss '%s'" % [c.id, c.mini_boss_id])

	for dn in dungeons.values():
		if not chapters.has(dn.chapter_id):
			_err("dungeon '%s' references missing chapter '%s'" % [dn.id, dn.chapter_id])
		if dn.loot_table_id != "" and not loot_tables.has(dn.loot_table_id):
			_err("dungeon '%s' references missing loot table '%s'" % [dn.id, dn.loot_table_id])
		if dn.boss_loot_table_id != "" and not loot_tables.has(dn.boss_loot_table_id):
			_err("dungeon '%s' references missing boss loot table '%s'" % [dn.id, dn.boss_loot_table_id])

	for lt in loot_tables.values():
		for entry in (lt.entries + lt.guaranteed):
			if entry.pool == "GEAR" and entry.ref_id != "" and not gear.has(entry.ref_id):
				_err("loot table '%s' references missing gear '%s'" % [lt.id, entry.ref_id])

	for msg in _errors:
		push_warning("[ContentDB] validation: %s" % msg)
	return _errors


func _err(msg: String) -> void:
	_errors.append(msg)


# --- Convenience accessors ---
func get_hero(id: String) -> HeroDef: return heroes.get(id, null)
func get_enemy(id: String) -> EnemyDef: return enemies.get(id, null)
func get_dungeon(id: String) -> DungeonDef: return dungeons.get(id, null)
func get_loot_table(id: String) -> LootTableDef: return loot_tables.get(id, null)
