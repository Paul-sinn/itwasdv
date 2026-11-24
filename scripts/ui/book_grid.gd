## v11 U31 택배 도감 칸 (그리기·마우스만, 값은 box_tab.gd가 넣음): Feel.BOOK_GRID 5×4 = 물건 20종 (Box.book 차례).
##   칸마다 물건 그림 (art/style/book/<id>.png 16×16, 없으면 도형 — 색은 id마다), 안 모은 것은 그림자, 오른쪽 위 수,
##   단계 별 4개 (채운 별 = 단계), 다음 단계까지 막대 (맥스면 꽉 찬 금색). 칸 크기는 캔버스 칸 × 캔버스 정수배 (set_scale_k)
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Truck = preload("res://scripts/ui/truck.gd")

signal hovered(index: int)   ## -1 = 칸 밖

var entries: Array = []   ## Box.book 결과 [{ id, count, step, next }]
var hover := -1
var k := 1.0
var _tex := {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # 픽셀 그림을 정수배로 키울 때 흐리지 않게


func set_scale_k(s: float) -> void:
	k = s
	var c := Feel.BOOK_CELL
	custom_minimum_size = Vector2(Feel.BOOK_GRID.x * c.x + (Feel.BOOK_GRID.x - 1) * Feel.BOX_CELL_GAP, Feel.BOOK_GRID.y * c.y + (Feel.BOOK_GRID.y - 1) * Feel.BOX_CELL_GAP) * k
	queue_redraw()


func cell_rect(i: int) -> Rect2:
	var c := Feel.BOOK_CELL
	var step := c + Vector2.ONE * Feel.BOX_CELL_GAP
	return Rect2(Vector2(i % Feel.BOOK_GRID.x, floori(float(i) / Feel.BOOK_GRID.x)) * step * k, c * k)


func cell_global(i: int) -> Vector2:
	return get_global_rect().position + cell_rect(i).get_center()


func cell_at(p: Vector2) -> int:
	for i in Feel.BOOK_GRID.x * Feel.BOOK_GRID.y:
		if cell_rect(i).has_point(p):
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	var mm := event as InputEventMouseMotion
	if mm != null:
		_set_hover(cell_at(mm.position))


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_set_hover(-1)


func _set_hover(i: int) -> void:
	if i != hover:
		hover = i
		queue_redraw()
		hovered.emit(i)


func _draw() -> void:
	for i in Feel.BOOK_GRID.x * Feel.BOOK_GRID.y:
		var r := cell_rect(i)
		draw_rect(r, Feel.COLOR_BOX_CELL)
		if i == hover and i < entries.size():
			draw_rect(r, Feel.COLOR_STAR, false, maxf(1.0, k))
		if i >= entries.size():
			continue
		var e: Dictionary = entries[i]
		var have: bool = int(e["count"]) > 0
		var pic := Rect2(r.position + Feel.BOOK_PIC_AT * k, Feel.BOOK_PIC * k)
		var t := _art(String(e["id"]))
		var shade := Color.WHITE if have else Feel.COLOR_BOOK_SHADOW
		if t != null:
			draw_texture_rect(t, pic, false, shade)
		else:   # 도형: id마다 다른 색 동그라미 + 작은 몸통
			var col: Color = Color.from_hsv(float(absi(hash(e["id"])) % 360) / 360.0, 0.55, 0.9) if have else Feel.COLOR_BOOK_SHADOW
			draw_circle(pic.get_center() - Vector2(0, pic.size.y * 0.12), pic.size.x * 0.3, col)
			draw_rect(Rect2(pic.position + pic.size * Vector2(0.25, 0.6), pic.size * Vector2(0.5, 0.3)), col.darkened(0.2))
		if have:
			_count(r, int(e["count"]))
		# 단계 별 4개
		var star := Feel.BOOK_STAR * k
		var total_w := star * 4 + k * 3
		var x0 := r.position.x + (r.size.x - total_w) / 2.0
		var y := r.position.y + Feel.BOOK_STAR_Y * k
		for s in 4:
			var c := Vector2(x0 + s * (star + k) + star / 2.0, y + star / 2.0)
			var lit := int(e["step"]) > s
			_star(c, star / 2.0, Feel.COLOR_STAR if lit else Feel.COLOR_BOX_EMPTY)
		# 다음 단계까지 막대
		var bar := Rect2(r.position.x + 2.0 * k, r.position.y + Feel.BOOK_BAR_Y * k, r.size.x - 4.0 * k, maxf(1.0, k * 1.5))
		draw_rect(bar, Feel.COLOR_BOX_EMPTY.darkened(0.3))
		var next := int(e["next"])
		var f := 1.0 if next <= 0 else clampf(float(e["count"]) / next, 0.0, 1.0)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * f, bar.size.y)), Feel.COLOR_STAR if next <= 0 else Feel.COLOR_BOOK_BAR)


func _star(c: Vector2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for j in 10:
		var a := -PI / 2.0 + j * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (rad if j % 2 == 0 else rad * 0.45))
	draw_colored_polygon(pts, col)


func _count(r: Rect2, n: int) -> void:
	var font := ThemeDB.fallback_font
	var fs := maxi(1, int(roundf(Feel.BOX_COUNT_SIZE * k)))
	var t := str(n)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := Vector2(r.end.x - w - k, r.position.y + fs)
	draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, int(roundf(k))), Color.BLACK)
	draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Feel.COLOR_TEXT)


func _art(id: String) -> Texture2D:
	if not _tex.has(id):
		_tex[id] = Truck.load_art(Feel.BOOK_ART_DIR + id + ".png")
	return _tex[id]
