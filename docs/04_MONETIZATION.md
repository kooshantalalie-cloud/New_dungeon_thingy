# 04 — Monetization Document

> Core principle, above all else: **NEVER Pay-to-Win.** Money buys **time, convenience, and cosmetics** — never a power ceiling a free player can't reach. This isn't only ethics; it's commercial strategy: a fair reputation drives retention, word-of-mouth, and long-term LTV in the casual-RPG market.

---

## 1. The Monetization Stack (layered by breadth × depth)

```
        Revenue
          ▲
Whales    │  ██  IAP bundles / gem packs / limited offers      (few payers, high $)
Dolphins  │  ████  VIP subscription  +  Battle Pass Premium     (moderate payers, recurring)
Minnows   │  ██████  Small offers, starter pack, ad-removal      (many small payers)
F2P       │  ████████████  Rewarded Ads                          (everyone, tiny $ each)
          └──────────────────────────────────────────────►  Breadth
```
A healthy F2P mixes **broad low-value (ads)** with **recurring mid-value (subscriptions/BP)** and **deep high-value (bundles)**. We don't rely on whales; the **Battle Pass ($5) is the volume revenue driver**, subscriptions provide predictable MRR, ads monetize the 95% who never pay.

**Benchmarks we target:** 2–5% payer conversion, ARPDAU $0.05–0.15, and a large ad-supported base.

---

## 2. Rewarded Ads (the F2P revenue layer)

**Rules (non-negotiable):**
- **Always player-initiated.** A button the player *chooses* to tap. Never auto-play, never mid-run interruption, never unskippable interstitials on core flow.
- **Value is fair** but *convenience*, not *power gate*.
- **Frequency-capped** per type per day so it's a treat, not a grind.

| Offer | Reward | Cap/day |
|---|---|---|
| Double dungeon rewards | 2× that run's Gold + bonus chest | after any run (a few/day) |
| Rest at camp | +3 energy | 2–3 |
| Free chest | random gear/gold roll | 1–2 |
| Extra Gold | flat Gold bump | 2–3 |
| Instant timer | skip an energy/wheel/refresh timer | few |
| Double idle | 2× idle claim or +2h cap | 1–2 |
| Daily bonus | free daily reward | 1 |
| Wheel extra spin | +1 Lucky Wheel spin | 1–2 |

**Ad-removal IAP:** a cheap one-time purchase (or VIP) removes any *non-rewarded* placements (we ship essentially none anyway) and can auto-grant the "double idle"/passive perks — sells *peace of mind* to ad-averse players.

**Tech:** Google AdMob rewarded ads (mediation optional later). Offline-first caveat: cache/preload ads when online; gracefully hide ad buttons when offline (no error, just absent).

---

## 3. VIP Subscription (recurring convenience)

**~$4.99–7.99/month** (auto-renewing). **100% convenience & cosmetics. ZERO combat advantage.**

