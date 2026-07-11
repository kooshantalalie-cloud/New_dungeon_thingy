# 02 — Economy Document

> Goal: a self-balancing economy where **income scales slower than costs**, upgrade costs grow **exponentially**, inflation is contained, and free players *always* have a reachable next goal without ever feeling rich. All numbers here are **starting values for tuning**, not gospel — every one lives in a config file (`06_DATABASE.md`) so I can retune without code changes.

---

## 1. Economic Philosophy

1. **Every faucet has a matching sink.** No currency accumulates unbounded except by design.
2. **Costs outrun income.** Per-level upgrade cost grows ~1.15–1.25× per level; income per run grows only linearly (or sub-linearly) with progress. The *gap* is the engagement — there's always something you're saving toward.
3. **Gems are precious.** Free Gem income is metered so a dedicated F2P player earns roughly **one "big pull" (~one summon multi) every 1–2 weeks** — enough to feel progress, little enough that buying is tempting for the impatient.
4. **Time is the real currency.** Energy gates *rate of play*; idle income gives *baseline progress*; monetization sells *acceleration and looks*, never *power ceilings*.
5. **No dead ends, no runaway winners.** Anti-inflation sinks + soft caps keep late-game and early-game economies coherent.

---

## 2. The Two Core Currencies

### Gold (soft)
**Faucets:** run clears, idle/offline income, quests, achievements(small), selling, events.
**Sinks:** hero leveling (primary), gear upgrading (primary), gear reforge, ascension mats crafting.

Gold is designed to be **perpetually slightly scarce**: at any moment the player can afford *part* of what they want, not all of it. Target: after a normal play session, the player spends ~90% of earned Gold immediately (low hoarding).

### Gems (hard / premium)
**Faucets (F2P):** achievements (biggest), daily login, activity milestones, weekly bars, events, Battle Pass, first-clears. **Purchase** for payers.
**Sinks:** summons/gacha, energy refills, inventory slots (or IAP), shop skips, cosmetics, event shop premium items.

**Metering rule:** design monthly F2P Gem income to a target budget (see §7). Never ship a repeatable, uncapped Gem faucet.

---

## 3. Upgrade Cost Curves (exponential)

### Hero level cost (Gold)
```
cost(level) = base_cost × growth^(level-1)
base_cost = 100
growth    = 1.18
```
| Level | Cost (Gold) | Cumulative |
|---|---|---|
| 1→2 | 100 | 100 |
| 10 | ~469 | ~2,600 |
| 20 | ~2,456 | ~15,700 |
| 30 | ~12,860 | ~85,000 |
| 40 | ~67,300 | ~450,000 |
| 50 | ~352,000 | ~2.3M |

Stat gain per level is **linear**, so **cost-per-stat rises exponentially** → classic idle "the next level is always a bit out of reach."

### Gear upgrade cost (Gold)
```
cost(gearLevel) = base × 1.22^(gearLevel-1)   # base scales by gear rarity
```
Rarity multiplier on base: Common ×1, Rare ×2, Epic ×4, Legendary ×8 → higher-rarity gear is a *deeper* (more expensive, more powerful) investment, so upgrading is a real decision.

### Hero Ascension (stars) — shard cost
| Star | Shards required (cumulative concept) |
|---|---|
| →2★ | 10 |
| →3★ | 30 (unlocks passive T2) |
| →4★ | 80 |
| →5★ | 180 (upgrades Ultimate) |
| →6★ | 400 |
Shards come from dupes/gacha/event shops — this is the **long-tail chase** that keeps a hero relevant for months.

---

## 4. Income Curves (slower than costs)

### Per-run Gold (main faucet)
```
goldPerRun(chapter, difficulty) = base_run_gold × chapter × diff_mult × (1 + smallVariance)
base_run_gold ≈ 150
diff_mult: Normal 1.0, Hard 1.6, Nightmare 2.5
```
Income grows **linearly** with chapter; hero/gear costs grow **exponentially** with level. Result: to clear deeper chapters you *must* upgrade, but upgrading always lags one step behind desire. Healthy tension.

### Idle / Offline income (the "idle RPG" pillar)
```
idlePerHour = idle_base × highestChapterCleared × idleUpgradeMultipliers
Cap = 8 hours accumulation (VIP/upgrades can raise the cap)
```
- Idle income is intentionally **~40–60% of active play income per unit time** — enough to reward returning, not so much that active play feels pointless.
- Claiming idle rewards is a **guaranteed positive moment** every time the app opens (retention).
- **Rewarded Ad:** "Double idle rewards" or "+2h idle" — a natural, non-intrusive ad slot.

### First-clear & daily bonuses
- **First clear of a dungeon (ever):** bonus Gold + guaranteed gear + sometimes Gems (progression carrot).
- **First 3 clears of the day:** bonus multiplier → rewards *daily* play, not *grinding* (respects casual audience & battery).

---

## 5. Energy Economy

