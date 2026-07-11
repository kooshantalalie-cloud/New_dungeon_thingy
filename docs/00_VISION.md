# 00 — High-Level Vision

> Working title: **Dungeon Keepers** (placeholder — final name TBD)
> Genre: Idle Dungeon RPG · Platform: Android · Engine: Godot 4 (GDScript) · Team: Solo · Offline-first

---

## 1. The One-Sentence Pitch

> **Send your team of heroes into 2-minute auto-battle dungeons, collect loot, permanently power up your account, and come back when your energy refills.**

## 2. The Fantasy

The player is a **Dungeon Master / Guild Leader**, not a single avatar. They *own* a roster of heroes and *send* them on runs. The satisfaction is **collection + permanent growth + numbers going up**, not twitch skill. This is the same emotional engine as *AFK Arena*, *Idle Heroes*, and *Archero*, but compressed into snackable sessions.

## 3. Why This Concept Wins for a Solo Dev

| Constraint | How the concept respects it |
|---|---|
| **Solo dev** | Auto-battle = no complex input handling, no netcode, no physics tuning. |
| **Simple 2D top-down** | Fixed camera, sprite sheets, tween-based movement. No 3D, no lighting. |
| **Minimal animations** | Heroes/enemies use 2–3 frame idle + attack. Damage numbers + particles do the "juice". |
| **Offline-first** | Single-device save file. No servers to run or pay for. |
| **2–3 min sessions** | Short dungeons fit commute/toilet/queue play — the mobile sweet spot. |
| **Expandable** | New heroes, dungeons, elements, events are pure **data**, not new code. |

## 4. Core Loop (30-second version)

```
Spend Energy → Enter Dungeon (2-3 min auto-battle) → Earn Loot & Gold
      ↑                                                     ↓
  Energy regens                                    Upgrade Heroes / Gear
   over time                                                ↓
      ↑                                          Account gets stronger
      └──────────────── Player leaves ← ─────────── Deeper dungeons unlock
```

## 5. Design Pillars (the tie-breakers for every future decision)

1. **Respect the player's time and wallet.** Never force an ad. Never gate fun behind a paywall. Monetize *convenience, cosmetics, and acceleration* — never combat power.
2. **Every session ends with a reward.** No empty runs. Dopamine on a schedule.
3. **Numbers always go up.** There is always a next upgrade visible and affordable-soon.
4. **Content is data, not code.** A designer (future me) adds a hero by editing a JSON/`Resource`, never by touching systems.
5. **Ship-able in slices.** Every milestone produces a playable build.

## 6. Target Audience

- **Primary:** Casual RPG / gacha-curious players, 18–40, who play in short bursts and enjoy collection & progression more than reflex challenge.
- **Secondary:** Idle-game veterans looking for a lighter, less spreadsheet-y experience.
- **Motivations (Quantic Foundry lens):** Completion, Power (progression), Design/collection. **Low** on Destruction/Competition — so PvP is *optional future content*, not core.

## 7. What This Game Is NOT

- Not a twitch/skill action game (that's *Archero* — harder to balance solo).
- Not Pay-to-Win. Spending buys *time and looks*, never *stats that gate content*.
- Not an always-online live-service at launch. Online is a **later** layer.
- Not a bottomless-complexity theorycrafting sim at launch — depth is added over seasons.

## 8. Commercial Thesis

Free-to-play with a **layered monetization stack** (see `04_MONETIZATION.md`):
Rewarded ads (broad, low-value) → Battle Pass ($5/mo, the volume driver) → VIP subscription ($5–8/mo, convenience) → IAP bundles (whales). Industry benchmark: healthy casual RPG runs **2–5% payer conversion**, **ARPDAU $0.05–0.15**. We design so the game is fully enjoyable at $0 and *pleasant* to spend on.

## 9. First-Year North Star

- **D1 retention ≥ 40%**, **D7 ≥ 15%**, **D30 ≥ 6%** (healthy casual-RPG targets).
- Enough content that a daily free player has meaningful goals for **12+ months** (see `03_RETENTION.md` §Long-Term Ladder).
- A **content pipeline** where one new "season" (heroes + dungeon biome + event) is ~1–2 weeks of solo work because it's data-driven.

## 10. Document Map

| # | Doc | Purpose |
|---|---|---|
| 00 | `00_VISION.md` | This file — the north star. |
| 01 | `01_GAME_DESIGN.md` | Full GDD: every system, in detail. |
| 02 | `02_ECONOMY.md` | Currency faucets/sinks, upgrade curves, balancing math. |
| 03 | `03_RETENTION.md` | Daily/weekly/seasonal hooks, notifications, long-term ladder. |
| 04 | `04_MONETIZATION.md` | Shop, VIP, Battle Pass, ads, pricing, ethics rules. |
| 05 | `05_UI_WIREFRAMES.md` | Text wireframes of every screen. |
| 06 | `06_DATABASE.md` | Data schema for heroes, gear, dungeons, loot, etc. |
| 07 | `07_SAVE_SYSTEM.md` | Save format, versioning, anti-cheat, offline-first. |
| 08 | `08_FOLDER_STRUCTURE.md` | Godot 4 project layout & architecture. |
| 09 | `09_ROADMAP.md` | Milestone-by-milestone build order. |

> **Approval gate:** Per the brief, implementation begins only after these documents are reviewed and approved. Nothing below is code — it is the blueprint.
