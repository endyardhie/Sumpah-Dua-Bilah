class_name Effects
extends Node3D
## Percikan api, darah, debu, dan noda di lantai. Maksimal 24 noda aktif.

const MAX_STAINS: int = 24

var _sparks: Array[CPUParticles3D] = []
var _blood: Array[CPUParticles3D] = []
var _dust: Array[CPUParticles3D] = []
var _stains: Array[MeshInstance3D] = []
var _next: Dictionary[String, int] = {"spark": 0, "blood": 0, "dust": 0, "stain": 0}
var _flash: OmniLight3D = OmniLight3D.new()


func _ready() -> void:
	for i: int in 4:
		_sparks.append(_emitter(80, 0.38, _glow(Color(1.0, 0.56, 0.20)), Vector2(0.0032, 0.042), true))
		_blood.append(_emitter(90, 0.62, _drop(Color(0.20, 0.006, 0.006)), Vector2(0.006, 0.017), true))
		_dust.append(_emitter(12, 0.7, _puff(), Vector2(0.24, 0.24), false))
	for emitter: CPUParticles3D in _sparks:
		emitter.initial_velocity_min = 0.8
		emitter.initial_velocity_max = 5.5
		emitter.spread = 62.0
	for emitter: CPUParticles3D in _blood:
		emitter.initial_velocity_min = 1.0
		emitter.initial_velocity_max = 4.6
		emitter.spread = 24.0
	for emitter: CPUParticles3D in _dust:
		emitter.initial_velocity_min = 0.2
		emitter.initial_velocity_max = 0.9
		emitter.spread = 80.0
		emitter.gravity = Vector3(0, 0.2, 0)
	var quad: PlaneMesh = PlaneMesh.new()
	quad.size = Vector2.ONE
	var stain: StandardMaterial3D = MeshKit.plain(Color(0.13, 0.006, 0.006), 0.22)
	stain.albedo_texture = load(MeshKit.TEX + "noda.png")
	stain.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i: int in MAX_STAINS:
		var node: MeshInstance3D = MeshKit.node(self, quad, stain)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visible = false
		_stains.append(node)
	_flash.omni_range = 3.5
	_flash.light_energy = 0.0
	_flash.light_color = Color(1.0, 0.8, 0.5)
	add_child(_flash)
	Settings.changed.connect(_on_settings_changed)


func _process(delta: float) -> void:
	_flash.light_energy = maxf(0.0, _flash.light_energy - delta * 26.0)


func _emitter(count: int, life: float, material: Material, size: Vector2, aligned: bool) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	# Percikan memanjang memakai balok tipis supaya terlihat dari semua arah.
	var shape: PrimitiveMesh = MeshKit.box(Vector3(size.x, size.y, size.x)) if aligned else QuadMesh.new()
	if shape is QuadMesh:
		(shape as QuadMesh).size = size
	shape.material = material
	p.mesh = shape
	p.amount = count
	p.lifetime = life
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.96
	p.gravity = Vector3(0, -9.0, 0)
	p.particle_flag_align_y = aligned
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.2
	var shrink: Curve = Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	p.scale_amount_curve = shrink
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func _drop(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = MeshKit.plain(color, 0.25)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _glow(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _drop(color * 1.15)
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


func _puff() -> StandardMaterial3D:
	var m: StandardMaterial3D = _drop(Color(0.55, 0.58, 0.62, 0.22))
	m.albedo_texture = load(MeshKit.TEX + "lembut.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return m


func _burst(pool: Array[CPUParticles3D], key: String, point: Vector3, dir: Vector3) -> CPUParticles3D:
	var p: CPUParticles3D = pool[_next[key]]
	_next[key] = (_next[key] + 1) % pool.size()
	p.global_position = point
	p.direction = dir
	p.restart()
	return p


func sparks(point: Vector3, dir: Vector3, strong: bool) -> void:
	_burst(_sparks, "spark", point, dir + Vector3(0, 0.4, 0))
	if strong:
		_burst(_sparks, "spark", point, -dir + Vector3(0, 0.8, 0))
	_flash.global_position = point
	_flash.light_energy = 5.0 if strong else 2.4


func dust(point: Vector3) -> void:
	_burst(_dust, "dust", point, Vector3.UP)


## Percikan searah tebasan. Mengikuti setelan darah: Penuh, Sedikit, Mati.
func blood(point: Vector3, dir: Vector3, heavy: bool) -> void:
	if Settings.blood == 0:
		dust(point)
		return
	var p: CPUParticles3D = _burst(_blood, "blood", point, dir + Vector3(0, 0.25, 0))
	p.scale_amount_max = (1.5 if heavy else 1.1) * (1.0 if Settings.blood == 2 else 0.6)
	if Settings.blood == 2 or heavy:
		_stain(point + dir * randf_range(0.3, 0.9), randf_range(0.35, 0.7) if heavy else randf_range(0.18, 0.4))


func _stain(at: Vector3, size: float) -> void:
	var i: int = _next["stain"]
	_next["stain"] = (i + 1) % MAX_STAINS
	_stains[i].global_position = Vector3(at.x, 0.006 + i * 0.0004, at.z)
	_stains[i].rotation.y = randf() * TAU
	_stains[i].scale = Vector3(size, 1, size)
	_stains[i].visible = true


func stain_count() -> int:
	return _stains.filter(func(s: MeshInstance3D) -> bool: return s.visible).size()


func reset() -> void:
	for stain: MeshInstance3D in _stains:
		stain.visible = false


func _on_settings_changed() -> void:
	if Settings.blood == 0:
		reset()
