## 게임 시작점. 숫자(balance)와 상태(game_state)를 들고, 동네와 건물 화면에 보여주고,
## 매 프레임 Trip.advance로 트럭 0을 진행시켜 배송 이벤트("+돈", 스페어 엔진)를 동네에 띄우고,
## 버튼·치트 키를 scripts/core 함수로 연결한다.
## 확률·가격·돈 계산은 하지 않는다 → scripts/core/
##
## v1 화면 두 개 (창 다루기는 screen_mode.gd):
##   작은 화면: 동네만. 건물(또는 구석 작은 버튼)을 누르면 큰 화면 그 건물 화면으로 (v6a. 그 밖은 눌러도 그대로)
##   큰 화면: 왼쪽에 같은 동네를 크게 + 오른쪽에 건물 화면(garage_panel.gd) + [설정] [작게] 버튼
##     큰 화면은 전체 화면 또는 창 모드(사용자가 [설정]에서 고름). 창 모드는 창 크기가 수시로 바뀜
##     → 창 크기가 바뀔 때마다 _layout() (최소 1280x720에서도 안 깨지게)
## v3: 돈은 정수. 화면 트럭은 연출이고, 자리만 계산 쪽 바퀴 진행(Trip.lap_progress)에서 정한다
## v4: 차고 [세팅] 칸 → Setting.try_roll / Setting.choose (굴리기·고르기는 scripts/core/setting.gd)
## v5: 계산 쪽 알림(state.take_events: 할 일 끝·레벨업·만렙·강화 첫 달성)을 프레임마다 꺼내 동네에 하나씩,
##     차고 [기사·물류센터] → Depot.upgrade, 강화·세팅·스페어·올리기 직후 Quest.check (바로 반응하게)
## v6-bal: 처음 켰을 때 작은 화면 말풍선 "건물을 눌러보세요". 건물·작은 버튼을 한 번 누르면(open_building) 다시 안 뜸
## v5b: 물류센터 능력치 [+] → Ability.add, [초기화] → Ability.reset (직후 저장). 팁 이벤트 → 동네 "팁!",
##      찍을 포인트가 남으면 구석 줄 점, 꺼둔 동안 노하우 경험치 한 줄
## v6b: 현지 시각(now_local)을 만들어 Master.tick(켤 때는 꺼둔 동안 계산보다 먼저, 그 뒤 프레임마다)·Rush.tick(프레임마다).
##      대형·VIP·급송 "+금액", 급송 전화 말풍선 [받기] → Rush.accept, [설정] 급송 전화 켜기/끄기, 주간 목표 달성 알림
##      명장 방문 중이면 띠의 튜닝숍 테두리
## v7a: 매 프레임 모든 트럭을 Trip.advance (보조 트럭도 띠에서 달리고 "+금액" = 내 돈으로 들어온 금액).
##      강화·세팅은 튜닝숍 트럭 탭에서 고른 트럭(panel.truck). 능력치·급송·구석 줄 "+N"은 늘 내 트럭(트럭 0).
##      물류센터 [창업] 두 번째 누름 → Company.found → 알림·저장. 꺼둔 동안 요약에 대리점이면 직원 몫·세금 줄
##      U2: 대리점이면 띠에 사무실 건물·구석 줄 "시내 N위"(Company.rank), 사무실 [보조 트럭 사기] → Company.buy_helper → 저장,
##      처음 1위(rank_first 이벤트) → 알림
## v7-bal: NPC가 온 날(명장·보험사·마술사·부품상) 띠·큰 화면 오른쪽 위 편지봉투 + 느낌표 → 누르면 큰 화면 + NPC 대화 창(npc_dialog.gd).
##      한 번 열면 그날은 느낌표만 꺼짐. 보험사 [예] → 가입 → 저장. 급송 전화는 전화 아이콘 → 큰 화면 없이 Rush.accept.
##      누가 왔는지·이벤트·가입은 _visitor_info() 한 곳 (Visitor.today / insurer_event / is_insured).
##      U1: 보험은 state가 정함 (Visitor.join_insurance → Enhance가 알아서 보험료·막음). 강화 칸 [고급 스페어 쓰기] → state.use_premium → 저장,
##      퍼지면 r["drop_to"]·r["premium"]으로 "+17에서 다시"(고급 스페어 / 복구 보험) 구분. 특별 NPC 방문·주간 보상 돈 → 동네 알림
## v7b: 이번 바퀴 노선이 "long"인 트럭은 띠에서 화면 밖으로 나갔다 돌아오고(truck.far), "+금액"은 나간 쪽 가장자리, 나가 있는 동안
##      구석 "장거리 배송 중 · N분 N초". 사무실 [시내] [장거리] → Trip.set_route → 저장. 장거리 열림(long_unlocked) → 동네 알림
##      U2: 프레임마다 Contract.tick (기업 계약 체결·돈), 체결(contract) → 동네 알림, 꺼둔 동안 요약에 계약 줄
## v8a: 띠·큰 화면 트럭마다 입힌 랩핑(TruckState.wrap), 프레임마다 Stats.tick(켜 둔 시간 = 진짜 초)·Achievement.check.
##      업적 알림은 그 프레임에 달성한 것을 한 알림으로: 1개면 "업적 달성: 이름", 여러 개(옛 저장 첫 프레임 등)면 "업적 N개 달성!",
##      보상 랩핑이 있으면 아래 줄 "랩핑 '…' 받음" (여러 개면 "랩핑 N개 받음")
##      물류센터 업그레이드 [값] → Upgrade.buy → 알림·저장, 튜닝숍 [랩핑] [값] → Wrap.buy, [입히기]/[벗기기] → Wrap.wear (고른 트럭) → 저장
## v8b: 설정 값은 Prefs (prefs.gd). 켤 때 읽고, 고른 언어가 있으면 화면을 만들기 전에 적용.
##      [설정] 고르기 → Prefs.set_value → 적용 (언어: 번역 바꾸기 → 언어가 바뀌면 화면 글자를 retranslate로 다시),
##      [기본값으로] → Prefs.reset + 큰 화면 방식도 전체 화면으로 (게임 저장은 안 건드림)
##      U2: 띠 설정 → screen.apply_strip (항상 위·크기·자리·모니터). 띠 투명도는 작은 화면일 때 이 노드 modulate (큰 화면은 늘 100%).
##          띠 크기는 창이 커지면 _layout이 동네를 창에 맞춰 키움 (그림·글자·클릭 받는 곳 같이)
## v9: 주간 방문 (Visitor). 전화 아이콘(급송 벨이 없을 때)이 주간 예고 전화 → 큰 화면 튜닝숍 [방문] 칸 + 요일 고르는 창(call_dialog.gd),
##     요일 → Visitor.pick_day → 저장·알림 "○요일에 뵙겠습니다". 방문한 날은 명장도 편지봉투 + NPC 창.
##     놓침(visit_missed) → 안내 멘트 하나 (알림 끄기여도 보임), 명함(card) → 알림 + [방문] 칸 "!",
##     [방문] 칸 전화번호부 [전화] → Visitor.recall → 되면 저장 + NPC 창, 안 되면 거절 멘트
##     U2: 트럭마다 사이드 스텝 등급 → 띠·큰 화면 트럭 그림 발판·파워게이트 (truck.step, 안 열렸으면 −1)
extends Control

