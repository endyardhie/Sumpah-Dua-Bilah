extends Node
## Setelan pemain, disimpan di HP. Juga satu-satunya tempat yang memanggil getar.

signal changed

const PATH: String = "user://setelan.cfg"
const BLOOD_NAMES: Array[String] = ["Mati", "Sedikit", "Penuh"]

var blood: int = 2
var shake: bool = true
var flash: bool = true
var haptics: bool = true


func _ready() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(PATH) == OK:
		blood = clampi(int(file.get_value("setelan", "darah", 2)), 0, 2)
		shake = bool(file.get_value("setelan", "guncangan", true))
		flash = bool(file.get_value("setelan", "kilatan", true))
		haptics = bool(file.get_value("setelan", "getar", true))


func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value("setelan", "darah", blood)
	file.set_value("setelan", "guncangan", shake)
	file.set_value("setelan", "kilatan", flash)
	file.set_value("setelan", "getar", haptics)
	file.save(PATH)
	changed.emit()


## Umpan balik sentuh lewat View Android. Cara ini tidak butuh izin VIBRATE (aturan proyek no. 7).
func buzz(strong: bool) -> void:
	if not haptics or not Engine.has_singleton("AndroidRuntime"):
		return
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	var activity: Object = runtime.call("getActivity")
	if activity == null:
		return
	var effect: int = 0 if strong else 1 # LONG_PRESS / VIRTUAL_KEY
	var action: Callable = func() -> void:
		activity.call("getWindow").call("getDecorView").call("performHapticFeedback", effect)
	activity.call("runOnUiThread", runtime.call("createRunnableFromGodotCallable", action))
