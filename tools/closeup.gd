extends Node
## Potret dekat Oboro dan tangan pemain, untuk memeriksa bentuk dan larangan wajah.
## Jalankan: godot --path . res://tools/closeup.tscn


func _ready() -> void:
	var duel: Duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(duel)
	await get_tree().process_frame
	duel.start_fight()
	for i: int in 110:
		await get_tree().physics_frame
	duel.set_physics_process(false)
	duel.hud.visible = false
	var b: Vector3 = duel.boss.position
	duel.player.visible = false
	var cam: Camera3D = Camera3D.new()
	cam.fov = 40
	add_child(cam)
	cam.make_current()
	for view: Array in [["depan", Vector3(0.3, 1.5, 3.2), 1.0], ["samping", Vector3(3.2, 1.3, 0.6), 1.0], ["belakang", Vector3(-1.4, 1.7, -2.9), 1.0], ["topeng", Vector3(0.12, 1.75, 1.05), 1.62]]:
		cam.look_at_from_position(b + view[1], b + Vector3(0, view[2], 0))
		await get_tree().create_timer(0.1).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://build/shots/dekat_%s.png" % view[0])
	duel.player.visible = true
	duel.boss.visible = false
	cam.fov = 34
	for pose: Array in [["tangan_siaga", false, Vector3(0.16, -0.16, 0.0), Vector3(0.2, -0.26, -0.45)], ["tangan_tangkis", true, Vector3(0.1, 0.0, 0.05), Vector3(0.2, -0.2, -0.44)]]:
		for i: int in 60:
			duel.player.hands.rest(0.02, pose[1], 0.0)
		var frame: Transform3D = duel.player.camera.global_transform
		cam.look_at_from_position(frame * pose[2], frame * pose[3])
		await get_tree().create_timer(0.1).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://build/shots/dekat_%s.png" % pose[0])
	get_tree().quit()
