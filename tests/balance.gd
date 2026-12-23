extends Node
## Mengukur keseimbangan dengan pemain tiruan. Bukan tes lulus/gagal, hanya angka untuk menyetel combat.json.
## Jalankan: godot --headless --fixed-fps 60 --path . res://tests/balance.tscn

const ROUNDS: int = 25


func _ready() -> void:
	var duel: Duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(duel)
	await get_tree().process_frame
	for style: String in ["pemula", "terbiasa", "mahir", "asal_pencet", "tahan_tangkis"]:
		var wins: int = 0
		var time: float = 0.0
		var win_time: float = 0.0
		var perfect: int = 0
		var left: float = 0.0
		var hits: Dictionary[String, int] = {}
		for i: int in ROUNDS:
			await _play(duel, style)
			time += duel.duel_time
			perfect += duel.player.stats.perfect_count
			left += duel.boss.stats.hp_ratio()
			for key: String in duel.hits_taken:
				hits[key] = hits.get(key, 0) + duel.hits_taken[key]
			if duel.phase == Duel.Phase.WON:
				wins += 1
				win_time += duel.duel_time
		print("%-14s menang %d%%  rata-rata %.0f d (saat menang %.0f d)  tangkis sempurna %.1f  sisa HP bos %.0f%%  kena %s" % [style, wins * 100 / ROUNDS, time / ROUNDS, win_time / maxi(wins, 1), float(perfect) / ROUNDS, left * 100.0 / ROUNDS, hits])
	get_tree().quit()


func _play(duel: Duel, style: String) -> void:
	duel.start_fight()
	var error: float = {"pemula": 0.16, "terbiasa": 0.10, "mahir": 0.055}.get(style, 0.0)
	var miss: float = {"pemula": 0.30, "terbiasa": 0.12, "mahir": 0.04}.get(style, 0.0)
	var delay: float = {"pemula": 0.45, "terbiasa": 0.32, "mahir": 0.24}.get(style, 0.0)
	var lead: float = 0.0
	var skip: bool = false
	var acted: bool = true
	var seen: float = 0.0
	var release: float = 0.0
	var last: int = -1
	while duel.phase in [Duel.Phase.READY, Duel.Phase.FIGHT]:
		var player: Player = duel.player
		var boss: Boss = duel.boss
		var distance: float = player.position.distance_to(boss.position)
		player.move_input = Vector2(0, -1) if distance > 2.4 else Vector2.ZERO
		if style == "asal_pencet":
			player.light()
		elif style == "tahan_tangkis":
			player.set_guard(boss.state not in [Boss.State.RECOVER, Boss.State.STAGGER])
			if boss.state in [Boss.State.RECOVER, Boss.State.STAGGER]:
				player.light()
		else:
			release -= 1.0 / 60.0
			if release <= 0.0:
				player.set_guard(false)
			var stage: int = boss.state * 10 + boss._hit_index
			if stage != last:
				last = stage
				seen = 0.0
				if boss.state == Boss.State.WINDUP:
					lead = maxf(0.0, randfn(0.08, error))
					skip = randf() < miss
					acted = false
			seen += 1.0 / 60.0
			var due: bool = boss.state == Boss.State.WINDUP and boss.time_to_strike() <= lead
			if not acted and not skip and (due or boss.state == Boss.State.ACTIVE):
				acted = true
				if boss.attack_name in ["serangan_maut", "tusukan"]:
					player.move_input = Vector2(1, 0)
					player.dodge()
				else:
					player.set_guard(true)
					release = 0.26
			elif boss.state in [Boss.State.RECOVER, Boss.State.STAGGER] and seen > delay and distance < 2.9 and player.stats.stamina > 30:
				player.light()
			elif boss.state == Boss.State.WALK and distance < 2.6 and player.stats.stamina > 60 and randf() < 0.012:
				player.light()
		await get_tree().physics_frame
