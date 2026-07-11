## Verifies the content pipeline: JSON loads into typed defs and cross-references
## resolve. Instantiates ContentDB directly (no autoload needed for load_all).
extends TestCase


func _make_db() -> Object:
	var db = load("res://autoload/content_db.gd").new()
	db.load_all()
	return db


func test_content_loads() -> void:
	var db := _make_db()
	assert_gt(db.heroes.size(), 1, "at least 2 heroes")
	assert_gt(db.enemies.size(), 1, "at least 2 enemies")
	assert_true(db.dungeons.size() >= 1, "at least 1 dungeon")
	assert_true(db.loot_tables.size() >= 1, "at least 1 loot table")
	db.free()


func test_hero_fields_parse() -> void:
	var db := _make_db()
	var ignis: HeroDef = db.get_hero("hero_ignis")
	assert_ne(ignis, null, "ignis loaded")
	assert_eq(ignis.rarity, "LEGENDARY")
	assert_eq(ignis.element, "FIRE")
	assert_gt(ignis.base_stats.hp, 0.0, "stat block parsed")
	assert_eq(ignis.shard_item_id, "shard_hero_ignis", "shard id defaulted")
	db.free()


func test_no_dangling_references() -> void:
	var db := _make_db()
	var errs: Array = db.validate()
	assert_eq(errs.size(), 0, "content validation clean")
	db.free()


func test_loot_table_entries_parse() -> void:
	var db := _make_db()
	var lt: LootTableDef = db.get_loot_table("loot_crypt_normal")
	assert_ne(lt, null)
	assert_gt(lt.entries.size(), 0, "entries parsed")
	assert_gt(lt.guaranteed.size(), 0, "guaranteed parsed")
	assert_true(lt.entries[0] is LootEntry, "entry is typed LootEntry")
	db.free()
