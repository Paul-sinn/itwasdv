## v11 U27 택배 상자 그림 (도형, 글자 없음): 몸 + 테이프 띠 + 뚜껑. kind = "brown" (반송 택배) / "blue" (파란 테이프) / "gold" (황금) / "lost" (분실물).
## 연출 시간은 진짜 초 (게임 배속·멈춤과 상관없이).
## play() = 여는 연출: 흔들림 (Feel.BOX_SHAKE_SECONDS, 움직임 줄이기면 건너뜀) → 뚜껑이 열림 (BOX_LID_SECONDS) → opened 신호. 누르면 pressed (상자 줄 버튼으로 씀)
## 그림은 설계 크기(design) 좌표로 그리고 지금 크기만큼 늘림. art/style/book/box_<종류>.png가 있으면 그 그림을 정수배로 (위 Feel.BOX_ART_LID줄 = 뚜껑)
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Truck = preload("res://scripts/ui/truck.gd")

signal pressed
signal opened   ## 여는 연출이 끝남 (뚜껑이 다 열림)

var kind := "brown"
var dim := false        ## 0개 (흐린 색, 눌러도 됨 — 신호는 그대로)
var design := Feel.BOX_ROW_SIZE
var phase := "closed"   ## "closed" / "shake" / "lid" / "open" (확인용)
var _t := 0.0          ## 지금 단계가 시작된 뒤 진짜 초
var _from := 0         ## 지금 단계가 시작된 진짜 시각 (usec)
var _tex := {}         ## 종류 → 상자 그림 (없으면 null)


func _init(k := "brown", d := Feel.BOX_ROW_SIZE) -> void:
	kind = k
	design = d
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # 픽셀 그림 정수배
	set_process(false)


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()


## 닫힌 상자로 (종류 k)
func reset(k: String) -> void:
	kind = k
	phase = "closed"
	_t = 0.0
	set_process(false)
	queue_redraw()


## 여는 연출 시작 (흔들림 → 뚜껑 → opened)
func play() -> void:
	_t = 0.0
	_from = Time.get_ticks_usec()
	phase = "lid" if Prefs.get_value("ui/reduce_motion") else "shake"
	set_process(true)
	queue_redraw()


func _process(_delta: float) -> void:
	_t = (Time.get_ticks_usec() - _from) / 1000000.0
	if phase == "shake" and _t >= Feel.BOX_SHAKE_SECONDS:
		phase = "lid"
		_from = Time.get_ticks_usec()
		_t = 0.0
	elif phase == "lid" and _t >= Feel.BOX_LID_SECONDS:
		phase = "open"
		set_process(false)
		opened.emit()
	queue_redraw()


func _draw() -> void:
	var dx := sin(_t * TAU * Feel.BOX_SHAKE_HZ) * Feel.BOX_SHAKE_PX if phase == "shake" else 0.0
	var k := 0.0 if phase in ["closed", "shake"] else (1.0 if phase == "open" else clampf(_t / Feel.BOX_LID_SECONDS, 0.0, 1.0))
	if not _tex.has(kind):
		_tex[kind] = Truck.load_art(Feel.BOOK_ART_DIR + "box_" + kind + ".png")
	if _tex[kind] == null or dim:
		paint(self, Vector2.ZERO, size / design, design, kind, dim, k, dx)
		return
	# 그림: 정수배 px, 가운데. 몸 = 아래 줄, 뚜껑 = 위 BOX_ART_LID줄 (가운데 아래를 축으로 들리며 기울어짐, 도형 뚜껑과 같은 움직임)
	var t: Texture2D = _tex[kind]
	var a := Feel.BOX_ART
	var lid := float(Feel.BOX_ART_LID)
	var px := maxf(1.0, floorf(minf(size.x / a.x, size.y / a.y)))
	var at := ((size - a * px) / 2.0).floor() + Vector2(roundf(dx * size.x / design.x), 0.0)
	draw_texture_rect_region(t, Rect2(at + Vector2(0.0, lid * px), Vector2(a.x, a.y - lid) * px), Rect2(0.0, lid, a.x, a.y - lid))
	draw_set_transform(at + Vector2(a.x / 2.0, lid - k * a.y * 0.25) * px, -k * 0.6, Vector2.ONE)
	draw_texture_rect_region(t, Rect2(Vector2(-a.x / 2.0, -lid) * px, Vector2(a.x, lid) * px), Rect2(0.0, 0.0, a.x, lid))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 상자 하나를 ci에 그림 (U30 인벤토리 칸도 씀): at = 왼쪽 위, sc = 설계 크기 s → 그릴 크기 배수, k = 뚜껑 열린 정도 0~1, dx = 흔들림
static func paint(ci: CanvasItem, at: Vector2, sc: Vector2, s: Vector2, k_kind: String, dim: bool, k := 0.0, dx := 0.0) -> void:
	ci.draw_set_transform(at, 0.0, sc)
	var body: Color = Feel.COLOR_BOX_EMPTY if dim else Feel.COLOR_BOX[k_kind]
	var tape: Color = Feel.COLOR_BOX_EMPTY.lightened(0.2) if dim else Feel.COLOR_BOX_TAPE[k_kind]
	var lid_h := s.y * 0.22
	var box := Rect2(s.x * 0.1 + dx, s.y * 0.3, s.x * 0.8, s.y * 0.66)
	ci.draw_rect(box, body)
	ci.draw_rect(Rect2(box.position.x + box.size.x * 0.42, box.position.y, box.size.x * 0.16, box.size.y), tape)   # 세로 테이프
	if k_kind == "gold" and not dim:   # 황금: 반짝 점 두 개
		for p: Vector2 in [Vector2(0.25, 0.5), Vector2(0.72, 0.72)]:
			ci.draw_rect(Rect2(box.position + box.size * p, Vector2.ONE * maxf(1.0, s.x * 0.05)), Color.WHITE)
	if k_kind == "lost" and not dim:   # 분실물: 가운데 "?" 대신 흰 꼬리표
		ci.draw_rect(Rect2(box.position + box.size * Vector2(0.62, 0.15), box.size * Vector2(0.26, 0.3)), Color(0.98, 0.96, 0.88))
	# 뚜껑: 닫힘 = 상자 위에 얹힘, 열림 = 위로 들리며 기울어짐
	var lid := Rect2(-box.size.x * 0.52, -lid_h, box.size.x * 1.04, lid_h)
	ci.draw_set_transform(at + Vector2(box.position.x + box.size.x * 0.5, box.position.y - k * s.y * 0.18) * sc, -k * 0.6, sc)
	ci.draw_rect(lid, body.lightened(0.12))
	ci.draw_rect(Rect2(-box.size.x * 0.08, -lid_h, box.size.x * 0.16, lid_h), tape)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
