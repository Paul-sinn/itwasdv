## 띠 오른쪽 위 작은 아이콘 (v7-bal): 편지봉투(NPC가 온 날. 느낌표 = 아직 안 열어 봄) / 전화(급송 벨. 아래 남은 시간 막대).
## v9: 전화는 주간 예고 전화도 같이 씀 (그때는 막대 없음: bar = false). v10c U2: 전화번호부도, 새 명함이면 전화에도 느낌표
## v11 U27: 택배 보관함 ("box"): 상자 + 오른쪽 아래 쌓인 수 (count, 0이면 안 씀) + 황금·파랑이 있으면 왼쪽 위 색 점 (dot)
## 임시 그림 (코드로 그리는 도형, 글자 없음. 보관함 수만 숫자). 누르면 pressed. 크기·자리는 town.gd가 동네 글자 배수에 맞춰 정함.
## 그림은 설계 크기(Feel.TOWN_ICON_SIZE) 좌표로 그리고 지금 크기만큼 늘림
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

signal pressed

var kind := "letter"   ## "letter" / "phone" / "box" (U27)
var alert := false     ## 느낌표 (편지봉투: 안 열어 봄, 전화: 새 명함. set_alert)
var ratio := 1.0       ## 전화 벨 남은 시간 비율 1 → 0 (set_ratio)
var bar := true        ## 전화 아래 남은 시간 막대 (급송 벨일 때만. set_bar)
var count := 0         ## U27 보관함 상자 수 (set_box)
var dot := Color.TRANSPARENT   ## U27 황금·파란 상자가 있으면 그 색 (없으면 투명)


func _init(k: String) -> void:
	kind = k
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	visible = false


## v11 U107 ③ 벨이 처음 울리는 동안 좌우로 흔들림 (town.set_rush). 움직임 줄이기면 안 흔들림
var wiggle := false


func _process(_dt: float) -> void:
	var on: bool = wiggle and not Prefs.get_value("ui/reduce_motion")
	pivot_offset = size / 2.0
	rotation = sin(Time.get_ticks_msec() / 1000.0 * TAU * Feel.PHONE_WIGGLE_HZ) * deg_to_rad(Feel.PHONE_WIGGLE_DEG) if on else 0.0


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()


func set_alert(on: bool) -> void:
	if alert != on:
		alert = on
		queue_redraw()


func set_bar(on: bool) -> void:
	if bar != on:
		bar = on
		queue_redraw()


## U27 보관함: 상자 수 + 색 점 (같으면 안 그림)
func set_box(n: int, c: Color) -> void:
	if count != n or dot != c:
		count = n
		dot = c
		queue_redraw()


func set_ratio(r: float) -> void:
	r = clampf(r, 0.0, 1.0)
	if not is_equal_approx(ratio, r):
		ratio = r
		queue_redraw()


func _draw() -> void:
	var s := Feel.TOWN_ICON_SIZE
	draw_set_transform(Vector2.ZERO, 0.0, size / s)
	if kind == "phone":
		# 바탕 + 수화기(위가 둥근 굵은 호, 양 끝 귀·입 대는 곳) + 아래 남은 시간 막대
		draw_rect(Rect2(Vector2.ZERO, s), Feel.COLOR_RUSH_BUTTON)
		var c := Vector2(s.x / 2.0, s.y * 0.62)
		var rad := s.x * 0.28
		draw_arc(c, rad, PI, TAU, 12, Feel.COLOR_TEXT, s.y * 0.16, true)
		for side in [-1.0, 1.0]:
			draw_rect(Rect2(c.x + side * rad - s.x * 0.1, c.y - s.y * 0.04, s.x * 0.2, s.y * 0.2), Feel.COLOR_TEXT)
		if bar:
			var h := s.y * Feel.TOWN_ICON_BAR
			draw_rect(Rect2(0, s.y - h, s.x, h), Feel.COLOR_RUSH_BAR_BG)
			draw_rect(Rect2(0, s.y - h, s.x * ratio, h), Feel.COLOR_RUSH_BG)
	elif kind == "box":
		# 상자 (몸 + 테이프 + 뚜껑 줄) + 오른쪽 아래 수 + 왼쪽 위 색 점
		var body := Rect2(s.x * 0.12, s.y * 0.3, s.x * 0.62, s.y * 0.62)
		draw_rect(body, Feel.COLOR_BOX["brown"])
		draw_rect(Rect2(body.position.x - s.x * 0.03, body.position.y - s.y * 0.12, body.size.x + s.x * 0.06, s.y * 0.14), Feel.COLOR_BOX["brown"].lightened(0.12))
		draw_rect(Rect2(body.get_center().x - s.x * 0.05, body.position.y - s.y * 0.12, s.x * 0.1, body.size.y + s.y * 0.12), Feel.COLOR_BOX_TAPE["brown"])
		if dot.a > 0.0:
			draw_circle(Vector2(s.x * 0.12, s.y * 0.2), s.y * 0.17, dot, true, -1.0, true)
		if count > 0:
			var font := ThemeDB.fallback_font
			var fs := int(s.y * 0.55)
			var t := str(mini(count, 999))
			var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string_outline(font, Vector2(s.x - w, s.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color.BLACK)
			draw_string(font, Vector2(s.x - w, s.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Feel.COLOR_TEXT)
	else:
		# 봉투 (오른쪽 위에 느낌표 자리를 남김): 종이 + 테두리 + 접힌 덮개 V
		var body := Rect2(0, s.y * 0.22, s.x * 0.84, s.y * 0.78)
		draw_rect(body, Feel.COLOR_LETTER)
		draw_rect(body, Feel.COLOR_LETTER_LINE, false, 1.0)
		draw_polyline(PackedVector2Array([body.position, Vector2(body.get_center().x, body.position.y + body.size.y * 0.55),
				Vector2(body.end.x, body.position.y)]), Feel.COLOR_LETTER_LINE, 1.2, true)
	if alert:   # 오른쪽 위 빨간 동그라미 + 흰 "!" (막대 + 점)
		var at := Vector2(s.x - s.y * 0.26, s.y * 0.26)
		var r := s.y * 0.26
		draw_circle(at, r, Feel.COLOR_ALERT, true, -1.0, true)
		draw_rect(Rect2(at.x - r * 0.14, at.y - r * 0.62, r * 0.28, r * 0.78), Feel.COLOR_TEXT)
		draw_rect(Rect2(at.x - r * 0.14, at.y + r * 0.32, r * 0.28, r * 0.28), Feel.COLOR_TEXT)
