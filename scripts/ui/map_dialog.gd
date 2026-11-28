## v11 U28 지도 창 (운전 화면·마을 [지도] 버튼 → 큰 화면 가운데). 그리기만: 동네 목록은 main.gd가 Company.map_list로 (open·refresh), 버튼은 신호만.
##   지도 그림 (Feel.MAP_ART 480x270, 없으면 도형: 시골·주택가·도시 땅 + 길 + 바다 + 구름) 위에 동네 씰 (Feel.MAP_SEALS):
##   연 동네 = seal_<id> (없으면 그 색 원), 안 연 동네 = seal_locked (없으면 회색 원 + 자물쇠), 구름 "?" = seal_unknown (다음 지역 예고),
##   보는 동네 씰 위 트럭 (seal_here, 없으면 도형). Esc·[닫기]. 처음 열 때 위 띠에 안내 한 줄 (show_hint)
## U32 씰에 마우스를 올리거나 누르면 씰 바로 옆 말풍선 (꼬리 달림, 오른쪽에 자리가 없으면 왼쪽): 잠긴 곳 = 이름 · 여는 조건 · 지금 값 (+ 창업 돈 막대) /
##   연 곳 = 이름 + [여기로 가기] (go_pressed) / 보는 동네 = "지금 여기예요" / 구름 = "아직 알 수 없는 곳". 올린 씰이 곧 고른 씰 (말풍선으로 마우스를 옮겨도 남음),
##   빈 곳을 누르면 닫힘. 아래 띠는 [닫기]만.
##   (U32 고침: 예전엔 보이는 동안 매 프레임 [여기로 가기]를 숨겼다 다시 보여서 누르고 떼는 사이에 누름이 지워짐 → 사람 클릭은 먹통. 이제 값이 바뀔 때만)
## U36 트럭마다 보이는 동네 (open·refresh의 maps = Company.truck_view_map 트럭 차례, truck = 지금 운전 화면 트럭): 트럭마다 그 동네 씰 위 트럭 표시
##   (같은 씰이면 나란히, 2대 이상이면 번호, 지금 트럭 말고는 흐리게), "지금 여기예요"·[여기로 가기]는 지금 트럭 기준 (보조 트럭이면 "2호차를 시골로")
## U30 고침 (지도 창 크게): 큰 화면 캔버스 전체 = 지도 (480×270 그림을 캔버스 정수배 그대로 1:1, 씰 32×32도 1:1, place()).
##   제목·처음 말풍선은 그림 위 왼쪽 위 띠, 조건 줄·[여기로 가기]·[닫기]는 그림 위 아래쪽 띠 (반투명 바탕)
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Truck = preload("res://scripts/ui/truck.gd")

signal go_pressed(id: String)
signal close_pressed

var entries: Array = []   ## Company.map_list (open·refresh)
var truck_maps: Array = []   ## U36 트럭마다 보이는 동네 id (비면 map_list의 viewing 하나)
var truck := 0               ## U36 [여기로 가기]가 바꾸는 트럭 (지금 운전 화면 트럭)
var nums: Array[Label] = []  ## U36 트럭 표시 번호 (2대 이상일 때, 글자 층)
var picked := ""          ## 누른 씰 ("" = 없음, "unknown" = 구름)
var hovered := ""         ## 마우스가 올라간 씰
var map: Control          ## 지도 칸
var bubble: PanelContainer   ## U32 씰 옆 말풍선 (info·bar·go_button)
var bubble_left := false     ## 말풍선이 씰 왼쪽 (오른쪽에 자리가 없어서)
var info: Label           ## 말풍선 글 (조건 / 이름 / 여기 / 알 수 없음)
var bar: ProgressBar      ## 창업 돈 막대 (조건이 agency일 때)
var go_button: Button     ## [여기로 가기]
var hint: Label           ## 처음 말풍선
var close_button: Button

