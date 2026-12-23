extends Node
## Tes otomatis. Jalankan: godot --headless --fixed-fps 60 --path . res://tests/run_tests.tscn

var _failed: int = 0
var _count: int = 0
var _cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat.json"))


func _check(ok: bool, label: String) -> void:
	_count += 1
	if not ok:
		_failed += 1
	print(("  ok    " if ok else "  GAGAL ") + label)


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.001


func _ready() -> void:
	_player_rules()
	_boss_rules()
	_fairness()
	_blade_path()
	_dialogue()
	# Galat skrip menghentikan fungsi tanpa suara, jadi duel harus melapor sendiri bahwa ia tuntas.
	_check(await _full_duel() == true, "tes duel berjalan sampai selesai")
	print("%d tes, %d gagal" % [_count, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _player_rules() -> void:
	print("Pemain")
	for difficulty: String in ["murid", "pendekar", "guru"]:
		var w: float = _cfg["kesulitan"][difficulty]["jendela_tangkis"]
		var p: PlayerStats = PlayerStats.new(_cfg, difficulty)
		_check(p.receive(14, "biasa", w - 0.01, false) == PlayerStats.Result.PERFECT and p.hp == 100 and p.stamina == 100,
			"tangkis sempurna di dalam jendela %s: tanpa luka, tanpa stamina" % difficulty)
		_check(p.receive(10, "biasa", w + 0.01, false) == PlayerStats.Result.BLOCKED and _near(p.hp, 98) and _near(p.stamina, 85),
			"terlambat sedikit (%s): tangkis biasa, 20%% tembus, 15 stamina" % difficulty)
	var q: PlayerStats = PlayerStats.new(_cfg, "pendekar")
	_check(q.receive(38, "tidak", 0.01, false) == PlayerStats.Result.HIT and _near(q.hp, 62), "serangan maut tidak bisa ditangkis")
	_check(q.receive(38, "tidak", -1.0, true) == PlayerStats.Result.DODGED and _near(q.hp, 62), "serangan maut bisa dihindari")
	_check(q.receive(22, "sempurna", 0.5, false) == PlayerStats.Result.HIT and _near(q.hp, 40), "tusukan menembus tangkis biasa")
	q.stamina = 5
	_check(q.receive(10, "biasa", 1.0, false) == PlayerStats.Result.HIT and _near(q.hp, 30), "stamina habis: tangkisan jebol")
	_check(not q.spend(10), "tidak bisa menyerang tanpa stamina")
	q.tick(0.5)
	_check(_near(q.stamina, 5), "stamina belum pulih sebelum 0,6 detik")
	q.tick(0.5)
	_check(_near(q.stamina, 16), "stamina pulih 22 per detik")
	q.receive(999, "biasa", -1.0, false)
	_check(q.hp == 0, "HP tidak pernah di bawah nol")


func _boss_rules() -> void:
	print("Oboro")
	var b: BossStats = BossStats.new(_cfg)
	_check(_near(b.damage(10), 10) and _near(b.hp, 590), "tebasan ringan 10")
	for i: int in 4:
		b.press(20)
	_check(_near(b.posture, 80) and b.stagger_left == 0, "4 tangkis sempurna belum membuat goyah")
	b.tick(1.9)
	_check(_near(b.posture, 80), "keseimbangan belum pulih sebelum 2 detik")
	b.tick(1.0)
	_check(_near(b.posture, 75), "keseimbangan pulih 5 per detik")
	_check(b.press(25) and _near(b.stagger_left, 3.0), "keseimbangan penuh: goyah 3 detik")
	_check(_near(b.damage(10), 15), "saat goyah kerusakan 1,5x")
	_check(not b.press(100), "goyah tidak bisa diperpanjang")
	b.tick(3.1)
	_check(b.stagger_left == 0 and _near(b.damage(10), 10), "setelah goyah kembali normal")


func _fairness() -> void:
	print("Aturan keadilan")
	var boss: Dictionary = _cfg["bos"]
	_check(boss["jeda_reaksi"] >= 0.25, "jeda reaksi bos minimal 0,25 detik")
	for key: String in boss["serangan"]:
		var attack: Dictionary = boss["serangan"][key]
		var total: float = 0.0
		for hit: Dictionary in attack["pukulan"]:
			total += hit["kerusakan"]
			_check(hit["persiapan"] > attack["kunci_arah"], "%s: ada tanda sebelum arah terkunci" % key)
		_check(total < _cfg["pemain"]["hp"], "%s: tidak mematikan dari HP penuh (%d)" % [key, total])
		_check(attack["pemulihan"] >= boss["celah_minimal"] and boss["celah_minimal"] >= 0.8, "%s: celah minimal 0,8 detik" % key)
	var picker: AttackPicker = AttackPicker.new(boss["serangan"])
	var seen: Dictionary = {}
	var repeated: bool = false
	var before: String = ""
	for i: int in 4000:
		var now: String = picker.pick(2.3)
		repeated = repeated or (now == AttackPicker.LETHAL and before == AttackPicker.LETHAL)
		seen[now] = true
		before = now
	_check(not repeated, "serangan maut tidak dua kali berturut-turut (4000 undian)")
	_check(seen.size() == boss["serangan"].size(), "semua serangan muncul")
	_check(picker.pick(50.0) == "", "tidak menyerang dari luar jangkauan")


func _blade_path() -> void:
	print("Jalur bilah")
	var low: Vector3 = Vector3(0, 0.3, -1.5)
	var high: Vector3 = Vector3(0, 1.5, -1.5)
	var left: Vector3 = Vector3(-2, 1, -1.5)
	var right: Vector3 = Vector3(2, 1, -1.5)
	_check(Blade.sweep(Vector3.UP, left, Vector3.UP, right, low, high, 0.38) != null, "tebasan satu frame tidak menembus badan")
	_check(Blade.sweep(Vector3.UP, left, Vector3.UP, Vector3(-1.2, 1, -1.5), low, high, 0.38) == null, "tebasan yang berhenti di samping tidak kena")


func _dialogue() -> void:
	print("Dialog")
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var complete: bool = lines.size() == 15
	for i: int in range(1, 16):
		var line: Dictionary = lines.get("D%02d" % i, {})
		complete = complete and not str(line.get("teks", "")).is_empty() and line.get("tokoh") in ["Kaito", "Oboro", "Genzo"]
	_check(complete, "D01-D15 semuanya punya subtitle")


## Memainkan duel sungguhan di adegan asli dengan pemain otomatis.
func _full_duel() -> bool:
	print("Duel penuh")
	var duel: Duel = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(duel)
	await get_tree().process_frame
	# 1. Pemain diam: harus kalah, lalu Coba Lagi mengembalikan semuanya.
	duel.start_fight()
	var ticks: int = 0
	while duel.phase != Duel.Phase.LOST and ticks < 60 * 120:
		await get_tree().physics_frame
		ticks += 1
	_check(duel.phase == Duel.Phase.LOST, "pemain diam akhirnya kalah (%.0f detik)" % (ticks / 60.0))
	ticks = 0
	duel.retry()
	while duel.phase != Duel.Phase.FIGHT and ticks < 600:
		await get_tree().physics_frame
		ticks += 1
	_check(ticks < 120, "Coba Lagi mulai dalam %.2f detik (< 2)" % (ticks / 60.0))
	_check(duel.player.stats.hp == 100 and duel.boss.stats.hp == 600 and duel.boss.stats.posture == 0
		and duel.player.stats.perfect_count == 0 and duel.effects.stain_count() == 0 and duel.duel_time < 0.1
		and duel.player.position.is_equal_approx(Player.START), "Coba Lagi mengembalikan semua keadaan")
	# 2. Pemain terampil: menangkis tepat waktu, menghindari maut, membalas di celah.
	var bot: DuelBot = DuelBot.new(duel)
	ticks = 0
	while duel.phase != Duel.Phase.WON and duel.phase != Duel.Phase.LOST and ticks < 60 * 600:
		bot.tick()
		await get_tree().physics_frame
		ticks += 1
	_check(duel.phase == Duel.Phase.WON, "pemain terampil bisa menang (HP sisa %d)" % duel.player.stats.hp)
	_check(duel.player.stats.perfect_count > 0, "tangkis sempurna terjadi %d kali" % duel.player.stats.perfect_count)
	print("  info  lama duel %.0f detik, terkena: %s" % [duel.duel_time, duel.hits_taken])
	await _reach(duel)
	await _touch_and_settings(duel)
	duel.queue_free()
	await get_tree().process_frame
	return true


## Setiap pukulan harus sampai ke pemain yang diam di seluruh jarak tempat bos memilih serangan itu.
func _reach(duel: Duel) -> void:
	print("Jangkauan serangan")
	for attack: String in Moves.STRIKES:
		var cfg: Dictionary = _cfg["bos"]["serangan"][attack]
		var landed: bool = true
		for distance: float in [1.2, cfg["jarak_maks"] * 0.7, cfg["jarak_maks"] - 0.05]:
			await _fresh(duel)
			duel.player.position = duel.boss.position + Vector3(0, 0, distance)
			await get_tree().physics_frame
			duel.boss._begin(attack)
			while duel.boss.state in [Boss.State.WINDUP, Boss.State.ACTIVE]:
				await get_tree().physics_frame
			landed = landed and duel.hits_taken.get(attack, 0) == cfg["pukulan"].size()
		_check(landed, "%s kena dari dekat sampai %.1f m" % [attack, cfg["jarak_maks"]])


func _finger(duel: Duel, index: int, at: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	duel.hud._input(event)


func _drag(duel: Duel, index: int, at: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = index
	event.position = at
	duel.hud._input(event)


func _fresh(duel: Duel) -> void:
	duel.start_fight()
	while duel.phase != Duel.Phase.FIGHT:
		await get_tree().physics_frame


func _touch_and_settings(duel: Duel) -> void:
	print("Sentuhan dan setelan")
	var player: Player = duel.player
	var hud: Hud = duel.hud
	var parry: Vector2 = Vector2(hud._button("tangkis").x, hud._button("tangkis").y)
	var open: Vector2 = Vector2(hud._pad.size.x * 0.65, hud._pad.size.y * 0.4)
	await _fresh(duel)
	_finger(duel, 0, open, true)
	_finger(duel, 0, open, false)
	_check(player.state == Player.State.LIGHT, "ketuk sisi kanan: tebasan ringan")
	await _fresh(duel)
	_finger(duel, 0, open, true)
	_drag(duel, 0, open + Vector2(80, -80))
	_finger(duel, 0, open + Vector2(80, -80), false)
	_check(player.state == Player.State.HEAVY and player._swing_dir.is_equal_approx(Vector2(1, 1).normalized()), "geser: tebasan berat searah geseran")
	await _fresh(duel)
	_finger(duel, 0, Vector2(200, 500), true)
	_drag(duel, 0, Vector2(200, 400))
	_finger(duel, 1, parry, true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(player.move_input.is_equal_approx(Vector2(0, -1)) and player._guard_age >= 0.0, "dua jari: berjalan sambil menangkis")
	_finger(duel, 1, parry, false)
	_check(player._guard_age < 0.0 and player.move_input.y < 0.0, "lepas tangkis, jalan tetap terbaca")
	_finger(duel, 2, Vector2(hud._button("hindar").x, hud._button("hindar").y), true)
	_check(player.state == Player.State.DODGE, "tombol hindar")
	hud.go_back()
	var frozen: float = duel.duel_time
	for i: int in 20:
		await get_tree().physics_frame
	_check(get_tree().paused and duel.duel_time == frozen and player.move_input == Vector2.ZERO, "tombol kembali: duel berhenti, jari dilepas")
	hud.go_back()
	_check(not get_tree().paused, "tombol kembali lagi: duel lanjut")
	var saved: int = Settings.blood
	Settings.blood = 2
	duel.effects.blood(Vector3.ZERO, Vector3.RIGHT, true)
	_check(duel.effects.stain_count() == 1, "darah penuh meninggalkan noda")
	for i: int in 60:
		duel.effects.blood(Vector3.ZERO, Vector3.RIGHT, true)
	_check(duel.effects.stain_count() == 24, "maksimal 24 noda aktif")
	Settings.blood = 0
	Settings.changed.emit()
	duel.effects.blood(Vector3.ZERO, Vector3.RIGHT, true)
	_check(duel.effects.stain_count() == 0, "darah mati: noda hilang dan tidak muncul lagi")
	Settings.blood = saved
