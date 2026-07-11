# 05 — UI Wireframes (Text)

> Portrait-orientation Android, one-thumb reachable. **Simple UI** pillar: flat, readable, minimal chrome. Bottom nav = 5 tabs. Persistent top resource bar. All screens are Godot `Control` scenes. Wireframes are ASCII sketches — proportions illustrative, not pixel-exact.

---

## 0. Global Layout Frame

```
┌───────────────────────────────────────────┐
│ [👤Lv12]  Gold: 12,340   Gems: 480   ⚙ ✉  │  ← Top Resource Bar (persistent)
│           ⚡ 7/10  (next in 3:12)           │
├───────────────────────────────────────────┤
│                                           │
│                                           │
│              SCREEN CONTENT                │
│                                           │
│                                           │
├───────────────────────────────────────────┤
│  🏰      🦸      ⚔️Battle    🎒      🛒    │  ← Bottom Nav (5 tabs)
│ Home   Heroes    (center)   Bag    Shop   │
└───────────────────────────────────────────┘
```
- **Top bar** always shows Gold, Gems, Energy (with regen timer), settings, mail. Tap a currency's **+** to jump to its shop.
- **Bottom nav**: Home, Heroes, **Battle (center, emphasized)**, Bag (Inventory), Shop.
- **Overlays** (login calendar, offers, level-up) appear as modal popups over Home on launch, dismissible.

---

## 1. Home / Town (default landing)

```
┌───────────────────────────────────────────┐
│  Resource Bar                             │
├───────────────────────────────────────────┤
│  ┌─────────────────────────────────────┐  │
│  │   IDLE REWARDS READY                 │  │
│  │   +2,400 Gold  +3 gear  (4h 12m)     │  │
│  │   [ CLAIM ]     [ 📺 Double (ad) ]    │  │
│  └─────────────────────────────────────┘  │
│                                           │
│   ┌────────┐ ┌────────┐ ┌────────┐        │
│   │ Daily  │ │ Battle │ │ Events │ ...    │  ← feature shortcuts
│   │ Login  │ │  Pass  │ │  🔴    │        │     (badges show pending)
│   └────────┘ └────────┘ └────────┘        │
│   ┌────────┐ ┌────────┐ ┌────────┐        │
│   │ Quests │ │ Wheel  │ │  VIP   │        │
│   │  2/4   │ │ (spin) │ │        │        │
│   └────────┘ └────────┘ └────────┘        │
│                                           │
│   NEXT GOAL: "Clear Crypt-3"  [ GO → ]     │  ← always-visible next objective
├───────────────────────────────────────────┤
│  Nav                                      │
└───────────────────────────────────────────┘
```
- **Idle claim card** is the first thing you see (guaranteed reward every open).
- **Feature grid** with red-dot badges = pending actions (login, quests, events). Badges are the daily-return engine.
- **"Next Goal"** strip removes "now what?".

---

## 2. Battle / Dungeon Select (center tab)

```
┌───────────────────────────────────────────┐
│  Resource Bar (Energy prominent)          │
├───────────────────────────────────────────┤
│   CHAPTER 3: THE CRYPT      < Ch2  Ch4 >   │
│   ┌─────────────────────────────────────┐  │
│   │  Stage 3-4  ★★☆   Recommended Pwr 4.2k│ │
│   │  Enemies: Undead (Dark)   Boss: Lich │  │
│   │  Rewards preview: Gold, Crypt gear   │  │
│   │  [Normal] [Hard🔒] [Nightmare🔒]      │  │
│   └─────────────────────────────────────┘  │
│                                           │
│   YOUR TEAM:  [W][R][M][H][+]   Pwr 3.9k   │  ← tap to edit formation
│                                           │
│   Cost: ⚡1        [   ENTER  (Sweep✕) ]   │
│                    [ Auto-repeat: ▢ ]      │
└───────────────────────────────────────────┘
```
- Chapter carousel; per-stage difficulty tabs; **recommended power** vs **your team power** (clear "am I strong enough?" signal).
- **Sweep** (unlocked after clearing a stage well): instantly claim rewards for energy, no watching — QoL for repeat farming.
- **Team power vs recommended** teaches the progression wall gently.

---

## 3. In-Run / Combat Screen