| Parameter | Value |
|---|---|
| Max | 10 (base), soft-cap ~15 via account milestones |
| Regen | 1 / 8 min (VIP: 1 / 6 min) |
| Full recharge | 80 min (VIP: 60 min) |
| Cost/run | 1 (elite/event: 2–3) |
| Daily free energy | Login gifts + first-clear bonuses + 2–3 ad refills |

**Daily play budget (F2P):**
`10 (start) + ~1.5 recharges over a day of dip-ins + ad energy + login ≈ 25–40 energy/day` → **~25–40 runs/day** available, but the *casual target* spends 5–15. Energy is a soft pace, not a hard wall, because idle income covers non-playing time.

**Gem→Energy refill cost (escalating, anti-abuse):**
| Refill # today | Gem cost |
|---|---|
| 1st | 30 |
| 2nd | 50 |
| 3rd | 80 |
| 4th+ | 130 (soft-capped, diminishing appeal) |
Escalation prevents whales from trivializing pacing *and* protects the F2P economy from Gem→power shortcuts.

---

## 6. Gacha / Summon Economy

| Rarity | Base pull rate | Pity |
|---|---|---|
| Common | 50% | — |
| Rare | 30% | — |
| Epic | 15% | guaranteed by pull 10 (multi) |
| Legendary | 4.5% | hard pity at 60 |
| Mythic | 0.5% | event-boosted only |

- **Cost:** single ~ 30 Gems (or 1 ticket); 10-pull ~ 270 Gems (discount + guaranteed Epic+).
- **Dupes → shards** (never wasted).
- **Targeted acquisition for F2P:** event/shard shops let players buy specific-hero shards with earned tokens/dust, so no one is fully at RNG's mercy. This is a **trust & retention** investment, not lost revenue — whales still pay for *speed*.
- Rates **published** in-game (App Store policy + player trust).

---

## 7. F2P Gem Budget (the core balancing target)

Target monthly F2P Gem income (rough, tuned to feel generous-but-metered):

| Source | ~Gems / month |
|---|---|
| Daily login | ~300 |
| Daily activity milestones | ~600 |
| Weekly bars (×4) | ~800 |
| Achievements (front-loaded, tapers) | ~500 early → less later |
| Battle Pass free track | ~300 |
| Events (~1–2/mo) | ~600 |
| Ad-based small gem offers | ~300 |
| **Total (early player)** | **~2,500–3,400/mo** |

At ~270 Gems/multi → **~9–12 multis/month** for an engaged F2P early on, tapering as achievements dry up (which is when Battle Pass + events + purchases naturally fill the gap → monetization pressure without frustration). Payers simply *accelerate* this.

**Guardrail:** if analytics later show F2P hoarding >2 weeks of Gems unused, tighten faucets or add a compelling sink — never let large idle Gem piles form (kills purchase intent *and* trivializes progression).

---

## 8. Anti-Inflation & Sinks

| Risk | Mitigation |
|---|---|
| Gold inflation late-game | Exponential upgrade costs absorb it; add end-game Gold sinks (reforge rerolls, high-tier gear enhance, ascension mats). |
| Gem hoarding | Metered faucets (§7) + attractive rotating sinks (cosmetics, event shop, limited bundles). |
| Gear clutter | Salvage → Dust sink; auto-salvage; mailbox overflow with deadline. |
| "Solved economy" (nothing to buy) | Seasonal content adds new tiers/sinks every 30 days. |
| Dupe hero waste | Convert to shards (a sink that feeds ascension). |
| Runaway early snowball | Feature-gating + energy pace + boss "walls" that require investment. |

**Reforge/Reroll (late-game Gold+Dust sink):** re-roll a gear's random sub-stats. Bottomless sink for perfectionists → soaks late-game Gold, extends endgame indefinitely at zero content cost.

---

## 9. Economy Simulation Plan (before launch)

I will build a small **spreadsheet/GDScript sim** (not shipped) that models a "reference player" (X runs/day) over 90 days and plots: Gold balance, Gem balance, account power, energy utilization, and "goal reachability" (days to next hero/gear milestone). Tuning targets:
- Gold balance stays low (spent fast), never a huge idle pile.
- Gems reach a "big pull" every 1–2 weeks for F2P.
- Power growth is smooth (no walls that stall >3 days for a reasonable player; no trivial faceroll).
- Payer vs F2P power gap stays within a *cosmetic/convenience* margin, not a *content-gating* margin.

This sim is re-run whenever a curve changes. **Balance is a config + a sim, never a guess.**

---

## 10. Summary of Balancing Rules (the cheat-sheet)

1. Upgrade cost growth (1.18–1.22×) **>** income growth (linear).
2. Idle income = 40–60% of active, capped at 8h.
3. Energy = pace, not wall; idle covers the gaps.
4. F2P Gems metered to ~one multi / 1–2 weeks; **never uncapped**.
5. Every currency has a sink; salvage everything.
6. No sink or faucet lives in code — all in config for hot-tuning.
7. Payers buy time & looks; the power *ceiling* is identical for F2P and payers.
