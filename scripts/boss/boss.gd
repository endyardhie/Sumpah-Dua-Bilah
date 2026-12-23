class_name Boss
extends Node3D
## Oboro: berjalan, memberi tanda, menyerang, membuka celah. Semua angka dari data/combat.json.

enum State { WAIT, WALK, GUARD, WINDUP, ACTIVE, RECOVER, STAGGER, DEAD }

const START: Vector3 = Vector3(0, 0, -3.0)
const MIN_DISTANCE: float = 1.15
const LUNGE_LEAD: float = 0.10
const RED: Color = Color(1.0, 0.035, 0.02)

var stats: BossStats
var state: State = State.WAIT
var attack_name: String = ""
var body: BossBody = BossBody.new()

var _cfg: Dictionary = Data.combat["bos"]
var _duel: Duel
var _picker: AttackPicker
var _attack: Dictionary
var _hit_index: int = 0
var _t: float = 0.0
var _from: Pose = Moves.SHEATHED
var _landed: bool = false
var _dodged: bool = false
var _next_attack: float = 1.0
var _circle: float = 1.0
var _seen: float = 0.0
var _judged: bool = false
var _signalled: bool = false
var _step_mark: int = 0
var _walked: float = 0.0
var _blades: Array[PackedVector3Array] = []
var _glare: OmniLight3D = OmniLight3D.new()


func _ready() -> void:
	_duel = get_parent()
	add_child(body)
	_glare.omni_range = 4.0
	_glare.light_energy = 0.0
	add_child(_glare)


func reset() -> void:
	stats = BossStats.new(Data.combat)
	_picker = AttackPicker.new(_cfg["serangan"])
	position = START
	rotation.y = PI
	_enter(State.WAIT)
	_from = Moves.SHEATHED
	body.pose = Moves.SHEATHED
	body.set_wear(0)
	_glint(Color.WHITE, 0.0)
	for sword: Katana in [body.sword_r, body.sword_l]:
		sword.material.set_shader_parameter("blood", 0.0)
	_next_attack = 1.0
	_seen = 0.0
	body.walk_speed = 0.0
	body.walk_side = 0.0
	body.apply()


func ready_to_fight() -> void:
	_enter(State.WALK)


func _enter(next: State) -> void:
	state = next
	_t = 0.0
	_from = body.pose


func body_low() -> Vector3:
	return position + Vector3(0, 0.35, 0)


func body_high() -> Vector3:
	return position + Vector3(0, _cfg["tinggi_tubuh"] - 0.30, 0)


func _hit() -> Dictionary:
	return _attack["pukulan"][_hit_index]


## Sisa waktu sebelum bilah mulai menyapu. Hanya untuk tes otomatis.
func time_to_strike() -> float:
	return _hit()["persiapan"] - _t


func step(delta: float) -> void:
	stats.tick(delta)
	_t += delta
	body.walk_speed = 0.0
	body.walk_side = 0.0
	match state:
		State.WAIT:
			body.pose = Pose.mix(_from, Moves.SHEATHED, smoothstep(0.0, 0.4, _t))
		State.WALK:
			_walk(delta)
		State.GUARD:
			_face(delta, 6.0)
			body.pose = Pose.mix(_from, Moves.GUARD, smoothstep(0.0, 0.12, _t))
			if _t >= _cfg["menahan_durasi"]:
				_enter(State.WALK)
		State.WINDUP:
			_windup(delta)
		State.ACTIVE:
			_strike(delta)
		State.RECOVER:
			var span: float = _attack["pemulihan"]
			body.pose = Pose.mix(_from, Moves.IDLE, smoothstep(span * 0.45, span, _t))
			_glint(RED, 0.0)
			if _t >= span:
				_enter(State.WALK)
				var gap: Array = _cfg["jeda_antar_serangan"]
				_next_attack = randf_range(gap[0], gap[1])
				_circle = [-1.0, 1.0].pick_random()
		State.STAGGER:
			body.pose = Pose.mix(_from, Moves.STAGGER, smoothstep(0.0, 0.25, _t))
			if stats.stagger_left <= 0.0:
				_enter(State.WALK)
				_next_attack = 0.6
		State.DEAD:
			body.pose = Pose.mix(_from, Moves.KNEEL, smoothstep(0.0, 0.9, _t))
	body.breath = 1.0 + 1.5 * (1.0 - stats.hp_ratio())
	body.animate(delta)
	_footsteps(delta)


