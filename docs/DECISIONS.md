# Architecture Decision Records (ADR)

Running log of decisions that refine or deviate from the approved design docs
(00–09). Keeping this here means the design docs stay the source of truth and
every deviation is explained. Newest first.

---

## ADR-0006 — CombatResolver is deterministic and produces a replayable log
**Phase 1.** The fight is decided entirely by a pure static
`CombatResolver.resolve(hero_units, rooms, abilities, seed)` that returns a
`CombatResult` containing an ordered `event_log`. The on-screen battle
(`combat_scene/`) only *replays* that log — it computes no outcome. Benefits:
the sim is headless-testable, "Sweep"/skip is provably fair (result already
computed), and a future server could re-validate a run from `(seed, roster)`.
Like `GameConfig`, `CombatResolver` is a static `class_name` (not an autoload)
for testability; `RunService` (autoload) orchestrates it with live game state.

## ADR-0005 — Phase 1 grants currencies & shards; gear/chest granting is Phase 2
**Phase 1.** `LootRoller` rolls the full loot table (including GEAR/CHEST
entries), and the victory screen shows everything rolled, but
`EconomyService.grant()` currently materializes only currencies (Gold/Gems/Dust)
and material stacks (hero shards, XP). GEAR and CHEST rewards are intentionally
no-ops until the inventory/loot-instantiation system lands in Phase 2, so a
rolled "Crypt Blade" is displayed but not yet added to a bag that doesn't exist.
No design change — just build order.

## ADR-0004 — Save encryption deferred; integrity signature shipped now
**Phase 0.** Doc `07_SAVE_SYSTEM.md §2` specifies encrypted save files in
release builds. For Phase 0 we ship **plain-JSON saves with a SHA-256 integrity
signature** (`SaveIO`), and defer file *encryption* to the Phase 8 hardening
pass. Rationale: the signature already deters casual editing and lets us detect
tampering; encryption complicates the atomic-write/verify path and adds no value
during solo development where readable saves speed debugging. The
`FileAccess.open_encrypted_with_pass` swap is a localized change in `SaveIO`
when we get there. **No change to the design intent — only its scheduling.**

## ADR-0003 — Lightweight in-repo test runner instead of the GUT addon
**Phase 0.** Docs referenced GUT. We instead ship a tiny dependency-free runner
(`tests/framework/test_case.gd` + `tests/test_runner.gd`). Rationale: (1) the
environment's egress policy blocks fetching the addon; (2) zero external
dependencies is simpler for a solo dev and keeps CI trivial. Tests run pure
classes via `class_name` globals and avoid autoloads (the runner is a custom
`SceneTree`, so autoloads are inactive). GUT can be added later if richer
tooling is wanted — the test bodies would port with minimal changes.

## ADR-0002 — `GameConfig` is a static `class_name`, not an autoload
**Phase 0.** Doc `08` listed `game_config` among the autoloads. It holds only
constants and pure static curve functions, so we made it a
`class_name GameConfig` (at `scripts/config/game_config.gd`) rather than an
autoload node. Rationale: (1) globally accessible via `GameConfig.X` without a
node; (2) usable in headless unit tests where autoloads are inactive; (3)
avoids the autoload-name/`class_name` collision. All other services in doc 08
remain autoloads as designed.

## ADR-0001 — Content authored as JSON (not `.tres`) for now
**Phase 0.** Doc `06_DATABASE.md §1` chose `.tres` for authored content, with
"a JSON import path kept open." We author content as **JSON** in `res://data/`
and parse it into the same typed `*Def` resources at load via each def's
`from_dict`. Rationale: (1) JSON is safely hand/AI-authorable and bulk-editable
without opening the Godot editor; (2) it is the natural format for later remote
config of offers/events; (3) the runtime representation is still the typed
`Def` objects the design specified, so nothing downstream changes. Authoring a
subset as `.tres` in-editor later remains possible — `ContentDB` can gain a
`.tres` loader alongside the JSON one.
> Android export note: raw `*.json` under `res://` must be added to the export
> "non-resource file" filters (e.g. `*.json`) — tracked for Phase 8.