const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Contract = preload("res://scripts/core/contract.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Master = preload("res://scripts/core/master.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const Wrap = preload("res://scripts/core/wrap.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Achievement = preload("res://scripts/core/achievement.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Town = preload("res://scripts/ui/town.gd")
const GaragePanel = preload("res://scripts/ui/garage_panel.gd")
const ReturnPopup = preload("res://scripts/ui/return_popup.gd")
const SettingsPanel = preload("res://scripts/ui/settings_panel.gd")
const CallDialog = preload("res://scripts/ui/call_dialog.gd")
const NpcDialog = preload("res://scripts/ui/npc_dialog.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")

const AUTOSAVE_SECONDS := 30.0        ## 30초마다 저장 (배속과 상관없이 진짜 30초)
const TRUCK := 0   ## 내 트럭 번호 (구석 줄 "+N", 치트 키). 강화·세팅은 panel.truck (튜닝숍 트럭 탭)
const SIDE_STEP := "side_step"   ## 트럭 그림에 등급 외형을 그리는 세팅 부품 (balance.json 부품 id)
const KIND_RANK := { "normal": 0, "large": 1, "vip": 2 }   ## 장거리 한 곳 "+돈"을 합칠 때 앞에 붙일 글자 (VIP > 대형 > 보통)
## 방문을 놓쳤을 때 안내 멘트 (이유마다 하나를 골라 띄움. 연출이라 결과와 상관없음)
const MISSED_KEYS := {
	"no_show": ["VISIT_MISSED_SHOW_1", "VISIT_MISSED_SHOW_2", "VISIT_MISSED_SHOW_3", "VISIT_MISSED_SHOW_4"],
	"no_call": ["VISIT_MISSED_CALL_1", "VISIT_MISSED_CALL_2", "VISIT_MISSED_CALL_3", "VISIT_MISSED_CALL_4"],
}
## 처음 말풍선을 봤는지 (설정 파일 settings.cfg에. 게임 저장 파일 아님)
const HINT_SECTION := "first_run"
const HINT_KEY := "building_hint_seen"

## 저장 파일 위치. 확인 스크립트는 진짜 저장을 건드리지 않게 add_child 전에 바꾼다.
var save_path := Save.DEFAULT_PATH
## 현지 시각을 바꿔 넣기 (확인 스크립트용. 0 이상이면 now_local()이 이 값). 켤 때부터 쓰려면 add_child 전에
var now_local_override := -1

var balance: Balance
var state: GameState
var town: Town
var panel: GaragePanel       ## 차고 (전체 화면에서만 보임)
var popup: ReturnPopup
var screen: ScreenMode       ## 작은 화면 / 전체 화면 오가기 (창 다루기는 전부 여기)
var small_button: Button     ## 큰 화면 [작게]
var settings_button: Button  ## 큰 화면 [설정]
var settings: SettingsPanel  ## [설정]을 누르면 가운데 뜨는 "화면: 전체 화면 / 창 모드"
var call_dialog: CallDialog  ## 주간 예고 전화: 요일 고르는 창 (큰 화면 가운데)
var npc_dialog: NpcDialog    ## NPC 대화 창 (편지봉투를 누르면 큰 화면 가운데)
## 편지봉투를 연 방문 (_letter_key). 같은 방문이면 느낌표를 끔. 저장 안 함 (껐다 켜면 그날 느낌표가 한 번 더 뜸)
var _letter_read := ""
var rng := RandomNumberGenerator.new()
## 처음 말풍선 "건물을 눌러보세요"를 이미 봤나 (건물·작은 버튼을 한 번 누르면 true. 작은 화면에서 false일 때만 뜸)
var hint_seen := false

## 켰을 때 넣은 꺼둔 동안 (Trip.apply_offline 결과 + away_seconds):
##   { money, parcels, spares, hours, xp, full, ignored, away_seconds }.
## 저장이 없었으면 빈 묶음
var offline_report := {}

## 켠 뒤로 배송 이벤트로 번 돈(팁 포함) · 배송 수 · 받은 스페어 수 · 팁 수와 팁 돈 (확인용)
var earned_total := 0
var parcels_total := 0
var spares_found := 0
var boosts_found := 0
var tips_found := 0
var tips_total := 0

# F2 배속 측정: 배속을 켠 순간부터 게임 시간과 번 돈을 잰다
var _measuring := false
var _measure_seconds := 0.0
var _measure_earned := 0
var _measure_hourly := 0.0
var _debug_label: Label
var _last_cheat := ""
var _bg: ColorRect
var _ui_scale := 1.0               ## 전체 화면 글자·간격 배수 (창 높이 900 = 1)
var _panel_spot := Vector2.ZERO    ## 차고 오른쪽 위 모서리 (흔들림 빼고)
var _panel_shake := Vector2.ZERO   ## 실패 연출: 차고 흔들림

## 강화 뜸 중 (결과 기다리는 중). 이때는 강화·돌리기 버튼을 또 눌러도 무시
var enhancing := false
## 세팅 돌리기 뜸 중. 이때도 강화·돌리기 버튼을 또 눌러도 무시
var rolling := false
## 뜸(결과 나오기 전 기다림) 길이 배수. 확인 스크립트가 여러 번 누를 때만 줄임 (1 = 그대로)
var suspense_scale := 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 빈 곳 클릭은 _unhandled_input에서 처리
	Prefs.read_file()
	if Prefs.get_value("ui/locale") != "":   # 안 골랐으면 Godot이 이미 PC 언어 (한국어가 아니면 en)
		TranslationServer.set_locale(Prefs.locale())
	rng.randomize()
	balance = Balance.load_file()
	if not balance.is_ok():
		_show_fatal(balance.errors)
		return

	state = GameState.new_game()
	var load_notice := _load_save()
	hint_seen = ScreenMode.load_value(HINT_SECTION, HINT_KEY, false) == true

	# 창: 투명 창 / 평범한 창(--windowed) / 화면 없음(테스트). 작은 화면 ↔ 전체 화면
	screen = ScreenMode.new()
	add_child(screen)
	screen.mode_changed.connect(func(_mode): _layout())

	# 배경: 투명 창(바탕화면 위)이 아닐 때만 칠함
	_bg = ColorRect.new()
	_bg.color = Feel.COLOR_BG
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	town = Town.new()
	add_child(town)

	panel = GaragePanel.new()
	add_child(panel)
	panel.enhance_pressed.connect(_on_enhance_pressed)
	panel.spare_pressed.connect(_on_spare_pressed)
	panel.premium_toggled.connect(_on_premium_toggled)
	panel.setting.roll_pressed.connect(_on_roll_pressed)
	panel.setting.choose_pressed.connect(_on_choose_pressed)
	panel.driver.upgrade_pressed.connect(_on_upgrade_pressed)
	panel.driver.ability_pressed.connect(_on_ability_pressed)
	panel.driver.reset_pressed.connect(_on_ability_reset)
	panel.driver.found_pressed.connect(_on_found_pressed)
	panel.driver.center_upgrade_pressed.connect(_on_center_upgrade_pressed)
	panel.wrap.buy_pressed.connect(_on_wrap_buy_pressed)
	panel.wrap.wear_pressed.connect(_on_wrap_wear_pressed)
	panel.office.buy_pressed.connect(_on_helper_buy_pressed)
	panel.office.route_pressed.connect(_on_route_pressed)
	panel.visit.call_pressed.connect(_on_recall)
	town.tuning_pressed.connect(func(): open_building("tuning"))
	_open_pending_setting()

	small_button = Button.new()
	small_button.text = tr("SMALL_ESC")
	small_button.focus_mode = Control.FOCUS_NONE
	small_button.pressed.connect(func(): screen.enter_small())
	add_child(small_button)

	settings_button = Button.new()
	settings_button.text = tr("SETTINGS")
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.pressed.connect(func(): close_settings() if settings.visible else open_settings())
	add_child(settings_button)

	_debug_label = Town.make_label(Feel.DEBUG_FONT_SIZE, Feel.COLOR_DEBUG)
	add_child(_debug_label)

	settings = SettingsPanel.new()
	settings.visible = false
	add_child(settings)
	settings.style_picked.connect(_on_style_picked)
	settings.close_pressed.connect(close_settings)
	settings.rush_picked.connect(_on_rush_picked)
	settings.pref_picked.connect(_on_pref_picked)
	settings.defaults_pressed.connect(_on_defaults_pressed)
	town.rush_accept_pressed.connect(_on_rush_accept)
	screen.full_style_changed.connect(func(style): settings.show_style(style))

	call_dialog = CallDialog.new()
	call_dialog.visible = false
	add_child(call_dialog)
	call_dialog.day_picked.connect(_on_day_picked)
	call_dialog.close_pressed.connect(func(): call_dialog.visible = false)
	town.call_pressed.connect(_open_call)

	npc_dialog = NpcDialog.new()
	npc_dialog.visible = false
	add_child(npc_dialog)
	npc_dialog.yes_pressed.connect(_on_npc_yes)
	npc_dialog.no_pressed.connect(func(): npc_dialog.visible = false)
	npc_dialog.close_pressed.connect(func(): npc_dialog.visible = false)
	town.letter_pressed.connect(_open_letter)

	popup = ReturnPopup.new()
	popup.visible = false
	add_child(popup)

	var autosave := Timer.new()
	autosave.name = "Autosave"
	autosave.wait_time = AUTOSAVE_SECONDS
	autosave.ignore_time_scale = true
	autosave.autostart = true
	autosave.timeout.connect(_save)
	add_child(autosave)

	get_viewport().size_changed.connect(_layout)
	_layout()
	screen.rects_provider = visible_rects

	_open_return_popup(load_notice)
	_save()   # 꺼둔 동안 수익을 넣었으면 바로 저장 (다시 켰을 때 두 번 받지 않게)


func is_full() -> bool:
	return screen.mode == ScreenMode.Mode.FULL


## 창 크기·화면이 바뀌면 다시 배치 (mode_changed, size_changed)
func _layout() -> void:
	if not is_inside_tree():
		return   # 트리에서 빠진 뒤 창 크기 신호가 늦게 와도 (확인 스크립트가 main을 바꿔 끼울 때)
	var view := get_viewport_rect().size
	_bg.visible = not screen.is_transparent()
	var full := is_full()
	modulate.a = 1.0 if full else Prefs.get_value("strip/opacity")
	panel.visible = full
	small_button.visible = full
	settings_button.visible = full
	if not full:
		settings.visible = false
		call_dialog.visible = false  # 작게 하면 닫힘 (전화 아이콘은 고를 때까지 남음)
		npc_dialog.visible = false   # 작게 하면 닫힘 (편지봉투는 그날 동안 남음)
	_debug_label.visible = full and OS.is_debug_build()
	town.show_ground = full
	town.set_hint(not full and not hint_seen)

	if not full:
		# 작은 화면: 동네를 창에 꽉 차게 (창 = 동네 설계 크기면 1배)
		_ui_scale = 1.0
		var z := minf(view.x / Feel.TOWN_SIZE.x, view.y / Feel.TOWN_SIZE.y)
		town.layout((view - Feel.TOWN_SIZE * z) / 2.0, z, z)
		return

	# 전체 화면: 위쪽 줄에 [작게], 왼쪽에 동네(크게), 오른쪽에 차고
	# 창 높이 900(폭 1600) 기준. 좁고 긴 창(창 모드)에서 차고가 너무 넓어지지 않게 폭도 본다
	var by_size := minf(view.y / Feel.FULL_REF_SIZE.y, view.x / Feel.FULL_REF_SIZE.x)
	_ui_scale = clampf(by_size, Feel.FULL_UI_SCALE_MIN, Feel.FULL_UI_SCALE_MAX)
	var m := Feel.FULL_MARGIN * _ui_scale
	for b in [small_button, settings_button]:
		b.add_theme_font_size_override("font_size", int(roundf(Feel.PANEL_BUTTON_SIZE * _ui_scale)))
		b.reset_size()
	small_button.position = Vector2(view.x - m - small_button.size.x, m * 0.5)
	settings_button.position = small_button.position - Vector2(settings_button.size.x + m * 0.5, 0)
	settings.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	call_dialog.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	npc_dialog.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	_debug_label.add_theme_font_size_override("font_size", int(roundf(Feel.DEBUG_FONT_SIZE * _ui_scale)))

	panel.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	var top := small_button.position.y + small_button.size.y + m * 0.5
	# 동네 자리: 차고 폭은 정해진 폭(PANEL_WIDTH × 배수)으로 잡는다
	# (글자 크기를 바꾼 직후에는 차고의 실제 크기가 다음 프레임에야 바뀌어서 믿을 수 없음)
	var garage_w := Feel.PANEL_WIDTH * panel.ui_scale()
	var debug_h := _debug_label.get_combined_minimum_size().y if _debug_label.visible else 0.0
	var area := Rect2(m, top, view.x - garage_w - m * 3.0, view.y - top - m - debug_h)
	var z := maxf(0.1, minf(area.size.x / Feel.TOWN_SIZE.x, area.size.y / Feel.TOWN_SIZE.y))
	var town_pos := Vector2(area.position.x, area.get_center().y - Feel.TOWN_SIZE.y * z / 2.0)
	town.layout(town_pos, z, minf(z, Feel.FULL_TOWN_TEXT_MAX * _ui_scale))
	# 차고: 오른쪽, 위쪽을 동네 위쪽에 맞춤
	_panel_spot = Vector2(view.x - m, town_pos.y)
	_place_panel()
	_debug_label.position = Vector2(m, view.y - m * 0.5 - debug_h)


## 차고: 오른쪽에 붙여서 (내용에 따라 폭이 바뀌어도 오른쪽 끝은 그대로). 아래가 창 밖으로 나가면 올림
func _place_panel() -> void:
	panel.reset_size()
	var view := get_viewport_rect().size
	var m := Feel.FULL_MARGIN * _ui_scale
	var y := minf(_panel_spot.y, view.y - m - panel.size.y)
	panel.position = Vector2(_panel_spot.x - panel.size.x, maxf(m * 0.5, y)) + _panel_shake


func _process(delta: float) -> void:
	var t := state.truck(TRUCK)
	var now := now_local()
	Master.tick(state, balance, now, rng)
	Rush.tick(state, balance, delta, rng)
	Contract.tick(state, balance, delta)
	Stats.tick(state, delta / Engine.time_scale if Engine.time_scale > 0.0 else delta)   # 켜 둔 시간은 진짜 초 (F2 배속과 상관없이)
	Achievement.check(state, balance)
	town.set_truck_count(state.trucks.size())
	for i in state.trucks.size():
		_advance_truck(i, delta)
	_show_long()
	_show_events(state.take_events())
	town.set_hud(state.money, t.star, state.driver_level)
	town.set_point_dot(Ability.points_left(state) > 0)
	town.set_rush(Rush.is_ringing(state), state.rush_ring / balance.rush_ring_seconds, Rush.parcels_left(state))
	town.set_quest(_quest_line())
	town.set_master_visit(Visitor.today(state) == "master")
	var can_pick := not Visitor.pick_days(state, now).is_empty()
	town.set_call(can_pick)
	if call_dialog.visible and not can_pick:
		call_dialog.visible = false   # 주가 바뀜
	var visitor := _visitor_info()
	town.set_letter(visitor["who"] != "", _letter_key(visitor) != _letter_read)
	if npc_dialog.visible and npc_dialog.who != visitor["who"]:
		npc_dialog.visible = false   # 날이 바뀌어 NPC가 떠남
	town.set_office(Company.stage(state) >= GameState.AGENCY)
	town.set_city(Trip.route_id(state, TRUCK) != "town", _city_spots())   # 내 트럭이 장거리여도 대리점이면 시내 그림
	town.set_rank(Company.rank(balance, state))
	if panel.visible:
		panel.refresh(balance, state)
		_place_panel()
	if popup.visible:
		_place_popup()
	if settings.visible:
		settings.reset_size()
		settings.position = ((get_viewport_rect().size - settings.size) / 2.0).max(Vector2.ZERO)
	if call_dialog.visible:
		call_dialog.reset_size()
		call_dialog.position = ((get_viewport_rect().size - call_dialog.size) / 2.0).max(Vector2.ZERO)
	if npc_dialog.visible:
		npc_dialog.reset_size()
		npc_dialog.position = ((get_viewport_rect().size - npc_dialog.size) / 2.0).max(Vector2.ZERO)
	if _measuring:
		_measure_seconds += delta
	if _debug_label.visible:
		_update_debug_label()


## 트럭 i를 delta초 진행 (Trip.advance) → 띠의 그 트럭 자리, 배송 이벤트("+금액" = 내 돈으로 들어온 금액)를 그 트럭 가까운 집에
func _advance_truck(i: int, delta: float) -> void:
	var events := Trip.advance(state, balance, i, delta, rng)
	var sprite: Node2D = town.trucks[i]
	var far := Trip.route_id(state, i) == "long"
	if far:   # 장거리: 화면 밖으로 나갔다 바퀴 끝에 돌아옴, "+돈"은 나간 쪽 가장자리에 서는 곳마다 하나 (v9b: 한 곳 상자 5개 = 5건 몫)
		sprite.far(Trip.lap_progress(balance, state, i))
		events = merge_stops(events)
	elif town.city:   # 시내: 집마다 서고, "+돈"은 배송된 그 집에 (정차할 곳 = 실을 수 있는 수만큼)
		sprite.stop_and_go(Trip.lap_stop_progress(balance, state, i), Trip.stops(balance, state, i))
	else:
		sprite.follow(Trip.lap_progress(balance, state, i))
	sprite.boosting = state.truck(i).boost_lap
	sprite.wrap = state.truck(i).wrap   # v8a: 입힌 랩핑대로 차체 색·무늬
	# v9: 사이드 스텝 등급대로 발판·파워게이트 (안 열렸으면 없음)
	sprite.step = state.truck(i).part(SIDE_STEP)["grade"] if Setting.unlocked(balance, state, i, SIDE_STEP) else -1
	var house: int = Town.EDGE if far else sprite.nearest_house()   # 동네: "+돈"은 트럭(있어야 할 자리)에서 가장 가까운 집에
	for e in events:
		match e["type"]:
			"parcel":
				if town.city and not far:
					house = e["house"]
				town.show_payout(house, e["pay"], e.get("kind", "normal"), e.get("rush", false), i)
				earned_total += e["pay"]
				parcels_total += e.get("boxes", 1)
				if _measuring:
					_measure_earned += e["pay"]
			"spare":   # 바로 앞 배송에서 나옴 → 같은 집에
				town.show_spare(house)
				spares_found += 1
			"boost":   # 이 바퀴는 오버부스트 (트럭 뒤 불꽃은 boosting으로 바퀴 내내)
				town.show_boost(i)
				boosts_found += 1
			"tip":   # 바로 앞 배송에서 팁 (돈은 계산 쪽이 이미 더함) → 같은 집 "+금액" 옆에 "팁!"
				town.show_tip(house, e["pay"])
				earned_total += e["pay"]
				tips_found += 1
				tips_total += e["pay"]
				if _measuring:
					_measure_earned += e["pay"]


## 장거리 (v9b): 한 곳(같은 "house"가 이어짐)에서 내린 상자들의 배송 이벤트를 하나로 → "+돈" 하나 = 그 곳 상자 수(boxes)만큼의 돈.
## 대형·VIP·급송 글자는 하나라도 있으면 붙임, 그 곳 팁도 합쳐 하나 (합친 "+돈" 바로 뒤라 그 옆에 붙음). 스페어·오버부스트는 그대로
static func merge_stops(events: Array) -> Array:
	var out := []
	var at := -1       ## out에서 지금 곳 합친 배송의 자리
	var tip_at := -1   ## out에서 지금 곳 합친 팁의 자리
	for e: Dictionary in events:
		match e["type"]:
			"parcel":
				if at >= 0 and out[at]["house"] == e["house"]:
					var p: Dictionary = out[at]
					p["pay"] += e["pay"]
					p["gross"] += e["gross"]
					p["boxes"] += 1
					p["rush"] = p["rush"] or e["rush"]
					if KIND_RANK[e["kind"]] > KIND_RANK[p["kind"]]:
						p["kind"] = e["kind"]
				else:
					at = out.size()
					tip_at = -1
					out.append(e.merged({ "boxes": 1 }))
			"tip":
				if tip_at >= 0:
					out[tip_at]["pay"] += e["pay"]
					out[tip_at]["gross"] += e["gross"]
				else:
					tip_at = out.size()
					out.append(e.duplicate())
			_:
				if e["type"] == "boost":   # 새 바퀴: 집 번호가 0부터 다시
					at = -1
				out.append(e)
	return out


## 구석 "장거리 배송 중": 이번 바퀴가 장거리이고 물류센터를 떠난(싣기 끝난) 트럭 수 + 그중 가장 빨리 돌아오는 남은 초
func _show_long() -> void:
	var away := 0
	var soonest := INF
	for i in state.trucks.size():
		if Trip.route_id(state, i) == "long" and Trip.lap_progress(balance, state, i) > 0.0:
			away += 1
			soonest = minf(soonest, Trip.lap_seconds_left(balance, state, i))
	town.set_long(away, soonest)


## 시내 정차할 곳 수 = 트럭들이 한 바퀴에 실을 수 있는 가장 많은 수 (평균 적재량 올림. 소수 적재량이면 바퀴마다 그 앞쪽 집만 감)
func _city_spots() -> int:
	var n := 0
	for i in state.trucks.size():
		n = maxi(n, ceili(Trip.cargo(balance, state, i)))
	return n


# ---------------- 저장 · 꺼둔 동안 수익 ----------------

## 저장 파일을 읽어 상태를 되살리고 꺼둔 동안을 넣는다 (Trip.apply_offline).
## 알려줄 일(백업에서 살림 / 옛 형식 파일을 남김 / 깨져서 새로 시작)이 있으면 그 글자를 돌려준다.
func _load_save() -> String:
	var r := Save.read_file(save_path, balance)
	var broken_name := save_path.get_file() + ".broken"
	match r["status"]:
		Save.Status.OK:
			state = r["state"]
			var away := Time.get_unix_time_from_system() - float(r["saved_at"])
			Master.tick(state, balance, now_local(), rng)   # 주가 바뀐 뒤 켰으면 꺼둔 동안 배송이 새 주에 들어가게 (먼저)
			offline_report = Trip.apply_offline(state, balance, away)
			offline_report["away_seconds"] = away
			if r["recovered"]:
				push_warning("저장 파일이 깨져서 백업에서 살림: " + r["error"])
				return tr("LOAD_RECOVERED") % broken_name
		Save.Status.NONE:
			if r["old_kept"] != "":
				return tr("LOAD_OLD_KEPT") % r["old_kept"].get_file()
		Save.Status.BROKEN:
			push_warning("저장 파일이 깨져서 새로 시작: " + r["error"])
			return tr("LOAD_BROKEN") % broken_name
	return ""


## 복귀 팝업: 알릴 일(notice)이 있으면 그게 큰 글자, 꺼둔 동안 요약은 아래 작은 글자로
func _open_return_popup(notice: String) -> void:
	var away_lines := _offline_lines()
	if notice != "":
		popup.open(notice, "\n".join(away_lines))
	elif not away_lines.is_empty():
		popup.open(away_lines[0], away_lines[1])


## 돌아왔을 때 요약 두 줄 [큰 글자, 작은 글자]: 번 돈 / 배송·스페어 (+ 노하우 경험치) + 창고가 꽉 찼는지.
## 저장이 없었거나 3분 안에 다시 켰으면(계산 쪽 ignored) 빈 목록. 시계가 거꾸로 갔으면 0원인 이유
func _offline_lines() -> PackedStringArray:
	if offline_report.is_empty():
		return PackedStringArray()
	var away: float = offline_report["away_seconds"]
	if away < 0.0:   # 계산 쪽은 ignored로 주지만, 0원인 이유를 알려 줌
		return PackedStringArray([tr("RETURN_MAIN_ZERO"), tr("RETURN_CLOCK_BACK") % Fmt.away(away)])
	if offline_report["ignored"]:
		return PackedStringArray()
	var main_text := tr("RETURN_MAIN") % [Fmt.away(away), Fmt.money(offline_report["money"])]
	var cap := Fmt.num(Depot.cap_hours(balance, state))
	var rate := Fmt.percent(Depot.rate(balance, state))
	var rule := tr("RETURN_FULL") % [cap, rate] if offline_report["full"] else tr("RETURN_NOTE") % [rate, cap]
	var note := tr("RETURN_DETAIL") % [offline_report["parcels"], offline_report["spares"]]
	if offline_report["xp"] > 0:   # 노하우가 있을 때만 (꺼둔 동안 경험치)
		note += "\n" + tr("RETURN_XP") % offline_report["xp"]
	if offline_report.get("contract", 0) > 0:   # 기업 계약 번 돈 (세금 떼기 전. 세금은 아래 줄에 같이)
		note += "\n" + tr("RETURN_CONTRACT") % Fmt.money(offline_report["contract"])
	if Company.stage(state) >= GameState.AGENCY:   # 대리점이면 뗀 것 (위 큰 글자 돈 = 떼고 난 내 돈)
		note += "\n" + tr("RETURN_STAFF_TAX") % [Fmt.money(offline_report["staff"]), Fmt.money(offline_report["tax"])]
	note += "\n" + rule
	return PackedStringArray([main_text, note])


## 작은 화면 "다음 할 일" 한 줄: 이름 + 진행 "3/20". 다 끝났으면 "다음 할 일 없음"
func _quest_line() -> String:
	var q := Quest.current(balance, state)
	if q.is_empty():
		return tr("QUEST_NONE")
	var pr := Quest.progress(balance, state)
	return tr("TOWN_QUEST") % [Fmt.quest_name(q["id"]), mini(pr[0], pr[1]), pr[1]]


## 계산 쪽 알림 → 동네 알림 (동네가 하나씩 차례로 띄움).
## 할 일 끝·강화 첫 달성 바로 뒤에 온 레벨업·만렙은 같은 알림에 줄을 더해 하나로 (한 번에 여러 레벨이면 마지막 레벨, 포인트는 합)
func _show_events(events: Array) -> void:
	var cur := {}
	var achieved := []   # 이번 프레임에 달성한 업적 (마지막에 한 알림으로)
	for e: Dictionary in events:
		match e["type"]:
			"achievement":
				achieved.append(e)
			"quest_done":
				_notify(cur)
				cur = { "head": tr("NOTICE_QUEST") % [Fmt.quest_name(e["id"]), Fmt.money(e["money"]), e["xp"]] }
			"milestone":
				_notify(cur)
				cur = { "head": tr("NOTICE_MILESTONE") % [e["star"], e["xp"]] }
			"level_up":
				cur["level"] = e["level"]
				cur["points"] = cur.get("points", 0) + e["points"]
			"max_level":
				cur["max"] = true
			"weekly_done":   # 경험치 보상으로 레벨업하면 그 줄이 이 알림에 붙음
				_notify(cur)
				cur = { "head": tr("NOTICE_WEEKLY") % [Fmt.money(e["money"]), Fmt.count(e["xp"])] }
			"visitor":   # NPC가 옴 (명장 포함. 그날 한 번. 부품상은 선물이 이미 들어옴)
				_notify(cur)
				cur = { "head": _visitor_notice(e) }
			"visit_missed":   # 방문을 놓침 (돈이 걸린 일이라 알림 끄기여도 띄움)
				town.notify(tr(MISSED_KEYS[e["reason"]].pick_random()) % _npc_name(e["who"]), true)
			"card":   # 명함 (튜닝숍 [방문] 칸 "!"는 그 칸을 열 때까지)
				_notify(cur)
				cur = { "head": tr("NOTICE_CARD") % _npc_name(e["who"]) }
				panel.visit_alert = true
			"agency_founded":   # 창업 할 일 끝 알림은 다음 Quest.check에서 따로
				_notify(cur)
				cur = { "head": tr("NOTICE_AGENCY") }
			"rank_first":   # 시내 1위 (계산 쪽이 한 번만 보냄)
				_notify(cur)
				cur = { "head": tr("NOTICE_RANK_FIRST") }
			"long_unlocked":   # 대리점 + 어느 트럭이 처음 +10 (계산 쪽이 한 번만 보냄)
				_notify(cur)
				cur = { "head": tr("NOTICE_LONG_UNLOCKED") }
			"contract":   # 기업 계약 체결 (hourly = 그 계약 시간당, 협상 반영)
				_notify(cur)
				cur = { "head": tr("NOTICE_CONTRACT") % Fmt.money(e["hourly"]) }
	_notify(cur)
	_notify_achievements(achieved)


## 업적 알림 한 개로 묶기 (옛 저장을 읽은 첫 프레임에 한꺼번에 달성해도 알림이 줄줄이 안 뜨게):
## 1개 "업적 달성: 이름" / 여러 개 "업적 N개 달성!", 받은 랩핑이 있으면 아래 줄 (1개 이름, 여러 개 수)
func _notify_achievements(list: Array) -> void:
	if list.is_empty():
		return
	var lines := PackedStringArray()
	if list.size() == 1:
		lines.append(tr("NOTICE_ACHIEVEMENT") % tr("ACH_" + String(list[0]["id"]).to_upper()))
	else:
		lines.append(tr("NOTICE_ACHIEVEMENTS") % list.size())
	var wraps := list.filter(func(e): return e["wrap"] != "")
	if wraps.size() == 1:
		lines.append(tr("NOTICE_WRAP_GOT") % tr("WRAP_" + String(wraps[0]["wrap"]).to_upper()))
	elif wraps.size() > 1:
		lines.append(tr("NOTICE_WRAPS_GOT") % wraps.size())
	town.notify("\n".join(lines))


func _notify(n: Dictionary) -> void:
	var lines := PackedStringArray()
	if n.has("head"):
		lines.append(n["head"])
	if n.has("level"):
		lines.append(tr("NOTICE_LEVEL") % [n["level"], n["points"]])
	if n.has("max"):
		lines.append(tr("NOTICE_MAX_LEVEL") % Driver.max_level(balance))
	if not lines.is_empty():
		town.notify("\n".join(lines))


## 복귀 팝업: 창 가운데 (작은 화면이면 480x220 안에)
func _place_popup() -> void:
	popup.reset_size()
	var view := get_viewport_rect().size
	popup.position = ((view - popup.size) / 2.0).max(Vector2.ZERO)


func _save() -> void:
	if state == null:
		return
	var err := Save.write_file(save_path, state, int(Time.get_unix_time_from_system()))
	if err != OK:
		push_warning("저장 실패 (오류 %d): %s" % [err, save_path])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()
	elif what == NOTIFICATION_WM_MOUSE_EXIT and town != null:
		town.set_hover("")   # 마우스가 창(작은 화면은 보이는 곳) 밖으로 나가면 빛남·이름표 끔
	elif what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and state != null:
		# 언어가 바뀜 (설정 또는 확인 스크립트): 한 번만 만든 글자들을 다시 쓰고 글자 폭이 바뀌었으니 다시 배치
		propagate_call("retranslate")
		_layout()


## 언어를 바꾸면 (propagate_call): 한 번만 넣은 글자. 열린 NPC 대화 창은 새 언어로 다시 염
func retranslate() -> void:
	small_button.text = tr("SMALL_ESC")
	settings_button.text = tr("SETTINGS")
	if npc_dialog.visible:
		npc_dialog.open(balance, _visitor_info())
	if call_dialog.visible:
		call_dialog.open(call_dialog.who, Visitor.pick_days(state, now_local()))


## 지금 보이는 것들의 사각형 (창 좌표). 투명 창에서는 이것만 그려지고 클릭을 받는다.
## 전체 화면은 창 전체가 보이는 곳.
func visible_rects() -> Array:
	var view := get_viewport_rect().size
	if is_full():
		return [Rect2(Vector2.ZERO, view)]
	var fastest := 0.0
	for t in town.trucks:
		fastest = maxf(fastest, t.speed())
	var pad := fastest * Engine.time_scale * Feel.CLICK_REGION_INTERVAL * 2.0 + 4.0
	# 흔들림 연출 중이면 흔들리는 만큼 넉넉하게 (잘려 보이지 않게)
	var shake := position.length()
	var rects := town.visible_rects(pad)
	if popup.visible:
		rects.append(popup.get_rect())
	var out := []
	var win := Rect2(Vector2.ZERO, view)   # 창 밖은 어차피 안 보임 → 잘라 냄 (연기·트럭 여유가 창 끝에서 넘칠 때)
	for r: Rect2 in rects:
		var v := Rect2(r.position + town.position + position, r.size).grow(shake).intersection(win)
		if v.has_area():
			out.append(v)
	return out


# ---------------- 설정 (큰 화면) ----------------

func open_settings() -> void:
	if not is_full():
		return
	settings.show_style(screen.full_style)
	settings.show_rush(state.rush_enabled)
	settings.show_prefs()
	settings.visible = true


func close_settings() -> void:
	settings.visible = false


## [설정] 급송 요청 전화 켜기/끄기 → 게임 저장에 (끄면 벨이 안 울림. 울리던 벨도 Rush.tick이 끔)
func _on_rush_picked(on: bool) -> void:
	state.rush_enabled = on
	settings.show_rush(on)
	_save()


## [설정] Prefs 값 고름 → 저장 → 적용. 언어는 번역을 바꾸면 NOTIFICATION_TRANSLATION_CHANGED로 글자를 다시 씀,
## 숫자 표기·알림은 다음 그리기부터 (Fmt.money·town.notify가 Prefs를 봄), 띠는 screen.apply_strip + 다시 배치 (투명도는 _layout)
func _on_pref_picked(key: String, value: Variant) -> void:
	if Prefs.set_value(key, value):
		if key == "ui/locale":
			TranslationServer.set_locale(Prefs.locale())
		elif key.begins_with("strip/"):
			screen.apply_strip()
			_layout()
	settings.show_prefs()


## [기본값으로] → 설정 파일의 [ui]·[strip]을 기본값으로 + 큰 화면 방식도 전체 화면 (게임 저장·급송 전화는 그대로)
func _on_defaults_pressed() -> void:
	Prefs.reset()
	screen.set_full_style(ScreenMode.FullStyle.FULLSCREEN)
	screen.apply_strip()
	TranslationServer.set_locale(Prefs.locale())
	_layout()
	open_settings()


## 급송 전화 [받기] → Rush.accept (벨이 울릴 때만) → 저장
func _on_rush_accept() -> void:
	if Rush.accept(state, balance):
		_save()


## 오늘 와 있는 NPC: { who: "master" / "insurer" / "magician" / "dealer" / "", event: 보험사 이벤트 id, insured: 오늘 가입했나,
##   bonus: 명장 보너스 id }. 한 주에 한 명 (계산 쪽 규칙). 효과 숫자는 대화 창이 balance에서 읽음
func _visitor_info() -> Dictionary:
	return { "who": Visitor.today(state), "event": Visitor.insurer_event(state), "insured": Visitor.is_insured(state),
			"bonus": state.active_bonus }


## NPC 이름 (대화 창과 같은 번역 키)
func _npc_name(id: String) -> String:
	return tr(NpcDialog.NAMES[id])


## NPC 방문 알림 한 줄 (계산 쪽 { "type": "visitor", "who", "event", "gift", "bonus" })
func _visitor_notice(e: Dictionary) -> String:
	match e["who"]:
		"master":
			return tr("NOTICE_MASTER_TODAY") % Fmt.master_bonus(balance.master_bonuses, e["bonus"])
		"insurer":
			return tr("NOTICE_VISITOR_INSURER") % tr("NPC_EVENT_NAME_RECOVERY" if e["event"] == "recovery" else "NPC_EVENT_NAME_PARTNER_DISCOUNT")
		"magician":
			return tr("NOTICE_VISITOR_MAGICIAN") % Fmt.num(balance.magician_up_mult)
		"dealer":
			return tr("NOTICE_VISITOR_DEALER") % e.get("gift", 0)
	return ""


## 이 방문을 가리키는 글자 (NPC + 현지 날짜 번호). 편지봉투를 열었나 비교용
func _letter_key(info: Dictionary) -> String:
	return "%s:%d" % [info["who"], floori(float(now_local()) / Master.SECONDS_PER_DAY)]


## 편지봉투 → 느낌표 끔 → (작은 화면이면 큰 화면으로) NPC 대화 창
func _open_letter() -> void:
	var info := _visitor_info()
	if info["who"] == "":
		return
	_letter_read = _letter_key(info)
	town.set_letter(true, false)
	npc_dialog.open(balance, info)
	if not is_full():
		screen.enter_full()


## 보험사 [예] → 가입 (보험사가 온 날만) → 저장 → 창에 "가입됨"
func _on_npc_yes() -> void:
	if not Visitor.join_insurance(state, now_local()):
		return
	_save()
	npc_dialog.open(balance, _visitor_info())


## 지금 현지 시각 = 현지 시각을 1970-01-01 0시(현지)부터 센 초 (Master가 요일·주를 셈). 확인 스크립트는 now_local_override
func now_local() -> int:
	if now_local_override >= 0:
		return now_local_override
	return Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())


