## v11 U21 디버그 "페르소나로 시작" 창 (F7, 디버그 빌드에서만. 큰 화면 가운데).
##   제목 / 유저마다 이름 줄 + 날마다 버튼 ("N일째 · +단계 · 장 · 시간당 N원 · N원") / [내 저장으로 돌아가기] (백업이 있을 때만) / [닫기]
## 목록은 main.gd가 만들어 줌 (시작 저장 파일 = data/debug_starts/<유저>_d<날>.json, 요약 값은 Save.read_file 상태의 Company 값). 버튼은 신호만
## v11 U24: 유저 이름 = 페르소나 v2 (PERSONA_A~E). 번역 키가 없는 유저는 파일 이름 앞부분 그대로
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

signal picked(path: String)   ## 날 버튼
signal back_pressed           ## [내 저장으로 돌아가기]
signal close_pressed

var day_buttons: Array[Button] = []   ## 날 버튼 (목록 순서)
var back_button: Button
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _list: VBoxContainer
var _scroll: ScrollContainer
var _title: Label
var _empty: Label
var _entries: Array = []   ## open이 받은 목록
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_DIM
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	_empty = _label(_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	back_button = _button(_box)
	back_button.pressed.connect(back_pressed.emit)
	close_button = _button(_box)
	close_button.pressed.connect(close_pressed.emit)
	retranslate()
	set_ui_scale(_scale)


## entries = [{ "persona": "p1", "day": 3, "path": …, "star": 12, "chapter": "suburb", "hourly": 123456, "money": 789 }] (유저·날 순서),
## has_backup = 내 저장 백업이 있음 ([내 저장으로 돌아가기] 보임)
func open(entries: Array, has_backup: bool) -> void:
	_entries = entries
	for c in _list.get_children():
		_font_sizes.erase(c)
		c.queue_free()
	day_buttons.clear()
	var last := ""
	for e: Dictionary in entries:
		if e["persona"] != last:
			last = e["persona"]
			_label(_list, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR).set_meta("persona", last)
		var b := _button(_list)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(picked.emit.bind(String(e["path"])))
		day_buttons.append(b)
	back_button.visible = has_backup
	retranslate()
	set_ui_scale(_scale)
	visible = true


func retranslate() -> void:
	_title.text = tr("PERSONA_TITLE")
	_empty.text = tr("PERSONA_NONE")
	_empty.visible = _entries.is_empty()
	back_button.text = tr("PERSONA_BACK")
	close_button.text = tr("PERSONA_CLOSE")
	var k := 0
	for c in _list.get_children():
		if c.is_queued_for_deletion():
			continue
		if c is Label:   # U24 번역 키가 없는 유저(새 시작 저장)는 파일 이름 앞부분 그대로
			var id := String(c.get_meta("persona"))
			var key := "PERSONA_" + id.to_upper()
			c.text = tr(key) if tr(key) != key else id
		elif c is Button:
			var e: Dictionary = _entries[k]
			c.text = tr("PERSONA_DAY") % [e["day"], e["star"], tr("CHAPTER_" + String(e["chapter"]).to_upper()), Fmt.money(int(e["hourly"])), Fmt.money(int(e["money"]))]
			k += 1


func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_scroll.custom_minimum_size.y = Feel.PERSONA_LIST_HEIGHT * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	_list.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s * 0.5)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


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
	b.focus_mode = Control.FOCUS_NONE
	_font_sizes[b] = Feel.PANEL_BUTTON_SIZE
	parent.add_child(b)
	return b
