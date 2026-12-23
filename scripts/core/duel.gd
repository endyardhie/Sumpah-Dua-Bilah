class_name Duel
extends Node3D
## Alur duel: judul -> bertarung -> kalah/menang -> ulangi. Juga mengatur rasa pukulan.

enum Phase { TITLE, READY, FIGHT, LOST, WON }

const READY_TIME: float = 1.3
const HINTS: Dictionary[String, String] = {
	"tebas_silang": "Saat kedua bilah terangkat, tekan TANGKIS tepat sebelum bilah turun.",
	"rangkaian_tiga": "Tarikan napas kasar berarti tiga tebasan. Tekan TANGKIS sekali untuk tiap tebasan.",
	"tusukan": "Kilau putih berarti tusukan. HINDAR ke samping, jangan mundur.",
	"serangan_maut": "Kilau merah tidak bisa ditangkis. Tekan HINDAR tepat sebelum ia menebas.",
}

var phase: Phase = Phase.TITLE
var duel_time: float = 0.0
var hits_taken: Dictionary[String, int] = {}

var _freeze: float = 0.0
var _phase_time: float = 0.0
var _last_attack: String = "tebas_silang"
var _shown: bool = false

@onready var arena: Arena = $Arena
@onready var boss: Boss = $Boss
@onready var player: Player = $Player
@onready var effects: Effects = $Effects
@onready var hud: Hud = $Hud
@onready var title_camera: Camera3D = $TitleCamera


func _ready() -> void:
	Settings.changed.connect(_on_settings_changed)
	hud.start_pressed.connect(start_fight)
	hud.retry_pressed.connect(retry)
	hud.quit_pressed.connect(show_title)
	show_title()


func _reset() -> void:
	boss.reset()
	player.reset()
	effects.reset()
	duel_time = 0.0
	hits_taken.clear()
	_freeze = 0.0
	_phase_time = 0.0
	_shown = false


func _set_phase(next: Phase) -> void:
	phase = next
	_phase_time = 0.0
	hud.on_phase(next)


func show_title() -> void:
	get_tree().paused = false
	_reset()
	title_camera.make_current()
	_set_phase(Phase.TITLE)


func start_fight() -> void:
	_reset()
	player.camera.make_current()
	_set_phase(Phase.READY)
	hud.subtitle("D07")
	Sfx.play("cabut", -4.0)


func retry() -> void:
	start_fight()


func _physics_process(delta: float) -> void:
	_phase_time += delta
	if _freeze > 0.0:
		_freeze -= delta
		return
	match phase:
		Phase.TITLE:
			boss.step(delta)
		Phase.READY:
			player.step(delta)
			boss.step(delta)
			if _phase_time >= READY_TIME * 0.4 and boss.state == Boss.State.WAIT:
				Sfx.play_at("cabut", boss.position + Vector3(0, 1, 0), 0.0)
				boss.ready_to_fight()
			if _phase_time >= READY_TIME:
				_set_phase(Phase.FIGHT)
		Phase.FIGHT:
			duel_time += delta
			player.step(delta)
			if phase == Phase.FIGHT:
				boss.step(delta)
		Phase.LOST:
			player.collapse(delta)
			boss.step(delta)
			if _phase_time > 0.7 and not _shown:
				_shown = true
				Sfx.play("jatuh")
				hud.subtitle("D13")
				hud.show_lost(boss.stats.hp_ratio(), HINTS[_last_attack], 1.3)
		Phase.WON:
			# Waktu melambat sebentar saat Oboro jatuh berlutut.
			var pace: float = 0.3 if _phase_time < 0.9 else 1.0
			player.move_input = Vector2.ZERO
			player.step(delta * pace)
			boss.step(delta * pace)
			if _phase_time > 2.6 and not _shown:
				_shown = true
				hud.show_won(duel_time, player.stats.perfect_count)


## Jaga dua petarung tidak saling tembus dan tetap di dalam arena.
func keep_apart(want: Vector3, other: Vector3, distance: float) -> Vector3:
	var away: Vector3 = want - other
	away.y = 0.0
	if away.length() < distance:
		want = other + (away.normalized() if away.length() > 0.01 else Vector3.BACK) * distance
	return Vector3(want.x, 0, want.z).limit_length(Data.combat["arena_radius"])