## 전화 아이콘 (급송 벨이 없을 때) → 큰 화면 튜닝숍 [방문] 칸 + 요일 고르는 창 (남은 요일만)
func _open_call() -> void:
	var days := Visitor.pick_days(state, now_local())
	if days.is_empty():
		return
	open_building("tuning")
	panel.show_tab(panel.Tab.VISIT)
	call_dialog.open(Visitor.week_who(state), days)


## 요일 고르는 창 → Visitor.pick_day (고르면 못 바꿈) → 창 닫음·저장·알림 "○요일에 뵙겠습니다"
func _on_day_picked(day: int) -> void:
	if not Visitor.pick_day(state, day, now_local()):
		return
	call_dialog.visible = false
	_save()
	town.notify(tr("CALL_REPLY") % [_npc_name(Visitor.week_who(state)), Fmt.day_name(day)])
	panel.refresh(balance, state)


## [방문] 칸 전화번호부 [전화] → Visitor.recall: 되면 오늘 방문 (저장 + NPC 창), 안 되면 거절 멘트
func _on_recall(id: String) -> void:
	if not Visitor.recall(state, balance, id, now_local(), rng):
		panel.visit.show_refused(id)
		return
	_save()
	_open_letter()


## 전체 화면 / 창 모드 고름 → 창 바꾸기·저장은 screen_mode.gd. 실제로 바뀐 값을 다시 표시
func _on_style_picked(style: ScreenMode.FullStyle) -> void:
	screen.set_full_style(style)
	settings.show_style(screen.full_style)


