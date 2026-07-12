## Executes an ability's Effect list against the battlefield and appends events
## to the combat log. Abilities are compositions of Effects (data), so new
## abilities are authored as data, not code (see docs/06_DATABASE.md §2.4).
## Phase 1 implements DAMAGE and HEAL effects and BUFF passives (applied at
## setup by CombatState); other effect kinds are no-ops until later phases.
class_name AbilityRunner
extends RefCounted


## Cast an ultimate. `allies`/`enemies` are from the caster's perspective.
static func run_ultimate(caster: CombatUnit, allies: Array, enemies: Array, ability: AbilityDef, rng: Rng, log: Array, tick: int, room: int) -> void:
	log.append({"t": "ult", "tick": tick, "room": room, "src": caster.id})
	for eff in ability.effects:
		_apply_effect(caster, allies, enemies, ability.target, eff, rng, log, tick, room)


static func _apply_effect(caster: CombatUnit, allies: Array, enemies: Array, target_rule: String, eff: Dictionary, rng: Rng, log: Array, tick: int, room: int) -> void:
	var kind: String = eff.get("kind", "DAMAGE")
	match kind:
		"DAMAGE":
			var dmg_mult := _scaling_mult(eff)
			for dtgt in _enemy_targets(target_rule, enemies):
				var elem := ElementTable.multiplier(caster.element, dtgt.element)
				var is_crit := rng.chance(caster.crit_chance)
				var dmg := DamageFormula.compute(caster.atk, dtgt.defense, dmg_mult, is_crit, caster.crit_dmg, elem)
				dtgt.hp = maxf(0.0, dtgt.hp - dmg)
				log.append({"t": "dmg", "tick": tick, "room": room, "src": caster.id, "dst": dtgt.id, "amt": dmg, "crit": is_crit, "dst_hp": dtgt.hp, "dst_max": dtgt.max_hp})
				if not dtgt.is_alive():
					log.append({"t": "death", "tick": tick, "room": room, "id": dtgt.id})
		"HEAL":
			var heal_mult := _scaling_mult(eff)
			for htgt in _ally_targets(target_rule, caster, allies):
				if not htgt.is_alive():
					continue
				var heal := int(round(caster.atk * heal_mult))
				htgt.hp = minf(htgt.max_hp, htgt.hp + heal)
				log.append({"t": "heal", "tick": tick, "room": room, "src": caster.id, "dst": htgt.id, "amt": heal, "dst_hp": htgt.hp, "dst_max": htgt.max_hp})
		_:
			pass  # SHIELD/DOT/STUN/etc. arrive in later phases


static func _scaling_mult(eff: Dictionary) -> float:
	var scaling: Variant = eff.get("scaling", null)
	if typeof(scaling) == TYPE_DICTIONARY:
		return float(scaling.get("mult", 1.0))
	return float(eff.get("amount", 1.0))


static func _enemy_targets(rule: String, enemies: Array) -> Array:
	var alive := _alive(enemies)
	match rule:
		"AOE", "ENEMIES":
			return alive
		"ENEMY_LOWEST_HP":
			var t := _lowest_hp(alive)
			return [t] if t != null else []
		_:
			return [alive[0]] if alive.size() > 0 else []


static func _ally_targets(rule: String, caster: CombatUnit, allies: Array) -> Array:
	match rule:
		"SELF":
			return [caster]
		"ALLIES", "ALLIES_ELEMENT", "AOE":
			return _alive(allies)
		"ALLY_LOWEST_HP":
			var t := _lowest_hp(_alive(allies))
			return [t] if t != null else []
		_:
			var t2 := _lowest_hp(_alive(allies))
			return [t2] if t2 != null else []


static func _alive(units: Array) -> Array:
	var out: Array = []
	for u in units:
		if u.is_alive():
			out.append(u)
	return out


static func _lowest_hp(units: Array) -> CombatUnit:
	var best: CombatUnit = null
	for u in units:
		if best == null or u.hp < best.hp:
			best = u
	return best
