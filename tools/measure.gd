extends Node
## Mengukur beban gambar: draw call, segitiga, dan waktu GPU, lalu mematikan bagian satu per satu.
## Jalankan: godot --path . --resolution 1280x720 --disable-vsync res://tools/measure.tscn

var _duel: Duel


func _ready() -> void:
	_duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(_duel)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	_duel.start_fight()
	_duel.boss._next_attack = 999.0
	for i: int in 120:
		await get_tree().process_frame
	await _report("lengkap")
	var env: Environment
	var moon: DirectionalLight3D
	var veils: Array[Node3D] = []
	for node: Node in _duel.arena.get_children():
		if node is WorldEnvironment:
			env = node.environment
		elif node is DirectionalLight3D and node.shadow_enabled:
			moon = node
		elif node is MeshInstance3D and node.material_override is ShaderMaterial and node.material_override.shader.resource_path.ends_with("mist.gdshader"):
			veils.append(node)
	get_viewport().scaling_3d_scale = 0.8
	await _report("skala 0.8")
	get_viewport().scaling_3d_scale = 0.6
	await _report("skala 0.6")
	get_viewport().scaling_3d_scale = 1.0
	_duel.hud.visible = false
	await _report("- hud")
	for veil: Node3D in veils:
		veil.visible = false
	await _report("- kabut")
	for node: Node in _duel.arena.get_children():
		if node is OmniLight3D:
			node.visible = false
	await _report("- lentera")
	moon.shadow_enabled = false
	await _report("- bayangan")
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	await _report("- msaa")
	env.adjustment_enabled = false
	env.fog_enabled = false
	await _report("- koreksi, kabut jarak")
	_duel.boss.visible = false
	_duel.player.visible = false
	await _report("- tokoh")
	_duel.arena.visible = false
	await _report("- arena")
	get_tree().quit()


func _report(label: String) -> void:
	var gpu: float = 0.0
	for i: int in 90:
		await get_tree().process_frame
		if i >= 30:
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	print("%-16s gpu %.2f ms   draw call %d   segitiga %d" % [label, gpu / 60.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
