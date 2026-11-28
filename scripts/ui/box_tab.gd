## v11 U30 택배 보관함 = 인벤토리 (보관함 창 box_dialog.gd와 물류센터 [보관함] 탭이 같이 씀). 그리기만: 값은 main.gd가 show_state·show_opened로,
## 버튼은 신호만 (main.gd가 Box.open_at·open_all·set_auto_open·분실물 창).
##   머리 "상자 12개 · 돌리기 무료권 3장" / 칸 (box_grid.gd: 위 묶음 줄 + 10×10 상자 칸) — 여는 동안 칸 위 가운데에 여는 상자
##   (흔들림 → 뚜껑 → 내용 줄이 하나씩, U27 연출 그대로) → 내용이 묶음 칸으로 날아감 / 안내 줄 (올린 칸 이름·설명, 누른 묶음 설명,
##   연 결과, "상자를 눌러 열어 보세요" / "보관함이 비었어요") / [한 번에 다 열기] [자동 열기: 켜짐·꺼짐]
## U31 위 줄 [보관함] [도감] 탭: 도감 = 지금 보너스 줄 ("지금 보너스: 상자 +2.5% · 황금 +4%") + 물건 5×4 (book_grid.gd) + 세트 보상 3줄,
##   칸에 올리면 안내 줄에 이름·수·다음 단계. 상자에서 물건이 나오면 [도감] 탭 위로 "도감 +1"이 떠오름 (book_bump)
extends VBoxContainer

const Feel = preload("res://scripts/ui/feel.gd")
const BoxPicture = preload("res://scripts/ui/box_picture.gd")
const BoxGrid = preload("res://scripts/ui/box_grid.gd")
const BookGrid = preload("res://scripts/ui/book_grid.gd")

signal open_at_pressed(index: int)   ## 상자 칸 (분실물 칸은 lost_pressed)
signal open_all_pressed
signal auto_toggled(on: bool)
signal lost_pressed

var head: Label
var grid: BoxGrid
var overlay: PanelContainer   ## 여는 동안 칸 위 가운데
var stage: BoxPicture         ## 여는 상자
var item_lines: Array[Label] = []   ## 지금 열린 상자 내용 줄 (보이는 차례대로)
var hint: Label               ## 안내 줄
var open_all_button: Button
var auto_button: Button
var cells: Array = []         ## 마지막 show_state 칸 목록 (Box.list: 상자 차례 + 분실물은 맨 끝). 상자 칸 i = cells[i]
var page := "box"             ## U31 "box" (보관함) / "book" (도감)
var box_tab_button: Button    ## [보관함]
var book_tab_button: Button   ## [도감]
var book: BookGrid            ## 도감 5×4
var book_bonus: Label         ## "지금 보너스: …"
var book_sets: Array[Label] = []   ## 세트 보상 줄
var book_entries: Array = []  ## 마지막 show_book (Box.book)
var bumps: Array[Label] = []  ## 떠오르는 중인 "도감 +N"

var _box_page: VBoxContainer
var _book_page: VBoxContainer
var _buttons: HBoxContainer

var _items: VBoxContainer
var _overlay_style: StyleBoxFlat
var _fly: Dictionary = {}     ## 연 내용 중 묶음 칸으로 날아갈 것 { 묶음 id: 수 }
var _reveal := -1             ## 뚜껑이 열린 진짜 시각 usec (-1 = 안 셈. 연출은 진짜 초)
var _result := ""             ## 마지막으로 연 결과 (안내 줄)
var tip_label: Label          ## U35 칸 위 결과 아래 안내 한 줄 (첫 상자: 무료권 쓰는 곳)
var _tip := ""
var _picked := ""             ## 누른 묶음 칸 설명 (안내 줄, 다른 칸을 올리면 지움)
var _font_sizes := {}
var _scale := 1.0


