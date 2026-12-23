class_name BossBody
extends Node3D
## Tubuh sementara Oboro: jubah, tudung, topeng polos retak, dua bilah. Tangan dan kaki memakai IK dua ruas.
## Diganti model asli di Fase 3; hanya pose, bilah, dan fungsi publik di sini yang dipakai kode lain.

const UPPER_ARM: float = 0.30
const FOREARM: float = 0.29
const THIGH: float = 0.46
const SHIN: float = 0.46
const HIP: float = 0.93

var pose: Pose = Moves.SHEATHED
var sword_r: Katana
var sword_l: Katana
var walk_speed: float = 0.0
var walk_side: float = 0.0
var breath: float = 1.0

var _cloth: Array[ShaderMaterial] = []
var _mask: ShaderMaterial
var _torso: Node3D = Node3D.new()
var _head: Node3D = Node3D.new()
var _skirt: Node3D = Node3D.new()
var _limbs: Dictionary[String, MeshInstance3D] = {}
var _kick: Vector3 = Vector3.ZERO ## dorongan kena: x = angguk, y = putar, z = miring
var _kick_speed: Vector3 = Vector3.ZERO
var _head_kick: float = 0.0
var _buckle: float = 0.0
var _arm_kick: float = 0.0
var _time: float = 0.0
var _stride: float = 0.0


