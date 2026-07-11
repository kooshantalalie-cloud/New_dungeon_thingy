# 01 — Game Design Document (GDD)

> Read `00_VISION.md` first. Economy math lives in `02_ECONOMY.md`; this doc defines *systems and rules*.

---

## Table of Contents
1. Core Gameplay Loop
2. Combat Model (auto-battle)
3. Player Progression
4. Currencies
5. Energy System
6. Hero System
7. Equipment System
8. Inventory
9. Enemy System
10. Dungeon Generation
11. Boss Fights
12. Loot Tables
13. Daily Quests
14. Weekly Quests
15. Achievements
16. Battle Pass (summary — see `04`)
17. VIP (summary — see `04`)
18. Rewarded Ads (summary — see `04`)
19. Push Notifications (summary — see `03`)
20. Live Events
21. Season System
22. Collections
23. Future Expansion

---

## 1. Core Gameplay Loop

### Micro-loop (inside a run, ~2–3 min)
```
Enter dungeon → Room 1 (enemies) → Room 2 → ... → Mini-boss room →
  → more rooms → Final boss → Victory screen → Loot
```
- Fully **auto-battle**. The player's only in-run inputs are **optional**: tap an Ultimate button (if manual-ult mode is on), tap to speed up (x1/x2/x3), or retreat.
- A run is 5–8 rooms. Each room = a short auto-fight (10–25 s).

### Meso-loop (a session, ~3–6 min)
```
Open app → Claim idle/offline rewards → Spend energy on 1-3 runs →
  → Upgrade heroes/gear with earned gold → Check daily quests → Leave
```

### Macro-loop (day-to-day)
```
Daily login → Daily quests → Energy dumps → Battle Pass progress →
  → Weekly quests → Events → Push notification brings them back
```

**Design rule:** the app should be *fully satisfying to open for 90 seconds* (claim + one run + one upgrade) **and** reward a 20-minute deep session equally well per-minute.

---

## 2. Combat Model (Auto-Battle)

Kept deliberately simple so it is **balanceable by a solo dev** and **cheap to compute**.

### Formation
- Player brings a **team of up to 5 heroes** (unlock slots via progression: start with 3).
- Fixed top-down arena. Heroes occupy the left/bottom; enemies spawn on the right/top.
- No grid movement micro — heroes auto-approach targets using simple steering (move toward nearest valid target; melee stops at range, ranged stops at their range).

### Turn/tick model
- **Real-time with a fixed tick (e.g. 10 ticks/sec).** Each unit has an **Attack Speed** → an internal cooldown. When cooldown hits 0, it performs its basic attack on its current target.
- **Energy/Ultimate:** each hero fills an ult meter by dealing/taking damage. At 100% it auto-casts its **Ultimate** (or waits for player tap in manual mode).

### Stats (the whole stat model — keep it small)
| Stat | Meaning |
|---|---|
| **HP** | Health. |
| **ATK** | Base attack power. |
| **DEF** | Flat-ish mitigation (see formula). |
| **Attack Speed** | Attacks per second. |
| **Crit Chance / Crit Dmg** | % chance for ×crit multiplier. |
| **Ult Charge Rate** | How fast the ult meter fills. |

### Damage formula (single source of truth)
```
raw   = ATK × skill_multiplier × element_multiplier × (isCrit ? critDmg : 1)
taken = raw × (100 / (100 + DEF))          # DEF has diminishing returns, never 0-damage
final = max(1, round(taken))
```
- `element_multiplier`: 1.5 if attacker's element beats defender's, 0.75 if weak, else 1.0.
- DEF formula guarantees damage never fully negates (avoids "unkillable" walls) and never explodes.

### Elements (rock-paper-scissors + neutral)
```
Fire  > Nature > Water > Fire        (cycle, ×1.5 / ×0.75)
Light <-> Dark                        (mutual ×1.5, mirror is neutral)
```
5 elements total. Enemies and heroes carry one. Encourages **collecting a varied roster** (a monetization + retention driver without being P2W).

