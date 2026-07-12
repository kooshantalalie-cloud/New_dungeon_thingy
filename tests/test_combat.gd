## Verifies the deterministic combat core: element table, damage formula,
## reproducibility, power decides outcome, element advantage matters, ultimates
## fire, and healing works.
extends TestCase


func _unit(id: String, team: int, element: String, hp: float, atk: float, defense: float, spd: float, crit := 0.0) -> CombatUnit:
	var sb := StatBlock.new()
	sb.hp = hp
	sb.atk = atk
	sb.defense = defense
	sb.atk_speed = spd
	sb.crit_chance = crit
	sb.crit_dmg = 1.5
	sb.ult_charge_rate = 1.0
	return CombatUnit.from_stats(id, id, team, element, sb)


func _espec(id: String, element: String, hp: float, atk: float, defense: float, spd: float) -> Dictionary:
	var sb := StatBlock.new()
	sb.hp = hp
	sb.atk = atk
	sb.defense = defense
	sb.atk_speed = spd
	sb.crit_chance = 0.0
	sb.crit_dmg = 1.5
	sb.ult_charge_rate = 1.0
	return {"id": id, "name": id, "element": element, "stats": sb, "passive_id": "", "ultimate_id": "", "is_boss": false}


func _room(enemies: Array, is_boss := false) -> Dictionary:
	return {"type": "NORMAL", "is_boss": is_boss, "enemies": enemies}


# --- Element table ---

func test_element_advantage_table() -> void:
	assert_eq(ElementTable.multiplier("FIRE", "NATURE"), 1.5, "fire beats nature")
	assert_eq(ElementTable.multiplier("NATURE", "FIRE"), 0.75, "nature weak to fire")
	assert_eq(ElementTable.multiplier("WATER", "FIRE"), 1.5, "water beats fire")
	assert_eq(ElementTable.multiplier("LIGHT", "DARK"), 1.5, "light beats dark")
	assert_eq(ElementTable.multiplier("DARK", "LIGHT"), 1.5, "dark beats light (mutual)")
	assert_eq(ElementTable.multiplier("FIRE", "FIRE"), 1.0, "same element neutral")
	assert_eq(ElementTable.multiplier("FIRE", "LIGHT"), 1.0, "unrelated neutral")


# --- Damage formula ---

func test_damage_formula_known_values() -> void:
	# raw=100, taken=100*(100/200)=50
	assert_eq(DamageFormula.compute(100.0, 100.0, 1.0, false, 1.5, 1.0), 50)
	# def=0 -> full raw
	assert_eq(DamageFormula.compute(100.0, 0.0, 1.0, false, 1.5, 1.0), 100)
	# crit multiplies raw by crit_dmg
	assert_eq(DamageFormula.compute(100.0, 0.0, 1.0, true, 1.5, 1.0), 150)
	# never below 1
	assert_eq(DamageFormula.compute(1.0, 100000.0, 1.0, false, 1.5, 1.0), 1)


# --- Reproducibility ---

func test_same_seed_same_result() -> void:
	var rooms := [_room([_espec("e0", "DARK", 2000, 50, 0, 1)])]
	var a := CombatResolver.resolve([_unit("h", 0, "FIRE", 5000, 120, 0, 1, 0.5)], rooms, {}, 12345)
	var b := CombatResolver.resolve([_unit("h", 0, "FIRE", 5000, 120, 0, 1, 0.5)], rooms, {}, 12345)
	assert_eq(a.outcome, b.outcome)
	assert_eq(a.duration_ticks, b.duration_ticks)
	assert_eq(a.event_log.size(), b.event_log.size(), "identical event log length")


func test_different_seed_may_differ_but_stays_valid() -> void:
	var rooms := [_room([_espec("e0", "DARK", 2000, 50, 0, 1)])]
	var a := CombatResolver.resolve([_unit("h", 0, "FIRE", 5000, 120, 0, 1, 0.5)], rooms, {}, 1)
	assert_true(a.outcome == "WIN" or a.outcome == "LOSE", "always a definite outcome")


# --- Power decides outcome ---

func test_strong_team_wins_weak_team_loses() -> void:
	var strong := CombatResolver.resolve([_unit("h", 0, "FIRE", 100000, 5000, 500, 1)], [_room([_espec("e0", "DARK", 500, 10, 0, 1)])], {}, 7)
	assert_eq(strong.outcome, "WIN")

	var weak := CombatResolver.resolve([_unit("h", 0, "FIRE", 300, 10, 0, 1)], [_room([_espec("e0", "DARK", 100000, 5000, 500, 1)])], {}, 7)
	assert_eq(weak.outcome, "LOSE")


# --- Element advantage matters ---

func test_element_advantage_kills_faster() -> void:
	# Tanky hero survives both; only the outgoing element multiplier differs.
	var neutral := CombatResolver.resolve([_unit("h", 0, "WATER", 100000, 100, 0, 1)], [_room([_espec("e0", "WATER", 3000, 10, 0, 1)])], {}, 3)
	var advantage := CombatResolver.resolve([_unit("h", 0, "WATER", 100000, 100, 0, 1)], [_room([_espec("e0", "FIRE", 3000, 10, 0, 1)])], {}, 3)
	assert_eq(neutral.outcome, "WIN")
	assert_eq(advantage.outcome, "WIN")
	assert_true(advantage.duration_ticks < neutral.duration_ticks, "advantage clears in fewer ticks")


# --- Ultimates ---

func test_ultimate_fires_after_charging() -> void:
	var hero := _unit("h", 0, "FIRE", 100000, 100, 0, 1)
	var ab := AbilityDef.new()
	ab.id = "t_ult"
	ab.type = "ULTIMATE"
	ab.target = "AOE"
	ab.effects = [{"kind": "DAMAGE", "scaling": {"mult": 3.0}}]
	hero.ultimate = ab
	# Tanky enemy so the hero lands many basic attacks and charges the ult.
	var res := CombatResolver.resolve([hero], [_room([_espec("e0", "NATURE", 20000, 5, 0, 1)])], {}, 9)
	var saw_ult := false
	for ev in res.event_log:
		if ev.get("t", "") == "ult":
			saw_ult = true
			break
	assert_true(saw_ult, "an ultimate was cast during the fight")


# --- Healing ---

func test_heal_effect_restores_hp() -> void:
	var healer := _unit("hh", 0, "LIGHT", 1000, 200, 0, 1)
	var ally := _unit("aa", 0, "LIGHT", 1000, 100, 0, 1)
	ally.hp = 100.0
	var ab := AbilityDef.new()
	ab.type = "ULTIMATE"
	ab.target = "ALLIES"
	ab.effects = [{"kind": "HEAL", "scaling": {"mult": 1.0}}]
	var log: Array = []
	AbilityRunner.run_ultimate(healer, [healer, ally], [], ab, Rng.new(1), log, 0, 0)
	assert_eq(ally.hp, 300.0, "healed by caster.atk * mult (200)")
