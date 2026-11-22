## 미니게임 창 (v11 U17): 큰 화면 가운데 뜬다. 안 해도 손해 없음, 하면 보너스. 누를 때만 열림.
##   짐 싣기 ("load"): 위 짐칸 격자 + 아래 상자 조각들. 마우스로 끌어 놓으면 칸에 맞춰 붙음 (겹치거나 밖이면 제자리로, 돌리기 없음).
##     남은 시간 막대 (Feel.MINIGAME_LOAD_SECONDS), [그만]. 다 놓거나 시간이 다 되거나 [그만] → load_finished(Minigame.load_score)
##   지름길 ("route"): 격자 위 출발점(트럭)·집들. 집을 순서대로 눌러 잇기, "지금 길이 N · 가장 짧은 길이 M", [되돌리기]. 다 이으면 route_finished(order)
##   복권 ("scratch"): 카드 3장 뒷면. 한 장 누르면 card_picked(i) → main이 상을 주고 reveal (고른 것 + 나머지 2장 공개)
## 판·점수·길이는 Minigame 순수 함수, 상태를 바꾸는 apply_*는 main.gd. 끝나기 전에 닫으면 아무것도 안 줌 (상태 그대로)
extends PanelContainer

const Minigame = preload("res://scripts/core/minigame.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")

signal load_finished(score: float)
signal route_finished(order: Array)
signal card_picked(index: int)
signal close_pressed

var mode := ""                ## "load" / "route" / "scratch"
var done := false             ## 결과가 나옴 (그 뒤엔 판을 못 건드림)
var puzzle := {}              ## 짐 싣기·지름길 판 (Minigame.load_puzzle / route_puzzle)
var placed := {}              ## 짐 싣기: 조각 번호 → 놓은 칸 (Vector2i, 조각 왼쪽 위)
var order: Array = []         ## 지름길: 누른 집 번호 순서
var cards: Array = []         ## 복권: 3장의 상 (고르기 전엔 안 보여 줌)
var time_left := 0.0
var board: Control            ## 짐칸·격자를 그리고 마우스를 받는 곳
var card_buttons: Array[Button] = []
var stop_button: Button       ## 짐 싣기 [그만]
var undo_button: Button       ## 지름길 [되돌리기]
var close_button: Button

var _style: StyleBoxFlat
var _box: VBoxContainer
var _title: Label
var _info: Label              ## 설명 / "지금 길이 N · 가장 짧은 길이 M"
var _bar: ProgressBar         ## 짐 싣기 남은 시간
var _cards_row: HBoxContainer
var _result: Label
var _tray := {}               ## 짐 싣기: 조각 번호 → 상자 줄 제자리 (board 좌표, 조각 왼쪽 위)
var _tray_bottom := 0.0       ## 상자 줄 아래 끝 (board 높이)
var _board_w := 0.0           ## 짐 싣기 board 폭 (창 안쪽 폭. 상자 줄을 넓게 써서 2배 화면 높이 안에)
var _grid_x := 0.0            ## 짐칸 왼쪽 끝 (board 가운데)
var _drag := -1               ## 끌고 있는 조각 (-1 = 없음)
var _drag_off := Vector2.ZERO ## 마우스 - 끄는 조각 왼쪽 위
var _mouse := Vector2.ZERO
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	_style.border_color = Feel.COLOR_PANEL_BORDER
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)
	_title = _label(Feel.PANEL_TITLE_SIZE, Feel.COLOR_STAR)
	_info = _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Feel.COLOR_XP_BAR_BG
	var fill := StyleBoxFlat.new()
	fill.bg_color = Feel.COLOR_XP_BAR
	_bar.add_theme_stylebox_override("background", bg)
	_bar.add_theme_stylebox_override("fill", fill)
	_box.add_child(_bar)
	board = Control.new()
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board.draw.connect(_draw_board)
	board.gui_input.connect(_board_input)
	_box.add_child(board)
	_cards_row = HBoxContainer.new()
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(_cards_row)
	for i in 3:
		var c := _button(_cards_row)
		c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.pressed.connect(_on_card.bind(i))
		card_buttons.append(c)
	_result = _label(Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	var row := HBoxContainer.new()
	_box.add_child(row)
	stop_button = _button(row)
	stop_button.pressed.connect(_finish_load)
	undo_button = _button(row)
	undo_button.pressed.connect(_on_undo)
	close_button = _button(row)
	close_button.pressed.connect(close_pressed.emit)
	for b: Button in [stop_button, undo_button, close_button]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름)