func _walk(delta: float) -> void:
	body.pose = Pose.mix(_from, Moves.IDLE, smoothstep(0.0, 0.35, _t))
	_face(delta, 5.0)
	_react(delta)
	if state != State.WALK:
		return
	var distance: float = position.distance_to(_duel.player.position)
	var gap: float = distance - _cfg["jarak_ideal"]
	var forward: float = clampf(gap * 1.6, -0.7, 1.0)
	var side: float = _circle * 0.45 * clampf(1.0 - absf(gap), 0.0, 1.0)
	body.walk_speed = forward * _cfg["kecepatan_jalan"]
	body.walk_side = side * _cfg["kecepatan_jalan"]
	_move((-basis.z * body.walk_speed + basis.x * body.walk_side) * delta)
	_next_attack -= delta
	if _next_attack <= 0.0:
		var pick: String = _picker.pick(distance)
		if pick != "":
			_begin(pick)


## Bereaksi hanya pada tebasan yang sudah terlihat minimal 0,25 detik, tidak pernah pada tombol.
func _react(delta: float) -> void:
	if not _duel.player.is_attacking():
		_seen = 0.0
		_judged = false
		return
	_seen += delta
	if _seen >= _cfg["jeda_reaksi"] and not _judged:
		_judged = true
		if randf() < _cfg["peluang_menahan"]:
			_enter(State.GUARD)


func _begin(pick: String) -> void:
	attack_name = pick
	_attack = _cfg["serangan"][pick]
	_hit_index = 0
	_begin_hit()
	match pick:
		"rangkaian_tiga":
			Sfx.play_at("napas", _mouth(), 2.0)
		"serangan_maut":
			Sfx.play_at("maut", _mouth(), 0.0)
		_:
			Sfx.play_at("kain", _mouth(), -2.0)


func _begin_hit() -> void:
	_enter(State.WINDUP)
	_landed = false
	_dodged = false
	_signalled = false


func _mouth() -> Vector3:
	return position + Vector3(0, 1.5, 0)


func _windup(delta: float) -> void:
	var span: float = _hit()["persiapan"]
	var left: float = span - _t
	if left > _attack["kunci_arah"]:
		_face(delta, 7.0)
	var poses: Array = Moves.STRIKES[attack_name][_hit_index]
	body.pose = Pose.mix(_from, poses[0], smoothstep(0.0, span * 0.62, _t))
	match attack_name:
		"serangan_maut":
			_glint(RED, smoothstep(0.0, span * 0.7, _t) * 1.6)
			if left <= 0.4 and not _signalled:
				_signalled = true
				Sfx.hush_nature(0.4)
		"tusukan":
			_glint(Color(0.9, 0.95, 1.0), exp(-pow((_t - span * 0.55) / 0.10, 2.0)) * 1.6)
			if _t >= span * 0.45 and not _signalled:
				_signalled = true
				Sfx.play_at("kilau", _mouth(), 0.0)
	if left <= LUNGE_LEAD:
		_lunge(delta)
	_blades = _blade_segments()
	if _t >= span:
		state = State.ACTIVE
		_t -= span
		Sfx.play_at("ayun_berat", _mouth(), 0.0)


