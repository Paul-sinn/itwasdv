## 차고 [세팅] 칸: 부품(적재함·ECU·타이어·휠)을 골라 세팅 돌리기 (v7a: 튜닝숍 트럭 탭에서 고른 트럭 = truck).
## v10c: 튜닝숍 가게 안. 부품 버튼(part_buttons)은 가게 탭 줄에 있음 (shop.gd가 만들어 넣음. 잠김·눌림은 여기 refresh가 정함),
##       돌린 결과 한마디는 가게 대화창으로 (result_shown)
##   위: 부품 버튼 (잠긴 부품은 꺼진 버튼에 이름만) + 그 아래 작은 잠김 줄 "타이어·휠 · 대리점을 차리면 열려요" / "ECU · 엔진 +5에 열려요"
##       (버튼 안에 긴 글을 넣으면 부품 버튼이 두 줄이 돼 1280x720에서 차고가 창 밖·[설정]과 겹쳐서. v9 U5: ECU도 줄로)
##   가운데: 고른 부품의 지금 상태 (등급 이름 + 줄들), 옵션 효과 (v6-bal: 적재함 → 한 바퀴 적재량 "21.6건",
##           ECU → 오버부스트 설명), 등급업 확률 · 천장 n/N, 한 줄에 나올 확률, 비용 + [돌리기] 한 줄, 못 돌리는 이유
##   고르는 중(pending)이면: 박스 두 개 나란히 (왼쪽 = 지금 쓰는 것, 오른쪽 = 새로 나온 것. 박스를 누르면 그 쪽으로) (v9 U3: 잠김 줄·위의 지금 줄은 숨김)
##   U9: [돌리기]는 고르는 중에도 눌림 = 예전 것 고르고 돌리기 (왼쪽 그대로, 오른쪽만 새 결과. Setting.reroll_block → main이 Setting.try_reroll)
## 확률·비용은 scripts/core/setting.gd 값을 그대로 보여 준다. 버튼은 신호만 → main.gd → Setting.try_roll / choose
## 부품·옵션·등급 이름은 번역 파일 키 SETTING_PART_<ID>, SETTING_OPT_<ID>, SETTING_GRADE_<등급> (id는 balance.json)
## v7b: 네 번째 부품 터보. 대리점 + 엔진 단계 둘 다 걸린 부품은 잠긴 동안(창업 전·창업 뒤 +10 전 모두) 버튼은 이름만 + 아래 줄 "터보 · 대리점 + 엔진 +10에 열려요",
##      장거리 속도 옵션이 나오는 부품이면 "장거리 노선에서만" 설명. 부품 버튼은 넘치면 다음 줄로 (HFlowContainer: 잠긴 버튼 글이 길어도 차고 폭 안)
## v9: 다섯 번째 부품 사이드 스텝 (대리점 때 열림, 타이어와 같은 잠김 줄). 상하차 속도 옵션이 나오면 "지금 싣기·정차 −N% (능력치와 곱해짐)"
## v9c: 노선 옵션 4개(장거리·주택가 운임, 연속 배송, 휴게소 패스). 줄 앞 꼬리표 [장거리] / [주택가] (Setting.option_route) + 그 노선 색,
##      확률 목록은 Setting.option_chances(…, s) (창업 전엔 운임 두 개가 안 뜸). 설명 줄은 연속 배송·휴게소 패스만
##      (운임은 "[장거리] 장거리 운임 +4%"로 뜻이 보이고, 줄을 더하면 사이드 스텝 칸이 3배 큰 화면에서 [설정]과 겹쳐서)
## v11 U22: 옵션 줄마다·부품 제목·고르는 박스 제목 왼쪽에 등급 아이콘 (등급 색 네모 + D·C·B·A·S, Feel.SETTING_GRADE_LETTERS). 아이콘은 그 글자 안 왼쪽에 붙임
##      (글자 왼쪽 여백 = 아이콘 폭, 글자 text는 그대로). 줄 등급 = Setting.line_grade (C11: 줄 = { option, grade }). [돌리기] 옆 [?] → odds_pressed → main.gd 확률 창
## v11 U23: 돌린 직후 새 박스 줄 하나씩 (reveal_lines, main이 부름. 특수 줄이면 main이 번쩍), 줄 색 금색(부품 등급) / 회색(아래), 잡옵·특수는 이름만,
##      줄 옆 실제 수익 "(수익 +8.3%)" (Setting.line_income, 0이면 안 붙임), 졸업한 부품 탭 버튼 금 테두리 (Setting.graduated), 졸업 축하 한마디 (show_graduation).
##      장거리 옵션(장거리 운임·휴게소 패스·장거리 속도) 글은 지움, 도시 운임 꼬리표 [도시]
## v11 U24: 사이드 스텝(상하차 속도 옵션이 나오는 부품)이면 효과 줄 아래 상하차 줄임 합계 줄 + 막대 (unload_bar.gd, Trip.unload_cut·unload_zero),
##      처음 열면 한 번 안내 한마디 (settings.cfg [first_run]). 옵션 줄은 한 줄에 (길면 글자를 줄임: _fit_line)
## v11 U114 맨 위 "부품 등급" 칸 (합성, Gear. 옵션 등급 = 돌리기와 따로 가는 등급이라 테두리 칸으로 나누고 이름을 붙임. 회사 전체라 고른 트럭과 상관없음):
##      1줄 [부품 아이콘 (테두리 = 부품 등급 색)] "부품 등급 스포츠 · 기본 적재량 +2" [찾는 중]/[찾기] (이 부품이 떨어지는 몫을 크게, Gear.set_wanted)
##      2줄 부품함 "스트리트 2/3 · 스포츠 1/3" (가진 등급만) [합성] (이 부품에 3개 모인 가장 낮은 등급)
##      3줄 [모두 합성] (어느 부품이든) · [자동 합성] 스위치 (기본 꺼짐). 버튼은 신호만 → main.gd → Gear.fuse / fuse_all / set_auto / set_wanted
##      합성 알림 fused → show_fused: 세 개가 가운데로 모여 번쩍 → 한 개 (움직임 줄이기면 없음) + 가게 대화창 "레이싱 적재함! 기본 적재량 +2 → +4 · 시간당 +$N".
##      그 아래 옵션 칸 머리 "옵션 등급 (돌리기)". 고르는 중 (박스 두 개) 이면 부품 등급 칸은 숨김 (자리)
extends VBoxContainer