func retranslate() -> void:
	stop_button.text = tr("MINIGAME_STOP")
	undo_button.text = tr("MINIGAME_UNDO")
	close_button.text = tr("SETTINGS_CLOSE")
	if mode != "":
		_title.text = tr("MINIGAME_%s_TITLE" % mode.to_upper())
		_show_info()


## 짐 싣기 시작 (p = Minigame.load_puzzle)
func open_load(p: Dictionary) -> void:
	time_left = Feel.MINIGAME_LOAD_SECONDS
	_open("load", p)
	_layout_tray()


## 지름길 찾기 시작 (p = Minigame.route_puzzle)
func open_route(p: Dictionary) -> void:
	_open("route", p)


## 복권 (c = Minigame.scratch_cards, 3장)
func open_scratch(c: Array) -> void:
	_open("scratch")
	cards = c
	for b in card_buttons:
		b.text = tr("MINIGAME_CARD_BACK")
		b.disabled = false
		b.add_theme_color_override("font_color", Feel.COLOR_TEXT)


func _open(m: String, p := {}) -> void:
	mode = m
	done = false
	puzzle = p
	placed = {}
	order = []
	cards = []
	_drag = -1
	_result.text = ""
	_title.text = tr("MINIGAME_%s_TITLE" % m.to_upper())
	_bar.visible = m == "load"
	board.visible = m != "scratch"
	_cards_row.visible = m == "scratch"
	stop_button.visible = m == "load"
	undo_button.visible = m == "route"
	_show_info()
	visible = true


## 짐 싣기 결과 (r = Minigame.apply_load: { laps, bonus })
func show_load_result(r: Dictionary) -> void:
	_result.text = tr("MINIGAME_LOAD_RESULT") % [r.get("laps", 0), Fmt.percent(r.get("bonus", 0.0))] if r.get("bonus", 0.0) > 0.0 \
			else tr("MINIGAME_LOAD_NONE")
	_show_info()


## 지름길 결과 (Minigame.apply_route 배수)
func show_route_result(mult: float) -> void:
	_result.text = tr("MINIGAME_ROUTE_RESULT") % Fmt.num(mult)
	_show_info()


## 복권: 고른 카드 상 + 나머지 2장 공개 (prize = Minigame.apply_scratch)
func reveal(pick: int, prize: Dictionary) -> void:
	done = true
	for i in card_buttons.size():
		var b := card_buttons[i]
		b.text = prize_text(cards[i]) if i < cards.size() else ""
		b.disabled = true
		b.add_theme_color_override("font_disabled_color", Feel.COLOR_STAR if i == pick else Feel.COLOR_DIM)
	_result.text = tr("MINIGAME_SCRATCH_RESULT") % prize_text(prize) if not prize.is_empty() else ""
	_show_info()


## 상 { kind, amount } → "1.2만원" / "스페어 엔진 1개"
static func prize_text(card: Dictionary) -> String:
	var key := "MINIGAME_PRIZE_%s" % String(card.get("kind", "")).to_upper()
	var amount := int(card.get("amount", 0))
	return Fmt._t(key) % (Fmt.money(amount) if card.get("kind", "") == "money" else str(amount))


func _show_info() -> void:
	match mode:
		"load": _info.text = tr("MINIGAME_LOAD_HELP")
		"route": _info.text = tr("MINIGAME_ROUTE_LEN") % [Minigame.route_len(puzzle, order), Minigame.route_best(puzzle)]
		"scratch": _info.text = tr("MINIGAME_SCRATCH_HELP")
	stop_button.disabled = done
	undo_button.disabled = done or order.is_empty()
	_resize_board()


func _process(delta: float) -> void:
	if not visible or mode != "load" or done:
		return
	time_left -= delta
	_bar.max_value = Feel.MINIGAME_LOAD_SECONDS
	_bar.value = maxf(time_left, 0.0)
	if time_left <= 0.0:
		_finish_load()


func _finish_load() -> void:
	if done or mode != "load":
		return
	done = true
	_drag = -1
	board.queue_redraw()
	load_finished.emit(Minigame.load_score(puzzle, placed))


func _on_undo() -> void:
	if done or order.is_empty():
		return
	order.pop_back()
	_show_info()


func _on_card(i: int) -> void:
	if not done and mode == "scratch":
		card_picked.emit(i)


# ---------------- 판 (짐칸·격자) ----------------

func _cell() -> float:
	return roundf((Feel.MINIGAME_CELL if mode == "load" else Feel.MINIGAME_ROUTE_CELL) * _scale)


func _gap() -> float:
	return roundf(Feel.MINIGAME_GAP * _scale)


## 조각 칸 수 (가로, 세로)
static func piece_size(cells: Array) -> Vector2i:
	var s := Vector2i.ZERO
	for c: Vector2i in cells:
		s = s.max(c + Vector2i.ONE)
	return s


