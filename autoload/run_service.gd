## Orchestrates a full dungeon run for the UI: validate energy, build the team
## and rooms, resolve combat deterministically, roll loot, grant rewards, update
## progress, and persist. Holds the last run so the combat visualizer and
## victory screen can read it across scene changes. Autoload singleton "RunService".
extends Node

var last_result: CombatResult = null
var last_rewards: Array = []
var last_dungeon_id: String = ""


## Returns { ok:bool, reason?:String, result?:CombatResult, rewards?:Array }.
func start_run(dungeon_id: String) -> Dictionary:
	var dungeon: DungeonDef = ContentDB.get_dungeon(dungeon_id)
	if dungeon == null:
		return {"ok": false, "reason": "unknown_dungeon"}
	var chapter: ChapterDef = ContentDB.chapters.get(dungeon.chapter_id, null)
	if chapter == null:
		return {"ok": false, "reason": "unknown_chapter"}

	var profile := PlayerData.profile
	if not profile.try_spend_energy(dungeon.energy_cost):
		return {"ok": false, "reason": "not_enough_energy"}
	EventBus.energy_changed.emit(profile.current_energy)

	var hero_units := _build_hero_units(profile)
	if hero_units.is_empty():
		# Refund the energy we just spent; can't run with no team.
		profile.add_energy(dungeon.energy_cost)
		EventBus.energy_changed.emit(profile.current_energy)
		return {"ok": false, "reason": "no_team"}

	var seed := _make_seed()
	var rooms := DungeonBuilder.build(dungeon, chapter, ContentDB.enemies, seed)
	var result := CombatResolver.resolve(hero_units, rooms, ContentDB.abilities, seed)

	var first_clear := not _cleared_dungeons(profile).has(dungeon_id)
	var context := {
		"rooms_cleared": result.rooms_cleared,
		"boss_defeated": result.boss_defeated,
		"first_clear": first_clear and result.is_win(),
	}
	var rewards := LootRoller.roll(
		ContentDB.get_loot_table(dungeon.loot_table_id),
		ContentDB.get_loot_table(dungeon.boss_loot_table_id),
		context, seed + 1)

	# Grant loot (even a loss pays out for rooms cleared — no empty runs).
	EconomyService.grant(rewards)

	# Progress bookkeeping on a win.
	if result.is_win():
		_cleared_dungeons(profile)[dungeon_id] = true
		if result.boss_defeated:
			profile.highest_chapter_cleared = max(profile.highest_chapter_cleared, chapter.order)

	profile.stats["runs_total"] = int(profile.stats.get("runs_total", 0)) + 1
	PlayerData.save_now()

	last_result = result
	last_rewards = rewards
	last_dungeon_id = dungeon_id
	return {"ok": true, "result": result, "rewards": rewards}


func _build_hero_units(profile: PlayerProfile) -> Array:
	# Use the saved formation if present, else fall back to the whole roster.
	var owned_by_uid: Dictionary = {}
	for oh in profile.heroes:
		owned_by_uid[oh.uid] = oh

	var chosen: Array = []
	for uid in profile.formation:
		if owned_by_uid.has(uid):
			chosen.append(owned_by_uid[uid])
	if chosen.is_empty():
		chosen = profile.heroes.duplicate()

	var units: Array = []
	for oh in chosen:
		var def: HeroDef = ContentDB.get_hero(oh.def_id)
		if def == null:
			continue
		var sb := HeroStats.for_hero(def, oh.level, oh.stars)
		var u := CombatUnit.from_stats(oh.uid, def.name, CombatUnit.TEAM_HEROES, def.element, sb)
		u.passive = ContentDB.abilities.get(def.passive_id, null)
		u.ultimate = ContentDB.abilities.get(def.ultimate_id, null)
		units.append(u)
	return units


func team_power(profile: PlayerProfile) -> int:
	var total := 0
	for u in _build_hero_units(profile):
		var sb := StatBlock.new()
		sb.hp = u.max_hp
		sb.atk = u.atk
		sb.defense = u.defense
		total += HeroStats.power(sb)
	return total


func _cleared_dungeons(profile: PlayerProfile) -> Dictionary:
	if not profile.stats.has("cleared_dungeons"):
		profile.stats["cleared_dungeons"] = {}
	return profile.stats["cleared_dungeons"]


func _make_seed() -> int:
	return int(Time.get_unix_time_from_system()) ^ (randi() << 1)
