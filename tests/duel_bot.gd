class_name DuelBot
extends RefCounted
## Pemain otomatis untuk tes dan screenshot: hanya memakai masukan yang sama dengan pemain.

var duel: Duel
var parry_lead: float = 0.10
var _hold: float = 0.0


func _init(target: Duel) -> void:
	duel = target


func tick() -> void:
	var player: Player = duel.player
	var boss: Boss = duel.boss
	_hold -= 1.0 / 60.0
	if _hold <= 0.0:
		player.set_guard(false)
	var distance: float = player.global_position.distance_to(boss.global_position)
	player.move_input = Vector2(0, -1) if distance > 2.4 else Vector2.ZERO
	if boss.state == Boss.State.WINDUP:
		if boss.time_to_strike() < parry_lead and _hold <= 0.0:
			if boss.attack_name == "serangan_maut" or boss.attack_name == "tusukan":
				player.move_input = Vector2(1, 0)
				player.dodge()
				_hold = 0.4
			else:
				player.set_guard(true)
				_hold = 0.24
	elif boss.state in [Boss.State.RECOVER, Boss.State.STAGGER] and distance < 3.0:
		if boss.state == Boss.State.STAGGER and boss.stats.stagger_left > 1.0:
			player.heavy(Vector2(1, 0.4))
		else:
			player.light()
