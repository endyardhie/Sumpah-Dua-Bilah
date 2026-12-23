class_name Player
extends Node3D
## Kaito: gerak, serangan, tangkis, hindar, dan kamera orang pertama.

enum State { FREE, LIGHT, HEAVY, DODGE, HURT, DOWN }

const START: Vector3 = Vector3(0, 0, 3.4)
const EYE: float = 1.60
const MIN_DISTANCE: float = 1.15
const LUNGE_STOP: float = 1.40
const BUFFER: float = 0.30
const COMBO: Array[Vector2] = [Vector2(-1.0, -0.62), Vector2(1.0, 0.30), Vector2(-0.22, -1.0)]

var stats: PlayerStats
var state: State = State.FREE
var move_input: Vector2 = Vector2.ZERO ## x kanan, y ke belakang (seperti joystick)
var camera: Camera3D = Camera3D.new()
var hands: Hands = Hands.new()

var _cfg: Dictionary = Data.combat["pemain"]
var _duel: Duel
var _t: float = 0.0
var _guard_held: bool = false
var _guard_age: float = -1.0
var _combo: int = 0
var _swing_dir: Vector2 = COMBO[0]
var _landed: bool = false
var _last_base: Vector3
var _last_tip: Vector3
var _dodge_dir: Vector3 = Vector3.BACK
var _buffered: Callable
var _buffer_left: float = 0.0
var _bob: float = 0.0
var _step_mark: int = 0
var _kick: Vector3 = Vector3.ZERO ## guncangan kamera: x angguk, y toleh, z miring
var _kick_speed: Vector3 = Vector3.ZERO
var _fall: float = 0.0
var _pulse: float = 0.0


func _ready() -> void:
	_duel = get_parent()
	add_child(camera)
	camera.fov = 68.0
	camera.near = 0.04
	camera.far = 500.0
	camera.add_child(hands)


func reset() -> void:
	stats = PlayerStats.new(Data.combat, "pendekar")
	state = State.FREE
	position = START
	rotation = Vector3.ZERO
	_t = 0.0
	_guard_held = false
	_guard_age = -1.0
	_combo = 0
	_buffer_left = 0.0
	_kick = Vector3.ZERO
	_kick_speed = Vector3.ZERO
	_fall = 0.0
	move_input = Vector2.ZERO
	hands.set_wear(0)
	hands.sword.material.set_shader_parameter("blood", 0.0)
	Sfx.set_muffled(0.0)
	_place_camera(0.0)


# --- Masukan ---

func light() -> void:
	_request(_start_light)


func heavy(swipe: Vector2) -> void:
	_request(_start_heavy.bind(swipe.normalized()))


func dodge() -> void:
	_request(_start_dodge)


func set_guard(held: bool) -> void:
	_guard_held = held
	if not held:
		_guard_age = -1.0


func is_attacking() -> bool:
	return state == State.LIGHT or state == State.HEAVY


## Masukan yang datang sedikit terlalu cepat disimpan sebentar, tidak dibuang.
func _request(action: Callable) -> void:
	if not action.call():
		_buffered = action
		_buffer_left = BUFFER


func _attack_cfg() -> Dictionary:
	return _cfg["ringan"] if state == State.LIGHT else _cfg["berat"]


func _recovering() -> bool:
	return is_attacking() and _t >= _attack_cfg()["persiapan"] + _attack_cfg()["aktif"]


func _winding_up() -> bool:
	return is_attacking() and _t < _attack_cfg()["persiapan"]


func _start_light() -> bool:
	var chained: bool = state == State.LIGHT and _recovering()
	if not (state == State.FREE or chained):
		return false
	if not stats.spend(_cfg["ringan"]["stamina"]):
		return _too_tired()
	_combo = (_combo + 1) % COMBO.size() if chained else 0
	_begin_attack(State.LIGHT, COMBO[_combo])
	return true


func _start_heavy(swipe: Vector2) -> bool:
	if not (state == State.FREE or _recovering()):
		return false
	if not stats.spend(_cfg["berat"]["stamina"]):
		return _too_tired()
	_begin_attack(State.HEAVY, swipe)
	return true


