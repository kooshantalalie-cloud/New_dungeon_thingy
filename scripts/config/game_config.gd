## Global tunable constants and balancing curves.
## Implemented as a static `class_name` holder (NOT an autoload) so it is
## globally accessible via `GameConfig.X` from any script — including headless
## test runs — without instancing and without an autoload naming conflict.
## Every gameplay number that a designer might retune lives here (or in data).
class_name GameConfig
extends RefCounted

# --- Save ---
const SAVE_VERSION: int = 1

# --- Energy (see docs/02_ECONOMY.md §5) ---
const ENERGY_MAX: int = 10
const ENERGY_REGEN_SECONDS: int = 480   # 1 energy / 8 minutes -> 80 min full

# --- Idle / offline (see docs/02_ECONOMY.md §4) ---
const IDLE_CAP_SECONDS: int = 28800      # 8 hours
const IDLE_INCOME_FRACTION: float = 0.5  # idle income ~= 50% of active per unit time

# --- Starting account state ---
const START_GOLD: int = 0
const START_GEMS: int = 0

# --- Hero level cost curve: exponential (see docs/02_ECONOMY.md §3) ---
const HERO_LEVEL_BASE_COST: float = 100.0
const HERO_LEVEL_GROWTH: float = 1.18

# --- Gear upgrade cost curve ---
const GEAR_UPGRADE_BASE_COST: float = 80.0
const GEAR_UPGRADE_GROWTH: float = 1.22

# --- Per-run income (see docs/02_ECONOMY.md §4) ---
const BASE_RUN_GOLD: int = 150


static func hero_level_cost(level: int) -> int:
	# Cost of the upgrade FROM `level` to `level + 1`.
	return int(round(HERO_LEVEL_BASE_COST * pow(HERO_LEVEL_GROWTH, level - 1)))


static func gear_upgrade_cost(gear_level: int, rarity_multiplier: float = 1.0) -> int:
	return int(round(GEAR_UPGRADE_BASE_COST * rarity_multiplier * pow(GEAR_UPGRADE_GROWTH, gear_level - 1)))
