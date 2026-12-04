## v10c 정비소 메뉴 판 내용: [강화] = 엔진 강화, [상점] = 스페어 엔진 사기 (garage_panel.gd에서 떼어 옮김, 내용·연출 그대로).
##   [강화]: "엔진 +N" + 스페어 개수, 명장 보너스 줄, 시간당 수입, 성공·실패·퍼짐 확률, 퍼짐 설명, 비용,
##          못 누르는 이유(스페어 없음 / 돈 모자람 · 약 N분 뒤), [강화] [고급 스페어 쓰기] [상점으로]
##          v11 U99 [?] 창은 5줄 이하: 시간당 → 성공하면, 성공·실패·퍼짐, 퍼지면, (명장 날) 명장 줄·원래 값.
##          (뺀 것: 시간당 수익 %, 처음보다 ×배, 지금 돈이면 N번 시도 가능, 누른 횟수)
##          v11 U97 보험사 날: [강화] 아래 [터지면 보험사 수리] 스위치 (기본 꺼짐) + "수리비 $N (다시 올리려면 평균 $M)" (켰는데 돈이 모자라면 빨강)
##   [상점]: 들고 있는 스페어 개수, 설명, [스페어 엔진 사기], 모자란 금액, 산 결과
## v11 U12: 제목 아래 "속도 ×지금 → ×성공하면" (크게, 오르는 쪽 강조색) + 엔진 힘 막대.
##   값은 Enhance.preview 그대로 (화면에서 배수·수익 계산 안 함). 최고 단계면 지금 배수만
## v11 U33 위 줄 스페어 = "필요/가진 수" ("스페어 1/10", 모자라면 빨강 + [상점으로], 안 퍼지는 단계 "스페어 0/10 · 이 단계는 안 퍼져요"), 줄면 깜빡.
##   스페어 값을 미리 떼어 두는 계산은 없음 (이유 줄은 Enhance.block_reason 그대로)
## 확률·비용·수리비는 Enhance·Economy 값을 그대로. 버튼은 신호만 → shop.gd → main.gd → scripts/core
## 강화 결과 한마디는 가게 대화창(shop.gd show_result)에 뜬다
## v11 U111 A18c 판 그림 (PanelSkin, 지금 장 묶음, shop.gd가 set_skin): 줄마다 조각을 9칸 늘림 판으로 씌움. 차례 =
##   정보판 [엔진 +N → +N+1 · 가진 돈 / 속도 ×a → ×b · 스페어 · ?] → 게이지 → 다음 구간 줄 → 성공·유지·퍼짐 같은 크기 3칸 → "성공하면 시간당 +$N"
##   → [강화] (안에 비용, 못 누르면 회색 그림) → [+17까지 한 번에]·[고급 스페어 쓰기]·[상점으로] → 못 누르는 이유 → 보험사 스위치 줄 → 수리비 줄.
##   판 줄 "성공 확률 N%"·"퍼질 확률 N%"·"비용 $N"은 3칸·버튼으로 옮겨 숨김 (글은 그대로 채움). 그림이 없으면 같은 차례로 평평하게
extends VBoxContainer

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Tier = preload("res://scripts/core/tier.gd")
const Power = preload("res://scripts/ui/power.gd")
const Road = preload("res://scripts/ui/road.gd")
const Town = preload("res://scripts/ui/town.gd")
const PanelSkin = preload("res://scripts/ui/panel_skin.gd")
const CELL_KEYS := ["success", "keep", "destroy"]   ## v11 U111 확률 3칸 (Feel.COLOR_PROB, prob_<키>.png). 유지 = Enhance.chances_for "fail"

signal enhance_pressed
signal spare_pressed
signal premium_toggled(on: bool)   ## [고급 스페어 쓰기] (main이 state.use_premium에 넣고 저장)
signal to_store_pressed            ## 스페어가 없어 막혔을 때 [상점으로]
signal repair_toggled(on: bool)    ## v11 U97 [터지면 보험사 수리] 스위치 (main이 Enhance.set_repair_on → 저장)
signal help_pressed                 ## v11 U82 제목 줄 [?] → main이 자세히 창 (detail_lines)
signal bulk_pressed                 ## v11 U107 ⑤ [+17까지 한 번에] (main이 Enhance.bulk_safe)

enum Page { ENHANCE, STORE }

var page := Page.ENHANCE
var danger := false              ## 지금 단계가 퍼질 수 있나. 가게 테두리 빨강 (refresh가 채움)
var premium_button: Button       ## [강화] 옆 [고급 스페어 쓰기] 켜기/끄기 (고급 스페어가 있을 때만 보임. 눌린 모양 = state.use_premium)
var to_car_button: Button        ## 스페어가 없어 강화가 막혔을 때 [상점으로]
var repair_button: CheckButton   ## v11 U97 보험사 날 [강화] 아래 [터지면 보험사 수리] 스위치 (눌린 모양 = Enhance.repair_on, 기본 꺼짐)

