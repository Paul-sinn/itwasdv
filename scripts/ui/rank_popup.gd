## v11 U104 순위 팝업 (큰 운전 화면·마을 왼쪽 위 판 "N위"를 누르면 판 바로 아래. 다시 누르거나 [×]·Esc·순위 글이 안 보이면 닫힘):
##   "시골 순위 (시간당 매출)" [×] / "다음 순위까지 시간당 $N" / 1위 줄 + 내 위 RANK_POPUP_ABOVE줄 · 나 · 아래 RANK_POPUP_BELOW줄 (로고 + 글).
##   사무실 [순위] 칸과 같은 값 (OfficeTab.rank_lines, 라이벌 "트럭 N대"만 뺌). 계산 없음
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const OfficeTab = preload("res://scripts/ui/office_tab.gd")

signal close_pressed

var title: Label
var close_button: Button
var next_line: Label
var rows: Array[Label] = []       ## 줄 글 (보이는 것만 visible)
var gap_row: Label                ## 1위 줄과 내 근처 줄 사이 "⋯" (사이가 떨어졌을 때)

var _box: VBoxContainer
var _list: VBoxContainer
var _logos: Array[TextureRect] = []
var _style: StyleBoxFlat
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	var head := HBoxContainer.new()
	_box.add_child(head)
	title = _label(head, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_button = Button.new()
	close_button.text = "×"
	close_button.focus_mode = Control.FOCUS_NONE
	_font_sizes[close_button] = Feel.PANEL_SMALL_SIZE
	head.add_child(close_button)
	close_button.pressed.connect(close_pressed.emit)
	next_line = _label(_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_list = VBoxContainer.new()
	_box.add_child(_list)
	set_ui_scale(_scale)


## 보이는 동안 매 프레임 (main.gd): 순위가 바뀌면 줄도 바뀜
func refresh(b: Balance, s: GameState) -> void:
	var rank := Company.rank(b, s)
	title.text = tr("RANK_HEAD_" + Company.chapter_id(b, s).to_upper())
	next_line.text = OfficeTab.next_text(b, s)
	next_line.add_theme_color_override("font_color", Feel.COLOR_RANK_FIRST if rank == 1 else Feel.COLOR_TEXT)
	var lines := OfficeTab.rank_lines(b, s, true)
	var show := shown_rows(rank, lines.size())
	while rows.size() < lines.size():
		_add_row()
	for row in rows.size():
		var on := show.has(row)
		rows[row].get_parent().visible = on
		rows[row].visible = on
		if on:
			rows[row].text = lines[row]["text"]
			rows[row].add_theme_color_override("font_color", lines[row]["color"])
			OfficeTab.set_logo(_logos[row], lines[row]["logo"])
	gap_row.visible = show.size() > 1 and show[1] > 1
	_list.move_child(gap_row, mini(1, _list.get_child_count() - 1))


## 보여 줄 줄 번호 (0 = 1위): 1위 + 내 위 RANK_POPUP_ABOVE줄 ~ 내 아래 RANK_POPUP_BELOW줄. rank 0이면 없음
static func shown_rows(rank: int, count: int) -> Array:
	if rank <= 0:
		return []
	var out := [0]
	for row in range(maxi(1, rank - 1 - Feel.RANK_POPUP_ABOVE), mini(count, rank + Feel.RANK_POPUP_BELOW)):
		out.append(row)
	return out


func _add_row() -> void:
	if gap_row == null:
		gap_row = _label(_list, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
		gap_row.text = "⋯"
	var line := HBoxContainer.new()
	_list.add_child(line)
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(icon)
	_logos.append(icon)
	var l := _label(line, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rows.append(l)
	set_ui_scale(_scale)


## 크기 배수 (main.gd)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.RANK_POPUP_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	for box: BoxContainer in [_box, _list]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for icon in _logos:   # U55 24칸 그림 정수배
		icon.custom_minimum_size = Vector2.ONE * Feel.LOGO_ROW_PX * maxi(1, floori(s))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	_font_sizes[l] = font_size
	parent.add_child(l)
	return l
