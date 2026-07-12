## The single source of truth for damage math (see docs/01_GAME_DESIGN.md §2).
##   raw   = ATK * skill_mult * element_mult * (crit ? crit_dmg : 1)
##   taken = raw * (100 / (100 + DEF))     # DEF has diminishing returns
##   final = max(1, round(taken))          # never fully negated, never explodes
class_name DamageFormula
extends RefCounted


static func compute(atk: float, defense: float, skill_mult: float, is_crit: bool, crit_dmg: float, element_mult: float) -> int:
	var crit_factor := crit_dmg if is_crit else 1.0
	var raw := atk * skill_mult * element_mult * crit_factor
	var taken := raw * (100.0 / (100.0 + maxf(0.0, defense)))
	return int(maxf(1.0, round(taken)))
