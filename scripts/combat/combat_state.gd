## Simulates ONE room: two teams tick until one is wiped (or a safety cap).
## Deterministic given the shared Rng. Heroes persist across rooms (their HP
## carries over); enemies are fresh per room. Appends replay events to `log`.
class_name CombatState
extends RefCounted

var heroes: Array          # Array[CombatUnit], shared across rooms
var enemies: Array         # Array[CombatUnit], this room only
var rng: Rng
var log: Array
var room_index: int
var is_boss_room: bool
var winner: int = -1       # CombatUnit.TEAM_HEROES / TEAM_ENEMIES


func _init(heroes_: Array, enemies_: Array, rng_: Rng, log_: Array, room_index_: int, is_boss_room_: bool) -> void:
	heroes = heroes_
	enemies = enemies_
	rng = rng_
	log = log_
	room_index = room_index_
	is_boss_room = is_boss_room_


## Apply the always-on BUFF effects of a team's passives. Call ONCE per team
## per combat lifetime (resolver applies hero passives once; enemy passives
## once when the room's enemies are created).
static func apply_team_passives(team_units: Array) -> void:
	for caster in team_units:
		var ab: AbilityDef = caster.passive
		if ab == null or ab.type != "PASSIVE":
			continue
		for eff in ab.effects:
			if eff.get("kind", "") != "BUFF":
				continue
			var stat: String = eff.get("stat_affected", "atk")
			var amount := float(eff.get("amount", 0.0))
			for target in _passive_targets(ab.target, caster, team_units):
				_apply_stat_buff(target, stat, amount)


static func _passive_targets(rule: String, caster: CombatUnit, team_units: Array) -> Array:
	match rule:
		"SELF":
			return [caster]
		"ALLIES_ELEMENT":
			var out: Array = []
			for u in team_units:
				if u.element == caster.element:
					out.append(u)
			return out
		_:  # ALLIES and anything else -> whole team
			return team_units


static func _apply_stat_buff(u: CombatUnit, stat: String, frac: float) -> void:
	match stat:
		"atk":
			u.atk *= (1.0 + frac)
		"hp":
			u.max_hp *= (1.0 + frac)
			u.hp = u.max_hp
		"defense", "def":
			u.defense *= (1.0 + frac)
		"atk_speed":
			u.atk_speed *= (1.0 + frac)


## Run the room from `start_tick`. Returns the tick at which it ended.
func run(start_tick: int) -> int:
	var tick := start_tick
	# Fresh cooldowns and ult charge at room start.
	for u in heroes + enemies:
		u.cooldown = GameConfig.attack_interval_ticks(u.atk_speed)
		u.ult_charge = 0.0

	log.append({
		"t": "room_start", "tick": tick, "room": room_index, "boss": is_boss_room,
		"enemies": _views(enemies),
	})

	var deadline := start_tick + GameConfig.MAX_ROOM_TICKS
	while true:
		if _team_dead(heroes):
			winner = CombatUnit.TEAM_ENEMIES
			break
		if _team_dead(enemies):
			winner = CombatUnit.TEAM_HEROES
			break
		if tick >= deadline:
			winner = _timeout_winner()
			break
		tick += 1
		_tick_team(heroes, enemies, tick)
		_tick_team(enemies, heroes, tick)

	log.append({"t": "room_end", "tick": tick, "room": room_index, "winner": winner})
	return tick


func _tick_team(actors: Array, foes: Array, tick: int) -> void:
	for u in actors:
		if not u.is_alive():
			continue
		u.cooldown -= 1
		if u.cooldown <= 0:
			_act(u, actors, foes, tick)
			u.cooldown = GameConfig.attack_interval_ticks(u.atk_speed)


func _act(u: CombatUnit, allies: Array, foes: Array, tick: int) -> void:
	var target := _first_alive(foes)
	if target == null:
		return
	if u.ult_charge >= 100.0 and u.ultimate != null:
		u.ult_charge = 0.0
		AbilityRunner.run_ultimate(u, allies, foes, u.ultimate, rng, log, tick, room_index)
		return
	# Basic attack on the frontline foe.
	var elem := ElementTable.multiplier(u.element, target.element)
	var is_crit := rng.chance(u.crit_chance)
	var dmg := DamageFormula.compute(u.atk, target.defense, 1.0, is_crit, u.crit_dmg, elem)
	target.hp = maxf(0.0, target.hp - dmg)
	log.append({"t": "dmg", "tick": tick, "room": room_index, "src": u.id, "dst": target.id, "amt": dmg, "crit": is_crit, "dst_hp": target.hp, "dst_max": target.max_hp})
	if not target.is_alive():
		log.append({"t": "death", "tick": tick, "room": room_index, "id": target.id})
	u.ult_charge = minf(100.0, u.ult_charge + GameConfig.ULT_GAIN_PER_ATTACK * u.ult_charge_rate)


func _first_alive(units: Array) -> CombatUnit:
	for u in units:
		if u.is_alive():
			return u
	return null


func _team_dead(units: Array) -> bool:
	for u in units:
		if u.is_alive():
			return false
	return true


func _timeout_winner() -> int:
	# Anti-stall: whichever team retains more total current HP wins; tie -> enemies.
	var hero_hp := 0.0
	var enemy_hp := 0.0
	for u in heroes:
		hero_hp += maxf(0.0, u.hp)
	for u in enemies:
		enemy_hp += maxf(0.0, u.hp)
	return CombatUnit.TEAM_HEROES if hero_hp > enemy_hp else CombatUnit.TEAM_ENEMIES


static func _views(units: Array) -> Array:
	var out: Array = []
	for u in units:
		out.append(u.to_view())
	return out
