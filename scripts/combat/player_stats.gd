class_name PlayerStats
extends RefCounted
## Aturan HP, stamina, dan tangkisan Kaito. Tidak bergantung pada tampilan.

enum Result { HIT, BLOCKED, PERFECT, DODGED }

var hp: float
var stamina: float
var perfect_count: int = 0
var parry_window: float

var _cfg: Dictionary
var _unused_time: float = 0.0


func _init(combat: Dictionary, difficulty: String) -> void:
	_cfg = combat["pemain"]
	parry_window = combat["kesulitan"][difficulty]["jendela_tangkis"]
	hp = _cfg["hp"]
	stamina = _cfg["stamina"]


func tick(delta: float) -> void:
	_unused_time += delta
	if _unused_time >= _cfg["stamina_jeda_pulih"]:
		stamina = minf(stamina + _cfg["stamina_pulih_per_detik"] * delta, _cfg["stamina"])


func spend(cost: float) -> bool:
	if stamina < cost:
		return false
	stamina -= cost
	_unused_time = 0.0
	return true


## guard_age: lama tangkisan sudah terangkat dalam detik, atau -1 kalau tidak menangkis.
## parry: "biasa" (semua tangkisan), "sempurna" (hanya tangkis sempurna), "tidak" (hanya hindar).
func receive(damage: float, parry: String, guard_age: float, invulnerable: bool) -> Result:
	if invulnerable:
		return Result.DODGED
	if guard_age >= 0.0 and parry != "tidak":
		if guard_age <= parry_window:
			perfect_count += 1
			return Result.PERFECT
		if parry == "biasa" and spend(_cfg["tangkis"]["stamina"]):
			hp = maxf(0.0, hp - damage * _cfg["tangkis"]["kerusakan_tembus"])
			return Result.BLOCKED
	hp = maxf(0.0, hp - damage)
	return Result.HIT


func hp_ratio() -> float:
	return hp / _cfg["hp"]
