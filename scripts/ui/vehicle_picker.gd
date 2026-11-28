## v11 U63 탈것 고르기 (위쪽 가운데 드롭다운. 운전 화면과 탈것 가게에서 같은 버튼). 버튼 하나 = 지금 보는 탈것 ("내 트럭 +20 ▾")
## → 누르면 아래로 펼침 목록: 줄마다 이름 · +단계 · 시간당 수익 · 지금 강화할 수 있음. 지금 보는 줄은 눌린 모양 + 이름 금색.
## 목록 자료는 main이 넣음 (set_list. 탈것 종류·이름을 여기에 박지 않음): 묶음마다
##   { "name": 머리 글, "icon": Texture2D 또는 null, "items": [{ "name", "star", "color" (단계 글 색, null = 기본), "hourly" (원), "ready" (bool) }] }
## 탈것 번호 = 묶음 차례대로 이은 줄 번호 (지금은 트럭 묶음 하나 = 계산 쪽 트럭 번호). 묶음 머리는 묶음이 둘 이상일 때만 보임.
## 고르면 picked(번호) → main이 운전 화면·가게를 그 탈것으로. 닫기: 버튼 다시 누르기·밖 누르기·Esc (main)·줄 고르기. 숨으면 목록도 닫힘
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

signal picked(i: int)

var button: Button              ## 지금 보는 탈것 (누르면 목록)
var list: PanelContainer        ## 펼침 목록
var rows: Array[Button] = []    ## 탈것마다 한 줄 (번호 = 탈것 번호)
var cells: Array = []           ## 줄마다 [이름, +단계, 시간당, 강화 가능] Label
var heads: Array[Control] = []  ## 묶음 머리 (묶음 수만큼, 둘 이상일 때만 보임)
var groups: Array = []          ## 마지막 set_list 자료
var current := 0                ## 지금 보는 탈것 번호
var dot: Panel                  ## v11 U63 보고 6: 닫힌 버튼 오른쪽 위 작은 금색 점 = 다른 탈것을 지금 강화할 수 있음 (목록을 펼치면 숨김)
var _box: VBoxContainer
var _style := StyleBoxFlat.new()
var _font := float(Feel.PANEL_BUTTON_SIZE)
var _k := 1.0                   ## ui 배수 (여백·간격)
var _center_x := 0.0
var _top := 0.0
var _left := 0.0                ## 목록이 들어갈 왼쪽 끝 (창 좌표)
var _right := INF               ## 목록 오른쪽 끝 한계 (라디오 판 왼쪽)
static var _arrows := {}        ## 글자 크기 → ▾ 그림


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	button = Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.pressed.connect(func(): list.visible = not list.visible)
	add_child(button)
	dot = Panel.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot_style := StyleBoxFlat.new()
	dot_style.bg_color = Feel.COLOR_NEXT_READY
	dot_style.set_corner_radius_all(64)   # 동그라미
	dot.add_theme_stylebox_override("panel", dot_style)
	dot.visible = false
	button.add_child(dot)
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	list = PanelContainer.new()
	list.add_theme_stylebox_override("panel", _style)
	list.visible = false
	add_child(list)
	_box = VBoxContainer.new()
	list.add_child(_box)
	list.visibility_changed.connect(_update_dot)


## 목록 자료 (main이 매 프레임, 바뀔 때만 다시 만듦). cur = 지금 보는 탈것 번호
func set_list(g: Array, cur: int) -> void:
	if g == groups and cur == current:
		return
	groups = g.duplicate(true)
	current = cur
	_build()


## 탈것 수 (모든 묶음 줄)
func count() -> int:
	return rows.size()


## 번호 i 탈것 자료 (없으면 빈 것)
func item(i: int) -> Dictionary:
	var n := 0
	for g: Dictionary in groups:
		var items: Array = g.get("items", [])
		if i < n + items.size():
			return items[i - n]
		n += items.size()
	return {}


## 줄 i를 고름 (목록 닫힘, 지금 줄만 눌린 모양)
func pick(i: int) -> void:
	list.visible = false
	if i >= 0 and i < rows.size():
		for j in rows.size():
			rows[j].set_pressed_no_signal(j == i)
		picked.emit(i)


## main._layout: 버튼 가운데 x·위 y (창 좌표), 글자 크기, 목록이 들어갈 왼쪽·오른쪽 끝, ui 배수
func place(center_x: float, top: float, font: float, left: float, right: float, k: float) -> void:
	_center_x = center_x
	_top = top
	_font = font
	_left = left
	_right = right
	_k = k
	_arrange()


