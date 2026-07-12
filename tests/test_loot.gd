## Verifies loot rolling: guaranteed always drops, depth/boss/first-clear channels
## add rewards, reproducibility, and that a wiped run still pays out for progress.
extends TestCase


func _table() -> LootTableDef:
	return LootTableDef.from_dict({
		"id": "lt",
		"guaranteed": [
			{"pool": "GOLD", "min_qty": 100, "max_qty": 100, "drop_condition": "ALWAYS"},
		],
		"entries": [
			{"pool": "GOLD", "weight": 50, "min_qty": 10, "max_qty": 20, "drop_condition": "ALWAYS"},
			{"pool": "GEAR", "ref_id": "gear_x", "weight": 20, "min_qty": 1, "max_qty": 1, "drop_condition": "ALWAYS"},
			{"pool": "HERO_SHARD", "ref_id": "shard_x", "weight": 10, "min_qty": 1, "max_qty": 2, "drop_condition": "BOSS"},
			{"pool": "GEMS", "weight": 3, "min_qty": 2, "max_qty": 4, "drop_condition": "FIRST_CLEAR"},
		],
	})


func test_guaranteed_always_drops() -> void:
	var rewards := LootRoller.roll(_table(), null, {"rooms_cleared": 0, "boss_defeated": false, "first_clear": false}, 1)
	assert_eq(rewards.size(), 1, "only the guaranteed entry with zero progress")
	assert_eq(rewards[0]["pool"], "GOLD")


func test_full_clear_reward_count() -> void:
	# guaranteed(1) + rooms_cleared(3) + boss(1) + first_clear(1) = 6
	var rewards := LootRoller.roll(_table(), null, {"rooms_cleared": 3, "boss_defeated": true, "first_clear": true}, 1)
	assert_eq(rewards.size(), 6, "one reward per channel/depth")


func test_partial_run_still_pays_out() -> void:
	# Lost before the boss, cleared 2 rooms: guaranteed(1) + 2 draws = 3.
	var rewards := LootRoller.roll(_table(), null, {"rooms_cleared": 2, "boss_defeated": false, "first_clear": false}, 5)
	assert_eq(rewards.size(), 3, "cleared rooms still reward loot")


func test_rolls_are_reproducible() -> void:
	var ctx := {"rooms_cleared": 3, "boss_defeated": true, "first_clear": true}
	var a := LootRoller.roll(_table(), null, ctx, 777)
	var b := LootRoller.roll(_table(), null, ctx, 777)
	assert_eq(JSON.stringify(a), JSON.stringify(b), "same seed -> identical rewards")
