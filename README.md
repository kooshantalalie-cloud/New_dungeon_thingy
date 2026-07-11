# Dungeon Keepers *(working title)* — Idle Dungeon RPG

A commercially-viable, offline-first **Free-to-Play Android** idle dungeon RPG built solo in **Godot 4 (GDScript)**. Send a team of heroes into 2–3 minute auto-battle dungeons, collect loot, permanently power up your account, and return when your energy refills.

> **Status: DESIGN PHASE.** Per the project brief, no engine code is written until the design documents below are reviewed and approved. This repo currently contains the full design blueprint only.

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

---
*Next step after approval:* Phase 0 of the [roadmap](docs/09_ROADMAP.md) — project skeleton, autoloads, save round-trip.
