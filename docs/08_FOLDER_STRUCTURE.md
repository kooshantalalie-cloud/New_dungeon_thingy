# 08 — Godot 4 Folder Structure & Architecture

> Principles: **separation of data / logic / presentation**, **autoload singletons for global services**, **scene-per-screen UI**, **content as data**. Optimized for a solo dev to navigate and for infinite content growth without code sprawl.

---

## 1. Architecture Overview

```
        ┌────────────────────────────────────────┐
        │            AUTOLOAD SERVICES            │  (global singletons)
        │  ContentDB · PlayerData · SaveManager   │
        │  EconomyService · CombatResolver ·      │
        │  EventBus · AudioManager · AdManager ·  │
        │  IAPManager · NotificationManager       │
        └───────────────┬────────────────────────┘
                        │ signals (EventBus)
        ┌───────────────┴────────────────────────┐
        │                UI LAYER                 │  (Control scenes per screen)
        │  Home · Battle · Heroes · Bag · Shop …  │
        └───────────────┬────────────────────────┘
                        │ requests
        ┌───────────────┴────────────────────────┐
        │             GAMEPLAY LAYER              │
        │  Combat scene · Unit · Ability runner   │
        │  Dungeon builder · Loot roller          │
        └───────────────┬────────────────────────┘
                        │ reads
        ┌───────────────┴────────────────────────┐
        │              DATA (res://data)          │  (.tres content, read-only)
        └─────────────────────────────────────────┘
```

- **UI never mutates save directly** — it calls services; services mutate `PlayerData` and emit signals via `EventBus`; UI reacts. One-way data flow → predictable, debuggable.
- **CombatResolver is a pure, deterministic function** (team + dungeon + seed → result) so combat is unit-testable and could later be server-validated.

---

## 2. Folder Tree

```
res://
├── project.godot
├── docs/                          # these design docs travel with the repo
│
├── autoload/                      # global singletons (registered in Project Settings)
│   ├── event_bus.gd               # global signal hub (decouples systems)
│   ├── content_db.gd              # loads & indexes all data defs
│   ├── player_data.gd             # holds PlayerProfile, typed accessors, signals
│   ├── save_manager.gd            # serialize/encrypt/version/migrate
│   ├── economy_service.gd         # faucets/sinks, currency validation
│   ├── combat_resolver.gd         # deterministic run simulation
│   ├── audio_manager.gd
│   ├── ad_manager.gd              # rewarded ads (AdMob); no-op offline
│   ├── iap_manager.gd             # Google Play Billing; entitlements/restore
│   ├── notification_manager.gd    # local push scheduling
│   ├── time_service.gd            # server-safe-ish time, offline calc helpers
│   └── game_config.gd             # tunable constants (curves, caps) - hot-tunable
│
├── data/                          # === CONTENT (data-driven) ===
│   ├── heroes/          *.tres     # HeroDef per hero
│   ├── abilities/       *.tres     # AbilityDef (passives + ultimates)
│   ├── gear/            *.tres     # GearDef templates
│   ├── sets/            *.tres     # SetDef (later)
│   ├── enemies/         *.tres     # EnemyDef
│   ├── chapters/        *.tres     # ChapterDef
│   ├── dungeons/        *.tres     # DungeonDef (stages)
│   ├── loot_tables/     *.tres     # LootTableDef
│   ├── quests/          *.tres     # QuestDef (daily/weekly/achv)
│   ├── achievements/    *.tres
│   ├── battle_pass/     *.tres     # per-season BattlePassDef
│   ├── events/          *.tres     # EventDef
│   ├── shop/            *.tres     # ShopEntry / offers
│   ├── vip/             vip.tres
│   └── cosmetics/       *.tres
│
├── scripts/                       # === LOGIC / classes (no scenes) ===
│   ├── defs/                       # Resource class definitions (schemas from doc 06)
│   │   ├── hero_def.gd  (class_name HeroDef)
│   │   ├── stat_block.gd
│   │   ├── ability_def.gd
│   │   ├── effect.gd
│   │   ├── gear_def.gd
│   │   ├── enemy_def.gd
│   │   ├── chapter_def.gd  · dungeon_def.gd
│   │   ├── loot_table_def.gd  · loot_entry.gd
│   │   ├── quest_def.gd  · achievement_def.gd
│   │   ├── battle_pass_def.gd  · event_def.gd  · shop_entry.gd
│   │   └── cosmetic_def.gd  · vip_def.gd
│   ├── save/                       # PlayerProfile, OwnedHero, OwnedGear + to_dict/from_dict
│   │   ├── player_profile.gd
│   │   ├── owned_hero.gd
│   │   └── owned_gear.gd
│   ├── combat/                     # pure logic used by CombatResolver & the visual scene
│   │   ├── combat_state.gd         # tick simulation state
│   │   ├── combat_unit.gd          # runtime unit (from hero/enemy)
│   │   ├── ability_runner.gd       # executes Effect lists
│   │   ├── damage_formula.gd       # single damage/heal math source
│   │   └── element_table.gd
│   ├── dungeon/
│   │   ├── dungeon_builder.gd      # template -> concrete room list (seeded)
│   │   └── loot_roller.gd          # LootTable -> rewards (with pity)
│   └── util/
│       ├── rng.gd                  # seeded RNG wrapper
│       ├── formulas.gd             # cost/income curve helpers
│       └── ids.gd
│
├── ui/                            # === PRESENTATION (scene per screen) ===
│   ├── theme/                     # Godot Theme resource, fonts, styleboxes
│   ├── components/                # reusable Control scenes
│   │   ├── resource_bar.tscn/.gd
│   │   ├── bottom_nav.tscn/.gd
│   │   ├── hero_card.tscn/.gd
│   │   ├── gear_card.tscn/.gd
│   │   ├── reward_popup.tscn/.gd
│   │   ├── ad_button.tscn/.gd
│   │   └── currency_label.tscn/.gd
│   ├── screens/
│   │   ├── boot/                   # splash + load ContentDB + load save
│   │   ├── home/                   # town/home hub
│   │   ├── battle_select/          # dungeon chapter/stage select
│   │   ├── heroes/                 # roster, detail, summon
│   │   ├── inventory/              # bag
│   │   ├── shop/                   # shop tabs
│   │   ├── battle_pass/
│   │   ├── quests/                 # daily/weekly/achievements
│   │   ├── events/                 # events hub, lucky wheel, login calendar
│   │   ├── settings/
│   │   └── popups/                 # login calendar, offers, level-up, etc.
│   └── main.tscn/.gd               # root: hosts nav + swaps screen content
│
├── combat_scene/                  # === the visual auto-battle ===
│   ├── combat.tscn/.gd            # renders CombatResolver's deterministic run
│   ├── unit_view.tscn/.gd        # sprite + hp bar + ult bar + anim
│   ├── damage_number.tscn/.gd
│   └── vfx/                       # hit/particle scenes
│
├── assets/                        # === ART / AUDIO ===
│   ├── sprites/
│   │   ├── heroes/  enemies/  gear/  tilesets/  ui/  vfx/
│   ├── fonts/
│   ├── audio/
│   │   ├── music/  sfx/
│   └── icons/
│
├── tests/                         # GUT (Godot Unit Test) tests
│   ├── test_economy.gd
│   ├── test_combat_resolver.gd
│   ├── test_save_migration.gd
│   ├── test_loot_roller.gd
│   └── fixtures/                   # captured saves per version
│
└── tools/                         # editor tools / dev utilities
    ├── save_inspector.gd          # export/import plain-JSON save (dev)
    ├── economy_sim.gd             # offline reference-player simulation
    └── data_validator.gd          # boot-time check: all ids resolve, no dangling refs
```