var _engine_box: VBoxContainer   ## [강화]
var _title_row: HBoxContainer    ## [엔진 +N] ... [스페어 엔진 N개]
var _title: Label
var _master_line: Label          ## "명장 방문 중: a · b · c" 보너스 셋 한 줄 (v11 U56, 줄바꿈 됨, 방문 중에만)
var _spares: Label               ## "스페어 엔진 N개"
var _speed_row: HFlowContainer   ## U12 "속도 ×1.90 →" "×2.00" (판 폭을 넘으면 다음 줄로)
var _speed: Label
var _speed_next: Label           ## 오르는 쪽 (강조색). 최고 단계면 숨김
var _income: Label
var tier_label: Label            ## v11 U67 "다음 구간 +15까지 3단계 · 적재 +1건" (한 단계 남으면 "다음 성공이면 구간 +15 · …" 금색), 판 맨 아래 ("누른 횟수" 줄 밑). json에 구간이 없으면 숨김
var _chances: Label
var _danger: Label
var _danger_note: Label          ## "퍼지면 스페어 엔진 1개를 써서 +15로"
var _cost: Label                 ## "비용 N원". 값은 할인된 값 (Economy.enhance_cost)
var _cost_row: HBoxContainer     ## v11 U54 [비용 줄 | 옆에 작게 원래 값]
var _cost_was: Label             ## U54 명장 "강화비 할인" 날: "원래 1.75억원 · 명장 할인 −20%" (Label은 줄 긋기가 없어 글로)
var _repair_note: Label          ## v11 U97 스위치 아래 "수리비 $N (다시 올리려면 평균 $M)" (끔 흐림 / 켬 보험 색 / 켰는데 돈이 모자라면 빨강) / 안 퍼지는 단계 안내
var _wait: Label                 ## 못 누르는 이유: 스페어 없음 / 돈 모자람 (약 N분 뒤)
var _enhance_row: HFlowContainer ## [강화] [고급 스페어 쓰기] [상점으로] (판 폭을 넘으면 다음 줄로)
var _enhance_button: Button
var bulk_button: Button   ## v11 U107 ⑤ [강화] 옆 [+17까지 한 번에] (퍼질 수 있는 단계 = Enhance.needs_spare면 숨김)
var _car_box: VBoxContainer      ## [상점]
var _car_spares: Label
var _car_note: Label             ## "+18부터 강화하려면 1개가 있어야 해요…"
var _spare_button: Button
var _car_wait: Label             ## 모자란 금액
var _car_result: Label
var _busy := false               ## 강화 결과를 기다리는 중 (뜸)
var blink: Tween                 ## U33 스페어 수가 줄 때 깜빡임 (확인용)
var _last_have := -1             ## 지난 refresh의 쓸 수 있는 스페어 수
var _scale := 1.0
var _font_sizes := {}            ## 글자 → 배수 곱하기 전 크기
var _bar: PowerBar               ## v11 U12 엔진 힘 막대
var help_button: Button          ## v11 U82 [?] (판에서 뺀 숫자 = detail_lines)
var _title_next: Label           ## U82 제목 옆 "→ +N+1" (최고 단계면 숨김)
var _more: VBoxContainer         ## U82 판에서 뺀 줄들을 담는 숨긴 칸 (각 줄 visible = 그 줄이 지금 뜻이 있나 → [?] 창에 그 줄)
var _chances_all: Label          ## U82 "성공 18% · 실패(유지) 80% · 퍼짐 2%" ([?] 창, 판은 _chances = 성공 확률만)
var _money: Label                ## v11 U111 정보판 오른쪽 위 가진 돈 (그림 판일 때. 평평하면 가게 머리 줄에)
var _probs: HBoxContainer        ## U111 성공·유지·퍼짐 3칸 (같은 크기)
var cells: Array[PanelContainer] = []   ## U111 확률 칸 (CELL_KEYS 차례)
var cell_names: Array[Label] = []
var cell_pcts: Array[Label] = []
var gain_label: Label            ## U111 "성공하면 시간당 +$N" (Trip.hourly_net_at 다음 단계 − 지금, U45 값 그대로)
var cost_in: Label               ## U111 [강화] 버튼 안 아래 비용
var region := ""                 ## U111 판 그림 묶음 ("" = 그림 없음)
var _k := 1                      ## U111 캔버스 배수 (조각 크기)
var _skins := {}                 ## U111 PanelContainer → 조각 이름
var _empty := StyleBoxEmpty.new()


