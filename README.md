# Dungeon Daddy *(working title)* — Idle Dungeon RPG

A commercially-viable, offline-first **Free-to-Play Android** idle dungeon RPG built solo in **Godot 4 (GDScript)**. Send a team of heroes into 2–3 minute auto-battle dungeons, collect loot, permanently power up your account, and return when your energy refills.

> **Status: DESIGN APPROVED · Phase 1 (Core Combat Loop) playable.** The full design blueprint lives in `docs/`; the engine is being built per the [roadmap](docs/09_ROADMAP.md). You can now play a full run: **Boot → Battle Select → auto-battle → rewards**. See [DEV_SETUP](docs/DEV_SETUP.md) to run it and [DECISIONS](docs/DECISIONS.md) for implementation ADRs.

## Design Documents (read in order)

| # | Document | What's inside |
|---|---|---|
| 00 | [Vision](docs/00_VISION.md) | The pitch, pillars, audience, why it fits a solo dev. |
| 01 | [Game Design (GDD)](docs/01_GAME_DESIGN.md) | Every system: loop, combat, heroes, gear, dungeons, bosses, quests, events, seasons. |
| 02 | [Economy](docs/02_ECONOMY.md) | Currencies, faucets/sinks, exponential cost curves, energy & gacha math, anti-inflation. |
| 03 | [Retention](docs/03_RETENTION.md) | Daily/weekly/seasonal loops, notifications, onboarding, 12-month ladder. |
| 04 | [Monetization](docs/04_MONETIZATION.md) | Ads, VIP, Battle Pass, shop, pricing — **strictly non-Pay-to-Win**. |
| 05 | [UI Wireframes](docs/05_UI_WIREFRAMES.md) | Text wireframes of every screen. |
| 06 | [Database / Data Structure](docs/06_DATABASE.md) | Content schemas + player save schema. |
| 07 | [Save System](docs/07_SAVE_SYSTEM.md) | Offline-first, atomic, versioned, tamper-resistant saves. |
| 08 | [Folder Structure & Architecture](docs/08_FOLDER_STRUCTURE.md) | Godot 4 project layout & data→logic→UI architecture. |
| 09 | [Development Roadmap](docs/09_ROADMAP.md) | Milestone-by-milestone build order (vertical slices). |

## Core Pillars
1. Respect the player's time and wallet — never force ads, never Pay-to-Win.
2. Every session ends with a reward.
3. Numbers always go up.
4. Content is data, not code.
5. Ship in playable slices.

## Tech at a glance
- **Engine:** Godot 4 · **Language:** GDScript · **Platform:** Android · **Art:** simple 2D top-down · **Model:** offline-first F2P (online later).

## Build & run
Requires **Godot 4.4**. Open `project.godot` and press Play (the Boot screen runs a Phase 0 self-check), or run the tests headless:
```bash
./run_tests.sh          # or: GODOT=/path/to/godot ./run_tests.sh
```
Full instructions in [docs/DEV_SETUP.md](docs/DEV_SETUP.md).

## Project layout
```
autoload/            global services (EventBus, ContentDB, SaveManager, PlayerData, EconomyService, RunService, TimeService)
scripts/config/      GameConfig — all tunable numbers & curves
scripts/defs/        content schema classes (HeroDef, GearDef, DungeonDef, LootTableDef, …)
scripts/save/        PlayerProfile, OwnedHero/OwnedGear, SaveIO, SaveMigrations
scripts/combat/      deterministic sim: CombatResolver, CombatState, CombatUnit, AbilityRunner, DamageFormula, ElementTable
scripts/dungeon/     DungeonBuilder (seeded rooms), LootRoller (weighted loot)
scripts/util/        Rng (seeded, deterministic)
data/**/*.json       authored content (heroes, enemies, abilities, gear, chapters, dungeons, loot)
combat_scene/        auto-battle visualizer (replays the resolved run)
ui/screens/          boot, battle_select, victory
tests/               dependency-free test runner + suites (content, save, economy, combat, dungeon, loot)
```

---
*Current step:* Phase 1 of the [roadmap](docs/09_ROADMAP.md) — the core auto-battle loop is playable end to end. *Next:* Phase 2 — progression & upgrades (hero leveling, equipment, inventory).
