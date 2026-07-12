## The complete mutable player account state. This is THE save object.
## Serialized via explicit to_dict/from_dict (never inst_to_dict) for stable,
## migratable saves (see docs/07_SAVE_SYSTEM.md). Pure data + rules: it does
## NOT depend on any autoload, so it is fully unit-testable in isolation.
class_name PlayerProfile
extends RefCounted

var save_version: int = 1
var player_id: String = ""
var account_level: int = 1
var account_xp: int = 0
var created_at: int = 0
var last_seen: int = 0
var settings: Dictionary = {}
var currencies: Dictionary = {"gold": 0, "gems": 0, "dust": 0}
var current_energy: int = 0
var last_energy_regen_ts: int = 0
var idle_last_claim_ts: int = 0
var highest_chapter_cleared: int = 0
var heroes: Array = []            # Array[OwnedHero]
var formation: Array = []         # ordered team of OwnedHero.uid
var inventory: Array = []         # Array[OwnedGear]
var materials: Dictionary = {}    # item_id -> count (hero shards, xp potions, ...)
var pity: Dictionary = {"gacha": 0}
# Forward-compat containers filled in later phases (kept so saves are stable):
var quests: Dictionary = {}
var battle_pass: Dictionary = {}
var vip: Dictionary = {"active": false, "expires_at": 0}
var login_calendar: Dictionary = {}
var events: Dictionary = {}
var shop: Dictionary = {}
var stats: Dictionary = {"runs_total": 0}


# --- Construction ---------------------------------------------------------

static func new_default(now_ts: int = -1) -> PlayerProfile:
	var p := PlayerProfile.new()
	var t: int = now_ts if now_ts >= 0 else int(Time.get_unix_time_from_system())
	p.save_version = GameConfig.SAVE_VERSION
	p.player_id = _gen_id()
	p.created_at = t
	p.last_seen = t
	p.last_energy_regen_ts = t
	p.idle_last_claim_ts = t
	p.currencies = {"gold": GameConfig.START_GOLD, "gems": GameConfig.START_GEMS, "dust": 0}
	p.current_energy = GameConfig.ENERGY_MAX
	return p


static func _gen_id() -> String:
	const HEX := "0123456789abcdef"
	var s := ""
	for i in range(32):
		s += HEX[randi() % 16]
	return s


## Give a brand-new account its starter roster so the core loop is immediately
## playable (real onboarding/summons come later). No-op if heroes already exist.
func grant_starter_team() -> void:
	if not heroes.is_empty():
		return
	formation = []
	for def_id in GameConfig.STARTER_HERO_IDS:
		var oh := OwnedHero.new()
		oh.uid = _gen_id()
		oh.def_id = def_id
		oh.level = 1
		oh.stars = 1
		heroes.append(oh)
		formation.append(oh.uid)


# --- Currency -------------------------------------------------------------

func get_currency(kind: String) -> int:
	return int(currencies.get(kind, 0))


func add_currency(kind: String, amount: int) -> void:
	currencies[kind] = get_currency(kind) + amount


func try_spend(kind: String, amount: int) -> bool:
	if amount < 0:
		return false
	if get_currency(kind) < amount:
		return false
	currencies[kind] = get_currency(kind) - amount
	return true


# --- Energy ---------------------------------------------------------------

func add_energy(n: int) -> void:
	current_energy = min(GameConfig.ENERGY_MAX, current_energy + n)


func try_spend_energy(n: int) -> bool:
	if current_energy < n:
		return false
	current_energy -= n
	return true


