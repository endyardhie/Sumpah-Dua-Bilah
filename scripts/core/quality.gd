class_name Quality
extends Node
## Menurunkan resolusi 3D kalau HP tidak kuat. Tombol dan tulisan tetap tajam.
# shortcut: hanya bisa turun, tidak naik lagi sampai game dibuka ulang; ganti dengan preset grafis di Fase 6.

const TALLEST: float = 720.0 ## tinggi gambar 3D maksimal dalam piksel
const LOWEST: float = 0.5
const TARGET_FPS: float = 48.0

var _time: float = 0.0
var _frames: int = 0


func _ready() -> void:
	if not OS.has_feature("mobile"):
		set_process(false)
		return
	get_viewport().scaling_3d_scale = clampf(TALLEST / DisplayServer.window_get_size().y, LOWEST, 1.0)


func _process(delta: float) -> void:
	_time += delta
	_frames += 1
	if _time < 3.0:
		return
	if _frames / _time < TARGET_FPS:
		get_viewport().scaling_3d_scale = maxf(LOWEST, get_viewport().scaling_3d_scale - 0.1)
	_time = 0.0
	_frames = 0
