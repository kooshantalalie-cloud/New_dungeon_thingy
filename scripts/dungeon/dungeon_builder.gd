## Assembles a concrete room list for a run from a dungeon template (seeded, so
## reproducible). Templated — not free-form procedural — to guarantee the ~2-3
## minute length and a fair curve (see docs/01_GAME_DESIGN.md §10).
##
## Output: Array of room dicts consumed by CombatResolver:
##   { "type": "NORMAL"/"MINI_BOSS"/"BOSS", "is_boss": bool, "enemies": Array[spec] }
## spec = { id, name, element, stats: StatBlock, passive_id, ultimate_id, is_boss }
class_name DungeonBuilder
extends RefCounted


static func build(dungeon: DungeonDef, chapter: ChapterDef, enemy_defs: Dictionary, seed: int) -> Array:
	var rng := Rng.new(seed)
	var rooms: Array = []

	var count: int = rng.randi_range(dungeon.room_count_min, dungeon.room_count_max)
	count = max(count, 3)  # need room for at least a normal, a mini-boss and a boss

	# Layout: [normal ...] [mini-boss] [normal ...] [final boss]
	var mini_boss_at := int(count / 2)
	var scale := GameConfig.difficulty_multiplier(dungeon.difficulty) * (1.0 + GameConfig.ENEMY_STAGE_SCALE * float(max(0, dungeon.stage_number - 1)))

	for i in range(count):
		if i == count - 1:
			rooms.append(_boss_room(chapter, enemy_defs, scale, "BOSS", i))
		elif i == mini_boss_at:
			rooms.append(_mini_boss_room(chapter, enemy_defs, scale, i))
		else:
			rooms.append(_normal_room(chapter, enemy_defs, scale, rng, i))
	return rooms


static func _normal_room(chapter: ChapterDef, enemy_defs: Dictionary, scale: float, rng: Rng, room_i: int) -> Dictionary:
	var enemies: Array = []
	var n := rng.randi_range(GameConfig.NORMAL_ROOM_ENEMY_MIN, GameConfig.NORMAL_ROOM_ENEMY_MAX)
	var pool: Array = chapter.enemy_pool
	for k in range(n):
		if pool.is_empty():
			break
		var def_id: String = pool[rng.randi_range(0, pool.size() - 1)]
		var spec := _spec(enemy_defs.get(def_id, null), scale, "r%d_%d" % [room_i, k])
		if not spec.is_empty():
			enemies.append(spec)
	return {"type": "NORMAL", "is_boss": false, "enemies": enemies}


static func _mini_boss_room(chapter: ChapterDef, enemy_defs: Dictionary, scale: float, room_i: int) -> Dictionary:
	var enemies: Array = []
	var mb := _spec(enemy_defs.get(chapter.mini_boss_id, null), scale * 1.6, "r%d_mini" % room_i)
	if not mb.is_empty():
		enemies.append(mb)
	return {"type": "MINI_BOSS", "is_boss": false, "enemies": enemies}


static func _boss_room(chapter: ChapterDef, enemy_defs: Dictionary, scale: float, _kind: String, room_i: int) -> Dictionary:
	var enemies: Array = []
	var boss := _spec(enemy_defs.get(chapter.boss_id, null), scale, "r%d_boss" % room_i)
	if not boss.is_empty():
		boss["is_boss"] = true
		enemies.append(boss)
	return {"type": "BOSS", "is_boss": true, "enemies": enemies}


## Build an enemy spec (with scaled StatBlock) from an EnemyDef. {} if missing.
static func _spec(edef: EnemyDef, scale: float, inst_id: String) -> Dictionary:
	if edef == null:
		return {}
	var b := edef.base_stats
	var sb := StatBlock.new()
	sb.hp = b.hp * scale
	sb.atk = b.atk * scale
	sb.defense = b.defense * scale
	sb.atk_speed = b.atk_speed
	sb.crit_chance = b.crit_chance
	sb.crit_dmg = b.crit_dmg
	sb.ult_charge_rate = b.ult_charge_rate
	var passive_id := ""
	var ultimate_id := ""
	for aid in edef.ability_ids:
		# (Phase 1: enemies rarely have abilities; first two slots map to passive/ult.)
		if passive_id == "":
			passive_id = aid
		elif ultimate_id == "":
			ultimate_id = aid
	return {
		"id": inst_id,
		"name": edef.name,
		"element": edef.element,
		"stats": sb,
		"passive_id": passive_id,
		"ultimate_id": ultimate_id,
		"is_boss": edef.is_boss,
	}