# ---------------- 강화 · 스페어 ----------------

## 강화 버튼: 뜸 → 굴리기(enhance.gd) → 결과 연출 → 저장
## 굴리기는 뜸이 끝난 뒤에 한다 (뜸 동안 꺼도 돈이 안 빠짐). 오늘 보험에 가입했으면 보험료·막기는 계산 쪽이 알아서
func _on_enhance_pressed() -> void:
	var i := panel.truck   # 누른 순간 고른 트럭 (뜸 동안 탭을 바꿔도 이 트럭에)
	if enhancing or rolling or Enhance.block_reason(state, balance, i) != Enhance.Block.NONE:
		return
	enhancing = true
	var star := state.truck(i).star
	var danger := Enhance.needs_spare(balance, star) and not Economy.insured_at(balance, star, state)
	panel.begin_suspense()
	var wait := (Feel.SUSPENSE_DANGER if danger else Feel.SUSPENSE_SAFE) * suspense_scale
	if danger:
		town.trucks[i].shake(wait, Feel.ENGINE_SHAKE_PX)   # 트럭 자기 좌표라 동네가 커지면 같이 커짐
	await get_tree().create_timer(wait, true, false, true).timeout   # 배속과 상관없이 진짜 시간

	i = mini(i, state.trucks.size() - 1)   # 뜸 동안 F3(처음부터)이면 트럭이 줄어듦
	var t := state.truck(i)   # 뜸 동안 F3(처음부터)이면 상태가 바뀌어서 다시 읽음
	var star_before := t.star
	var r := Enhance.try_enhance(state, balance, i, rng)
	panel.end_suspense()
	var fx := panel.ui_scale()   # 흔들림 세기: 차고 크기에 맞춰
	match r["result"]:
		Enhance.Result.SUCCESS:
			# 명장 "2단계" 보너스로 두 단계 올랐으면 "+2!"
			panel.show_result(tr("RESULT_DOUBLE" if r["double"] else "RESULT_SUCCESS") % [star_before, t.star], Feel.COLOR_SUCCESS)
			panel.celebrate()
			if i == TRUCK:   # 구석 줄 "+N"은 내 트럭 단계
				town.pop_star()
			town.trucks[i].flash(Feel.FLASH_DURATION)
			town.trucks[i].boost(Feel.BOOST_DURATION)
		Enhance.Result.FAIL when r["insured"]:   # 퍼짐이 떴지만 보험이 막음 (단계 그대로, 스페어 안 씀)
			panel.show_result(tr("RESULT_INSURED") % t.star, Feel.COLOR_INSURED)
		Enhance.Result.FAIL:
			panel.show_result(tr("RESULT_FAIL"), Feel.COLOR_FAIL)
			_shake(func(o): _panel_shake = o, Feel.FAIL_SHAKE_PX * fx, Feel.FAIL_SHAKE_DURATION)
		Enhance.Result.DESTROY:
			# 스페어 엔진을 자동으로 써서 내려감 (보통 +15, 고급 스페어·복구 보험이면 +17). 트럭은 계속 달림
			var note := tr("RESULT_DESTROY_NOTE") % [r["drop_to"], state.spares]
			if r["premium"]:
				note = tr("RESULT_DESTROY_PREMIUM") % [r["drop_to"], state.premium_spares]
			elif r["drop_to"] > balance.broken_drop_to:   # 복구 보험 날 (보통 스페어를 쓰고도 덜 내려감)
				note = tr("RESULT_DESTROY_RECOVERY") % [r["drop_to"], state.spares]
			panel.show_result(tr("RESULT_DESTROY"), Feel.COLOR_DANGER, Feel.DESTROY_TEXT_SIZE, note)
			town.trucks[i].smoke_burst(Feel.DESTROY_SMOKE_BURST)
			_shake(func(o): position = o, Feel.DESTROY_SHAKE_PX * fx, Feel.DESTROY_SHAKE_DURATION)
		Enhance.Result.BLOCKED:
			panel.clear_result()
	Quest.check(state, balance)   # 다음 할 일이 바로 반응하게 (알림은 다음 프레임에 동네로)
	_save()   # 기획서 15.5: 강화 버튼 직후 저장
	panel.refresh(balance, state)
	enhancing = false


