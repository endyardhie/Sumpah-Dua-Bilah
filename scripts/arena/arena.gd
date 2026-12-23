class_name Arena
extends Node3D
## Halaman kuil batu di puncak gunung, dibangun lewat kode. Diganti aset foto-scan di Fase 3.

const FLOOR_RADIUS: float = 9.0
const HAZE: Color = Color(0.33, 0.405, 0.49)

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _wood: StandardMaterial3D
var _rock: StandardMaterial3D


func _ready() -> void:
	_rng.seed = 2024
	_wood = MeshKit.surface("karang", Color(0.44, 0.36, 0.31), 1.1)
	_rock = MeshKit.surface("karang", Color(1.0, 1.02, 1.05), 0.45)
	_light()
	_ground()
	_hall()
	_gate()
	_lanterns()
	_bamboo()
	_maple()
	_pond()
	_distance()


func _light() -> void:
	var env: Environment = Environment.new()
	var sky: Sky = Sky.new()
	sky.sky_material = MeshKit.shader("sky")
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 1.05
	env.fog_enabled = true
	env.fog_light_color = HAZE
	env.fog_density = 0.016
	env.fog_sky_affect = 0.0
	env.fog_height = -1.0
	env.fog_height_density = 0.06
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var moon: DirectionalLight3D = DirectionalLight3D.new()
	moon.light_color = Color(0.74, 0.84, 1.0)
	moon.light_energy = 1.35
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 24.0
	moon.shadow_blur = 1.6
	add_child(moon)
	moon.look_at_from_position(Vector3(-0.42, 0.62, -0.66) * 20.0, Vector3.ZERO)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.light_color = Color(0.62, 0.72, 0.86)
	fill.light_energy = 0.30
	fill.light_specular = 0.3
	add_child(fill)
	fill.look_at_from_position(Vector3(0.5, 0.45, 0.8) * 20.0, Vector3.ZERO)


func _ground() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2.ZERO)
	st.add_vertex(Vector3.ZERO)
	for i: int in 65:
		var a: float = TAU * i / 64.0
		var p: Vector3 = Vector3(cos(a), 0, sin(a)) * FLOOR_RADIUS
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(p.x, p.z) / 5.2)
		st.add_vertex(p)
	for i: int in 64:
		for index: int in [0, i + 1, i + 2]:
			st.add_index(index)
	st.generate_tangents()
	var stone: StandardMaterial3D = MeshKit.surface("batu", Color(0.92, 0.93, 0.95))
	stone.normal_scale = 1.3
	MeshKit.node(self, st.commit(), stone)
	# Tebing.
	MeshKit.node(self, MeshKit.lathe([Vector4(-22, 27, 27, 0), Vector4(-9, 20, 20, 0), Vector4(-3, 17.6, 17.6, 0), Vector4(-0.9, 16.2, 16.2, 0), Vector4(-0.35, 14.8, 14.8, 0), Vector4(-0.10, 9.0, 9.0, 0)], 56, 0.0), MeshKit.surface("karang", Color(0.62, 0.66, 0.58), 0.35))
	var curb: Array[Transform3D] = []
	for i: int in 52:
		var a: float = TAU * i / 52.0
		var size: Vector3 = Vector3(1.06, _rng.randf_range(0.24, 0.32), _rng.randf_range(0.34, 0.42))
		curb.append(Transform3D(Basis(Vector3.UP, -a + PI / 2 + _rng.randf_range(-0.03, 0.03)) * Basis.from_scale(size), Vector3(cos(a) * 9.12, 0.02, sin(a) * 9.12)))
	_scatter(MeshKit.box(Vector3.ONE), _rock, curb)
	var stones: Array[Transform3D] = []
	for i: int in 46:
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(10.4, 16.4)
		var s: float = _rng.randf_range(0.18, 0.75)
		stones.append(Transform3D(Basis.from_euler(Vector3(_rng.randf(), _rng.randf() * TAU, _rng.randf())) * Basis.from_scale(Vector3(s, s * 0.7, s * 0.85)), Vector3(cos(a) * r, -0.25, sin(a) * r)))
	_scatter(MeshKit.ball(Vector3.ONE), _rock, stones)


