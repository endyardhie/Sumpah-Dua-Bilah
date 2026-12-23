extends Node
## Memuat semua angka pertarungan dan dialog dari JSON.

var combat: Dictionary = load_json("res://data/combat.json")
var dialogue: Dictionary = load_json("res://data/dialogue.json")


static func load_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(parsed is Dictionary, "JSON rusak: " + path)
	return parsed
