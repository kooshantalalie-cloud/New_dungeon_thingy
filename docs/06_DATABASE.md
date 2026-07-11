# 06 — Database / Data Structure

> Offline-first: there is **no server DB** at launch. "Database" = two things:
> **(A) Static content data** — heroes, gear templates, dungeons, loot tables, etc., authored as data files, read-only at runtime.
> **(B) Player save state** — the mutable player profile (see `07_SAVE_SYSTEM.md` for persistence format).
> Design them separately: **content is data-driven** (the "content is data, not code" pillar), so adding a hero/dungeon/event never touches systems code.

---

## 1. Storage Strategy

| Data | Format | Why |
|---|---|---|
| Static content (heroes, gear, dungeons, loot, quests, events, BP, shop) | **Godot custom `Resource` (`.tres`) OR JSON** in `res://data/` | `Resource` = type-safe, inspector-editable, Godot-native. JSON = easy bulk edit / future remote-config. **Decision: `Resource` (`.tres`) for authored content**, with a JSON import path kept open for remote config of offers/events. |
| Player save | **JSON dictionary → encrypted file** in `user://` | Human-debuggable in dev, portable, versioned. See `07`. |
| Runtime lookups | Loaded once into **autoload singleton dictionaries** keyed by `id` | O(1) access; content DB is small enough to hold in memory. |

**ID convention:** stable string ids, namespaced: `hero_ignis`, `gear_wpn_crypt_blade`, `dungeon_crypt_3`, `enemy_undead_brute`, `loot_boss_crypt`. IDs are immutable once shipped (saves reference them).

---

## 2. Content Schemas (static, read-only)

Presented as logical schemas (field: type — note). Implemented as `Resource` classes (`class_name`) or JSON objects.

### 2.1 Hero (template)
```
HeroDef:
  id: String                      # "hero_ignis"
  name: String
  rarity: enum {COMMON,RARE,EPIC,LEGENDARY,MYTHIC}
  hero_class: enum {WARRIOR,RANGER,MAGE,HEALER,ASSASSIN}
  element: enum {FIRE,WATER,NATURE,LIGHT,DARK}
  base_stats: StatBlock           # at level 1, 1★
  growth_per_level: StatBlock     # linear per-level additions
  max_stars: int                  # by rarity (3..6)
  passive_id: String              # -> AbilityDef
  ultimate_id: String             # -> AbilityDef
  ascension_unlocks: Array[{star:int, unlock:String}]  # e.g. 3★->passive_t2
  sprite: Texture / path
  skins: Array[String]            # cosmetic ids
  shard_item_id: String           # currency bucket for dupes
```

### 2.2 StatBlock (shared value object)
```
StatBlock:
  hp: float
  atk: float
  def: float
  atk_speed: float
  crit_chance: float
  crit_dmg: float
  ult_charge_rate: float
```

### 2.3 Ability (passive & ultimate share one schema)
```
AbilityDef:
  id: String
  name: String
  type: enum {PASSIVE, ULTIMATE}
  trigger: enum {ALWAYS, ON_KILL, ON_HIT, ON_TAKE_DMG, ULT_READY, ...}
  effects: Array[Effect]          # data-driven effect list (see 2.4)
  target: enum {SELF, ALLIES, ALLIES_ELEMENT, ENEMIES, ENEMY_LOWEST_HP, AOE, ...}
  scaling: {stat:"ATK", mult:3.2}
  icon: Texture
  description_template: String     # "AoE {mult*100}% ATK to enemies"
```

### 2.4 Effect (the data-driven combat verb — keeps combat generic)
```
Effect:
  kind: enum {DAMAGE, HEAL, SHIELD, BUFF, DEBUFF, DOT, STUN, SUMMON, REVIVE, ...}
  stat_affected: String (for buffs)   # "atk"
  amount: float / formula
  duration: float (0 = instant)
  chance: float
```
> Abilities are **compositions of Effects** → new abilities are authored as data, the combat engine just executes a list of Effects. This is the single most important scalability decision in the combat layer.

### 2.5 Equipment (template)
```
GearDef:
  id: String
  slot: enum {WEAPON, ARMOR, RING, ARTIFACT}
  rarity: enum {COMMON,RARE,EPIC,LEGENDARY}
  main_stat_type: String              # slot-appropriate
  main_stat_base: float
  main_stat_growth: float             # per gear-level
  possible_substats: Array[String]    # pool to roll from
  set_id: String (optional)           # for set bonuses (later)
  icon / sprite
```
Instanced gear (owned by player) is a separate runtime object — see §3.2.