const Box = preload("res://scripts/core/box.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Economy = preload("res://scripts/core/economy.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Town = preload("res://scripts/ui/town.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const UnloadBar = preload("res://scripts/ui/unload_bar.gd")
const EngineTab = preload("res://scripts/ui/engine_tab.gd")
const Gear = preload("res://scripts/core/gear.gd")
const PartIcon = preload("res://scripts/ui/part_icon.gd")
const SideView = preload("res://scripts/ui/side_view.gd")
## U114 깡스탯 칸 → [이름 번역 키, 값 글 모양 (비율은 × 100)]
const GEAR_STAT_TEXT := { "cargo": ["GEAR_STAT_CARGO", "+%s"], "fare": ["GEAR_STAT_FARE", "+%s%%"], "fuel": ["GEAR_STAT_FUEL", "-%s%%"],
		"drive": ["GEAR_STAT_DRIVE", "-%s%%"], "tip": ["GEAR_STAT_TIP", "+%s%%"] }

## 노선 꼬리표 (Setting.option_route → 번역 키)
const ROUTE_TAGS := { "city": "SETTING_TAG_CITY", "downtown": "SETTING_TAG_DOWNTOWN" }   ## U23 장거리 운임 삭제, 도시 운임 새로
const GUIDE_SECTION := "first_run"               ## U24 처음 안내를 봤는지 (main.gd·shop.gd와 같은 묶음)
const UNLOAD_GUIDE_KEY := "unload_guide_seen"

signal roll_pressed(part: String)
signal choose_pressed(part: String, take_new: bool)
signal result_shown(text: String, color: Color)   ## 결과 한마디 → 가게 대화창 ("" = 지움)
signal odds_pressed(part: String)   ## U22 [?] → 확률 창
signal auto_toggled(on: bool)       ## v11 U103 [자동 돌리기] 스위치 (main이 돌리고 멈춤)
signal fuse_pressed(part: String, grade: int)   ## v11 U114 [합성] (재료 등급)
signal fuse_all_pressed                        ## U114 [모두 합성]
signal gear_auto_toggled(on: bool)             ## U114 [자동 합성]
signal wanted_pressed(part: String)            ## U114 [찾기]

var truck := 0   ## 고른 트럭 번호 (shop.gd 트럭 고르기가 넣음. 0 = 내 트럭)

var selected := ""          ## 고른 부품 id (처음 refresh 때 첫 부품)
var part_buttons := {}      ## 부품 id → Button (가게 탭 줄. shop.gd가 넣음)
var roll_button: Button
var odds_button: Button     ## U22 [돌리기] 옆 [?]
var auto_button: CheckButton   ## v11 U103 [돌리기] 줄 아래 [자동 돌리기] 스위치 (켜면 main이 돌리다 멈추면 끔). 도는 동안 "자동 돌리기 · N번"
var auto_count := -1        ## U103 이번 자동으로 돌린 수 (main이 넣음. −1 = 안 도는 중)
var sparkles_shown := 0     ## U22 반짝임을 띄운 수 (확인용)
var icons := {}             ## U22 글자 → 그 안 왼쪽 등급 아이콘 (Label: 등급 색 바탕 + D~S). 안 보이면 등급 없음 ("줄 없음")
var old_box: PanelContainer ## 고르는 화면 왼쪽 박스 (지금 쓰는 것). 누르면 예전 것으로
var new_box: PanelContainer ## 오른쪽 박스 (새로 나온 것). 누르면 새 것으로

var _lock_note: Label       ## 판 맨 아래 "타이어·휠 · 대리점을 차리면 열려요" (잠긴 부품이 있을 때만, 고르는 동안은 숨김)
var _grade: Label           ## "적재함 · 스트리트" (등급 색)
var _lines: VBoxContainer   ## 지금 쓰는 줄
var _effect: Label          ## 이 부품에서 나오는 옵션의 효과: "한 바퀴 적재량 21.6건" / 오버부스트 설명 (고르는 중엔 숨김)
var unload: UnloadBar       ## U24 상하차 줄임 합계 줄 + 막대 (사이드 스텝, 고르는 중엔 숨김)
var _unload_guided := false ## U24 이번 실행에서 처음 안내를 따져 봤나 (매 프레임 설정 파일을 안 읽게)
var _up: Label              ## v11 U82 천장 막대 옆 작은 "3/20" (최고 등급이면 "최고 등급"). 등급업 확률은 [?] 창에만 (전엔 "등급업 확률 8% · 천장 3/20")
var _ceil_row: HBoxContainer   ## U82 [천장] [막대] [3/20]
var _ceil_name: Label
var ceil_bar: ProgressBar      ## U82 천장 카운터 ÷ 천장 (확인)
var _ceil_fill: StyleBoxFlat
var _chances: Label         ## "한 줄에 나올 확률: …"
var _cost: Label
var _roll_row: HBoxContainer   ## 비용 + [돌리기]
var _wait: Label            ## 못 돌리는 이유 (돈 모자람 / 고르는 중)
var _choose: HBoxContainer  ## 고르는 화면 (두 칸)
var _old_title: Label       ## "지금 쓰는 것"
var _old_grade: Label
var _old_lines: VBoxContainer
var _new_title: Label
var _new_grade: Label
var _new_lines: VBoxContainer
var _gain: Label            ## v11 U9 지금 줄 아래 "시간당 수익 +N.N%" (고르는 중이 아닐 때. 값은 Setting.income_gain["now"])
var _old_gain: Label        ## 고르는 화면 왼쪽 박스 아래 (now)
var _new_gain: Label        ## 오른쪽 박스 아래 (new). 더 높은 쪽 = COLOR_SETTING_GAIN_BETTER, 같으면 둘 다 보통 색
var _result := ""          ## 결과 한마디 (가게 대화창에 뜬 글)
var _busy := false          ## 돌리기 뜸 중
var _reveal := -1           ## U23 새 박스에 보이는 줄 수 (돌린 직후 0부터 하나씩. −1 = 다 보임)
var _reveal_key := []       ## 공개 중인 [트럭, 부품] (공개 중에 다른 부품을 골라도 그 부품 박스는 그대로)
var _skip := false          ## v11 U68 공개 건너뛰기 (공개 중 클릭·[돌리기]) → 남은 줄 바로
var _gradeup := false       ## v11 U68 등급업 큰 연출 중 (건너뛸 수 없음)
var _grade_hold := -1       ## U68 등급업 터지기 전까지 새 박스에 보일 등급 (−1 = 새 등급 그대로)
var _leaks := {}            ## U68 빛이 새는 줄 Label → 등급 색
var _flips: Array = []      ## U68 뒤집히는 중인 Tween
var _fx := {}               ## U68 위 층 연출 { "kind": "burst"/"cut", "t0": ms, "color": Color, "secs": 초 }
var _fx_layer: Control      ## U68 탭 위에 그리는 층 (터짐·트럭 끼우기 컷)
var _ceil_heat := 0.0       ## U68 천장 달아오름 0~1 (0 = 아님)
var flips_shown: Array = [] ## 확인: 이번 공개 줄마다 [i, 빛 샘, 뒤집기 시작 ms]
var gradeups_shown: Array = []   ## 확인: 등급업 연출 [전, 후, 천장, 시작 ms, 터짐 ms, 컷 ms, 끝 ms]
var skips := 0              ## 확인: 건너뛴 수
var revealed: Array[int] = []   ## 확인용: 줄이 나온 진짜 시각 (ms, 줄 순서)
var grad_frames := {}       ## U23 부품 탭 버튼 → 졸업 금 테두리 Panel (보이면 졸업)
var proto_frames := {}      ## U37 부품 탭 버튼 → 프로토타입 테두리 (보이면 프로토타입 등급)
var _s: GameState           ## U23 줄 옆 실제 수익(line_income)용 (refresh가 넣음)
var _choose_locked := false ## 뜸·강화 중엔 박스를 눌러도 아무 일 없음
var gear_panel: PanelContainer   ## v11 U114 부품 등급 칸 (테두리)
var gear_icon: PartIcon          ## U114 부품 아이콘
var gear_title: Label            ## U114 "부품 등급 스포츠 · 기본 적재량 +2"
var gear_bag: Label              ## U114 "스트리트 2/3 · 스포츠 1/3"
var wanted_button: Button        ## U114 [찾는 중] (눌린 모양, 이 부품) / [찾기]
var fuse_button: Button          ## U114 [합성]
var fuse_all_button: Button      ## U114 [모두 합성]
var gear_auto_button: CheckButton   ## U114 [자동 합성]
var option_caption: Label        ## U114 "옵션 등급 (돌리기)"
var fuse_grade := -1             ## U114 [합성]이 합칠 재료 등급 (−1 = 없음)
var fuses_shown: Array = []      ## U114 확인: show_fused [부품, 나온 등급, 글, 연출 시작 ms (−1 = 없음)]
var _fuse_fx := {}               ## U114 합성 연출 { "t0": ms, "part", "grade" } (빈 것 = 아님)
var _gear_fx: Control            ## U114 연출 층 (판 위)
var _scale := 1.0
var _font_sizes := {}       ## 글자 → 배수 곱하기 전 크기


func _ready() -> void:
	_fx_layer = Control.new()   # v11 U68 터짐·컷 (탭 배치와 상관없이 위에)
	_fx_layer.top_level = true
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.visible = false
	_fx_layer.draw.connect(_draw_fx)
	add_child.call_deferred(_fx_layer)
	_build_gear()   # v11 U114
	var grade_row := HBoxContainer.new()   # U114: "옵션 등급 (돌리기)" 머리는 등급 이름 줄 오른쪽 끝 (줄을 아껴 960×540에서도 [돌리기]가 판 안에)
	add_child(grade_row)
	_grade = _label(grade_row, Feel.PANEL_TITLE_SIZE, Feel.COLOR_TEXT)
	_grade.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # 글자 폭만큼만 (커질 때 기준점이 글자에 맞게)
	_grade.autowrap_mode = TextServer.AUTOWRAP_OFF   # 글자 폭만큼이라 줄바꿈하면 한 글자씩 꺾임
	_add_icon(_grade)
	option_caption = _label(grade_row, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	option_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	option_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lines = _box(self)
	_gain = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	_effect = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	unload = UnloadBar.new()
	add_child(unload)
	_ceil_row = HBoxContainer.new()   # v11 U82 천장 = 막대 + 옆에 작은 숫자
	add_child(_ceil_row)
	_ceil_name = _label(_ceil_row, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	ceil_bar = ProgressBar.new()
	ceil_bar.show_percentage = false
	ceil_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ceil_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ceil_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ceil_bg := StyleBoxFlat.new()
	ceil_bg.bg_color = Feel.COLOR_UNLOAD_BAR_BG
	_ceil_fill = StyleBoxFlat.new()
	ceil_bar.add_theme_stylebox_override("background", ceil_bg)
	ceil_bar.add_theme_stylebox_override("fill", _ceil_fill)
	_ceil_row.add_child(ceil_bar)
	_up = _label(_ceil_row, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	for l: Label in [_ceil_name, _up]:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	# 비용과 [돌리기]는 한 줄 (v9c: 사이드 스텝 확률 목록이 11개로 길어져 줄 하나를 아낌)
	_roll_row = HBoxContainer.new()
	add_child(_roll_row)
	_cost = _label(_roll_row, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_cost.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll_button = _button(_roll_row, "")
	roll_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll_button.pressed.connect(func(): roll_pressed.emit(selected))
	odds_button = _button(_roll_row, "?")
	odds_button.pressed.connect(func(): odds_pressed.emit(selected))
	auto_button = CheckButton.new()   # v11 U103 (스위치 그림은 set_ui_scale이 판 배수로)
	_font_sizes[auto_button] = Feel.PANEL_TEXT_SIZE
	auto_button.focus_mode = Control.FOCUS_NONE
	auto_button.add_theme_color_override("font_pressed_color", Feel.COLOR_SETTING_AUTO)
	auto_button.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_SETTING_AUTO)
	auto_button.toggled.connect(func(on: bool): auto_toggled.emit(on))
	add_child(auto_button)
	_wait = _label(self, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)

	# 고르는 화면: 왼쪽 박스 = 지금 쓰는 것, 오른쪽 박스 = 새로 나온 것
	_choose = HBoxContainer.new()
	add_child(_choose)
	old_box = _choice_box(false)
	new_box = _choice_box(true)
	var old_col: VBoxContainer = old_box.get_child(0)
	var new_col: VBoxContainer = new_box.get_child(0)
	_old_title = _label(old_col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	_new_title = _label(new_col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_SETTING_NEW)
	_old_grade = _label(old_col, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_new_grade = _label(new_col, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_new_grade.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # 등급업 때 커졌다 돌아올 기준점
	_new_grade.autowrap_mode = TextServer.AUTOWRAP_OFF
	_add_icon(_old_grade)
	_add_icon(_new_grade)
	_old_lines = _box(old_col)
	_new_lines = _box(new_col)
	_old_gain = _label(old_col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	_new_gain = _label(new_col, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	_choose.visible = false
	_chances = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)     # U114 뒤: 확률 목록·잠긴 부품 안내는 [돌리기] 아래 (위에 두면 960×540에서 [돌리기]가 판 밖으로 밀림)
	_lock_note = _label(self, Feel.PANEL_SMALL_SIZE, Feel.COLOR_DIM)
	move_child(_ceil_row, auto_button.get_index())   # 천장 막대는 [돌리기]·[자동 돌리기] 바로 아래 (같은 까닭. 앞에 있던 자리가 빠져 이 번호 = 스위치 뒤)

	retranslate()
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름). 부품 버튼·줄·확률은 refresh가 매 프레임
func retranslate() -> void:
	roll_button.text = tr("SETTING_ROLLING" if _busy else "SETTING_ROLL")
	_old_title.text = tr("SETTING_OLD")


## 크기 배수 (1 = v0 패널). shop.gd가 같이 부른다
func set_ui_scale(s: float) -> void:
	_scale = s
	if _choose == null:
		return
	add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	_choose.add_theme_constant_override("separation", int(roundf(Feel.SETTING_COLUMN_GAP * s)))
	_roll_row.add_theme_constant_override("separation", int(roundf(Feel.SETTING_COLUMN_GAP * s)))
	var gst: StyleBoxFlat = gear_panel.get_theme_stylebox("panel")   # v11 U114
	gst.set_content_margin_all(Feel.GEAR_PANEL_PAD * s)
	gst.set_border_width_all(_px(Feel.PANEL_BORDER))
	gst.set_corner_radius_all(_px(Feel.PANEL_RADIUS))
	gear_icon.custom_minimum_size = Vector2.ONE * roundf(Feel.PANEL_TEXT_SIZE * s)   # 글자 높이만큼
	for box: PanelContainer in [old_box, new_box]:
		var st: StyleBoxFlat = box.get_theme_stylebox("panel")
		st.set_content_margin_all(Feel.SETTING_BOX_PAD * s)
		st.set_border_width_all(_px(Feel.PANEL_BORDER))
		st.set_corner_radius_all(_px(Feel.PANEL_RADIUS))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", _px(_font_sizes[c]))
	for l: Label in icons:
		_fit_icon(l)
	unload.set_ui_scale(s)
	var h := maxi(Feel.REPAIR_SWITCH_HEIGHT, roundi(Feel.REPAIR_SWITCH_HEIGHT * s))   # v11 U103 정비소 수리 스위치와 같은 그림·크기
	for on: bool in [true, false]:
		var tex := EngineTab.switch_icon(on, h, Feel.COLOR_SETTING_AUTO)
		var key := "checked" if on else "unchecked"
		auto_button.add_theme_icon_override(key, tex)
		auto_button.add_theme_icon_override(key + "_disabled", tex)
		gear_auto_button.add_theme_icon_override(key, tex)   # U114 같은 스위치 그림
		gear_auto_button.add_theme_icon_override(key + "_disabled", tex)


func is_busy() -> bool:
	return _busy


## 부품 고르기 (버튼 클릭 또는 main.gd가 고르다 만 부품을 열 때)
func select(part: String) -> void:
	selected = part
	clear_result()


# ---------------- 이름 (번역 파일) ----------------

func part_name(part: String) -> String:
	return tr("SETTING_PART_" + part.to_upper())


func grade_name(grade: int) -> String:
	return tr("SETTING_GRADE_%d" % grade)


func option_name(option: String) -> String:
	return tr("SETTING_OPT_" + option.to_upper())


## 옵션 한 줄: "이동 속도 +8%". 특수(U23)는 이름만 (특수 값은 켜짐·확률이라 +%가 뜻이 안 맞음). 노선 옵션은 앞에 꼬리표 "[주택가] 주택가 운임 +4%".
## v11 U66 잡옵은 짝 효과 값을 같이 (짧은 짝 이름, 고르는 화면 한 줄에 들게): "실내 방향제 향 개선 (상하차 +3%)" (Setting.option_value = 짝 값 × junk_share)
func line_text(b: Balance, option: String, grade: int) -> String:
	if Setting.option_kind(b, option) == "junk":
		return tr("SETTING_JUNK_LINE") % [option_name(option), tr("SETTING_PAIR_" + Setting.junk_pair(b, option).to_upper()), Fmt.percent(Setting.option_value(b, option, grade))]
	if Setting.option_kind(b, option) == "special":
		return option_name(option)
	var text := "%s +%s" % [option_name(option), Fmt.percent(Setting.option_value(b, option, grade))]
	var route := Setting.option_route(b, option)
	return text if not ROUTE_TAGS.has(route) else "%s %s" % [tr(ROUTE_TAGS[route]), text]


# ---------------- 연출 ----------------

func begin_suspense() -> void:
	_busy = true
	roll_button.disabled = true
	roll_button.text = tr("SETTING_ROLLING")
	clear_result()


func end_suspense() -> void:
	_busy = false
	roll_button.text = tr("SETTING_ROLL")


## U23 돌린 직후 새 박스 줄을 하나씩 (n줄, 셋째 줄 전엔 더 뜸). 움직임 줄이기면 바로 다. on_line(i)는 i번째 줄이 보인 순간 (특수 번쩍 등)
## 공개 중엔 [돌리기]·박스가 안 눌림. k = main.suspense_scale (확인이 빨리 돌림)
## v11 U68 줄마다 SETTING_FLIP_STEP 사이로 위에서부터 뒤집어 깜 (가로 0 → 1). grades[i] ≥ SETTING_LEAK_GRADE 줄은 뒤집히기 직전 등급 색 빛이 먼저 샘.
## 공개 중 아무 데나 누르기·[돌리기] = 건너뛰기 (남은 줄 바로, _input)
func reveal_lines(n: int, k: float, on_line: Callable, grades := []) -> void:
	_reveal_key = [truck, selected]
	_reveal = 0
	_skip = false
	revealed.clear()
	flips_shown.clear()
	var calm: bool = Prefs.get_value("ui/reduce_motion")
	var labels := _new_lines.get_children()
	if not calm:   # main이 방금 refresh로 다 보였으니 이번 프레임부터 숨김 (줄이기면 그대로 다)
		for l: Label in labels:
			l.modulate.a = 0.0
		_new_gain.visible = false
	for i in n:
		var l: Label = labels[i] if i < labels.size() else null
		var g: int = grades[i] if i < grades.size() else 0
		var leak: bool = not calm and not _skip and g >= Feel.SETTING_LEAK_GRADE and l != null
		if not calm:
			await _hold((Feel.SETTING_FLIP_STEP - (Feel.SETTING_LEAK_SECONDS if leak else 0.0)) * k, true)
			if leak and not _skip:
				_leaks[l] = Feel.SETTING_GRADE_COLORS[g]
				await _hold(Feel.SETTING_LEAK_SECONDS * k, true)
			_leaks.erase(l)
		_reveal = i + 1
		revealed.append(Time.get_ticks_msec())
		flips_shown.append([i, leak, Time.get_ticks_msec()])
		if l != null and not calm and not _skip:
			_flip(l, k)
		on_line.call(i)
	_leaks.clear()
	_reveal = -1


## U68 한 줄 뒤집기: 가운데를 축으로 가로 0 → 1 (건너뛰면 바로 1)
func _flip(l: Label, k: float) -> void:
	l.pivot_offset = l.size / 2.0
	l.scale.x = 0.0
	var tw := l.create_tween().set_ignore_time_scale(true)
	tw.tween_property(l, "scale:x", 1.0, maxf(Feel.SETTING_FLIP_SECONDS * k, 0.001)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_flips.append(tw)


## U68 건너뛰기: 공개 중이고 등급업 연출 중이 아니면 남은 줄을 바로 (뒤집는 중인 줄도 끝으로). 여러 번 눌러도 한 번
func skip_reveal() -> void:
	if not is_revealing() or _gradeup or _skip:
		return
	_skip = true
	skips += 1
	for tw: Tween in _flips:
		if tw.is_valid():
			tw.kill()
	_flips.clear()
	for l: Label in _new_lines.get_children():
		l.scale.x = 1.0
	_leaks.clear()


## U68 진짜 초 sec 기다림 (건너뛸 수 있으면 건너뛰는 순간 끝)
func _hold(sec: float, skippable: bool) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < end and not (skippable and _skip):
		await get_tree().process_frame


## v11 U68 등급업 큰 연출 (건너뛸 수 없음): 새 박스 줄을 숨긴 채 잠깐 멈춤 (새 박스 등급 = 전 등급) → on_burst (main: 결과 글·번쩍·소리) + 등급 색 터짐,
## 새 박스 등급 글자·배지가 새 등급으로 튐 → 트럭에 부품이 끼워지는 짧은 컷. 움직임 줄이기면 멈춤·터짐·컷 없이 바로 새 등급
func grade_up_show(before: int, after: int, pity: bool, k: float, on_burst: Callable) -> void:
	_reveal_key = [truck, selected]
	_reveal = 0   # 줄은 숨김 (공개 전), 박스·[돌리기] 잠김
	_gradeup = true
	_grade_hold = before
	for l: Label in _new_lines.get_children():   # main이 방금 refresh로 새 등급·줄을 보였으니 이번 프레임부터 (다음 refresh를 안 기다림)
		l.modulate.a = 0.0
	_new_gain.visible = false
	_new_grade.text = grade_name(before)
	_new_grade.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[before])
	_set_icon(_new_grade, before)
	var row := [before, after, pity, Time.get_ticks_msec(), 0, 0, 0]
	var calm: bool = Prefs.get_value("ui/reduce_motion")
	if not calm:
		await _hold(Feel.SETTING_UP_PAUSE * k, false)
	_grade_hold = -1
	row[4] = Time.get_ticks_msec()
	on_burst.call()
	Town.pop(_new_grade, Feel.POP_PIVOT_LEFT)
	if pity:   # 천장으로 오른 순간 천장 글도 튐
		Town.pop(_up, Feel.POP_PIVOT_LEFT)
	if not calm:
		_fx = { "kind": "burst", "t0": Time.get_ticks_msec(), "color": Feel.SETTING_GRADE_COLORS[after], "secs": Feel.SETTING_UP_BURST * k }
		await _hold(Feel.SETTING_UP_BURST * k, false)
		row[5] = Time.get_ticks_msec()
		_fx = { "kind": "cut", "t0": Time.get_ticks_msec(), "color": Feel.SETTING_GRADE_COLORS[after], "secs": Feel.SETTING_UP_CUT * k }
		await _hold(Feel.SETTING_UP_CUT * k, false)
	_fx = {}
	row[6] = Time.get_ticks_msec()
	gradeups_shown.append(row)
	_gradeup = false
	_reveal = -1


## U68 공개 중 아무 데나 누르기 = 건너뛰기 (누른 것은 여기서 끝: 박스·버튼이 안 눌림). 등급업 연출 중은 그냥 막음
func _input(e: InputEvent) -> void:
	if is_visible_in_tree() and is_revealing() and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		skip_reveal()
		get_viewport().set_input_as_handled()


func _process(_dt: float) -> void:
	if not _fuse_fx.is_empty():   # v11 U114 합성 연출
		_gear_fx.queue_redraw()
		if Time.get_ticks_msec() - int(_fuse_fx["t0"]) > Feel.GEAR_FUSE_MS[2]:
			_fuse_fx = {}
			_gear_fx.visible = false
	var still: bool = Prefs.get_value("ui/reduce_motion")
	_ceil_row.pivot_offset = _ceil_row.size / 2.0   # v11 U82 천장 줄 (막대 + 숫자)이 달아오르면 떨림
	_ceil_row.rotation_degrees = 0.0 if _ceil_heat <= 0.0 or still else sin(Time.get_ticks_msec() / 1000.0 * 40.0) * Feel.SETTING_CEIL_SHAKE * _ceil_heat
	if not _leaks.is_empty() or not _fx.is_empty():
		queue_redraw()
	if _fx_layer != null:
		_fx_layer.visible = not _fx.is_empty()
		if _fx_layer.visible:
			_fx_layer.global_position = global_position
			_fx_layer.size = size
			_fx_layer.queue_redraw()


## U68 빛이 새는 줄: 줄 자리 뒤에 등급 색 빛 (탭이 줄보다 먼저 그려서 글 뒤)
func _draw() -> void:
	for l: Label in _leaks:
		if not is_instance_valid(l) or not l.is_visible_in_tree():
			continue
		var c: Color = _leaks[l]
		c.a = Feel.SETTING_LEAK_ALPHA * (0.6 + 0.4 * sin(Time.get_ticks_msec() / 1000.0 * 30.0))
		draw_rect(Rect2(l.global_position - global_position, l.size).grow(_scale * 2.0), c)


## U68 위 층: 터짐 = 새 박스 등급 글자에서 등급 색 고리 + 불티, 컷 = 트럭 옆모습에 등급 색 부품 조각이 날아와 끼워지며 번쩍
func _draw_fx() -> void:
	if _fx.is_empty():
		return
	var q := clampf((Time.get_ticks_msec() - int(_fx["t0"])) / 1000.0 / maxf(float(_fx["secs"]), 0.001), 0.0, 1.0)
	var c: Color = _fx["color"]
	var box := Rect2(_new_box_rect().position - global_position, _new_box_rect().size)
	if _fx["kind"] == "burst":
		var at := _new_grade.global_position - global_position + _new_grade.size / 2.0
		var r := box.size.x * 0.5 * ease(q, 0.4)
		var ring := c
		ring.a = 1.0 - q
		_fx_layer.draw_arc(at, r, 0.0, TAU, 48, ring, maxf(2.0, _scale * 3.0))
		for k in Feel.SETTING_UP_SPARKS:
			var d := Vector2.from_angle(TAU * k / Feel.SETTING_UP_SPARKS + sin(k * 1.7) * 0.3)
			var p := at + d * r * (0.6 + 0.4 * float(k % 3) / 2.0)
			var sc: Color = [c, Color.WHITE, Feel.COLOR_STAR][k % 3]
			sc.a = 1.0 - q * q
			var sz := _scale * 3.0 * (1.0 - 0.5 * q)
			_fx_layer.draw_rect(Rect2(p - Vector2.ONE * sz / 2.0, Vector2.ONE * sz), sc)
		return
	# 컷: 새 박스 가운데에 트럭 (정수배), 오른쪽에서 부품 조각이 날아와 짐칸 옆에 끼워짐 → 번쩍 → 흐려짐
	var shade := Color(0, 0, 0, 0.55 * (1.0 - maxf(0.0, q - 0.8) / 0.2))
	_fx_layer.draw_rect(box, shade)
	var body: Texture2D = _truck_art()
	var k2 := maxi(1, floori(minf(box.size.x * 0.7 / 73.0, box.size.y * 0.7 / 43.0)))
	var tsize := Vector2(73, 43) * k2 if body == null else Vector2(body.get_size()) * k2
	var tpos := (box.get_center() - tsize / 2.0).round()
	var fade := 1.0 - maxf(0.0, q - 0.8) / 0.2
	if body != null:
		_fx_layer.draw_texture_rect(body, Rect2(tpos, tsize), false, Color(1, 1, 1, fade))
		if _s != null:
			SideView.paint_wheel(_fx_layer, Rect2(tpos, tsize), k2, _s.truck(truck).star, Color(1, 1, 1, fade))   # v11 U110 그 트럭 +15부터 은색 휠
	else:
		_fx_layer.draw_rect(Rect2(tpos, tsize), Color(0.9, 0.9, 0.9, fade))
	var dock := tpos + Vector2(tsize.x * 0.35, tsize.y * 0.45)   # 짐칸 옆면 가운데쯤
	var fly := clampf(q / 0.45, 0.0, 1.0)
	var chip := dock.lerp(Vector2(box.end.x, dock.y - tsize.y * 0.3), 1.0 - ease(fly, 0.3))
	var cs := Vector2(tsize.x * 0.22, tsize.y * 0.22)
	var cc := c
	cc.a = fade
	_fx_layer.draw_rect(Rect2(chip - cs / 2.0, cs), cc)
	if fly >= 1.0:   # 끼워진 순간 흰 번쩍 (커지며 사라짐)
		var f := clampf((q - 0.45) / 0.3, 0.0, 1.0)
		_fx_layer.draw_arc(dock, cs.x * (0.6 + 1.6 * f), 0.0, TAU, 32, Color(1, 1, 1, 1.0 - f), maxf(2.0, _scale * 2.0))


## U68 새 박스 자리 (창 좌표)
func _new_box_rect() -> Rect2:
	return new_box.get_global_rect()


static var _truck_tex = null
static func _truck_art() -> Texture2D:
	if _truck_tex == null:
		var p: String = Feel.SIDE_DIR + Feel.SIDE_TRUCK + ".png"
		_truck_tex = load(p) if ResourceLoader.exists(p) else false
	return _truck_tex if _truck_tex is Texture2D else null


func is_revealing() -> bool:
	return _reveal >= 0


## 돌린 결과 한 줄. 등급업이면 등급 색 + 새 등급 글자가 커졌다 돌아옴, 천장으로 올랐으면 그것도 알림
func show_roll_result(_part: String, before: int, after: int, pity: bool) -> void:
	if after > before:
		_show(tr("SETTING_RESULT_PITY" if pity else "SETTING_RESULT_UP") % [grade_name(before), grade_name(after)], Feel.SETTING_GRADE_COLORS[after])
		Town.pop(_new_grade, Feel.POP_PIVOT_LEFT)
	else:
		_show(tr("SETTING_RESULT_SAME"), Feel.COLOR_TEXT)


func show_choice(take_new: bool) -> void:
	_show(tr("SETTING_TOOK_NEW" if take_new else "SETTING_KEPT_OLD"), Feel.COLOR_DIM)


## v11 U103 자동 돌리기가 멈춘 이유 한마디 (가게 대화창). why = "better"/"special"/"money"/"off" ("up"은 등급업 결과 글 그대로), n = 돌린 수
func show_auto_stop(why: String, n: int) -> void:
	_show(tr("SETTING_AUTO_STOP_" + why.to_upper()) % n, Feel.COLOR_SETTING_AUTO if why in ["better", "special"] else Feel.COLOR_DIM)


## U23 졸업 축하 한마디 (main이 글을 만들어 줌)
func show_graduation(text: String) -> void:
	_show(text, Feel.COLOR_SETTING_GRAD_BORDER)


func _show(text: String, color: Color) -> void:
	_result = text
	result_shown.emit(text, color)


func clear_result() -> void:
	if _result != "":
		_show("", Feel.COLOR_TEXT)


## 결과 한 줄 (확인용)
func result_text() -> String:
	return _result


# ---------------- 보여 주기 ----------------

## 상태에 맞게 글자와 버튼을 고친다 (보이는 동안 매 프레임). locked = 엔진 강화 뜸 중
func refresh(b: Balance, s: GameState, locked: bool) -> void:
	_s = s
	var t := s.truck(truck)
	if selected == "" or not Setting.unlocked(b, s, truck, selected):
		selected = Setting.part_ids(b)[0]
	var locks := PackedStringArray()   # 잠긴 부품의 이유 줄 (버튼은 이름만)
	var agency_only := PackedStringArray()   # 대리점만 걸린 부품 이름 (v9: 한 줄로 묶음. 줄이 늘면 1280x720에서 차고가 창 밖)
	for id: String in part_buttons:
		var btn: Button = part_buttons[id]
		var open := Setting.unlocked(b, s, truck, id)
		btn.text = part_name(id)
		btn.disabled = not open
		btn.set_pressed_no_signal(id == selected)
		_grad_frame(btn).visible = Setting.graduated(t, id)   # U23 졸업한 부품 = 탭 버튼 금 테두리 (외형 업그레이드 자리)
		_proto_frame(btn).visible = int(t.part(id)["grade"]) >= Setting.max_grade(b)   # U37 프로토타입 등급 = 금 테두리 + 반짝임
		if open:
			continue
		var star := Setting.unlock_star(b, id)
		if Setting.unlock_stage(b, id) == 0:   # ECU: 엔진 단계만
			locks.append(tr("SETTING_LOCKED") % [part_name(id), star])
		elif star > 0:   # 터보: 대리점 + 엔진 단계 (창업 뒤 +10 전에도 같은 글)
			locks.append(tr("SETTING_LOCKED_AGENCY_STAR") % [part_name(id), star])
		else:   # 타이어·휠·사이드 스텝: 대리점만
			agency_only.append(part_name(id))
	if not agency_only.is_empty():
		locks.insert(0, tr("SETTING_LOCKED_AGENCY") % ", ".join(agency_only))
	_lock_note.text = "\n".join(locks)

	var p := t.part(selected)
	var grade: int = p["grade"]
	_grade.text = "%s · %s" % [part_name(selected), grade_name(grade)]
	_grade.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[grade])
	_set_icon(_grade, grade)
	_show_lines(_lines, b, grade, p["lines"])
	var cap := Setting.ceiling(b, grade) if grade < Setting.max_grade(b) else 0   # v11 U68 천장이 가까우면 달아오름 (80이면 70부터)
	var ctr: int = p["counters"][grade] if cap > 0 else 0
	_ceil_name.text = tr("SETTING_CEILING_NAME")   # v11 U82 천장 막대 (등급업 확률은 [?] 창 up_text에만)
	var top := grade >= Setting.max_grade(b)
	_up.text = "%d/%d" % [ctr, cap] if cap > 0 else (tr("SETTING_MAX_GRADE") if top else "")
	_ceil_row.visible = cap > 0 or top   # 천장이 없는 등급 (순정 등)은 줄 없음
	_ceil_name.visible = cap > 0
	ceil_bar.visible = cap > 0
	ceil_bar.value = float(ctr) / float(cap) * 100.0 if cap > 0 else 0.0
	ceil_bar.custom_minimum_size = Vector2(0, roundf(Feel.SETTING_CEIL_BAR_H * _scale))
	var hot_from := cap * Feel.SETTING_CEIL_HOT
	_ceil_heat = clampf((ctr - hot_from) / maxf(cap - hot_from, 1.0) * 0.7 + 0.3, 0.0, 1.0) if cap > 0 and ctr >= hot_from else 0.0
	_up.add_theme_color_override("font_color", Feel.COLOR_TEXT.lerp(Feel.COLOR_SETTING_CEIL_HOT, _ceil_heat))
	_ceil_fill.bg_color = Feel.COLOR_SETTING_CEIL_BAR.lerp(Feel.COLOR_SETTING_CEIL_HOT, _ceil_heat)
	var parts := PackedStringArray()
	var chances := Setting.option_chances(b, selected, grade, s)
	for op: String in chances:
		parts.append("%s %s" % [option_name(op), Fmt.percent(chances[op])])
	_chances.text = tr("SETTING_CHANCES") % " · ".join(parts)
	# 이 부품에서 나오는 옵션의 효과 (적재량 = 지금 평균 적재량, 소수점 한 자리까지 / 오버부스트 = 걸리면 어떻게 되나)
	var notes := PackedStringArray()
	if chances.has("cargo"):
		notes.append(tr("SETTING_CARGO_NOW") % Fmt.num(Trip.cargo(b, s, truck), 1))
	if chances.has("overboost"):
		notes.append(tr("SETTING_OVERBOOST_NOTE") % Fmt.num(b.overboost_mult))
	if chances.has("bundle"):   # v11 U95 (C51) 묶음 배송: 지금 이 트럭 확률 (줄이 없으면 0%)
		notes.append(tr("SETTING_BUNDLE_NOTE") % Fmt.percent(Trip.bundle_chance(b, s, truck)))
	if chances.has("bundle_chain"):
		notes.append(tr("SETTING_BUNDLE_CHAIN_NOTE") % Fmt.percent(Trip.bundle_again_chance(b, s, truck)))
	_effect.text = "\n".join(notes)
	unload.visible = chances.has("unload_speed") and p["pending"] == null   # U24 상하차 줄임 합계 (능력치 + 줄 + 방향제)
	if unload.visible:
		unload.refresh(b, s, truck)
	if chances.has("unload_speed") and not _unload_guided and is_visible_in_tree():   # U24 사이드 스텝을 처음 열면 한 번 안내
		_unload_guided = true
		if ScreenMode.load_value(GUIDE_SECTION, UNLOAD_GUIDE_KEY, false) != true:
			ScreenMode.save_value(GUIDE_SECTION, UNLOAD_GUIDE_KEY, true)
			_show(tr("SETTING_UNLOAD_GUIDE") % Fmt.percent(b.unload_zero_at), Feel.COLOR_TEXT)

	var cost := Setting.roll_cost(b, grade, s)
	_cost.text = tr("GARAGE_COST") % Fmt.money(cost) if Box.tickets(s) <= 0 else tr("SETTING_COST_TICKET") % Box.tickets(s)   # U27 무료권 먼저 (Setting.try_roll)
	var block := Setting.reroll_block(s, b, truck, selected)
	if block == Setting.Block.NO_MONEY:
		_wait.text = tr("SETTING_SHORT") % [Fmt.money(cost - s.money), Fmt.wait_text(Economy.seconds_to_afford(cost, s.money, Company.hourly_net(b, s)))]
	_wait.visible = block == Setting.Block.NO_MONEY
	roll_button.disabled = block != Setting.Block.NONE or locked or _busy or _gradeup or auto_count >= 0   # v11 U68 공개 중엔 눌러도 됨 (= 건너뛰기, _input). U103 자동 중엔 안 눌림
	# v11 U103 [자동 돌리기]: 도는 중엔 끄기만 (돈이 모자라도), 아니면 [돌리기]처럼 돌릴 수 있을 때만 켜짐
	auto_button.text = tr("SETTING_AUTO_COUNT") % auto_count if auto_count > 0 else tr("SETTING_AUTO")
	if auto_count < 0:
		auto_button.set_pressed_no_signal(false)
	auto_button.disabled = auto_count < 0 and (block != Setting.Block.NONE or locked or _busy or _gradeup or is_revealing())

	# 고르는 화면: 예전 상태가 "줄 없음"(처음)이어도 같은 모양
	var pending = p["pending"]
	_choose.visible = pending != null
	_refresh_gear(b, s, pending == null)   # v11 U114
	# 고르는 동안은 잠김 줄·지금 줄(왼쪽 "지금 쓰는 것" 칸과 같음)을 숨김 (대리점 뒤 +0 트럭이면 1280x720에서 [작게]·[설정]과 겹쳐서)
	_lock_note.visible = pending == null and not locks.is_empty()
	_lines.visible = pending == null
	_chances.visible = pending == null   # 고르는 동안은 자리를 아낌
	_effect.visible = pending == null and _effect.text != ""
	_choose_locked = locked or _busy or is_revealing()
	var hidden := _reveal if is_revealing() and _reveal_key == [truck, selected] else -1   # U23 새 박스에 아직 안 나온 줄 (−1 = 다 보임)
	# v11 U9 옵션이 시간당 수익을 얼마나 올리나 (계산 = Setting.income_gain, 그 부품 옵션이 하나도 없을 때 대비). 고르는 중이면 두 박스 아래, 높은 쪽 강조
	var gain := Setting.income_gain(s, b, truck, selected)
	_gain.text = gain_text(gain["now"])
	_gain.visible = pending == null
	if pending != null:
		var now: float = gain["now"]
		var new: float = gain.get("new", now)
		var diff := signi(roundi(new * 1000.0) - roundi(now * 1000.0))   # 보이는 자리(0.1%)에서 같으면 강조 없음
		_old_gain.text = gain_text(now)
		_new_gain.text = gain_text(new)
		_old_gain.add_theme_color_override("font_color", Feel.COLOR_SETTING_GAIN_BETTER if diff < 0 else Feel.COLOR_TEXT)
		_new_gain.add_theme_color_override("font_color", Feel.COLOR_SETTING_GAIN_BETTER if diff > 0 else Feel.COLOR_TEXT)
		_new_gain.visible = hidden < 0   # 줄이 다 나온 뒤에
	if pending != null:
		var new_grade: int = pending["grade"]
		_old_grade.text = grade_name(grade)
		_old_grade.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[grade])
		_set_icon(_old_grade, grade)
		_show_lines(_old_lines, b, grade, p["lines"])
		new_grade = _grade_hold if _grade_hold >= 0 else new_grade   # v11 U68 등급업이 터지기 전엔 전 등급
		_new_title.text = tr("SETTING_NEW") + ("  " + tr("SETTING_GRADE_UP") if new_grade > grade else "")
		_new_grade.text = grade_name(new_grade)
		_new_grade.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[new_grade])
		_set_icon(_new_grade, new_grade)
		_show_lines(_new_lines, b, new_grade, pending["lines"], hidden)


## "등급업 확률 8% · 천장 3/20" (마술사 날이면 배수 글도). 최고 등급이면 "최고 등급". counter = 그 부품 그 등급 천장 카운터 (U22 확률 창도 같은 글)
static func up_text(b: Balance, s: GameState, grade: int, counter: int) -> String:
	if grade >= Setting.max_grade(b):
		return TranslationServer.translate("SETTING_MAX_GRADE")
	var up := TranslationServer.translate("SETTING_UP_CHANCE") % Fmt.percent(Setting.up_chance(b, grade, s))
	if Visitor.today(s) == "magician":   # 마술사 날 (위 확률에 이미 곱해져 있음)
		up += " " + TranslationServer.translate("SETTING_MAGICIAN") % Fmt.num(b.magician_up_mult)
	return up + " · " + TranslationServer.translate("SETTING_CEILING") % [counter, Setting.ceiling(b, grade)]


## U22 반짝임 조건: 줄이 셋이고 전부 부품 등급 (줄 등급 = Setting.line_grade)
static func all_top(lines: Array, grade: int) -> bool:
	return lines.size() >= 3 and lines.all(func(l): return Setting.line_grade(l, grade) == grade)


## U22 반짝임 한 번: 새로 나온 박스 등급 글자 오른쪽에 도형 별 (커졌다 사라짐). 움직임 줄이기면 그리지 않음
func sparkle() -> void:
	sparkles_shown += 1
	if Prefs.get_value("ui/reduce_motion"):
		return
	var star := Sparkle.new()
	var sz := Feel.SETTING_SPARKLE_SIZE * _scale
	star.size = Vector2(sz, sz)
	star.pivot_offset = star.size / 2.0
	star.position = Vector2(_new_grade.size.x, (_new_grade.size.y - sz) / 2.0)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_new_grade.add_child(star)
	star.scale = Vector2.ONE * 0.3
	var tw := star.create_tween().set_ignore_time_scale(true).set_parallel(true)
	tw.tween_property(star, "scale", Vector2.ONE * 1.2, Feel.SETTING_SPARKLE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(star, "modulate:a", 0.0, Feel.SETTING_SPARKLE_SECONDS).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(star.queue_free)


## 반짝임 별 (네 갈래 도형)
class Sparkle extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var r := size.x / 2.0
		var k := r * 0.25
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(k, -k), c + Vector2(r, 0), c + Vector2(k, k),
				c + Vector2(0, r), c + Vector2(-k, k), c + Vector2(-r, 0), c + Vector2(-k, -k)]), Feel.COLOR_SETTING_SPARKLE)


## v11 U9 "시간당 수익 +3.2%" (gain = Setting.income_gain 값, 0.032 = +3.2%). U12 정비소 [강화]도 같은 글자 (static)
static func gain_text(gain: float) -> String:
	return TranslationServer.translate("SETTING_INCOME_GAIN") % ("%s%.1f%%" % ["+" if gain >= 0.0 else "", gain * 100.0])


## 줄 글자들을 box에 (모자라면 글자를 더 만들고, 남으면 숨김). 줄이 없으면 "줄 없음". U22: 줄마다 왼쪽에 그 줄 등급 아이콘
## U23: 부품 등급 줄은 금색, 아래 줄은 회색. shown ≥ 0이면 앞 shown줄만 보임 (나머지는 자리만 두고 투명 = 박스 크기가 안 출렁임)
## U24: 줄은 한 줄에 (줄바꿈 없음, 칸보다 길면 _fit_line이 글자를 줄임)
func _show_lines(box: VBoxContainer, b: Balance, grade: int, lines: Array, shown := -1) -> void:
	var n := maxi(lines.size(), 1)
	while box.get_child_count() < n:
		var nl := _add_icon(_label(box, Feel.SETTING_LINE_SIZE, Feel.COLOR_TEXT))
		nl.autowrap_mode = TextServer.AUTOWRAP_OFF
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # 글자 폭이 최소 크기가 안 되게 (칸이 넓어지지 않음)
	for i in box.get_child_count():
		var l: Label = box.get_child(i)
		l.visible = i < n
		if i >= n:
			continue
		if lines.is_empty():
			l.text = tr("SETTING_NO_LINES")
			l.add_theme_color_override("font_color", Feel.COLOR_DIM)
			l.modulate.a = 1.0
			_set_icon(l, -1)
			_fit_line(l)
			continue
		var op := Setting.line_option(lines[i])
		var g := Setting.line_grade(lines[i], grade)   # U22 줄 등급 (C11)
		l.text = line_text(b, op, g)
		var income := Setting.line_income(b, _s, truck, selected, lines[i])   # U23 그 줄 하나의 실제 시간당 수익 (효과 없는 줄은 0 → 안 붙임)
		if income != 0.0:
			l.text += " " + income_text(income)
		_fit_line(l)
		_set_icon(l, g)
		l.add_theme_color_override("font_color", line_color(g, grade))
		l.modulate.a = 1.0 if shown < 0 or i < shown else 0.0


## U24 줄 글자를 한 줄에: 칸(아이콘 뺀 폭)보다 길면 글자 크기를 줄임 (SETTING_LINE_MIN_FIT배까지. 그래도 길면 끝이 …).
## 칸 폭은 지난 프레임 배치 값 (매 프레임 refresh라 다음 프레임에 맞음)
func _fit_line(l: Label) -> void:
	var full := _px(Feel.SETTING_LINE_SIZE)
	var room := l.size.x - (l.get_theme_stylebox("normal") as StyleBoxEmpty).content_margin_left
	var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, full).x
	var fs := full
	if room > 0.0 and w > room:
		var least := ceili(full * Feel.SETTING_LINE_MIN_FIT)
		fs = maxi(least, floori(full * room / w))
		while fs > least and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:   # 폭이 크기에 딱 비례하진 않음 (3440 22px 1칸 넘침)
			fs -= 1
	l.add_theme_font_size_override("font_size", fs)


## U23 줄 옆 "(수익 +8.3%)" (v = Setting.line_income, 0.083 = +8.3%)
static func income_text(v: float) -> String:
	return TranslationServer.translate("SETTING_LINE_INCOME") % ("%s%.1f%%" % ["+" if v >= 0.0 else "", v * 100.0])


## U23 줄 글자 색: 부품 등급과 같은 줄 = 금색, 아래 = 회색 (잡옵·노선 옵션도 같은 규칙. 노선은 꼬리표 글자로 보임)
static func line_color(line_grade: int, part_grade: int) -> Color:
	return Feel.COLOR_SETTING_LINE_TOP if line_grade >= part_grade else Feel.COLOR_SETTING_LINE_LOW


func _px(base: float) -> int:
	return maxi(1, int(roundf(base * _scale)))


## U22 글자 l 안 왼쪽에 등급 아이콘을 붙임 (l 왼쪽 여백 = 아이콘 + 틈. l.text는 그대로라 글자 확인은 예전 그대로)
func _add_icon(l: Label) -> Label:
	var icon := Label.new()
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.add_theme_stylebox_override("normal", StyleBoxFlat.new())
	icon.add_theme_color_override("font_color", Feel.COLOR_SETTING_ICON_TEXT)
	l.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	l.add_child(icon)
	icons[l] = icon
	_fit_icon(l)
	return l


## 아이콘 크기·자리 (배수에 맞춰, 첫 줄 높이 가운데)
func _fit_icon(l: Label) -> void:
	var icon: Label = icons[l]
	var sz := Feel.SETTING_ICON_SIZE * _scale
	icon.add_theme_font_size_override("font_size", _px(Feel.SETTING_ICON_FONT))
	icon.custom_minimum_size = Vector2(sz, sz)
	icon.size = Vector2(sz, sz)
	icon.position = Vector2(0.0, maxf(0.0, (l.get_line_height(0) - sz) / 2.0))
	(l.get_theme_stylebox("normal") as StyleBoxEmpty).content_margin_left = sz + Feel.SETTING_ICON_GAP * _scale


## 아이콘을 등급 grade로 (−1 = 숨김: "줄 없음")
func _set_icon(l: Label, grade: int) -> void:
	var icon: Label = icons[l]
	icon.visible = grade >= 0
	if grade < 0:
		return
	icon.text = Feel.SETTING_GRADE_LETTERS[grade]
	(icon.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = Feel.SETTING_GRADE_COLORS[grade]
	icon.position.y = maxf(0.0, (l.get_line_height(0) - icon.size.y) / 2.0)


## U23 부품 탭 버튼 btn 위 금 테두리 (버튼 테마는 그대로, 마우스 안 받음). 처음 부를 때 만듦
func _grad_frame(btn: Button) -> Panel:
	if not grad_frames.has(btn):
		var f := Panel.new()
		var st := StyleBoxFlat.new()
		st.draw_center = false
		st.border_color = Feel.COLOR_SETTING_GRAD_BORDER
		f.add_theme_stylebox_override("panel", st)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn.add_child(f)
		grad_frames[btn] = f
	(grad_frames[btn].get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(_px(Feel.SETTING_GRAD_BORDER))
	return grad_frames[btn]


## U37 부품 탭 버튼 btn 위 프로토타입 테두리 (금색 + 오른쪽 위 은은한 반짝임, 움직임 줄이기면 테두리만). 처음 부를 때 만듦
func _proto_frame(btn: Button) -> ProtoFrame:
	if not proto_frames.has(btn):
		var f := ProtoFrame.new()
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn.add_child(f)
		proto_frames[btn] = f
	proto_frames[btn].px = _px(Feel.PROTO_FRAME_BORDER)
	proto_frames[btn].star = _px(Feel.PROTO_SPARKLE_SIZE)
	return proto_frames[btn]


## U37 프로토타입 테두리: 금 네모 테두리 + 오른쪽 위 네 갈래 별이 PROTO_SPARKLE_SECONDS마다 커졌다 사라짐 (보이는 동안만 다시 그림)
class ProtoFrame extends Control:
	var px := 2
	var star := 5
	func _process(_dt: float) -> void:
		queue_redraw()
	func _notification(what: int) -> void:
		if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_READY:   # 보일 때만 다시 그림
			set_process(is_visible_in_tree() and not Prefs.get_value("ui/reduce_motion"))
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ONE * px / 2.0, size - Vector2.ONE * px), Feel.COLOR_PROTO_FRAME, false, px)
		if Prefs.get_value("ui/reduce_motion"):
			return
		var f := fmod(Time.get_ticks_msec() / 1000.0 / Feel.PROTO_SPARKLE_SECONDS, 1.0)
		var r := star * sin(f * PI)   # 0 → 커짐 → 0
		var c := Vector2(size.x - px * 1.5, px * 1.5)
		var k := r * 0.25
		var col := Feel.COLOR_SETTING_SPARKLE
		col.a = sin(f * PI)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(k, -k), c + Vector2(r, 0), c + Vector2(k, k),
				c + Vector2(0, r), c + Vector2(-k, k), c + Vector2(-r, 0), c + Vector2(-k, -k)]), col)


