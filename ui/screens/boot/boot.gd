## Phase 0 boot screen. Confirms the full data + save pipeline is alive:
## content loaded & validated, profile loaded/created, energy regen applied.
## In later phases this becomes the splash that routes into the Home hub.
extends Control

@onready var _status: Label = $Status


func _ready() -> void:
	var lines: Array[String] = []
	lines.append("DUNGEON DADDY — Phase 0")
	lines.append("")

	var errs := ContentDB.validate()
	lines.append("Content: %d heroes, %d enemies, %d abilities, %d dungeons, %d loot tables" % [
		ContentDB.heroes.size(), ContentDB.enemies.size(),
		ContentDB.abilities.size(), ContentDB.dungeons.size(),
		ContentDB.loot_tables.size()])
	lines.append("Validation: %s" % ("OK" if errs.is_empty() else "%d error(s) — see log" % errs.size()))
	lines.append("")

	var p := PlayerData.profile
	lines.append("Profile: %s" % p.player_id.substr(0, 8))
	lines.append("Account Lv %d   Gold %d   Gems %d" % [p.account_level, p.get_currency("gold"), p.get_currency("gems")])
	lines.append("Energy %d/%d" % [p.current_energy, GameConfig.ENERGY_MAX])
	lines.append("")
	lines.append("Heroes in roster: %d   Team power: %d" % [p.heroes.size(), RunService.team_power(p)])
	lines.append("")
	lines.append("Loading...")

	var text := "\n".join(lines)
	_status.text = text
	print("\n" + text)

	# Brief splash, then into the playable loop (battle select).
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://ui/screens/battle_select/battle_select.tscn")
