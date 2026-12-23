class_name Hud
extends CanvasLayer
## Kontrol sentuh, batang HP, subtitle, dan semua menu.

signal start_pressed
signal retry_pressed
signal quit_pressed

const SWIPE: float = 46.0
const STICK: float = 78.0
const LEFT_ZONE: float = 0.42
const BONE: Color = Color(0.90, 0.89, 0.85)

var _duel: Duel
var _pad: Control = Control.new()
var _screen: ShaderMaterial = ShaderMaterial.new()
var _subtitle: Label = Label.new()
var _menu: Control
var _black: ColorRect = ColorRect.new()
var _serif: FontFile = load("res://assets/fonts/NotoSerifDisplay-Regular.ttf")
var _bold: FontFile = load("res://assets/fonts/NotoSerifDisplay-Bold.ttf")
var _sans: FontFile = load("res://assets/fonts/NotoSans-Regular.ttf")
var _touches: Dictionary[int, Dictionary] = {}
var _stick_origin: Vector2
var _stick_at: Vector2
var _stick_on: bool = false
var _hurt: float = 0.0
var _flash: float = 0.0
var _tired: float = 0.0
var _boss_seen: float = 1.0 ## ketampakan batang bos
var _self_seen: float = 1.0
var _last_values: Vector4
var _still: float = 0.0
var _ghost_hp: float = 1.0
var _menu_tween: Tween
var _line_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_duel = get_parent()
	var overlay: ColorRect = ColorRect.new()
	_screen.shader = load("res://shaders/screen.gdshader")
	overlay.material = _screen
	for node: Control in [overlay, _pad, _black]:
		node.set_anchors_preset(Control.PRESET_FULL_RECT)
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)
	_black.color = Color(0.015, 0.018, 0.025, 0.0)
	_pad.draw.connect(_draw_pad)
	_subtitle.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_subtitle.offset_top = -92.0
	_subtitle.offset_bottom = -52.0
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style(_subtitle, _serif, 28, BONE)
	_subtitle.modulate.a = 0.0
	add_child(_subtitle)


func _style(label: Label, font: Font, size: int, color: Color) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("shadow_offset_y", 2)


# --- Tata letak tombol ---

func _safe() -> Rect2:
	var size: Vector2 = _pad.size
	if not OS.has_feature("mobile"):
		return Rect2(Vector2.ZERO, size)
	var window: Vector2 = Vector2(DisplayServer.window_get_size())
	var area: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	var scale: Vector2 = size / window
	return Rect2(area.position * scale, area.size * scale).intersection(Rect2(Vector2.ZERO, size))


func _button(which: String) -> Vector3:
	var area: Rect2 = _safe()
	match which:
		"tangkis":
			return Vector3(area.end.x - 122, area.end.y - 124, 70)
		"hindar":
			return Vector3(area.end.x - 276, area.end.y - 88, 54)
	return Vector3(area.end.x - 46, area.position.y + 44, 26) # jeda


func _inside(which: String, at: Vector2) -> bool:
	var b: Vector3 = _button(which)
	return at.distance_to(Vector2(b.x, b.y)) <= b.z * 1.18


# --- Sentuhan ---

func _input(event: InputEvent) -> void:
	if _menu or _duel.phase not in [Duel.Phase.READY, Duel.Phase.FIGHT]:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_down(event.index, event.position)
		else:
			_touch_up(event.index, event.position)
	elif event is InputEventScreenDrag and _touches.has(event.index):
		_touch_move(event.index, event.position)


func _touch_down(index: int, at: Vector2) -> void:
	var role: String = "tebas"
	if _inside("jeda", at):
		open_pause()
		return
	if _inside("tangkis", at):
		role = "tangkis"
		_duel.player.set_guard(true)
	elif _inside("hindar", at):
		role = "hindar"
		_duel.player.dodge()
	elif at.x < _pad.size.x * LEFT_ZONE:
		role = "gerak"
		_stick_on = true
		_stick_origin = at
		_stick_at = at
	_touches[index] = {"role": role, "from": at, "used": false}


func _touch_move(index: int, at: Vector2) -> void:
	var touch: Dictionary = _touches[index]
	if touch["role"] == "gerak":
		_stick_at = _stick_origin + (at - _stick_origin).limit_length(STICK)
		_duel.player.move_input = (_stick_at - _stick_origin) / STICK
	elif touch["role"] == "tebas" and not touch["used"]:
		var drag: Vector2 = at - touch["from"]
		if drag.length() >= SWIPE:
			touch["used"] = true
			_duel.player.heavy(Vector2(drag.x, -drag.y))


