# Dev Setup & Run Guide

## Prerequisites
- **Godot 4.4** (standard build; GDScript only — no C#/.NET needed).
  Other 4.x versions will likely open the project but may show a version-mismatch
  prompt on `project.godot`'s `config/features`.

## Open the project
1. Launch Godot, **Import** → select `project.godot` in the repo root.
2. Godot imports assets and generates the local `.godot/` cache (git-ignored).
3. Press **Play** (F5). The **Boot** screen runs the Phase 0 self-check and
   prints a status summary (content counts, validation result, profile,
   energy) both on-screen and to the Output log.

## Run the tests (headless)
The project ships a dependency-free test runner (see `docs/DECISIONS.md`
ADR-0003). From the repo root:

```bash
# convenience wrapper (imports once, then runs the suite)
./run_tests.sh

# or manually, if `godot` is on your PATH:
godot --headless --path . --import            # first time only: builds .godot cache
godot --headless --path . --script res://tests/test_runner.gd
```

Expected tail of output:
```
== N assertions, 0 failure(s) ==
ALL TESTS PASSED
```
Exit code is `0` on success, `1` on any failure (CI-friendly).

> If `class_name` types fail to resolve on a brand-new checkout, run the
> `--import` step (or open the editor once) so Godot generates the global class
> cache under `.godot/`.

Set a specific engine binary with the `GODOT` env var:
```bash
GODOT=/path/to/Godot_v4.4-stable_linux.x86_64 ./run_tests.sh
```

## Where things live
See `docs/08_FOLDER_STRUCTURE.md`. Quick map:
- `scripts/config/game_config.gd` — all tunable numbers & curves.
- `scripts/defs/` — content schema classes (`*Def`).
- `scripts/save/` — `PlayerProfile`, owned instances, save I/O, migrations.
- `autoload/` — global services (EventBus, ContentDB, SaveManager, PlayerData, …).
- `data/**/*.json` — authored content.
- `ui/screens/boot/` — the Phase 0 boot/self-check screen.
- `tests/` — the test runner and suites.

## Current phase
**Phase 0 — Foundations** (see `docs/09_ROADMAP.md`). The next phase is the
core auto-battle combat loop.