## 지름길 격자 칸 수 (출발점·집이 다 들어가게)
func _route_grid() -> Vector2i:
	var g := Vector2i.ONE
	for p: Vector2i in [puzzle.get("start", Vector2i.ZERO)] + puzzle.get("points", []):
		g = g.max(p + Vector2i.ONE)
	return g


## 짐 싣기: 조각마다 짐칸 아래 상자 줄의 제자리 (왼쪽부터, 넘치면 다음 줄). 열 때·배수가 바뀔 때만 (놓아도 다른 조각은 안 움직임)
func _layout_tray() -> void:
	_tray.clear()
	var c := _cell()
	var g := _gap()
	var grid_w := float(puzzle.get("w", 0)) * c
	_board_w = maxf(grid_w, floorf((Feel.SETTINGS_WIDTH - Feel.PANEL_PADDING * 2.0) * _scale))
	_grid_x = floorf((_board_w - grid_w) / 2.0)
	var width := _board_w
	var at := Vector2(0, float(puzzle.get("h", 0)) * c + g)
	var row_h := 0.0
	var pieces: Array = puzzle.get("pieces", [])
	for i in pieces.size():
		var s := Vector2(piece_size(pieces[i])) * c
		if at.x > 0.0 and at.x + s.x > width:
			at = Vector2(0, at.y + row_h + g)
			row_h = 0.0
		_tray[i] = at
		at.x += s.x + g
		row_h = maxf(row_h, s.y)
	_tray_bottom = at.y + row_h if not pieces.is_empty() else float(puzzle.get("h", 0)) * c
	_resize_board()


func _resize_board() -> void:
	if board == null:
		return
	var want := Vector2.ZERO
	if mode == "load":
		want = Vector2(_board_w, _tray_bottom)
	elif mode == "route":
		want = Vector2(_route_grid()) * _cell()
	board.custom_minimum_size = want
	board.queue_redraw()
	reset_size()


## 조각 i의 지금 왼쪽 위 (board 좌표): 끄는 중 = 마우스, 놓았으면 그 칸, 아니면 상자 줄
func piece_origin(i: int) -> Vector2:
	if i == _drag:
		return _mouse - _drag_off
	if placed.has(i):
		return Vector2(_grid_x, 0) + Vector2(placed[i]) * _cell()
	return _tray.get(i, Vector2.ZERO)


## 조각 i 첫 칸 가운데 (창 좌표. 확인 스크립트가 끌기 시작점으로)
func piece_grab_point(i: int) -> Vector2:
	var cells: Array = puzzle["pieces"][i]
	return board.global_position + piece_origin(i) + (Vector2(cells[0]) + Vector2(0.5, 0.5)) * _cell()


## 짐칸 칸 가운데 (창 좌표)
func cell_point(cell: Vector2i) -> Vector2:
	return board.global_position + Vector2(_grid_x, 0) + (Vector2(cell) + Vector2(0.5, 0.5)) * _cell()


## 지름길 점 가운데 (창 좌표). i = -1이면 출발점
func route_point(i: int) -> Vector2:
	var p: Vector2i = puzzle["start"] if i < 0 else puzzle["points"][i]
	return board.global_position + (Vector2(p) + Vector2(0.5, 0.5)) * _cell()


func _piece_at(pos: Vector2) -> int:
	var c := _cell()
	var pieces: Array = puzzle.get("pieces", [])
	for i in range(pieces.size() - 1, -1, -1):
		for cell: Vector2i in pieces[i]:
			if Rect2(piece_origin(i) + Vector2(cell) * c, Vector2(c, c)).has_point(pos):
				return i
	return -1


## 조각 i를 칸 at(왼쪽 위)에 놓을 수 있나: 짐칸 안이고 다른 조각과 안 겹침 (놓는 손맛만. 점수는 Minigame.load_score)
func _fits(i: int, at: Vector2i) -> bool:
	var taken := {}
	var pieces: Array = puzzle["pieces"]
	for j: int in placed:
		if j != i:
			for cell: Vector2i in pieces[j]:
				taken[placed[j] + cell] = true
	for cell: Vector2i in pieces[i]:
		var p := at + cell
		if p.x < 0 or p.y < 0 or p.x >= int(puzzle["w"]) or p.y >= int(puzzle["h"]) or taken.has(p):
			return false
	return true