func _ready() -> void:
	var robe: ShaderMaterial = _cloth_material(Color(0.17, 0.175, 0.19), 0.035, 0.22)
	var inner: ShaderMaterial = _cloth_material(Color(0.24, 0.24, 0.25), 0.0, 0.0)
	var cape: ShaderMaterial = _cloth_material(Color(0.125, 0.13, 0.145), 0.075, 0.42)
	var skirt: ShaderMaterial = _cloth_material(Color(0.135, 0.14, 0.155), 0.05, 0.34)
	skirt.set_shader_parameter("slit", 0.10)
	var wrap: StandardMaterial3D = MeshKit.plain(Color(0.17, 0.165, 0.16), 0.95)
	var leather: StandardMaterial3D = MeshKit.plain(Color(0.055, 0.052, 0.05), 0.6)
	var dark: StandardMaterial3D = MeshKit.plain(Color(0.004, 0.004, 0.005), 1.0)
	_mask = MeshKit.shader("mask")

	for part: Node3D in [_torso, _skirt]:
		add_child(part)
	_torso.add_child(_head)
	# Badan: dari pinggang ke leher.
	MeshKit.node(_torso, MeshKit.lathe([Vector4(-0.06, 0.165, 0.125, 0), Vector4(0.08, 0.160, 0.120, 0), Vector4(0.24, 0.195, 0.140, 0), Vector4(0.38, 0.222, 0.142, 0.01), Vector4(0.47, 0.205, 0.120, 0.015), Vector4(0.53, 0.110, 0.090, 0.01), Vector4(0.58, 0.066, 0.066, 0)], 24), inner)
	# Lapisan jubah bersilang di dada.
	for k: int in 2:
		var g: float = 0.006 * k
		var from: float = PI - 0.35 if k == 1 else 0.0
		MeshKit.node(_torso, MeshKit.lathe([Vector4(-0.02, 0.180 + g, 0.140 + g, 0), Vector4(0.10, 0.176 + g, 0.136 + g, 0), Vector4(0.25, 0.208 + g, 0.153 + g, 0), Vector4(0.38, 0.234 + g, 0.155 + g, 0.01), Vector4(0.48, 0.212 + g, 0.132 + g, 0.015), Vector4(0.54, 0.118 + g, 0.100 + g, 0.01)], 18, 0.0, from, from + PI + 0.35), robe)
	# Sabuk tali.
	MeshKit.node(_torso, MeshKit.lathe([Vector4(-0.045, 0.186, 0.146, 0), Vector4(-0.02, 0.197, 0.157, 0), Vector4(0.01, 0.190, 0.150, 0), Vector4(0.035, 0.196, 0.156, 0), Vector4(0.06, 0.184, 0.144, 0)], 24), wrap)
	# Mantel pendek, jubah belakang panjang, syal leher.
	MeshKit.node(_torso, MeshKit.lathe([Vector4(0.17, 0.335, 0.250, 0.03), Vector4(0.28, 0.312, 0.225, 0.025), Vector4(0.40, 0.268, 0.180, 0.02), Vector4(0.49, 0.190, 0.140, 0.015), Vector4(0.56, 0.105, 0.110, 0.01)], 30, 0.05), cape)
	MeshKit.node(_torso, MeshKit.lathe([Vector4(-0.66, 0.36, 0.40, 0.10), Vector4(-0.45, 0.33, 0.35, 0.09), Vector4(-0.20, 0.29, 0.28, 0.06), Vector4(0.10, 0.26, 0.215, 0.03), Vector4(0.36, 0.235, 0.165, 0.02), Vector4(0.50, 0.16, 0.130, 0.01)], 26, 0.09, -1.35, 1.35), cape)
	MeshKit.node(_torso, MeshKit.lathe([Vector4(0.49, 0.135, 0.135, 0), Vector4(0.53, 0.140, 0.142, -0.005), Vector4(0.58, 0.112, 0.118, -0.005), Vector4(0.62, 0.090, 0.095, 0)], 20), robe)
	# Kepala: tudung dengan bukaan di depan, topeng polos, bayangan gelap di belakangnya.
	_head.position = Vector3(0, 0.60, -0.015)
	var hood: MeshInstance3D = MeshKit.node(_head, MeshKit.lathe([Vector4(-0.21, 0.012, 0.012, 0.02), Vector4(-0.17, 0.070, 0.085, 0.075), Vector4(-0.09, 0.122, 0.150, 0.085), Vector4(0.0, 0.140, 0.176, 0.090), Vector4(0.07, 0.138, 0.182, 0.092), Vector4(0.125, 0.122, 0.168, 0.090), Vector4(0.145, 0.106, 0.150, 0.088)], 26), _cloth_material(Color(0.135, 0.14, 0.155), 0.0, 0.0))
	hood.rotation.x = -PI / 2
	MeshKit.node(_head, MeshKit.ball(Vector3(0.108, 0.150, 0.09)), dark, Vector3(0, 0.09, -0.02))
	MeshKit.node(_head, MeshKit.ball(Vector3(0.088, 0.128, 0.085)), _mask, Vector3(0, 0.085, -0.062))
	# Sarung pedang di pinggang.
	for side: float in [1.0, -1.0]:
		var sheath: MeshInstance3D = MeshKit.node(_torso, MeshKit.cylinder(0.017, 0.013, 0.66, 8), leather, Vector3(0.20 * side, -0.12, 0.20))
		sheath.rotation = Vector3(-1.05, 0.0, 0.16 * side)
	# Rok jubah.
	MeshKit.node(_skirt, MeshKit.lathe([Vector4(-0.74, 0.335, 0.315, 0.02), Vector4(-0.55, 0.300, 0.275, 0.01), Vector4(-0.32, 0.250, 0.215, 0), Vector4(-0.12, 0.202, 0.165, 0), Vector4(0.02, 0.178, 0.138, 0)], 32, 0.07), skirt)
	for side: String in ["r", "l"]:
		_limb("lengan_atas_" + side, UPPER_ARM, 0.072, 0.066, robe)
		var sleeve: Array[Vector4] = [Vector4(FOREARM * 0.80, 0.098, 0.098, 0.02), Vector4(FOREARM * 0.45, 0.080, 0.080, 0.01), Vector4(-0.01, 0.066, 0.066, 0)]
		_limbs["lengan_baju_" + side] = MeshKit.node(self, MeshKit.lathe(sleeve, 16, 0.03), robe)
		_limb("lengan_" + side, FOREARM, 0.046, 0.034, wrap)
		_limb("paha_" + side, THIGH, 0.105, 0.082, robe)
		_limb("betis_" + side, SHIN, 0.070, 0.044, wrap)
		_limbs["kaki_" + side] = MeshKit.node(self, MeshKit.merge([
			[MeshKit.ball(Vector3(0.050, 0.042, 0.125)), Transform3D(Basis(), Vector3(0, 0.036, -0.055))]]), leather)
	sword_r = Katana.new(0.80, Color(0.06, 0.06, 0.065))
	sword_l = Katana.new(0.74, Color(0.06, 0.06, 0.065))
	add_child(sword_r)
	add_child(sword_l)
	for sword: Katana in [sword_r, sword_l]:
		sword.add_child(Hands.fist(leather, 1.0 if sword == sword_r else -1.0, -0.075))
	apply()


