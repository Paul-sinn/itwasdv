## v11 U27 택배 보관함 칸 (보관함 창 box_dialog.gd와 물류센터 [보관함] 탭이 같이 씀). 그리기만: 값은 main.gd가 show_state·show_opened로 (Box 값),
## 버튼은 신호만 (main.gd가 Box.open·open_all·set_auto_open·분실물 창).
##   머리 "상자 12개 · 돌리기 무료권 3장" / 상자 줄 (반송·파란 테이프·황금 그림 + "×N", 0개면 흐림) / 여는 상자 (가운데, 흔들림 → 뚜껑 → 내용 줄이 하나씩) /
##   안내 ("상자를 눌러 열어 보세요" / "보관함이 비었어요") / [분실물 보기] (있을 때만) / [한 번에 다 열기] [자동 열기: 켜짐·꺼짐]
extends VBoxContainer

const Feel = preload("res://scripts/ui/feel.gd")
const BoxPicture = preload("res://scripts/ui/box_picture.gd")

signal open_pressed(kind: String)   ## 상자 줄 그림 (그 종류가 1개 이상일 때만)
signal open_all_pressed
signal auto_toggled(on: bool)
signal lost_pressed

var head: Label
var boxes := {}           ## 종류 → BoxPicture (상자 줄)
var count_labels := {}    ## 종류 → "×N"
var stage: BoxPicture     ## 여는 상자
var item_lines: Array[Label] = []   ## 지금 열린 상자 내용 줄 (보이는 차례대로)
var hint: Label
var lost_button: Button
var open_all_button: Button
var auto_button: Button
var counts := {}          ## 마지막 show_state 값 (종류 → 수)

var _items: VBoxContainer
var _row: HBoxContainer
var _reveal := -1        ## 뚜껑이 열린 진짜 시각 usec (-1 = 안 셈. 연출은 진짜 초)
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	head = _label(self, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_row)
	for k: String in Feel.BOX_KINDS:
		var col := VBoxContainer.new()
		_row.add_child(col)
		var pic := BoxPicture.new(k, Feel.BOX_ROW_SIZE)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pic.pressed.connect(func():
			if counts.get(k, 0) > 0:
				open_pressed.emit(k))
		col.add_child(pic)
		boxes[k] = pic
		var c := _label(col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_labels[k] = c
	stage = BoxPicture.new("brown", Feel.BOX_STAGE_SIZE)
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.visible = false
	stage.opened.connect(func(): _reveal = Time.get_ticks_usec())
	add_child(stage)
	_items = VBoxContainer.new()
	add_child(_items)
	hint = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	lost_button = _button(self)
	lost_button.pressed.connect(lost_pressed.emit)
	var buttons := HBoxContainer.new()
	add_child(buttons)
	open_all_button = _button(buttons)
	open_all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_all_button.pressed.connect(open_all_pressed.emit)
	auto_button = _button(buttons)
	auto_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_button.toggle_mode = true
	auto_button.toggled.connect(func(on):
		_auto_text()
		auto_toggled.emit(on))
	set_process(false)
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 다시)
func retranslate() -> void:
	open_all_button.text = tr("BOX_OPEN_ALL")
	lost_button.text = tr("LOST_BUTTON")
	_auto_text()


func _auto_text() -> void:
	auto_button.text = tr("BOX_AUTO_ON" if auto_button.button_pressed else "BOX_AUTO_OFF")


## 보관함 상태 (보이는 동안 매 프레임): n = 종류 → 수 (Box.count), tickets = 돌리기 무료권 (Box.tickets), auto = 자동 열기, lost = 분실물이 기다림
func show_state(n: Dictionary, tickets: int, auto: bool, lost: bool) -> void:
	counts = n
	var total := 0
	for k: String in Feel.BOX_KINDS:
		var c: int = n.get(k, 0)
		total += c
		count_labels[k].text = tr("BOX_COUNT") % c
		if boxes[k].dim != (c == 0):
			boxes[k].dim = c == 0
			boxes[k].queue_redraw()
	head.text = tr("BOX_HEAD") % [total, tickets]
	hint.text = tr("BOX_PICK" if total > 0 else "BOX_EMPTY")
	hint.visible = not stage.visible
	open_all_button.disabled = total == 0
	auto_button.set_pressed_no_signal(auto)
	_auto_text()
	lost_button.visible = lost


## 상자 하나(또는 다 열기)를 연 결과: 가운데 상자 그림이 흔들리고 뚜껑이 열린 뒤 lines가 하나씩 (main.gd가 글로 만든 내용 줄)
func show_opened(kind: String, lines: Array) -> void:
	for l in item_lines:
		_font_sizes.erase(l)
		l.queue_free()
	item_lines.clear()
	for t in lines:
		var l := _label(_items, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
		l.text = String(t)
		l.visible = false
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_lines.append(l)
	stage.visible = true
	hint.visible = false
	stage.reset(kind)
	stage.play()
	_reveal = -1
	set_process(true)


func _process(_delta: float) -> void:
	if _reveal < 0:
		return
	var since := (Time.get_ticks_usec() - _reveal) / 1000000.0
	var shown := 0
	for i in item_lines.size():
		var on := since >= i * Feel.BOX_ITEM_SECONDS
		item_lines[i].visible = on
		shown += int(on)
	if shown == item_lines.size():
		set_process(false)


## 내용 줄이 다 보였나 (확인용)
func revealed() -> bool:
	return stage.phase == "open" and item_lines.all(func(l): return l.visible)


func set_ui_scale(s: float) -> void:
	_scale = s
	if head == null:
		return
	add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_row.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	for k: String in boxes:
		boxes[k].custom_minimum_size = Feel.BOX_ROW_SIZE * s
	stage.custom_minimum_size = Feel.BOX_STAGE_SIZE * s
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_font_sizes[l] = font_size
	l.add_theme_font_size_override("font_size", maxi(1, int(roundf(font_size * _scale))))
	parent.add_child(l)
	return l


func _button(parent: Node) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	_font_sizes[b] = Feel.PANEL_BUTTON_SIZE
	parent.add_child(b)
	return b