## 흔들기: seconds 동안 px 세기로 시작해 0으로 줄어드는 떨림을 setter에 넣는다 (진짜 시간)
func _shake(setter: Callable, px: float, seconds: float) -> void:
	var jitter := func(t: float) -> void:
		setter.call(Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * px * (1.0 - t))
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_method(jitter, 0.0, 1.0, seconds)
	tw.tween_callback(func(): setter.call(Vector2.ZERO))


## [고급 스페어 쓰기] 켜기/끄기 → state.use_premium (퍼질 때 고급을 먼저 쓸지는 계산 쪽) → 저장
func _on_premium_toggled(on: bool) -> void:
	state.use_premium = on
	_save()


## 스페어 엔진 구매 (언제든, 돈이 있으면)
func _on_spare_pressed() -> void:
	if state.buy_spare(balance):
		panel.show_spare_bought(tr("RESULT_SPARE_BOUGHT") % state.spares)
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


# ---------------- 세팅 돌리기 ----------------

## [돌리기]: 짧은 뜸 → 굴리기(setting.gd) → 예전 것 / 새 것 고르는 화면 → 저장
## 굴리기는 뜸이 끝난 뒤에 한다 (뜸 동안 꺼도 돈이 안 빠짐)
func _on_roll_pressed(part: String) -> void:
	var i := panel.truck   # 누른 순간 고른 트럭
	if enhancing or rolling or Setting.block_reason(state, balance, i, part) != Setting.Block.NONE:
		return
	rolling = true
	panel.setting.begin_suspense()
	await get_tree().create_timer(Feel.SETTING_SUSPENSE * suspense_scale, true, false, true).timeout   # 진짜 시간

	i = mini(i, state.trucks.size() - 1)   # 뜸 동안 F3(처음부터)이면 트럭이 줄어듦
	var before: int = state.truck(i).part(part)["grade"]
	var r := Setting.try_roll(state, balance, i, part, rng)
	panel.setting.end_suspense()
	if r["ok"]:
		var after: int = state.truck(i).part(part)["pending"]["grade"]
		panel.setting.show_roll_result(part, before, after, r["pity"])
		if r["grade_up"]:
			var c: Color = Feel.SETTING_GRADE_COLORS[after]
			c.a = Feel.SETTING_FLASH_ALPHA
			panel.flash(c, Feel.SETTING_FLASH_DURATION)
		Quest.check(state, balance)
		_save()   # 돌린 직후 저장 (고르기 전에 꺼도 다음에 고름)
	panel.refresh(balance, state)
	rolling = false