func _scatter(mesh: Mesh, material: Material, places: Array[Transform3D], shadow: bool = true, tones: bool = false) -> void:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = tones
	multi.mesh = mesh
	multi.instance_count = places.size()
	for i: int in places.size():
		multi.set_instance_transform(i, places[i])
		if tones:
			var t: float = _rng.randf_range(0.6, 1.25)
			multi.set_instance_color(i, Color(t, t * _rng.randf_range(0.9, 1.1), t))
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _at(x: float, y: float, z: float, turn: Basis = Basis()) -> Transform3D:
	return Transform3D(turn, Vector3(x, y, z))


## Atap kuil melengkung dengan ujung terangkat. levels: x = tinggi, y = setengah lebar, z = setengah dalam.
func _roof(levels: Array[Vector3], lift: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var corners: Array[Vector2] = [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]
	for side: int in 4:
		for k: int in levels.size() - 1:
			for j: int in 10:
				var quad: PackedVector3Array = []
				for c: Vector2i in [Vector2i(k, j), Vector2i(k + 1, j), Vector2i(k + 1, j + 1), Vector2i(k, j + 1)]:
					var u: float = c.y / 10.0
					var flat: Vector2 = corners[side].lerp(corners[(side + 1) % 4], u)
					var level: Vector3 = levels[c.x]
					var up: float = lift * pow(absf(u * 2.0 - 1.0), 3.5) * pow(1.0 - float(c.x) / (levels.size() - 1), 2.0)
					quad.append(Vector3(flat.x * level.y, level.x + up, flat.y * level.z))
				for index: int in [0, 1, 2, 0, 2, 3]:
					st.set_uv(Vector2(quad[index].x, quad[index].y))
					st.add_vertex(quad[index])
	st.generate_normals()
	return st.commit()


func _hall() -> void:
	var z: float = -13.6
	var wood: Array = [
		[MeshKit.box(Vector3(9.4, 0.16, 4.4)), _at(0, 0.62, z)],
		[MeshKit.box(Vector3(8.0, 2.9, 0.12)), _at(0, 2.1, z - 1.3)],
		[MeshKit.box(Vector3(9.0, 0.26, 0.24)), _at(0, 3.45, z + 1.75)],
		[MeshKit.box(Vector3(9.4, 0.16, 0.18)), _at(0, 3.12, z + 1.75)]]
	for i: int in 6:
		wood.append([MeshKit.cylinder(0.15, 0.17, 2.9, 12), _at(-4.1 + i * 1.64, 2.05, z + 1.75)])
	for i: int in 15:
		wood.append([MeshKit.box(Vector3(0.05, 2.5, 0.06)), _at(-3.9 + i * 0.557, 2.0, z - 1.2)])
	MeshKit.node(self, MeshKit.merge(wood), _wood)
	var stone: Array = [[MeshKit.box(Vector3(10.2, 0.6, 5.2)), _at(0, 0.22, z)]]
	for i: int in 3:
		stone.append([MeshKit.box(Vector3(3.2, 0.18, 0.42)), _at(0, 0.45 - i * 0.18, z + 2.75 + i * 0.38)])
	MeshKit.node(self, MeshKit.merge(stone), _rock)
	var tile: StandardMaterial3D = MeshKit.surface("karang", Color(0.42, 0.47, 0.53), 1.4)
	tile.cull_mode = BaseMaterial3D.CULL_DISABLED
	MeshKit.node(self, _roof([Vector3(3.45, 6.3, 3.9), Vector3(3.85, 5.5, 3.1), Vector3(4.5, 4.7, 2.1), Vector3(5.5, 4.1, 0.9), Vector3(6.2, 3.8, 0.12)], 0.75), tile, Vector3(0, 0, z))
	MeshKit.node(self, MeshKit.merge([[MeshKit.box(Vector3(8.1, 0.34, 0.36)), _at(0, 6.3, z)], [MeshKit.box(Vector3(0.42, 0.62, 0.46)), _at(4.0, 6.42, z)], [MeshKit.box(Vector3(0.42, 0.62, 0.46)), _at(-4.0, 6.42, z)]]), tile)


func _gate() -> void:
	var z: float = 11.2
	var parts: Array = [
		[MeshKit.box(Vector3(6.4, 0.30, 0.44)), _at(0, 4.35, z)],
		[MeshKit.box(Vector3(5.2, 0.22, 0.26)), _at(0, 3.55, z)]]
	for x: float in [-2.1, 2.1]:
		parts.append([MeshKit.cylinder(0.17, 0.21, 4.4, 14), _at(x, 2.1, z)])
	MeshKit.node(self, MeshKit.merge(parts), _wood)


func _lanterns() -> void:
	var stone: Array = [
		[MeshKit.cylinder(0.30, 0.36, 0.22, 6), _at(0, 0.11, 0)],
		[MeshKit.cylinder(0.11, 0.14, 0.80, 8), _at(0, 0.60, 0)],
		[MeshKit.cylinder(0.27, 0.16, 0.16, 6), _at(0, 1.06, 0)],
		[MeshKit.cylinder(0.08, 0.42, 0.24, 6), _at(0, 1.60, 0)],
		[MeshKit.ball(Vector3(0.07, 0.10, 0.07)), _at(0, 1.77, 0)]]
	for i: int in 6:
		var a: float = TAU * i / 6.0
		stone.append([MeshKit.box(Vector3(0.05, 0.36, 0.05)), _at(sin(a) * 0.19, 1.31, cos(a) * 0.19)])
	var mesh: ArrayMesh = MeshKit.merge(stone)
	var glow: StandardMaterial3D = MeshKit.plain(Color(0.9, 0.6, 0.3))
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.56, 0.22)
	glow.emission_energy_multiplier = 1.7
	var places: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	for angle: float in [-0.62, 0.62, 2.35, -2.35]:
		var at: Vector3 = Vector3(sin(angle) * 8.35, 0, -cos(angle) * 8.35)
		places.append(Transform3D(Basis(Vector3.UP, angle), at))
		lights.append(Transform3D(Basis(), at + Vector3(0, 1.30, 0)))
		var lamp: OmniLight3D = OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.60, 0.28)
		lamp.light_energy = 1.7
		lamp.omni_range = 4.6
		lamp.position = at * 0.95 + Vector3(0, 1.35, 0)
		add_child(lamp)
	_scatter(mesh, _rock, places)
	_scatter(MeshKit.cylinder(0.145, 0.13, 0.30, 6), glow, lights, false)


