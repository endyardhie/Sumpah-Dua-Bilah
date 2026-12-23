extends Node
## Merender poster dan ikon dari bentuk yang sama dengan gamenya.
## Jalankan: godot --rendering-method forward_plus --path . res://tools/render_art.tscn

var _view: SubViewport = SubViewport.new()


func _ready() -> void:
	add_child(_view)
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await _icon()
	await _poster()
	get_tree().quit()


func _save(path: String, wait: int = 30) -> void:
	for i: int in wait:
		await RenderingServer.frame_post_draw
	_view.get_texture().get_image().save_png(path)


func _clear() -> void:
	for child: Node in _view.get_children():
		child.free()


# --- Ikon ---

func _half(side: float, burnt: float) -> CSGPolygon3D:
	var crack: Array[Vector2] = [Vector2(0.02, 0.92), Vector2(-0.10, 0.62), Vector2(0.09, 0.38), Vector2(-0.07, 0.10), Vector2(0.10, -0.16), Vector2(-0.06, -0.46), Vector2(0.05, -0.70), Vector2(-0.02, -0.92)]
	var points: PackedVector2Array = PackedVector2Array(crack)
	for corner: Vector2 in [Vector2(0.56, -0.92), Vector2(0.64, -0.84), Vector2(0.64, 0.84), Vector2(0.56, 0.92)]:
		points.append(Vector2(corner.x * side, corner.y))
	var half: CSGPolygon3D = CSGPolygon3D.new()
	half.polygon = points
	half.depth = 0.16
	half.material = MeshKit.shader("oath_wood", {"burnt": burnt})
	return half


func _icon() -> void:
	_view.size = Vector2i(1024, 1024)
	_view.own_world_3d = true
	_view.transparent_bg = true
	var stage: Node3D = Node3D.new()
	_view.add_child(stage)
	for side: float in [1.0, -1.0]:
		var half: CSGPolygon3D = _half(side, 1.0 if side > 0.0 else 0.0)
		half.position = Vector3(0.062 * side, -0.025 * side, 0)
		half.rotation.z = -0.055 * side
		half.scale = Vector3(0.72, 0.68, 1)
		stage.add_child(half)
		var sword: Katana = Katana.new(0.80, Color(0.10, 0.12, 0.17))
		stage.add_child(sword)
		# Bilah dilebarkan supaya tetap terbaca pada ukuran ikon kecil.
		sword.transform = Transform3D(Basis(Vector3.BACK, 0.76 * side) * Basis(Vector3.UP, 0.0 if side < 0.0 else PI) * Basis.from_scale(Vector3(5.6, 2.75, 3.0)), Vector3(0.68 * side, -0.66, -0.22 - 0.08 * side))
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.75
	camera.position = Vector3(0, 0, 5)
	stage.add_child(camera)
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.66, 0.85)
	env.ambient_light_energy = 0.55
	var sky: Sky = Sky.new()
	sky.sky_material = MeshKit.shader("sky", {"moon_dir": Vector3(-0.3, 0.6, 0.7), "moon_edge": 0.93})
	env.sky = sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = env
	stage.add_child(world)
	for setup: Array in [[Vector3(-3, 4, 5), Color(1.0, 0.94, 0.86), 0.95], [Vector3(4, -1, 2), Color(0.45, 0.62, 1.0), 0.6]]:
		var light: DirectionalLight3D = DirectionalLight3D.new()
		light.light_color = setup[1]
		light.light_energy = setup[2]
		light.shadow_enabled = true
		stage.add_child(light)
		light.look_at_from_position(setup[0], Vector3.ZERO)
	await _save("res://build/ikon_depan.png")
	_clear()
	# Latar: biru malam dengan cahaya bulan di tengah.
	_view.transparent_bg = false
	var back: TextureRect = TextureRect.new()
	var fill: GradientTexture2D = GradientTexture2D.new()
	fill.width = 1024
	fill.height = 1024
	fill.fill = GradientTexture2D.FILL_RADIAL
	fill.fill_from = Vector2(0.5, 0.46)
	fill.fill_to = Vector2(0.5, 1.12)
	fill.gradient = Gradient.new()
	fill.gradient.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	fill.gradient.colors = PackedColorArray([Color(0.44, 0.56, 0.68), Color(0.135, 0.205, 0.29), Color(0.022, 0.037, 0.062)])
	back.texture = fill
	_view.add_child(back)
	await _save("res://build/ikon_latar.png", 4)
	_clear()


# --- Poster ---

