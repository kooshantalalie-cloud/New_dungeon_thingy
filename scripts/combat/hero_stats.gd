## Computes a hero's effective StatBlock from its definition, level and stars.
## Linear per-level growth + small per-star multiplier (see docs/02_ECONOMY.md).
class_name HeroStats
extends RefCounted


static func for_hero(def: HeroDef, level: int, stars: int) -> StatBlock:
	var sb := StatBlock.new()
	var lv: int = max(0, level - 1)
	var star_mult: float = 1.0 + GameConfig.STAR_STAT_BONUS * float(max(0, stars - 1))
	var base := def.base_stats
	var g := def.growth_per_level
	sb.hp = (base.hp + g.hp * lv) * star_mult
	sb.atk = (base.atk + g.atk * lv) * star_mult
	sb.defense = (base.defense + g.defense * lv) * star_mult
	# Speed / crit / charge are not scaled by level in Phase 1 (gear affects them later).
	sb.atk_speed = base.atk_speed
	sb.crit_chance = base.crit_chance
	sb.crit_dmg = base.crit_dmg
	sb.ult_charge_rate = base.ult_charge_rate
	return sb


## A single comparable "power" score for UI (recommended vs team power).
static func power(sb: StatBlock) -> int:
	return int(round(sb.hp * 0.5 + sb.atk * 5.0 + sb.defense * 3.0))