### Speed controls & offline
- In-run speed toggle: **x1 / x2 / x3** (x3 may be a VIP/ad perk or free — decision in `02`). Speed only affects *visual* time, not rewards.
- **Idle/AFK income:** when offline, the player passively accrues Gold (and a trickle of common loot) based on the **highest-cleared stage**, capped at e.g. 8 hours. This is the "idle" in Idle Dungeon RPG and a key retention hook (see `02_ECONOMY.md §Idle Income`).

**Why auto-battle:** removes the hardest solo-dev problems (input feel, latency, animation-cancel bugs) while keeping the collection/progression dopamine that actually retains this audience.

---

## 3. Player Progression

Multiple **parallel progression tracks** so there is *always* something to improve (the "always a next upgrade" pillar).

| Track | Currency/Resource | Feel |
|---|---|---|
| **Account Level (XP)** | Run XP | Unlocks features gradually (see gating table). Raises Energy cap slowly. |
| **Stage progress (Dungeon chapters)** | Clearing bosses | The "campaign". Gates content & idle income rate. |
| **Hero Level** | Gold + Hero XP potions | Per-hero power. |
| **Hero Stars (Ascension)** | Duplicate hero **shards** | Rarity-cap breaks; big power spikes; unlocks 2nd/3rd ability. |
| **Equipment** | Gear drops + Gold to upgrade | Gear level + rarity + set bonuses. |
| **Collection bonuses** | Owning heroes/gear | Passive account-wide stat % for completeness (retention). |

### Feature-gating ladder (drip-feed complexity → prevents Day-1 overwhelm)
| Account Lv | Unlock |
|---|---|
| 1 | Core loop: 3 hero slots, first dungeon chapter, Gold, Energy. |
| 2 | Hero leveling + first equipment slot. |
| 3 | Daily Quests + Daily Login calendar. |
| 4 | 4th hero slot, Rewarded Ads offers appear. |
| 5 | Equipment (all 4 slots), Shop opens. |
| 6 | Hero Stars/Ascension, Achievements. |
| 8 | Weekly Quests, Battle Pass. |
| 10 | 5th hero slot, Events/Lucky Wheel, VIP visible. |
| 15+ | Elemental affinity dungeons, higher chapters, Collections screen. |

**Rule:** never show a system the player can't yet act on. Onboarding = the first 10 minutes must produce ~5 distinct reward moments.

---

## 4. Currencies

Full faucet/sink tables in `02_ECONOMY.md`. Summary of *types*:

| Currency | Tier | Primary Source | Primary Sink | Cap philosophy |
|---|---|---|---|---|
| **Gold** | Soft (common) | Runs, idle income, quests | Hero levels, gear upgrades | Uncapped but *always scarce vs. costs* (income scales slower than costs). |
| **Gems** | Hard (premium) | Achievements, events, BP, daily login, **purchase** | Energy refills, shop skips, gacha pulls, cosmetics | **Deliberately drip-fed**; never let a free player pool huge reserves. |
| **Energy** | Play-gate | Regen over time, daily, ads, VIP | Entering dungeons | Cap 10 (+small account-level bumps later). |
| **Hero Shards** | Progression | Gacha, events, shops | Hero star-ups | Per-hero buckets. |
| **Hero XP (potions)** | Progression | Runs, quests | Hero leveling | Consumable item. |
| **Dust / Gear Scrap** | Crafting (later) | Salvaging gear | Reforge/upgrade gear | Anti-clutter sink for junk loot. |
| **Event Tokens** | Temporary | Live events | Event shop | **Expire** at event end (urgency). |

Design principle: **two evergreen currencies (Gold, Gems) + purpose-built temp currencies.** Don't proliferate hard currencies (confuses players, invites inflation).

---

## 5. Energy System