## v11 U12 엔진 힘 막대: 칸 = +0~+최고 단계, 지금 단계까지 채움, 다음 칸 깜빡임 (움직임 줄이기면 켜 둔 채),
## 힘이 크게 뛰는 구간 시작 (b.power_gain이 바뀌는 칸 앞) = 굵은 눈금. 숫자는 json에서 (refresh)
class PowerBar extends Control:
	var star := 0
	var cells := 0                ## 칸 수 = 최고 단계
	var ticks: Array[int] = []    ## 굵은 눈금이 앞에 오는 칸 k (power_gain[k] != power_gain[k − 1])
	var k := 1.0                  ## 판 배수
	var next_lit := false         ## 이번에 그린 다음 칸이 켜졌나 (확인용)
	var region := ""              ## v11 U111 그림 게이지 묶음 ("" = 도형 칸)
	var art_k := 1                ## U111 캔버스 배수
	var lit := 0                  ## U111 그림 게이지에서 켠 칸 수 (확인용) = 단계 / 최고 단계 × 그림 칸 수 반올림

	## 진짜 초 seconds에 다음 칸이 켜졌나
	static func lit_at(seconds: float) -> bool:
		return Prefs.get_value("ui/reduce_motion") or fmod(seconds, Feel.ENGINE_BAR_BLINK) < Feel.ENGINE_BAR_BLINK / 2.0

	func _draw() -> void:
		if cells <= 0:
			return
		var empty := PanelSkin.tex(region, "gauge_empty", art_k) if region != "" else null
		if empty != null:
			_draw_art(empty)
			return
		var gap := maxf(1.0, roundf(k))
		var over := roundf(Feel.ENGINE_BAR_TICK_OVER * k)
		var w := (size.x - gap * (cells - 1)) / cells
		next_lit = star < cells and lit_at(Time.get_ticks_msec() / 1000.0)
		for i in cells:
			var c := Feel.COLOR_ENGINE_BAR_FILL if i < star else (Feel.COLOR_ENGINE_BAR_NEXT if i == star and next_lit else Feel.COLOR_ENGINE_BAR_EMPTY)
			draw_rect(Rect2(i * (w + gap), over, w, size.y - over * 2.0), c)
		var t := maxf(2.0, roundf(2.0 * k))
		for i in ticks:
			draw_rect(Rect2(i * (w + gap) - (gap + t) / 2.0, 0.0, t, size.y), Feel.COLOR_ENGINE_BAR_TICK)

	## v11 U111 A18c 게이지: 빈 칸 그림 위에 찬 칸 그림을 칸 (manifest cells_local) 단위로 왼쪽부터. 판이 좁으면 줄여 그림
	func _draw_art(empty: Texture2D) -> void:
		var full := PanelSkin.tex(region, "gauge_full", art_k)
		var at := PanelSkin.cells(region)
		var f := minf(1.0, size.x / empty.get_width())
		var top: float = PanelSkin.expand(region, "gauge_empty")[0] * art_k
		var r := Rect2(Vector2(floorf((size.x - empty.get_width() * f) / 2.0), -top * f), empty.get_size() * f)
		draw_texture_rect(empty, r, false)
		lit = roundi(float(star) / cells * at.size())
		next_lit = star < cells and lit_at(Time.get_ticks_msec() / 1000.0)
		for i in at.size():
			if full == null or i > lit or (i == lit and not next_lit):
				continue
			var x0: float = at[i][0] * art_k
			var w: float = (at[i][1] - at[i][0] + 1) * art_k
			draw_texture_rect_region(full, Rect2(r.position + Vector2(x0 * f, 0.0), Vector2(w, full.get_height()) * f),
					Rect2(x0, 0.0, w, full.get_height()), Color(1, 1, 1, 0.55) if i == lit else Color.WHITE)