```
┌───────────────────────────────────────────┐
│  Room 4/7    Boss ▓▓▓▓▓░░  x1 [x2][x3]  ⏸  │
├───────────────────────────────────────────┤
│                                           │
│        👹      👹          (enemies)       │
│           💥 1240!    (damage numbers)     │
│                                           │
│     🦸  🦸  🦸  🦸        (your heroes)    │
│                                           │
├───────────────────────────────────────────┤
│  [ULT]  [ULT]  [ULT]  [ULT]   (charge bars) │  ← optional taps; auto in AFK mode
└───────────────────────────────────────────┘
```
- Auto-battle; player interaction optional (ult taps, speed toggle, pause/retreat).
- Minimal animation: idle/attack frames + damage numbers + hit particles = the "juice".
- Boss HP bar + room counter give a sense of progress within the 2–3 min.

---

## 4. Victory / Reward Screen

```
┌───────────────────────────────────────────┐
│            ⭐ VICTORY! ⭐                   │
│                                           │
│   +1,850 Gold                             │
│   + Crypt Boots (Rare)  ✨NEW             │
│   + 5× Fire-hero shards                    │
│   + First-clear bonus: 20 Gems 🎁          │
│                                           │
│   [ 📺 DOUBLE REWARDS (ad) ]               │  ← optional, never forced
│   [  CLAIM  ]     [ AGAIN (⚡1) ]           │
└───────────────────────────────────────────┘
```
- Clear itemized rewards (dopamine). Optional **ad-double**. **Again** button keeps the loop tight.

---

## 5. Heroes — Roster

```
┌───────────────────────────────────────────┐
│  HEROES    [Filter▾][Sort▾]   Owned 14/60  │
├───────────────────────────────────────────┤
│  ┌────┐┌────┐┌────┐┌────┐                  │
│  │🦸★★││🦸★ ││🦸  ││🔒  │   grid of cards   │
│  │Lv20││Lv12││Lv8 ││    │   (rarity border) │
│  └────┘└────┘└────┘└────┘                  │
│  ... (scroll) ...                          │
├───────────────────────────────────────────┤
│  [ Summon 🔮 ]           [ Collection 📖 ]  │
└───────────────────────────────────────────┘
```
Rarity-colored borders, star badges, level, "NEW"/upgrade-available dots.

## 5b. Hero Detail

```
┌───────────────────────────────────────────┐
│  ← IGNIS, THE EMBER KNIGHT   Fire · Warrior │
│   ┌──────┐   ★★★☆☆☆                        │
│   │ 🦸   │   HP 4200  ATK 610  DEF 180      │
│   │ art  │   SPD 0.9  Crit 15%/150%         │
│   └──────┘                                  │
│   Passive: "Ember Aura" +15% ATK to Fire.   │
│   Ultimate: "Cinder Slash" AoE 320% ATK.    │
├───────────────────────────────────────────┤
│  Gear: [Wpn][Arm][Rng][Art]  (tap to equip) │
│  [ LEVEL UP  (Gold 2,456) ]                 │
│  [ ASCEND ★  (needs 30 shards, have 22) ]   │
└───────────────────────────────────────────┘
```

## 5c. Summon / Gacha

```
┌───────────────────────────────────────────┐
│         ✨ SUMMON ✨   Rates ▸              │
│   Banner: "Season of Ash" (Fire ↑)         │
│   ┌─────────────────────────────────────┐  │
│   │   [ Summon ×1  · 30💎 ]              │  │
│   │   [ Summon ×10 · 270💎 (Epic+ gtd) ] │  │
│   │   Pity: 44/60 to guaranteed Legendary│  │
│   └─────────────────────────────────────┘  │
└───────────────────────────────────────────┘
```

---

## 6. Inventory / Bag

```
┌───────────────────────────────────────────┐
│  BAG  [Wpn][Arm][Rng][Art][Mat][Skin]      │
│       Slots 88/150   [Auto-Salvage▾]       │
├───────────────────────────────────────────┤
│  ┌──┐┌──┐┌──┐┌──┐┌──┐  (rarity borders,   │
│  │⚔️││⚔️││🛡││💍││🎴│   lock/new badges)   │
│  └──┘└──┘└──┘└──┘└──┘                       │
│  ... scroll ...                            │
├───────────────────────────────────────────┤
│  [ Salvage Selected ]   [ Compare/Equip ]  │
└───────────────────────────────────────────┘
```
Item tap → detail popup (main/sub stats, equip-to-hero, lock, salvage). Bulk-salvage by filter.

---

## 7. Shop

