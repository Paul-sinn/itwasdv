## 처음 10분 안내 (v11 U19): 지금 할 일 자리를 빛나는 테두리 + 세모로 가리키고, 그 위(자리가 없거나 below면 아래)에 글 한 줄.
## 무엇을 어디에 가리킬지는 main.gd (_guide_step·_guide_target). 클릭은 그대로 아래로 (mouse_filter IGNORE). 큰 화면에서만
extends Control

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

var target := Rect2()   ## 가리키는 자리 (창 좌표). 크기 0이면 안 그림
var step := ""          ## 지금 단계 (확인용)
var label: Label        ## 글 한 줄
var _t := 0.0
var _k := 1.0           ## 글자·선 배수


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", Feel.COLOR_HINT_TEXT)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_HINT_BG
	bg.set_content_margin_all(Feel.GUIDE_PAD)
	bg.set_corner_radius_all(Feel.HINT_RADIUS)
	label.add_theme_stylebox_override("normal", bg)
	add_child(label)
	visible = false


## st 단계를 r 자리에 글 text로 가리킴 (k = 글자 배수). 빈 사각형이면 숨김
## below = 자리가 있어도 아래에 (v11 U41: 왼쪽 위 "다음 강화" 줄을 가리킬 때 위의 돈·배수 글을 안 가리게)
## clear = 아래에 둘 때 이것까지 비켜 그 밑에 (U44: 정비소 [강화] 바로 아래 "누른 횟수" 줄). 아래에 자리가 없으면 위로
func point(st: String, r: Rect2, text: String, k: float, below := false, clear := Rect2()) -> void:
	step = st
	visible = r.has_area()
	if not visible:
		return
	target = r
	_k = k
	label.text = text
	label.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.GUIDE_FONT_SIZE * k))))
	label.reset_size()
	var arrow := Feel.GUIDE_ARROW * k
	var gap := Feel.GUIDE_GAP * k
	var bottom := maxf(r.end.y, clear.end.y) if clear.has_area() else r.end.y
	var room_below := bottom + gap + arrow.y + label.size.y <= size.y
	var above := (not below or not room_below) and r.position.y - gap - arrow.y - label.size.y >= 0.0
	var y := r.position.y - gap - arrow.y - label.size.y if above else bottom + gap + arrow.y
	var x := clampf(r.get_center().x - label.size.x / 2.0, 0.0, maxf(0.0, size.x - label.size.x))
	label.position = Vector2(x, y)
	queue_redraw()


func hide_guide() -> void:
	step = ""
	visible = false


func _process(dt: float) -> void:
	if visible:
		_t += dt
		queue_redraw()


func _draw() -> void:
	var w := maxf(1.0, roundf(Feel.GUIDE_LINE * _k))
	var pulse := 1.0 if Prefs.get_value("ui/reduce_motion") else 0.6 + 0.4 * absf(sin(_t * TAU / Feel.GUIDE_PULSE_SECONDS))
	var c := Feel.COLOR_GUIDE
	c.a *= pulse
	draw_rect(target.grow(w * 1.5), c, false, w)
	var arrow := Feel.GUIDE_ARROW * _k
	var above := label.position.y < target.position.y
	var base := label.position.y + label.size.y if above else label.position.y   # 세모는 글 판에 붙음 (clear로 비켜 내려가도)
	var tip := Vector2(target.get_center().x, base + arrow.y if above else base - arrow.y)
	draw_colored_polygon(PackedVector2Array([tip, Vector2(tip.x - arrow.x / 2.0, base), Vector2(tip.x + arrow.x / 2.0, base)]), c)