func _foliage(texture: String) -> StandardMaterial3D:
	var m: StandardMaterial3D = MeshKit.plain(Color.WHITE, 0.8)
	m.albedo_texture = load(MeshKit.TEX + texture)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.backlight_enabled = true
	m.backlight = Color(0.30, 0.30, 0.30)
	return m


func _bamboo() -> void:
	var stalks: Array[Transform3D] = []
	var leaves: Array[Transform3D] = []
	for i: int in 170:
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var a: float = side * _rng.randf_range(0.80, 2.55)
		if absf(a - 1.05) < 0.30:
			continue # tempat pohon maple
		var r: float = _rng.randf_range(10.6, 15.6)
		var height: float = _rng.randf_range(7.0, 11.5)
		var tilt: Basis = Basis.from_euler(Vector3(_rng.randf_range(-0.10, 0.10), 0, _rng.randf_range(-0.10, 0.10)))
		var foot: Vector3 = Vector3(sin(a) * r, -0.3, -cos(a) * r)
		var girth: float = _rng.randf_range(0.7, 1.2)
		stalks.append(Transform3D(tilt * Basis.from_scale(Vector3(girth, height, girth)), foot + tilt * Vector3(0, height * 0.5, 0)))
		for k: int in 9:
			var up: float = height * _rng.randf_range(0.42, 1.02)
			var s: float = _rng.randf_range(0.9, 1.7)
			leaves.append(Transform3D(Basis.from_euler(Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf() * TAU, _rng.randf_range(-0.4, 0.4))) * s, foot + tilt * Vector3(0, up, 0) + Vector3(_rng.randf_range(-0.6, 0.6), 0, _rng.randf_range(-0.6, 0.6))))
	var stalk: ShaderMaterial = ShaderMaterial.new()
	stalk.shader = load("res://shaders/bamboo.gdshader")
	_scatter(MeshKit.cylinder(0.030, 0.050, 1.0, 7), stalk, stalks, false, true)
	var quad: QuadMesh = QuadMesh.new()
	_scatter(quad, _foliage("daun_bambu.png"), leaves, false, true)


