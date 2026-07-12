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

# --- Combat (see docs/01_GAME_DESIGN.md §2) ---
const TICKS_PER_SECOND: int = 10
const MAX_ROOM_TICKS: int = 1200          # 120s safety cap per room (anti-stall)
const ULT_GAIN_PER_ATTACK: float = 20.0   # 100 = full ult -> ~5 attacks base
const STAR_STAT_BONUS: float = 0.06       # +6% stats per star above 1

# --- Dungeon / enemy scaling ---
const NORMAL_ROOM_ENEMY_MIN: int = 2
const NORMAL_ROOM_ENEMY_MAX: int = 4
const ENEMY_STAGE_SCALE: float = 0.10     # +10% enemy stats per stage number

# Starter roster granted to a brand-new profile so the loop is playable now.
# (Real onboarding / summons arrive in later phases.)
const STARTER_HERO_IDS: Array = ["hero_ignis", "hero_sylvie"]


static func difficulty_multiplier(difficulty: String) -> float:
	match difficulty:
		"HARD": return 1.6
		"NIGHTMARE": return 2.5
		_: return 1.0


static func attack_interval_ticks(atk_speed: float) -> int:
	# Ticks between basic attacks for a given attacks-per-second value.
	if atk_speed <= 0.0:
		return TICKS_PER_SECOND
	return int(max(1.0, round(float(TICKS_PER_SECOND) / atk_speed)))


static func hero_level_cost(level: int) -> int:
	# Cost of the upgrade FROM `level` to `level + 1`.
	return int(round(HERO_LEVEL_BASE_COST * pow(HERO_LEVEL_GROWTH, level - 1)))


static func gear_upgrade_cost(gear_level: int, rarity_multiplier: float = 1.0) -> int:
	return int(round(GEAR_UPGRADE_BASE_COST * rarity_multiplier * pow(GEAR_UPGRADE_GROWTH, gear_level - 1)))