func _ready() -> void:
	var e := VBoxContainer.new()
	_engine_box = e
	add_child(e)
	var lines := VBoxContainer.new()   # v11 U111 정보판: [엔진 +N → +N+1 · 돈] / [속도 ×a → ×b · 스페어 · ?]
	lines.add_theme_constant_override("separation", 0)
	_skin_box(e, "info").add_child(lines)
	_title_row = HBoxContainer.new()
	lines.add_child(_title_row)
	_title = _label(_title_row, Feel.PANEL_TITLE_SIZE, Feel.COLOR_STAR)
	_title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # 글자 폭만큼만 (커질 때 기준점이 글자에 맞게)
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title_next = _label(_title_row, Feel.PANEL_TITLE_SIZE, Feel.COLOR_SETTING_GAIN_BETTER)   # v11 U82 지금 단계 → 다음 단계
	_title_next.autowrap_mode = TextServer.AUTOWRAP_OFF
	_money = _label(_title_row, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_money.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var second := HBoxContainer.new()
	lines.add_child(second)
	_speed_row = HFlowContainer.new()   # v11 U84 덧 판에 남김 (단계 줄 바로 아래, U82에서 [?]로 뺐다가 되돌림)
	_speed_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	second.add_child(_speed_row)
	_speed = _label(_speed_row, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	_speed_next = _label(_speed_row, Feel.PANEL_TITLE_SIZE, Feel.COLOR_SETTING_GAIN_BETTER)
	_spares = _label(second, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	for l: Label in [_speed, _speed_next, _spares, _money]:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
	for l: Label in [_spares, _money]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	help_button = _button(second, "?")   # v11 U82
	help_button.pressed.connect(func(): help_pressed.emit())
	_bar = PowerBar.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.add_child(_bar)
	tier_label = _label(_skin_box(e, "caption"), Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)   # v11 U67 다음 구간 (U111 게이지 바로 아래)
	tier_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_probs = HBoxContainer.new()   # v11 U111 성공·유지·퍼짐 같은 크기 3칸
	e.add_child(_probs)
	for key: String in CELL_KEYS:
		var cell := _skin_box(_probs, "prob_" + key)
		cell.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL   # 셋 다 같은 비율 → 같은 폭
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		cell.add_child(v)
		var name := _label(v, Feel.PANEL_SMALL_SIZE, Feel.COLOR_PROB[key])
		var pct := _label(v, Feel.PANEL_PROB_SIZE, Feel.COLOR_PROB[key])
		for l: Label in [name, pct]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
		cells.append(cell.get_parent())
		cell_names.append(name)
		cell_pcts.append(pct)
	gain_label = _label(_skin_box(e, "gain"), Feel.PANEL_TEXT_SIZE, Feel.COLOR_PANEL_GAIN)
	gain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_master_line = _label(e, Feel.PANEL_SMALL_SIZE, Feel.COLOR_MASTER)
	_income = _label(e, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_chances = _label(e, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)   # U111 판에선 숨김 (3칸이 대신)
	_danger = _label(e, Feel.PANEL_DANGER_SIZE, Feel.COLOR_DANGER)   # U111 판에선 숨김 (퍼짐 칸이 대신)
	_danger_note = _label(e, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_cost_row = HBoxContainer.new()   # U111 판에선 숨김 (비용은 [강화] 버튼 안 cost_in)
	e.add_child(_cost_row)
	_cost = _label(_cost_row, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_cost.autowrap_mode = TextServer.AUTOWRAP_OFF   # 짧은 줄 (옆 원래 값이 남은 폭에서 줄바꿈)
	_cost_was = _label(_cost_row, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_cost_was.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cost_was.size_flags_vertical = Control.SIZE_SHRINK_END   # 큰 비용 글 아랫줄에 맞춤
	for c: Control in [_chances, _danger, _cost_row]:
		c.visible = false

	# v11 U111 [강화] 한 줄 (버튼 안 아래에 비용), 그 아래 [+17까지 한 번에] [고급 스페어 쓰기] [상점으로] (판 폭을 넘으면 다음 줄로)
	_enhance_button = _button(e, "")
	_enhance_button.pressed.connect(func(): enhance_pressed.emit())
	cost_in = _label(_enhance_button, Feel.PANEL_TEXT_SIZE, Feel.COLOR_PANEL_BUTTON_COST)
	cost_in.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_in.autowrap_mode = TextServer.AUTOWRAP_OFF
	cost_in.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_enhance_row = HFlowContainer.new()
	e.add_child(_enhance_row)
	bulk_button = _button(_enhance_row, "")   # U107
	bulk_button.pressed.connect(func(): bulk_pressed.emit())
	premium_button = _button(_enhance_row, "")
	premium_button.toggle_mode = true
	premium_button.add_theme_color_override("font_pressed_color", Feel.COLOR_SPARE)
	premium_button.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_SPARE)
	premium_button.toggled.connect(func(on: bool): premium_toggled.emit(on))
	to_car_button = _button(_enhance_row, "")
	to_car_button.pressed.connect(func(): to_store_pressed.emit())
	for btn in [bulk_button, premium_button, to_car_button]:
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wait = _label(_skin_box(e, "small"), Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	repair_button = CheckButton.new()   # v11 U97 [강화] 아래 (스위치 그림은 set_ui_scale이 판 배수로 그림)
	_font_sizes[repair_button] = Feel.PANEL_TEXT_SIZE
	repair_button.focus_mode = Control.FOCUS_NONE
	repair_button.add_theme_color_override("font_pressed_color", Feel.COLOR_INSURED)
	repair_button.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_INSURED)
	repair_button.toggled.connect(func(on: bool): repair_toggled.emit(on))
	_skin_box(e, "switch_row").add_child(repair_button)
	_repair_note = _label(_skin_box(e, "small"), Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_more = VBoxContainer.new()   # v11 U82 판에서 뺀 줄들 (숨김. [?] 창이 읽음): 명장·시간당·실패/퍼짐 세부·퍼짐 뒤·원래 값 (U99 5줄 이하)
	_more.visible = false
	e.add_child(_more)
	_chances_all = _label(_more, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	for c: Control in [_master_line, _income, _danger_note, _cost_was]:
		c.reparent(_more)
	_more.move_child(_chances_all, _more.get_child_count() - 1)

	_car_box = VBoxContainer.new()
	add_child(_car_box)
	_car_spares = _label(_car_box, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	_car_note = _label(_car_box, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_spare_button = _button(_car_box, "")
	_spare_button.pressed.connect(func(): spare_pressed.emit())
	_car_wait = _label(_car_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	_car_result = _label(_car_box, Feel.PANEL_TEXT_SIZE, Feel.COLOR_SUCCESS)
	_car_result.visible = false
	show_page(page)
	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름). 바뀌는 글자는 refresh가 매 프레임
func retranslate() -> void:
	_enhance_button.text = tr("GARAGE_ENHANCING" if _busy else "GARAGE_ENHANCE")
	premium_button.text = tr("GARAGE_USE_PREMIUM")
	repair_button.text = tr("GARAGE_REPAIR_SWITCH")
	to_car_button.text = tr("GARAGE_TO_CAR")
	for i in CELL_KEYS.size():
		cell_names[i].text = tr("GARAGE_CELL_" + CELL_KEYS[i].to_upper())


func set_ui_scale(s: float) -> void:
	_scale = s
	if _engine_box == null:
		return
	add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	var gap := int(roundf(Feel.PANEL_GAP_SMALL * s))
	for row: Control in [_engine_box, _car_box, _title_row]:
		row.add_theme_constant_override("separation", gap)
	for flow: HFlowContainer in [_enhance_row, _speed_row]:
		flow.add_theme_constant_override("h_separation", gap)
		flow.add_theme_constant_override("v_separation", gap)
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", _px(_font_sizes[c]))
	_bar.k = s
	var h := maxi(Feel.REPAIR_SWITCH_HEIGHT, roundi(Feel.REPAIR_SWITCH_HEIGHT * s))   # v11 U97 스위치 그림 (판 배수만큼 크게)
	for on: bool in [true, false]:
		var tex := switch_icon(on, h)
		var key := "checked" if on else "unchecked"
		repair_button.add_theme_icon_override(key, tex)
		repair_button.add_theme_icon_override(key + "_disabled", tex)
	_apply_skin()


## v11 U111 판 그림 묶음 (PanelSkin.region, "" = 그림 없음)·캔버스 배수 (shop.gd가 지금 장·layout에 맞춰)
func set_skin(region_id: String, k: int) -> void:
	if region_id == region and k == _k:
		return
	region = region_id
	_k = k
	_apply_skin()


## U111 줄마다 조각 판 (그림이 없으면 빈 판 = 평평한 모양), 게이지, [강화] 버튼 그림 (평소·눌림·못 누름) + 안 아래 비용 자리
func _apply_skin() -> void:
	if _engine_box == null:
		return
	for b: PanelContainer in _skins:
		var sb := PanelSkin.box(region, _skins[b], _k) if region != "" else null
		b.add_theme_stylebox_override("panel", sb if sb != null else _empty)
	_fit_rows()
	_bar.region = region
	_bar.art_k = _k
	if region != "":
		_engine_box.add_theme_constant_override("separation", Feel.PANEL_ROW_GAP * _k)
		_probs.add_theme_constant_override("separation", Feel.PANEL_CELL_GAP * _k)
		for c: Label in cell_names:
			c.get_parent().add_theme_constant_override("separation", -Feel.PANEL_CELL_TIGHT * _k)
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:   # 스위치 줄 그림이 바탕. 단추 위아래 여백이 줄 밖 [강화]까지 닿지 않게
			repair_button.add_theme_stylebox_override(st, _empty)
	else:
		_engine_box.remove_theme_constant_override("separation")
		_probs.remove_theme_constant_override("separation")
		for c: Label in cell_names:
			c.get_parent().add_theme_constant_override("separation", 0)
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			repair_button.remove_theme_stylebox_override(st)
	var gauge := PanelSkin.tex(region, "gauge_empty", _k) if region != "" else null
	var over: Array = PanelSkin.expand(region, "gauge_empty")   # 게이지 그림도 자리보다 위아래로 넘쳐 그림
	_bar.custom_minimum_size.y = gauge.get_height() - (over[0] + over[1]) * _k if gauge != null else roundf((Feel.ENGINE_BAR_HEIGHT + Feel.ENGINE_BAR_TICK_OVER * 2.0) * _scale)
	var cost_h := cost_in.get_combined_minimum_size().y
	var pad := 0.0
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		_enhance_button.remove_theme_stylebox_override(st)
		var piece: String = { "normal": "button_normal", "hover": "button_normal", "disabled": "button_disabled" }.get(st, "button_pressed")
		var art := PanelSkin.box(region, piece, _k) if region != "" else null
		var sb: StyleBox = (art if art != null else _enhance_button.get_theme_stylebox(st)).duplicate()
		pad = sb.get_content_margin(SIDE_BOTTOM)
		sb.set_content_margin(SIDE_BOTTOM, pad + cost_h)   # 버튼 글 "강화"는 위로, 비용은 그 아래 (cost_in)
		_enhance_button.add_theme_stylebox_override(st, sb)
	_enhance_button.add_theme_stylebox_override("focus", _empty)
	cost_in.offset_top = -pad - cost_h
	cost_in.offset_bottom = -pad


func show_page(p: Page) -> void:
	page = p
	_engine_box.visible = p == Page.ENHANCE
	_car_box.visible = p == Page.STORE
	_car_result.visible = false


func is_busy() -> bool:
	return _busy


## 뜸 시작: 버튼 잠그고 "강화 중…"
func begin_suspense() -> void:
	_busy = true
	_enhance_button.disabled = true
	bulk_button.disabled = true
	_enhance_button.text = tr("GARAGE_ENHANCING")


func end_suspense() -> void:
	_busy = false
	_enhance_button.text = tr("GARAGE_ENHANCE")


## 성공: 제목 "+N" 커졌다 돌아옴
func pop_title() -> void:
	Town.pop(_title, Feel.POP_PIVOT_LEFT)


## 상점에서 스페어를 산 결과 한 줄
func show_spare_bought(text: String) -> void:
	_car_result.text = text
	_car_result.visible = true


## 상태에 맞게 글자와 버튼을 고친다 (보이는 동안 매 프레임). truck = 가게 트럭 고르기에서 고른 트럭, locked = 세팅 돌리기 뜸 중
func refresh(b: Balance, s: GameState, truck: int, locked: bool) -> void:
	var t := s.truck(truck)
	var at_max := t.star >= b.max_star
	danger = false
	_title.text = tr("GARAGE_TITLE_MAX" if at_max else "GARAGE_TITLE") % t.star
	_title_next.text = tr("GARAGE_TITLE_TO") % (t.star + 1)   # v11 U82 지금 단계 → 다음 단계
	_title_next.visible = not at_max
	var master := Visitor.master_bonuses_on(s, b)   # 방문 중에만 셋 다 (v11 C32)
	_master_line.visible = not master.is_empty()
	if _master_line.visible:
		_master_line.text = tr("GARAGE_MASTER_VISIT") + " " + Fmt.master_lines(b.master_bonuses, master, true)
	_show_spares(b, s, truck, at_max)
	_money.text = Fmt.money(s.money)   # v11 U111 그림 판이면 정보판에 (가게 머리 줄은 숨김)
	_money.visible = region != ""
	var pv := Enhance.preview(s, b, truck)   # U12: 배수·수익은 계산 쪽 값 그대로
	_speed.text = tr("GARAGE_SPEED" if at_max else "GARAGE_SPEED_FROM") % Road.mult_text(pv["mult_now"])   # 운전 화면 배수 글자와 같은 숫자
	_speed_next.text = tr("DRIVE_SPEED") % Road.mult_text(pv["mult_next"])
	_speed_next.visible = not at_max
	_bar.star = t.star
	_bar.cells = b.max_star
	_bar.ticks.clear()
	for k in range(1, b.power_gain.size()):
		if b.power_gain[k] != b.power_gain[k - 1]:
			_bar.ticks.append(k)
	_bar.queue_redraw()   # 다음 칸 깜빡임 (보이는 동안 매 프레임)
	var now := Power.of(b, s, truck)   # v11 U45 시간당 내 돈 = Trip.hourly_net 반올림
	var mine := Company.hourly_net(b, s)   # "약 N분 뒤": 모든 트럭 시간당 내 돈 (직원 몫·세금 뗀 뒤)
	premium_button.set_pressed_no_signal(s.use_premium)
	premium_button.disabled = _busy or locked
	var insurer := Visitor.today(s) == "insurer"   # v11 U97 보험사가 온 날만 수리 스위치
	repair_button.set_pressed_no_signal(Enhance.repair_on(s))
	repair_button.disabled = _busy or locked
	_tier_line(b, t)   # v11 U67
	if at_max:
		_income.text = tr("GARAGE_HOURLY") % Fmt.money(now)
		_set_visible([_income], [_chances, _danger, _danger_note, _cost_row, _wait, _enhance_row, _enhance_button, bulk_button, to_car_button, repair_button, _repair_note,
				_probs, gain_label])
	else:
		var c := Enhance.chances_for(b, s, truck)
		var cost := Economy.enhance_cost(b, t.star, s)
		var block := Enhance.block_reason(s, b, truck)
		var nxt := roundi(Trip.hourly_net_at(b, s, truck, t.star + 1))
		_income.text = tr("GARAGE_HOURLY_NEXT") % [Fmt.money(now), Fmt.money(nxt)]   # v11 U49 예전 글로 (값은 U45 그대로)
		_chances.text = tr("GARAGE_SUCCESS") % Fmt.percent(c["success"])   # v11 U82 (U111 판에선 숨김: 3칸이 대신)
		for k in CELL_KEYS.size():   # v11 U111 성공·유지·퍼짐 (Enhance.chances_for 그대로)
			cell_pcts[k].text = Fmt.percent(c[["success", "fail", "destroy"][k]])
		gain_label.text = tr("GARAGE_GAIN") % Fmt.money(maxi(0, nxt - now))   # U111 성공하면 늘어나는 시간당 (위 _income 두 값의 차)
		_chances_all.text = tr("GARAGE_CHANCES") % [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])]
		danger = c["destroy"] > 0.0
		_danger.text = tr("GARAGE_DANGER") % Fmt.percent(c["destroy"])
		var drop := Enhance.drop_to(s, b, truck)   # 지금 퍼지면 내려갈 단계 (고급 스페어 규칙은 계산 쪽)
		_danger_note.text = tr("GARAGE_DANGER_NOTE_PREMIUM") % [s.premium_spares, drop] if s.use_premium and s.premium_spares > 0 \
				else tr("GARAGE_DANGER_NOTE") % drop   # 글만 [고급 스페어 쓰기] 켬 + 남음으로 고름
		_cost.text = tr("GARAGE_COST") % Fmt.money(cost)
		cost_in.text = Fmt.money(cost)   # U111 [강화] 버튼 안
		match block:
			Enhance.Block.NO_SPARE:
				_wait.text = tr("GARAGE_NEED_SPARE")
			Enhance.Block.NO_MONEY:
				_wait.text = tr("GARAGE_SHORT_WAIT") % Fmt.wait_text(Economy.seconds_to_afford(cost, s.money, mine))
		_enhance_button.disabled = block != Enhance.Block.NONE or _busy or locked
		bulk_button.text = tr("GARAGE_BULK") % (Enhance.first_risky_star(b) - 1)   # v11 U107 ⑤
		bulk_button.disabled = _enhance_button.disabled
		_cost_was.visible = master.has("cost_cut")   # U54·U56 명장 날: 옆에 작게 원래 값
		if _cost_was.visible:
			_cost_was.text = tr("GARAGE_COST_WAS") % [Fmt.money(Economy.base_enhance_cost(b, t.star)), Fmt.percent(b.master_bonuses.get("cost_cut", 0.0))]
		_set_visible([_income, _probs, gain_label, _enhance_row, _enhance_button], [_chances, _danger, _cost_row])   # U111 확률 줄·퍼짐 줄·비용 줄은 3칸·버튼으로
		_danger_note.visible = danger
		_wait.visible = block != Enhance.Block.NONE
		to_car_button.visible = block == Enhance.Block.NO_SPARE
		bulk_button.visible = not Enhance.needs_spare(b, t.star)   # U107 퍼질 수 있는 단계에서는 안 보임
		repair_button.visible = insurer
		_repair_note.visible = insurer
		if insurer:
			_repair_line(b, s, truck)
	_chances_all.visible = not at_max   # v11 U82 나머지 숫자는 _more → [?] 창. U111 못 누르는 이유 줄은 늘 (퍼짐 줄이 3칸으로 옮겨 감)
	premium_button.visible = s.premium_spares > 0   # 부품상 선물을 받은 뒤에만
	_enhance_row.visible = _enhance_row.visible and (bulk_button.visible or premium_button.visible or to_car_button.visible)   # U111 빈 줄도 줄 틈을 먹음

	# [상점]: 스페어 엔진
	var price := Economy.spare_price(b)
	_car_spares.text = tr("GARAGE_SPARES") % s.spares
	_car_note.text = tr("CAR_NOTE") % first_spare_star(b)
	_spare_button.text = tr("GARAGE_BUY_SPARE") % Fmt.money(price)
	_spare_button.disabled = not s.can_buy_spare(b)
	_car_wait.visible = _spare_button.disabled
	if _car_wait.visible:
		_car_wait.text = tr("CAR_SHORT") % [Fmt.money(price - s.money), Fmt.wait_text(Economy.seconds_to_afford(price, s.money, mine))]
	for box: PanelContainer in _skins:   # v11 U111 줄 하나를 감싼 조각 판은 그 줄이 숨으면 같이 숨음
		var inner: Control = box.get_child(0).get_child(0)
		if not inner is Container:
			box.visible = inner.visible
	_fit_rows()


## v11 U82 [?] 창 줄들 = 숨긴 칸(_more)에서 지금 뜻이 있는 줄 (지난 refresh 값, 계산은 refresh가 계산 함수로)
func detail_lines() -> PackedStringArray:
	var out := PackedStringArray()
	for c: Node in _more.get_children():
		if c is Label and c.visible and c.text != "":
			out.append(c.text)
		elif c is Container and c.visible:   # 속도 줄 "속도 ×1.90 → ×2.00"
			out.append(" ".join(c.get_children().filter(func(l): return l is Label and l.visible).map(func(l): return l.text)))
	return out


## U33 위 줄 스페어 "필요/가진 수". 가진 수 = 쓸 수 있는 스페어 (보통 + 켜 둔 고급, Enhance.block_reason과 같음).
##   필요 = 퍼질 수 있는 단계면 1, 단 보험사 수리 준비됨 (Enhance.repair_ready: 스위치 켬 + 돈)이면 0 (v11 C56: 퍼지면 늘 수리라 스페어 없이 누름). 최고 단계는 개수만
func _show_spares(b: Balance, s: GameState, truck: int, at_max: bool) -> void:
	var star := s.truck(truck).star
	var have := s.usable_spares()
	var need := 1 if not at_max and Enhance.needs_spare(b, star) and not Enhance.repair_ready(s, b, truck) else 0
	if at_max:
		_spares.text = tr("GARAGE_SPARES") % s.spares if s.premium_spares == 0 else tr("GARAGE_SPARES_BOTH") % [s.spares, s.premium_spares]
	elif not Enhance.needs_spare(b, star):
		_spares.text = tr("GARAGE_SPARE_SAFE") % have
	elif s.premium_spares > 0:
		_spares.text = tr("GARAGE_SPARE_NEED_BOTH") % [need, have, s.premium_spares]
	else:
		_spares.text = tr("GARAGE_SPARE_NEED") % [need, have]
	_spares.add_theme_color_override("font_color", Feel.COLOR_DANGER if need > have else Feel.COLOR_TEXT)
	if have < _last_have and not Prefs.get_value("ui/reduce_motion"):   # 퍼져서 1개 씀 → "1/10" → "1/9"가 눈에 띄게
		if blink != null and blink.is_valid():
			blink.kill()
		blink = _spares.create_tween().set_ignore_time_scale(true).set_loops(Feel.SPARE_BLINK_TIMES)
		blink.tween_property(_spares, "modulate:a", 0.2, Feel.SPARE_BLINK_SECONDS)
		blink.tween_property(_spares, "modulate:a", 1.0, Feel.SPARE_BLINK_SECONDS)
	_last_have = have


## v11 U97 스위치 아래 줄: 퍼질 수 있는 단계면 "수리비 $N (다시 올리려면 평균 $M)" (끔 흐림 / 켬 보험 색 / 켰는데 Enhance.repair_ready가 아니면
## 빨강 "돈이 모자라 수리 못 함 · …"), 안 퍼지는 단계면 "이 단계는 안 퍼져요 (수리는 +N부터)". 값은 계산 쪽 Enhance.repair_cost·Economy.climb_back_cost 그대로
func _repair_line(b: Balance, s: GameState, truck: int) -> void:
	var fix := Enhance.repair_cost(s, b, truck)
	if fix <= 0:
		_repair_note.text = tr("GARAGE_REPAIR_SAFE") % first_spare_star(b)
		_repair_note.add_theme_color_override("font_color", Feel.COLOR_DIM)
		return
	var on := Enhance.repair_on(s)
	var short := on and not Enhance.repair_ready(s, b, truck)
	var avg := roundi(Economy.climb_back_cost(b, s.truck(truck).star))
	_repair_note.text = tr("GARAGE_REPAIR_SHORT" if short else "GARAGE_REPAIR_COST") % [Fmt.money(fix), Fmt.money(avg)]
	_repair_note.add_theme_color_override("font_color", Feel.COLOR_DANGER if short else (Feel.COLOR_INSURED if on else Feel.COLOR_DIM))


## v11 U97 스위치 그림 (픽셀): 한 칸씩 깎은 둥근 막대 + 네모 손잡이. 켬 = 손잡이 오른쪽·on_color (기본 보험 색), 끔 = 왼쪽·회색. h = 높이 픽셀 (너비 2h).
## v11 U103 튜닝숍 [자동 돌리기]도 씀
static func switch_icon(on: bool, h: int, on_color := Feel.COLOR_INSURED) -> ImageTexture:
	var w := h * 2
	var u := maxi(1, h / 8)   # 깎는 모서리·손잡이 둘레 한 칸
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var track: Color = on_color if on else Feel.COLOR_SWITCH_OFF
	img.fill_rect(Rect2i(u, 0, w - u * 2, h), track)
	img.fill_rect(Rect2i(0, u, w, h - u * 2), track)
	var k := h - u * 4
	img.fill_rect(Rect2i(w - u * 2 - k if on else u * 2, u * 2, k, k), Feel.COLOR_SWITCH_KNOB)
	return ImageTexture.create_from_image(img)


## 스페어가 있어야 강화할 수 있는 첫 단계 (Enhance.needs_spare를 단계마다 물어봄. 설명 글 "+18부터")
static func first_spare_star(b: Balance) -> int:
	for star in b.max_star:
		if Enhance.needs_spare(b, star):
			return star
	return b.max_star


## v11 U111 조각 판 (PanelContainer, 그림은 _apply_skin이) 안의 칸 (돌려줌). 안 칸에 넣은 것은 칸 가운데 기준으로 넘칠 수 있음 →
## 그림 판이면 줄 높이 = 조각 그림 높이 (A18c 배치 그대로. 글 줄 높이가 그림 칸보다 조금 커도 판이 안 늘어남, _fit_rows)
func _skin_box(parent: Node, piece: String) -> Control:
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_theme_stylebox_override("panel", _empty)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.child_entered_tree.connect(func(c: Node) -> void:
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.grow_horizontal = Control.GROW_DIRECTION_BOTH
		c.grow_vertical = Control.GROW_DIRECTION_BOTH
		if c is BoxContainer:
			c.alignment = BoxContainer.ALIGNMENT_CENTER
		if c is Label:
			c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER)
	box.add_child(holder)
	_skins[box] = piece
	parent.add_child(box)
	return holder


## U111 안 칸 높이: 그림 판 = 조각 높이 − 글 여백 (글이 두 줄로 접히면 그만큼 늘림), 평평한 판 = 안에 든 것 높이
func _fit_rows() -> void:
	for box: PanelContainer in _skins:
		var holder: Control = box.get_child(0)
		var inner: Control = holder.get_child(0)
		var sb := box.get_theme_stylebox("panel") as StyleBoxTexture
		var need := inner.get_combined_minimum_size().y
		if sb != null and not (inner is Label and inner.get_line_count() > 1):
			need = sb.texture.get_height() - sb.expand_margin_top - sb.expand_margin_bottom - sb.content_margin_top - sb.content_margin_bottom
		holder.custom_minimum_size.y = need


func _set_visible(shown: Array, hidden: Array) -> void:
	for c in shown:
		c.visible = true
	for c in hidden:
		c.visible = false


func _px(base: float) -> int:
	return maxi(1, int(roundf(base * _scale)))


## v11 U67 다음 구간 줄: 다음 구간까지 남은 단계·그 구간 덤. 한 단계 남으면 미리 보기 (금색), 다 닿았으면 받은 덤 합, 구간이 없으면 숨김
func _tier_line(b: Balance, t) -> void:
	var tiers := Tier.list(b)
	tier_label.visible = not tiers.is_empty()
	if tiers.is_empty():
		return
	var nx := Tier.next_star(b, t)
	if nx < 0:
		tier_label.text = tr("GARAGE_TIER_ALL") % Fmt.tier_perks(_tier_sum(b, t))
		tier_label.add_theme_color_override("font_color", Feel.COLOR_DIM)
		return
	var k := tiers.map(func(x): return int(x["star"])).find(nx)
	var left := Tier.steps_left(b, t)
	var perks := Fmt.tier_perks(Tier.perks(b, k))
	tier_label.text = tr("GARAGE_TIER_PREVIEW") % [nx, perks] if left == 1 else tr("GARAGE_TIER_NEXT") % [nx, left, perks]
	tier_label.add_theme_color_override("font_color", Feel.COLOR_STAR if left == 1 else Feel.COLOR_DIM)


## 트럭 t가 받은 구간 덤 합 { 칸: 값 }
static func _tier_sum(b: Balance, t) -> Dictionary:
	var out := {}
	for key: String in ["cargo", "income", "enhance_cut", "overboost", "long_job"]:
		out[key] = Tier.value(b, t, key)
	return out


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	_font_sizes[l] = font_size
	l.add_theme_font_size_override("font_size", _px(font_size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 긴 줄(영어 등)은 판 폭 안에서 줄바꿈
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