| Benefit | Detail |
|---|---|
| Daily Gems | e.g. +50 Gems/day claimed in-app (front-loads value → strong retention on the sub) |
| No forced ads | (we have none, but VIP also auto-grants passive ad-perks like auto-double-idle) |
| Extra inventory slots | +N gear/hero slots (convenience) |
| Auto-Claim | auto-collect idle income, login, quest chests (huge QoL) |
| Exclusive cosmetics | VIP-only skins/frames (cosmetic prestige) |
| Special profile frame | visible status |
| +1 Daily Quest | more rewards *and* more BP/activity progress (from normal play — not power) |
| Faster energy regen | 1/6 min vs 1/8 (more *play time*, not more *power per run*) |
| Small Gold bonus | e.g. +10% Gold from runs (accelerates the *grind*, doesn't raise the ceiling — F2P reaches the same power, slightly slower) |

> **P2W audit of VIP:** none of these grant stats/heroes/gear a F2P can't earn. "Faster energy / +10% Gold" accelerate *time-to-progress*, which is the fair thing to sell. The daily Gems are the same faucet F2P has, just larger — and Gems buy convenience/cosmetics/pulls that are *also* F2P-reachable. Verdict: **convenience monetization, compliant with the pillar.**

**Why subscription:** predictable MRR, high retention (daily-claim habit), and the "Auto-Claim + faster energy" combo genuinely improves QoL for engaged players → high perceived value.

---

## 4. Battle Pass (the volume revenue driver)

**30-day season. Free track + Premium track (~$4.99). Optional Premium+ (~$9.99)** that also grants instant tier skips + a bonus cosmetic.

- **XP** earned by playing (daily/weekly quests, runs, events) — **not** buyable directly (buying *tiers* is a separate optional convenience). This means BP rewards *engagement*, aligning revenue with retention.
- **~50 tiers** over 30 days, pacing tuned so an engaged F2P finishes the **Free** track and a Premium buyer comfortably finishes Premium.

| Track | Contents |
|---|---|
| **Free** | Gold, some Gems, Hero XP, gear, occasional hero shards, one skin-lite/icon — genuinely worth engaging. |
| **Premium (+$4.99)** | Everything Free + much more Gems, guaranteed **hero shards** (targeted seasonal hero), **exclusive skin**, **titles**, **profile icons**, **emotes**, energy, event tokens. |

- **Value framing:** Premium returns *far more* Gems/goodies than its price in raw value → an easy "yes" for any engaged player. This is *the* conversion workhorse.
- **Seasonal hero:** each BP features shards for a new season hero — obtainable free-track *slowly*, premium *fully*. Never mandatory to stay competitive (respect lapsed players).
- **No power exclusivity:** the seasonal hero also enters the general pool later (event shops/gacha) so missing a season isn't permanent exclusion from power — only from *that season's cosmetics*.

---

## 5. Shop

A single Shop screen, tabbed. See wireframe in `05`.

### 5.1 Currency packs
| Gem packs | ~Price | Bonus |
|---|---|---|
| Handful | $0.99 | — |
| Pouch | $4.99 | +5% |
| Chest | $9.99 | +10% |
| Vault | $19.99 | +15% |
| Hoard | $49.99 | +25% |
| Dragon's Hoard | $99.99 | +30% |
First-purchase **double bonus** on each tier (industry standard conversion lever).

**Gold packs:** purchasable with **Gems** (not real money, mostly) — keeps real-money focus on Gems/subs and gives Gems a sink. Some direct small-$ gold offers for convenience.

### 5.2 Energy
Refill with Gems (escalating cost, see `02 §5`) or rewarded ad. **No unlimited energy IAP** (would break pacing). Optional small "energy pack" bundle offers, capped.

### 5.3 Starter Pack / Beginner Bundle (best conversion, first-time buyers)
- **Starter Pack ($0.99–2.99, one-time):** huge relative value — a decent hero, a pile of Gems, energy, a cosmetic. Shown after the player is invested (~Day 2–3), time-limited badge. The classic minnow-converter.
- **Beginner Bundle series:** a **7-day escalating bundle** — pay once, claim a chunk of rewards each day for a week (locks in a week of retention *and* a purchase). 

### 5.4 Special / Daily / Weekly offers
- **Daily rotating offers:** 3–6 slots refreshing daily; some **free (via ad)**, some Gem, some cheap $. Includes a daily free item to pull players in.
- **Weekly offers:** larger discounted bundles rotating weekly.
- **Limited/flash offers:** event-tied, "value-stacked" bundles (Gems + shards + cosmetic) with a countdown. Agency + urgency, never mandatory.

### 5.5 Skins & Cosmetics (pure-margin, P2W-free)
- **Hero skins:** alternate art/VFX for heroes (no stat change). The evergreen whale/cosmetic-lover sink.
- **Profile frames, avatars, titles, emotes, banners.**
- **Cosmetic bundles** and seasonal cosmetic collections.
- Cosmetics are the *ideal* monetization: infinite content ceiling, zero balance impact, high desirability.

---

## 6. Pricing & Regional Strategy

- Anchor USD prices above; use Google Play **local pricing** per region.
- **Whale ceiling** items (top gem packs, big bundles) exist for the few high-spenders, but **nothing they buy is unreachable by F2P** — they buy *speed and looks*.
- **A/B test** offer placement/pricing post-launch (Firebase Remote Config) — all offers are **data/remote-config driven** so I can tune without app updates.

---

## 7. Ethical Guardrails (the "would I feel fine explaining this to a player?" test)

1. **No P2W** — audited per feature (see VIP audit above). Every monetizable item is checked: does it raise the *power ceiling* F2P can reach? If yes → reject.
2. **No forced ads**, ever. Ads are opt-in rewards.
3. **No predatory FOMO** — urgency is informative, timers are honest, no fake scarcity/countdowns.
4. **Published gacha rates.**
5. **No manipulation of minors / no loot-box-on-real-money that violates policy** — gacha uses **earned or purchased premium currency with disclosed odds**, compliant with Google Play & major-region regulations; consider region toggles where required.
6. **Spend visibility & controls** — a "spending this season" reflection is fine; predatory nagging is not.
7. **Generous F2P** is a *feature*, not a leak — it's what makes the paid layers desirable and the community healthy.

---

## 8. Revenue Model Summary

| Layer | Product | ~Price | Cadence | Who | Role |
|---|---|---|---|---|---|
| Ads | Rewarded ads | free (ad) | daily | ~all F2P | broad base revenue |
| Sub | VIP | $5–8 | monthly | dolphins | recurring MRR + QoL |
| Pass | Battle Pass Premium | $5 (+$10 Premium+) | seasonal | dolphins | **volume driver** |
| IAP | Starter/Beginner bundles | $1–3 | one-time | minnows | first-purchase conversion |
| IAP | Gem packs | $1–100 | ad-hoc | all payers | flexible spend |
| IAP | Cosmetics/skins | $2–20 | ad-hoc | cosmetic lovers/whales | pure-margin, infinite |
| IAP | Special/daily/weekly offers | varies | rotating | opportunistic | impulse conversion |

**Design intent:** a fully enjoyable, competitive $0 experience; a *pleasant, fair* spend for those who want to go faster or look cooler. That combination maximizes both retention **and** LTV.
