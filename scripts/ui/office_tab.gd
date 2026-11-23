## 대리점 사무실 화면 (v7a U2. 창업 뒤 띠·큰 화면 건물 줄의 사무실을 누르면). 세 칸:
## v10c U2: 칸 고르기 버튼은 지움 → 가게 탭 줄(shop.gd) [트럭·직원] [순위] [장부] = show_page(Page)
##   [트럭]: 보조 트럭 목록 ("2호차  +3 · 시간당 M원") + [보조 트럭 사기 (N원)] (모자라면 꺼짐 + "N원 모자람 · 약 N분 뒤", 다 샀으면 "더 살 수 없어요")
##   [순위표]: 잠긴 줄 3개(세계·전국·지역) + 시내 순위표: "다음 순위까지 시간당 N원", 라이벌 10곳 + 나 (내 줄 강조, 1위면 1위 색)
##   [장부]: 오늘 매출·직원 몫·세금·순이익 + 세율표 5줄 (지금 단계 강조)
##     v7b U2: 매출 아래 "· 그중 기업 계약 N원" (Company.today contract), 순이익 아래 "기업 계약 N / 3 · 시간당 N원"(Contract.hourly) +
##     "다음 계약까지 회사 평판 N" (Contract.next_reputation − 평판. 다 맺으면 "기업 계약을 모두 맺었어요")
## 순위·남은 양·오늘 집계·보조 트럭 값은 Company 값을, 라이벌 매출·세율은 balance 숫자를 그대로 보여 준다 (여기서 계산하지 않음).
## 트럭 시간당은 Trip.hourly_income (번 돈 기준. 튜닝숍 강화 칸과 같음). 버튼은 신호만 → main.gd → Company.buy_helper
## 라이벌 이름은 번역 파일 RIVAL_<번호> (번호 = balance rivals 순서, 0이 가장 작음), 단계 이름은 STAGE_<단계 id>
## v7b: [트럭] 칸에 트럭마다 (내 트럭부터) 줄 + [시내 · 시간당 N원] [장거리 · 시간당 N원] 스위치 (지금 고른 쪽 눌림) + 한 줄 안내:
##      바꾼 뒤 이번 바퀴가 끝나기 전이면 "다음 바퀴부터 장거리", 장거리가 잠겼으면 "장거리는 엔진 +10부터".
##      스위치 → route_pressed → main.gd → Trip.set_route. 잠금 단계는 balance routes.long.unlock_star
## v9c: 스위치 [자동 / 시내 / 장거리] (눌림 = Trip.route_mode), 더 버는 쪽 버튼에 "· 추천" (Trip.best_route),
##      그 아래 "시간당 시내 N원 · 장거리 M원" (Trip.route_income). "다음 바퀴부터"는 Trip.route ≠ route_id일 때 (자동이면 안 뜸).
##      [순위표] 라이벌 줄에 "트럭 N대" (Company.rival_trucks, rival_sales와 같은 순서)
## v11 U20 장 구조: [순위] 제목 = 지금 장 ("주택가 순위"/"도시 순위", Company.chapter_id), 라이벌 이름 = Company.rival_names, 잠긴 줄 = 지금 장 위 (도시·전국·세계),
##      1장(라이벌 없음)은 안내 한 줄만. 맨 위(어느 칸에서나) [도시 진출] (Company.can_advance) → 누르면 확인 칸 (세금 지금 → 다음 장, 새 라이벌 N곳, 보조 트럭 N대까지 =
##      balance tax_rates·chapters 그대로) → [진출하기] = advance_pressed → main.gd → Company.advance. 보조 트럭을 더 못 사면 이유 = Company.helper_lock.
##      3장 노선 스위치 이름은 "도시" (Trip.route_id가 "downtown")
extends VBoxContainer

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Contract = preload("res://scripts/core/contract.gd")
const Economy = preload("res://scripts/core/economy.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Town = preload("res://scripts/ui/town.gd")

## 스위치 순서와 이름 번역 키 (auto = 바퀴마다 더 버는 쪽)
const ROUTES := ["auto", "city", "long"]
const ROUTE_NAMES := { "auto": "OFFICE_ROUTE_AUTO", "city": "ROUTE_CITY", "long": "ROUTE_LONG" }
const DOWNTOWN := "downtown"   ## U20 3장 장 id (스위치 "city" 칸 이름이 "도시")

signal buy_pressed   ## [보조 트럭 사기]
signal route_pressed(i: int, id: String)   ## [자동] / [시내] / [장거리] (i = 트럭 번호, 0 = 내 트럭)
signal advance_pressed   ## U20 [도시 진출] → 확인 칸 [진출하기]

enum Page { TRUCKS, RANK, BOOKS }   ## shop.gd 사무실 탭 순서와 같음
## 잠긴 순위표 줄 (위가 큰 무대): 번역 키, 그 장 번호 (U20: 지금 장보다 위만 보임)
const LOCKED_SCOPES := [["RANK_SCOPE_GLOBAL", 5], ["RANK_SCOPE_NATIONAL", 4], ["RANK_SCOPE_DOWNTOWN", 3]]
const HEAD_KEYS := ["RANK_HEAD", "BOOKS_HEAD", "TAX_HEAD"]

var page := Page.TRUCKS
var advance_button: Button       ## U20 [도시 진출] (맨 위, can_advance일 때만)
var advance_box: VBoxContainer   ## U20 확인 칸 (advance_button을 누르면)
var advance_yes: Button          ## [진출하기]
var advance_no: Button           ## [취소]
var _advance_info: Label         ## "세금 3% → 5% · 새 라이벌 8곳 · 보조 트럭 4대까지"
var buy_button: Button
var truck_lines: Array[Label] = []   ## 보조 트럭 줄 (2호차부터)
var mine_line: Label                 ## 내 트럭 줄 (맨 위)
var route_buttons: Array[Dictionary] = []   ## 트럭 번호 → { "auto": Button, "city": Button, "long": Button }
var route_incomes: Array[Label] = []   ## 트럭 번호 → "시간당 시내 N원 · 장거리 M원"
var route_notes: Array[Label] = []   ## 트럭 번호 → "다음 바퀴부터 …" / "장거리는 엔진 +N부터" (없으면 숨김)
var locked_rows: Array[Label] = []   ## 잠긴 줄 3개
var rank_rows: Array[Label] = []     ## 시내 순위표 줄 (위가 1위. 라이벌 수 + 1)
var tax_rows: Array[Label] = []      ## 세율표 줄 (단계 순서)

var _pages := {}          ## Page → 칸 내용
var _truck_list: VBoxContainer
var _no_helper: Label
var _heads: Array[Label] = []   ## 순위표·장부·세율표 제목 (HEAD_KEYS 순)
var _buy_note: Label      ## "더 살 수 없어요" / "N원 모자람"
var _rank_next: Label     ## "다음 순위까지 시간당 N원" / 1위면 "시내 1위!"
var _rank_list: VBoxContainer
var _sales: Label
var _staff: Label
var _tax: Label
var _profit: Label
var _contract: Label        ## "· 그중 기업 계약 N원" (매출 아래)
var _contracts: Label       ## "기업 계약 N / 3 · 시간당 N원"
var _contract_next: Label   ## "다음 계약까지 회사 평판 N" / "기업 계약을 모두 맺었어요"
var _tax_list: VBoxContainer
var _scale := 1.0
var _font_sizes := {}     ## 글자 → 배수 곱하기 전 크기
var _blocks: Array[BoxContainer] = []   ## 트럭 칸·스위치 줄 (간격을 배수에 맞춤)


func _ready() -> void:
	# U20 [도시 진출] + 확인 칸 (어느 칸에서나 맨 위)
	advance_button = _button(self, "")
	advance_button.add_theme_color_override("font_color", Feel.COLOR_RANK_FIRST)
	advance_button.pressed.connect(func(): advance_box.visible = not advance_box.visible)
	advance_box = VBoxContainer.new()
	advance_box.visible = false
	add_child(advance_box)
	_blocks.append(advance_box)
	_advance_info = _label(advance_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	var yes_no := HBoxContainer.new()
	advance_box.add_child(yes_no)
	_blocks.append(yes_no)
	advance_yes = _button(yes_no, "")
	advance_no = _button(yes_no, "")
	for btn: Button in [advance_yes, advance_no]:
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advance_yes.pressed.connect(func():
		advance_box.visible = false
		advance_pressed.emit())
	advance_no.pressed.connect(func(): advance_box.visible = false)
	for pg: Page in [Page.TRUCKS, Page.RANK, Page.BOOKS]:
		var box := VBoxContainer.new()
		add_child(box)
		_pages[pg] = box

	# [트럭]
	var trucks: VBoxContainer = _pages[Page.TRUCKS]
	_truck_list = VBoxContainer.new()
	trucks.add_child(_truck_list)
	_no_helper = _label(trucks, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	buy_button = _button(trucks, "")
	buy_button.pressed.connect(func(): buy_pressed.emit())
	_buy_note = _label(trucks, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)

	# [순위표]: 다음 순위까지 (v11 U19: 맨 위에 늘 = 라이벌 매출을 넘는 것이 목표), 잠긴 줄 3개, 제목, 순위 줄들 (refresh에서 만듦)
	var rank: VBoxContainer = _pages[Page.RANK]
	_rank_next = _label(rank, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	for sc: Array in LOCKED_SCOPES:
		locked_rows.append(_label(rank, Feel.OFFICE_ROW_SIZE, Feel.COLOR_LOCKED))
	_heads.append(_label(rank, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	_rank_list = VBoxContainer.new()
	rank.add_child(_rank_list)

	# [장부]: 오늘 매출·직원 몫·세금·순이익, 세율표 (줄은 refresh에서 만듦)
	var books: VBoxContainer = _pages[Page.BOOKS]
	_heads.append(_label(books, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	_sales = _label(books, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_contract = _label(books, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_staff = _label(books, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_tax = _label(books, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_profit = _label(books, Feel.PANEL_TITLE_SIZE, Feel.COLOR_STAR)
	_contracts = _label(books, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_contract_next = _label(books, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_heads.append(_label(books, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	_tax_list = VBoxContainer.new()
	books.add_child(_tax_list)
	show_page(page)
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름). 바뀌는 글자는 refresh가 매 프레임
func retranslate() -> void:
	_no_helper.text = tr("OFFICE_NO_HELPER")
	advance_button.text = tr("OFFICE_ADVANCE")
	advance_yes.text = tr("OFFICE_ADVANCE_YES")
	advance_no.text = tr("OFFICE_ADVANCE_NO")
	for i in LOCKED_SCOPES.size():
		locked_rows[i].text = tr("RANK_LOCKED") % tr(LOCKED_SCOPES[i][0])
	for i in HEAD_KEYS.size():
		_heads[i].text = tr(HEAD_KEYS[i])


## 크기 배수 (1 = v0 패널). shop.gd가 같이 부른다
func set_ui_scale(s: float) -> void:
	_scale = s
	if _tax_list == null:
		return
	add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for box: BoxContainer in _pages.values():
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for box: BoxContainer in [_truck_list, _rank_list, _tax_list]:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s * 0.5)))
	for box: BoxContainer in _blocks:
		box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s * 0.5)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", _px(_font_sizes[c]))


## [트럭·직원] / [순위] / [장부] (shop.gd 탭 줄이 부름)
func show_page(p: Page) -> void:
	page = p
	for pg: Page in _pages:
		_pages[pg].visible = pg == p


## 산 직후: 새 트럭 줄이 커졌다 돌아옴
func show_bought(count: int) -> void:
	if count >= 1 and count <= truck_lines.size():
		Town.pop(truck_lines[count - 1], Feel.POP_PIVOT_LEFT)


## 상태에 맞게 글자와 버튼을 고친다 (보이는 동안 매 프레임)
func refresh(b: Balance, s: GameState) -> void:
	_refresh_advance(b, s)
	_refresh_trucks(b, s)
	_refresh_rank(b, s)
	_refresh_books(b, s)


func _refresh_trucks(b: Balance, s: GameState) -> void:
	var n := Company.helper_count(s)
	while route_buttons.size() < n + 1:
		_add_truck_block()
	for i in route_buttons.size():   # 트럭 번호 i (0 = 내 트럭, 보조 트럭 줄 = truck_lines[i − 1], 이름 "(i + 1)호차")
		var shown := i <= n
		route_notes[i].get_parent().visible = shown
		if not shown:
			continue
		var line := mine_line if i == 0 else truck_lines[i - 1]
		line.text = tr("OFFICE_TRUCK_LINE") % [tr("TRUCK_TAB_MINE") if i == 0 else tr("TRUCK_TAB_HELPER") % (i + 1), s.truck(i).star,
				Fmt.money(int(Trip.hourly_income(b, s, i)))]
		_refresh_route(b, s, i)
	_no_helper.visible = n == 0
	var price := Company.helper_price(b, s)
	buy_button.visible = price >= 0
	if price >= 0:
		buy_button.text = tr("OFFICE_BUY_HELPER") % Fmt.money(price)
	buy_button.disabled = not Company.can_buy_helper(b, s)
	if price < 0:   # U20: 잠김 이유 (그 트럭이 열리는 장 / 다 샀음)
		var lock := Company.helper_lock(b, s)
		_buy_note.text = tr(lock if lock != "" else "OFFICE_HELPER_FULL")
	elif s.money < price:
		_buy_note.text = tr("DEPOT_SHORT") % [Fmt.money(price - s.money), Fmt.wait_text(Economy.seconds_to_afford(price, s.money, Company.hourly_net(b, s)))]
	_buy_note.visible = price < 0 or s.money < price


## 트럭 i의 스위치: 고른 쪽 눌림, 더 버는 노선 "· 추천", 두 노선 시간당, 장거리 잠김이면 꺼짐 + 안내, 바꾼 노선이 다음 바퀴부터면 안내
func _refresh_route(b: Balance, s: GameState, i: int) -> void:
	var mode := Trip.route_mode(s, i)
	var best := Trip.best_route(b, s, i)
	var downtown := Company.chapter_id(b, s) == DOWNTOWN   # U20: 3장은 "city" 칸 = 도시
	for id: String in ROUTES:
		var btn: Button = route_buttons[i][id]
		var name := tr("ROUTE_DOWNTOWN") if downtown and id == "city" else tr(ROUTE_NAMES[id])
		btn.text = tr("OFFICE_ROUTE_BEST") % name if id == best else name
		btn.set_pressed_no_signal(id == mode)
	route_incomes[i].text = tr("OFFICE_ROUTE_INCOME_DOWNTOWN" if downtown else "OFFICE_ROUTE_INCOME") % [Fmt.money(int(Trip.route_income(b, s, i, "city"))), Fmt.money(int(Trip.route_income(b, s, i, "long")))]
	var open := Trip.can_long(b, s, i)
	route_buttons[i]["long"].disabled = not open
	var note := route_notes[i]
	var next := Trip.route(s, i)
	var pending := (next == "long") != (Trip.route_id(s, i, b) == "long")   # 바꿨는데 이번 바퀴는 아직 예전 노선 (U20: 시내 쪽 id는 장마다 달라 장거리인가만 봄)
	if pending:
		note.text = tr("OFFICE_ROUTE_NEXT") % (tr("ROUTE_DOWNTOWN") if downtown and next == "city" else tr(ROUTE_NAMES[next]))
	elif not open:
		note.text = tr("OFFICE_ROUTE_LOCKED") % b.routes["long"].get("unlock_star", 0)
	note.visible = pending or not open


## 트럭 하나의 칸: 줄 + 스위치 세 개 + 시간당 한 줄 + 안내 한 줄 (트럭 번호 = 만든 순서)
func _add_truck_block() -> void:
	var i := route_buttons.size()
	var block := VBoxContainer.new()
	_truck_list.add_child(block)
	var l := _label(block, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # 산 순간 커질 기준점
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	if i == 0:
		mine_line = l
	else:
		truck_lines.append(l)
	var row := HBoxContainer.new()
	block.add_child(row)
	var pair := {}
	for id: String in ROUTES:
		var btn := _button(row, "", Feel.PANEL_TEXT_SIZE)
		btn.toggle_mode = true   # 눌림 = 고른 노선 (refresh가 상태에 맞춤)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_color_override("font_pressed_color", Feel.COLOR_STAR)
		btn.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_STAR)
		btn.pressed.connect(func(): route_pressed.emit(i, id))
		pair[id] = btn
	route_buttons.append(pair)
	route_incomes.append(_label(block, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	route_notes.append(_label(block, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM))
	_blocks.append(block)
	_blocks.append(row)
	set_ui_scale(_scale)


## U20 [도시 진출]: can_advance일 때만. 확인 칸 글 = 세금 지금 장 → 다음 장 (balance tax_rates), 다음 장 라이벌 수·보조 트럭 수 (balance chapters)
func _refresh_advance(b: Balance, s: GameState) -> void:
	advance_button.visible = Company.can_advance(b, s)
	advance_box.visible = advance_box.visible and advance_button.visible
	if not advance_box.visible:
		return
	var st := Company.stage(s)
	var nxt := _next_chapter(b, s)
	_advance_info.text = Fmt.keep_words(tr("OFFICE_ADVANCE_ASK") % [Fmt.percent(b.tax_rates[st]), Fmt.percent(b.tax_rates[mini(st + 1, b.tax_rates.size() - 1)]),
			nxt.get("rivals", []).size(), int(nxt.get("helpers", 0))])   # 낱말 중간에서 안 접히게


## 다음 장 json 칸 (balance chapters[지금 장 번호] = 0부터 센 다음 장). 아직 없으면 빈 것
## shortcut: balance 칸 이름 chapters를 json 이름으로 짐작해 읽음 (약속에 다음 장 값 함수가 없어서). 함수가 생기면 그것으로
func _next_chapter(b: Balance, s: GameState) -> Dictionary:
	var chs = b.get("chapters")
	var k := Company.chapter(s)
	return chs[k] if chs is Array and k < chs.size() and chs[k] is Dictionary else {}


## 순위 줄: 내 자리 = Company.rank (위에서 rank번째). 나머지는 라이벌을 매출이 큰 순서로 (rival_sales는 오름차순, v9: 창업 뒤 매주 자란 값)
## U20: 지금 장 라이벌 (이름 Company.rival_names). 1장(rank 0)은 안내 한 줄만
func _refresh_rank(b: Balance, s: GameState) -> void:
	var rivals := Company.rival_sales(b, s)
	var trucks := Company.rival_trucks(b, s)
	var names := Company.rival_names(b, s)
	var ch := Company.chapter(s)
	var id := Company.chapter_id(b, s).to_upper()
	while rank_rows.size() < rivals.size() + 1:
		rank_rows.append(_label(_rank_list, Feel.OFFICE_ROW_SIZE, Feel.COLOR_TEXT))
	for i in LOCKED_SCOPES.size():
		locked_rows[i].visible = ch < LOCKED_SCOPES[i][1]
	var rank := Company.rank(b, s)
	_heads[0].text = tr("RANK_HEAD_" + id)
	_heads[0].visible = rank > 0
	if rank == 0:
		_rank_next.text = tr("RANK_RURAL")
	else:
		_rank_next.text = tr("RANK_TOP_" + id) if rank == 1 else tr("RANK_NEXT_FIRST" if rank == 2 else "RANK_NEXT") % Fmt.money(ceili(Company.next_gap(b, s)))
	_rank_next.add_theme_color_override("font_color", Feel.COLOR_RANK_FIRST if rank == 1 else Feel.COLOR_TEXT)
	var rival := rivals.size() - 1
	for row in rank_rows.size():
		var l := rank_rows[row]
		l.visible = rank > 0 and row <= rivals.size()
		if not l.visible:
			continue
		if row == rank - 1:
			l.text = tr("RANK_ROW") % [row + 1, tr("RANK_ME"), Fmt.money(int(Company.hourly_sales(b, s)))]
			l.add_theme_color_override("font_color", Feel.COLOR_RANK_FIRST if rank == 1 else Feel.COLOR_STAR)
		else:
			l.text = tr("RANK_RIVAL_ROW") % [row + 1, tr(names[rival]), trucks[rival], Fmt.money(int(rivals[rival]))]
			l.add_theme_color_override("font_color", Feel.COLOR_TEXT)
			rival -= 1


func _refresh_books(b: Balance, s: GameState) -> void:
	var d := Company.today(s)
	_sales.text = tr("BOOKS_SALES") % Fmt.money(d["sales"])
	_staff.text = tr("BOOKS_STAFF") % Fmt.money(d["staff"])
	_tax.text = tr("BOOKS_TAX") % Fmt.money(d["tax"])
	_profit.text = tr("BOOKS_PROFIT") % Fmt.money(d["profit"])
	_contract.text = tr("BOOKS_CONTRACT") % Fmt.money(d["contract"])
	_contracts.text = tr("BOOKS_CONTRACTS") % [Contract.count(s), b.contract_reputation.size(), Fmt.money(int(Contract.hourly(b, s)))]
	var need := Contract.next_reputation(b, s)
	_contract_next.text = tr("BOOKS_CONTRACT_ALL") if need < 0 else tr("BOOKS_CONTRACT_NEXT") % Fmt.count(maxi(need - s.reputation, 0))
	while tax_rows.size() < b.tax_rates.size():
		tax_rows.append(_label(_tax_list, Feel.OFFICE_ROW_SIZE, Feel.COLOR_DIM))
	for i in tax_rows.size():
		tax_rows[i].text = tr("TAX_ROW") % [tr("STAGE_" + b.company_stages[i].to_upper()), Fmt.percent(b.tax_rates[i])]
		tax_rows[i].add_theme_color_override("font_color", Feel.COLOR_STAR if i == Company.stage(s) else Feel.COLOR_DIM)


func _px(base: float) -> int:
	return maxi(1, int(roundf(base * _scale)))


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	_font_sizes[l] = font_size
	l.add_theme_font_size_override("font_size", _px(font_size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 긴 줄(영어 등)은 차고 폭 안에서 줄바꿈
	parent.add_child(l)
	return l


func _button(parent: Node, text: String, font_size: int = Feel.PANEL_BUTTON_SIZE) -> Button:
	var btn := Button.new()
	btn.text = text
	_font_sizes[btn] = font_size
	btn.add_theme_font_size_override("font_size", _px(font_size))
	btn.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	parent.add_child(btn)
	return btn
