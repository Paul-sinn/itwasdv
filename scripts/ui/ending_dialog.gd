## 1장 엔딩 창 (v11 U19): 처음 시내 1위가 되면 큰 화면 가운데 (작은 창이면 큰 화면을 열 때). 물류센터 [기사] → [기록] 위 [1장 엔딩 다시 보기]로 다시 봄.
##   "시내 1위 대리점!" / 한 줄 설명 / 우리 시간당 매출 vs 넘어선 라이벌 매출 막대 2개 / "N일 걸렸어요" /
##   사다리 (아래부터 시내 완료 → 지역 → 전국 → 세계 최고의 택배회사, 위 셋 잠김) / [계속하기]
## 값은 Company.ending { chapter, done, my_sales, top_rival_sales, days } 그대로 (main.gd가 줌). 빈 묶음이면 막대·날 줄은 숨김
extends PanelContainer

const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

signal close_pressed

## 사다리 칸 (위에서 아래 순서): 번역 키, 끝냈나 (1장 = 시내만)
const LADDER := [["ENDING_STEP_WORLD", false], ["RANK_SCOPE_NATIONAL", false], ["RANK_SCOPE_REGIONAL", false], ["ENDING_STEP_CITY", true]]

var close_button: Button
var bars: Array[ProgressBar] = []   ## [우리, 라이벌]
var bar_labels: Array[Label] = []
var steps: Array[Label] = []        ## 사다리 칸 (LADDER 순서)
var days_label: Label

var _style: StyleBoxFlat
var _box: VBoxContainer
var _title: Label
var _sub: Label
var _info := {}
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_RANK_FIRST
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(Feel.ENDING_TITLE_SIZE, Feel.COLOR_RANK_FIRST)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub = _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for color: Color in [Feel.COLOR_RANK_FIRST, Feel.COLOR_DIM]:
		bar_labels.append(_label(Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT))
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := StyleBoxFlat.new()
		bg.bg_color = Feel.COLOR_XP_BAR_BG
		var fill := StyleBoxFlat.new()
		fill.bg_color = color
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fill)
		_box.add_child(bar)
		bars.append(bar)
	days_label = _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	days_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for st: Array in LADDER:
		var l := _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR if st[1] else Feel.COLOR_LOCKED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		steps.append(l)
	close_button = Button.new()
	close_button.focus_mode = Control.FOCUS_NONE
	_font_sizes[close_button] = Feel.PANEL_BUTTON_SIZE
	_box.add_child(close_button)
	close_button.pressed.connect(close_pressed.emit)
	retranslate()
	set_ui_scale(_scale)


## info = Company.ending (빈 묶음이면 막대·날 줄 없이)
func open(info: Dictionary) -> void:
	_info = info
	retranslate()
	visible = true
	reset_size()


func retranslate() -> void:
	_title.text = tr("ENDING_TITLE_1")
	_sub.text = tr("ENDING_SUB_1")
	close_button.text = tr("ENDING_CONTINUE")
	for i in LADDER.size():
		steps[i].text = tr("ENDING_STEP_DONE" if LADDER[i][1] else "ENDING_STEP_LOCKED") % tr(LADDER[i][0])
	var has := _info.has("my_sales")
	if has:
		var mine := float(_info["my_sales"])
		var rival := float(_info.get("top_rival_sales", 0.0))
		for i in 2:
			bars[i].max_value = maxf(maxf(mine, rival), 1.0)
			bars[i].value = mine if i == 0 else rival
		bar_labels[0].text = tr("ENDING_BAR_MINE") % Fmt.money(int(mine))
		bar_labels[1].text = tr("ENDING_BAR_RIVAL") % Fmt.money(int(rival))
		days_label.text = tr("ENDING_DAYS") % int(_info.get("days", 0))
	for c: Control in bars + bar_labels + [days_label]:
		c.visible = has


func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER_DANGER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	for bar in bars:
		bar.custom_minimum_size.y = Feel.ENDING_BAR_HEIGHT * s
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	reset_size()


func _label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[l] = font_size
	_box.add_child(l)
	return l