## 예전 것 / 새 것 고르기 → 저장
func _on_choose_pressed(part: String, take_new: bool) -> void:
	var i := panel.truck
	if rolling or state.truck(i).part(part)["pending"] == null:
		return
	Setting.choose(state, i, part, take_new)
	panel.setting.show_choice(take_new)
	Quest.check(state, balance)   # 새 것을 고르면 등급이 바뀜 (세팅 등급 할 일)
	_save()   # 고른 직후 저장
	panel.refresh(balance, state)


# ---------------- 기사·물류센터 ----------------

## 물류센터 [창업] 두 번째 누름 → Company.found (돈이 모자라면 그대로) → 다음 할 일 바로 확인 → 저장. 알림은 agency_founded 이벤트로
func _on_found_pressed() -> void:
	if Company.found(balance, state):
		panel.driver.show_founded()
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


## 창고 확장 / 야간 배송팀 [올리기] → Depot.upgrade → 다음 할 일 바로 확인 → 저장
func _on_upgrade_pressed(kind: String) -> void:
	if Depot.upgrade(balance, state, kind):
		Quest.check(state, balance)
		panel.driver.show_bought(kind)
		_save()   # 산 직후 저장
	panel.refresh(balance, state)


## 물류센터 업그레이드 [값] → Upgrade.buy (개인 기사·돈·레벨은 계산 쪽이 봄) → 알림 → 저장
func _on_center_upgrade_pressed(id: String) -> void:
	if Upgrade.buy(balance, state, id):
		panel.driver.show_upgraded(id)
		town.notify(tr("NOTICE_UPGRADE") % [tr("UPGRADE_" + id.to_upper()), Upgrade.level(state, id)])
		_save()
	panel.refresh(balance, state)


