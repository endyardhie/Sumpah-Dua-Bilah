class_name AttackPicker
extends RefCounted
## Memilih serangan bos. Tidak pernah melihat tombol pemain, hanya jarak.

const LETHAL: String = "serangan_maut"

var last: String = ""
var _attacks: Dictionary


func _init(attacks: Dictionary) -> void:
	_attacks = attacks


## Mengembalikan "" kalau tidak ada serangan yang sampai pada jarak ini.
func pick(distance: float) -> String:
	var names: Array[String] = []
	var weights: PackedFloat32Array = []
	for key: String in _attacks:
		if distance <= _attacks[key]["jarak_maks"] and not (key == LETHAL and last == LETHAL):
			names.append(key)
			weights.append(_attacks[key]["bobot"])
	if names.is_empty():
		return ""
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	last = names[rng.rand_weighted(weights)]
	return last
