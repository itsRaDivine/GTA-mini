extends Control
## Phone-friendly start screen. Big buttons, plain text, no heavy 3D behind it.

var _status: Label
var _buttons: Array[Button] = []

func _ready() -> void:
	Diag.stage("boot_menu")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.055, 0.086)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.custom_minimum_size = Vector2(1280, 720)
	scroll.add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 720
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)

	box.add_child(_label("OBSESSIVE · ÇEVRİMDIŞI", 24, Color("ff4fa3")))
	box.add_child(_label("REDLINE CITY", 72, Color("fff1f8")))
	if Diag.crashed_last_time():
		box.add_child(_label("Son açılış şu aşamada durdu:\n" + Diag.previous + "\nSorun sürerse GÜVENLİ MOD'u dene.", 24, Color("ff8a80")))
	_buttons.append(_button("OYNA · AÇIK DÜNYA", box, _open_world))
	_buttons.append(_button("MAÇ MODLARI", box, func() -> void: _launch(false)))
	_buttons.append(_button("MAÇ MODLARI · GÜVENLİ MOD", box, func() -> void: _launch(true)))
	_status = _label("", 24, Color("9fb3c8"))
	box.add_child(_status)

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _button(text: String, parent: Node, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 96)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 34)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _busy(msg: String) -> void:
	for b in _buttons:
		b.disabled = true
	_status.text = msg

func _launch(safe: bool) -> void:
	Diag.safe = safe
	_busy("Yükleniyor…")
	await get_tree().process_frame
	await get_tree().process_frame
	Diag.stage("load_scene")
	var ps := load("res://scenes/competitive_main.tscn") as PackedScene
	if ps == null:
		_status.text = "HATA: oyun sahnesi yüklenemedi."
		Diag.stage("load_scene_failed")
		return
	Diag.stage("change_scene")
	_mark_ok()
	get_tree().change_scene_to_packed(ps)

func _mark_ok() -> void:
	Diag.get_tree().create_timer(4.0).timeout.connect(func() -> void: Diag.stage("ok"))

func _open_world() -> void:
	Diag.safe = false
	Diag.autostart = true
	_busy("Yükleniyor…")
	await get_tree().process_frame
	await get_tree().process_frame
	Diag.stage("load_open_world")
	var ps := load("res://scenes/main.tscn") as PackedScene
	if ps == null:
		_status.text = "HATA: açık dünya yüklenemedi."
		Diag.stage("load_open_world_failed")
		return
	Diag.stage("open_world")
	_mark_ok()
	get_tree().change_scene_to_packed(ps)
