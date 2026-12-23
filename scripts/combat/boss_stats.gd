class_name BossStats
extends RefCounted
## Aturan HP dan keseimbangan Oboro.

var hp: float
var posture: float = 0.0
var stagger_left: float = 0.0

var _cfg: Dictionary
var _calm_time: float = 0.0


func _init(combat: Dictionary) -> void:
	_cfg = combat["bos"]
	hp = _cfg["hp"]


func tick(delta: float) -> void:
	if stagger_left > 0.0:
		stagger_left = maxf(0.0, stagger_left - delta)
		return
	_calm_time += delta
	if _calm_time >= _cfg["keseimbangan_jeda_pulih"]:
		posture = maxf(0.0, posture - _cfg["keseimbangan_pulih_per_detik"] * delta)


## Mengembalikan true kalau tekanan ini membuat Oboro goyah.
func press(amount: float) -> bool:
	if stagger_left > 0.0:
		return false
	_calm_time = 0.0
	posture += amount
	if posture < _cfg["keseimbangan"]:
		return false
	posture = 0.0
	stagger_left = _cfg["goyah_durasi"]
	return true


func damage(amount: float) -> float:
	var dealt: float = amount * (_cfg["goyah_pengali"] if stagger_left > 0.0 else 1.0)
	hp = maxf(0.0, hp - dealt)
	return dealt


func hp_ratio() -> float:
	return hp / _cfg["hp"]
