# 07 — Save System

> Offline-first, single-device at launch, cloud-backup-ready. The save file is the player's entire account — it must be **robust, versioned, tamper-resistant, and forward-compatible**. Losing or corrupting a save is the #1 way to lose a paying player, so this system is treated as critical infrastructure.

---

## 1. Requirements

1. **Offline-first:** everything works with no network. No login required to play.
2. **Durable:** survive app crashes, force-quits, and mid-write kills without corrupting.
3. **Versioned & migratable:** the schema *will* change every content update; old saves must upgrade cleanly.
4. **Tamper-resistant:** discourage casual save-editing that would trivialize the economy (offline, so we can't fully prevent it — we make it *inconvenient*, not impossible).
5. **Backup/restore-ready:** support Google Play Games / cloud save later without redesign.
6. **Debuggable in dev:** readable JSON in development builds.

---

## 2. Format & Location

- **Serialize** `PlayerProfile` (see `06 §3`) → a **JSON** dictionary. JSON is portable, diffable, and easy to migrate.
- **Location:** `user://` (Godot's per-app writable dir → app-private on Android).
- **Files:**
  - `user://save/profile.sav` — the live save (encrypted binary in release).
  - `user://save/profile.bak` — previous good save (rollback).
  - `user://save/profile.tmp` — write target for atomic swap.
- **Encryption (release builds):** write with `FileAccess.open_encrypted_with_pass()` using a key derived from a device-bound + app secret (obfuscated). In dev builds, write plain JSON for inspection (flag-gated).

> Encryption on an offline single-player game deters *casual* editors; it is **not** cryptographically unbreakable (the key ships in the client). That's an accepted trade-off — we protect the *economy's feel*, and reserve true validation for the (future) online layer where the server is authoritative.

---

## 3. Atomic, Crash-Safe Write

Never write over the live file directly. Sequence:
```
1. Serialize profile -> bytes
2. Write bytes to profile.tmp        (+ checksum/signature inside)
3. Flush & close tmp
4. Verify tmp reads back & checksum matches
5. Rename profile.sav -> profile.bak  (keep last good)
6. Rename profile.tmp -> profile.sav  (atomic-ish swap)
```
If the app dies at any step, the previous `profile.sav` or `profile.bak` is intact. On load, if `profile.sav` fails to parse/verify → **auto-fallback to `profile.bak`** and surface a gentle "restored your last save" notice.

**Save triggers:**
- On meaningful state change (purchase, level-up, run complete, claim) → **debounced** (batch rapid changes, write at most ~every few seconds).
- On `NOTIFICATION_APPLICATION_PAUSED` / focus-out / quit → **immediate flush** (critical for mobile where the OS kills backgrounded apps).
- Periodic autosave safety net (e.g. every 60s if dirty).

---

## 4. Versioning & Migration

```
save_version: int   # bumped whenever the schema changes
```
- `SaveManager` holds a **migration chain**: `migrate_v1_to_v2(dict)`, `v2_to_v3`, … Each is a pure dict→dict transform.
- On load: if `save_version < CURRENT`, run migrations in sequence until current, then save.
- **Additive-friendly design:** new fields get defaults if absent (so even without an explicit migration, old saves load). Content ids that no longer exist are **skipped gracefully** (log, don't crash).
- Migrations are **unit-tested** with captured real save fixtures — a broken migration is a data-loss incident.

**Golden rule:** never rename/repurpose an existing field or id in a breaking way without a migration. IDs are immutable (see `06 §1`).

---

## 5. Time & Offline Calculations (idle, energy, timers)

The save stores **timestamps**, not countdowns:
- `energy.last_regen_timestamp`, `idle.last_claim_timestamp`, quest/shop `reset_at`, VIP `expires_at`, etc.
- On load / resume, recompute elapsed real time → grant regen, idle income (capped at 8h), quest resets, etc.

**Clock-tamper mitigation (offline):**
- Store `last_seen` timestamp; if the device clock jumps **backward** past `last_seen`, clamp elapsed to 0 (don't grant negative, don't reward rewind).
- Optional: when online (later), sync against a trusted time source (NTP/Play Games) and reconcile. Offline, we accept some forward-clock abuse (low stakes, single-player) but block the obvious rewind exploit and cap forward gains at the 8h idle cap anyway.

---

## 6. Anti-Tamper (offline, best-effort)

Layered, proportional to it being a single-player offline economy:
1. **Encrypted save** (§2) — stops casual text editing.
2. **Integrity signature:** an HMAC/checksum over the profile stored *inside* the save. On load, recompute; mismatch → treat as tampered → fall back to `.bak` or flag account (soft-lock leaderboards later, never brick the player).
3. **Sanity clamps in services:** `EconomyService` rejects impossible states (e.g. currency beyond any legitimate maximum, level above cap). Defense in depth even if the file is forged.
4. **Server authority for anything competitive** — deferred to the online layer. Until then, cheating only affects the cheater's own single-player experience, which we tolerate rather than over-engineer.

We deliberately **do not** brick or punish suspected tamperers offline (false positives from clock changes, restores, etc. would hurt legit players). We protect *shared/competitive* integrity only once online exists.

---

## 7. Cloud Backup / Account Recovery (design-ready, ship later)

Structured now so it's a drop-in later:
- **Google Play Games Services** Saved Games → upload the same serialized blob. Conflict resolution: prefer higher `account_xp`/`last_seen` (with a manual "which save?" prompt on true conflict).
- **Account binding** (optional online layer): bind local save to a Play/Google account for cross-device.
- Because the save is a **single self-contained serializable object**, cloud sync = "upload/download this blob + resolve conflict." No architectural change needed.

---

## 8. Failure & Recovery Matrix

| Failure | Behavior |
|---|---|
| `profile.sav` unreadable/corrupt | Load `profile.bak`; notify "restored last save". |
| Both corrupt | Offer restore-from-cloud (if available); else new profile + support/refund path for purchases (purchases restorable via store `Restore Purchases`). |
| Migration throws | Abort migration, keep original, log, load in read-only/safe mode, prompt update. |
| Disk full on write | Write to `.tmp` fails → keep live `.sav` untouched; warn user to free space. |
| Clock moved backward | Clamp elapsed to 0. |
| Tamper signature mismatch | Fall back to `.bak`; if persists, sanity-clamp and continue (no brick offline). |

**Purchases** are always re-grantable via the store's **Restore Purchases** + entitlement re-check, independent of the local save — a corrupted save never costs a paying player their VIP/BP/IAP entitlements.

---

## 9. Implementation Notes (for the build phase)

- `SaveManager` autoload: `save()`, `load()`, `_migrate()`, `_atomic_write()`, `_verify()`.
- Serialization via typed `to_dict()` / `from_dict()` on each data class (explicit, not `inst_to_dict` — safer across engine versions & refactors).
- Debounce with a dirty-flag + timer.
- Wire `get_tree().auto_accept_quit = false` if needed to guarantee a flush on quit.
- Fuzz/round-trip test: `from_dict(to_dict(profile)) == profile` for every schema version.
- Keep a **dev "save inspector"** tool (plain-JSON export/import) to debug economy/balance quickly.
