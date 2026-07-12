## Pure, deterministic run simulation: (hero units, rooms, abilities, seed) ->
## CombatResult. No autoloads, no scene tree — fully headless-testable, and the
## single authority on what happened in a run (see docs/08 §4). Implemented as a
## static `class_name` (not an autoload) for testability; see docs/DECISIONS.md.
##
## `rooms` is an Array of room dicts produced by DungeonBuilder:
##   { "type": String, "is_boss": bool, "enemies": Array[enemy_spec] }
## where enemy_spec = { id, name, element, stats: StatBlock, passive_id, ultimate_id }
class_name CombatResolver
extends RefCounted


static func resolve(hero_units: Array, rooms: Array, abilities: Dictionary, seed: int) -> CombatResult:
	var rng := Rng.new(seed)
	var log: Array = []
	var result := CombatResult.new()
	result.seed = seed
	result.total_rooms = rooms.size()

	# Hero passives apply ONCE for the whole run; enemy passives apply per room.
	# Snapshot the hero views AFTER buffs so their HP bars scale correctly.
	CombatState.apply_team_passives(hero_units)
	result.heroes_view = _views(hero_units)

	var tick := 0
	var rooms_cleared := 0
	var boss_defeated := false
	var outcome := "WIN"

	for i in range(rooms.size()):
		var room: Dictionary = rooms[i]
		var enemy_units := _build_enemy_units(room, abilities)
		CombatState.apply_team_passives(enemy_units)

		var cs := CombatState.new(hero_units, enemy_units, rng, log, i, bool(room.get("is_boss", false)))
		tick = cs.run(tick)

		if cs.winner == CombatUnit.TEAM_HEROES:
			rooms_cleared += 1
			if bool(room.get("is_boss", false)):
				boss_defeated = true
		else:
			outcome = "LOSE"
			break

	result.outcome = outcome
	result.rooms_cleared = rooms_cleared
	result.boss_defeated = boss_defeated
	result.duration_ticks = tick
	result.event_log = log
	log.append({"t": "run_end", "tick": tick, "outcome": outcome, "rooms_cleared": rooms_cleared})
	return result


static func _build_enemy_units(room: Dictionary, abilities: Dictionary) -> Array:
	var out: Array = []
	var specs: Array = room.get("enemies", [])
	for idx in range(specs.size()):
		var spec: Dictionary = specs[idx]
		var uid: String = spec.get("id", "e%d" % idx)
		var u := CombatUnit.from_stats(uid, spec.get("name", uid), CombatUnit.TEAM_ENEMIES, spec.get("element", "FIRE"), spec.get("stats"))
		u.passive = abilities.get(spec.get("passive_id", ""), null)
		u.ultimate = abilities.get(spec.get("ultimate_id", ""), null)
		out.append(u)
	return out


static func _views(units: Array) -> Array:
	var out: Array = []
	for u in units:
		out.append(u.to_view())
	return out