### 2.6 SetBonus (later expansion, data-only)
```
SetDef:
  id, name
  bonuses: Array[{pieces:int, effects:Array[Effect]}]   # 2pc, 4pc
```

### 2.7 Enemy
```
EnemyDef:
  id, name
  archetype: enum {BRUTE, SHOOTER, CASTER, SWARM, HEALER}
  element
  base_stats: StatBlock
  ability_ids: Array[String]
  affixes_allowed: Array[String]      # elite modifiers
  is_boss: bool
  boss_phases: Array[{hp_pct:float, on_enter:Array[Effect]}]  # phase changes
  sprite
```

### 2.8 Dungeon / Chapter
```
ChapterDef:
  id, name, biome, order:int
  element_theme: element
  enemy_pool: Array[String]           # enemy ids
  boss_id: String
  mini_boss_id: String
  tileset: path
  idle_income_rate: float             # set when this chapter's boss cleared
  unlock_condition: {prev_chapter_cleared}

DungeonDef (a stage within a chapter):
  id, chapter_id, stage_number
  difficulty: enum {NORMAL, HARD, NIGHTMARE}
  room_count_range: [min,max]
  room_pool: Array[{room_type, weight}]  # NORMAL,ELITE,TREASURE,REST,EVENT
  recommended_power: int
  energy_cost: int
  enemy_level_scaling: formula
  loot_table_id: String
  boss_loot_table_id: String
```

### 2.9 LootTable
```
LootTableDef:
  id
  entries: Array[LootEntry]
  guaranteed: Array[LootEntry]        # always drop
LootEntry:
  item_pool: enum {GOLD, GEMS, GEAR, HERO_SHARD, HERO_XP, EVENT_TOKEN, CHEST, DUST}
  ref_id: String (optional)           # specific item, else rolled
  weight: float
  min_qty, max_qty: int
  rarity_weights: {common:.., rare:.., ...}   # for gear rolls
  drop_condition: enum {ALWAYS, BOSS, MINI_BOSS, FIRST_CLEAR, RARE_ROLL}
  pity_group: String (optional)       # bad-luck-protection bucket
```

### 2.10 Quest (Daily/Weekly template)
```
QuestDef:
  id, scope: enum {DAILY, WEEKLY, EVENT, ACHIEVEMENT}
  objective_type: enum {CLEAR_DUNGEON, WIN_FIGHTS, SPEND_ENERGY, UPGRADE_HERO,
                        SALVAGE_GEAR, SUMMON, OPEN_CHEST, EARN_GOLD, ...}
  target_count: int
  rewards: Array[LootEntry]
  activity_points: int                # feeds activity bar
  tiers: Array[...]                   # for tiered achievements
```

### 2.11 Achievement
```
AchievementDef:
  id, name, category
  tiers: Array[{threshold:int, rewards:Array[LootEntry], cosmetic:String?}]
  objective_type (same enum as quests)
  hidden: bool
```

### 2.12 Battle Pass (season)
```
BattlePassDef:
  season_id, name, start, end (or duration_days)
  tiers: Array[{tier:int, xp_required:int,
                free_rewards:Array[LootEntry],
                premium_rewards:Array[LootEntry]}]
  premium_price_id, premium_plus_price_id
  featured_hero_id
  xp_sources: {run:int, daily_quest:int, weekly:int, event:int}
```

### 2.13 Event
```
EventDef:
  id, name, type: enum {ELEMENT_RUSH, BOSS_RUSH, LOGIN, COLLECTION, WHEEL_BOOST}
  start, end
  token_item_id (optional, expiring)
  event_shop: Array[ShopEntry]
  special_dungeon_id (optional)
  config: Dictionary                  # type-specific params
```

### 2.14 Shop
```
ShopEntry:
  id, tab: enum {FEATURED, GEMS, GOLD, ENERGY, SKINS, DAILY, WEEKLY, EVENT}
  cost: {currency: enum {USD_IAP, GEMS, GOLD, AD, EVENT_TOKEN}, amount}
  contents: Array[LootEntry]
  iap_product_id: String (if USD_IAP)
  purchase_limit: {per: enum{ONCE,DAILY,WEEKLY,SEASON}, count:int}
  available_from / until
  is_remote_configurable: bool        # offers driven by remote config later
```