## Grant time-based energy regen up to `now_ts`. Returns energy gained.
## Safe against clock rewind (negative elapsed grants nothing).
func apply_energy_regen(now_ts: int) -> int:
	if current_energy >= GameConfig.ENERGY_MAX:
		last_energy_regen_ts = now_ts
		return 0
	var elapsed: int = now_ts - last_energy_regen_ts
	if elapsed <= 0:
		return 0
	var gained: int = elapsed / GameConfig.ENERGY_REGEN_SECONDS
	if gained <= 0:
		return 0
	var target: int = min(GameConfig.ENERGY_MAX, current_energy + gained)
	gained = target - current_energy
	current_energy = target
	# Advance the regen anchor by the consumed whole intervals (keep remainder).
	last_energy_regen_ts += gained * GameConfig.ENERGY_REGEN_SECONDS
	if current_energy >= GameConfig.ENERGY_MAX:
		last_energy_regen_ts = now_ts
	return gained


# --- Serialization --------------------------------------------------------

func to_dict() -> Dictionary:
	var hero_arr: Array = []
	for h in heroes:
		hero_arr.append(h.to_dict())
	var gear_arr: Array = []
	for g in inventory:
		gear_arr.append(g.to_dict())
	return {
		"save_version": save_version,
		"player_id": player_id,
		"account_level": account_level,
		"account_xp": account_xp,
		"created_at": created_at,
		"last_seen": last_seen,
		"settings": settings.duplicate(true),
		"currencies": currencies.duplicate(),
		"current_energy": current_energy,
		"last_energy_regen_ts": last_energy_regen_ts,
		"idle_last_claim_ts": idle_last_claim_ts,
		"highest_chapter_cleared": highest_chapter_cleared,
		"heroes": hero_arr,
		"formation": formation.duplicate(),
		"inventory": gear_arr,
		"materials": materials.duplicate(),
		"pity": pity.duplicate(),
		"quests": quests.duplicate(true),
		"battle_pass": battle_pass.duplicate(true),
		"vip": vip.duplicate(true),
		"login_calendar": login_calendar.duplicate(true),
		"events": events.duplicate(true),
		"shop": shop.duplicate(true),
		"stats": stats.duplicate(true),
	}


static func from_dict(d: Dictionary) -> PlayerProfile:
	var p := PlayerProfile.new()
	p.save_version = int(d.get("save_version", GameConfig.SAVE_VERSION))
	p.player_id = d.get("player_id", _gen_id())
	p.account_level = int(d.get("account_level", 1))
	p.account_xp = int(d.get("account_xp", 0))
	p.created_at = int(d.get("created_at", 0))
	p.last_seen = int(d.get("last_seen", 0))
	p.settings = (d.get("settings", {}) as Dictionary).duplicate(true)
	p.currencies = (d.get("currencies", {"gold": 0, "gems": 0, "dust": 0}) as Dictionary).duplicate()
	p.current_energy = int(d.get("current_energy", GameConfig.ENERGY_MAX))
	p.last_energy_regen_ts = int(d.get("last_energy_regen_ts", 0))
	p.idle_last_claim_ts = int(d.get("idle_last_claim_ts", 0))
	p.highest_chapter_cleared = int(d.get("highest_chapter_cleared", 0))
	p.heroes = []
	for hd in d.get("heroes", []):
		p.heroes.append(OwnedHero.from_dict(hd))
	p.formation = (d.get("formation", []) as Array).duplicate()
	p.inventory = []
	for gd in d.get("inventory", []):
		p.inventory.append(OwnedGear.from_dict(gd))
	p.materials = (d.get("materials", {}) as Dictionary).duplicate()
	p.pity = (d.get("pity", {"gacha": 0}) as Dictionary).duplicate()
	p.quests = (d.get("quests", {}) as Dictionary).duplicate(true)
	p.battle_pass = (d.get("battle_pass", {}) as Dictionary).duplicate(true)
	p.vip = (d.get("vip", {"active": false, "expires_at": 0}) as Dictionary).duplicate(true)
	p.login_calendar = (d.get("login_calendar", {}) as Dictionary).duplicate(true)
	p.events = (d.get("events", {}) as Dictionary).duplicate(true)
	p.shop = (d.get("shop", {}) as Dictionary).duplicate(true)
	p.stats = (d.get("stats", {"runs_total": 0}) as Dictionary).duplicate(true)
	return p
