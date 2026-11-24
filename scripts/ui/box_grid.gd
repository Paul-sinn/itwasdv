## v11 U30 보관함 인벤토리 칸 (그리기·마우스만, 값은 box_tab.gd가 넣음):
##   위 "가진 것" 묶음 줄 (Feel.BOX_STACKS: 돌리기 무료권·스페어 엔진·명장 호출권, 한 종류 한 칸, 오른쪽 아래 수) +
##   아래 Feel.BOX_GRID 10×10 상자 칸 (Box.list 차례대로 왼쪽 위부터, 칸마다 상자 그림 = art/style/book/box_<종류>.png 1:1 (없으면 BoxPicture.paint 도형), 분실물도 한 칸).
##   묶음 줄은 늘 따로 (상자 100칸은 상자만: 지시서 "칸이 모자라면 묶음 칸을 머리 줄로 — 화면이 정함" → 늘 머리 줄로 정함).
##   기다리는 분실물도 머리 줄 묶음 뒤 한 칸 (상자가 100개 꽉 차도 칸이 있게). 칸 크기는 캔버스 칸 Feel.BOX_CELL × 캔버스 정수배 (set_scale_k)
##   칸 = { "where": "box"|"stack", "index": int } (stack index = stacks.size()이면 분실물 칸). 마우스를 올리면 hovered, 누르면 pressed.
##   fly() = 연 내용이 묶음 칸으로 날아감 (진짜 초)
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const BoxPicture = preload("res://scripts/ui/box_picture.gd")
const Truck = preload("res://scripts/ui/truck.gd")

signal hovered(cell: Dictionary)   ## {} = 칸 밖
signal pressed(cell: Dictionary)

var cells: Array = []    ## 상자 칸 [{ kind, id }] (Box.list에서 분실물 뺀 것, 같은 차례)
var stacks: Array = []   ## [[묶음 id, 수], …] (Feel.BOX_STACKS 차례)
var lost := false        ## 기다리는 분실물 (머리 줄 묶음 뒤 한 칸)
var held := {}           ## 묶음 id → 아직 날아오는 중인 수 (날아가기가 끝날 때까지 칸 수에서 뺌)
var hover := {}
var k := 1.0             ## 설계 단위 → 지금 크기 배수 (창 배수)
var _flies := []         ## [{ "id": 묶음 id, "t0": usec }]
var _tex := {}           ## 상자 종류 → 그림 (없으면 null)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # 픽셀 그림을 정수배로 키울 때 흐리지 않게
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_process(false)


func set_scale_k(s: float) -> void:
	k = s
	custom_minimum_size = _design_size() * k
	queue_redraw()


func _design_size() -> Vector2:
	var step := Feel.BOX_CELL + Feel.BOX_CELL_GAP
	return Vector2(Feel.BOX_GRID.x * step - Feel.BOX_CELL_GAP, Feel.BOX_CELL + Feel.BOX_STACK_GAP + Feel.BOX_GRID.y * step - Feel.BOX_CELL_GAP)


## 칸 자리 (이 Control 안 좌표)
func cell_rect(cell: Dictionary) -> Rect2:
	var step := (Feel.BOX_CELL + Feel.BOX_CELL_GAP) * k
	var c := Feel.BOX_CELL * k
	var i: int = cell.get("index", 0)
	if cell.get("where", "") == "stack":
		return Rect2(i * step, 0, c, c)
	var top := (Feel.BOX_CELL + Feel.BOX_STACK_GAP) * k
	return Rect2((i % Feel.BOX_GRID.x) * step, top + floori(float(i) / Feel.BOX_GRID.x) * step, c, c)


func cell_global(cell: Dictionary) -> Vector2:
	return get_global_rect().position + cell_rect(cell).get_center()


## 분실물 칸 (머리 줄 묶음 뒤)
func lost_cell() -> Dictionary:
	return { "where": "stack", "index": stacks.size() }


## p 자리의 칸 (빈 상자 칸도 칸. 머리 줄은 있는 묶음·분실물만). 칸 밖이면 {}
func cell_at(p: Vector2) -> Dictionary:
	for i in stacks.size() + int(lost):
		if cell_rect({ "where": "stack", "index": i }).has_point(p):
			return { "where": "stack", "index": i }
	for i in Feel.BOX_GRID.x * Feel.BOX_GRID.y:
		if cell_rect({ "where": "box", "index": i }).has_point(p):
			return { "where": "box", "index": i }
	return {}


func _gui_input(event: InputEvent) -> void:
	var mm := event as InputEventMouseMotion
	if mm != null:
		_set_hover(cell_at(mm.position))
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var c := cell_at(mb.position)
		_set_hover(c)
		if not c.is_empty():
			pressed.emit(c)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_set_hover({})


func _set_hover(c: Dictionary) -> void:
	if c != hover:
		hover = c
		queue_redraw()
		hovered.emit(c)


