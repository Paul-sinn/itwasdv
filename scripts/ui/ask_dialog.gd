## v11 U25 묻는 창 (큰 화면 가운데): 제목 / 글 / 작은 줄 (남은 시간 등, 비면 숨김) / [예] [아니요].
##   장거리 의뢰 전화 ("장거리 의뢰가 들어왔어요…" [받기] [거절] + 남은 시간)와
##   끄기·[도시 진출] 경고 ("의뢰가 실패합니다. 계속 진행하시겠습니까?" [계속] [취소])가 같이 씀. 버튼은 신호만 (main.gd가 reason을 보고 처리)
## v11 U26: 제목 아래 작은 그림 (pic = SideView.thumb: 그 지역 한 장면, Feel.LONG_THUMB_CROP 칸을 LONG_THUMB_WIDTH 폭으로). 없으면 숨김
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")

signal yes_pressed
signal no_pressed
signal close_pressed   ## v11 U107 ③ [×] (의뢰 전화만: 닫아도 의뢰는 아이콘에 남음)

var reason := ""   ## 누가 열었나 (main.gd: "call" = 의뢰 전화, "quit" = 끄기, "leave" = [도시 진출])
var yes_button: Button
var no_button: Button
var close_button: Button   ## U107 제목 줄 오른쪽 [×] (open 뒤 main이 의뢰 전화일 때만 보이게)

var _style: StyleBoxFlat
var _box: VBoxContainer
var _row: HBoxContainer
var _title: Label
var _text: Label
var _note: Label
var _pic: Control       ## U26 작은 그림 (pic_parts를 그림)
var pic_parts: Array = []   ## [[그림, 캔버스 칸, 색], …] (SideView.thumb)
var _font_sizes := {}   ## 글자 → 배수 곱하기 전 크기
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(Feel.PANEL_TITLE_SIZE)
	var head := HBoxContainer.new()   # U107 [제목 | ×]
	_box.add_child(head)
	_box.remove_child(_title)
	head.add_child(_title)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button = Button.new()
	close_button.text = "×"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_font_sizes[close_button] = Feel.PANEL_BUTTON_SIZE
	head.add_child(close_button)
	close_button.pressed.connect(close_pressed.emit)
	_pic = Control.new()
	_pic.clip_contents = true   # 옆 화면 조각은 캔버스보다 넓음 → 칸 밖은 잘라 냄
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pic.draw.connect(_draw_pic)
	_box.add_child(_pic)
	_text = _label(Feel.PANEL_TEXT_SIZE)
	_text.add_theme_color_override("font_color", Feel.COLOR_TEXT)
	_note = _label(Feel.PANEL_SMALL_SIZE)
	_note.add_theme_color_override("font_color", Feel.COLOR_DIM)
	_row = HBoxContainer.new()
	_box.add_child(_row)
	yes_button = _button()
	yes_button.pressed.connect(yes_pressed.emit)
	no_button = _button()
	no_button.pressed.connect(no_pressed.emit)
	set_ui_scale(_scale)


## 글은 번역된 채로 받음 (언어를 바꾸면 main.gd가 다시 엶). color = 제목·테두리, pic = 작은 그림 (SideView.thumb, 없으면 [])
func open(why: String, title: String, text: String, yes: String, no: String, color: Color, pic := []) -> void:
	reason = why
	pic_parts = pic
	_pic.visible = not pic.is_empty()
	_pic.queue_redraw()
	_title.text = title
	_title.add_theme_color_override("font_color", color)
	_style.border_color = color
	_text.text = text
	yes_button.text = yes
	no_button.text = no
	set_note("")
	close_button.visible = false
	visible = true
	reset_size()


## 작은 줄 (보이는 동안 매 프레임 바꿔도 됨. 같은 글이면 그대로)
func set_note(t: String) -> void:
	if _note.text == t and _note.visible == (t != ""):
		return
	_note.text = t
	_note.visible = t != ""
	reset_size()


## 크기 배수 (1 = v0 패널 크기 기준. 요일 고르는 창과 같은 폭·테두리)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_pic.custom_minimum_size = Feel.LONG_THUMB_CROP.size * (Feel.LONG_THUMB_WIDTH * s / Feel.LONG_THUMB_CROP.size.x)
	_pic.queue_redraw()
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER_DANGER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	for box: BoxContainer in [_box, _row]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


## 작은 그림: 옆 화면 캔버스 칸 Feel.LONG_THUMB_CROP을 _pic 크기로 (층마다 그 색을 곱해서)
func _draw_pic() -> void:
	var k := _pic.size.x / Feel.LONG_THUMB_CROP.size.x
	_pic.draw_rect(Rect2(Vector2.ZERO, _pic.size), Feel.COLOR_PANEL_BG.darkened(0.3))
	for p: Array in pic_parts:
		var r: Rect2 = p[1]
		_pic.draw_texture_rect(p[0], Rect2((r.position - Feel.LONG_THUMB_CROP.position) * k, r.size * k), false, p[2])


func _label(font_size: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_font_sizes[l] = font_size
	_box.add_child(l)
	return l


func _button() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[b] = Feel.PANEL_BUTTON_SIZE
	_row.add_child(b)
	return b
