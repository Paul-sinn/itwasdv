## v11 U66 트럭 스펙 판 (다듬기 14): 큰 운전 화면에서 트럭을 누르면 위 가운데에 뜸. 다시 누르기·판 밖 누르기·Esc로 닫힘.
## 줄 목록은 main이 넣음 (set_spec. 탈것 종류·값 계산을 여기에 박지 않음): { "title": 글, "rows": [{ "name", "value", "note" (작은 글, 없으면 ""),
##   "bar" (0~1 막대, 없으면 null), "color" (값·작은 글·막대 색, 없으면 null), "tip" (v11 U80 마우스를 그 줄에 올리면 뜨는 말풍선 글, 없으면 "") }] }.
##   줄이 바뀌면 다시 만듦. 막대는 튜닝숍 상하차 막대(unload_bar.gd)와 같은 색
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")

var spec := {}                  ## 마지막 set_spec 자료
var keep: Array = []            ## 이 자리들 누르기는 밖 누르기로 안 침 (트럭: main이 다시 누르기로 닫음, 탈것 고르기: 판이 그 탈것으로 바뀜)
var rows: Array = []            ## 줄마다 { name, value, note, bar, line (이름·값 줄), tip (말풍선 글) } (확인)
var bubble: Label               ## v11 U80 줄 말풍선 (판 밖으로 나와도 됨: top_level, 마우스 오른쪽 아래)
var tip_shown := ""             ## 확인: 지금 뜬 말풍선 글
var _mouse := Vector2(-1, -1)   ## 마지막 마우스 자리 (줄을 다시 만들어도 매 프레임 그 자리로 다시 봄)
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
	bubble = Label.new()   # v11 U80 town 말풍선과 같은 모양 (흰 바탕·검은 글)
	bubble.top_level = true
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_theme_color_override("font_color", Feel.COLOR_BUBBLE_TEXT)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_BUBBLE_BG
	bg.set_corner_radius_all(Feel.BUBBLE_PAD)
	bg.set_content_margin_all(Feel.BUBBLE_PAD)
	bubble.add_theme_stylebox_override("normal", bg)
	bubble.visible = false
	add_child(bubble)
	visibility_changed.connect(func(): hover(_mouse))   # 닫히면 말풍선도 숨김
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
		rows.append({ "name": head, "value": value, "note": note, "bar": bar, "line": line, "tip": String(r.get("tip", "")) })
	bubble.add_theme_font_size_override("font_size", maxi(1, roundi(Feel.SPEC_NOTE_SIZE * _scale)))
	reset_size()


func _label(parent: Node, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", maxi(1, roundi(size * _scale)))
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l


func _process(_delta: float) -> void:
	if visible:
		hover(_mouse)


## v11 U80 마우스 자리 at (창 좌표)에 말풍선이 있는 줄 (이름·값 줄 + 그 아래 작은 글·막대까지)이 있으면 그 글을 마우스 오른쪽 아래에 (창 안으로), 없으면 숨김
func hover(at: Vector2) -> void:
	var text := ""
	if visible:
		for r: Dictionary in rows:
			var area: Rect2 = r["line"].get_global_rect()
			for k: String in ["bar", "note"]:
				if r[k] != null:
					area = area.merge(r[k].get_global_rect())
			if r["tip"] != "" and area.has_point(at):
				text = r["tip"]
	_tip(text, at)


func _tip(text: String, at := Vector2.ZERO) -> void:
	tip_shown = text
	bubble.visible = text != ""
	if text == "":
		return
	bubble.text = text
	bubble.reset_size()
	var view := get_viewport_rect().size
	var p := at + Vector2(Feel.SPEC_TIP_OFFSET, Feel.SPEC_TIP_OFFSET) * _scale
	bubble.position = Vector2(clampf(p.x, 0.0, maxf(0.0, view.x - bubble.size.x)), clampf(p.y, 0.0, maxf(0.0, view.y - bubble.size.y))).round()


## 판 밖을 누르면 닫힘 (트럭 자리 keep은 main이 다시 누르기로). 누른 것은 아래로 그대로 감
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_mouse = e.position
		hover(_mouse)
	if visible and e is InputEventMouseButton and e.pressed and not get_global_rect().has_point(e.position) and not keep.any(func(r: Rect2): return r.has_point(e.position)):
		visible = false
