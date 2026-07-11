# 09 — Development Roadmap

> Philosophy: **vertical slices**. Every milestone ends with a **playable build**. Build the fun core first (combat + loot + upgrade loop), *then* wrap it in retention and monetization, *then* scale content. Systems before content; content is cheap once systems exist. Time estimates assume a solo dev part-time; treat them as *relative sizing*, not deadlines.

---

## Guiding Order of Operations

```
Foundations → Core Loop (the fun) → Progression → Meta systems →
  Retention → Monetization → Content scale → Polish/Launch → Live-ops → Online
```
**Do not** build monetization before the core loop is fun. A game that isn't fun to play for free won't be paid for.

---

## Phase 0 — Foundations (project skeleton)
*Goal: engine boots, data pipeline works, save works. No gameplay yet.*
- Godot 4 project, folder structure (`08`), git, `.gitignore`, GUT test addon.
- Autoloads scaffold: `EventBus`, `GameConfig`, `ContentDB`, `SaveManager`, `PlayerData`, `EconomyService`.
- `Resource` def classes (`scripts/defs/`) + `PlayerProfile`/`OwnedHero`/`OwnedGear` with `to_dict/from_dict`.
- Save system: atomic write, load, versioning, migration harness (`07`) + round-trip test.
- `data_validator` + a handful of placeholder `.tres` (2 heroes, 2 enemies, 1 chapter, 1 dungeon, 1 loot table).
- **Deliverable:** app boots, loads content, creates/saves/loads a profile, tests green.

## Phase 1 — Core Combat Loop (the fun) ★ most important
*Goal: enter a dungeon, watch an auto-battle, win, get loot. This must feel good.*
- `CombatResolver` deterministic tick sim: units, attack cooldowns, damage formula, elements, ult meter, `AbilityRunner` executing `Effect` lists.
- `DungeonBuilder` (seeded room list) + `LootRoller` (weighted + pity).
- `combat_scene` visualizer: unit sprites, hp/ult bars, damage numbers, hit VFX, speed x1/x2/x3, pause/retreat.
- Minimal battle-select + victory/reward screen.
- **Deliverable:** playable 2–3 min dungeon run producing loot. *Playtest for feel.*

## Phase 2 — Progression & Upgrades
*Goal: rewards mean something — spend them, get stronger, go deeper.*
- Hero roster + hero detail (level up via Gold curve, stat growth).
- Equipment: drops, equip, gear level upgrades, sub-stats, salvage → dust.
- Inventory screen (filters, sort, lock, bulk-salvage).
- Formation editor (team power calc).
- Chapters/stages progression + difficulty tiers + recommended power.
- `EconomyService` gold faucets/sinks wired; exponential cost curves from `02`.
- **Deliverable:** full micro→meso loop: run → loot → upgrade → deeper → repeat.

## Phase 3 — Energy & Idle
*Goal: session pacing + return incentive.*
- Energy: cap, 1/8min regen, timestamps, cost per run, refill hooks.
- Idle/offline income (highest-chapter-based, 8h cap) + Home idle-claim card.
- Home hub screen with resource bar, feature grid, "next goal" strip.
- Time/offline recompute on resume; clock-rewind clamp.
- **Deliverable:** the game now has a natural stop/return rhythm; opening always rewards.

## Phase 4 — Hero Depth & Gacha
*Goal: the collection chase.*
- Rarities, stars/ascension (shards), ability unlocks at star breakpoints.
- Summon/gacha with published rates + pity; dupes→shards.
- Collections screen + completion bonuses.
- **Deliverable:** meaningful roster-building and long-term hero chase.

## Phase 5 — Retention Systems
*Goal: reasons to come back daily/weekly.*
- Daily login calendar; daily & weekly quests → activity bars → milestone chests.
- Achievements (tiered) — major Gem faucet.
- Lucky Wheel (daily spin).
- Local push notifications (opt-in, categories, respectful cadence per `03`).
- **Deliverable:** a full daily-return loop; D1/D7 hooks in place.

## Phase 6 — Monetization Layer
*Goal: fair revenue, non-P2W. Only after the free game is fun.*
- Shop (gem/gold/energy/skins/daily/weekly/starter/beginner bundle).
- Rewarded Ads (AdMob) — optional, capped, offline-safe hiding.
- Battle Pass (free + premium tracks, seasonal).
- VIP subscription (convenience/cosmetics; P2W audit per `04`).
- Google Play Billing integration + Restore Purchases + entitlement re-check.
- **Deliverable:** complete monetization stack; economy sim validated (`02 §9`).

## Phase 7 — Content Pass 1 (prove the content pipeline)
*Goal: show that content = data.*
- Author real content: ~15–20 heroes across rarities/classes/elements, 3–4 biomes/chapters with bosses, gear sets, enemy roster + affixes, first live event, season 1 Battle Pass.
- Balance pass using `economy_sim` + playtesting.
- **Deliverable:** enough content for weeks of play; validated that new content needs no new code.

## Phase 8 — Polish, UX & Soft Launch
*Goal: ship-quality first impression + tuning data.*
- Onboarding/tutorial (first-10-min scripted reward beats), feature-gating drip.
- Juice pass: audio, VFX, transitions, haptics; theme consistency.
- Settings, cloud save (Play Games Saved Games), localization scaffold.
- Analytics (Firebase) + Remote Config for offers/events.
- Performance/battery pass; low-end device test; store assets (icon, screenshots, listing).
- **Soft launch** in 1–2 small markets → read D1/D7/retention/economy → tune.
- **Deliverable:** a tuned, stable, launch-ready build.

## Phase 9 — Global Launch + Live-Ops
*Goal: sustain & grow.*
- Global release.
- Recurring **season cadence** (~30 days): new BP, new event, 1–3 new heroes/biome — all data.
- Live-ops calendar, A/B tests on offers/pacing, retention/economy iteration from analytics.
- Community: patch notes, feedback loop, balance hotfixes via config.

## Phase 10 — Online Expansion (post-traction, optional)
*Goal: social & competitive retention once the single-player game proves out.*
- Backend (managed BaaS to stay solo-friendly) + authoritative validation for competitive modes.
- Guilds (guild shop, guild bosses) → async PvP/Arena → co-op raids (in that ROI order).
- Endless Tower mode (huge retention, tiny code) can ship earlier as offline content.

---

## Cross-Cutting Practices (every phase)
- **Every phase ends playable + tested** (GUT unit tests for economy/combat/save; manual playtest for feel).
- **Data-driven from day one** — never hardcode a number that belongs in `GameConfig`/data.
- **Balance via `economy_sim`**, re-run whenever a curve changes.
- **Commit per vertical slice**; keep the design docs (`docs/`) updated as the source of truth when decisions change.
- **Fun-first gate:** do not advance to monetization (Phase 6) until Phases 1–3 are independently fun in playtests.

---

## Suggested First Coding Steps (once these docs are approved)
1. Init Godot 4 project + folder structure + autoload stubs + GUT.
2. Implement `Resource` def classes and `PlayerProfile` save round-trip (Phase 0).
3. Implement `CombatResolver` + a headless test that runs a scripted battle to completion (Phase 1 logic before visuals).
4. Build the combat visualizer scene and the first playable dungeon.
5. Playtest the core loop → only then proceed to Phase 2.

> **Approval gate reminder:** No engine code is written until the design (docs 00–09) is reviewed and approved. This roadmap is the agreed build order, not a green light to start coding.
