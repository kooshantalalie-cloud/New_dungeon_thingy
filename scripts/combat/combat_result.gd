## The full, self-contained outcome of a dungeon run. Produced by CombatResolver
## and consumed by (a) RunService for loot/progress and (b) the combat visualizer
## which merely REPLAYS `event_log` — the fight is already decided, so sweeping
## (skipping the animation) is provably fair.
class_name CombatResult
extends RefCounted

var seed: int = 0
var outcome: String = "WIN"        # "WIN" (all rooms cleared) / "LOSE"
var rooms_cleared: int = 0
var total_rooms: int = 0
var boss_defeated: bool = false
var duration_ticks: int = 0
var event_log: Array = []          # ordered replay events (dicts)
var heroes_view: Array = []        # [{id,name,element,team,max_hp}] for the visualizer


func is_win() -> bool:
	return outcome == "WIN"
