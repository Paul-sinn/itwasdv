## v11 U22 세팅 [?] 확률 창 (튜닝숍 [돌리기] 옆 [?] → 큰 화면 가운데):
##   제목 "적재함 · 스트리트 확률" / 등급업 확률 · 천장 (SettingTab.up_text = 칸에 보이는 것과 같은 글) /
##   줄마다 등급 (Setting.line_grade_chances: "첫째 줄: 스트리트 100%") / 한 줄에 나오는 옵션과 확률 (Setting.option_chances, 두 칸 표) / [닫기]
## U23: 표 아래 설명 줄 (notes): 잡옵 = 짝 옵션의 쬐끔짜리 효과 (Setting.junk_pair), 특수 옵션 규칙·효과 (Setting.is_special, 특수 행은 특수 색),
##   나중에 뜨는 옵션 (지금 단계에선 option_chances에 없고 단계 없이 부르면 있는 것: 대리점·도시)
## U24: 글자를 한 단계 키움 (작은 글 11 → 보통 14), 가운데(줄 등급·옵션 표·설명)는 높이를 정한 굴림 칸 (창 전체가 줄어들지 않게).
##   사이드 스텝이면 설명에 상하차 더하기 규칙 + 합계 줄 (UnloadBar.line = 탭에 보이는 것과 같은 글)
## 숫자는 전부 계산 함수에서 읽음 (여기서 셈 안 함). 버튼은 신호만
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const UnloadBar = preload("res://scripts/ui/unload_bar.gd")

signal close_pressed

