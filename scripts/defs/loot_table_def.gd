## A weighted loot table referenced by dungeons/rooms/bosses.
class_name LootTableDef
extends Resource

@export var id: String = ""
@export var entries: Array = []       # Array[LootEntry] (weighted roll pool)
@export var guaranteed: Array = []    # Array[LootEntry] (always dropped)


static func from_dict(d: Dictionary) -> LootTableDef:
	var t := LootTableDef.new()
	t.id = d.get("id", "")
	t.entries = _parse_entries(d.get("entries", []))
	t.guaranteed = _parse_entries(d.get("guaranteed", []))
	return t


static func _parse_entries(arr: Array) -> Array:
	var out: Array = []
	for e in arr:
		if typeof(e) == TYPE_DICTIONARY:
			out.append(LootEntry.from_dict(e))
	return out
