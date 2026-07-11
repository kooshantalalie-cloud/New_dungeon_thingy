## Verifies the save system: profile round-trip, integrity signature, atomic
## file I/O, energy/offline math, clock-rewind safety, and migration.
extends TestCase


func test_profile_roundtrip() -> void:
	var p := PlayerProfile.new_default(1000)
	p.add_currency("gold", 500)
	p.add_currency("gems", 40)
	var oh := OwnedHero.new()
	oh.uid = "h1"
	oh.def_id = "hero_ignis"
	oh.level = 5
	oh.stars = 2
	p.heroes.append(oh)
	p.materials["shard_hero_sylvie"] = 7

	var p2 := PlayerProfile.from_dict(p.to_dict())
	assert_eq(p2.get_currency("gold"), 500)
	assert_eq(p2.get_currency("gems"), 40)
	assert_eq(p2.heroes.size(), 1)
	assert_eq(p2.heroes[0].def_id, "hero_ignis")
	assert_eq(p2.heroes[0].level, 5)
	assert_eq(int(p2.materials.get("shard_hero_sylvie", 0)), 7)
	assert_eq(p2.player_id, p.player_id, "identity preserved")


func test_signature_is_deterministic_and_sensitive() -> void:
	var text := "{\"gold\":100,\"gems\":5}"
	assert_eq(SaveIO.compute_sig(text), SaveIO.compute_sig(text), "deterministic")
	assert_ne(SaveIO.compute_sig(text), SaveIO.compute_sig(text + " "), "changes on edit")


func test_atomic_write_and_read() -> void:
	var path := "user://test_atomic_%d.sav" % randi()
	var ok := SaveIO.write_atomic(path, "hello world")
	assert_true(ok, "atomic write succeeded")
	assert_eq(SaveIO.read_text(path), "hello world")
	# Second write should rotate the first into a .bak and still read cleanly.
	assert_true(SaveIO.write_atomic(path, "second"))
	assert_eq(SaveIO.read_text(path), "second")
	assert_eq(SaveIO.read_text(path + ".bak"), "hello world", "previous save backed up")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".bak")


func test_energy_regen_grants_whole_intervals() -> void:
	var p := PlayerProfile.new_default(0)
	p.current_energy = 0
	p.last_energy_regen_ts = 0
	var gained := p.apply_energy_regen(GameConfig.ENERGY_REGEN_SECONDS * 3 + 10)
	assert_eq(gained, 3, "3 whole intervals -> 3 energy")
	assert_eq(p.current_energy, 3)


func test_energy_regen_caps_at_max() -> void:
	var p := PlayerProfile.new_default(0)
	p.current_energy = 0
	p.last_energy_regen_ts = 0
	p.apply_energy_regen(GameConfig.ENERGY_REGEN_SECONDS * 9999)
	assert_eq(p.current_energy, GameConfig.ENERGY_MAX, "never exceeds cap")


func test_clock_rewind_grants_nothing() -> void:
	var p := PlayerProfile.new_default(0)
	p.current_energy = 5
	p.last_energy_regen_ts = 1000
	var gained := p.apply_energy_regen(500)  # now earlier than anchor
	assert_eq(gained, 0)
	assert_eq(p.current_energy, 5)


func test_migration_stamps_version_and_defaults_missing() -> void:
	# An old-style save missing most fields must load with sane defaults.
	var old := {"player_id": "legacy123", "currencies": {"gold": 10}}
	var migrated := SaveMigrations.migrate(old)
	assert_eq(int(migrated["save_version"]), GameConfig.SAVE_VERSION)
	var p := PlayerProfile.from_dict(migrated)
	assert_eq(p.player_id, "legacy123")
	assert_eq(p.get_currency("gold"), 10)
	assert_eq(p.current_energy, GameConfig.ENERGY_MAX, "missing energy defaulted")
	assert_eq(p.account_level, 1, "missing level defaulted")