func _maple() -> void:
	var root: Vector3 = Vector3(8.9, -0.25, -5.6)
	var wood: Array = []
	var tips: PackedVector3Array = []
	_branch(root, Vector3(-0.28, 1.0, 0.16).normalized(), 2.0, 0.24, 0, wood, tips)
	MeshKit.node(self, MeshKit.merge(wood), _wood)
	var leaves: Array[Transform3D] = []
	for tip: Vector3 in tips:
		for k: int in 11:
			var offset: Vector3 = Vector3(_rng.randfn(0, 0.55), _rng.randfn(0, 0.26), _rng.randfn(0, 0.55))
			var turn: Basis = Basis.from_euler(Vector3(_rng.randf_range(-1.9, -0.7), _rng.randf() * TAU, 0))
			leaves.append(Transform3D(turn * _rng.randf_range(0.55, 1.0), tip + offset))
	var quad: QuadMesh = QuadMesh.new()
	var leaf: StandardMaterial3D = _foliage("daun_maple.png")
	_scatter(quad, leaf, leaves, true, true)
	# Daun gugur di lantai, lebih banyak di dekat pohon.
	var fallen: Array[Transform3D] = []
	for i: int in 90:
		var spot: Vector3 = Vector3(root.x - absf(_rng.randfn(0, 5.0)), 0, root.z + _rng.randfn(0, 4.0))
		if spot.length() < 8.8:
			fallen.append(Transform3D(Basis.from_euler(Vector3(-PI / 2, _rng.randf() * TAU, 0)) * _rng.randf_range(0.22, 0.42), spot + Vector3(0, 0.012 + i * 0.0002, 0)))
	_scatter(quad, leaf, fallen, false, true)
	var falling: CPUParticles3D = CPUParticles3D.new()
	var small: QuadMesh = QuadMesh.new()
	small.size = Vector2(0.16, 0.16)
	small.material = leaf
	falling.mesh = small
	falling.amount = 22
	falling.lifetime = 9.0
	falling.preprocess = 9.0
	falling.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	falling.emission_box_extents = Vector3(4.5, 0.6, 5.0)
	falling.position = Vector3(4.5, 5.0, -3.0)
	falling.direction = Vector3(-1, -0.3, 0.3)
	falling.spread = 25.0
	falling.initial_velocity_min = 0.4
	falling.initial_velocity_max = 0.9
	falling.gravity = Vector3(-0.05, -0.09, 0.02)
	falling.angle_max = 360.0
	falling.angular_velocity_min = -90.0
	falling.angular_velocity_max = 90.0
	falling.particle_flag_rotate_y = true
	falling.color = Color.WHITE
	add_child(falling)


