## Verifies dungeon assembly: seeded reproducibility, room count within range,
## and boss placement in the final room.
extends TestCase


func _fixtures() -> Dictionary:
	var grunt := EnemyDef.from_dict({
		"id": "e_grunt", "name": "Grunt", "element": "DARK",
		"base_stats": {"hp": 100, "atk": 10, "def": 5, "atk_speed": 1},
	})
	var boss := EnemyDef.from_dict({
		"id": "e_boss", "name": "Boss", "element": "DARK", "is_boss": true,
		"base_stats": {"hp": 2000, "atk": 40, "def": 20, "atk_speed": 1},
	})
	var chapter := ChapterDef.from_dict({
		"id": "c1", "order": 1, "enemy_pool": ["e_grunt"],
		"boss_id": "e_boss", "mini_boss_id": "e_grunt",
	})
	var dungeon := DungeonDef.from_dict({
		"id": "d1", "chapter_id": "c1", "stage_number": 1,
		"room_count_min": 5, "room_count_max": 7, "difficulty": "NORMAL",
	})
	return {"enemy_defs": {"e_grunt": grunt, "e_boss": boss}, "chapter": chapter, "dungeon": dungeon}


func test_room_count_in_range() -> void:
	var fx := _fixtures()
	var rooms := DungeonBuilder.build(fx.dungeon, fx.chapter, fx.enemy_defs, 42)
	assert_true(rooms.size() >= 5 and rooms.size() <= 7, "room count within template range")


func test_seeded_build_is_reproducible() -> void:
	var fx := _fixtures()
	var a := DungeonBuilder.build(fx.dungeon, fx.chapter, fx.enemy_defs, 99)
	var b := DungeonBuilder.build(fx.dungeon, fx.chapter, fx.enemy_defs, 99)
	assert_eq(a.size(), b.size(), "same seed -> same room count")
	for i in range(a.size()):
		assert_eq(a[i]["type"], b[i]["type"], "same room types in order")
		assert_eq((a[i]["enemies"] as Array).size(), (b[i]["enemies"] as Array).size(), "same enemy counts")


func test_final_room_is_boss() -> void:
	var fx := _fixtures()
	var rooms := DungeonBuilder.build(fx.dungeon, fx.chapter, fx.enemy_defs, 7)
	var last: Dictionary = rooms[rooms.size() - 1]
	assert_eq(last["type"], "BOSS")
	assert_true(last["is_boss"], "final room flagged as boss")
	assert_true((last["enemies"] as Array).size() >= 1, "boss room has an enemy")
	assert_true(last["enemies"][0]["is_boss"], "the enemy is the boss")
