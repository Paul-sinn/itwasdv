## v11 U28 지도 창 (운전 화면·마을 [지도] 버튼 → 큰 화면 가운데). 그리기만: 동네 목록은 main.gd가 Company.map_list로 (open·refresh), 버튼은 신호만.
##   지도 그림 (Feel.MAP_ART 480x270, 없으면 도형: 시골·주택가·도시 땅 + 길 + 바다 + 구름) 위에 동네 씰 (Feel.MAP_SEALS):
##   연 동네 = seal_<id> (없으면 그 색 원), 안 연 동네 = seal_locked (없으면 회색 원 + 자물쇠), 구름 "?" = seal_unknown (다음 지역 예고),
##   보는 동네 씰 위 트럭 (seal_here, 없으면 도형). 씰에 마우스를 올리거나 누르면 아래 줄: 안 연 곳 = 여는 조건 (+ 창업 돈 막대), 이동 안 됨 /
##   연 곳 = 이름 + [여기로 가기] (go_pressed) / 구름 = "다음 지역은 준비 중이에요". 처음 열 때 말풍선 한 줄 (show_hint). Esc·[닫기]
## U30 고침 (지도 창 크게): 큰 화면 캔버스 전체 = 지도 (480×270 그림을 캔버스 정수배 그대로 1:1, 씰 32×32도 1:1, place()).
##   제목·처음 말풍선은 그림 위 왼쪽 위 띠, 조건 줄·[여기로 가기]·[닫기]는 그림 위 아래쪽 띠 (반투명 바탕)
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Truck = preload("res://scripts/ui/truck.gd")

signal go_pressed(id: String)
signal close_pressed

var entries: Array = []   ## Company.map_list (open·refresh)
var picked := ""          ## 누른 씰 ("" = 없음, "unknown" = 구름)
var hovered := ""         ## 마우스가 올라간 씰
var map: Control          ## 지도 칸
var info: Label           ## 씰 줄 (조건 / 이름 / 준비 중)
var bar: ProgressBar      ## 창업 돈 막대 (조건이 agency일 때)
var go_button: Button     ## [여기로 가기]
var hint: Label           ## 처음 말풍선
var close_button: Button

