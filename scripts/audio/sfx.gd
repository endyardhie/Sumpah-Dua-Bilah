extends Node
## Memutar efek suara. Nama dengan beberapa variasi (baja_1, baja_2, ...) dipilih acak.

const VOICES: int = 12

var _streams: Dictionary[String, Array] = {}
var _flat: Array[AudioStreamPlayer] = []
var _spatial: Array[AudioStreamPlayer3D] = []
var _next_flat: int = 0
var _next_spatial: int = 0
var _wind: AudioStreamPlayer
var _wind_tween: Tween
var _muffle: AudioEffectLowPassFilter


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_add_bus("Alam")
	_add_bus("Efek")
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(0, _muffle)
	for file: String in ResourceLoader.list_directory("res://assets/sfx"):
		if file.ends_with(".wav"):
			var key: String = file.get_basename().rstrip("0123456789").trim_suffix("_")
			if not _streams.has(key):
				_streams[key] = []
			_streams[key].append(load("res://assets/sfx/" + file))
	for i: int in VOICES:
		var flat: AudioStreamPlayer = AudioStreamPlayer.new()
		flat.bus = &"Efek"
		add_child(flat)
		_flat.append(flat)
		var spatial: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		spatial.bus = &"Efek"
		spatial.unit_size = 5.0
		spatial.panning_strength = 1.6
		add_child(spatial)
		_spatial.append(spatial)
	_wind = AudioStreamPlayer.new()
	_wind.bus = &"Alam"
	var loop: AudioStreamWAV = _streams["angin_loop"][0]
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_wind.stream = loop
	_wind.volume_db = -7.0
	add_child(_wind)
	_wind.play()


func _add_bus(bus_name: String) -> void:
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)


func play(key: String, volume_db: float = 0.0) -> void:
	var player: AudioStreamPlayer = _flat[_next_flat]
	_next_flat = (_next_flat + 1) % VOICES
	player.stream = _streams[key].pick_random()
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.95, 1.05)
	player.play()


func play_at(key: String, position: Vector3, volume_db: float = 0.0) -> void:
	var player: AudioStreamPlayer3D = _spatial[_next_spatial]
	_next_spatial = (_next_spatial + 1) % VOICES
	player.stream = _streams[key].pick_random()
	player.global_position = position
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.95, 1.05)
	player.play()


## Suara alam hilang sebelum serangan maut, lalu kembali perlahan.
func hush_nature(seconds: float) -> void:
	if _wind_tween:
		_wind_tween.kill()
	_wind.volume_db = -60.0
	_wind_tween = create_tween()
	_wind_tween.tween_interval(seconds)
	_wind_tween.tween_property(_wind, "volume_db", -7.0, 0.5)


func set_muffled(amount: float) -> void:
	_muffle.cutoff_hz = lerpf(20000.0, 1400.0, clampf(amount, 0.0, 1.0))