var _band_style: StyleBoxFlat
var _bubble_style: StyleBoxFlat
var _top: PanelContainer      ## 왼쪽 위 띠: 제목 + 처음 말풍선
var _bottom: PanelContainer   ## 오른쪽 아래: [닫기]
var _top_box: VBoxContainer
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
	map.mouse_exited.connect(func():   # 말풍선 위로 옮겨도 고른 씰은 남음
		hovered = ""
		map.queue_redraw())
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
	_bottom.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_bottom.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_bottom)
	close_button = _button(_bottom)
	close_button.pressed.connect(close_pressed.emit)
	_bubble_style = StyleBoxFlat.new()
	_bubble_style.bg_color = Feel.COLOR_MAP_BUBBLE
	bubble = PanelContainer.new()   # 띠보다 위
	bubble.add_theme_stylebox_override("panel", _bubble_style)
	bubble.visible = false
	bubble.minimum_size_changed.connect(_place_bubble)   # 글 줄 수가 정해지면 다시 자리
	add_child(bubble)
	_info_box = VBoxContainer.new()
	bubble.add_child(_info_box)
	info = _label(_info_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	info.autowrap_mode = TextServer.AUTOWRAP_OFF   # 줄은 글에서 직접 나눔 (첫 줄 = 동네 이름. 자동 줄바꿈은 한글 낱말 가운데서 끊음)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.visible = false
	_info_box.add_child(bar)
	go_button = _button(_info_box)
	go_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	go_button.visible = false
	go_button.pressed.connect(func(): go_pressed.emit(picked))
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
	_bottom.offset_left = -m
	_bottom.offset_right = -m
	_bottom.offset_bottom = -m
	_bottom.offset_top = -m
	_place_bubble()


func retranslate() -> void:
	_title.text = tr("MAP_TITLE")
	hint.text = tr("MAP_HINT")
	go_button.text = tr("MAP_GO")
	close_button.text = tr("SETTINGS_CLOSE")
	_show_info()


## 연다 (list = Company.map_list). 고른 씰은 지움
func open(list: Array, maps: Array = [], t := 0) -> void:
	entries = list
	truck_maps = maps
	truck = t
	picked = ""
	hovered = ""
	visible = true
	_show_info()
	_place_nums()
	map.queue_redraw()


## 보이는 동안 매 프레임 (돈·순위가 바뀌면 조건 줄도)
func refresh(list: Array, maps: Array = [], t := 0) -> void:
	if list != entries or maps != truck_maps or t != truck:
		entries = list
		truck_maps = maps
		truck = t
		map.queue_redraw()
	_show_info()
	_place_nums()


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
			if h != "":   # 올린 씰 = 고른 씰 (말풍선의 [여기로 가기]까지 마우스를 옮길 수 있게)
				picked = h
			_show_info()
			map.queue_redraw()
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		picked = seal_at(mb.position / _k())
		_show_info()
		map.queue_redraw()
		accept_event()


## 말풍선 (고른 씰). 보이기·숨기기는 다 정한 뒤 한 번만 (매 프레임 부르니 껐다 켜면 버튼 누름이 지워짐)
func _show_info() -> void:
	if info == null:
		return
	var id := picked
	var text := ""
	var show_bar := false
	var show_go := false
	if id == "unknown":
		text = tr("MAP_UNKNOWN")
	elif id != "":
		var e := entry(id)
		var name := tr("CHAPTER_" + id.to_upper())
		if not e.get("unlocked", false):
			var need: Dictionary = e.get("need", {})
			match String(need.get("kind", "")):
				"agency":
					text = tr("MAP_NEED_AGENCY") % [name, Fmt.money(int(need["have"])), Fmt.money(int(need["target"]))]
					bar.max_value = maxf(1.0, float(need["target"]))
					bar.value = clampf(float(need["have"]), 0.0, bar.max_value)
					show_bar = true
				"rank1":   # v11 U61 앞 장 1위가 조건 (주택가 씰 = 시골 1위, 도시 씰 = 주택가 1위). 앞 장 = 지도 씰 차례 바로 앞
					var k := entries.map(func(x): return x["id"]).find(id)
					var prev := tr("CHAPTER_" + String(entries[k - 1]["id"]).to_upper()) if k >= 1 else ""
					text = tr("MAP_NEED_RANK1") % [name, prev, int(need["have"])] if int(need.get("have", 0)) > 0 else tr("MAP_NEED_RANK1_NONE") % [name, prev]
				_:
					text = tr("MAP_LOCKED") % name
		elif _viewing(id):
			text = tr("MAP_HERE") % name
		else:
			text = tr("MAP_OPEN") % name
			show_go = true
			go_button.text = tr("MAP_GO") if truck == 0 else tr("MAP_GO_TRUCK") % [tr("TRUCK_TAB_HELPER") % (truck + 1), name]
	info.text = text
	bar.visible = show_bar
	go_button.visible = show_go
	bubble.visible = id != ""
	_place_bubble()


## U36 지금 트럭이 보는 동네인가 (트럭 목록이 없으면 map_list의 viewing)
func _viewing(id: String) -> bool:
	return truck_maps[truck] == id if truck < truck_maps.size() else entry(id).get("viewing", false)


## 말풍선을 고른 씰 바로 옆에 (오른쪽, 캔버스 밖으로 나가면 왼쪽. 위아래는 씰 가운데에 맞추고 캔버스 안으로)
func _place_bubble() -> void:
	if bubble == null or not bubble.visible or not Feel.MAP_SEALS.has(picked):
		return
	bubble.size = Vector2.ZERO   # 내용 크기로
	var k := _k()
	var c: Vector2 = map.position + Feel.MAP_SEALS[picked] * k
	var off := (Feel.MAP_SEAL_RADIUS + Feel.MAP_BUBBLE_GAP) * k
	var m := Feel.MAP_BAND_MARGIN * _canvas_k
	var bs := bubble.size
	bubble_left = c.x + off + bs.x > size.x - m
	bubble.position = Vector2(c.x - off - bs.x if bubble_left else c.x + off, clampf(c.y - bs.y / 2.0, m, maxf(m, size.y - m - bs.y)))
	map.queue_redraw()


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
		if id == picked and bubble.visible:   # 말풍선 꼬리 (씰 끝 → 말풍선)
			var sgn := -1.0 if bubble_left else 1.0
			var top := (bubble.position.y - map.position.y) / k + Feel.MAP_BUBBLE_TAIL
			var y := clampf(c.y, top, maxf(top, (bubble.position.y + bubble.size.y - map.position.y) / k - Feel.MAP_BUBBLE_TAIL))
			var bx := c.x + sgn * (r + Feel.MAP_BUBBLE_GAP + 1.0)
			map.draw_colored_polygon(PackedVector2Array([c + Vector2(sgn * (r + 1.0), 0.0), Vector2(bx, y - Feel.MAP_BUBBLE_TAIL), Vector2(bx, y + Feel.MAP_BUBBLE_TAIL)]),
					Feel.COLOR_MAP_BUBBLE)
	_draw_trucks()


## U36 트럭 표시 자리 [[트럭 번호, 지도 칸 Rect2] …]: 보는 동네 씰 위 (같은 씰이면 나란히). 트럭 목록이 없으면 map_list의 viewing 하나
func truck_marks() -> Array:
	var maps := truck_maps.duplicate()
	if maps.is_empty():
		for e: Dictionary in entries:
			if e.get("viewing", false):
				maps.append(e["id"])
	var hs := Feel.MAP_HERE_SIZE
	var out := []
	for i in maps.size():
		if not Feel.MAP_SEALS.has(maps[i]):
			continue
		var same := range(maps.size()).filter(func(j): return maps[j] == maps[i])
		var c: Vector2 = Feel.MAP_SEALS[maps[i]] + Vector2((same.find(i) - (same.size() - 1) / 2.0) * (hs.x + 1.0), 0.0)
		out.append([i, Rect2(c + Vector2(-hs.x / 2.0, -Feel.MAP_SEAL_RADIUS - hs.y + Feel.MAP_HERE_LIFT), hs)])
	return out


## U36 트럭 번호 (2대 이상): 글자 층 Label을 트럭 표시 오른쪽 아래에 (지도 그림 위에는 글자를 안 그림)
func _place_nums() -> void:
	var marks := truck_marks()
	var want := marks.size() if marks.size() > 1 else 0
	var k := _k()
	while nums.size() < want:
		var l := Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_stylebox_override("normal", StyleBoxFlat.new())
		map.add_child(l)
		nums.append(l)
	for n in nums.size():
		var l := nums[n]
		l.visible = n < want
		if not l.visible:
			continue
		var i: int = marks[n][0]
		var hr: Rect2 = marks[n][1]
		l.text = str(i + 1)
		l.add_theme_color_override("font_color", Feel.COLOR_STAR if i == truck else Feel.COLOR_TEXT)   # 지금 트럭 번호는 금색
		l.add_theme_font_size_override("font_size", maxi(1, int(Feel.MAP_HERE_NUM_SIZE * k)))
		var st := l.get_theme_stylebox("normal") as StyleBoxFlat
		st.bg_color = Feel.COLOR_MAP_BUBBLE
		st.set_corner_radius_all(int(2.0 * k))
		st.content_margin_left = 1.5 * k
		st.content_margin_right = 1.5 * k
		l.reset_size()
		l.position = (Vector2(hr.end.x * k - l.size.x * 0.5, hr.position.y * k - l.size.y * 0.35)).round()


## U36 보는 동네 씰 위 트럭 (seal_here, 없으면 도형): 트럭마다 (truck_marks), 2대 이상이면 지금 트럭 말고는 흐리게. 번호는 _place_nums
func _draw_trucks() -> void:
	var here := _art(Feel.MAP_SEAL_DIR + "seal_here.png")
	var marks := truck_marks()
	for mk: Array in marks:
		var i: int = mk[0]
		var hr: Rect2 = mk[1]
		var tint := Color(1, 1, 1, 1.0 if i == truck or marks.size() == 1 else Feel.MAP_HERE_DIM)
		if here != null:
			map.draw_texture_rect(here, hr, false, tint)
		else:
			map.draw_rect(Rect2(hr.position + Vector2(0, 3), Vector2(11, 8)), Color(0.95, 0.95, 0.95) * tint)
			map.draw_rect(Rect2(hr.position + Vector2(11, 5), Vector2(5, 6)), Color(0.90, 0.35, 0.25) * tint)
			for wx: float in [3.0, 12.0]:
				map.draw_circle(hr.position + Vector2(wx, 12), 2.0, Color(0.15, 0.15, 0.18) * tint)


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
	for st: StyleBoxFlat in [_band_style, _bubble_style]:
		st.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
		st.set_content_margin_all(Feel.PANEL_PADDING * s * 0.6)
	_top_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_info_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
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