var title: Label
var up_label: Label
var line_rows: Array[Label] = []      ## 줄마다 등급 (줄 순서)
var option_names: Array[Label] = []   ## 옵션 표 왼쪽 (option_chances 순서)
var option_chances: Array[Label] = [] ## 옵션 표 오른쪽 "12%"
var notes: Label                      ## U23 표 아래 설명 (잡옵·특수·나중에 뜨는 옵션, 줄마다 하나)
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _lines_head: Label
var _lines: VBoxContainer
var _options_head: Label
var _grid: GridContainer
var _scroll: ScrollContainer   ## U24 가운데 굴림 칸
var _inner: VBoxContainer
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	title = _label(_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	up_label = _label(_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(_scroll)
	_inner = VBoxContainer.new()
	_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_inner)
	_lines_head = _label(_inner, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	_lines = VBoxContainer.new()
	_inner.add_child(_lines)
	_options_head = _label(_inner, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	_grid = GridContainer.new()
	_grid.columns = 2
	_inner.add_child(_grid)
	notes = _label(_inner, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	close_button = Button.new()
	close_button.focus_mode = Control.FOCUS_NONE
	_font_sizes[close_button] = Feel.PANEL_BUTTON_SIZE
	_box.add_child(close_button)
	close_button.pressed.connect(close_pressed.emit)
	set_ui_scale(_scale)


## 트럭 truck의 부품 part (지금 등급) 확률로 채우고 보임
## v11 U82 정비소 [강화] [?]: 제목 + 글 줄들 (판에서 뺀 숫자, engine_tab.detail_lines). 세팅 칸(등급업·줄 등급·옵션 표)은 숨김
func open_lines(head: String, lines: PackedStringArray) -> void:
	title.text = head
	title.add_theme_color_override("font_color", Feel.COLOR_STAR)
	for c: Control in [up_label, _lines_head, _lines, _options_head, _grid]:
		c.visible = false
	notes.text = "\n".join(lines)
	close_button.text = tr("PERSONA_CLOSE")
	visible = true


func open(b: Balance, s: GameState, truck: int, part: String) -> void:
	for c: Control in [up_label, _lines_head, _lines, _options_head, _grid]:   # U82 글 줄 창으로 썼으면 되돌림
		c.visible = true
	var p := s.truck(truck).part(part)
	var grade: int = p["grade"]
	title.text = tr("SETTING_ODDS_TITLE") % [tr("SETTING_PART_" + part.to_upper()), tr("SETTING_GRADE_%d" % grade)]
	title.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[grade])
	up_label.text = SettingTab.up_text(b, s, grade, p["counters"][grade] if grade < Setting.max_grade(b) else 0)
	_lines_head.text = tr("SETTING_ODDS_LINES")
	_options_head.text = tr("SETTING_ODDS_OPTIONS")
	close_button.text = tr("PERSONA_CLOSE")
	_fill_lines(b, grade)
	var chances := Setting.option_chances(b, part, grade, s)
	while option_names.size() < chances.size():
		option_names.append(_label(_grid, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT))
		option_chances.append(_label(_grid, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT))
		option_chances[-1].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var ops := chances.keys()
	for i in option_names.size():
		var shown := i < ops.size()
		option_names[i].visible = shown
		option_chances[i].visible = shown
		if not shown:
			continue
		var kind := Setting.option_kind(b, ops[i])
		option_names[i].text = tr("SETTING_OPT_" + String(ops[i]).to_upper())
		option_chances[i].text = Fmt.percent(chances[ops[i]])
		for l: Label in [option_names[i], option_chances[i]]:
			l.add_theme_color_override("font_color", Feel.COLOR_SETTING_JUNK if kind == "junk" else (Feel.COLOR_SETTING_SPECIAL if kind == "special" else Feel.COLOR_TEXT))
	notes.text = "\n".join(_notes(b, s, truck, part, grade, chances))
	notes.visible = notes.text != ""
	set_ui_scale(_scale)
	_scroll.scroll_vertical = 0
	visible = true


## U23 설명 줄들: 잡옵 짝, 특수 규칙 + 효과 한 줄씩, 나중에 뜨는 옵션 (단계마다). U24: 상하차 속도가 나오는 부품이면 맨 앞에 더하기 규칙 + 합계
func _notes(b: Balance, s: GameState, truck: int, part: String, grade: int, chances: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if chances.has("unload_speed"):
		out.append(tr("SETTING_ODDS_UNLOAD"))
		out.append(UnloadBar.line(b, s, truck))
	var pairs := PackedStringArray()
	var specials := PackedStringArray()
	for op: String in chances:
		if Setting.option_kind(b, op) == "junk":
			pairs.append("%s → %s" % [tr("SETTING_OPT_" + op.to_upper()), tr("SETTING_OPT_" + Setting.junk_pair(b, op).to_upper())])
		elif Setting.is_special(b, op):
			specials.append(tr("SETTING_SPECIAL_DESC_" + op.to_upper()))
	if not pairs.is_empty():
		out.append(tr("SETTING_ODDS_JUNK") % ", ".join(pairs))
	if not specials.is_empty():
		out.append(tr("SETTING_ODDS_SPECIAL"))
		out.append_array(specials)
	var later := {}   # 회사 단계 → 그때 뜨는 옵션 이름들 (단계 없이 부르면 있고 지금은 없는 것)
	for op: String in Setting.option_chances(b, part, grade):
		var after: int = b.setting_options[op]["after"]
		if not chances.has(op) and after > s.company_stage:
			later[after] = later.get(after, PackedStringArray()) + PackedStringArray([tr("SETTING_OPT_" + op.to_upper())])
	for after: int in later:
		out.append(tr("SETTING_ODDS_LATER_%d" % after) % ", ".join(later[after]))
	return out


## 줄마다 등급 확률 (부품 등급 grade): "첫째 줄: 스트리트 100%" / "둘째 줄: 스트리트 15% · 순정 85%"
func _fill_lines(b: Balance, grade: int) -> void:
	var n := Setting.line_count(b, grade)
	while line_rows.size() < n:
		line_rows.append(_label(_lines, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT))
	for i in line_rows.size():
		line_rows[i].visible = i < n
		if i >= n:
			continue
		var odds: Dictionary = Setting.line_grade_chances(b, grade, i)
		var gs := odds.keys()
		gs.sort()
		gs.reverse()   # 높은 등급부터
		var parts := PackedStringArray()
		for g: int in gs:
			parts.append("%s %s" % [tr("SETTING_GRADE_%d" % g), Fmt.percent(odds[g])])
		line_rows[i].text = tr("SETTING_ODDS_LINE") % [i + 1, " · ".join(parts)]


func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTING_ODDS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_inner.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_scroll.custom_minimum_size.y = Feel.SETTING_ODDS_SCROLL_HEIGHT * s
	_grid.add_theme_constant_override("h_separation", int(roundf(Feel.SETTING_COLUMN_GAP * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[l] = font_size
	parent.add_child(l)
	return l