### 2.15 VIP
```
VipDef:
  price_id
  daily_gems: int
  energy_regen_seconds: int
  extra_inventory_slots: int
  gold_bonus_pct: float
  extra_daily_quests: int
  auto_claim: bool
  cosmetics: Array[String]
```

### 2.16 Cosmetic
```
CosmeticDef:
  id, type: enum {HERO_SKIN, FRAME, AVATAR, TITLE, EMOTE, BANNER}
  applies_to: String (hero id for skins, else account)
  asset: path
  source: enum {SHOP, BP, VIP, EVENT, ACHIEVEMENT}
```

---

## 3. Player Save State (mutable — persisted, see `07`)

### 3.1 PlayerProfile (root)
```
PlayerProfile:
  save_version: int
  player_id: String (local uuid)
  account_level: int
  account_xp: int
  created_at, last_seen: timestamp
  settings: {sound, music, notif_flags, language, default_speed}
  currencies: {gold:int, gems:int, dust:int, event_tokens:{event_id:int}, ...}
  energy: {current:int, last_regen_timestamp:int}
  idle: {last_claim_timestamp:int, highest_chapter_cleared:int}
  heroes: Array[OwnedHero]
  inventory: Array[OwnedGear]
  materials: {item_id:int}            # hero shards, xp potions, etc.
  cosmetics_owned: Array[String]
  equipped_cosmetics: {frame, title, avatar, hero_skins:{hero_id:skin_id}}
  formation: Array[hero_uid]          # current team (ordered slots)
  progress: {chapters:{id:{stars, difficulties_cleared, first_clear_done}}}
  quests: {daily:[...], weekly:[...], activity_daily:int, activity_weekly:int,
           daily_reset_at, weekly_reset_at}
  achievements: {id: {tier_claimed:int, progress:int}}
  battle_pass: {season_id, xp:int, tier:int, premium_owned:bool,
                claimed_free:[tiers], claimed_premium:[tiers]}
  vip: {active:bool, expires_at, last_daily_claim}
  login_calendar: {month_id, days_claimed:[..], streak:int}
  lucky_wheel: {spins_today:int, reset_at}
  events: {event_id: {progress, claimed}}
  shop: {daily_offers:[...], purchase_counts:{entry_id:count}, refresh_at}
  mailbox: Array[MailItem]
  stats/analytics: {runs_total, playtime, ...}
  pity: {gacha_counter:int, loot_pity:{group:int}}
  checksum / signature                # anti-tamper (see 07)
```

### 3.2 OwnedHero (instance)
```
OwnedHero:
  uid: String                         # unique instance id
  def_id: String                      # -> HeroDef
  level: int
  stars: int
  equipped_gear: {WEAPON:uid, ARMOR:uid, RING:uid, ARTIFACT:uid}
  # shards tracked in materials[shard_item_id], not here
```

### 3.3 OwnedGear (instance)
```
OwnedGear:
  uid: String
  def_id: String                      # -> GearDef
  level: int
  main_stat_value: float
  substats: Array[{type:String, value:float}]   # rolled at drop
  locked: bool
  equipped_by: hero_uid (nullable)
```

---

## 4. Runtime Access Layer (autoload singletons)

| Singleton | Responsibility |
|---|---|
| `ContentDB` | Loads all `*Def` resources at boot into id→def dictionaries. Read-only. |
| `PlayerData` | Holds `PlayerProfile`, exposes typed getters/setters, emits signals on change. |
| `SaveManager` | Serialize/deserialize/encrypt/version-migrate (see `07`). |
| `EconomyService` | Applies faucets/sinks, validates transactions, single source of truth for currency math. |
| `CombatResolver` | Pure function: (team, dungeon, seed) → run result + loot. Deterministic, testable. |

**Rule:** UI never reads/writes save fields directly — it goes through services, which emit signals; UI reacts. Keeps data integrity and makes the economy auditable in one place.

---

## 5. Why This Structure Scales

- **New hero/gear/dungeon/event = new data file.** Zero systems code. A "season" is a folder of `.tres`.
- **Abilities/enemies = composed Effects**, so novel mechanics are data, not new combat branches.
- **Loot/quests/shop/BP all reference the same `LootEntry` primitive** → one reward-granting code path, reused everywhere.
- **Save references defs by stable id**, so content can be extended without breaking old saves (missing-id = graceful skip + migration).
- **Remote-config seam** (`is_remote_configurable`) lets offers/events tune post-launch without app updates.
