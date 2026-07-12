## Seeded deterministic RNG wrapper. Same seed -> same sequence on all platforms
## (Godot's RandomNumberGenerator is PCG). All combat/dungeon/loot randomness
## funnels through this so runs are reproducible (testing + anti-cheat validation).
class_name Rng
extends RefCounted

var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	_rng.seed = seed_value


func randf() -> float:
	return _rng.randf()


func randi_range(a: int, b: int) -> int:
	return _rng.randi_range(a, b)


## True with probability p (clamped to [0,1]).
func chance(p: float) -> bool:
	return _rng.randf() < clampf(p, 0.0, 1.0)


## Index into `weights` chosen proportionally to weight. -1 if total <= 0.
func weighted_pick(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += maxf(0.0, float(w))
	if total <= 0.0:
		return -1
	var roll := _rng.randf() * total
	var acc := 0.0
	for i in range(weights.size()):
		acc += maxf(0.0, float(weights[i]))
		if roll < acc:
			return i
	return weights.size() - 1