func _ready() -> void:
	var top := HBoxContainer.new()   # [보관함] [도감] + 머리 줄 (한 줄이라 창 높이를 안 늘림)
	add_child(top)
	box_tab_button = _button(top)
	box_tab_button.pressed.connect(show_page.bind("box"))
	book_tab_button = _button(top)
	book_tab_button.pressed.connect(show_page.bind("book"))
	head = _label(top, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	_box_page = VBoxContainer.new()
	add_child(_box_page)
	var holder := MarginContainer.new()   # 칸 위에 여는 상자를 겹침
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box_page.add_child(holder)
	grid = BoxGrid.new()
	grid.hovered.connect(_on_hover)
	grid.pressed.connect(_on_cell)
	holder.add_child(grid)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(center)
	overlay = PanelContainer.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_style = StyleBoxFlat.new()
	_overlay_style.bg_color = Feel.COLOR_PANEL_BG
	_overlay_style.border_color = Feel.COLOR_BOX["gold"]
	overlay.add_theme_stylebox_override("panel", _overlay_style)
	overlay.visible = false
	center.add_child(overlay)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(col)
	stage = BoxPicture.new("brown", Feel.BOX_STAGE_SIZE)
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.opened.connect(func(): _reveal = Time.get_ticks_usec())
	col.add_child(stage)
	_items = VBoxContainer.new()
	_items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_items)
	tip_label = _label(col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_label.visible = false
	_book_page = VBoxContainer.new()
	_book_page.visible = false
	add_child(_book_page)
	book_bonus = _label(_book_page, Feel.PANEL_SMALL_SIZE, Feel.COLOR_STAR)
	book = BookGrid.new()
	book.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	book.hovered.connect(func(_i): _show_hint())
	_book_page.add_child(book)
	for i in 3:
		book_sets.append(_label(_book_page, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	hint = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	hint.max_lines_visible = 2   # 다 열기 결과가 길어도 창이 캔버스 밖으로 안 커지게
	var buttons := HBoxContainer.new()
	_buttons = buttons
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
	show_page("box")


## 한 번만 넣는 글자 (언어를 바꾸면 다시)
func retranslate() -> void:
	box_tab_button.text = tr("BOX_TAB_BOX")
	book_tab_button.text = tr("BOX_TAB_BOOK")
	open_all_button.text = tr("BOX_OPEN_ALL")
	_auto_text()
	_result = ""   # 연 결과 줄은 그때 언어 글이라 지움
	_picked = ""


func _auto_text() -> void:
	auto_button.text = tr("BOX_AUTO_ON" if auto_button.button_pressed else "BOX_AUTO_OFF")


## U31 [보관함] / [도감] 탭 (누른 탭은 눌린 모양). 도감 값은 main.gd가 보이는 동안 show_book으로
func show_page(p: String) -> void:
	page = p
	_box_page.visible = p == "box"
	_buttons.visible = p == "box"
	_book_page.visible = p == "book"
	for bt: Button in [box_tab_button, book_tab_button]:   # 지금 탭은 금색 글자 (흐린 '꺼짐' 모양이면 안 고른 탭처럼 보여서)
		var on := (bt == box_tab_button) == (p == "box")
		for key in ["font_color", "font_hover_color", "font_pressed_color"]:
			bt.add_theme_color_override(key, Feel.COLOR_STAR if on else Feel.COLOR_DIM)
	_picked = ""
	_show_hint()


## U31 도감 (보이는 동안 매 프레임): entries = Box.book, bonus = Box.book_bonus { drop, gold }, sets = Box.book_sets [{ step, done, reward }]
func show_book(entries: Array, bonus: Dictionary, sets: Array) -> void:
	if entries != book_entries:
		book_entries = entries
		book.entries = entries
		book.queue_redraw()
	book_bonus.text = tr("BOOK_BONUS") % [_pct(float(bonus.get("drop", 1.0))), _pct(float(bonus.get("gold", 1.0)))]
	for i in book_sets.size():
		var l := book_sets[i]
		l.visible = i < sets.size()
		if not l.visible:
			continue
		var st: Dictionary = sets[i]
		var have := entries.filter(func(e): return int(e["step"]) >= int(st["step"])).size()
		var reward := tr("BOOK_REWARD_" + String(st["reward"]).to_upper())
		l.text = tr("BOOK_SET_DONE") % [int(st["step"]), reward] if st["done"] else tr("BOOK_SET") % [int(st["step"]), reward, have, entries.size()]
		l.add_theme_color_override("font_color", Feel.COLOR_STAR if st["done"] else Feel.COLOR_DIM)


## 배수 1.025 → "2.5", 1.04 → "4", 1.0 → "0"
func _pct(m: float) -> String:
	var v := snappedf((m - 1.0) * 100.0, 0.1)
	return str(roundi(v)) if is_equal_approx(v, roundf(v)) else String.num(v, 1)


## U31 상자에서 물건 n개가 도감으로: "도감 +n"이 보였다 흐려지며 사라짐 (진짜 초). v11 U60: [도감] 탭 위로 떠오르면 탭·창 제목 글과 겹쳐서
## → 같은 줄 머리 글 자리 왼쪽 ([도감] 탭 바로 오른쪽), 그동안 머리 글은 숨김. 새 것이 오면 앞 것은 지움
func book_bump(n: int) -> void:
	if n <= 0 or not is_inside_tree():
		return
	for old: Label in bumps:
		old.queue_free()
	bumps.clear()
	var l := Label.new()
	l.text = tr("BOOK_BUMP") % n
	l.add_theme_color_override("font_color", Feel.COLOR_STAR)
	l.add_theme_font_size_override("font_size", maxi(1, int(roundf(Feel.PANEL_TEXT_SIZE * _scale))))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.top_level = true
	add_child(l)
	l.reset_size()
	var at := head.get_global_rect()
	l.global_position = Vector2(at.position.x, at.get_center().y - l.size.y / 2.0)
	head.modulate.a = 0.0
	bumps.append(l)
	var tw := l.create_tween().set_ignore_time_scale(true)
	tw.tween_property(l, "modulate:a", 0.0, Feel.BOOK_BUMP_SECONDS).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		bumps.erase(l)
		head.modulate.a = 1.0
		l.queue_free())


## 보관함 상태 (보이는 동안 매 프레임): list = 칸 (Box.list), stacks = [[묶음 id, 수], …] (Feel.BOX_STACKS 차례), auto = 자동 열기
func show_state(list: Array, stacks: Array, auto: bool) -> void:
	if list != cells or stacks != grid.stacks:
		cells = list
		grid.cells = list.filter(func(c): return c["kind"] != "lost")
		grid.lost = grid.cells.size() < list.size()
		grid.stacks = stacks
		grid.queue_redraw()
	var boxes := grid.cells.size()
	head.text = tr("BOX_HEAD") % [boxes, _stack_n("ticket")]
	open_all_button.disabled = boxes == 0
	auto_button.set_pressed_no_signal(auto)
	_auto_text()
	_show_hint()


func _stack_n(id: String) -> int:
	for st: Array in grid.stacks:
		if st[0] == id:
			return maxi(0, int(st[1]) - int(grid.held.get(id, 0)))   # 날아오는 중인 것은 묶음 칸과 같이 나중에
	return 0


## 안내 줄: 올린 칸 > 누른 묶음 > 연 결과 > 기본 (도감 탭: 올린 물건 > "물건에 마우스를 올려 보세요")
func _show_hint() -> void:
	if page == "book":
		hint.text = _book_text(book.hover)
		return
	var t := _cell_text(grid.hover)
	if t == "":
		t = _picked
	if t == "":
		t = _result
	if t == "":
		t = tr("BOX_PICK" if not cells.is_empty() else "BOX_EMPTY")
	hint.text = t


## 도감 칸 글: 모은 것 "고무 오리 · 3개 · 다음 단계 5개" (맥스면 "… · 맥스"), 안 모은 것 "??? · 아직 없어요"
func _book_text(i: int) -> String:
	if i < 0 or i >= book_entries.size():
		return tr("BOOK_PICK")
	var e: Dictionary = book_entries[i]
	if int(e["count"]) <= 0:
		return tr("BOOK_CELL_NONE")
	var name := tr("BOX_JUNK_" + String(e["id"]).to_upper())
	return tr("BOOK_CELL") % [name, int(e["count"]), int(e["next"])] if int(e["next"]) > 0 else tr("BOOK_CELL_MAX") % [name, int(e["count"])]


## 칸 이름·설명 (빈 칸·칸 밖은 "")
func _cell_text(c: Dictionary) -> String:
	if c.is_empty():
		return ""
	var i: int = c["index"]
	if c == grid.lost_cell():
		return tr("BOX_CELL_LOST") if grid.lost else ""
	if c["where"] == "stack":
		return tr("BOX_STACK_" + String(grid.stacks[i][0]).to_upper()) % int(grid.stacks[i][1]) if i < grid.stacks.size() else ""
	return tr("BOX_CELL_" + String(grid.cells[i]["kind"]).to_upper()) if i < grid.cells.size() else ""


func _on_hover(_c: Dictionary) -> void:
	_picked = ""
	_show_hint()


func _on_cell(c: Dictionary) -> void:
	var i: int = c["index"]
	if c == grid.lost_cell():
		if grid.lost:
			lost_pressed.emit()
	elif c["where"] == "stack":
		_picked = _cell_text(c)   # 쓰는 곳 안내 (여기서 쓰지는 않음)
		_show_hint()
	elif i < grid.cells.size():
		open_at_pressed.emit(i)   # 상자 칸 i = Box.list i (분실물은 맨 끝이라 차례가 같음)


## 상자 하나(또는 다 열기)를 연 결과: 칸 위 가운데 상자 그림이 흔들리고 뚜껑이 열린 뒤 lines가 하나씩 → 잠깐 뒤 fly가 묶음 칸으로 날아감
## (lines = main.gd가 글로 만든 내용 줄, Feel.BOX_SHOW_LINES줄까지 + "…외 N개". fly = { 묶음 id "ticket"·"spare"·"call": 수 },
##  날아올 때까지 묶음 칸 수는 그만큼 빼고 보임)
## tip = 결과 아래 안내 한 줄 (U35 첫 상자. 있으면 결과를 BOX_TIP_SECONDS 더 띄우고, 닫힌 뒤 안내 줄에도 남김)
func show_opened(kind: String, lines: Array, fly: Dictionary = {}, tip := "") -> void:
	if lines.size() > Feel.BOX_SHOW_LINES:
		lines = lines.slice(0, Feel.BOX_SHOW_LINES - 1) + [tr("BOX_MORE") % (lines.size() - Feel.BOX_SHOW_LINES + 1)]
	for l in item_lines:
		_font_sizes.erase(l)
		l.queue_free()
	item_lines.clear()
	for t in lines:
		var l := _label(_items, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
		l.text = String(t)
		l.visible = false
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_OFF   # 한 줄로 (칸 위 상자 폭에 맞춰 꺾이지 않게)
		item_lines.append(l)
	_fly = fly
	grid.held = fly.duplicate()
	grid.queue_redraw()
	_result = " · ".join(lines) + ("\n" + tip if tip != "" else "")
	_tip = tip
	tip_label.text = tip
	tip_label.visible = false
	overlay.visible = true
	stage.reset(kind)
	stage.play()
	_reveal = -1
	_show_hint()
	set_process(true)


func _process(_delta: float) -> void:
	if _reveal < 0:
		return
	var since := (Time.get_ticks_usec() - _reveal) / 1000000.0
	for i in item_lines.size():
		item_lines[i].visible = since >= i * Feel.BOX_ITEM_SECONDS
	tip_label.visible = _tip != "" and since >= item_lines.size() * Feel.BOX_ITEM_SECONDS   # 내용 줄 다음
	if since >= item_lines.size() * Feel.BOX_ITEM_SECONDS + Feel.BOX_FLY_WAIT + (Feel.BOX_TIP_SECONDS if _tip != "" else 0.0):   # 다 보인 뒤 잠깐 → 묶음 칸으로 날아가고 칸 위 상자는 닫힘
		overlay.visible = false
		grid.fly(_fly.keys())
		_reveal = -1
		set_process(false)


## 내용 줄이 다 보였나 (확인용. 날아간 뒤에도 true)
func revealed() -> bool:
	return stage.phase == "open" and item_lines.all(func(l): return l.visible)


## 칸 크기 = 캔버스 칸 × 캔버스 정수배 (main.gd가 화면 크기가 바뀔 때)
func set_canvas_scale(k: int) -> void:
	if grid != null:
		grid.set_scale_k(float(maxi(1, k)))
		book.set_scale_k(float(maxi(1, k)))


func set_ui_scale(s: float) -> void:
	_scale = s
	if head == null:
		return
	add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	stage.custom_minimum_size = Feel.BOX_STAGE_SIZE * s
	tip_label.custom_minimum_size.x = Feel.BOX_TIP_WIDTH * s
	_overlay_style.set_border_width_all(maxi(1, int(roundf(Feel.PANEL_BORDER * s))))
	_overlay_style.set_content_margin_all(Feel.PANEL_PADDING * s)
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