func _touch_up(index: int, _at: Vector2) -> void:
	if not _touches.has(index):
		return
	var touch: Dictionary = _touches[index]
	_touches.erase(index)
	match touch["role"]:
		"tangkis":
			_duel.player.set_guard(false)
		"gerak":
			_stick_on = false
			_duel.player.move_input = Vector2.ZERO
		"tebas":
			if not touch["used"]:
				_duel.player.light()


func _release_all() -> void:
	_touches.clear()
	_stick_on = false
	_duel.player.move_input = Vector2.ZERO
	_duel.player.set_guard(false)


# --- Tampilan pertarungan ---

func hurt() -> void:
	_hurt = 1.0


func flash() -> void:
	if Settings.flash:
		_flash = 1.0


func blink_stamina() -> void:
	_tired = 1.0


func refresh() -> void:
	var delta: float = get_process_delta_time()
	_hurt = maxf(0.0, _hurt - delta * 2.4)
	_flash = maxf(0.0, _flash - delta * 9.0)
	_tired = maxf(0.0, _tired - delta * 2.5)
	var fighting: bool = _duel.phase == Duel.Phase.FIGHT or _duel.phase == Duel.Phase.READY
	_screen.set_shader_parameter("low", _duel.player.low_health() if _duel.phase != Duel.Phase.TITLE else 0.0)
	_screen.set_shader_parameter("hurt", _hurt)
	_screen.set_shader_parameter("flash", _flash)
	var values: Vector4 = Vector4(_duel.player.stats.hp, _duel.player.stats.stamina, _duel.boss.stats.hp, _duel.boss.stats.posture)
	_still = 0.0 if not values.is_equal_approx(_last_values) else _still + delta
	_last_values = values
	# Batang memudar saat tidak ada yang berubah.
	var shown: float = 1.0 if _still < 2.5 else 0.35
	_self_seen = lerpf(_self_seen, shown if fighting else 0.0, minf(1.0, delta * 5.0))
	_boss_seen = _self_seen
	_ghost_hp = maxf(_duel.boss.stats.hp_ratio(), _ghost_hp - delta * 0.12)
	_pad.visible = fighting
	_pad.queue_redraw()


func _draw_pad() -> void:
	var area: Rect2 = _safe()
	var player: PlayerStats = _duel.player.stats
	var boss: BossStats = _duel.boss.stats
	# Oboro: nama, HP, keseimbangan.
	var width: float = minf(560.0, area.size.x * 0.46)
	var top: Vector2 = Vector2(_pad.size.x * 0.5 - width * 0.5, area.position.y + 48)
	_pad.draw_string_outline(_serif, top + Vector2(0, -10), "Oboro", HORIZONTAL_ALIGNMENT_CENTER, width, 22, 5, Color(0, 0, 0, 0.45 * _boss_seen))
	_pad.draw_string(_serif, top + Vector2(0, -10), "Oboro", HORIZONTAL_ALIGNMENT_CENTER, width, 22, Color(BONE, _boss_seen))
	_bar(Rect2(top, Vector2(width, 7)), boss.hp_ratio(), Color(0.66, 0.13, 0.11), _boss_seen, _ghost_hp)
	var tense: float = 1.0 if boss.stagger_left > 0.0 else boss.posture / 100.0
	var half: float = width * 0.36 * tense
	var tone: Color = Color(0.95, 0.80, 0.42) if boss.stagger_left <= 0.0 else Color(1, 1, 1)
	_pad.draw_rect(Rect2(top.x + width * 0.14, top.y + 15, width * 0.72, 4), Color(0, 0, 0, 0.35 * _boss_seen))
	_pad.draw_rect(Rect2(_pad.size.x * 0.5 - half, top.y + 15, half * 2.0, 4), Color(tone, _boss_seen))
	# Kaito: HP dan stamina, kiri bawah.
	var low: Vector2 = Vector2(area.position.x + 40, area.end.y - 48)
	_bar(Rect2(low, Vector2(270, 9)), player.hp_ratio(), Color(0.80, 0.78, 0.72), _self_seen, player.hp_ratio())
	_bar(Rect2(low + Vector2(0, 16), Vector2(220, 5)), player.stamina / 100.0, Color(0.45, 0.62, 0.60).lerp(Color(0.9, 0.3, 0.2), _tired), maxf(_self_seen, _tired), 0.0)
	# Tombol.
	_ring("tangkis", "TANGKIS", 19)
	_ring("hindar", "HINDAR", 16)
	var pause: Vector3 = _button("jeda")
	for x: float in [-6.0, 6.0]:
		_pad.draw_rect(Rect2(pause.x + x - 2.5, pause.y - 10, 5, 20), Color(BONE, 0.6))
	if _stick_on:
		_pad.draw_arc(_stick_origin, STICK, 0, TAU, 48, Color(BONE, 0.28), 2.0, true)
		_pad.draw_circle(_stick_at, 30, Color(BONE, 0.30))
	else:
		var hint: Vector2 = Vector2(area.position.x + 150, area.end.y - 190)
		_pad.draw_arc(hint, STICK, 0, TAU, 48, Color(BONE, 0.14), 2.0, true)
		_pad.draw_circle(hint, 26, Color(BONE, 0.12))