## 튜닝숍 [랩핑] [값] → Wrap.buy (보상용·가진 것·돈 모자람이면 그대로) → 저장
func _on_wrap_buy_pressed(id: String) -> void:
	if Wrap.buy(balance, state, id):
		_save()
	panel.refresh(balance, state)


## [입히기] / [벗기기] ("") → 고른 트럭(튜닝숍 트럭 탭)에 Wrap.wear → 저장. 띠 트럭은 다음 프레임 _advance_truck이 바꿈
func _on_wrap_wear_pressed(id: String) -> void:
	if Wrap.wear(state, panel.truck, id):
		_save()
	panel.refresh(balance, state)


## 사무실 [보조 트럭 사기] → Company.buy_helper (돈이 모자라거나 다 샀으면 그대로) → 다음 할 일 바로 확인 → 저장.
## 띠의 트럭은 다음 프레임 set_truck_count가 늘림
func _on_helper_buy_pressed() -> void:
	if Company.buy_helper(balance, state):
		panel.office.refresh(balance, state)   # 새 줄을 만든 뒤 커지게
		panel.office.show_bought(Company.helper_count(state))
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


## 사무실 [시내] / [장거리] → set_route (못 고르면 그대로. 다음 바퀴부터 적용은 계산 쪽) → 저장
func _on_route_pressed(i: int, id: String) -> void:
	if Trip.set_route(balance, state, i, id):
		_save()
	panel.refresh(balance, state)


