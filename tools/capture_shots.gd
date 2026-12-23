extends Node
## Menyimpan screenshot tiap keadaan penting ke build/shots untuk diperiksa.
## Jalankan: godot --path . res://tools/capture_shots.tscn -- [nama ...]

const OUT: String = "res://build/shots/"

var _duel: Duel
var _only: PackedStringArray = OS.get_cmdline_user_args()


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	seed(3)
	_duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(_duel)
	await _ticks(40)
	await _shot("01_judul")
	_duel.hud._open_settings(_duel.hud._open_title)
	await _ticks(3)
	await _shot("02_setelan")
	_duel.start_fight()
	await _ticks(100)
	_duel.boss._next_attack = 99.0
	await _ticks(20)
	await _shot("03_siaga")
	var n: int = 4
	for attack: String in Moves.STRIKES:
		await _fight()
		_duel.boss._begin(attack)
		for hit: int in Moves.STRIKES[attack].size():
			while _duel.boss.time_to_strike() > 0.09 or _duel.boss.state != Boss.State.WINDUP:
				await _ticks(1)
			await _shot("%02d_%s_%d_siap" % [n, attack, hit + 1])
			while _duel.boss.state == Boss.State.WINDUP:
				await _ticks(1)
			await _ticks(5)
			await _shot("%02d_%s_%d_tebas" % [n, attack, hit + 1])
		n += 1
	for swing: Array in [["ringan", Vector2.ZERO], ["berat", Vector2(1, 0.5)]]:
		await _fight()
		_duel.player.position = _duel.boss.position + Vector3(0, 0, 1.9)
		await _ticks(10)
		if swing[0] == "ringan":
			_duel.player.light()
		else:
			_duel.player.heavy(swing[1])
		while _duel._freeze <= 0.0 and _duel.player.is_attacking():
			await _ticks(1)
		await _ticks(3)
		await _shot("%02d_pemain_%s" % [n, swing[0]])
		n += 1
	await _fight()
	_duel.boss._begin("tebas_silang")
	while _duel.boss.time_to_strike() > 0.02:
		await _ticks(1)
	_duel.player.set_guard(true)
	while _duel._freeze <= 0.0:
		await _ticks(1)
	await _ticks(2)
	await _shot("%02d_tangkis_sempurna" % n)
	_duel.boss.stats.press(200)
	_duel.boss._enter(Boss.State.STAGGER)
	await _ticks(50)
	await _shot("%02d_goyah" % (n + 1))
	_duel.player.stats.hp = 12
	await _ticks(30)
	await _shot("%02d_hp_rendah" % (n + 2))
	_duel.player.stats.hp = 0
	_duel.player.fall()
	_duel._set_phase(Duel.Phase.LOST)
	await _ticks(75)
	await _shot("%02d_kalah_jatuh" % (n + 3))
	await _ticks(70)
	await _shot("%02d_kalah_menu" % (n + 4))
	await _fight()
	_duel.boss.stats.hp = 5
	_duel.player.position = _duel.boss.position + Vector3(0, 0, 1.9)
	await _ticks(5)
	_duel.boss._enter(Boss.State.RECOVER)
	_duel.boss._attack = Data.combat["bos"]["serangan"]["tebas_silang"]
	_duel.player.light()
	await _ticks(140)
	await _shot("%02d_menang" % (n + 5))
	await _ticks(80)
	await _shot("%02d_menang_menu" % (n + 6))
	get_tree().quit()


## Mulai duel dengan Oboro yang tidak menyerang sendiri, supaya adegannya bisa diatur.
func _fight() -> void:
	_duel.start_fight()
	_duel.boss._next_attack = 99.0
	await _ticks(110)


func _ticks(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _shot(title: String) -> void:
	if not _only.is_empty() and not Array(_only).any(func(word: String) -> bool: return word in title):
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + title + ".png")
