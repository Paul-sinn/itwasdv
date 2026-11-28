## 튜닝숍 [방문] 칸 (v9, 옛 [명장] 칸). 세 번째 칸: [엔진 강화] [세팅 돌리기] [방문] [랩핑]
##   잠김: "엔진 +10을 달성하면 매주 손님이 찾아와요"
##   열림: 오늘 와 있으면 "오늘 ○○님이 와 있어요!", 이번 주 손님, 방문일 (안 고름 / 고른 요일 / 못 만남),
##         명장 보너스 설명 (셋 중 하나) + 이번 주 명장 방문에서 정해진 보너스, 전화번호부 (명함 있는 NPC + [전화]) + 거절 멘트
## 누가·언제·명함은 Visitor 함수로 읽기만. [전화]는 신호만 → main.gd → Visitor.recall (안 되면 main이 show_refused)
extends VBoxContainer

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const NpcDialog = preload("res://scripts/ui/npc_dialog.gd")

signal call_pressed(id: String)   ## 전화번호부 [전화]

## 다시 부르기를 거절할 때 (하나를 골라 보여 줌. 연출이라 결과와 상관없음)
const REFUSE_KEYS := ["VISIT_REFUSE_1", "VISIT_REFUSE_2", "VISIT_REFUSE_3", "VISIT_REFUSE_4"]

var call_buttons := {}   ## NPC id → 전화번호부 [전화]
var _card_names := {}    ## NPC id → 전화번호부 이름 글자

var _locked: Label
var _open_box: VBoxContainer
var _today: Label      ## "오늘 마술사님이 와 있어요!"
var _who: Label        ## "이번 주 손님: 마술사"
var _day: Label        ## "방문일: 목요일" / "아직 안 골랐어요" / "목요일 · 못 만났어요"
var _rule: Label       ## 명장 보너스 설명 + 셋
var _bonus: Label      ## "이번 방문 보너스: …" (이번 주 명장이 와서 정해졌을 때만)
var _others: Label     ## v11 U54 그 아래 작게 "다른 날엔: …"
var _book_title: Label
var _book_empty: Label
var _book: VBoxContainer
var _reply: Label      ## 거절 멘트 (다음에 [전화]를 누를 때까지)
var _scale := 1.0
var _font_sizes := {}  ## 글자 → 배수 곱하기 전 크기


func _ready() -> void:
	_locked = _label(self, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	_open_box = VBoxContainer.new()
	add_child(_open_box)
	_today = _label(_open_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_MASTER)
	_who = _label(_open_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_day = _label(_open_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_STAR)
	_rule = _label(_open_box, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_bonus = _label(_open_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_MASTER)
	_others = _label(_open_box, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_book_title = _label(_open_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_book_empty = _label(_open_box, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_book = VBoxContainer.new()
	_open_box.add_child(_book)
	_reply = _label(_open_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_FAIL)
	_reply.visible = false
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름). 바뀌는 글자는 refresh가 매 프레임
func retranslate() -> void:
	_book_title.text = tr("VISIT_BOOK")
	_book_empty.text = tr("VISIT_BOOK_EMPTY")
	for id: String in call_buttons:
		_card_names[id].text = tr(NpcDialog.NAMES[id])
		call_buttons[id].text = tr("VISIT_CALL")
	_reply.visible = false   # 거절 멘트는 고른 언어로 다시 안 만듦 (다음 [전화]까지 숨김)


func set_ui_scale(s: float) -> void:
	_scale = s
	if _book == null:
		return
	for box: BoxContainer in [self, _open_box, _book]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", maxi(1, int(roundf(_font_sizes[c] * s))))


## 지금 상태대로 글자·버튼 (보이는 동안 매 프레임)
func refresh(b: Balance, s: GameState) -> void:
	var open := Visitor.is_unlocked(s)
	_locked.visible = not open
	_open_box.visible = open
	if not open:
		_locked.text = tr("VISIT_LOCKED") % b.master_unlock_star
		return
	var here := Visitor.today(s)
	_today.visible = here != ""
	if _today.visible:
		_today.text = tr("VISIT_TODAY") % tr(NpcDialog.NAMES[here])
	var who := Visitor.week_who(s)
	_who.visible = who != ""
	if _who.visible:
		_who.text = tr("VISIT_WHO") % tr(NpcDialog.NAMES[who])
	var day := Visitor.visit_day(s)
	_day.visible = who != ""
	if Visitor.missed(s) != "":
		_day.text = tr("VISIT_DAY_MISSED") % Fmt.day_name(day)
	elif day >= 0:
		_day.text = tr("VISIT_DAY") % Fmt.day_name(day)
	else:
		_day.text = tr("VISIT_DAY_NONE")
	var bonus := Master.week_bonus(s)
	_bonus.visible = bonus != ""   # 이번 주 명장이 와서 정해졌으면 그 보너스만, 아니면 셋 설명 (1280x720에서 칸이 넘치지 않게)
	_rule.visible = not _bonus.visible
	_others.visible = _bonus.visible
	if _bonus.visible:
		_bonus.text = tr("MASTER_BONUS_LINE") % Fmt.master_bonus(b.master_bonuses, bonus)
		_others.text = Fmt.master_others(b.master_bonuses, b.master_bonus_ids, bonus)
	else:
		var lines := PackedStringArray([tr("VISIT_MASTER_RULE")])
		for id: String in b.master_bonus_ids:
			lines.append("· " + Fmt.master_bonus(b.master_bonuses, id))
		_rule.text = "\n".join(lines)
	var cards := Visitor.cards(s)
	_book_empty.visible = cards.is_empty()
	for id: String in cards:
		if not call_buttons.has(id):
			_add_card(id)


## [전화]가 거절됨 → 그 NPC 이름과 거절 멘트 하나
func show_refused(id: String) -> void:
	_reply.text = tr(REFUSE_KEYS.pick_random()) % tr(NpcDialog.NAMES[id])
	_reply.visible = true


## 전화번호부 한 줄: NPC 이름 + [전화] (명함은 안 사라져서 지우지 않음)
func _add_card(id: String) -> void:
	var row := HBoxContainer.new()
	_book.add_child(row)
	var who := _label(row, Feel.PANEL_TEXT_SIZE, Feel.NPC_FACE_COLORS[id])
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.text = tr(NpcDialog.NAMES[id])
	_card_names[id] = who
	var btn := Button.new()
	btn.text = tr("VISIT_CALL")
	btn.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	_font_sizes[btn] = Feel.PANEL_BUTTON_SIZE
	btn.pressed.connect(func():
		_reply.visible = false
		call_pressed.emit(id))
	row.add_child(btn)
	call_buttons[id] = btn
	set_ui_scale(_scale)


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	_font_sizes[l] = font_size
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 긴 줄(영어 등)은 차고 폭 안에서 줄바꿈
	parent.add_child(l)
	return l
