## A campaign chapter / biome. Contains an enemy pool and its bosses.
class_name ChapterDef
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var biome: String = ""
@export var order: int = 0
@export var element_theme: String = "FIRE"
@export var enemy_pool: Array = []      # enemy def ids
@export var boss_id: String = ""
@export var mini_boss_id: String = ""
@export var idle_income_rate: float = 0.0   # applied once this chapter's boss is cleared
@export var tileset_path: String = ""


static func from_dict(d: Dictionary) -> ChapterDef:
	var c := ChapterDef.new()
	c.id = d.get("id", "")
	c.name = d.get("name", "")
	c.biome = d.get("biome", "")
	c.order = int(d.get("order", 0))
	c.element_theme = d.get("element_theme", "FIRE")
	c.enemy_pool = (d.get("enemy_pool", []) as Array).duplicate()
	c.boss_id = d.get("boss_id", "")
	c.mini_boss_id = d.get("mini_boss_id", "")
	c.idle_income_rate = float(d.get("idle_income_rate", 0.0))
	c.tileset_path = d.get("tileset_path", "")
	return c
