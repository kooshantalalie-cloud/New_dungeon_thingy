# 03 — Retention Document

> Goal: give the player a reason to return **every day**, then **every week**, then **every season** — for **12+ months** — without dark patterns or forced ads. Retention is engineered as **overlapping loops of different periods** so there's always a fresh reason to open the app.

---

## 1. Retention Design Philosophy

- **Every open is rewarded** (idle claim + login + quest progress). Never punish absence with lost *permanent* progress — only lost *bonus* opportunities.
- **Nested loops:** minute (run) → session → daily → weekly → seasonal → yearly ladder. Each period has its own hook and its own reward cadence.
- **Anticipation, not FOMO-shaming:** notifications and timers *inform* ("energy's full", "event ends in 6h"), they don't guilt.
- **Respect lapsed players:** returning after a break should feel *welcoming* (win-back gifts, catch-up mechanics), not *hopeless* (no permanent seasonal power resets).

---

## 2. Daily Loops

### 2.1 Daily Login Calendar
- A **monthly calendar** (Day 1–28/30). Each day claimed = escalating reward; milestone days (7, 14, 21, 28) = big rewards (Gems, hero shards, a guaranteed hero at Day 28).
- **Miss a day?** You lose that day's reward but the streak *position* is forgiving (design choice: cumulative-day model — claim the Nth login, not Nth consecutive — to avoid punishing casuals; a *separate* consecutive-streak bonus rewards diehards).
- VIP: **Auto-Claim** login (convenience).

### 2.2 Daily Quests → Daily Activity Bar
(See `01_GAME_DESIGN.md §13`.) 3–4 rotating quests → each fills a **Daily Activity bar** → bar milestones (25/50/75/100%) drop chests. Nesting quests into a bar makes players do "one more" to hit the next milestone. Reset local midnight.

### 2.3 Daily First-Clear Bonuses
First 1–3 dungeon clears of the day give bonus rewards → rewards **showing up daily**, not marathon grinding. Perfect for the casual, battery-conscious audience.

### 2.4 Free Daily Rewarded-Ad Offers
Optional daily: "watch for a free chest", "double idle", "+3 energy ×3". Player-initiated (see `04`). These make *habitual* opening rewarding for ad-tolerant players without pressuring ad-averse ones.

### 2.5 Lucky Wheel (Daily Spin)
- **One free spin/day** (extra spins via ad or Gems, capped). Wheel = Gold, energy, shards, gear, small Gem chance, jackpot.
- Cheap dopamine + a daily reason to tap in. Sits behind Account Lv 10.

---

## 3. Weekly Loops

- **Weekly Quests → Weekly Activity bar** (see `01 §14`): bigger goals, bigger chests, resets Monday. Overlaps with BP objectives (one action, multiple tracks).
- **Weekly shop rotation:** the shop refreshes featured/discounted offers weekly (see `04`), plus a **weekly free item** (claimable once) to pull players in.
- **Weekend event windows** (later): boosted-drop weekends ("Golden Weekend": +50% Gold) — concentrate engagement when players have time.

---

## 4. Seasonal / Monthly Loops

- **Battle Pass (30-day):** the spine of monthly retention. Steady XP from daily play → visible reward ladder → strong "don't waste the season" pull (Free track keeps F2P engaged; Premium drives revenue). See `04`.
- **Live Events (~1–2/month):** themed dungeons, boss rush, collection events, login events. Event tokens **expire** → urgency. Event shop → agency. See `01 §20`.
- **New content each season:** 1–3 new heroes + a biome/event + cosmetics → veterans always have something new to chase.

---

## 5. Long-Term (12+ month) Progression Ladder

This is what keeps someone playing for a *year*. Layered so no single track is ever "finished":

| Horizon | Chase |
|---|---|
| Week 1 | Clear first chapters, build first team, first Legendary. |
| Month 1 | Full 5-hero team, Battle Pass #1, first ascensions, mid chapters. |
| Months 2–3 | Star up heroes (shard grind), Nightmare difficulty, gear sub-stat optimization. |
| Months 4–6 | Collection completion bonuses, multiple viable teams per element, endless Tower climbing. |
| Months 7–12 | Perfect-roll gear (reforge sink), Mythic heroes, seasonal cosmetic collection, high Tower floors, event exclusives. |
| 12+ | New seasons of content, guilds/PvP (online layer), prestige/ascension meta-systems. |

**Catch-up mechanics** (so new/returning players aren't hopelessly behind): scaling first-clear rewards, "power-based" shard shops, event content that gives targeted heroes. Progress is *permanent*; seasons never wipe power.

---

## 6. Collections as Retention

(See `01 §22`.) Hero & Equipment collections with **account-wide completion bonuses** turn "I already own this" into progress and give completionists an endless, non-P2W chase. A "you're 3 heroes from the Fire completion bonus" nudge is powerful, positive motivation.

---

## 7. Push Notifications Policy

**Opt-in** (respect Android 13+ runtime permission). Local notifications (offline-first, no server needed) via a scheduling plugin. **Respectful cadence: aim for ≤2 meaningful pings/day.**

| Trigger | Message tone | Timing |
|---|---|---|
| Energy full | Informative | when cap reached (if away) |
| Idle rewards capped (8h) | "Your heroes found loot!" | at cap |
| Daily reset / new quests | Gentle | ~player's usual play time |
| Daily login available | Gentle | morning-ish |
| Event started | Exciting | event start |
| Event ending soon | Urgency (not guilt) | ~6h before end |
| Battle Pass ending | Reminder | ~2 days before season end |
| Win-back (lapsed 3/7/14 days) | Warm + a gift waiting | staggered |

**Rules:** frequency-capped, batched (never spam), each links to the relevant screen, all controllable in Settings (per-category toggles). VIP/settings can mute. **Notifications inform and invite — they never nag or shame.**

**Timing intelligence (later):** learn each player's typical session time and schedule the daily nudge near it.

---

## 8. Onboarding & Early Retention (D1–D7 is where games live or die)

- **First session (10 min):** scripted to deliver ~5 reward moments — first run, first loot, first hero level, first summon (free 10-pull!), first chapter feel of progress. A **free guaranteed Epic/Legendary** in the first summon anchors attachment.
- **Feature drip** (see `01 §3` gating): never overwhelm; unlock one system at a time, each with a "new!" celebration.
- **7-day new-player event:** a special login/quest track for the first week with escalating rewards culminating in a guaranteed strong hero — the single most effective D7 lever in this genre.
- **Always a visible next goal:** the UI always shows "next upgrade", "next chapter", "next login reward" so the player never opens the app and thinks "now what?".

---

## 9. Anti-Frustration / Churn-Prevention Checklist

- ❌ Never force an ad. ❌ Never a hard paywall on content. ❌ Never punish absence with lost permanent power.
- ✅ Idle income so "out of energy" ≠ "nothing to do".
- ✅ Pity systems so gacha/loot dry streaks self-correct.
- ✅ Difficulty walls always answerable by *progression the player controls*, never by *spending*.
- ✅ Generous F2P path (targeted shards, free BP track, free daily spin/energy).
- ✅ Returning-player warmth (win-back gifts, catch-up).
- ✅ Clear, non-manipulative timers and notifications.

---

## 10. Metrics to Watch (once analytics exist, post-launch)

D1/D7/D30 retention · session length & count/day · energy utilization % · daily-quest completion rate · Battle Pass engagement (free & premium) · ad-view rate (opt-in health) · churn point (which chapter/day players quit) · Gem hoarding (economy health). Each metric maps to a lever above; retention is **iterated with data**, this doc is the v1 hypothesis.
