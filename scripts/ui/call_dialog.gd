## 주간 예고 전화 창 (v9): 띠·큰 화면의 전화 아이콘(급송 벨이 없을 때)을 누르면 큰 화면 가운데 뜬다.
##   "전화가 왔어요" / "이번 주에 ○○님이 방문할 예정이에요. 무슨 요일이 좋아요?" / 남은 요일 버튼 (오늘 ~ 일요일만) / 안내 / [나중에 고를게요]
## 고르면 신호만 → main.gd → Visitor.pick_day (고르면 못 바꿈). 안 고르고 닫아도 전화는 그 주 내내 남아 있음
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const NpcDialog = preload("res://scripts/ui/npc_dialog.gd")

signal day_picked(day: int)   ## 0 = 월 … 6 = 일
signal close_pressed

var who := ""                         ## 전화한 NPC id
var day_buttons: Array[Button] = []   ## 7개 (고를 수 있는 요일만 보임)
var later_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _row: HBoxContainer
var _title: Label
var _ask: Label
var _note: Label
var _font_sizes := {}   ## 글자 → 배수 곱하기 전 크기
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	add_theme_stylebox_override("panel", _style)

	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(Feel.PANEL_TITLE_SIZE, Feel.COLOR_MASTER)
	_ask = _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_row = HBoxContainer.new()
	_box.add_child(_row)
	for d in 7:
		var b := _button(_row, Feel.MASTER_DAY_BUTTON_SIZE)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(day_picked.emit.bind(d))
		day_buttons.append(b)
	_note = _label(Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	later_button = _button(_box, Feel.PANEL_BUTTON_SIZE)
	later_button.pressed.connect(close_pressed.emit)
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름. 열려 있으면 main이 open을 다시 불러 NPC 이름도)
func retranslate() -> void:
	_title.text = tr("CALL_TITLE")
	_note.text = tr("CALL_NOTE")
	later_button.text = tr("CALL_LATER")
	for d in day_buttons.size():
		day_buttons[d].text = Fmt.day_name(d, true)


## id = 이번 주 NPC (Visitor.week_who), days = 고를 수 있는 요일 (Visitor.pick_days)
func open(id: String, days: Array) -> void:
	who = id
	_style.border_color = Feel.NPC_FACE_COLORS[id]
	_ask.text = tr("CALL_ASK") % tr(NpcDialog.NAMES[id])
	for d in day_buttons.size():
		day_buttons[d].visible = days.has(d)
	visible = true
	reset_size()


## 크기 배수 (1 = v0 패널 크기 기준. [설정] 화면과 같은 폭)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER_DANGER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	for box: BoxContainer in [_box, _row]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


func _label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_font_sizes[l] = font_size
	_box.add_child(l)
	return l


func _button(parent: Node, font_size: int) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	_font_sizes[btn] = font_size
	parent.add_child(btn)
	return btn
