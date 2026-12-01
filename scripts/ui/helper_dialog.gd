## v11 U98 보조 트럭 기사 작은 창 (사무실 [트럭·직원] 호차 줄 옆 [기사 Lv.N] → 큰 화면 가운데):
##   "2호차 기사 Lv.12" [×] / 경험치 막대 / "남은 포인트 3" [초기화] / 능력치 줄 "이름  n/최대 · 효과" [+].
##   설명·예시 빌드·"똑같이 찍기"는 없음 (글자 적게, 사용자 C55 덧). 값은 계산 쪽 Driver·Ability (그 기사 truck) 그대로.
##   버튼은 신호만 → main.gd → Ability.add / Ability.reset (그 기사). [초기화]는 물류센터 [기사] 칸처럼 두 번 눌러야
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Town = preload("res://scripts/ui/town.gd")

signal add_pressed(id: String)   ## 능력치 [+]
signal reset_pressed             ## [초기화]를 두 번째 누름
signal close_pressed

var truck := 1                   ## 보여 주는 기사 = 트럭 번호 (1 = 2호차)
var title: Label
var close_button: Button
var reset_button: Button
var xp_bar: ProgressBar
var add_buttons := {}            ## 능력치 id → [+]
var ability_lines := {}          ## 능력치 id → "협상  7/20 · 단가 +7%"

var _points: Label
var _box: VBoxContainer
var _rows: VBoxContainer
var _style: StyleBoxFlat
var _reset_armed_ms := -1        ## [초기화]를 한 번 누른 시각 (진짜 시간 ms). -1 = 안 누름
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
	title = _label(head, Feel.PANEL_TITLE_SIZE, Feel.COLOR_LEVEL)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button = _button(head, "×", Feel.PANEL_BUTTON_SIZE)   # 누르기 쉽게 다른 창 버튼과 같은 크기
	close_button.pressed.connect(close_pressed.emit)
	xp_bar = ProgressBar.new()
	xp_bar.show_percentage = false
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_XP_BAR_BG
	var fill := StyleBoxFlat.new()
	fill.bg_color = Feel.COLOR_XP_BAR
	xp_bar.add_theme_stylebox_override("background", bg)
	xp_bar.add_theme_stylebox_override("fill", fill)
	_box.add_child(xp_bar)
	var pts := HBoxContainer.new()
	_box.add_child(pts)
	_points = _label(pts, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	_points.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_button = _button(pts, "", Feel.PANEL_SMALL_SIZE)
	reset_button.pressed.connect(_on_reset)
	_rows = VBoxContainer.new()
	_box.add_child(_rows)
	set_ui_scale(_scale)


## 기사 i (트럭 번호) 창을 채우고 보임
func open(b: Balance, s: GameState, i: int) -> void:
	truck = i
	_reset_armed_ms = -1
	refresh(b, s)
	visible = true
	reset_size()


## 보이는 동안 매 프레임 (main.gd)
func refresh(b: Balance, s: GameState) -> void:
	if add_buttons.is_empty():
		_build(b)
	var w = Driver.of(s, truck)
	var at_max: bool = w.driver_level >= Driver.max_level(b)
	title.text = tr("HELPER_DRIVER_TITLE_MAX" if at_max else "HELPER_DRIVER_TITLE") % [tr("TRUCK_TAB_HELPER") % (truck + 1), w.driver_level]
	var need := Driver.xp_need(b, w.driver_level)
	xp_bar.max_value = maxi(need, 1)
	xp_bar.value = xp_bar.max_value if at_max or need <= 0 else w.driver_xp
	var left := Ability.points_left(s, truck)
	_points.text = tr("DRIVER_POINTS") % left
	for id: String in add_buttons:
		var key := "ABILITY_" + id.to_upper()
		ability_lines[id].text = "%s  %d/%d · %s" % [tr(key), Ability.points(s, id, truck), Ability.max_points(b, id),
				tr(key + "_EFFECT") % Fmt.percent(Ability.value(b, s, id, truck))]
		add_buttons[id].disabled = not Ability.can_add(b, s, id, truck)
	var spent := left < int(w.ability_points)   # 찍은 게 없으면 [초기화] 꺼짐. 한 번 누르고 시간이 지나면 원래 글로
	if not spent or (_reset_armed_ms >= 0 and Time.get_ticks_msec() - _reset_armed_ms > Feel.ABILITY_RESET_ARM_SECONDS * 1000.0):
		_reset_armed_ms = -1
	reset_button.disabled = not spent
	reset_button.text = tr("ABILITY_RESET_CONFIRM" if _reset_armed_ms >= 0 else "ABILITY_RESET")


## 찍은 직후: 그 줄이 커졌다 돌아옴
func show_added(id: String) -> void:
	if ability_lines.has(id):
		Town.pop(ability_lines[id], Feel.POP_PIVOT_LEFT)


## [초기화]를 한 번 누른 채 기다리는 중인가 (확인용)
func is_reset_armed() -> bool:
	return _reset_armed_ms >= 0


func _on_reset() -> void:
	if _reset_armed_ms >= 0:
		_reset_armed_ms = -1
		reset_pressed.emit()
	else:
		_reset_armed_ms = Time.get_ticks_msec()
	reset_button.text = tr("ABILITY_RESET_CONFIRM" if _reset_armed_ms >= 0 else "ABILITY_RESET")


## 능력치 줄 (balance 순서): [이름 n/최대 · 효과] [+]
func _build(b: Balance) -> void:
	for id: String in Ability.ids(b):
		var row := HBoxContainer.new()
		_rows.add_child(row)
		var l := _label(row, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ability_lines[id] = l
		var add := _button(row, "+", Feel.ABILITY_ADD_SIZE)
		add.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add.pressed.connect(func(): add_pressed.emit(id))
		add_buttons[id] = add
	set_ui_scale(_scale)


## 크기 배수 (main.gd _fit)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.HELPER_DIALOG_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	for box: BoxContainer in [_box, _rows]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	xp_bar.custom_minimum_size.y = Feel.XP_BAR_HEIGHT * s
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


func _button(parent: Node, text: String, font_size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	_font_sizes[btn] = font_size
	parent.add_child(btn)
	return btn