func _bar(rect: Rect2, value: float, color: Color, seen: float, ghost: float) -> void:
	_pad.draw_rect(rect.grow(2), Color(0, 0, 0, 0.42 * seen))
	_pad.draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ghost, 0, 1), rect.size.y)), Color(0.9, 0.85, 0.75, 0.45 * seen))
	_pad.draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(value, 0, 1), rect.size.y)), Color(color, seen))


func _ring(which: String, text: String, size: int) -> void:
	var b: Vector3 = _button(which)
	var at: Vector2 = Vector2(b.x, b.y)
	var held: bool = false
	for touch: Dictionary in _touches.values():
		held = held or touch["role"] == which
	_pad.draw_circle(at, b.z, Color(0.02, 0.025, 0.035, 0.55 if held else 0.34))
	_pad.draw_arc(at, b.z, 0, TAU, 56, Color(BONE, 0.95 if held else 0.55), 2.5, true)
	_pad.draw_string(_sans, at + Vector2(-b.z, size * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, b.z * 2.0, size, Color(BONE, 0.95))


## Subtitle dari data/dialogue.json. Rekaman suara belum ada (lihat ASSETS-KURANG.md).
func subtitle(id: String) -> void:
	var line: Dictionary = Data.dialogue[id]
	_subtitle.text = "%s:  \"%s\"" % [line["tokoh"], line["teks"]]
	if _line_tween:
		_line_tween.kill()
	_line_tween = create_tween()
	_line_tween.tween_property(_subtitle, "modulate:a", 1.0, 0.2)
	_line_tween.tween_interval(2.2)
	_line_tween.tween_property(_subtitle, "modulate:a", 0.0, 0.5)


# --- Menu ---

func on_phase(phase: Duel.Phase) -> void:
	_release_all()
	match phase:
		Duel.Phase.TITLE:
			_fade_black(0.0, 0.0)
			_open_title()
		Duel.Phase.READY:
			_close()
			_black.color.a = 1.0
			_fade_black(0.0, 0.6)
			_ghost_hp = 1.0
			_hurt = 0.0


func _fade_black(alpha: float, time: float) -> void:
	if _menu_tween:
		_menu_tween.kill()
	if time <= 0.0:
		_black.color.a = alpha
		return
	_menu_tween = create_tween()
	_menu_tween.tween_property(_black, "color:a", alpha, time)


func _close() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null


func _panel(shade: float, align: int = BoxContainer.ALIGNMENT_CENTER) -> VBoxContainer:
	_close()
	_release_all()
	_menu = ColorRect.new()
	(_menu as ColorRect).color = Color(0.015, 0.018, 0.025, shade)
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_menu)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 96)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	_menu.add_child(margin)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = align as BoxContainer.AlignmentMode
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)
	return box