## 고르는 박스 하나 (테두리 네모 + 안에 세로 줄). 안의 글자는 마우스를 안 받아서 박스 어디를 눌러도 됨
func _choice_box(take_new: bool) -> PanelContainer:
	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var st := StyleBoxFlat.new()
	st.bg_color = Feel.COLOR_SETTING_BOX_BG
	st.border_color = Feel.COLOR_PANEL_BORDER
	box.add_theme_stylebox_override("panel", st)
	box.mouse_entered.connect(func(): st.border_color = Feel.COLOR_STAR)
	box.mouse_exited.connect(func(): st.border_color = Feel.COLOR_PANEL_BORDER)
	box.gui_input.connect(_on_box_input.bind(take_new))
	_choose.add_child(box)
	_box(box).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


func _on_box_input(e: InputEvent, take_new: bool) -> void:
	var mb := e as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not _choose_locked:
		choose_pressed.emit(selected, take_new)


func _box(parent: Node) -> VBoxContainer:
	var v := VBoxContainer.new()
	parent.add_child(v)
	return v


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


# ---------------- v11 U114 부품 등급 (합성) ----------------

func _build_gear() -> void:
	gear_panel = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Feel.COLOR_GEAR_PANEL_BG
	st.border_color = Feel.COLOR_GEAR_PANEL_LINE
	gear_panel.add_theme_stylebox_override("panel", st)
	add_child(gear_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	gear_panel.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	gear_icon = PartIcon.new()
	gear_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(gear_icon)
	gear_title = _label(top, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)   # 사용자: 다른 칸 본문 글씨 크기에 맞춤
	gear_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wanted_button = _button(top, "", Feel.PANEL_TEXT_SIZE)
	wanted_button.pressed.connect(func(): wanted_pressed.emit(selected))
	var mid := HBoxContainer.new()
	col.add_child(mid)
	gear_bag = _label(mid, Feel.PANEL_TEXT_SIZE, Feel.COLOR_DIM)
	gear_bag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fuse_button = _button(mid, "", Feel.PANEL_TEXT_SIZE)
	fuse_button.pressed.connect(func(): fuse_pressed.emit(selected, fuse_grade))
	fuse_all_button = _button(mid, "", Feel.PANEL_TEXT_SIZE)   # 두 줄 칸 (세 줄이면 960×540에서 [돌리기]가 판 밖으로 밀림)
	fuse_all_button.pressed.connect(func(): fuse_all_pressed.emit())
	gear_auto_button = CheckButton.new()
	_font_sizes[gear_auto_button] = Feel.PANEL_TEXT_SIZE
	gear_auto_button.focus_mode = Control.FOCUS_NONE
	gear_auto_button.add_theme_color_override("font_pressed_color", Feel.COLOR_SETTING_AUTO)
	gear_auto_button.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_SETTING_AUTO)
	gear_auto_button.toggled.connect(func(on: bool): gear_auto_toggled.emit(on))
	mid.add_child(gear_auto_button)
	_gear_fx = Control.new()
	_gear_fx.top_level = true
	_gear_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gear_fx.visible = false
	_gear_fx.draw.connect(_draw_gear_fx)
	add_child.call_deferred(_gear_fx)


