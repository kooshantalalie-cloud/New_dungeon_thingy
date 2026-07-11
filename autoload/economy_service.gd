## The single audited path for granting rewards and spending currency.
## Every faucet (loot, quests, shop, battle pass, events) routes through grant();
## every sink routes through try_spend(). Autoload singleton "EconomyService".
extends Node

const CURRENCY_POOLS := {
	"GOLD": "gold",
	"GEMS": "gems",
	"DUST": "dust",
}


## Grant a list of LootEntry (or plain reward dicts {"pool","ref_id","qty"}).
func grant(entries: Array) -> void:
	for e in entries:
		_grant_one(e)
	PlayerData.mark_dirty()
	EventBus.rewards_granted.emit(entries)


func _grant_one(entry: Variant) -> void:
	var pool: String
	var qty: int
	var ref_id: String
	if entry is LootEntry:
		pool = entry.pool
		ref_id = entry.ref_id
		qty = randi_range(entry.min_qty, entry.max_qty)
	elif typeof(entry) == TYPE_DICTIONARY:
		pool = entry.get("pool", "GOLD")
		ref_id = entry.get("ref_id", "")
		qty = int(entry.get("qty", entry.get("min_qty", 0)))
	else:
		return

	var p := PlayerData.profile
	if CURRENCY_POOLS.has(pool):
		var kind: String = CURRENCY_POOLS[pool]
		p.add_currency(kind, qty)
		EventBus.currency_changed.emit(kind, p.get_currency(kind))
	elif pool == "HERO_SHARD" or pool == "HERO_XP" or pool == "EVENT_TOKEN":
		var key := ref_id if ref_id != "" else pool.to_lower()
		p.materials[key] = int(p.materials.get(key, 0)) + qty
	# GEAR / CHEST granting is implemented in Phase 2 (inventory/loot roller).


## Spend soft/hard currency. Returns false (no change) if unaffordable.
func try_spend(kind: String, amount: int) -> bool:
	var p := PlayerData.profile
	if not p.try_spend(kind, amount):
		return false
	EventBus.currency_changed.emit(kind, p.get_currency(kind))
	PlayerData.mark_dirty()
	return true