---

## 3. Autoload Singletons (registration order matters)

| Order | Singleton | Depends on |
|---|---|---|
| 1 | `EventBus` | — (just signals) |
| 2 | `GameConfig` | — (constants) |
| 3 | `TimeService` | — |
| 4 | `ContentDB` | GameConfig |
| 5 | `SaveManager` | ContentDB |
| 6 | `PlayerData` | SaveManager, ContentDB |
| 7 | `EconomyService` | PlayerData, ContentDB, EventBus |
| 8 | `CombatResolver` | ContentDB |
| 9 | `AudioManager`, `AdManager`, `IAPManager`, `NotificationManager` | EventBus, PlayerData |

Boot scene waits for ContentDB + save load before showing Home.

---

## 4. Key Architectural Rules

1. **Data → Logic → UI, one direction.** UI listens to `EventBus`/`PlayerData` signals; never pokes internals.
2. **All reward-granting goes through `EconomyService.grant(LootEntry[])`** — one audited code path for loot, quests, shop, BP, events.
3. **All currency spending goes through `EconomyService.try_spend(...)`** which validates & clamps.
4. **CombatResolver is pure & deterministic** (seed in → result out). The `combat_scene` is *just a replay/visualizer* of that result → the game is fair even if visuals are skipped/sped/swept.
5. **Content is never referenced by index, only by stable id.**
6. **`data_validator.gd` runs at boot in dev** to catch dangling ids/broken refs before they ship.
7. **No business logic in `.tscn` scripts** beyond view wiring; logic lives in `scripts/`.
8. **Tunable numbers live in `GameConfig`/data**, never hardcoded in systems → balancing without code edits.

---

## 5. Why This Scales for a Solo Dev

- Adding content = dropping `.tres` files in `data/` → the systems already handle them. A whole season is a content PR, not an engineering project.
- Screens are isolated scenes → I can build/iterate one at a time (matches the milestone roadmap).
- Pure combat + services are unit-testable → I catch economy/combat regressions without manual play-testing every change.
- Online features later slot in as new autoloads (`NetworkManager`, `GuildService`) reusing the same data/services — no rewrite.
- Clear separation means when I return to the project after weeks, the structure tells me where everything is.
