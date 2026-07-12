## Elemental advantage rock-paper-scissors (see docs/01_GAME_DESIGN.md §2).
## Fire > Nature > Water > Fire (cycle). Light <-> Dark (mutual advantage).
class_name ElementTable
extends RefCounted

const ADVANTAGE := 1.5
const DISADVANTAGE := 0.75
const NEUTRAL := 1.0

# Each element -> the list of elements it is strong against.
const BEATS := {
	"FIRE": ["NATURE"],
	"NATURE": ["WATER"],
	"WATER": ["FIRE"],
	"LIGHT": ["DARK"],
	"DARK": ["LIGHT"],
}


static func multiplier(attacker: String, defender: String) -> float:
	if (BEATS.get(attacker, []) as Array).has(defender):
		return ADVANTAGE
	if (BEATS.get(defender, []) as Array).has(attacker):
		return DISADVANTAGE
	return NEUTRAL