func _cloth_material(tint: Color, sway: float, tear: float) -> ShaderMaterial:
	var material: ShaderMaterial = MeshKit.shader("cloth", {"tint": tint, "sway": sway, "tear": tear})
	material.set_meta("tear", tear)
	_cloth.append(material)
	return material


func _limb(key: String, length: float, r0: float, r1: float, material: Material) -> void:
	var rings: Array[Vector4] = [Vector4(-r0 * 0.6, r0 * 0.5, r0 * 0.5, 0), Vector4(0, r0, r0, 0), Vector4(length * 0.35, lerpf(r0, r1, 0.2) * 1.03, lerpf(r0, r1, 0.2) * 1.03, 0), Vector4(length, r1, r1, 0), Vector4(length + r1 * 0.6, r1 * 0.5, r1 * 0.5, 0)]
	_limbs[key] = MeshKit.node(self, MeshKit.lathe(rings, 12), material)


## Luka bertahap: 0 utuh, 1 setelah HP 60%, 2 setelah HP 25%.
func set_wear(level: int) -> void:
	for material: ShaderMaterial in _cloth:
		var base: float = material.get_meta("tear")
		material.set_shader_parameter("tear", base + (0.13 * level if base > 0.0 else 0.0))
	_mask.set_shader_parameter("crack", 0.35 + 0.3 * level)


## Reaksi kena berbeda untuk tiap bagian tubuh. dir: arah tebasan di ruang tubuh.
func flinch(zone: String, dir: Vector3, power: float) -> void:
	match zone:
		"kepala":
			_head_kick = 0.75 * power
			_kick_speed += Vector3(-3.5, dir.x * 5.0, dir.x * 3.0) * power
		"lengan":
			_arm_kick = 0.20 * power
			_kick_speed += Vector3(-1.0, dir.x * 9.0, 0) * power
		"kaki":
			_buckle = 0.16 * power
			_kick_speed += Vector3(3.0, dir.x * 2.0, dir.x * 4.0) * power
		_:
			_kick_speed += Vector3(4.5 if dir.y < 0.0 else -4.5, dir.x * 5.0, dir.x * 2.5) * power


func animate(delta: float) -> void:
	_time += delta
	_kick_speed += (-_kick * 130.0 - _kick_speed * 13.0) * delta
	_kick += _kick_speed * delta
	_head_kick = lerpf(_head_kick, 0.0, minf(1.0, delta * 7.0))
	_buckle = lerpf(_buckle, 0.0, minf(1.0, delta * 5.0))
	_arm_kick = lerpf(_arm_kick, 0.0, minf(1.0, delta * 7.0))
	_stride += delta * maxf(absf(walk_speed), absf(walk_side)) * 3.4
	apply()


