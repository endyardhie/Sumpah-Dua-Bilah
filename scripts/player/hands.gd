class_name Hands
extends Node3D
## Pedang dan tangan Kaito dilihat dari matanya (anak dari kamera).

const REST_HAND: Vector3 = Vector3(0.215, -0.225, -0.43)
const REST_DIR: Vector3 = Vector3(-0.10, 0.80, -0.58)
const GUARD_HAND: Vector3 = Vector3(0.20, -0.13, -0.44)
const GUARD_DIR: Vector3 = Vector3(-0.90, 0.42, -0.12)
const CENTER: Vector3 = Vector3(0.02, -0.17, -0.40)

var sword: Katana

var _arms: Array[Node3D] = []
var _fists: Array[MeshInstance3D] = []
var _plate: ShaderMaterial
var _hand: Vector3 = REST_HAND
var _dir: Vector3 = REST_DIR
var _edge: Vector3 = Vector3(-0.2, -0.6, -0.8)
var _jolt: Vector3 = Vector3.ZERO
var _time: float = 0.0


func _ready() -> void:
	var glove: StandardMaterial3D = MeshKit.plain(Color(0.060, 0.058, 0.058), 0.78)
	var sleeve: ShaderMaterial = MeshKit.shader("cloth", {"tint": Color(0.10, 0.105, 0.12), "sway": 0.0, "tear": 0.0})
	_plate = MeshKit.shader("plate")
	sword = Katana.new(0.76, Color(0.075, 0.085, 0.11))
	add_child(sword)
	for side: float in [1.0, -1.0]:
		var hand: MeshInstance3D = fist(glove, side, -0.062 if side > 0.0 else -0.190)
		sword.add_child(hand)
		_fists.append(hand)
		var arm: Node3D = Node3D.new()
		add_child(arm)
		MeshKit.node(arm, MeshKit.lathe([Vector4(-0.02, 0.026, 0.026, 0), Vector4(0.03, 0.033, 0.031, 0), Vector4(0.16, 0.047, 0.045, 0), Vector4(0.42, 0.064, 0.064, 0)], 16), sleeve)
		# Pelindung lengan: tiga lempeng baja bertumpuk dan tali pengikat.
		var plates: Array = []
		for k: int in 3:
			var y: float = 0.045 + k * 0.066
			var r: float = 0.040 + k * 0.0072
			plates.append([MeshKit.lathe([Vector4(y, r, r, 0), Vector4(y + 0.004, r + 0.0045, r + 0.0045, 0), Vector4(y + 0.066, r + 0.0075, r + 0.0075, 0), Vector4(y + 0.071, r + 0.003, r + 0.003, 0)], 16, 0.0, PI - 1.3, PI + 1.3), Transform3D.IDENTITY])
		MeshKit.node(arm, MeshKit.merge(plates), _plate)
		var cords: Array = []
		for k: int in 3:
			cords.append([MeshKit.lathe([Vector4(0.074 + k * 0.066, 0.046 + k * 0.007, 0.046 + k * 0.007, 0), Vector4(0.080 + k * 0.066, 0.0495 + k * 0.007, 0.0495 + k * 0.007, 0), Vector4(0.086 + k * 0.066, 0.047 + k * 0.007, 0.047 + k * 0.007, 0)], 16), Transform3D.IDENTITY])
		MeshKit.node(arm, MeshKit.merge(cords), MeshKit.plain(Color(0.09, 0.10, 0.13), 0.95))
		_arms.append(arm)
	for child: Node in find_children("*", "GeometryInstance3D", true, false):
		(child as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_apply()


## Kepalan tangan yang melingkari gagang (sumbu Y), pergelangan ke arah +Z. side: 1 kanan, -1 kiri.
static func fist(material: Material, side: float, y: float) -> MeshInstance3D:
	var parts: Array = []
	for i: int in 4:
		var points: PackedVector3Array = []
		for k: int in 11:
			var a: float = lerpf(0.55, 5.0, k / 10.0)
			var r: float = 0.0262 + 0.0085 * exp(-pow((a - 1.45) / 0.45, 2.0)) + 0.004 * exp(-pow((a - 3.1) / 0.35, 2.0))
			points.append(Vector3(sin(a) * r * side, 0.036 - i * 0.0218 - 0.004 * absf(i - 1.0), cos(a) * r))
		parts.append([MeshKit.tube(points, 0.0122, 0.0098, 10), Transform3D.IDENTITY])
	var thumb: PackedVector3Array = []
	for k: int in 7:
		var a: float = lerpf(-0.35, -2.9, k / 6.0)
		thumb.append(Vector3(sin(a) * 0.0285 * side, 0.030 + 0.016 * sin(k * 0.5), cos(a) * 0.0285))
	parts.append([MeshKit.tube(thumb, 0.0150, 0.0112, 10), Transform3D.IDENTITY])
	parts.append([MeshKit.ball(Vector3(0.031, 0.049, 0.024)), Transform3D(Basis(Vector3.UP, 0.35 * side), Vector3(0.009 * side, 0.0, 0.034))])
	parts.append([MeshKit.tube(PackedVector3Array([Vector3(0.004 * side, -0.004, 0.040), Vector3(0, -0.010, 0.066), Vector3(0, -0.014, 0.092)]), 0.033, 0.029, 12), Transform3D.IDENTITY])
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = MeshKit.merge(parts)
	node.material_override = material
	node.position.y = y
	return node


func set_wear(level: int) -> void:
	_plate.set_shader_parameter("scratch", 0.15 + 0.4 * level)


## Dorongan singkat pada pedang saat bilah beradu atau mengenai tubuh.
func jolt(offset: Vector3) -> void:
	_jolt += offset


## s: -1 ancang-ancang penuh, 0 tepat di depan, 1 akhir ayunan. dir: arah tebasan di layar (y ke atas).
func swing(dir: Vector2, s: float, blend: float = 1.0) -> void:
	var d: Vector3 = Vector3(dir.x, dir.y, 0).normalized()
	var angle: float = s * 1.35
	var blade_dir: Vector3 = d * sin(angle) + Vector3.FORWARD * cos(angle)
	var hand: Vector3 = CENTER + d * s * 0.20 + Vector3.FORWARD * 0.20 * (1.0 - s * s)
	_edge = _edge.lerp(d * cos(angle) + Vector3.BACK * sin(angle), blend)
	_hand = _hand.lerp(hand, blend)
	_dir = _dir.lerp(blade_dir, blend).normalized()
	_apply()


func rest(delta: float, guarding: bool, bob: float) -> void:
	var k: float = 1.0 - exp(-delta * (30.0 if guarding else 11.0))
	var target: Vector3 = GUARD_HAND if guarding else REST_HAND + Vector3(sin(bob) * 0.008, -absf(cos(bob)) * 0.009, 0)
	_hand = _hand.lerp(target, k)
	_dir = _dir.lerp(GUARD_DIR if guarding else REST_DIR, k).normalized()
	_edge = _edge.lerp(Vector3(0, 0.3, -1.0) if guarding else Vector3(-0.1, -0.65, -0.75), k)
	_apply()


## Napas dan gemetar; makin rendah HP makin gemetar.
func animate(delta: float, fear: float) -> void:
	_time += delta
	_jolt = _jolt.lerp(Vector3.ZERO, 1.0 - exp(-delta * 14.0))
	var breath: float = sin(_time * lerpf(1.6, 3.4, fear)) * lerpf(0.0035, 0.008, fear)
	var tremble: Vector3 = Vector3(sin(_time * 41.0), sin(_time * 37.0 + 1.0), 0) * 0.0032 * fear
	position = Vector3(0, breath, 0) + tremble + _jolt


func _apply() -> void:
	sword.transform = Transform3D(MeshKit.basis_along(_dir, _edge), _hand)
	for i: int in 2:
		var side: float = 1.0 if i == 0 else -1.0
		var elbow: Vector3 = Vector3(0.34 * side + _hand.x * 0.35, -0.46 + _hand.y * 0.25, -0.02)
		# Putar kepalan mengelilingi gagang supaya pergelangan mengarah ke siku.
		var local: Vector3 = sword.transform.affine_inverse() * elbow
		_fists[i].rotation.y = atan2(local.x, local.z)
		var wrist: Vector3 = sword.transform * _fists[i].transform * Vector3(0, -0.012, 0.080)
		_arms[i].transform = Transform3D(MeshKit.basis_along(elbow - wrist, Vector3(1, 0.2, 0)), wrist)