var _band_style: StyleBoxFlat
var _top: PanelContainer      ## 왼쪽 위 띠: 제목 + 처음 말풍선
var _bottom: PanelContainer   ## 아래 띠: 조건 줄 (+ 돈 막대) + [여기로 가기] [닫기]
var _top_box: VBoxContainer
var _row: HBoxContainer
var _info_box: VBoxContainer
var _title: Label
var _canvas_k := 1             ## 캔버스 정수배 (place)
var _tex := {}
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP   # 띠 사이를 눌러도 뒤 화면으로 안 감
	map = Control.new()
	map.clip_contents = true
	map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # 지도 480×270을 정수배로 키울 때 흐리지 않게
	map.mouse_filter = Control.MOUSE_FILTER_STOP
	map.draw.connect(_draw_map)
	map.gui_input.connect(_on_map_input)
	map.mouse_exited.connect(func():
		hovered = ""
		_show_info())
	add_child(map)
	_band_style = StyleBoxFlat.new()
	_band_style.bg_color = Feel.COLOR_MAP_BAND
	_top = PanelContainer.new()
	_top.add_theme_stylebox_override("panel", _band_style)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.minimum_size_changed.connect(_fit_top)   # 말풍선 줄 수가 정해지면 띠 높이를 거기에 맞춰 줄임 (컨테이너 밖이라 저절로 안 줄어듦)
	add_child(_top)
	_top_box = VBoxContainer.new()
	_top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.add_child(_top_box)
	_title = _label(_top_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	hint = _label(_top_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	hint.visible = false
	_bottom = PanelContainer.new()
	_bottom.add_theme_stylebox_override("panel", _band_style)
	_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN   # 글이 길어지면 위로 커짐
	add_child(_bottom)
	_row = HBoxContainer.new()
	_bottom.add_child(_row)
	_info_box = VBoxContainer.new()
	_info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_child(_info_box)
	info = _label(_info_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.visible = false
	_info_box.add_child(bar)
	go_button = _button(_row)
	go_button.pressed.connect(func(): go_pressed.emit(picked))
	close_button = _button(_row)
	close_button.pressed.connect(close_pressed.emit)
	retranslate()
	set_ui_scale(_scale)


## 캔버스 전체에 (main.gd가 화면 크기가 바뀔 때·열 때): rect = 캔버스, k = 캔버스 정수배 → 지도 그림 1:1
func place(rect: Rect2, k: int) -> void:
	_canvas_k = maxi(1, k)
	position = rect.position
	size = rect.size
	map.position = Vector2.ZERO
	map.size = Feel.MAP_CANVAS * _canvas_k
	_layout_bands()
	map.queue_redraw()


func _layout_bands() -> void:
	if _top == null:
		return
	var m := Feel.MAP_BAND_MARGIN * _canvas_k
	_top.position = Vector2(m, m)
	_top.custom_minimum_size.x = size.x * Feel.MAP_TOP_BAND_WIDTH
	_fit_top()
	_bottom.offset_left = m
	_bottom.offset_right = -m
	_bottom.offset_bottom = -m
	_bottom.offset_top = -m


func retranslate() -> void:
	_title.text = tr("MAP_TITLE")
	hint.text = tr("MAP_HINT")
	go_button.text = tr("MAP_GO")
	close_button.text = tr("SETTINGS_CLOSE")
	_show_info()


## 연다 (list = Company.map_list). 고른 씰은 지움
func open(list: Array) -> void:
	entries = list
	picked = ""
	hovered = ""
	visible = true
	_show_info()
	map.queue_redraw()


## 보이는 동안 매 프레임 (돈·순위가 바뀌면 조건 줄도)
func refresh(list: Array) -> void:
	if list != entries:
		entries = list
		map.queue_redraw()
	_show_info()


## 처음 말풍선 (main.gd: 설정 파일에 한 번)
func show_hint(on: bool) -> void:
	hint.visible = on
	_layout_bands()


func entry(id: String) -> Dictionary:
	for e: Dictionary in entries:
		if e["id"] == id:
			return e
	return {}


## 지도 칸 좌표 p (지도 그림 칸) 아래 씰 id ("" = 없음)
func seal_at(p: Vector2) -> String:
	for id: String in Feel.MAP_SEALS:
		if id != "unknown" and entry(id).is_empty():
			continue
		if p.distance_to(Feel.MAP_SEALS[id]) <= Feel.MAP_SEAL_RADIUS:
			return id
	return ""


## 씰 가운데의 창 좌표 (확인 스크립트가 누를 자리)
func seal_global(id: String) -> Vector2:
	return map.get_global_rect().position + Feel.MAP_SEALS[id] * _k()


func _k() -> float:
	return map.size.x / Feel.MAP_CANVAS.x if map.size.x > 0.0 else float(_canvas_k)


func _on_map_input(event: InputEvent) -> void:
	var mm := event as InputEventMouseMotion
	if mm != null:
		var h := seal_at(mm.position / _k())
		if h != hovered:
			hovered = h
			_show_info()
			map.queue_redraw()
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		picked = seal_at(mb.position / _k())
		_show_info()
		map.queue_redraw()
		accept_event()


## 아래 줄: 올린 씰이 먼저, 없으면 누른 씰
func _show_info() -> void:
	if info == null:
		return
	var id := hovered if hovered != "" else picked
	bar.visible = false
	go_button.visible = false
	if id == "":
		info.text = tr("MAP_PICK")
	elif id == "unknown":
		info.text = tr("MAP_UNKNOWN")
	else:
		var e := entry(id)
		var name := tr("CHAPTER_" + id.to_upper())
		if not e.get("unlocked", false):
			var need: Dictionary = e.get("need", {})
			match String(need.get("kind", "")):
				"agency":
					info.text = tr("MAP_NEED_AGENCY") % [name, Fmt.money(int(need["have"])), Fmt.money(int(need["target"]))]
					bar.max_value = maxf(1.0, float(need["target"]))
					bar.value = clampf(float(need["have"]), 0.0, bar.max_value)
					bar.visible = true
				"rank1":
					info.text = tr("MAP_NEED_RANK1") % [name, int(need["have"])] if int(need.get("have", 0)) > 0 else tr("MAP_NEED_RANK1_NONE") % name
				_:
					info.text = tr("MAP_LOCKED") % name
		elif e.get("viewing", false):
			info.text = tr("MAP_HERE") % name
		else:
			info.text = tr("MAP_OPEN") % name
			go_button.visible = id == picked   # 누른 연 동네만 [여기로 가기]


func _draw_map() -> void:
	var k := _k()
	map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * k)
	var t := _art(Feel.MAP_ART)
	if t != null:
		map.draw_texture_rect(t, Rect2(Vector2.ZERO, Feel.MAP_CANVAS), false)
	else:
		_draw_shape_map()
	for id: String in Feel.MAP_SEALS:
		var e := entry(id)
		if id != "unknown" and e.is_empty():
			continue
		var c: Vector2 = Feel.MAP_SEALS[id]
		var r := Feel.MAP_SEAL_RADIUS
		var locked: bool = id != "unknown" and not e.get("unlocked", false)
		var key := "unknown" if id == "unknown" else ("locked" if locked else id)
		var st := _art(Feel.MAP_SEAL_DIR + "seal_" + key + ".png")
		if id == picked or id == hovered:   # 고른·올린 씰: 테두리
			map.draw_circle(c, r + 3.0, Feel.COLOR_STAR)
		if st != null:
			map.draw_texture_rect(st, Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2.0), false)
		else:
			map.draw_circle(c, r, Feel.COLOR_MAP_SEAL[key])
			map.draw_arc(c, r - 2.0, 0.0, TAU, 24, Color(1, 1, 1, 0.6), 2.0)
			if locked:   # 자물쇠: 몸 + 고리
				map.draw_rect(Rect2(c + Vector2(-7, -2), Vector2(14, 11)), Color(0.95, 0.85, 0.40))
				map.draw_arc(c + Vector2(0, -3), 5.0, PI, TAU, 10, Color(0.95, 0.85, 0.40), 2.5)
			elif id == "unknown":   # 구름 세 덩이
				for o: Vector2 in [Vector2(-7, 2), Vector2(0, -3), Vector2(7, 2)]:
					map.draw_circle(c + o, 6.0, Feel.COLOR_MAP_CLOUD)
		if e.get("viewing", false):   # 보는 동네: 씰 위 트럭
			var here := _art(Feel.MAP_SEAL_DIR + "seal_here.png")
			var hs := Feel.MAP_HERE_SIZE
			var hr := Rect2(c + Vector2(-hs.x / 2.0, -r - hs.y + Feel.MAP_HERE_LIFT), hs)
			if here != null:
				map.draw_texture_rect(here, hr, false)
			else:
				map.draw_rect(Rect2(hr.position + Vector2(0, 3), Vector2(11, 8)), Color(0.95, 0.95, 0.95))
				map.draw_rect(Rect2(hr.position + Vector2(11, 5), Vector2(5, 6)), Color(0.90, 0.35, 0.25))
				for wx: float in [3.0, 12.0]:
					map.draw_circle(hr.position + Vector2(wx, 12), 2.0, Color(0.15, 0.15, 0.18))


## 도형 지도: 시골(왼쪽 아래)·주택가(가운데)·도시(오른쪽 위) 땅, 이어지는 길, 왼쪽 바다, 오른쪽 위 구름
func _draw_shape_map() -> void:
	var w := Feel.MAP_CANVAS
	map.draw_rect(Rect2(Vector2.ZERO, w), Feel.COLOR_MAP_LAND[0])
	map.draw_colored_polygon(PackedVector2Array([Vector2(150, 270), Vector2(170, 90), Vector2(330, 60), Vector2(340, 270)]), Feel.COLOR_MAP_LAND[1])
	map.draw_colored_polygon(PackedVector2Array([Vector2(300, 0), Vector2(480, 0), Vector2(480, 150), Vector2(310, 130)]), Feel.COLOR_MAP_LAND[2])
	map.draw_rect(Rect2(0, 0, 40, 270), Feel.COLOR_MAP_SEA)
	map.draw_polyline(PackedVector2Array([Feel.MAP_SEALS["rural"], Vector2(180, 175), Feel.MAP_SEALS["suburb"], Vector2(310, 110), Feel.MAP_SEALS["downtown"]]),
			Feel.COLOR_MAP_ROAD, 4.0)
	for o: Vector2 in [Vector2(420, 30), Vector2(455, 48), Vector2(440, 15), Vector2(470, 25)]:
		map.draw_circle(o, 18.0, Feel.COLOR_MAP_CLOUD)


func _art(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = Truck.load_art(path)
	return _tex[path]


## 왼쪽 위 띠를 내용 높이로 (최소 크기보다 작게 주면 최소 크기가 됨)
func _fit_top() -> void:
	_top.size = Vector2.ZERO


## 글자·띠 배수 (main.gd _ui_scale). 지도 크기는 place (캔버스 정수배)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _top == null:
		return
	_band_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_band_style.set_content_margin_all(Feel.PANEL_PADDING * s * 0.6)
	_top_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_row.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	bar.custom_minimum_size.y = Feel.XP_BAR_HEIGHT * s
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	_layout_bands()
	map.queue_redraw()


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_font_sizes[l] = font_size
	parent.add_child(l)
	return l


func _button(parent: Node) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	_font_sizes[b] = Feel.PANEL_BUTTON_SIZE
	parent.add_child(b)
	return b