## 연 내용이 가운데에서 묶음 칸으로 날아감 (ids = 묶음 id 목록, 없는 id는 건너뜀). 다 날아오면 held를 비움 (칸 수가 그때 늘어 보임)
func fly(ids: Array) -> void:
	var t0 := Time.get_ticks_usec()
	for id in ids:
		if Feel.BOX_STACKS.has(id):
			_flies.append({ "id": id, "t0": t0 })
	if _flies.is_empty():
		held = {}
	set_process(not _flies.is_empty())
	queue_redraw()


func flying() -> bool:
	return not _flies.is_empty()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	_flies = _flies.filter(func(f): return (now - f["t0"]) / 1000000.0 < Feel.BOX_FLY_SECONDS)
	if _flies.is_empty():
		held = {}
	set_process(not _flies.is_empty())
	queue_redraw()


func _draw() -> void:
	var c := Feel.BOX_CELL * k
	var pad := Feel.BOX_CELL_PAD * k
	for i in stacks.size():
		var r := cell_rect({ "where": "stack", "index": i })
		_cell_bg(r, { "where": "stack", "index": i } == hover)
		var n: int = maxi(0, int(stacks[i][1]) - int(held.get(stacks[i][0], 0)))
		_stack_icon(String(stacks[i][0]), r.grow(-pad), n == 0)
		_count(r, n)
	if lost:
		var r := cell_rect(lost_cell())
		_cell_bg(r, lost_cell() == hover)
		_box(r, "lost")
	for i in Feel.BOX_GRID.x * Feel.BOX_GRID.y:
		var r := cell_rect({ "where": "box", "index": i })
		_cell_bg(r, { "where": "box", "index": i } == hover and i < cells.size())
		if i < cells.size():
			_box(r, String(cells[i]["kind"]))
	# 날아가는 내용: 상자 칸 가운데 → 묶음 칸
	var from := cell_rect({ "where": "box", "index": (Feel.BOX_GRID.y >> 1) * Feel.BOX_GRID.x + (Feel.BOX_GRID.x >> 1) }).position
	var now := Time.get_ticks_usec()
	for f: Dictionary in _flies:
		var at := Feel.BOX_STACKS.find(f["id"])
		var to := cell_rect({ "where": "stack", "index": at }).position
		var t := clampf((now - f["t0"]) / 1000000.0 / Feel.BOX_FLY_SECONDS, 0.0, 1.0)
		var p := from.lerp(to, t * t)   # 처음엔 천천히, 묶음 칸에 가까울수록 빨리
		_stack_icon(f["id"], Rect2(p, Vector2.ONE * c).grow(-pad), false)


## 상자 칸 그림: box_<종류>.png를 칸 가운데 1:1 × 캔버스 배수 (없으면 도형)
func _box(r: Rect2, kind: String) -> void:
	if not _tex.has(kind):
		_tex[kind] = Truck.load_art(Feel.BOOK_ART_DIR + "box_" + kind + ".png")
	var t: Texture2D = _tex[kind]
	if t == null:
		var inner := r.grow(-Feel.BOX_CELL_PAD * k)
		BoxPicture.paint(self, inner.position, Vector2.ONE, inner.size, kind, false)
		return
	draw_texture_rect(t, Rect2(r.get_center() - Feel.BOX_ART * k / 2.0, Feel.BOX_ART * k), false)


func _cell_bg(r: Rect2, lit: bool) -> void:
	draw_rect(r, Feel.COLOR_BOX_CELL)
	if lit:
		draw_rect(r, Feel.COLOR_STAR, false, maxf(1.0, k))


## 묶음 그림 (도형): 무료권 = 노란 표 + 가운데 구멍, 스페어 = 회색 엔진 덩어리, 명장 호출권 = 빨간 원 + 흰 별
func _stack_icon(id: String, r: Rect2, dim: bool) -> void:
	var col: Color = Feel.COLOR_BOX_EMPTY if dim else Feel.COLOR_BOX_STACK[id]
	match id:
		"ticket":
			var t := Rect2(r.position + r.size * Vector2(0.0, 0.22), r.size * Vector2(1.0, 0.56))
			draw_rect(t, col)
			draw_circle(t.position + Vector2(t.size.x * 0.5, 0.0), t.size.y * 0.18, Feel.COLOR_BOX_CELL)
			draw_circle(t.position + Vector2(t.size.x * 0.5, t.size.y), t.size.y * 0.18, Feel.COLOR_BOX_CELL)
		"spare":
			draw_rect(Rect2(r.position + r.size * Vector2(0.1, 0.3), r.size * Vector2(0.8, 0.6)), col)
			draw_rect(Rect2(r.position + r.size * Vector2(0.25, 0.12), r.size * Vector2(0.5, 0.2)), col.darkened(0.25))
		"call":
			draw_circle(r.get_center(), minf(r.size.x, r.size.y) * 0.45, col)
			draw_circle(r.get_center(), minf(r.size.x, r.size.y) * 0.16, Color.WHITE)


func _count(r: Rect2, n: int) -> void:
	var font := ThemeDB.fallback_font
	var fs := maxi(1, int(roundf(Feel.BOX_COUNT_SIZE * k)))
	var t := str(n)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := Vector2(r.end.x - w - k, r.end.y - k)
	draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, int(roundf(k))), Color.BLACK)
	draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Feel.COLOR_TEXT)
