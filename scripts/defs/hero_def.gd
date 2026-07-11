## Static definition (template) of a hero. Immutable content, loaded by ContentDB.
## Player-owned instances are `OwnedHero` (scripts/save/owned_hero.gd).
class_name HeroDef
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var rarity: String = "COMMON"       # COMMON/RARE/EPIC/LEGENDARY/MYTHIC
@export var hero_class: String = "WARRIOR"  # WARRIOR/RANGER/MAGE/HEALER/ASSASSIN
@export var element: String = "FIRE"        # FIRE/WATER/NATURE/LIGHT/DARK
@export var base_stats: StatBlock
@export var growth_per_level: StatBlock
@export var max_stars: int = 3
@export var passive_id: String = ""
@export var ultimate_id: String = ""
@export var shard_item_id: String = ""
@export var sprite_path: String = ""


static func from_dict(d: Dictionary) -> HeroDef:
	var h := HeroDef.new()
	h.id = d.get("id", "")
	h.name = d.get("name", "")
	h.rarity = d.get("rarity", "COMMON")
	h.hero_class = d.get("hero_class", "WARRIOR")
	h.element = d.get("element", "FIRE")
	h.base_stats = StatBlock.from_dict(d.get("base_stats", {}))
	h.growth_per_level = StatBlock.from_dict(d.get("growth_per_level", {}))
	h.max_stars = int(d.get("max_stars", 3))
	h.passive_id = d.get("passive_id", "")
	h.ultimate_id = d.get("ultimate_id", "")
	h.shard_item_id = d.get("shard_item_id", "shard_" + h.id)
	h.sprite_path = d.get("sprite_path", "")
	return h