The **session pacer** and the natural stopping point that makes returns feel fresh.

- **Max Energy:** 10 (base). Small permanent increases via Account Level milestones (e.g. +1 at Lv 20, 40, 60 → soft cap ~15). VIP does **not** raise cap (it raises *regen*, see below) to keep it non-P2W-feeling.
- **Regen:** **1 energy / 8 minutes** → **80 min** for a full 0→10 recharge.
- **Cost per run:** 1 energy for a standard dungeon (higher-tier/elite dungeons may cost 2–3, decided in `02`).
- **Overflow:** energy stops regenerating at cap (classic "come back to spend it" hook). We surface *"Energy full in Xm"* and the *"you're wasting energy"* nudge via push notification (opt-in).

### Ways to get extra energy (never forced)
| Source | Amount | Cooldown/Limit |
|---|---|---|
| Time regen | +1 / 8 min | — |
| Daily Login | +Energy some days | 1/day |
| Rewarded Ad ("Rest at camp") | +3 energy | e.g. 2–3×/day |
| Daily first-clear bonuses | varies | daily |
| Events | varies | event-bound |
| VIP | faster regen (e.g. 1 / 6 min) + daily energy gift | subscription |
| Gems refill | +full or +5 for X gems (escalating cost per day) | soft-limited |

**Anti-frustration rules:**
- If the player is mid-session and out of energy, we *offer* (never auto-play) an ad or gem refill — one tap, dismissible.
- Idle/offline income means energy-gated players **still progress passively**, so "out of energy" ≠ "nothing to do" (they can still upgrade, do collection tasks, spin the wheel).

---

## 6. Hero System

Heroes are the **collection core** and the main long-term chase.

### Rarity Tiers
| Rarity | Color | Base power band | Max Stars | Drop weight (gacha) |
|---|---|---|---|---|
| Common | Grey | lowest | 3★ | most common |
| Rare | Green | | 4★ | common |
| Epic | Blue | | 5★ | uncommon |
| Legendary | Purple/Gold | | 6★ | rare |
| Mythic | Red/Rainbow | highest | 6★ (+ special) | very rare / event-only |

> Rarity sets the **starting star** and **stat ceiling**, not an absolute wall — a fully-invested Rare can out-perform a fresh Legendary in the right team, preserving early-hero value and avoiding "delete everything below Legendary."

### Each hero has
- **Class:** Warrior (tank/frontline), Ranger (ranged DPS), Mage (AoE/burst), Healer (sustain), Assassin (single-target burst/backline). *(5 classes — enough for team-comp decisions, few enough to art/balance.)*
- **Element:** one of 5 (Fire/Water/Nature/Light/Dark).
- **Passive ability:** always-on effect (e.g. "+15% ATK to Fire allies", "heal 2% on kill").
- **Ultimate ability:** the ult-meter payoff (e.g. AoE nuke, team shield, revive).
- **Upgrade Levels:** Gold + Hero XP → raises base stats along a curve (see `02`).
- **Star upgrades (Ascension):** consume duplicate **shards** of that hero (and/or generic shards). Each star: stat cap break + at higher stars, **unlock/upgrade the ability** (e.g. 3★ unlocks passive tier 2, 5★ upgrades ult). Big, celebratory power spikes.

### Acquiring heroes
- **Summon/Gacha** (Gem or ticket): weighted by rarity. Duplicate of an owned hero → converts to shards for that hero (so no "useless dupe" feel).
- **Event/Battle Pass** shards.
- **Shard shops** (spend event tokens / dust for specific-hero shards — lets F2P *target* a hero over time; this is critical for F2P goodwill).

**Pity system:** guaranteed Epic+ every N pulls, guaranteed Legendary by a hard pity (e.g. 60). Publish the rates (regulatory + trust).

---

## 7. Equipment System

Gear is the **secondary progression sink** and the reason to keep running dungeons after heroes are leveled.