func _hit_stop(ms: float) -> void:
	_freeze = ms / 1000.0


# --- Peristiwa pertarungan ---

func on_player_strike(point: Vector3, dir: Vector3, cfg: Dictionary) -> void:
	if phase != Phase.FIGHT:
		return
	var heavy: bool = is_same(cfg, Data.combat["pemain"]["berat"])
	var through: bool = boss.take_hit(cfg["kerusakan"], cfg["keseimbangan"], point, dir, heavy)
	_hit_stop(cfg["jeda_kena_ms"])
	player.jolt_impact(heavy)
	Settings.buzz(heavy)
	if through:
		Sfx.play_at("tebas", point, 3.0 if heavy else 0.0)
		effects.blood(point, dir, heavy)
		_stain_blade(player.hands.sword, 1.0 - boss.stats.hp_ratio())
	else:
		Sfx.play_at("baja", point, 0.0)
		effects.sparks(point, -dir, false)
	if boss.stats.hp <= 0.0:
		_hit_stop(180.0)
		Sfx.play_at("jatuh", boss.position, 2.0)
		player.set_guard(false)
		_set_phase(Phase.WON)


func on_boss_strike(result: PlayerStats.Result, point: Vector3, dir: Vector3, blade: PackedVector3Array, attack: String) -> void:
	if phase != Phase.FIGHT:
		return
	var parry: Dictionary = Data.combat["pemain"]["tangkis"]
	# Titik temu kedua bilah, supaya percikan muncul tepat di sana.
	var sword: Katana = player.hands.sword
	var meet: Vector3 = Geometry3D.get_closest_points_between_segments(sword.base_point(), sword.tip_point(), blade[0], blade[1])[0]
	match result:
		PlayerStats.Result.PERFECT:
			_hit_stop(parry["jeda_kena_ms"])
			effects.sparks(meet, dir, true)
			Sfx.play("sempurna", 0.0)
			Settings.buzz(true)
			hud.flash()
			boss.parried(parry["keseimbangan_sempurna"], dir)
		PlayerStats.Result.BLOCKED:
			_hit_stop(40.0)
			effects.sparks(meet, dir, false)
			Sfx.play("baja", -1.0)
			Settings.buzz(false)
		PlayerStats.Result.HIT:
			_last_attack = attack
			hits_taken[attack] = hits_taken.get(attack, 0) + 1
			_hit_stop(70.0)
			effects.blood(player.camera.global_position - player.camera.global_basis.z * 0.8 + Vector3(0, -0.3, 0), dir, false)
			_stain_blade(boss.body.sword_r, 1.0 - player.stats.hp_ratio())
			Sfx.play("terkena", 0.0)
			Settings.buzz(true)
			hud.hurt()
	if player.stats.hp <= 0.0:
		player.set_guard(false)
		player.fall()
		_set_phase(Phase.LOST)


func on_boss_stagger() -> void:
	Sfx.play_at("goyah", boss.position + Vector3(0, 1.2, 0), 2.0)
	_hit_stop(140.0)


func _stain_blade(sword: Katana, amount: float) -> void:
	sword.material.set_shader_parameter("blood", clampf(amount, 0.0, 1.0) * Settings.blood * 0.5)


func _on_settings_changed() -> void:
	if Settings.blood == 0:
		for sword: Katana in [player.hands.sword, boss.body.sword_r, boss.body.sword_l]:
			_stain_blade(sword, 0.0)


func _process(_delta: float) -> void:
	if phase == Phase.TITLE:
		var t: float = Time.get_ticks_msec() / 1000.0
		title_camera.position = Vector3(1.5 + sin(t * 0.08) * 0.5, 1.15 + sin(t * 0.11) * 0.08, 1.2)
		title_camera.look_at(Vector3(-0.75, 1.42, -3.0))
	hud.refresh()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if phase == Phase.FIGHT and OS.has_feature("mobile"):
				hud.open_pause()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			hud.go_back()
