## Central time source. All offline/idle/energy math funnels through here so a
## future online layer can swap in trusted (server) time without touching
## callers. Autoload singleton "TimeService".
extends Node


func now() -> int:
	return int(Time.get_unix_time_from_system())


## Elapsed seconds since `ts`, clamped to >= 0 to defeat clock-rewind exploits.
func elapsed_since(ts: int) -> int:
	return max(0, now() - ts)