```
┌───────────────────────────────────────────┐
│  SHOP  [Featured][Gems][Gold][Energy][Skins]│
├───────────────────────────────────────────┤
│  ⏰ STARTER PACK  $1.99  (value ×10!)  [Buy]│
│  ⏰ Daily Deals (refresh 6:12:03)          │
│   ┌────┐┌────┐┌────┐┌────┐                  │
│   │Free││100g││Gems││Chest                  │
│   │ 📺 ││ 💎 ││ $  ││ 📺 │                  │
│   └────┘└────┘└────┘└────┘                  │
│  Gem Packs:  $0.99 ... $99.99  (1st ×2!)   │
│  VIP ▸    Battle Pass ▸                     │
└───────────────────────────────────────────┘
```
Time-limited badges honest; free (ad) items front-and-center; VIP/BP entry points.

---

## 8. Battle Pass

```
┌───────────────────────────────────────────┐
│  BATTLE PASS — "Season of Ash"  Ends 21d   │
│  Tier 14/50   XP ▓▓▓▓▓░░ 320/500           │
│  [ Unlock Premium $4.99 ]  [Premium+ $9.99]│
├───────────────────────────────────────────┤
│  Tier: 12   13   14   15   16  →scroll     │
│  Prem: 💎  skin  💎  shards title          │
│  Free: gold  —  gold  xp    —              │
│  [Claim All]                               │
├───────────────────────────────────────────┤
│  Objectives (this week):  ▸ Clear 30 (18/30)│
└───────────────────────────────────────────┘
```
Two visible tracks, locked premium row teased, Claim-All (VIP auto-claims), objectives feed XP.

---

## 9. Quests / Activity

```
┌───────────────────────────────────────────┐
│  QUESTS  [Daily][Weekly][Achievements]     │
│  Daily Activity ▓▓▓▓░░ 60/100              │
│   25🎁  50🎁  75🎁  100🎁  (milestone chests)│
├───────────────────────────────────────────┤
│  ▸ Clear 3 dungeons      2/3    [+10 XP]    │
│  ▸ Win 10 fights         10/10  [ CLAIM ]   │
│  ▸ Salvage 5 gear         0/5   [ GO ]      │
│  ▸ Do 1 summon            1/1   [ CLAIM ]   │
└───────────────────────────────────────────┘
```

---

## 10. Daily Login Calendar (launch popup)

```
┌───────────────────────────────────────────┐
│      DAILY LOGIN — Day 12                  │
│  [D1✓][D2✓]...[D11✓][D12★][D13][D14🎁]     │
│   Today: 50 Gems + 3 energy                │
│   Day 14 milestone: Hero shards ×20        │
│   [ CLAIM ]     (VIP: auto-claimed)         │
└───────────────────────────────────────────┘
```

## 11. Lucky Wheel

```
┌───────────────────────────────────────────┐
│            🎡 LUCKY WHEEL                   │
│        (wheel graphic w/ segments)         │
│   Free spin ready!  [ SPIN ]               │
│   Extra spin: [ 📺 Ad ]  or  [ 30💎 ]       │
│   Today's spins: 1/5                        │
└───────────────────────────────────────────┘
```

## 12. Events Hub

```
┌───────────────────────────────────────────┐
│  EVENTS                                    │
│  🔥 Element Rush (Fire)   ends 3d  [ENTER] │
│     Tokens: 240  [ Event Shop ▸ ]          │
│  🏆 Boss Rush   ends 5d   Best: Wave 12    │
│  📅 7-Day Login (new players) Day 4/7      │
└───────────────────────────────────────────┘
```

## 13. Settings / Profile

```
┌───────────────────────────────────────────┐
│  PROFILE: Lv12  [frame]  Title: "Novice"   │
│  ─ Settings ─                              │
│  Notifications: [Energy▢][Events▣][Daily▣] │
│  Sound ▣  Music ▣  Battle Speed default:x1 │
│  Cloud Save ▸   Language ▸   Support ▸      │
│  Restore Purchases ▸   Privacy ▸           │
└───────────────────────────────────────────┘
```

---

## UX Principles Applied

- **Thumb-zone:** primary actions bottom-half; nav at bottom.
- **Red-dot badges** drive daily return without nagging text.
- **Always show next goal / recommended power** → never "now what?".
- **Ad buttons clearly marked 📺 and optional** — never blocking a flow.
- **Consistent card + rarity-color language** across heroes/gear/shop.
- **Minimal modality:** launch popups queue (idle→login→offers→BP-new) and are all dismissible.
- **Offline-safe:** ad/online-only elements hide gracefully when offline; no error walls.