## 부품 등급 칸 글·버튼 (매 프레임). show = 고르는 중이 아님. 합성이 없는 json·이 부품이 잠겼고 부품함도 비었으면 숨김
func _refresh_gear(b: Balance, s: GameState, show: bool) -> void:
	var on := show and b.fusion_parts.has(selected) and (Setting.unlocked(b, s, 0, selected) or Gear.level(s, selected) > 0)
	gear_panel.visible = on
	option_caption.visible = on
	option_caption.text = tr("GEAR_OPTION_CAPTION")
	if not on:
		return
	var lv := Gear.level(s, selected)
	gear_icon.part = selected
	gear_icon.grade = lv
	gear_icon.queue_redraw()
	gear_title.text = tr("GEAR_TITLE") % grade_name(lv) + ("" if lv == 0 else " · " + gear_stat_text(b, selected, lv))
	gear_title.add_theme_color_override("font_color", Feel.SETTING_GRADE_COLORS[lv] if lv > 0 else Feel.COLOR_TEXT)
	var bag := PackedStringArray()
	fuse_grade = -1
	for g in range(1, Gear.PROTO):
		var n := Gear.count(s, selected, g)
		if n > 0:
			bag.append("%s %d/%d" % [grade_name(g), n, b.fusion_fuse_n])
		if fuse_grade < 0 and n >= b.fusion_fuse_n:
			fuse_grade = g
	if Gear.graduated(s, selected):
		gear_bag.text = tr("GEAR_GRADUATED")
	else:
		gear_bag.text = " · ".join(bag) if not bag.is_empty() else tr("GEAR_BAG_EMPTY")
	fuse_button.text = tr("GEAR_FUSE")
	fuse_button.disabled = fuse_grade < 0 or not _fuse_fx.is_empty()
	fuse_all_button.text = tr("GEAR_FUSE_ALL")
	fuse_all_button.disabled = Gear.fusable(b, s).is_empty() or not _fuse_fx.is_empty()
	gear_auto_button.text = tr("GEAR_AUTO")
	gear_auto_button.set_pressed_no_signal(s.gear_auto)
	var wanted := Gear.wanted(b, s) == selected
	wanted_button.text = tr("GEAR_WANTED_ON" if wanted else "GEAR_WANTED_OFF")
	wanted_button.disabled = wanted or Gear.graduated(s, selected)
	wanted_button.add_theme_color_override("font_disabled_color", Feel.COLOR_STAR if wanted else Feel.COLOR_DIM)
	wanted_button.visible = not Gear.graduated(s, selected)