func _text(box: Container, text: String, size: int, font: Font, alpha: float = 1.0, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = align as HorizontalAlignment
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style(label, font, size, Color(BONE, alpha))
	box.add_child(label)
	return label


func _choice(box: Container, text: String, action: Callable, wide: float = 300.0) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(wide, 62)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", _serif)
	button.add_theme_font_size_override("font_size", 24)
	for state: String in ["normal", "hover", "pressed"]:
		var skin: StyleBoxFlat = StyleBoxFlat.new()
		skin.bg_color = Color(0.03, 0.036, 0.047, 0.62) if state != "pressed" else Color(BONE, 0.24)
		skin.border_color = Color(BONE, 0.42)
		skin.set_border_width_all(1)
		skin.set_corner_radius_all(2)
		button.add_theme_stylebox_override(state, skin)
		button.add_theme_color_override("font_" + ("" if state == "normal" else state + "_") + "color", BONE)
	button.pressed.connect(action)
	box.add_child(button)
	return button


func _open_title() -> void:
	var box: VBoxContainer = _panel(0.0)
	(_menu as ColorRect).color = Color(0.015, 0.018, 0.025, 0.12)
	_text(box, "Sumpah\nDua Bilah", 82, _bold, 1.0, HORIZONTAL_ALIGNMENT_LEFT).add_theme_constant_override("line_spacing", -26)
	_text(box, "Satu duel. Satu sumpah.", 24, _serif, 0.8, HORIZONTAL_ALIGNMENT_LEFT)
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = 26
	box.add_child(gap)
	for entry: Array in [["Mulai", func() -> void: start_pressed.emit()], ["Setelan", _open_settings.bind(_open_title)]]:
		_choice(box, entry[0], entry[1]).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _open_settings(back: Callable) -> void:
	var box: VBoxContainer = _panel(0.72)
	_text(box, "Setelan", 40, _serif)
	_option(box, func() -> String: return "Darah:  " + Settings.BLOOD_NAMES[Settings.blood], func() -> void: Settings.blood = (Settings.blood + 2) % 3)
	_option(box, func() -> String: return "Guncangan kamera:  " + _on_off(Settings.shake), func() -> void: Settings.shake = not Settings.shake)
	_option(box, func() -> String: return "Kilatan layar:  " + _on_off(Settings.flash), func() -> void: Settings.flash = not Settings.flash)
	_option(box, func() -> String: return "Getar:  " + _on_off(Settings.haptics), func() -> void: Settings.haptics = not Settings.haptics)
	_choice(box, "Kembali", back)


func _on_off(value: bool) -> String:
	return "Nyala" if value else "Mati"


func _option(box: Container, label: Callable, change: Callable) -> void:
	var button: Button = _choice(box, label.call(), func() -> void: pass, 420.0)
	button.pressed.connect(func() -> void:
		change.call()
		Settings.save()
		button.text = label.call())


func open_pause() -> void:
	if _menu:
		return
	get_tree().paused = true
	_pause_menu()


func _pause_menu() -> void:
	var box: VBoxContainer = _panel(0.62)
	_text(box, "Jeda", 40, _serif)
	_choice(box, "Lanjut", _resume)
	_choice(box, "Setelan", _open_settings.bind(_pause_menu))
	_choice(box, "Keluar", func() -> void: quit_pressed.emit())


func _resume() -> void:
	_close()
	get_tree().paused = false


## Tombol kembali Android.
func go_back() -> void:
	match _duel.phase:
		Duel.Phase.TITLE:
			get_tree().quit()
		Duel.Phase.READY, Duel.Phase.FIGHT:
			if _menu:
				_resume()
			else:
				open_pause()
		_:
			if _menu:
				quit_pressed.emit()


func show_lost(boss_left: float, hint: String, wait: float) -> void:
	_fade_black(0.80, wait)
	await get_tree().create_timer(wait * 0.8, false).timeout
	if _duel.phase != Duel.Phase.LOST:
		return
	var box: VBoxContainer = _panel(0.0)
	_text(box, "Kau tumbang", 54, _serif)
	_text(box, "Sisa tenaga Oboro: %d%%" % ceili(boss_left * 100.0), 22, _sans, 0.75)
	_text(box, hint, 22, _sans, 0.95)
	_pair(box, "Coba lagi")


func show_won(seconds: float, perfect: int) -> void:
	var box: VBoxContainer = _panel(0.45)
	_text(box, "Oboro berlutut", 54, _serif)
	_text(box, "Waktu duel %d:%02d     Tangkis sempurna %d" % [int(seconds) / 60, int(seconds) % 60, perfect], 22, _sans, 0.85)
	_pair(box, "Duel lagi")


func _pair(box: Container, again: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	_choice(row, again, func() -> void: retry_pressed.emit(), 260.0)
	_choice(row, "Keluar", func() -> void: quit_pressed.emit(), 260.0)