func _start_dodge() -> bool:
	if not (state == State.FREE or _recovering() or _winding_up()):
		return false
	if not stats.spend(_cfg["hindar"]["stamina"]):
		return _too_tired()
	state = State.DODGE
	_t = 0.0
	_guard_age = -1.0
	var stick: Vector2 = move_input if move_input.length() > 0.25 else Vector2(0, 1)
	_dodge_dir = (basis * Vector3(stick.x, 0, stick.y)).normalized()
	_kick_speed += Vector3(-0.5, 0, -stick.normalized().x * 1.1)
	Sfx.play("kain")
	return true


func _too_tired() -> bool:
	_duel.hud.blink_stamina()
	return true


func _begin_attack(kind: State, dir: Vector2) -> void:
	state = kind
	_swing_dir = dir
	_t = 0.0
	_landed = false
	_guard_age = -1.0


# --- Langkah per tik ---

func step(delta: float) -> void:
	stats.tick(delta)
	_t += delta
	_buffer_left -= delta
	if _buffer_left > 0.0 and _buffered.call():
		_buffer_left = 0.0
	if _guard_held and _guard_age < 0.0 and (state == State.FREE or _winding_up() or _recovering()):
		state = State.FREE
		_guard_age = 0.0
	elif _guard_age >= 0.0:
		_guard_age += delta
	_face_boss(delta)
	match state:
		State.FREE:
			_walk(delta, 0.45 if _guard_age >= 0.0 else 1.0)
			hands.rest(delta, _guard_age >= 0.0, _bob)
		State.LIGHT, State.HEAVY:
			_attack(delta)
		State.DODGE:
			var span: float = _cfg["hindar"]["durasi"]
			var pace: float = 2.0 * (1.0 - _t / span)
			_slide(_dodge_dir * _cfg["hindar"]["jarak"] / span * maxf(pace, 0.0) * delta)
			hands.rest(delta, false, _bob)
			if _t >= span:
				state = State.FREE
		State.HURT:
			hands.rest(delta, false, _bob)
			if _t >= _cfg["terkena"]["durasi"]:
				state = State.FREE
	_feel(delta)


func _walk(delta: float, factor: float) -> void:
	var stick: Vector2 = move_input.limit_length(1.0)
	var speed: float = _cfg["kecepatan_jalan"] * factor * (0.78 if stick.y > 0.3 else 1.0)
	_slide(basis * Vector3(stick.x, 0, stick.y) * speed * delta)
	_bob += stick.length() * factor * delta * 7.5
	if int(_bob / PI) != _step_mark:
		_step_mark = int(_bob / PI)
		Sfx.play("langkah", -12.0)


func _attack(delta: float) -> void:
	var cfg: Dictionary = _attack_cfg()
	var windup: float = cfg["persiapan"]
	var active: float = cfg["aktif"]
	if _t < windup:
		hands.swing(_swing_dir, -1.05, 1.0 - exp(-delta * (26.0 if state == State.LIGHT else 11.0)))
		_last_base = hands.sword.base_point()
		_last_tip = hands.sword.tip_point(_cfg["jangkauan_bilah"])
	elif _t < windup + active + delta:
		if _t - delta < windup:
			Sfx.play("ayun_ringan" if state == State.LIGHT else "ayun_berat", -3.0)
			_kick_speed += Vector3(_swing_dir.y * 0.35, -_swing_dir.x * 0.35, -_swing_dir.x * 0.5) * (1.0 if state == State.LIGHT else 2.0)
		hands.swing(_swing_dir, lerpf(-1.0, 1.0, clampf((_t - windup) / active, 0.0, 1.0)))
		var base: Vector3 = hands.sword.base_point()
		var tip: Vector3 = hands.sword.tip_point(_cfg["jangkauan_bilah"])
		if not _landed:
			var point: Variant = Blade.sweep(_last_base, _last_tip, base, tip, _duel.boss.body_low(), _duel.boss.body_high(), Data.combat["bos"]["radius_tubuh"])
			if point != null:
				_landed = true
				_duel.on_player_strike(point, camera.global_basis * Vector3(_swing_dir.x, _swing_dir.y, 0), cfg)
		_last_base = base
		_last_tip = tip
	elif _t < windup + active + cfg["pemulihan"]:
		if _t > windup + active + cfg["pemulihan"] * 0.4:
			hands.rest(delta, false, _bob)
	else:
		state = State.FREE
	# Melangkah maju saat menebas, berhenti sebelum menabrak lawan.
	if _t < windup + active and _distance() > LUNGE_STOP:
		_slide(-basis.z * minf(cfg["maju"] / (windup + active) * delta, _distance() - LUNGE_STOP))


func _distance() -> float:
	return position.distance_to(_duel.boss.position)