## 깡스탯 값 글 "기본 적재량 +2" (부품 part, 등급 grade)
func gear_stat_text(b: Balance, part: String, grade: int) -> String:
	var kind: Array = GEAR_STAT_TEXT[b.fusion_parts[part]["stat"]]
	return tr(kind[0]) + " " + _stat_value(b, part, grade)


func _stat_value(b: Balance, part: String, grade: int) -> String:
	var kind: Array = GEAR_STAT_TEXT[b.fusion_parts[part]["stat"]]
	var v := Gear.stat_of(b, part, grade) * (1.0 if b.fusion_parts[part]["stat"] == "cargo" else 100.0)
	return kind[1] % (str(roundi(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v)


## 합성 알림 (이번 프레임 fused 들, main이 부름): 연출 + 가게 대화창 한마디
func show_fused(b: Balance, events: Array) -> void:
	var e: Dictionary = events[-1]
	var part: String = e["part"]
	var text := fused_text(b, events)
	var grade: int = e["grade"]
	var t0 := -1
	if not Prefs.get_value("ui/reduce_motion") and gear_panel.is_visible_in_tree():
		t0 = Time.get_ticks_msec()
		_fuse_fx = { "t0": t0, "part": part, "grade": grade }
		_gear_fx.position = Vector2.ZERO
		_gear_fx.size = get_viewport_rect().size
		_gear_fx.visible = true
	fuses_shown.append([part, grade, text, t0])
	_show(text, Feel.SETTING_GRADE_COLORS[grade])


## 합성 한마디: 하나면 "레이싱 적재함! 기본 적재량 +2 → +4 · 시간당 +$N", 여럿이면 "합성 N번! 시간당 +$M"
func fused_text(b: Balance, events: Array) -> String:
	var e: Dictionary = events[-1]
	var part: String = e["part"]
	var text := ""
	if events.size() > 1:
		text = tr("GEAR_FUSED_MANY") % [events.size(), Fmt.money(events.reduce(func(a, x): return a + int(x["gain"]), 0))]
	elif int(e["level_to"]) > int(e["level_from"]):
		text = tr("GEAR_FUSED") % [grade_name(e["level_to"]), part_name(part), gear_stat_text(b, part, e["level_from"]) if int(e["level_from"]) > 0 else tr(GEAR_STAT_TEXT[e["stat"]][0]),
				_stat_value(b, part, e["level_to"])]
		if int(e["gain"]) > 0:
			text += " · " + tr("GEAR_GAIN") % Fmt.money(e["gain"])
	else:   # 장착 등급은 그대로 (더 높은 것을 이미 가짐)
		text = tr("GEAR_FUSED_SAME") % [grade_name(e["grade"]), part_name(part)]
	return text


## 합성 연출: 재료 셋이 양쪽에서 부품 등급 칸 가운데로 모임 → 번쩍 (나온 등급 색 고리) + 나온 것 하나가 커졌다 돌아옴
func _draw_gear_fx() -> void:
	if _fuse_fx.is_empty():
		return
	var ms := float(Time.get_ticks_msec() - int(_fuse_fx["t0"]))
	var c := gear_panel.get_global_rect().get_center()
	var side := roundf(Feel.GEAR_ICON_SIZE * _scale * 1.4)
	var part: String = _fuse_fx["part"]
	var grade: int = _fuse_fx["grade"]
	var meet: float = Feel.GEAR_FUSE_MS[0]
	if ms < meet:
		var k := ease(ms / meet, 2.0)
		for i in 3:
			var at := c + Vector2((i - 1) * side * 1.8 * (1.0 - k), 0.0)
			PartIcon.paint(_gear_fx, Rect2((at - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), part, grade - 1)
		return
	var u := clampf((ms - meet) / (Feel.GEAR_FUSE_MS[2] - meet), 0.0, 1.0)
	var ring: Color = Feel.SETTING_GRADE_COLORS[grade]
	ring.a = 1.0 - u
	_gear_fx.draw_arc(c, side * (0.6 + 1.4 * u), 0.0, TAU, 24, ring, maxf(1.0, _scale * 2.0))
	var grow := 1.0 + 0.6 * (1.0 - u) if ms < Feel.GEAR_FUSE_MS[1] else 1.0
	var big := roundf(side * grow)
	PartIcon.paint(_gear_fx, Rect2((c - Vector2.ONE * big / 2.0).round(), Vector2.ONE * big), part, grade)