## 목록 줄을 다시 만듦 (자료가 바뀔 때)
func _build() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	rows.clear()
	cells.clear()
	heads.clear()
	for g: Dictionary in groups:
		var head := HBoxContainer.new()
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.visible = groups.size() > 1
		if g.get("icon") is Texture2D:
			var ic := TextureRect.new()
			ic.texture = g["icon"]
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			head.add_child(ic)
		head.add_child(_label(String(g.get("name", "")), Feel.COLOR_DIM))
		_box.add_child(head)
		heads.append(head)
		for it: Dictionary in g.get("items", []):
			var i := rows.size()
			var b := Button.new()
			b.toggle_mode = true
			b.focus_mode = Control.FOCUS_NONE
			b.set_pressed_no_signal(i == current)
			b.pressed.connect(pick.bind(i))
			var line := HBoxContainer.new()
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(line)
			var star_color: Color = it["color"] if it.get("color") is Color else Feel.COLOR_TEXT
			var c := [_label(String(it["name"]), Feel.COLOR_STAR if i == current else Feel.COLOR_TEXT), _label("+%d" % int(it["star"]), star_color),   # 지금 줄 이름 = 금색 (가게 탭과 같음)
					_label(tr("DRIVE_HOURLY") % Fmt.money(it["hourly"]), Feel.COLOR_DIM), _label(tr("VEHICLE_READY") if it["ready"] else "", Feel.COLOR_NEXT_READY)]
			for l: Label in c:
				line.add_child(l)
			_box.add_child(b)
			rows.append(b)
			cells.append(c)
	_update_dot()
	var now := item(current)
	button.text = tr("VEHICLE_STAR") % [now["name"], int(now["star"])] if not now.is_empty() else ""
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:   # U46 구간 색 (옛 탭과 같음)
		if now.get("color") is Color:
			button.add_theme_color_override(key, now["color"])
		else:
			button.remove_theme_color_override(key)
	_arrange()


## 글자 크기·칸 너비·자리 (place·_build 뒤)
func _arrange() -> void:
	if button == null:
		return
	var f := maxi(1, roundi(_font))
	button.add_theme_font_size_override("font_size", f)
	button.add_theme_constant_override("h_separation", roundi(Feel.VEHICLE_ARROW_GAP * _k))
	button.icon = arrow(f)
	button.reset_size()
	button.position = Vector2(roundf(_center_x - button.size.x / 2.0), _top)
	var d := roundf(Feel.VEHICLE_DOT * _k)
	dot.size = Vector2(d, d)
	dot.position = Vector2(button.size.x - d - roundf(Feel.VEHICLE_DOT_INSET * _k), roundf(Feel.VEHICLE_DOT_INSET * _k))
	var widths := [0.0, 0.0, 0.0, 0.0]   # 칸마다 가장 넓은 글 (줄끼리 칸을 맞춤)
	for c: Array in cells:
		for j in 4:
			c[j].add_theme_font_size_override("font_size", f)
			c[j].custom_minimum_size.x = 0.0
			widths[j] = maxf(widths[j], c[j].get_combined_minimum_size().x)
	for h: Control in heads:
		for n: Control in h.get_children():
			if n is Label:
				n.add_theme_font_size_override("font_size", f)
			else:
				n.custom_minimum_size = Vector2.ONE * f
	for r in rows.size():
		var line: HBoxContainer = rows[r].get_child(0)
		line.add_theme_constant_override("separation", roundi(Feel.VEHICLE_COL_GAP * _k))
		for j in 4:
			cells[r][j].custom_minimum_size.x = widths[j]
		var sb := rows[r].get_theme_stylebox("normal")
		line.reset_size()
		line.position = Vector2(sb.get_margin(SIDE_LEFT), sb.get_margin(SIDE_TOP))
		rows[r].custom_minimum_size = line.get_combined_minimum_size() + sb.get_minimum_size()
	_box.add_theme_constant_override("separation", roundi(Feel.VEHICLE_ROW_GAP * _k))
	_style.set_content_margin_all(Feel.VEHICLE_PAD * _k)
	_style.set_border_width_all(maxi(1, roundi(Feel.PANEL_BORDER * _k / 2.0)))
	_style.set_corner_radius_all(roundi(Feel.PANEL_RADIUS * _k / 2.0))
	list.reset_size()
	var x := minf(button.position.x + (button.size.x - list.size.x) / 2.0, _right - list.size.x)   # 버튼 가운데, 라디오 판 쪽은 안 넘음
	list.position = Vector2(roundf(maxf(x, _left)), button.position.y + button.size.y + roundf(Feel.VEHICLE_LIST_GAP * _k))


## 금색 점: 목록이 닫혀 있고 지금 탈것 말고 강화할 수 있는 탈것이 있을 때
func _update_dot() -> void:
	var others := false
	for i in rows.size():
		others = others or (i != current and item(i).get("ready", false))
	dot.visible = others and not list.visible


## ▾ 그림 (글자 크기 f에 맞춘 아래 세모, 흰색 = 버튼 글자 색을 따라 icon 색)
static func arrow(f: int) -> ImageTexture:
	if not _arrows.has(f):
		var h := maxi(3, roundi(f * Feel.VEHICLE_ARROW))
		var img := Image.create_empty(h * 2 - 1, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in range(y, h * 2 - 1 - y):
				img.set_pixel(x, y, Color.WHITE)
		_arrows[f] = ImageTexture.create_from_image(img)
	return _arrows[f]


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", color)
	return l


## 숨으면 목록도 닫힘 (가게를 나가거나 작은 창이 되면)
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible and list != null:
		list.visible = false


## 목록 밖을 누르면 닫힘 (버튼은 버튼이 닫음). 누른 것은 아래로 그대로 감
func _input(e: InputEvent) -> void:
	if list.visible and e is InputEventMouseButton and e.pressed and not list.get_global_rect().has_point(e.position) \
			and not button.get_global_rect().has_point(e.position):
		list.visible = false