func apply() -> void:
	var inhale: float = sin(_time * 1.7) * breath
	var moving: float = clampf(maxf(absf(walk_speed), absf(walk_side)) / 1.5, 0.0, 1.0)
	var hip: Vector3 = Vector3(0, HIP - pose.crouch - _buckle - 0.02 * moving * absf(sin(_stride)), -pose.lean * 0.10)
	_torso.transform = Transform3D(Basis.from_euler(Vector3(-pose.lean + _kick.x * 0.5 - inhale * 0.008, -pose.twist + _kick.y * 0.5, _kick.z * 0.4)), hip + Vector3(0, 0.04, 0))
	_head.rotation = Vector3(pose.lean * 0.7 - pose.nod - 0.06 + _head_kick, pose.twist * 0.85, _kick.z * 0.5)
	_skirt.transform = Transform3D(Basis.from_euler(Vector3(-pose.lean * 0.25, -pose.twist * 0.35, 0)), hip)
	var drift: Vector3 = Vector3(0, inhale * 0.010, 0)
	_arm("r", 1.0, pose.hand_r + drift + Vector3(0.6, 0.5, 0.8) * _arm_kick, pose.dir_r, sword_r)
	_arm("l", -1.0, pose.hand_l + drift, pose.dir_l, sword_l)
	_leg("r", 1.0, hip, moving, 0.0)
	_leg("l", -1.0, hip, moving, PI)


func _arm(side: String, x: float, hand: Vector3, dir: Vector3, sword: Katana) -> void:
	var shoulder: Vector3 = _torso.transform * Vector3(0.205 * x, 0.42, 0.01)
	var reach: Vector3 = (hand - shoulder).limit_length(UPPER_ARM + FOREARM - 0.01)
	hand = shoulder + reach
	var elbow: Vector3 = _joint(shoulder, hand, UPPER_ARM, FOREARM, Vector3(0.75 * x, -0.85, 0.45))
	MeshKit.aim(_limbs["lengan_atas_" + side], shoulder, elbow)
	MeshKit.aim(_limbs["lengan_" + side], elbow, hand)
	MeshKit.aim(_limbs["lengan_baju_" + side], elbow, hand, Vector3.DOWN)
	# Mata pedang menghadap arah serangan (depan-bawah).
	var grip: Basis = MeshKit.basis_along(dir, Vector3(-0.35 * x, -0.75, -0.55))
	sword.transform = Transform3D(grip, hand + grip.y * 0.075)
	var to_elbow: Vector3 = sword.transform.affine_inverse() * elbow
	sword.get_child(-1).rotation.y = atan2(to_elbow.x, to_elbow.z)


func _leg(side: String, x: float, hip: Vector3, moving: float, phase: float) -> void:
	var swing: float = sin(_stride + phase)
	var foot: Vector3 = Vector3(0.13 * x + pose.crouch * 0.12 * x, 0.045, -pose.stance * x - 0.02)
	foot += Vector3(walk_side * 0.12, 0, -walk_speed * 0.15) * swing * moving
	foot.y += maxf(0.0, cos(_stride + phase)) * 0.09 * moving
	var top: Vector3 = hip + Vector3(0.095 * x, -0.02, 0)
	var ankle: Vector3 = foot + Vector3(0, 0.05, 0.02)
	ankle = top + (ankle - top).limit_length(THIGH + SHIN - 0.01)
	var knee: Vector3 = _joint(top, ankle, THIGH, SHIN, Vector3(0.25 * x, 0.1, -1.0))
	MeshKit.aim(_limbs["paha_" + side], top, knee)
	MeshKit.aim(_limbs["betis_" + side], knee, ankle)
	_limbs["kaki_" + side].transform = Transform3D(Basis(Vector3.UP, -0.22 * x), Vector3(ankle.x, maxf(ankle.y - 0.05, 0.0), ankle.z))


static func _joint(a: Vector3, b: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var axis: Vector3 = b - a
	var d: float = clampf(axis.length(), 0.05, l1 + l2 - 0.001)
	axis = axis.normalized()
	var along: float = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var out: Vector3 = (pole - axis * pole.dot(axis)).normalized()
	return a + axis * along + out * sqrt(maxf(0.0, l1 * l1 - along * along))