func _strike(delta: float) -> void:
	var active: float = _hit()["aktif"]
	var poses: Array = Moves.STRIKES[attack_name][_hit_index]
	var k: float = clampf(_t / active, 0.0, 1.0)
	body.pose = Pose.mix(poses[0], poses[1], k * 2.0) if k < 0.5 else Pose.mix(poses[1], poses[2], k * 2.0 - 1.0)
	body.apply()
	_lunge(delta)
	var now: Array[PackedVector3Array] = _blade_segments()
	for i: int in 2:
		if _landed or _dodged or not (int(poses[3]) & (1 << i)):
			continue
		var player: Player = _duel.player
		var point: Variant = Blade.sweep(_blades[i][0], _blades[i][1], now[i][0], now[i][1], player.body_low(), player.body_high(), Data.combat["pemain"]["radius_tubuh"])
		if point != null:
			_contact(point, now[i][1] - _blades[i][1], now[i])
	_blades = now
	# Serangan bisa terputus oleh tangkisan yang membuat goyah.
	if state == State.ACTIVE and _t >= active:
		_hit_index += 1
		if _hit_index < _attack["pukulan"].size():
			_begin_hit()
		else:
			_enter(State.RECOVER)


func _contact(point: Vector3, sweep: Vector3, blade: PackedVector3Array) -> void:
	var result: PlayerStats.Result = _duel.player.take_hit(_hit()["kerusakan"], _attack["tangkis"], sweep.normalized())
	_landed = result != PlayerStats.Result.DODGED
	_dodged = not _landed
	_duel.on_boss_strike(result, point, sweep.normalized(), blade, attack_name)


func _blade_segments() -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	for sword: Katana in [body.sword_r, body.sword_l]:
		out.append(PackedVector3Array([sword.base_point(), sword.tip_point()]))
	return out


func _lunge(delta: float) -> void:
	_move(-basis.z * _attack["maju"] / (_hit()["aktif"] + LUNGE_LEAD) * delta)


func _move(offset: Vector3) -> void:
	position = _duel.keep_apart(position + offset, _duel.player.position, MIN_DISTANCE)


func _face(delta: float, speed: float) -> void:
	var to_player: Vector3 = _duel.player.position - position
	rotation.y = rotate_toward(rotation.y, atan2(-to_player.x, -to_player.z), speed * delta)


func _glint(color: Color, amount: float) -> void:
	body.sword_r.set_glint(color, amount)
	body.sword_l.set_glint(color, amount if attack_name == "serangan_maut" else 0.0)
	_glare.light_color = color
	_glare.light_energy = amount * 1.6
	_glare.position = body.pose.hand_r + body.pose.dir_r * 0.4


func _footsteps(delta: float) -> void:
	_walked += delta * maxf(absf(body.walk_speed), absf(body.walk_side)) * 3.4
	if int(_walked / PI) != _step_mark:
		_step_mark = int(_walked / PI)
		Sfx.play_at("langkah", position, 0.0)


# --- Terkena tebasan pemain ---

## Mengembalikan false kalau tebasan ditahan.
func take_hit(damage: float, posture: float, point: Vector3, dir: Vector3, heavy: bool) -> bool:
	var local: Vector3 = to_local(point)
	var push: Vector3 = basis.inverse() * dir
	if state == State.GUARD:
		_t = minf(_t, 0.15)
		body.flinch("lengan", push, 0.4)
		_press(posture)
		return false
	stats.damage(damage)
	var zone: String = "badan"
	if local.y > 1.42:
		zone = "kepala"
	elif local.y < 0.80:
		zone = "kaki"
	elif absf(local.x) > 0.20:
		zone = "lengan"
	body.flinch(zone, push, 1.0 if heavy else 0.55)
	body.set_wear(0 if stats.hp_ratio() > 0.6 else (1 if stats.hp_ratio() > 0.25 else 2))
	if stats.hp <= 0.0:
		_glint(RED, 0.0)
		_enter(State.DEAD)
	else:
		_press(posture)
	return true


func parried(posture: float, dir: Vector3) -> void:
	body.flinch("lengan", basis.inverse() * -dir, 1.1)
	_move(basis.z * 0.12)
	_press(posture)


func _press(posture: float) -> void:
	if stats.press(posture):
		_glint(RED, 0.0)
		_enter(State.STAGGER)
		_duel.on_boss_stagger()