func _board_input(event: InputEvent) -> void:
	if done:
		return
	var mb := event as InputEventMouseButton
	var mm := event as InputEventMouseMotion
	if mm != null:
		_mouse = mm.position
		if _drag >= 0:
			board.queue_redraw()
		return
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	_mouse = mb.position
	if mode == "route" and mb.pressed:
		_route_click(mb.position)
	elif mode == "load" and mb.pressed and _drag < 0:
		var i := _piece_at(mb.position)
		if i >= 0:
			_drag_off = mb.position - piece_origin(i)
			_drag = i
			placed.erase(i)
			board.queue_redraw()
	elif mode == "load" and not mb.pressed and _drag >= 0:
		var i := _drag
		var at := Vector2i(((mb.position - _drag_off - Vector2(_grid_x, 0)) / _cell()).round())
		_drag = -1
		if _fits(i, at):
			placed[i] = at
		board.queue_redraw()
		if placed.size() == puzzle["pieces"].size():
			_finish_load()


func _route_click(pos: Vector2) -> void:
	var c := _cell()
	var points: Array = puzzle.get("points", [])
	for i in points.size():
		if not order.has(i) and Rect2(Vector2(points[i]) * c, Vector2(c, c)).has_point(pos):
			order.append(i)
			_show_info()
			if order.size() == points.size():
				done = true
				_show_info()
				route_finished.emit(order.duplicate())
			return


func _draw_board() -> void:
	var c := _cell()
	var line := maxf(1.0, roundf(_scale))
	if mode == "load":
		var w := int(puzzle.get("w", 0))
		var h := int(puzzle.get("h", 0))
		for y in h:
			for x in w:
				var r := Rect2(Vector2(_grid_x, 0) + Vector2(x, y) * c, Vector2(c, c))
				board.draw_rect(r, Feel.COLOR_MINIGAME_SLOT)
				board.draw_rect(r, Feel.COLOR_MINIGAME_LINE, false, line)
		var pieces: Array = puzzle.get("pieces", [])
		var ids := range(pieces.size())
		if _drag >= 0:   # 끄는 조각은 맨 위에
			ids.erase(_drag)
			ids.append(_drag)
		for i: int in ids:
			var color: Color = Feel.COLOR_MINIGAME_PIECES[i % Feel.COLOR_MINIGAME_PIECES.size()]
			for cell: Vector2i in pieces[i]:
				var r := Rect2(piece_origin(i) + Vector2(cell) * c, Vector2(c, c))
				board.draw_rect(r, color)
				board.draw_rect(r, color.darkened(0.4), false, line)
	elif mode == "route":
		var g := _route_grid()
		for y in g.y:
			for x in g.x:
				board.draw_rect(Rect2(Vector2(x, y) * c, Vector2(c, c)), Feel.COLOR_MINIGAME_LINE, false, line)
		var points: Array = puzzle.get("points", [])
		var half := Vector2(c, c) / 2.0
		var at: Vector2 = Vector2(puzzle.get("start", Vector2i.ZERO)) * c + half
		for i: int in order:   # 가로 먼저, 그다음 세로 (길이 = 가로+세로 거리)
			var to := Vector2(points[i]) * c + half
			board.draw_polyline(PackedVector2Array([at, Vector2(to.x, at.y), to]), Feel.COLOR_MINIGAME_ROUTE, line * 3.0)
			at = to
		var font := get_theme_default_font()
		var fs := maxi(1, int(roundf(Feel.PANEL_TEXT_SIZE * _scale)))
		for i in points.size():
			var r := Rect2(Vector2(points[i]) * c, Vector2(c, c)).grow(-c * 0.15)
			board.draw_rect(r, Feel.COLOR_MINIGAME_DONE if order.has(i) else Feel.COLOR_MINIGAME_HOUSE)
			if order.has(i):
				board.draw_string(font, Vector2(r.position.x, r.end.y - r.size.y * 0.25), str(order.find(i) + 1),
						HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Feel.COLOR_PANEL_BG)
		var s := Rect2(Vector2(puzzle.get("start", Vector2i.ZERO)) * c, Vector2(c, c)).grow(-c * 0.1)
		board.draw_rect(s, Feel.COLOR_RUSH_BUTTON)


## 크기 배수 (main.gd가 다른 창과 같은 배수로)
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	custom_minimum_size.x = Feel.SETTINGS_WIDTH * s
	_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER_DANGER * s))))
	_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	_cards_row.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	_bar.custom_minimum_size.y = Feel.XP_BAR_HEIGHT * s
	for b in card_buttons:
		b.custom_minimum_size = Feel.MINIGAME_CARD_SIZE * s
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))
	if mode == "load":
		_layout_tray()
	_resize_board()


func _label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font_sizes[l] = font_size
	_box.add_child(l)
	return l


func _button(parent: Node) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_font_sizes[btn] = Feel.PANEL_BUTTON_SIZE
	parent.add_child(btn)
	return btn
