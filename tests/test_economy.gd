## Verifies the economy primitives: spending guards and the exponential cost
## curves from docs/02_ECONOMY.md.
extends TestCase


func test_spend_deducts_and_guards() -> void:
	var p := PlayerProfile.new_default(0)
	p.add_currency("gold", 100)
	assert_true(p.try_spend("gold", 60), "affordable spend succeeds")
	assert_eq(p.get_currency("gold"), 40)
	assert_false(p.try_spend("gold", 999), "overspend rejected")
	assert_eq(p.get_currency("gold"), 40, "balance unchanged after rejected spend")
	assert_false(p.try_spend("gold", -5), "negative spend rejected")


func test_energy_spend_guard() -> void:
	var p := PlayerProfile.new_default(0)
	p.current_energy = 2
	assert_true(p.try_spend_energy(1))
	assert_eq(p.current_energy, 1)
	assert_false(p.try_spend_energy(5), "cannot spend more energy than held")
	assert_eq(p.current_energy, 1)


func test_hero_cost_curve_is_exponential() -> void:
	var c1 := GameConfig.hero_level_cost(1)
	var c10 := GameConfig.hero_level_cost(10)
	var c20 := GameConfig.hero_level_cost(20)
	assert_eq(c1, 100, "base cost is 100")
	assert_gt(c10, c1, "cost increases with level")
	assert_gt(c20, c10, "cost keeps increasing")
	# Exponential: equal level gaps multiply cost by a roughly constant factor.
	assert_gt(float(c20) / float(c10), 4.0, "10 levels multiplies cost > 4x")


func test_gear_cost_scales_with_rarity() -> void:
	var common := GameConfig.gear_upgrade_cost(5, 1.0)
	var epic := GameConfig.gear_upgrade_cost(5, 4.0)
	assert_gt(epic, common, "higher-rarity gear costs more to upgrade")