## 능력치 [+] → Ability.add (포인트 없거나 최대면 그대로) → 찍은 직후 저장
func _on_ability_pressed(id: String) -> void:
	if Ability.add(balance, state, id):
		panel.driver.show_added(id)
		_save()
	panel.refresh(balance, state)


## [초기화] 두 번째 누름 → 전부 0 (포인트는 돌려받음) → 저장
func _on_ability_reset() -> void:
	Ability.reset(state)
	_save()
	panel.refresh(balance, state)


## 고르다 만 부품이 있으면 차고를 [세팅] 칸 그 트럭·그 부품으로 열어 둔다 (껐다 켜도 고르는 화면이 다시 뜸)
func _open_pending_setting() -> void:
	for i in state.trucks.size():
		var t := state.truck(i)
		for part in Setting.part_ids(balance):
			if t.settings.has(part) and t.part(part)["pending"] != null:
				panel.show_tab(panel.Tab.SETTING)
				panel.pick_truck(i)
				panel.setting.select(part)
				return


# ---------------- 클릭 · 치트 키 ----------------

func _unhandled_input(event: InputEvent) -> void:
	if state == null:
		return
	var mouse := event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		_on_click(mouse.position)
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		town.set_hover(town.building_at(motion.position - town.global_position))
		return
	# 작은 화면 오른쪽 클릭 → 메뉴 (전체 화면 / 작게 / 끝내기). 누를 때 말고 뗄 때 띄운다
	# (누르자마자 띄우면 떼는 순간 마우스 밑 메뉴 항목이 눌릴 수 있음)
	if mouse != null and not mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT and not is_full():
		get_viewport().set_input_as_handled()
		screen.open_menu_at_mouse()
		return
	if not OS.is_debug_build():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_F1: _cheat_money()
		KEY_F2: _toggle_fast_time()
		KEY_F3: _cheat_reset()
		KEY_F4: _cheat_star_up()
		KEY_F5: _cheat_break()
		KEY_F6: _cheat_spare()
		_: return
	get_viewport().set_input_as_handled()


## 버튼·팝업 위 클릭은 그쪽이 먼저 가져가서 여기로 오지 않는다.
## 건물을 누르면 그 건물 화면 (작은 화면·큰 화면 둘 다). 길·트럭·집·글자는 눌러도 아무 일 없음 (기획서 15.3)
func _on_click(pos: Vector2) -> void:
	var id := town.building_at(pos - town.global_position)
	if id != "":
		open_building(id)
		get_viewport().set_input_as_handled()


## 큰 화면으로 바꾸고 그 건물 화면을 보여 준다 ("tuning" / "depot" / "car_center")
func open_building(id: String) -> void:
	if not hint_seen:   # 처음 말풍선은 건물·작은 버튼을 한 번 누르면 다시 안 뜸
		hint_seen = true
		ScreenMode.save_value(HINT_SECTION, HINT_KEY, true)
		town.set_hint(false)
	panel.show_building(id)
	screen.enter_full()


## F1: 돈 + 지금 단계 1시간치
func _cheat_money() -> void:
	var amount := int(Trip.hourly_income(balance, state, TRUCK))
	state.money += amount
	_last_cheat = tr("CHEAT_MONEY") % Fmt.money(amount)


## F2: 시간 60배속 켜기/끄기. 켜는 순간부터 "측정"을 새로 시작한다.
func _toggle_fast_time() -> void:
	if Engine.time_scale == 1.0:
		Engine.time_scale = Feel.CHEAT_TIME_SCALE
		_measuring = true
		_measure_seconds = 0.0
		_measure_earned = 0
		_measure_hourly = Trip.hourly_income(balance, state, TRUCK)
	else:
		Engine.time_scale = 1.0
		_measuring = false   # 측정 결과는 화면에 그대로 남겨 둔다


## F3: 저장 초기화 → 처음부터 (돈 0, +0, 스페어 0, 통계 0)
func _cheat_reset() -> void:
	Save.delete_file(save_path)
	state = GameState.new_game()
	earned_total = 0
	parcels_total = 0
	spares_found = 0
	panel.clear_result()
	panel.setting.clear_result()
	popup.visible = false
	_save()
	_last_cheat = tr("CHEAT_RESET")


## F4: 강화 단계 +1 (최대 단계까지)
func _cheat_star_up() -> void:
	var t := state.truck(TRUCK)
	t.star = mini(t.star + 1, balance.max_star)
	_last_cheat = "F4 +%d" % t.star


## F5: 강제로 퍼지게 하기 (스페어가 있으면 1개 씀. 통계에는 안 셈)
func _cheat_break() -> void:
	Enhance.force_destroy(state, balance, TRUCK)
	town.truck.smoke_burst(Feel.DESTROY_SMOKE_BURST)
	_last_cheat = tr("CHEAT_BREAK") % [state.truck(TRUCK).star, state.spares]


## F6: 스페어 엔진 +1
func _cheat_spare() -> void:
	state.spares += 1
	_last_cheat = tr("CHEAT_SPARE") % state.spares


func _update_debug_label() -> void:
	var text := tr("DEBUG_KEYS") % [
		Fmt.num(Feel.CHEAT_TIME_SCALE), tr("DEBUG_ON") if Engine.time_scale != 1.0 else tr("DEBUG_OFF")]
	if _last_cheat != "":
		text += "   ▶ " + _last_cheat
	if _measure_seconds > 0.0:
		var expected := _measure_hourly * _measure_seconds / 3600.0
		var ratio := _measure_earned / expected * 100.0 if expected > 0.0 else 0.0
		text += "   " + tr("DEBUG_MEASURE") % [
			Fmt.duration(_measure_seconds), Fmt.money(_measure_earned), Fmt.money(int(expected)), ratio]
	_debug_label.text = text


## balance.json이 틀렸을 때: 어디가 틀렸는지 보여주고 게임을 시작하지 않는다.
func _show_fatal(errors: PackedStringArray) -> void:
	for e in errors:
		push_error(e)
	var bg := ColorRect.new()
	bg.color = Feel.COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_color_override("font_color", Feel.COLOR_ERROR)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = tr("FATAL_BALANCE") + "\n" + "\n".join(errors)
	add_child(label)
	set_process(false)
