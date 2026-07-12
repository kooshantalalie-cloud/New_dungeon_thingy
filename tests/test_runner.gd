## Headless test entry point. Run with:
##   godot --headless --path . --script res://tests/test_runner.gd
##
## It runs as a custom MainLoop (SceneTree), so project autoloads are NOT active;
## tests therefore exercise pure classes (accessed via `class_name` globals) and
## never depend on singletons. Exit code is 0 on success, 1 on any failure.
extends SceneTree

const TEST_SCRIPTS := [
	"res://tests/test_content.gd",
	"res://tests/test_save.gd",
	"res://tests/test_economy.gd",
	"res://tests/test_combat.gd",
	"res://tests/test_dungeon.gd",
	"res://tests/test_loot.gd",
]


func _initialize() -> void:
	print("== Dungeon Daddy test run ==")
	var total_assertions := 0
	var total_failures := 0

	for path in TEST_SCRIPTS:
		var script: Script = load(path)
		if script == null:
			print("  [ERROR] could not load %s" % path)
			total_failures += 1
			continue
		var file_name := path.get_file()
		var probe: Object = script.new()
		var method_names: Array[String] = []
		for m in probe.get_method_list():
			var mn: String = m["name"]
			if mn.begins_with("test_") and not method_names.has(mn):
				method_names.append(mn)

		for mname in method_names:
			var t = script.new()
			t.call(mname)
			total_assertions += t.get_assertion_count()
			var fails: Array = t.get_failures()
			if fails.is_empty():
				print("  [ok]   %s::%s" % [file_name, mname])
			else:
				total_failures += fails.size()
				print("  [FAIL] %s::%s" % [file_name, mname])
				for f in fails:
					print("         - %s" % f)

	print("\n== %d assertions, %d failure(s) ==" % [total_assertions, total_failures])
	if total_failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("TESTS FAILED")
		quit(1)