### Slots (4)
1. **Weapon** — mostly ATK / crit.
2. **Armor** — mostly HP / DEF.
3. **Ring** — attack speed / ult charge / crit.
4. **Artifact** — utility & set-defining (element bonuses, lifesteal, etc.).

### Rarity (4)
Common → Rare → Epic → Legendary. Higher rarity = more base stats + more **sub-stats** (0–4 random sub-stats, like *Genshin*/*Summoners War* — cheap depth via RNG, huge replay value).

### Gear stats
- **Main stat** (fixed per slot type).
- **Sub-stats** (random rolls) — the theorycraft chase.
- **Gear Level** — Gold to upgrade, raises main stat, can unlock more sub-stats at breakpoints (+3, +6, +9, +12).
- **Sets** (later expansion): 2-pc / 4-pc bonuses (e.g. "4-pc Fire: +20% Fire dmg"). Ships as data.

### Gear economy
- Salvage unwanted gear → **Dust/Scrap** → used to upgrade/reforge good gear. This is the **anti-clutter sink** so inventory doesn't drown the player and Gold isn't the only gear currency.
- Auto-salvage filters (by rarity) = quality-of-life, partially a VIP/QoL perk.

---

## 8. Inventory

- **Grid/list view**, tabbed: Heroes · Weapons · Armor · Rings · Artifacts · Materials · Cosmetics.
- **Base slots:** generous but finite (e.g. 150 gear slots). **VIP / IAP** add slots (a fair convenience monetization — never affects power).
- **Filters & sort:** by rarity, level, equipped, "new". **Lock** favorites. **Bulk salvage** by filter.
- **"New" badges** and a **power-delta arrow** when comparing gear (auto-suggest "equip best" for casuals).

**Anti-frustration:** if inventory is full on a drop, we don't block the run — overflow goes to a temporary "mailbox" with a claim deadline, prompting cleanup.

---

## 9. Enemy System

Enemies are **data-defined** reskins/stat-blocks of the same combat components (cheap to produce).

- **Archetypes** mirror hero classes: Brute (tank), Shooter (ranged), Caster (AoE), Swarm (weak, many), Healer-mob (support). Reusing archetypes = one AI, many enemies.
- Each enemy: element, class-archetype, stat block scaled by **dungeon chapter & floor**.
- **Affixes** (later / higher difficulty): elite modifiers like *Shielded*, *Enraged (attack speed up at low HP)*, *Splitting*, *Frost (slows)* — data flags that add variety without new code.
- **Enemy AI = the same tick loop as heroes** (target nearest, attack on cooldown, cast ult at meter). One combat system, both sides.

---

## 10. Dungeon Generation

Dungeons are **procedurally assembled from a template**, not free-form generated (controllable + balanceable + cheap).

### Structure of one dungeon run
```
[Entrance] → Room → Room → [Mini-Boss] → Room → Room → [Final Boss] → [Reward]
```
- **Length:** 5–8 rooms, tuned so total time ≈ 2–3 min at x1 (faster at x2/x3).
- **Rooms** are picked from a weighted **room pool** for that chapter: normal fight, elite fight, treasure room (loot, no fight), event room (mini choice — later), rest room (heal).
- **Enemy composition** per room: drawn from the chapter's enemy pool, count/level scaled by floor and player power.
- **Seeded RNG:** each run uses a seed → reproducible (helps testing, anti-cheat validation, and "replay" features later).

### Chapters / Biomes (the campaign spine)
- Chapters are themed biomes (Forest → Crypt → Volcano → Frost → …). Each new biome = new enemy skins + new element emphasis + new boss. **Pure content = pure data + a tileset.**
- Clearing a chapter's final boss unlocks the next chapter and raises **idle income** rate.
- **Difficulty tiers** per dungeon (Normal / Hard / Nightmare) reuse the same layout with higher stats + better loot tables → massive replay value from little content.

**Why templated, not fully random:** guarantees the 2–3 min length, guarantees a fair difficulty curve, and lets me hand-tune reward pacing. "Random" is felt (room order, enemies, loot) without the balancing nightmare of true procedural generation.

---

## 11. Boss Fights

- **Mini-boss** (~mid-run): a beefed elite with one telegraphed special. Drops a guaranteed uncommon+.
- **Final boss** (end of run): larger sprite, a **phase change** at 50% HP (e.g. summons adds, enrages, or swaps a mechanic — all data-driven flags), unique ult. Drops from the **boss loot table** (best odds for chapter-specific gear/hero shards).
- **Chapter bosses** (end of a chapter): the "gate" fights — a real power check that tells the player "time to upgrade." Beating one is a celebrated milestone (fanfare, guaranteed rare reward, achievement).
- Bosses are **not** twitch fights; they're **stat/among-comp checks** — the player answers with better heroes/gear/elements, which routes them back into the progression loop.

---

## 12. Loot Tables

Defined as **weighted tables** referenced by rooms/bosses (data — see `06_DATABASE.md`). Every run guarantees *something*.

### Reward channels per run
| Source | Typical drops |
|---|---|
| Normal room clears | Gold, small Hero XP, common gear, rare-chance shards. |
| Treasure rooms | Gold burst, chest → gear roll. |
| Mini-boss | Guaranteed Uncommon+ gear, chance at shards. |
| Final boss | Boss table: chapter gear (better sub-stat odds), hero shards, Gem trickle (rare). |
| First-clear-of-day bonus | Bonus Gold/Gems/energy (drives daily return). |
| Rewarded Ad "double" | Doubles the run's Gold + gives a bonus chest. |

### Loot table anatomy (per entry)
`{ item_pool, weight, min_qty, max_qty, rarity_weights, drop_condition }`

### Reward-quality rules
- **Pity on rarity:** a running "bad luck" counter nudges rarity up after dry streaks (invisible, keeps players from tilting).
- **No dead loot:** even junk gear salvages into Dust (§7). Gold always useful.
- **Boss > mini-boss > treasure > normal** in expected value — reinforces "push deeper."

---

## 13. Daily Quests

- **3–4 quests/day** (VIP adds +1). Reset at local midnight (grace timer to avoid TZ abuse).
- Examples (rotate from a pool): *Clear 3 dungeons*, *Win 10 fights*, *Spend 5 energy*, *Upgrade a hero*, *Salvage 5 gear*, *Do 1 summon*.
- **Reward:** Gold + Hero XP + **Daily Activity Points**. Filling the daily activity bar → milestone chests (extra Gems/energy). This "quests feed a bar feeds chests" nesting is the *AFK Arena* pattern — very sticky.
- Design: every quest is completable through **normal play** (never "spend money to complete").

## 14. Weekly Quests

- Larger goals resetting Monday: *Clear 30 dungeons*, *Beat a chapter boss*, *Reach hero level X*, *Open 20 chests*, *Earn 50k gold*.
- Feed a **Weekly Activity bar** → bigger chests (Gems, guaranteed Epic gear, event tokens).
- Overlap intentionally with Battle Pass objectives so one activity satisfies multiple tracks (respect player time).

## 15. Achievements

- **One-time milestone list**, grouped: Progression (reach chapter X), Collection (own N heroes / all of a rarity), Mastery (level a hero to max, +12 a gear), Meta (login N days, N summons).
- **Reward:** primarily **Gems** (achievements are a *major* F2P Gem faucet) + titles/frames/cosmetics for prestige.
- **Tiered achievements** (Bronze/Silver/Gold) give a long tail (e.g. "Clear 10/100/1000 dungeons").
- Purpose: onboarding scaffold early, long-tail Gem income + bragging rights later.

## 16. Battle Pass (summary)
30-day seasonal, **Free + Premium** tracks, XP earned by playing (quests/runs). Full design & pricing in `04_MONETIZATION.md`. Rewards: Gold, Gems, hero shards, skins, titles, icons, emotes. Free track alone is generous enough to feel worth engaging; Premium (~$5) is the primary revenue driver.

## 17. VIP (summary)
Monthly subscription of **convenience & cosmetics only** (daily Gems, no forced ads, extra inventory, auto-claim, exclusive cosmetics, profile frame, +1 daily quest, faster energy regen, small Gold bonus). **Zero combat advantage.** Full design in `04_MONETIZATION.md`.

## 18. Rewarded Ads (summary)
Always **optional & player-initiated**. Rewards: double run rewards, +energy, random chest, extra Gold, instant timer skip, daily bonus. Never interrupt gameplay; never auto-play. Frequency-capped. Full design in `04_MONETIZATION.md`.

## 19. Push Notifications (summary)
Opt-in, respectful cadence. Triggers: energy full, daily reset/quests, event start/ending-soon, BP expiring, idle rewards capped, "we miss you" win-back. Full policy in `03_RETENTION.md`.

---

## 20. Live Events

Time-boxed content that spikes engagement and gives F2P a burst of targeted rewards. All **data-driven** so a new event = a config + reused systems.

Event archetypes (rotate):
- **Element Rush:** a themed mini-dungeon where one element is boosted; drops that element's hero shards. Uses **Event Tokens** → **Event Shop**.
- **Boss Rush / Endless:** survive as many boss waves as possible; leaderboard-lite (offline: personal best) → milestone rewards.
- **Login Event:** short bonus login calendar layered on top of the permanent one.
- **Lucky Wheel / Gacha event:** boosted rates or a free daily spin (see `03` §Lucky Wheel).
- **Collection event:** collect X themed items during the event for a guaranteed hero.

Rules: event currency **expires** at event end (urgency); event shop lets players *choose* rewards (agency); events are **never** required to stay competitive (respect lapsed players).

## 21. Season System

- A **Season** = ~30 days = the Battle Pass cycle + a themed live event + (later) a rotating "season modifier" and cosmetic set.
- Season end: soft reset of seasonal ladders (if online later), Battle Pass rolls over, new BP + cosmetics drop.
- Seasons are the **content heartbeat** that keeps veterans subscribed and gives me (dev) a predictable release rhythm. Each season introduces **1–3 new heroes + 1 biome/event** — all data.
- **No punishing resets:** account power, heroes, and gear are **permanent** across seasons. Only *seasonal cosmetics/BP/leaderboards* reset. This avoids the churn that hard-reset seasonal games suffer.

## 22. Collections (retention glue)

- **Hero Collection** and **Equipment Collection** screens: every hero/gear ever obtained is catalogued.
- **Completion bonuses:** owning sets of heroes (by element/class/rarity) grants small **account-wide passive stats** (e.g. "own all Fire heroes: +3% Fire ATK account-wide").
- This turns "I already have this hero" into *progress* (dupes → shards *and* collection %), and gives whales/completionists an endless chase without power-creep-gating F2P.

---

## 23. Future Expansion (see also `09_ROADMAP.md §Post-Launch`)

Ordered by ROI-for-solo-dev:
1. **More content (data):** heroes, biomes, events, gear sets, affixes. Cheapest, highest retention ROI.
2. **Gear sets & reforging depth.**
3. **Hero factions / synergy teams** (comp-building meta).
4. **Endless "Tower"** mode (infinite scaling, weekly reset) — huge retention, tiny code.
5. **Guilds** (online layer #1): social retention, guild shop, guild bosses.
6. **Async PvP / Arena** (online layer #2): defense-team vs others' teams, leaderboard.
7. **Co-op raids** (online layer #3, biggest lift).
8. **Skins/cosmetics expansion**, animated frames, hero voice lines.

Every item above reuses the existing combat/loot/economy systems. **The engine is built once; content is forever.**