func _branch(from: Vector3, dir: Vector3, length: float, radius: float, depth: int, wood: Array, tips: PackedVector3Array) -> void:
	var points: PackedVector3Array = [from]
	for i: int in 4:
		dir = (dir + Vector3(_rng.randf_range(-0.22, 0.22), _rng.randf_range(-0.04, 0.12), _rng.randf_range(-0.22, 0.22))).normalized()
		points.append(points[-1] + dir * length / 4.0)
	wood.append([MeshKit.tube(points, radius, radius * 0.62, 8), Transform3D.IDENTITY])
	if depth >= 1:
		tips.append(points[-1])
	if depth == 3:
		tips.append(points[2])
		return
	for i: int in 3:
		var a: float = TAU * (i + _rng.randf_range(-0.2, 0.2)) / 3.0 + depth
		var out: Vector3 = Vector3(cos(a), 0.42 if depth < 2 else 0.12, sin(a))
		_branch(points[-1], (dir * 0.55 + out).normalized(), length * 0.72, radius * 0.58, depth + 1, wood, tips)


func _pond() -> void:
	var at: Vector3 = Vector3(-10.9, -0.10, -4.6)
	var water: StandardMaterial3D = MeshKit.plain(Color(0.02, 0.032, 0.038), 0.06, 0.3)
	MeshKit.node(self, MeshKit.cylinder(1.75, 1.75, 0.04, 32), water, at)
	var rim: Array[Transform3D] = []
	for i: int in 22:
		var a: float = TAU * i / 22.0
		var s: float = _rng.randf_range(0.20, 0.38)
		rim.append(Transform3D(Basis.from_euler(Vector3(_rng.randf(), _rng.randf() * TAU, 0)) * Basis.from_scale(Vector3(s, s * 0.6, s * 0.8)), at + Vector3(cos(a) * 1.8, 0.04, sin(a) * 1.8)))
	_scatter(MeshKit.ball(Vector3.ONE), _rock, rim)


## Punggung gunung berlapis dan lautan kabut.
func _distance() -> void:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = 5
	noise.fractal_octaves = 5
	for layer: int in 4:
		var radius: float = 70.0 + layer * 62.0
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var count: int = 120
		for i: int in count + 1:
			var a: float = TAU * i / count
			var p: Vector2 = Vector2(cos(a), sin(a))
			var ridge: float = noise.get_noise_2d(p.x * 95.0 + layer * 300.0, p.y * 95.0) * 0.5 + 0.5
			var top: float = (7.0 + layer * 15.0) * (0.35 + pow(ridge, 1.7) * 2.1)
			for v: int in 2:
				st.set_uv(Vector2(float(i) / count, v))
				st.set_normal(Vector3(-p.x, 0, -p.y))
				st.add_vertex(Vector3(p.x * radius, -34.0 if v == 0 else top - 9.0, p.y * radius))
		for i: int in count:
			for index: int in [0, 1, 3, 0, 3, 2]:
				st.add_index(i * 2 + index)
		var fade: float = layer / 4.0
		var peak: Color = Color(0.055, 0.085, 0.11).lerp(Color(0.27, 0.34, 0.42), fade)
		MeshKit.node(self, st.commit(), MeshKit.shader("mountain", {"peak": peak, "haze": HAZE})).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mist: Array in [[19.0, -6.5, 3.6, 0.75, 5.0, 0.004], [40.0, -15.0, 7.5, 0.95, 4.0, 0.0025], [105.0, -26.0, 17.0, 0.95, 5.0, 0.0012]]:
		var rings: Array[Vector4] = [Vector4(mist[1], mist[0], mist[0], 0), Vector4(mist[2], mist[0], mist[0], 0)]
		var veil: MeshInstance3D = MeshKit.node(self, MeshKit.lathe(rings, 40), MeshKit.shader("mist", {"tint": Color(0.60, 0.67, 0.74), "density": mist[3], "tile": Vector2(mist[4], 0.8), "speed": mist[5]}))
		veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
