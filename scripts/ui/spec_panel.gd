## v11 U66 트럭 스펙 판 (다듬기 14): 큰 운전 화면에서 트럭을 누르면 위 가운데에 뜸. 다시 누르기·판 밖 누르기·Esc로 닫힘.
## 줄 목록은 main이 넣음 (set_spec. 탈것 종류·값 계산을 여기에 박지 않음): { "title": 글, "rows": [{ "name", "value", "note" (작은 글, 없으면 ""),
##   "bar" (0~1 막대, 없으면 null), "color" (값·작은 글·막대 색, 없으면 null) }] }. 줄이 바뀌면 다시 만듦. 막대는 튜닝숍 상하차 막대(unload_bar.gd)와 같은 색
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")

var spec := {}                  ## 마지막 set_spec 자료
var keep: Array = []            ## 이 자리들 누르기는 밖 누르기로 안 침 (트럭: main이 다시 누르기로 닫음, 탈것 고르기: 판이 그 탈것으로 바뀜)
var rows: Array = []            ## 줄마다 { name, value, note, bar } 노드 (확인)
var title: Label
var _box: VBoxContainer
var _style := StyleBoxFlat.new()
var _scale := 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	visible = false


func set_spec(s: Dictionary) -> void:
	if s == spec:
		return
	spec = s.duplicate(true)
	_build()


func set_ui_scale(s: float) -> void:
	_scale = s
	_build()


func _build() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	rows.clear()
	custom_minimum_size.x = Feel.SPEC_WIDTH * _scale
	_style.set_content_margin_all(Feel.PANEL_PADDING * _scale)
	_style.set_border_width_all(maxi(1, roundi(Feel.PANEL_BORDER * _scale)))
	_style.set_corner_radius_all(roundi(Feel.PANEL_RADIUS * _scale))
	_box.add_theme_constant_override("separation", roundi(Feel.SPEC_ROW_GAP * _scale))
	title = _label(_box, String(spec.get("title", "")), Feel.SPEC_TITLE_SIZE, Feel.COLOR_STAR)
	for r: Dictionary in spec.get("rows", []):
		var line := HBoxContainer.new()
		_box.add_child(line)
		var head := _label(line, String(r["name"]), Feel.SPEC_TEXT_SIZE, Feel.COLOR_DIM)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tint = r.get("color")
		var value := _label(line, String(r["value"]), Feel.SPEC_TEXT_SIZE, tint if tint is Color else Feel.COLOR_TEXT)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var bar: ProgressBar = null
		if r.get("bar") != null:
			bar = ProgressBar.new()
			bar.show_percentage = false
			bar.max_value = 1.0
			bar.step = 0.0
			bar.value = clampf(float(r["bar"]), 0.0, 1.0)
			bar.custom_minimum_size.y = maxf(2.0, roundf(Feel.SPEC_BAR_H * _scale))
			var bg := StyleBoxFlat.new()
			bg.bg_color = Feel.COLOR_UNLOAD_BAR_BG
			var fill := StyleBoxFlat.new()
			fill.bg_color = tint if tint is Color else Feel.COLOR_UNLOAD_BAR
			bar.add_theme_stylebox_override("background", bg)
			bar.add_theme_stylebox_override("fill", fill)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_box.add_child(bar)
		var note: Label = null
		if String(r.get("note", "")) != "":
			note = _label(_box, String(r["note"]), Feel.SPEC_NOTE_SIZE, tint if tint is Color else Feel.COLOR_DIM)
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.append({ "name": head, "value": value, "note": note, "bar": bar })
	reset_size()


func _label(parent: Node, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", maxi(1, roundi(size * _scale)))
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l


## 판 밖을 누르면 닫힘 (트럭 자리 keep은 main이 다시 누르기로). 누른 것은 아래로 그대로 감
func _input(e: InputEvent) -> void:
	if visible and e is InputEventMouseButton and e.pressed and not get_global_rect().has_point(e.position) and not keep.any(func(r: Rect2): return r.has_point(e.position)):
		visible = false
