## Save schema migration chain. Each step is a pure dict -> dict transform.
## On load, migrate() runs steps in sequence until the save is at the current
## version. Missing fields are additionally defaulted by PlayerProfile.from_dict,
## so additive changes need no explicit migration (see docs/07_SAVE_SYSTEM.md §4).
class_name SaveMigrations
extends RefCounted


static func migrate(data: Dictionary) -> Dictionary:
	var d := data.duplicate(true)
	var v: int = int(d.get("save_version", 1))

	# Future migrations register here, e.g.:
	# while v < GameConfig.SAVE_VERSION:
	#     match v:
	#         1:
	#             d = _v1_to_v2(d)
	#             v = 2
	#         _:
	#             break

	d["save_version"] = GameConfig.SAVE_VERSION
	return d


# Example template for the first real migration (unused until SAVE_VERSION == 2):
# static func _v1_to_v2(d: Dictionary) -> Dictionary:
#     d["some_new_field"] = d.get("some_new_field", <default>)
#     return d
