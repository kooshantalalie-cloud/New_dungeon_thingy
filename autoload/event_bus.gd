## Global signal hub. Decouples systems: emitters and listeners never reference
## each other directly, only this bus. Autoload singleton "EventBus".
extends Node

# Save / profile lifecycle
signal profile_created
signal profile_loaded
signal save_written
signal save_restored_from_backup
signal save_tamper_detected

# Economy
signal currency_changed(kind: String, new_value: int)
signal energy_changed(new_value: int)
signal rewards_granted(entries: Array)
