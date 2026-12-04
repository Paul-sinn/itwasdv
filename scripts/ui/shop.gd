## v10c 가게 틀 (UI_PLAN 5.0·5.1, 모든 가게 공통): 큰 화면 캔버스 480x270을 반으로.
##   왼쪽 240x270 = 가게 배경 + NPC (picture: 그림 캔버스. art/style/shop_<가게>.png·npc_<가게>_normal.png가 있으면 그림, 없으면 도형)
##                  + 왼쪽 아래 대화창 (dialog: 글자 층. 들어가면 랜덤 잡담 → 넘기면 용건 멘트. 강화·큐브 결과 한마디도 여기)
##   오른쪽 240x270 = 메뉴 판 (이 노드, 글자 층. 위 [설정]·[작게] 줄 아래부터): 트럭 고르기(2대 이상, 정비소·튜닝숍·랩핑샵)
##                  → 탭 줄 → 탭 이름 + 가진 돈 → 내용 (넘치면 판 안에서 세로 스크롤). 마지막 탭은 가게마다 기억
##   U9 들어가는 연출: 처음엔 화면 전체가 가게 (intro: 배경·NPC·대화창이 가운데, 양옆 어두운 바탕, 메뉴 판 숨김) → 잡담 →
##      Enter·Space·클릭 (main이 skip_talk) → 용건 멘트 + 메뉴 판이 튀어나오고 그림·대화창은 왼쪽 절반으로 미끄러짐. 움직임 줄이기면 바로
##   정비소 = [강화] [상점] (engine_tab.gd), 튜닝숍 = 부품 5개 탭 (setting_tab.gd), 랩핑샵 = 탭 없음 (wrap_tab.gd),
##   물류센터 = [퀘스트] [주간 목표] [업그레이드] [기사] (driver_tab.gd), 사무실 = [트럭·직원] [순위] [장부] (office_tab.gd)
##   이벤트 NPC (U2): 명장이 온 날은 정비소, 마술사가 온 날은 튜닝숍 왼쪽에 가게 NPC 옆 (GUEST_SHOPS). v11 U9: 그림(npc_<손님>_normal.png)이 있을 때만, 없으면 안 그림
##   U10 (UI_PLAN 6장): NPC 얼굴 기본 + 웃음 (npc_<이름>_laugh.png, 없으면 기본). 말풍선 기본 3개 → 웃음 1개, [웃음] 줄은 바로 웃음.
##      잡담은 여러 줄 묶음 (넘길 때마다 한 줄, 튜닝숍 처음엔 큐브 설명). NPC 몸 아래 끝 y=226, 카운터를 NPC 위에, 숨쉬기·튐·흔들림
##   v11 U34 정비소 처음: 잡담 대신 사장 설명 6줄 (GARAGE_INTRO, 숫자 줄은 main.gd가 json 값으로 = talk_args). 대화창에 [건너뛰기],
##      다 넘기거나 건너뛰면 settings.cfg에 봤다고 적음 (한 번만). 메뉴 판이 열린 뒤 대화창에 작은 [사장에게 다시 듣기] (replay_pressed)
## v11 U111 정비소·튜닝숍 판 = A18c 그림 (지금 장 시골·주택가·도시 묶음, PanelSkin): 테두리 9칸 늘림, 탭 켜짐·꺼짐, 내용 아래 고정 장식
##   (정비소 decor · 튜닝숍 decor_tuning), 정비소 [강화]는 줄마다 조각 (engine_tab). 그림 판이면 퍼질 단계 빨간 테두리 대신 퍼짐 칸 (빨강),
##   정비소 [강화]의 머리 줄 (탭 이름·돈)은 숨기고 돈은 정보판에. 그림이 없거나 다른 가게면 지금 평평한 판
## 배치는 rects() 순수 함수 (캔버스 정수배 k, 위 버튼 줄 높이 → 네모들). 보여주기만 한다. 버튼은 신호만 → main.gd → scripts/core
extends PanelContainer

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const Village = preload("res://scripts/ui/village.gd")
const EngineTab = preload("res://scripts/ui/engine_tab.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const DriverTab = preload("res://scripts/ui/driver_tab.gd")
const OfficeTab = preload("res://scripts/ui/office_tab.gd")
const WrapTab = preload("res://scripts/ui/wrap_tab.gd")
const PanelSkin = preload("res://scripts/ui/panel_skin.gd")

## 가게 id(마을 건물 id) → 그림 파일 이름 (art/style/shop_<이름>.png, npc_<이름>_normal.png) · 번역 키 꼬리 (SHOP_TALK_<이름>_n, SHOP_ASK_<이름>)
const ART_NAMES := Village.ART_NAMES
const NPC_NAMES := { "car_center": "NPC_CAR_CENTER", "tuning": "NPC_TUNING", "wrap": "NPC_WRAP", "depot": "NPC_DEPOT", "office": "NPC_OFFICE" }
## U10 NPC 그림 이름 (npc_<이름>_normal.png·_laugh.png). 사무실은 대리점 직원 (배경은 shop_office 그대로)
const NPC_ART_NAMES := { "car_center": "garage", "tuning": "tuning", "wrap": "wrap", "depot": "depot", "office": "agency" }
const TALK_COUNT := 3                         ## 가게마다 잡담 줄 수
const LAUGH_MARK := "TALK_LAUGH_MARK"         ## U10: 번역 글이 이 키의 글로 시작하면 웃는 얼굴 (표시는 안 보이고 말풍선 세기에도 안 넣음)
## U10 기능 해금 안내 (첫 사례): 튜닝숍에 처음 들어가면 잡담 대신 큐브 설명 묶음. 다 넘기면 settings.cfg에 봤다고 적음 [초안]
const CUBE_INTRO := ["SHOP_INTRO_SETTING_1", "SHOP_INTRO_SETTING_2", "SHOP_INTRO_SETTING_3", "SHOP_INTRO_SETTING_4"]
const INTRO_SECTION := "first_run"
const INTRO_KEY := "cube_intro_seen"
const GARAGE_INTRO := ["SHOP_INTRO_GARAGE_1", "SHOP_INTRO_GARAGE_2", "SHOP_INTRO_GARAGE_3", "SHOP_INTRO_GARAGE_4", "SHOP_INTRO_GARAGE_5", "SHOP_INTRO_GARAGE_6"]
const GARAGE_INTRO_KEY := "garage_intro_seen"
## 가게 → 탭 id (순서 = 탭 줄 순서 = 그 내용 파일의 Page 순서). 튜닝숍 탭은 부품 id (balance), 랩핑샵은 탭 없음
const TABS := { "car_center": ["enhance", "store"], "depot": ["quest", "weekly", "upgrade", "driver", "load", "box"], "office": ["trucks", "rank", "books"] }
const TAB_NAMES := { "enhance": "SHOP_TAB_ENHANCE", "store": "SHOP_TAB_STORE", "quest": "SHOP_TAB_QUEST", "weekly": "SHOP_TAB_WEEKLY",
		"upgrade": "SHOP_TAB_UPGRADE", "driver": "SHOP_TAB_DRIVER", "load": "SHOP_TAB_LOAD", "box": "SHOP_TAB_BOX", "trucks": "SHOP_TAB_TRUCKS", "rank": "SHOP_TAB_RANK", "books": "SHOP_TAB_BOOKS" }
const GUEST_SHOPS := Village.GUEST_SHOPS   ## 이벤트 NPC → 그날 서 있는 가게
const TRUCK_SHOPS := ["car_center", "tuning", "wrap"]   ## 탈것 고르기가 나오는 가게 (v11 U63: 위쪽 main.picker, 운전 화면과 같은 버튼)


## 가게 왼쪽 그림 (캔버스 480x270 좌표. 오른쪽 절반은 메뉴 판 뒤 바탕)
## U10 층: 배경 → 이벤트 NPC → 가게 NPC (몸 아래 끝 y=SHOP_NPC_FOOT_Y, 숨쉬기·튐·흔들림) → 카운터 (배경 아래 50칸을 한 번 더)
class Picture extends Node2D:
	var shop := "car_center"
	var art_dir := "res://art/style/"   ## 그림 폴더 (확인 스크립트가 없는 폴더로 바꾸면 도형)
	var bg: Texture2D    ## null = 도형
	var npc: Texture2D
	var npc_laugh: Texture2D   ## 웃는 얼굴 (npc_<이름>_laugh.png, 없으면 null → 기본 얼굴)
	var npc_at := Vector2.ZERO ## NPC 그림 왼쪽 위 (반응 움직임 빼고)
	var laugh := false         ## 지금 말풍선이 웃는 얼굴 차례 (shop._say가 정함)
	var guest := ""      ## 가게 NPC 옆에 서 있는 이벤트 NPC ("master" / "magician" / "")
	var guest_art: Texture2D   ## v11 U9 그 손님 그림 (npc_<손님>_normal.png). 없으면 null → 아무것도 안 그림 (도형 금지, 사용자 2026-11-20)
	var motion := Vector2.ZERO ## 지금 반응 움직임 (칸, 정수. 움직임 줄이기면 0)
	var layers: Array[String] = []   ## 이번 그림에 그린 층 순서 (확인용)
	var _clock := 0.0          ## 숨쉬기 시계 (dt를 더함)
	var _bounce := 0.0         ## 튐 남은 초
	var _shake := 0.0          ## 흔들림 남은 초

	func set_shop(id: String) -> void:
		shop = id
		bg = Truck.load_art(art_dir + "shop_%s.png" % ART_NAMES[id])
		npc = Truck.load_art(art_dir + "npc_%s_normal.png" % NPC_ART_NAMES[id])
		npc_laugh = Truck.load_art(art_dir + "npc_%s_laugh.png" % NPC_ART_NAMES[id])
		laugh = false
		var half := Feel.BIG_CANVAS.x / 2.0
		if npc != null:   # 캔버스 아래 끝이 아니라 몸 아래 끝 기준 (그림마다 아래 여백이 다름)
			npc_at = Vector2(floorf((half - npc.get_width()) / 2.0), Feel.SHOP_NPC_FOOT_Y - npc.get_image().get_used_rect().end.y)
		else:
			npc_at = Vector2(floorf((half - Feel.SHOP_NPC_SIZE.x) / 2.0), Feel.BIG_CANVAS.y - Feel.SHOP_NPC_SIZE.y)   # 도형은 바닥 가운데
		queue_redraw()

	## 지금 그릴 NPC 얼굴 (웃음 차례라도 웃는 그림이 없으면 기본)
	func face() -> Texture2D:
		return npc_laugh if laugh and npc_laugh != null else npc

	func set_laugh(on: bool) -> void:
		if laugh != on:
			laugh = on
			queue_redraw()

	## 강화 성공·구매: 통 튀어 오름 / 강화 실패: 좌우로 흔들림
	func bounce() -> void:
		_bounce = Feel.NPC_BOUNCE_SECONDS

	func shake() -> void:
		_shake = Feel.NPC_SHAKE_SECONDS

	func _process(dt: float) -> void:
		if not visible:   # 가게 밖 (작은 창·운전·마을)에선 안 셈
			return
		var m := Vector2.ZERO
		if not Prefs.get_value("ui/reduce_motion"):
			_clock = fmod(_clock + dt, Feel.NPC_BREATH_SECONDS)
			_bounce = maxf(_bounce - dt, 0.0)
			_shake = maxf(_shake - dt, 0.0)
			if _clock >= Feel.NPC_BREATH_SECONDS / 2.0:
				m.y = -Feel.NPC_BREATH_PX
			if _bounce > 0.0:
				m.y = -roundf(Feel.NPC_BOUNCE_PX * sin(PI * (1.0 - _bounce / Feel.NPC_BOUNCE_SECONDS)))
			if _shake > 0.0:
				var left := _shake / Feel.NPC_SHAKE_SECONDS
				m.x = roundf(Feel.NPC_SHAKE_PX * left * sin(TAU * Feel.NPC_SHAKE_TIMES * (1.0 - left)))
		if m != motion:
			motion = m
			queue_redraw()

	func set_guest(id: String) -> void:
		if guest != id:
			guest = id
			guest_art = Truck.load_art(art_dir + "npc_%s_normal.png" % id) if id != "" else null
			queue_redraw()

	func _draw() -> void:
		var half := Feel.BIG_CANVAS.x / 2.0
		var h := float(Feel.BIG_CANVAS.y)
		layers.clear()
		draw_rect(Rect2(-half, 0, half, h), Feel.COLOR_SHOP_BOARD_BACK)   # U9: 가운데로 밀려 있을 때 왼쪽 어두운 바탕 (position.x만큼)
		draw_rect(Rect2(half, 0, half, h), Feel.COLOR_SHOP_BOARD_BACK)
		if bg != null:
			draw_texture(bg, Vector2.ZERO)
		else:
			draw_rect(Rect2(0, 0, half, h), Village.BUILDING_COLORS[shop].darkened(Feel.SHOP_BG_DARKEN))
			draw_rect(Feel.SHOP_COUNTER, Feel.COLOR_SHOP_COUNTER)
		layers.append("bg")
		if guest_art != null:   # 가게 NPC 뒤 옆자리, 몸 아래 끝을 가게 NPC와 같은 줄에 (그림이 없으면 안 그림)
			draw_texture(guest_art, Vector2(Feel.SHOP_GUEST_X, Feel.SHOP_NPC_FOOT_Y - guest_art.get_image().get_used_rect().end.y))
			layers.append("guest")
		var at := npc_at + motion
		if npc != null:
			draw_texture(face(), at)
		else:
			draw_rect(Rect2(at, Feel.SHOP_NPC_SIZE), Feel.COLOR_SHOP_NPC)
			var f := Feel.SHOP_NPC_FACE
			draw_rect(Rect2(at + f.position, f.size), Feel.NPC_FACE_COLORS.get(shop, Feel.COLOR_SHOP_NPC))
		layers.append("npc")
		if bg != null:   # 카운터 뒤에 선 것처럼: 배경 아래 50칸을 NPC 위에 한 번 더
			draw_texture_rect_region(bg, Feel.SHOP_COUNTER, Feel.SHOP_COUNTER)
			layers.append("counter")


signal replay_pressed           ## U34 [사장에게 다시 듣기] (main.gd가 숫자 줄을 새로 넣고 show_building(.., true))

var picture := Picture.new()   ## 왼쪽 그림 (main.gd가 그림 캔버스에 넣음)
var talk_args := {}            ## U34 번역 키 → 그 줄 글을 돌려주는 Callable (숫자가 든 줄. 언어를 바꾸면 다시 부름)
var skip_button: Button        ## U34 [건너뛰기] (설명 묶음 중)
var replay_button: Button      ## U34 정비소 [사장에게 다시 듣기] (메뉴 판이 열린 뒤)
var dialog: PanelContainer     ## 왼쪽 아래 대화창 (main.gd가 글자 층에 넣음. 보임은 main._layout: 가게 화면이면 늘)
var intro := true              ## U9 잡담 중 (메뉴 판 숨김, 그림·대화창 가운데). main이 Enter·Space·클릭에 skip_talk
var building := "car_center"   ## 지금 가게 (마을 건물 id)
var truck := 0                 ## 고른 트럭 (0 = 내 트럭, v11 U63 main._pick_vehicle이 운전 화면과 같이). 강화·세팅·랩핑이 이 트럭에
var tab_buttons := {}          ## 탭 id → 탭 줄 버튼 (TABS의 id + 튜닝숍 부품 id)
var home := Vector2.ZERO       ## 흔들림 빼고 판 자리 (main 흔들기가 여기에 더함)
var board_size := Vector2.ZERO ## 판 크기 (rects()의 board. 내용이 잠깐 넓어져 커져도 refresh가 되돌림)
var engine: EngineTab          ## 정비소 [강화] [상점]
var setting: SettingTab        ## 튜닝숍 부품 탭
var driver: DriverTab          ## 물류센터
var office: OfficeTab          ## 사무실 (창업 뒤)
var wrap: WrapTab              ## 랩핑샵

var _last := {}                ## 가게 id → 마지막에 본 탭 id (튜닝숍은 setting.selected)
var _style: StyleBoxFlat
var _box: VBoxContainer
var _tab_rows := {}            ## 가게 id → 탭 줄 (탭이 있는 가게만)
var _header: HBoxContainer
var _tab_name: Label           ## 지금 탭 이름
var _money: Label              ## 가진 돈
var _scroll: ScrollContainer
var _flash: ColorRect
var _dialog_style: StyleBoxFlat
var _npc_name: Label
var _talk: Label               ## 잡담 → 용건 멘트 (결과가 뜨면 숨김)
var _result: Label             ## 강화·큐브 결과 한마디
var _result_note: Label        ## 결과 아래 작은 설명 ("스페어 엔진 1개 사용 → +15")
var _talk_key := ""            ## 지금 대화창 멘트 번역 키
var _lines: Array = []         ## U10 아직 안 보여 준 잡담 묶음 줄 (번역 키). 비어야 넘길 때 용건 멘트 + 메뉴 판
var _cube_intro := false       ## U10 지금 묶음이 큐브 설명 (다 넘기면 봤다고 적음)
var _garage_intro := false     ## U34 지금 묶음이 정비소 사장 설명
var _bubbles := 0              ## U10 이 가게에 들어온 뒤 말풍선 수 ([웃음] 줄 빼고). SHOP_LAUGH_EVERY번째마다 웃는 얼굴
var _open := 0.0               ## U9 0 = 잡담 화면 (가운데), 1 = 메뉴 판 열림 (왼쪽 절반). 그 사이 = 미끄러지는 중
var _open_tween: Tween
var _k := 1                    ## 캔버스 정수배 (layout)
var _dialog_rect := Rect2()    ## 대화창 자리 (창 좌표, 왼쪽 절반 기준·아래 끝 기준. 글이 길면 위로 커짐)
var _scale := 1.0
var _result_size := Feel.PANEL_TEXT_SIZE
var _font_sizes := {}
var skin := ""                 ## v11 U111 지금 판 그림 묶음 ("" = 평평한 판)
var _skin_key := "-"           ## U111 마지막에 씌운 묶음·가게·배수 (바뀔 때만 다시)
var decor: Texture2D           ## U111 판 아래 고정 장식 (그림 판일 때만. 테두리 안 PANEL_DECOR_INSET칸에 판이 직접 그림, 내용은 그 위까지)
var decor_on := true            ## U111 장식을 지금 그리나 (내용이 스크롤 없이 다 들어갈 때만, _fit_decor)
var _frame_pair := []          ## U111 [장식 없는 테두리, 장식 자리를 비운 테두리]


## 가게 배치 (캔버스 왼쪽 위 = 0,0, 창 픽셀). k = 캔버스 정수배, top = 위 버튼 줄 높이 ([설정]·[작게]와 안 겹치게 메뉴 판은 그 아래부터)
static func rects(k: int, top: float) -> Dictionary:
	var half := Feel.BIG_CANVAS.x / 2.0 * k
	var h := float(Feel.BIG_CANVAS.y * k)
	var pad := Feel.SHOP_PAD * k
	var dialog_h := Feel.SHOP_DIALOG_H * k
	return {
		"left": Rect2(0, 0, half, h),
		"right": Rect2(half, 0, half, h),
		"board": Rect2(half + pad, top, half - pad * 2.0, h - top - pad),
		"dialog": Rect2(pad, h - pad - dialog_h, half - pad * 2.0, dialog_h),
	}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP   # 판 위 클릭이 마을·운전 화면으로 안 새게
	_style = StyleBoxFlat.new()
	_style.bg_color = Feel.COLOR_PANEL_BG
	add_theme_stylebox_override("panel", _style)
	_box = VBoxContainer.new()
	add_child(_box)

	# 탭 줄 (가게마다 한 줄). 튜닝숍 줄의 부품 버튼은 처음 refresh 때 (부품 id가 balance에 있어서)
	for id: String in TABS.keys() + ["tuning"]:
		var row := HFlowContainer.new()
		_box.add_child(row)
		_tab_rows[id] = row
		if TABS.has(id):
			var group := ButtonGroup.new()
			for tab: String in TABS[id]:
				_add_tab(row, tab, group)
	_header = HBoxContainer.new()
	_box.add_child(_header)
	_tab_name = _label(_header, Feel.PANEL_TITLE_SIZE, Feel.COLOR_STAR)
	_tab_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_money = _label(_header, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_money.autowrap_mode = TextServer.AUTOWRAP_OFF
	_money.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box.add_child(_scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(content)
	engine = EngineTab.new()
	setting = SettingTab.new()
	driver = DriverTab.new()
	office = OfficeTab.new()
	wrap = WrapTab.new()
	for tab: Control in [engine, setting, driver, office, wrap]:
		content.add_child(tab)
	engine.to_store_pressed.connect(func(): show_tab("store"))
	setting.result_shown.connect(func(text: String, color: Color): show_result(text, color))

	# 성공 번쩍임 (판 위에 겹쳐 놓은 하얀 판, 평소엔 투명)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)

	dialog = PanelContainer.new()
	dialog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialog_style = StyleBoxFlat.new()
	_dialog_style.bg_color = Feel.COLOR_SHOP_DIALOG_BG
	_dialog_style.border_color = Feel.COLOR_PANEL_BORDER
	dialog.add_theme_stylebox_override("panel", _dialog_style)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog.add_child(words)
	_npc_name = _label(words, Feel.PANEL_SMALL_SIZE, Feel.COLOR_STAR)
	_talk = _label(words, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_result = _label(words, Feel.PANEL_TEXT_SIZE, Feel.COLOR_TEXT)
	_result_note = _label(words, Feel.PANEL_SMALL_SIZE, Feel.COLOR_TEXT)
	var row := HBoxContainer.new()   # U34 작은 버튼 줄 (오른쪽)
	row.alignment = BoxContainer.ALIGNMENT_END
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(row)
	skip_button = _small_button(row, "SHOP_INTRO_SKIP")
	skip_button.pressed.connect(skip_all)
	replay_button = _small_button(row, "SHOP_GARAGE_REPLAY")
	replay_button.pressed.connect(replay_pressed.emit)
	clear_result()
	show_building(building)
	set_ui_scale(_scale)


## 한 번만 넣는 글자 (언어를 바꾸면 main.gd가 다시 부름). 바뀌는 글자는 refresh가 매 프레임
func retranslate() -> void:
	for id: String in tab_buttons:
		tab_buttons[id].text = _tab_text(id)
	_npc_name.text = tr(NPC_NAMES[building])
	_talk.text = _line(_talk_key)[0]
	skip_button.text = tr("SHOP_INTRO_SKIP")
	replay_button.text = tr("SHOP_GARAGE_REPLAY")


func _tab_text(id: String) -> String:
	return tr(TAB_NAMES[id]) if TAB_NAMES.has(id) else setting.part_name(id)


## 크기 배수 (1 = v0 패널). 글자, 여백, 간격을 같이 키운다
func set_ui_scale(s: float) -> void:
	_scale = s
	if _box == null:
		return
	_style.set_content_margin_all(Feel.PANEL_PADDING * s)
	_dialog_style.set_content_margin_all(Feel.PANEL_PADDING * s * Feel.SHOP_DIALOG_PAD)
	_dialog_style.set_corner_radius_all(int(roundf(Feel.PANEL_RADIUS * s)))
	_dialog_style.set_border_width_all(_px(Feel.PANEL_BORDER))
	_box.add_theme_constant_override("separation", int(roundf(Feel.PANEL_GAP * s)))
	for row: HFlowContainer in _tab_rows.values():
		row.add_theme_constant_override("h_separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
		row.add_theme_constant_override("v_separation", int(roundf(Feel.PANEL_GAP_SMALL * s)))
	for c: Control in _font_sizes:
		c.add_theme_font_size_override("font_size", _px(_font_sizes[c]))
	_result.add_theme_font_size_override("font_size", _px(_result_size))
	for tab in [engine, setting, driver, office, wrap]:
		tab.set_ui_scale(s)


func ui_scale() -> float:
	return _scale


func _px(base: float) -> int:
	return maxi(1, int(roundf(base * _scale)))


## 판·대화창 자리 (main._layout). origin = 캔버스 왼쪽 위 (창 좌표)
func layout(origin: Vector2, k: int, top: float) -> void:
	var r := rects(k, top)
	var board: Rect2 = r["board"]
	home = origin + board.position
	position = home
	board_size = board.size
	size = board_size
	pivot_offset = board_size / 2.0   # 튀어나올 때 판 가운데에서 커짐
	_k = k
	_dialog_rect = Rect2(origin + r["dialog"].position, r["dialog"].size)
	_place_dialog()


## 대화창: 아래 끝은 그대로, 글이 길면 위로 커짐. 잡담 화면이면 그림과 같이 가운데로 밀림
func _place_dialog() -> void:
	dialog.size = Vector2(_dialog_rect.size.x, 0)
	var h := maxf(_dialog_rect.size.y, dialog.get_combined_minimum_size().y)
	dialog.size = Vector2(_dialog_rect.size.x, h)
	dialog.position = Vector2(_dialog_rect.position.x + _shift() * _k, _dialog_rect.end.y - h)


## 그림·대화창이 왼쪽 절반에서 오른쪽으로 밀린 만큼 (캔버스 px). 잡담 화면 = 왼쪽 절반이 캔버스 가운데에 오게
func _shift() -> float:
	return roundf((1.0 - _open) * Feel.BIG_CANVAS.x / 4.0)


## 열림 정도 (0 = 잡담 화면, 1 = 메뉴 판 열림): 판 크기·투명도, 그림·대화창 자리
func _set_open(v: float) -> void:
	_open = v
	scale = Vector2.ONE * lerpf(Feel.SHOP_OPEN_SCALE, 1.0, v)
	modulate.a = v
	picture.position.x = _shift()
	_place_dialog()


## 가게 들어가기 (마을 건물 id). U9: 잡담 화면부터 (메뉴 판 숨김, 마지막에 본 탭은 기억). 대화창은 랜덤 잡담
## U10: 튜닝숍에 처음이면 잡담 대신 큐브 설명 묶음 (한 줄씩 넘김). 말풍선 세기는 들어올 때마다 처음부터
## U34: 정비소에 처음이면 (또는 again = [사장에게 다시 듣기]) 사장 설명 묶음
func show_building(id: String, again := false) -> void:
	building = id
	picture.set_shop(id)
	_npc_name.text = tr(NPC_NAMES[id])
	_bubbles = 0
	clear_result()
	_cube_intro = id == "tuning" and ScreenMode.load_value(INTRO_SECTION, INTRO_KEY, false) != true
	_garage_intro = id == "car_center" and (again or ScreenMode.load_value(INTRO_SECTION, GARAGE_INTRO_KEY, false) != true)
	if _cube_intro or _garage_intro:
		_lines = (CUBE_INTRO if _cube_intro else GARAGE_INTRO).duplicate()
	else:
		_lines = ["SHOP_TALK_%s_%d" % [ART_NAMES[id].to_upper(), randi_range(1, TALK_COUNT)]]   # 연출용 난수 (결과와 상관없음)
	_say(_lines.pop_front())
	intro = true
	_show_small_buttons()
	visible = false
	if _open_tween != null:
		_open_tween.kill()
	_set_open(0.0)
	_show_page()


## U9 잡담 넘기기 (main: 잡담 중 Enter·Space·클릭): 용건 멘트 → 메뉴 판이 튀어나오고 그림·대화창은 왼쪽 절반으로. 움직임 줄이기면 바로
## U10: 묶음이 남았으면 다음 줄만
func skip_talk() -> void:
	if not intro:
		return
	if not _lines.is_empty():
		_say(_lines.pop_front())
		return
	if _cube_intro:
		_cube_intro = false
		ScreenMode.save_value(INTRO_SECTION, INTRO_KEY, true)
	if _garage_intro:
		_garage_intro = false
		ScreenMode.save_value(INTRO_SECTION, GARAGE_INTRO_KEY, true)
	intro = false
	visible = true
	_show_small_buttons()
	_say("SHOP_ASK_" + ART_NAMES[building].to_upper())
	_open_menu()


## v11 U42 운전 화면 "다음 강화" 줄로 들어옴: 들어올 때 잡담 한 줄은 대화창에 둔 채 메뉴 판을 바로 (잡담이 안 막음).
## 설명 묶음(튜닝숍 큐브·정비소 사장 처음)이면 아무것도 안 함 (한 줄씩 넘기는 지금 규칙 그대로)
func open_now() -> void:
	if not intro or _cube_intro or _garage_intro:
		return
	_lines.clear()
	intro = false
	visible = true
	_show_small_buttons()
	_open_menu()


## 메뉴 판이 튀어나오고 그림·대화창은 왼쪽 절반으로 (움직임 줄이기면 바로)
func _open_menu() -> void:
	if Prefs.get_value("ui/reduce_motion"):
		_set_open(1.0)
		return
	_open_tween = create_tween().set_ignore_time_scale(true)
	_open_tween.tween_method(_set_open, 0.0, 1.0, Feel.SHOP_OPEN_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## U34 [건너뛰기]: 남은 설명 줄을 버리고 바로 용건 멘트 + 메뉴 판 (봤다고 적음)
func skip_all() -> void:
	_lines.clear()
	skip_talk()


func _show_small_buttons() -> void:
	skip_button.visible = intro and (_cube_intro or _garage_intro)
	replay_button.visible = not intro and building == "car_center"


func _say(key: String) -> void:
	_talk_key = key
	var line := _line(key)
	_talk.text = line[0]
	_bubble(line[1])


## 번역 글 → [보이는 글, [웃음] 표시가 있었나]
func _line(key: String) -> Array:
	var text: String = talk_args[key].call() if talk_args.has(key) else tr(key)
	var mark := tr(LAUGH_MARK)
	return [text.trim_prefix(mark).strip_edges(), true] if text.begins_with(mark) else [text, false]


## 말풍선 하나 → 얼굴: [웃음] 줄은 바로 웃음 (세지 않음), 아니면 SHOP_LAUGH_EVERY번째마다 웃음. can_laugh 거짓이면 차례여도 기본 얼굴 (퍼짐 결과)
func _bubble(marked: bool, can_laugh := true) -> void:
	if not marked:
		_bubbles += 1
	picture.set_laugh(can_laugh and (marked or _bubbles % Feel.SHOP_LAUGH_EVERY == 0))


## 지금 가게의 탭 고르기 (TABS의 id, 튜닝숍은 부품 id)
func show_tab(id: String) -> void:
	_last[building] = id
	if building == "tuning":
		setting.select(id)
	_show_page()


## 지금 가게에서 보이는 탭 id ("" = 탭 줄 없는 가게. 처음엔 첫 탭)
func current_tab() -> String:
	if building == "tuning":
		return setting.selected
	return _last.get(building, TABS[building][0] if TABS.has(building) else "")


## 지금 탭의 내용을 보이게 (TABS 순서 = 내용 파일의 Page 순서)
func _show_page() -> void:
	var tab := current_tab()
	match building:
		"car_center": engine.show_page(TABS[building].find(tab))
		"depot": driver.show_page(TABS[building].find(tab))
		"office": office.show_page(TABS[building].find(tab))
	_show_parts()


## 트럭 고르기: 그 트럭의 강화·세팅·랩핑을 보여 줌 (지난 결과 줄은 지움)
func pick_truck(i: int) -> void:
	truck = i
	setting.truck = i
	clear_result()


func _show_parts() -> void:
	var tab := current_tab()
	for id: String in _tab_rows:
		_tab_rows[id].visible = id == building
	for id: String in tab_buttons:
		tab_buttons[id].set_pressed_no_signal(id == tab)
	engine.visible = building == "car_center"
	setting.visible = building == "tuning"
	driver.visible = building == "depot"
	office.visible = building == Village.OFFICE
	wrap.visible = building == "wrap"


## 강화나 돌리기 뜸 중 (이때는 강화·돌리기 버튼 둘 다 잠김)
func is_busy() -> bool:
	return engine.is_busy() or setting.is_busy()


# ---------------- 강화 연출 (main.gd가 부름) ----------------

func begin_suspense() -> void:
	engine.begin_suspense()
	clear_result()


func end_suspense() -> void:
	engine.end_suspense()


## 성공: 번쩍 + 제목 "+N" 커졌다 돌아옴 + NPC 튀어 오름
func celebrate() -> void:
	flash(Color(1, 1, 1, Feel.FLASH_ALPHA), Feel.FLASH_DURATION)
	engine.pop_title()
	picture.bounce()


## 메뉴 판이 color로 번쩍였다가 사라짐 (강화 성공 하양, 세팅 등급업은 등급 색). 움직임 줄이기면 안 함
func flash(color: Color, seconds: float) -> void:
	if Prefs.get_value("ui/reduce_motion"):
		return
	_flash.color = color
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(_flash, "color:a", 0.0, seconds)


## 방금 일어난 일을 대화창에 한 줄로 (+ 아래 작은 설명). font_size는 v0 패널 기준 (배수는 여기서 곱함).
## can_laugh 거짓 = 웃을 차례여도 기본 얼굴 (v11: 엔진이 퍼진 직후 사장이 웃으면 이상함)
func show_result(text: String, color: Color, font_size: int = Feel.PANEL_TEXT_SIZE, note := "", can_laugh := true) -> void:
	_result.text = text
	_result.add_theme_color_override("font_color", color)
	_result_size = font_size
	_result.add_theme_font_size_override("font_size", _px(font_size))
	_result.visible = text != ""
	if _result.visible:   # 결과 한마디도 말풍선 하나
		_bubble(false, can_laugh)
	_result_note.text = note
	_result_note.visible = note != ""
	_talk.visible = not _result.visible
	_place_dialog()


func clear_result() -> void:
	show_result("", Feel.COLOR_TEXT)


func show_spare_bought(text: String) -> void:
	engine.show_spare_bought(text)


# ---------------- 보여 주기 ----------------

## 상태에 맞게 글자와 버튼을 고친다 (열려 있는 동안 매 프레임)
func refresh(b: Balance, s: GameState) -> void:
	if setting.part_buttons.is_empty():
		_build_tuning_tabs(b)
	_refresh_trucks(s)
	var guest := Visitor.today(s)
	picture.set_guest(guest if GUEST_SHOPS.get(guest, "") == building else "")
	_money.text = Fmt.money(s.money)
	var tab := current_tab()
	_tab_name.text = _tab_text(tab) if tab != "" else tr(Village.BUILDING_NAMES[building])
	if engine.visible:
		engine.refresh(b, s, truck, setting.is_busy())
	if setting.visible:
		setting.refresh(b, s, engine.is_busy())
	if driver.visible:
		driver.refresh(b, s)
	if office.visible:
		office.refresh(b, s)
	if wrap.visible:
		wrap.refresh(b, s, truck)
	_skin(PanelSkin.region(b, s) if building in Feel.PANEL_SKIN_SHOPS else "")   # v11 U111
	_fit_decor()
	_header.visible = not (skin != "" and engine.visible and engine.page == EngineTab.Page.ENHANCE)
	# 퍼질 수 있는 단계면 빨간 테두리 (정비소 [강화]를 볼 때만. 세팅하다가 놀라지 않게). U111 그림 판은 퍼짐 칸이 대신
	var danger := engine.visible and engine.danger and engine.page == EngineTab.Page.ENHANCE
	danger = danger and skin == ""
	_style.border_color = Feel.COLOR_DANGER if danger else Feel.COLOR_PANEL_BORDER
	_style.set_border_width_all(_px(Feel.PANEL_BORDER_DANGER if danger else Feel.PANEL_BORDER))
	if size != board_size:   # 글자가 큰 배율에서 넓어진 내용 때문에 커진 채로 남지 않게 (컨테이너는 스스로 안 줄어듦)
		size = board_size
	_place_dialog()


## v11 U111 판 그림 묶음 region ("" = 평평한 판)을 테두리·탭·아래 장식·정비소 [강화]에. 묶음·가게·배수가 바뀔 때만
func _skin(region: String) -> void:
	var frame := PanelSkin.box(region, "frame_9", _k) if region != "" else null
	skin = region if frame != null else ""
	var key := "%s/%s/%d" % [skin, building, _k]
	if key == _skin_key:
		return
	_skin_key = key
	engine.set_skin(skin, _k)
	decor = PanelSkin.tex(skin, "decor_tuning" if building == "tuning" else "decor", _k) if skin != "" else null
	_frame_pair = [frame, frame]
	if frame != null and decor != null:
		_frame_pair[1] = frame.duplicate()
		_frame_pair[1].content_margin_bottom = decor.get_height() + (Feel.PANEL_DECOR_INSET + Feel.PANEL_DECOR_GAP) * _k
	add_theme_stylebox_override("panel", _frame_pair[int(decor_on)] if frame != null else _style)
	queue_redraw()
	for btn: Button in tab_buttons.values():
		for st: String in ["normal", "hover", "disabled", "pressed", "hover_pressed", "focus"]:
			var piece := "tab_on" if st.contains("pressed") else "tab_off"
			var sb := PanelSkin.box(skin, piece, _k) if skin != "" and st != "focus" else null
			if skin == "":
				btn.remove_theme_stylebox_override(st)
			else:
				btn.add_theme_stylebox_override(st, sb if sb != null else StyleBoxEmpty.new())
		for c: String in ["font_color", "font_hover_color"]:
			if skin == "":
				btn.remove_theme_color_override(c)
			else:
				btn.add_theme_color_override(c, Feel.COLOR_PANEL_TAB_OFF)
		for c: String in ["font_pressed_color", "font_hover_pressed_color"]:
			btn.add_theme_color_override(c, Feel.COLOR_PANEL_TAB_ON if skin != "" else Feel.COLOR_STAR)


## U111 아래 장식은 내용이 스크롤 없이 다 들어갈 때만. 넘치면 장식 자리를 내용에 줌 (튜닝숍 960 [돌리기], 보험사 날 + 돈 모자람 등).
## 재는 칸 = 지금 스크롤 칸 + 장식이 먹은 높이라 켬·끔이 서로 번갈아 바뀌지 않음 (스크롤 막대로 좁아져 길어진 글은 다음 프레임에 다시 잼)
func _fit_decor() -> void:
	if decor == null or _frame_pair[0] == null:
		return
	var extra: float = _frame_pair[1].content_margin_bottom - _frame_pair[0].content_margin_bottom
	var room := _scroll.size.y + (extra if decor_on else 0.0)
	var on: bool = _scroll.get_child(0).get_combined_minimum_size().y + extra <= room
	if on != decor_on:
		decor_on = on
		add_theme_stylebox_override("panel", _frame_pair[int(on)])
		queue_redraw()


func _draw() -> void:
	if decor != null and decor_on:   # v11 U111 아래 장식 (A18c 자리: 테두리 바깥 끝에서 PANEL_DECOR_INSET칸 안, 가운데)
		draw_texture(decor, Vector2(floorf((size.x - decor.get_width()) / 2.0), size.y - decor.get_height() - Feel.PANEL_DECOR_INSET * _k))


## 튜닝숍 탭 줄: 부품 5개 (setting.part_buttons. 잠김·눌림은 setting.refresh가 정함)
func _build_tuning_tabs(b: Balance) -> void:
	var group := ButtonGroup.new()
	for id: String in Setting.part_ids(b):
		setting.part_buttons[id] = _add_tab(_tab_rows["tuning"], id, group)


func _add_tab(row: Container, id: String, group: ButtonGroup) -> Button:
	var btn := _toggle(row, _tab_text(id), group)
	btn.pressed.connect(func(): show_tab(id))
	tab_buttons[id] = btn
	return btn


## 고른 트럭이 없어지면 (F3 처음부터) 내 트럭. 고르는 버튼은 v11 U63 위쪽 main.picker
func _refresh_trucks(s: GameState) -> void:
	if truck >= s.trucks.size():
		pick_truck(0)


## 한 줄에서 하나만 눌린 채로 있는 버튼 (탭 줄)
func _toggle(parent: Node, text: String, group: ButtonGroup) -> Button:
	var b := Button.new()
	b.text = text
	_font_sizes[b] = Feel.SETTING_TAB_SIZE
	b.add_theme_font_size_override("font_size", _px(Feel.SETTING_TAB_SIZE))
	b.focus_mode = Control.FOCUS_NONE   # 스페이스/엔터로 실수로 눌리지 않게
	b.toggle_mode = true
	b.button_group = group
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_color_override("font_pressed_color", Feel.COLOR_STAR)
	b.add_theme_color_override("font_hover_pressed_color", Feel.COLOR_STAR)
	parent.add_child(b)
	return b


func _small_button(parent: Node, key: String) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.focus_mode = Control.FOCUS_NONE   # Enter·Space는 대화 넘기기 (main)
	b.visible = false
	_font_sizes[b] = Feel.PANEL_SMALL_SIZE
	parent.add_child(b)
	return b


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	_font_sizes[l] = font_size
	l.add_theme_font_size_override("font_size", _px(font_size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 긴 줄(영어 등)은 판 폭 안에서 줄바꿈
	parent.add_child(l)
	return l