func _poster() -> void:
	_view.size = Vector2i(2000, 3000)
	var duel: Duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	_view.add_child(duel)
	await get_tree().process_frame
	duel.set_physics_process(false)
	duel.set_process(false)
	duel.hud.visible = false
	duel.player.visible = false
	var look: float = deg_to_rad(47.0)
	var ahead: Vector3 = Vector3(sin(look), 0, -cos(look))
	var across: Vector3 = Vector3(cos(look), 0, sin(look))
	duel.boss.position = Vector3(0.6, 0, -0.4)
	duel.boss.rotation.y = -look + PI
	var body: BossBody = duel.boss.body
	body.pose = Pose.make(Vector3(0.44, 0.84, -0.16), Vector3(0.40, -0.84, -0.34), Vector3(-0.44, 0.84, -0.16), Vector3(-0.40, -0.84, -0.34), 0.03, 0.0, 0.04, 0.10, 0.10)
	body.set_wear(1)
	body.animate(0.4)
	var camera: Camera3D = Camera3D.new()
	camera.fov = 40.0
	camera.far = 500.0
	duel.add_child(camera)
	camera.look_at_from_position(duel.boss.position - ahead * 5.0 + across * 0.10 + Vector3(0, 0.55, 0), duel.boss.position + Vector3(0, 1.12, 0))
	camera.make_current()
	var moon: Vector3 = (ahead * 1.0 + Vector3(0, 0.300, 0) - across * 0.02).normalized()
	for node: Node in duel.arena.get_children():
		if node is WorldEnvironment:
			var env: Environment = node.environment
			var sky: ShaderMaterial = env.sky.sky_material
			sky.set_shader_parameter("moon_dir", moon)
			sky.set_shader_parameter("moon_edge", 0.9893)
			env.glow_enabled = true
			env.glow_intensity = 0.55
			env.glow_bloom = 0.08
			env.glow_hdr_threshold = 1.05
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = 0.007
			env.volumetric_fog_albedo = Color(0.62, 0.70, 0.80)
			env.volumetric_fog_length = 40.0
			env.ssao_enabled = true
			env.fog_density = 0.010
			env.tonemap_exposure = 0.66
			env.ambient_light_energy = 0.55
			env.adjustment_contrast = 1.22
			env.adjustment_saturation = 1.18
		elif node is MeshInstance3D and (node.transform * node.get_aabb()).get_center().z < -11.0:
			node.visible = false # atap kuil akan menggantung di tepi gambar
		elif node is DirectionalLight3D and node.shadow_enabled:
			node.light_energy = 2.4
			node.look_at_from_position(moon * 20.0 + Vector3(0, 6, 0), Vector3.ZERO)
	# Sapuan cahaya lembut supaya merah maple tidak tenggelam.
	for lamp: Array in [[Vector3(7.0, 3.4, -2.6), Color(1.0, 0.86, 0.80), 5.0, 7.0], [duel.boss.position - ahead * 2.2 - across * 1.8 + Vector3(0, 1.9, 0), Color(0.55, 0.70, 1.0), 0.9, 4.0]]:
		var glow: OmniLight3D = OmniLight3D.new()
		glow.light_color = lamp[1]
		glow.light_energy = lamp[2]
		glow.omni_range = lamp[3]
		duel.add_child(glow)
		glow.position = lamp[0]
	var layer: CanvasLayer = CanvasLayer.new()
	_view.add_child(layer)
	var shade: TextureRect = TextureRect.new()
	var ramp: GradientTexture2D = GradientTexture2D.new()
	ramp.width = 8
	ramp.height = 750
	ramp.fill_to = Vector2(0, 1)
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = PackedFloat32Array([0.0, 0.30, 0.58, 0.80, 1.0])
	ramp.gradient.colors = PackedColorArray([Color(0.01, 0.015, 0.03, 0.72), Color(0.01, 0.015, 0.03, 0.0), Color(0.01, 0.015, 0.03, 0.0), Color(0.01, 0.015, 0.03, 0.72), Color(0.01, 0.015, 0.03, 0.97)])
	shade.texture = ramp
	shade.size = Vector2(2000, 3000)
	layer.add_child(shade)
	_line(layer, "Sumpah", 2170, 300, "NotoSerifDisplay-Bold")
	_line(layer, "Dua Bilah", 2490, 300, "NotoSerifDisplay-Bold")
	_line(layer, "Satu duel. Satu sumpah.", 2862, 70, "NotoSerifDisplay-Regular", 0.82)
	await _save("res://art/poster.png", 60)
	layer.visible = false
	await _save("res://art/poster_tanpa_teks.png", 6)


func _line(layer: CanvasLayer, text: String, y: float, size: int, font: String, alpha: float = 1.0) -> void:
	var label: Label = Label.new()
	label.text = text
	label.position = Vector2(0, y - size * 0.35)
	label.size = Vector2(2000, size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", load("res://assets/fonts/%s.ttf" % font))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(0.93, 0.92, 0.88, alpha))
	layer.add_child(label)
