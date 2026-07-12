## Rolls rewards from loot tables based on how far the run got. Deterministic
## given the seed. Guarantees every run yields something (no empty runs — see
## docs/01_GAME_DESIGN.md §12) and scales expected value with depth and bosses.
##
## Returns an Array of reward dicts: { "pool", "ref_id", "qty" } — the same
## reward primitive EconomyService.grant() consumes.
class_name LootRoller
extends RefCounted


static func roll(table: LootTableDef, boss_table: LootTableDef, context: Dictionary, seed: int) -> Array:
	var rng := Rng.new(seed)
	var rewards: Array = []
	if table == null:
		return rewards

	var rooms_cleared: int = int(context.get("rooms_cleared", 0))
	var boss_defeated: bool = bool(context.get("boss_defeated", false))
	var first_clear: bool = bool(context.get("first_clear", false))

	# 1) Guaranteed entries always drop.
	for e in table.guaranteed:
		rewards.append(_roll_entry(e, rng))

	# 2) One weighted "ALWAYS" draw per cleared room (loot scales with depth).
	var always := _eligible(table.entries, ["ALWAYS"])
	for i in range(max(0, rooms_cleared)):
		var picked := _weighted_draw(always, rng)
		if picked != null:
			rewards.append(_roll_entry(picked, rng))

	# 3) Boss channel: BOSS entries from the boss table (best value) if boss died.
	if boss_defeated:
		var boss_src := boss_table if boss_table != null else table
		var boss_pool := _eligible(boss_src.entries, ["BOSS", "ALWAYS"])
		var picked := _weighted_draw(boss_pool, rng)
		if picked != null:
			rewards.append(_roll_entry(picked, rng))

	# 4) First-clear bonus.
	if first_clear:
		var fc := _eligible(table.entries, ["FIRST_CLEAR"])
		var picked := _weighted_draw(fc, rng)
		if picked != null:
			rewards.append(_roll_entry(picked, rng))

	return rewards


static func _eligible(entries: Array, conditions: Array) -> Array:
	var out: Array = []
	for e in entries:
		if conditions.has(e.drop_condition):
			out.append(e)
	return out


static func _weighted_draw(entries: Array, rng: Rng) -> LootEntry:
	if entries.is_empty():
		return null
	var weights: Array = []
	for e in entries:
		weights.append(e.weight)
	var idx := rng.weighted_pick(weights)
	return entries[idx] if idx >= 0 else null


static func _roll_entry(e: LootEntry, rng: Rng) -> Dictionary:
	var qty := rng.randi_range(e.min_qty, e.max_qty)
	return {"pool": e.pool, "ref_id": e.ref_id, "qty": qty}