func _slide(offset: Vector3) -> void:
	position = _duel.keep_apart(position + offset, _duel.boss.position, MIN_DISTANCE)


func _face_boss(delta: float) -> void:
	var to_boss: Vector3 = _duel.boss.position - position
	rotation.y = lerp_angle(rotation.y, atan2(-to_boss.x, -to_boss.z), 1.0 - exp(-delta * 9.0))


# --- Terkena serangan ---

func body_low() -> Vector3:
	return position + Vector3(0, 0.35, 0)


func body_high() -> Vector3:
	return position + Vector3(0, _cfg["tinggi_tubuh"] - 0.35, 0)


func take_hit(damage: float, parry: String, dir: Vector3) -> PlayerStats.Result:
	var invulnerable: bool = state == State.DODGE and _t <= _cfg["hindar"]["kebal"]
	var result: PlayerStats.Result = stats.receive(damage, parry, _guard_age, invulnerable)
	var side: float = (basis.inverse() * dir).x
	match result:
		PlayerStats.Result.HIT:
			state = State.HURT
			_t = 0.0
			_guard_age = -1.0
			_kick_speed += Vector3(-1.6, side * 1.5, -side * 2.4) * (0.7 + damage / 30.0)
			hands.jolt(Vector3(side * 0.05, -0.09, 0.06))
			hands.set_wear(0 if stats.hp_ratio() > 0.6 else (1 if stats.hp_ratio() > 0.25 else 2))
		PlayerStats.Result.BLOCKED:
			_kick_speed += Vector3(-0.7, side * 0.6, -side * 1.0)
			hands.jolt(Vector3(side * 0.03, -0.03, 0.09))
		PlayerStats.Result.PERFECT:
			_kick_speed += Vector3(0.5, side * 0.4, -side * 0.8)
			hands.jolt(Vector3(-side * 0.02, 0.03, -0.05))
	return result


func jolt_impact(heavy: bool) -> void:
	hands.jolt(Vector3(0, 0, 0.035 if heavy else 0.02))
	_kick_speed += Vector3(-0.5, 0, 0) * (1.8 if heavy else 0.8)


# --- Rasa: kamera, napas, detak jantung ---

func _feel(delta: float) -> void:
	_kick_speed += (-_kick * 190.0 - _kick_speed * 17.0) * delta
	_kick += _kick_speed * delta
	var low: float = low_health()
	hands.animate(delta, low)
	Sfx.set_muffled(low * 0.55)
	if low > 0.0 and state != State.DOWN:
		_pulse -= delta
		if _pulse <= 0.0:
			_pulse = lerpf(1.05, 0.72, low)
			Sfx.play("jantung", lerpf(-12.0, -3.0, low))
			if low > 0.4:
				Sfx.play("napas", -16.0)
	_place_camera(delta)


## 0 saat HP di atas batas rendah, 1 saat hampir habis.
func low_health() -> float:
	return clampf(1.0 - stats.hp_ratio() / _cfg["hp_rendah"], 0.0, 1.0)


func _place_camera(_delta: float) -> void:
	var shake: Vector3 = _kick if Settings.shake else Vector3.ZERO
	var look: float = atan2(1.22 - EYE, maxf(_distance(), 1.2)) if _duel.boss else 0.0
	var dip: float = 0.10 * sin(clampf(_t / _cfg["hindar"]["durasi"], 0.0, 1.0) * PI) if state == State.DODGE else 0.0
	camera.position = Vector3(0, lerpf(EYE, 0.42, _fall) - dip + sin(_bob * 2.0) * 0.012, 0)
	camera.rotation = Vector3(lerpf(look, -0.30, _fall), 0, _fall * 0.62) + shake


func fall() -> void:
	state = State.DOWN
	_t = 0.0


## Kalah: berlutut lalu pandangan miring ke tanah.
func collapse(delta: float) -> void:
	_t += delta
	var knees: float = smoothstep(0.0, 0.55, _t) * 0.55
	_fall = knees + smoothstep(0.9, 1.7, _t) * 0.45
	hands.rest(delta, false, 0.0)
	hands.jolt(Vector3(0, -0.5, 0.05) * delta * 10.0 * _fall)
	_kick_speed = Vector3.ZERO
	_kick = _kick.lerp(Vector3.ZERO, minf(1.0, delta * 6.0))
	hands.animate(delta, 1.0)
	_place_camera(delta)
