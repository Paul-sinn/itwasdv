## v10c 마을 + 가게 틀 완료 기준 (docs/PROTOTYPE_V10C.md "화면 없는 확인"). 진짜 게임 화면(main.tscn)에 진짜 클릭·키를 넣는다.
## ① 가게 5개: 왼쪽 240·오른쪽 240 (Shop.rects 순수 함수 + 실제 자리), 탭 줄이 지시서 표와 같음
## ② 흐름: 운전 → 마을 → 가게 5개 각각 → 모든 탭 → [뒤로] → [작게], 그동안 돈이 오름
## ③ 강화·스페어 사기·큐브 돌리기·랩핑 입히기·능력치 찍기·업그레이드 사기·보조 트럭 사기가 새 틀 버튼으로 같은 결과 (U25 노선 스위치는 지움)
## ④ 2배·3배·5배에서 모든 가게·모든 탭의 메뉴 판·대화창이 캔버스 안 (판 안 스크롤은 허용), 위 버튼과 안 겹침
## ⑤ 그림 파일: 가게 배경·NPC·마을 건물마다 파일이 있으면 그림, 없으면 도형. 그림 폴더를 가리면 전부 도형
## ⑥ (U9) 가게 5곳 × Enter·Space·클릭: 처음엔 메뉴 판 없음·대화창만 (그림·대화창 가운데) → 용건 멘트 + 메뉴 판, 그림·대화창은 왼쪽 절반으로 미끄러짐.
##    넘기기 전엔 탭 자리를 눌러도 탭이 안 바뀜 (그 클릭은 잡담 넘기기)
## ⑦ 명장 날 정비소·마술사 날 튜닝숍에 이벤트 NPC가 서 있음 (마을 테두리도 그 건물)
## ⑧ 전화 아이콘 → 전화번호부 창 (예전 튜닝숍 [방문] 칸), 새 명함 "!"는 전화 아이콘에 (작은 창에도), 열면 꺼짐
## ⑨ 트럭 2대 이상이면 정비소·튜닝숍·랩핑샵 판 맨 위에 트럭 고르기 (1대·물류센터·사무실은 없음)
## ⑩ 그림 층(캔버스 SubViewport)에 글자·버튼 0 (가게 5개)
## ⑪ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## ⑫ (U3) 마을 2배·3배·5배 (사무실 포함): 누르는 자리 = 그림에서 투명 여백을 뺀 네모, 캔버스 안, 누르는 자리끼리·위 버튼·구석 줄과 안 겹침,
##    간판은 캔버스 안·어느 그림과도·서로 안 겹침, 처음 말풍선 꼬리 끝 = 그 건물 그림 위 가운데·말풍선은 그림과 안 겹침, 그림을 가려도 같은 자리
## ⑬ (U6 QA 메모) Esc: 겹친 창(돌아왔을 때 요약·NPC 대화·요일 고르기·전화번호부·설정)이 열려 있으면 위 창부터 하나씩 닫고, 없을 때만 한 단계 뒤로
## U7 (진짜 창 스크린샷에서): ⑭ 마을 배경 그림(village_bg.png)이 있으면 그림 480x270, 없으면 도형 (그림 폴더를 가리면 도형)
## ⑮ 마을 2·3·5배: 건물 바닥이 배경 풀밭(VILLAGE_GRASS) 안, 간판도 풀밭 안 (아래 길은 비움), 간판에 어두운 바탕,
##    간판·처음 말풍선이 알림 줄과 안 겹침
## ⑯ 가게 5곳: 왼쪽 위 줄(강화 단계·돈·레벨)·디버그 줄 숨김, 운전·마을은 왼쪽 위 줄 그대로
## ⑰ 가게 5곳: 알림 줄은 왼쪽 가게 그림 위쪽에 반투명 어두운 바탕 ([뒤로] 줄 아래, 왼쪽 절반 안). 운전·마을은 바탕 없음
## U9: ⑱ 잡담 중에도 Esc·[뒤로] = 마을, 움직임 줄이기면 넘기자마자 제자리
## ⑲ 큐브 고르는 화면: 박스 두 개 (왼쪽 예전·오른쪽 새, 글자 버튼 없음), 박스 클릭으로 고르기, 고르는 중에도 [돌리기] 켜짐
## ⑳ 고르지 않고 10번 다시 돌리기: 왼쪽 그대로·오른쪽만 새 결과, 돈·천장 카운터·결과가 "왼쪽 박스 고르고 돌리기" 10번과 같음 (같은 난수)
## U10: ㉑ 사무실 NPC = npc_agency_normal ㉒ 웃음 그림 있는 가게는 말풍선 4번째 웃는 얼굴 ㉓ [웃음] 줄 = 바로 웃음, 표시 안 보임
## ㉔ 튜닝숍 처음 큐브 설명 묶음 한 줄씩 (Enter·Space·클릭), 끝난 뒤에만 메뉴 판, 두 번째엔 잡담 ㉕㉖ NPC 몸 아래 끝 y=226, 카운터가 NPC 위 층
## ㉔b (v11 U34) 정비소 처음: 사장 설명 6줄 한 줄씩 ([건너뛰기] 보임, 판 숨김), 4번째 줄 숫자 = json (+퍼지기 시작 단계 → +내려가는 단계),
##    6번째 줄 = 첫 강화 비용 (돈이 모자라면 "돈이 모이면 다시 와"), 끝 → 용건 + 메뉴 판 + 봤다고 저장 + [사장에게 다시 듣기], 두 번째엔 잡담,
##    [사장에게 다시 듣기] 진짜 클릭 → 처음부터 (돈이 충분하면 6번째 "지금 바로 해 볼래?"), [건너뛰기] 진짜 클릭 → 바로 메뉴 판, 대화창이 캔버스 안
## ㉗ 숨쉬기·튐·흔들림, 움직임 줄이기면 0 ㉘ 길가 거리별 그림 (배율 → 100·50·25, 진짜 props 파일로 먼 나무·집·덤불, 레일은 원본, 가리면 원본) ㉙ 그림 층에 글자 0
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10c.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Wrap = preload("res://scripts/core/wrap.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const Shop = preload("res://scripts/ui/shop.gd")
const Village = preload("res://scripts/ui/village.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v10c.json"
const TEST_SETTINGS := "user://test_v10c_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)   ## 큰 화면 (3배)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }   ## ④ 정수배 → 창 크기
const SHOPS := ["car_center", "tuning", "wrap", "depot", "office"]
const RICH := 100000000000
## 지시서 표: 가게 → 탭 (튜닝숍은 부품 5개 = balance 부품 id)
const WANT_TABS := { "car_center": ["강화", "상점"], "wrap": [], "depot": ["퀘스트", "주간 목표", "업그레이드", "기사", "짐 싣기", "보관함"], "office": ["트럭·직원", "순위", "장부"] }

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []   ## 지금 기준의 실패들


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	m = await _launch()

	await _rects_and_tabs()
	_report("① 가게 5개: 왼쪽 240·오른쪽 240 (2~5배), 탭 줄 = 지시서 표 (정비소 2·튜닝숍 부품 5·랩핑샵 없음·물류센터 6 (v11 U17 [짐 싣기]·U27 [보관함])·사무실 3)")
	await _flow()
	_report("② 운전 → 마을 → 가게 5개 → 모든 탭 → [뒤로] → [작게], 그동안 돈이 오름")
	await _same_results()
	_report("③ 강화·스페어·큐브·랩핑·능력치·업그레이드·보조 트럭이 새 틀 버튼으로 같은 결과")
	await _fits()
	_report("④ 2배·3배·5배: 모든 가게·모든 탭의 판·대화창이 캔버스 안·제자리, 위 버튼과 안 겹침")
	await _art_files()
	_report("⑤ 그림 파일이 있으면 그림, 없으면 도형 (가게 배경·NPC·마을 건물마다), 그림 폴더를 가리면 전부 도형")
	await _talk()
	_report("⑥ (U9) 가게 5곳 × Enter·Space·클릭: 처음엔 메뉴 판 없음·대화창만·가운데 → 용건 멘트 + 메뉴 판, 왼쪽 절반으로 미끄러짐, 그 전엔 탭이 안 눌림")
	await _guests()
	_report("⑦ 명장 날 정비소·마술사 날 튜닝숍에 이벤트 NPC (마을 테두리도 그 건물)")
	await _phone()
	_report("⑧ 전화 아이콘 → 전화번호부 창, 새 명함 '!'는 전화 아이콘 (작은 창에도), 열면 꺼짐")
	await _truck_picker()
	_report("⑨ 트럭 2대 이상이면 정비소·튜닝숍·랩핑샵에 트럭 고르기 (1대·물류센터·사무실은 없음)")
	await _canvas_text()
	_report("⑩ 가게 5개에서 그림 층(캔버스)에 글자·버튼 0")
	print("[참고] ⑪ 기존 확인(run_tests + check_*.gd)은 이 파일 밖에서 따로 돌림")
	await _village_layout()
	_report("⑫ 마을 2·3·5배 (사무실 포함): 누르는 자리 = 그림 네모(투명 여백 뺌)·캔버스 안·서로 안 겹침, 간판은 그림과 안 겹침, 말풍선 꼬리 = 그림 위, 그림 없어도 같은 자리")
	await _esc()
	_report("⑬ Esc: 겹친 창(요약·NPC 대화·요일 고르기·전화번호부·설정)이 있으면 위 창부터 하나씩 닫고 화면은 그대로, 없을 때만 한 단계 뒤로")
	_village_bg()
	_report("⑭ 마을 배경 그림(village_bg.png)이 있으면 그림 480x270, 없으면 도형 (그림 폴더를 가리면 도형)")
	await _village_grass()
	_report("⑮ 마을 2·3·5배: 건물 바닥·간판이 풀밭(y %s~%s) 안, 아래 길 비움, 간판 어두운 바탕, 간판·말풍선 ↔ 알림 줄 안 겹침" % [Feel.VILLAGE_GRASS.x, Feel.VILLAGE_GRASS.y])
	await _shop_hud()
	_report("⑯ 가게 5곳: 왼쪽 위 줄(강화 단계·돈·레벨)·디버그 줄 숨김, 운전·마을은 왼쪽 위 줄 보임")
	await _shop_notice()
	_report("⑰ 가게 5곳: 알림 줄에 반투명 어두운 바탕, [뒤로] 줄 아래·왼쪽 절반 안. 운전·마을은 바탕 없음")
	await _intro_back()
	_report("⑱ (U9) 잡담 중에도 Esc·[뒤로] → 마을, 움직임 줄이기면 넘기자마자 제자리")
	await _cube_boxes()
	_report("⑲ (U9) 큐브 고르는 화면: 박스 두 개 (왼쪽 예전·오른쪽 새, 글자 버튼 없음), 박스 클릭으로 고르기, 고르는 중에도 [돌리기] 켜짐")
	await _reroll_same()
	_report("⑳ (U9) 고르지 않고 10번 다시 돌리기: 왼쪽 그대로·오른쪽만 새 결과, 돈·천장 카운터·결과 = '왼쪽 박스 고르고 돌리기' 10번")
	await _agency_npc()
	_report("㉑ (U10) 사무실 NPC = npc_agency_normal 그림 (웃음 npc_agency_laugh), 배경은 shop_office 그대로")
	await _laugh_order()
	_report("㉒ (U10) 웃음 그림이 있는 정비소: 말풍선 기본 3개 → 4번째 웃는 얼굴 → 5번째 기본 (잡담·용건·강화 결과를 셈)")
	await _laugh_mark()
	_report("㉓ (U10) [웃음] 줄은 바로 웃는 얼굴, 글자에 표시가 안 보이고 말풍선 세기에 안 넣음")
	await _cube_intro()
	_report("㉔ (U10) 튜닝숍 처음: 큐브 설명 묶음을 Enter·Space·클릭으로 한 줄씩, 끝난 뒤에만 용건 + 메뉴 판 (넷째 줄 웃음 차례 = 웃는 그림 없는 가게는 기본), 두 번째엔 잡담")
	await _garage_intro()
	_report("㉔b (U34) 정비소 처음: 사장 설명 6줄 (숫자 = json, 돈에 따라 6번째 줄), 끝나면 판·저장·[사장에게 다시 듣기], 다시 듣기·[건너뛰기] 진짜 클릭")
	await _npc_place()
	_report("㉕㉖ (U10) 가게 5곳: NPC 몸 아래 끝 y=226·왼쪽 판 가운데 (그림 있는 곳), 카운터(배경 아래 50칸)가 NPC 위 층 (잡담 화면 가운데에서도), 배경 그림 없으면 카운터 안 그림")
	await _npc_motion()
	_report("㉗ (U10) NPC 숨쉬기(2초에 한 번 1칸)·튐(스페어 사기·강화 성공 2~3칸)·흔들림(강화 실패 좌우), 움직임 줄이기면 전부 0")
	await _prop_tiers()
	_report("㉘ (U10) 길가 거리별 그림: 배율 → 100·50·25, 진짜 props/<이름>_50·_25로 먼 나무·집·덤불을 그림 (레일은 원본), 파일을 가리면 원본")
	await _canvas_text()
	_report("㉙ (U10) 가게 5곳 그림 층(캔버스)에 글자·버튼 0 (웃는 얼굴·카운터 들어간 뒤)")

	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 작은 창으로 켬 (큰 화면이 되면 창 크기를 BIG_SIZE로: 화면 없는 실행은 창 크기가 안 바뀌어서 대신)
func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	main.drive_view = "back"   # v11: 이 확인은 뒤에서 보는 옛 운전 화면 (옆 화면은 check_v11)
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	return main


## 창업 (보조 트럭·사무실을 보려고. 창업 클릭은 check_v7a)
func _agency() -> void:
	var s: GameState = m.state
	if Company.stage(s) < GameState.AGENCY:
		s.money = Company.agency_price(m.balance) + RICH
		s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
		Company.found(m.balance, s)
	s.money = RICH
	await _frames(2)


# ---------------- ① ----------------

func _rects_and_tabs() -> void:
	for k: int in [2, 3, 4, 5]:
		var r := Shop.rects(k, 20.0 * k)
		var half := 240.0 * k
		var h := 270.0 * k
		_check(r["left"] == Rect2(0, 0, half, h) and r["right"] == Rect2(half, 0, half, h), "%d배: 왼쪽 %s 오른쪽 %s" % [k, r["left"], r["right"]])
		_check(r["right"].encloses(r["board"]) and r["left"].encloses(r["dialog"]), "%d배: 판 %s·대화창 %s가 제 절반 밖" % [k, r["board"], r["dialog"]])
	await _agency()
	var b = m.balance
	var p = m.panel
	for id: String in SHOPS:
		await Walk.open_building(self, m, id)
		var want: Array = WANT_TABS.get(id, [])
		if id == "tuning":
			want = Setting.part_ids(b).map(func(part): return p.setting.part_name(part))
		var got := _shown_tabs(p)
		_check(got == want, "%s 탭 줄 %s (기대 %s)" % [id, got, want])
		var k: int = m.canvas_scale
		var c: Rect2 = m.canvas_rect
		var left := Rect2(c.position, Vector2(240 * k, 270 * k))
		var right := Rect2(c.position + Vector2(240 * k, 0), Vector2(240 * k, 270 * k))
		_check(right.encloses(p.get_global_rect()) and left.encloses(p.dialog.get_global_rect()),
				"%s: 판 %s가 오른쪽 %s 밖이거나 대화창 %s가 왼쪽 %s 밖" % [id, p.get_global_rect(), right, p.dialog.get_global_rect(), left])
	print("    탭 줄: 정비소 %s · 튜닝숍 %s · 물류센터 %s · 사무실 %s" % [WANT_TABS["car_center"], _tabs_of("tuning"), WANT_TABS["depot"], WANT_TABS["office"]])


func _tabs_of(id: String) -> Array:
	return Setting.part_ids(m.balance).map(func(part): return m.panel.setting.part_name(part)) if id == "tuning" else WANT_TABS[id]


## 지금 보이는 탭 버튼 글자 (왼쪽부터)
func _shown_tabs(p) -> Array:
	var out := []
	for id: String in p.tab_buttons:
		var btn: Button = p.tab_buttons[id]
		if btn.is_visible_in_tree():
			out.append([btn.global_position.y, btn.global_position.x, btn.text])
	out.sort()
	return out.map(func(x): return x[2])


# ---------------- ② ----------------

func _flow() -> void:
	await Walk.to_small(self, m)
	Engine.time_scale = Feel.CHEAT_TIME_SCALE   # 게임 시간을 빨리 (돈이 오르는지 보려고. 클릭·화면은 진짜 시간)
	var money0: int = m.state.money
	var lap0 := Trip.lap_progress(m.balance, m.state, 0)
	Walk.tap_small(self, m)
	await _frames(3)
	_check(m.is_full() and m.view == m.View.DRIVE, "작은 창 누르기 → 큰 운전 화면이 아님")
	_click(m.to_village_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.view == m.View.VILLAGE, "[마을로 가기] → 마을이 아님")
	var seen := []
	for id: String in SHOPS:
		_click(m.village.building_rects()[id].get_center())
		await _frames(3)
		await Walk.skip_talk(self, m)   # U9 잡담 → 메뉴 판
		_check(m.view == m.View.SHOP and m.panel.building == id and m.panel.is_visible_in_tree(), "마을 %s → 가게가 아님 (%s)" % [id, m.panel.building])
		for tab: String in _tab_ids(id):
			_click(m.panel.tab_buttons[tab].get_global_rect().get_center())
			await _frames(2)
			_check(m.panel.current_tab() == tab and m.panel.tab_buttons[tab].button_pressed, "%s [%s] 눌렀는데 그 탭이 아님 (%s)" % [id, tab, m.panel.current_tab()])
			seen.append("%s/%s" % [id, tab])
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
		_check(m.view == m.View.VILLAGE and not m.panel.visible, "%s [뒤로] → 마을이 아님" % id)
	_click(m.small_button.get_global_rect().get_center())
	await _frames(3)
	Engine.time_scale = 1.0
	_check(not m.is_full(), "[작게] → 작은 창이 아님")
	_check(m.state.money > money0 or Trip.lap_progress(m.balance, m.state, 0) != lap0, "가게를 도는 동안 트럭이 안 달림 (돈 %d → %d)" % [money0, m.state.money])
	print("    누른 탭 %d개" % seen.size())


## 가게의 탭 id (튜닝숍은 열린 부품만)
func _tab_ids(id: String) -> Array:
	if id == "tuning":
		return Setting.part_ids(m.balance).filter(func(part): return Setting.unlocked(m.balance, m.state, 0, part))
	return Shop.TABS.get(id, [])


# ---------------- ③ ----------------

func _same_results() -> void:
	var b = m.balance
	var s: GameState = m.state
	var p = m.panel
	var t = s.truck(0)
	s.money = RICH
	m.suspense_scale = 0.05
	# 강화: [강화] 클릭 → 시도 +1, 결과 한마디는 대화창 (판 안 결과 줄 없음)
	await Walk.open_tab(self, m, "car_center", "enhance")
	var tries0: int = t.success_count + t.fail_count + t.destroy_count
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _until(func(): return not m.enhancing, 5.0)
	await _frames(2)
	_check(t.success_count + t.fail_count + t.destroy_count == tries0 + 1 and p._result.is_visible_in_tree() and p._result.text != "" and p.dialog.is_ancestor_of(p._result),
			"강화: 시도 %d → %d, 대화창 결과 '%s'" % [tries0, t.success_count + t.fail_count + t.destroy_count, p._result.text])
	# 스페어 사기
	await Walk.open_tab(self, m, "car_center", "store")
	var spares0 := s.spares
	var money0 := s.money
	_click(p.engine._spare_button.get_global_rect().get_center())
	await _frames(2)
	_check(s.spares == spares0 + 1 and s.money == money0 - Economy.spare_price(b), "스페어: %d → %d개, 돈 −%d" % [spares0, s.spares, money0 - s.money])
	# 큐브 돌리기: 튜닝숍 [적재함] → [돌리기] → 고르는 화면, 결과 한마디는 대화창 → [예전 것 쓰기]
	await Walk.open_tab(self, m, "tuning", "cargo_box")
	_click(p.setting.roll_button.get_global_rect().get_center())
	await _until(func(): return not m.rolling, 5.0)
	await _frames(2)
	var pending: bool = t.part("cargo_box")["pending"] != null
	_check(pending and p.setting._choose.is_visible_in_tree() and p._result.text == p.setting.result_text() and p._result.text != "",
			"큐브: 고르는 화면 %s, 대화창 '%s' / 결과 '%s'" % [pending, p._result.text, p.setting.result_text()])
	_click(p.setting.old_box.get_global_rect().get_center())
	await _frames(2)
	_check(t.part("cargo_box")["pending"] == null, "큐브: [예전 것 쓰기] 뒤에도 고르는 중")
	# 랩핑 입히기: 랩핑샵 줄무늬 [값] → [입히기]
	await Walk.open_building(self, m, "wrap")
	var w = p.wrap
	_click(w.buttons["stripe"].get_global_rect().get_center())
	await _frames(2)
	_click(w.buttons["stripe"].get_global_rect().get_center())
	await _frames(2)
	_check(Wrap.owned(s, "stripe") and t.wrap == "stripe", "랩핑: 가짐 %s, 입은 것 '%s'" % [Wrap.owned(s, "stripe"), t.wrap])
	# 능력치 찍기: 물류센터 [기사] [+]
	s.ability_points += 1   # 준비: 포인트 1
	await Walk.open_tab(self, m, "depot", "driver")
	var d = p.driver
	var first: String = Ability.ids(b)[0]
	var pts0 := Ability.points(s, first)
	_click(d.add_buttons[first].get_global_rect().get_center())
	await _frames(2)
	_check(Ability.points(s, first) == pts0 + 1, "능력치 %s: %d → %d" % [first, pts0, Ability.points(s, first)])
	# 업그레이드 사기: 물류센터 [업그레이드] 창고 확장 [올리기]
	await Walk.open_tab(self, m, "depot", "upgrade")
	var lv0 := Depot.level(s, "warehouse")
	var price := Depot.price(b, s, "warehouse")
	Engine.time_scale = 0.0   # 그동안 배달 돈이 들어오면 값과 안 맞음 (v11 U114 때 한 번 +2782)
	money0 = s.money
	_click(d.buy_buttons["warehouse"].get_global_rect().get_center())
	await _frames(2)
	Engine.time_scale = 1.0
	_check(Depot.level(s, "warehouse") == lv0 + 1 and s.money == money0 - price, "창고 확장: Lv.%d → %d, 돈 −%d (값 %d)" % [lv0, Depot.level(s, "warehouse"), money0 - s.money, price])
	# 보조 트럭 사기: 사무실 [트럭·직원]
	await _agency()
	await Walk.open_tab(self, m, "office", "trucks")
	var o = p.office
	var trucks0 := s.trucks.size()
	_click(o.buy_button.get_global_rect().get_center())
	await _frames(3)
	_check(s.trucks.size() == trucks0 + 1, "보조 트럭: %d → %d대" % [trucks0, s.trucks.size()])
	m.suspense_scale = 1.0


# ---------------- ④ ----------------

func _fits() -> void:
	await _agency()
	var p = m.panel
	await Walk.open_building(self, m, "car_center")
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(m.canvas_scale == k, "%s: 캔버스 %d배 (기대 %d)" % [SIZES[k], m.canvas_scale, k])
		var c: Rect2 = m.canvas_rect
		var r := Shop.rects(k, 0.0)
		var right := Rect2(c.position + r["right"].position, r["right"].size)
		var left := Rect2(c.position + r["left"].position, r["left"].size)
		for id: String in SHOPS:
			var tabs: Array = Shop.TABS.get(id, [""]) if id != "tuning" else Setting.part_ids(m.balance)
			for tab: String in tabs:
				m.open_building(id)
				await Walk.skip_talk(self, m)
				if tab != "":
					p.show_tab(tab)
				await _frames(3)
				var pr: Rect2 = p.get_global_rect()
				var dr: Rect2 = p.dialog.get_global_rect()
				var bad: bool = not right.encloses(pr) or not left.encloses(dr) or pr.size != p.board_size or pr.intersects(m.small_button.get_global_rect()) \
						or pr.intersects(m.settings_button.get_global_rect()) or dr.intersects(m.back_button.get_global_rect())
				_check(not bad, "%d배 %s [%s]: 판 %s (오른쪽 %s), 대화창 %s (왼쪽 %s)" % [k, id, tab, pr, right, dr, left])
	root.size = BIG_SIZE
	await _frames(3)


# ---------------- ⑤ ----------------

func _art_files() -> void:
	var pic = m.panel.picture
	var vpic = m.village.picture
	var drawn := []
	for id: String in SHOPS:
		pic.set_shop(id)
		var name: String = Village.ART_NAMES[id]
		var bg_file := ResourceLoader.exists("res://art/style/shop_%s.png" % name)
		var npc_file := ResourceLoader.exists("res://art/style/npc_%s_normal.png" % Shop.NPC_ART_NAMES[id])   # U10 사무실 = npc_agency
		var bld_file := ResourceLoader.exists("res://art/style/building_%s.png" % name)
		_check((pic.bg != null) == bg_file and (pic.npc != null) == npc_file and (vpic.arts.get(id) != null) == bld_file,
				"%s: 배경 그림 %s (파일 %s), NPC %s (파일 %s), 건물 %s (파일 %s)" % [id, pic.bg != null, bg_file, pic.npc != null, npc_file, vpic.arts.get(id) != null, bld_file])
		if pic.bg != null:
			_check(Vector2i(pic.bg.get_size()) == Vector2i(240, 270), "%s 배경 그림 크기 %s (240x270이어야 늘리지 않고 맞음)" % [id, pic.bg.get_size()])
		drawn.append("%s %s/%s/%s" % [name, "그림" if bg_file else "도형", "그림" if npc_file else "도형", "그림" if bld_file else "도형"])
	# 그림 폴더를 가리면 전부 도형
	pic.art_dir = "res://no_such_art/"
	vpic.art_dir = "res://no_such_art/"
	vpic.load_arts()
	var hidden_ok := true
	for id: String in SHOPS:
		pic.set_shop(id)
		hidden_ok = hidden_ok and pic.bg == null and pic.npc == null and vpic.arts.get(id) == null
		hidden_ok = hidden_ok and vpic.art_rect(id) == Feel.VILLAGE_SPOTS[id]   # 도형이면 건물 자리 그대로
	_check(hidden_ok, "그림 폴더를 가렸는데 그림이 남음")
	pic.art_dir = "res://art/style/"
	vpic.art_dir = "res://art/style/"
	vpic.load_arts()
	pic.set_shop(m.panel.building)
	print("    배경/NPC/건물: %s" % ", ".join(drawn))


# ---------------- ⑥ (U9) 가게 들어가는 연출 ----------------

const SKIP_INPUTS := ["Enter", "Space", "클릭"]


func _talk() -> void:
	await _agency()
	var p = m.panel
	var t = m.state.truck(0)
	var shown := []
	for id: String in SHOPS:
		var name: String = Village.ART_NAMES[id].to_upper()
		var talks := []
		for n in Shop.TALK_COUNT:
			talks.append(p._line("SHOP_TALK_%s_%d" % [name, n + 1])[0])   # U10 [웃음] 표시는 뺀 글
		for how: String in SKIP_INPUTS:
			await Walk.to_village(self, m)
			_click(m.village.building_rects()[id].get_center())
			await _frames(2)
			var c: Rect2 = m.canvas_rect
			var k: int = m.canvas_scale
			var dr: Rect2 = p.dialog.get_global_rect()
			var first: String = p._talk.text
			_check(m.view == m.View.SHOP and p.intro and not p.is_visible_in_tree() and p.dialog.is_visible_in_tree() and p._talk.is_visible_in_tree()
					and talks.has(first) and p.picture.position.x == 120.0 and absf(dr.get_center().x - c.get_center().x) <= 1.0,
					"%s %s 처음: 판 보임 %s, 대화창 '%s' (잡담 %s 중), 그림 x %s (기대 120), 대화창 가운데 x %s (캔버스 %s)" % [
					id, how, p.is_visible_in_tree(), first, talks, p.picture.position.x, dr.get_center().x, c.get_center().x])
			# 넘기기 전 탭 자리 클릭 = 잡담 넘기기만 (탭은 안 바뀜). 탭 없는 랩핑샵은 줄무늬 [입히기/벗기기] 자리
			var tab0: String = p.current_tab()
			var others: Array = _tab_ids(id).filter(func(x): return x != tab0)
			var spot: Vector2 = p.tab_buttons[others[0]].get_global_rect().get_center() if not others.is_empty() else p.wrap.buttons["stripe"].get_global_rect().get_center()
			var wrap0: String = t.wrap
			match how:
				"Enter": _key(KEY_ENTER)
				"Space": _key(KEY_SPACE)
				_: _click(spot)
			var opened_now: bool = not p.intro and p.is_visible_in_tree() and p._talk.text == tr("SHOP_ASK_" + name)
			p._open_tween.custom_step(Feel.SHOP_OPEN_SECONDS / 2.0)   # 움직임 가운데쯤 (진짜 시간 대신 반만 감음)
			var x_mid: float = p.picture.position.x
			var scale_mid: float = p.scale.x
			await create_timer(Feel.SHOP_OPEN_SECONDS, true, false, true).timeout   # 나머지는 진짜 시간
			await _frames(1)
			var left := Rect2(c.position, Vector2(240 * k, 270 * k))
			var right := Rect2(c.position + Vector2(240 * k, 0), Vector2(240 * k, 270 * k))
			var pr: Rect2 = p.get_global_rect()
			_check(opened_now and x_mid > 0.0 and x_mid < 120.0 and scale_mid > Feel.SHOP_OPEN_SCALE and scale_mid < 1.0
					and p.picture.position.x == 0.0 and p.scale == Vector2.ONE and p.modulate.a == 1.0 and pr.size == p.board_size
					and right.encloses(pr) and left.encloses(p.dialog.get_global_rect()) and p._talk.text == tr("SHOP_ASK_" + name),
					"%s %s 넘김: 바로 용건+판 %s, 가운데쯤 그림 x %s·판 크기 %s, 끝 그림 x %s·판 %s (오른쪽 %s)·크기 %s·투명 %s·대화창 %s (왼쪽 %s)" % [
					id, how, opened_now, x_mid, scale_mid, p.picture.position.x, pr, right, p.scale, p.modulate.a, p.dialog.get_global_rect(), left])
			_check(p.current_tab() == tab0 and t.wrap == wrap0, "%s %s: 넘기기 전 클릭이 탭·버튼을 누름 (탭 %s → %s, 랩핑 '%s' → '%s')" % [id, how, tab0, p.current_tab(), wrap0, t.wrap])
		shown.append("%s '%s'" % [id, tr("SHOP_ASK_" + name)])
	print("    용건 멘트: %s" % ", ".join(shown))


# ---------------- ⑦ ----------------

func _guests() -> void:
	var p = m.panel
	var v = m.village
	var now := int(Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 }))
	m.now_local_override = now
	for who: String in ["master", "magician"]:
		_visit(who, now)
		await _frames(3)
		_check(Visitor.today(m.state) == who, "준비: 오늘 손님이 %s가 아님 (%s)" % [who, Visitor.today(m.state)])
		var home: String = Village.GUEST_SHOPS[who]
		for id: String in ["car_center", "tuning"]:
			await Walk.open_building(self, m, id)
			await _frames(1)
			_check(p.picture.guest == (who if id == home else ""), "%s 날 %s 가게 왼쪽 손님 '%s'" % [who, id, p.picture.guest])
		await Walk.to_village(self, m)
		_check(v.guest == who and Village.GUEST_SHOPS[v.guest] == home, "%s 날 마을 테두리 손님 '%s'" % [who, v.guest])
	m.now_local_override = now + Visitor.SECONDS_PER_DAY   # 다음 날: 손님이 떠남
	await _frames(3)
	var village_gone: bool = v.guest == ""
	await Walk.open_building(self, m, "tuning")
	await _frames(1)
	_check(Visitor.today(m.state) == "" and village_gone and m.panel.picture.guest == "", "다음 날에도 손님이 남음 ('%s', 마을 '%s', 튜닝숍 '%s')" % [
			Visitor.today(m.state), v.guest, m.panel.picture.guest])
	print("    명장 → 정비소, 마술사 → 튜닝숍")


## 준비: 오늘(now) id가 오게 (이번 주 손님 = id, 고른 요일 = 오늘, 아직 방문 전) → 진짜 프레임으로 Visitor.tick
func _visit(id: String, now: int) -> void:
	var s = m.state
	s.master_unlocked = true
	s.visit_week = Master.week_index(now)
	s.visit_who = id
	s.visit_weekday = Master.weekday(now)
	s.visit_status = ""
	s.visitor_today = ""


# ---------------- ⑧ ----------------

func _phone() -> void:
	var town = m.town
	var phone: Control = town.rush_button
	var book = m.phone
	m.state.visit_cards = []
	m.npc_dialog.visible = false
	await Walk.to_small(self, m)
	await _frames(2)
	var small_none: bool = not phone.is_visible_in_tree()   # 작은 창: 벨·전화·새 명함이 없으면 아이콘 없음
	# 큰 운전 화면: 전화 아이콘 → 전화번호부 창
	Walk.tap_small(self, m)
	await _frames(3)
	var big_shown: bool = phone.is_visible_in_tree() and not phone.alert
	_click(phone.get_global_rect().get_center())
	await _frames(3)
	var opened: bool = book.is_visible_in_tree() and book.visit.is_visible_in_tree() and book.visit._book_title.text == "전화번호부" \
			and m.canvas_rect.encloses(book.get_global_rect()) and m.view == m.View.DRIVE
	_click(book.close_button.get_global_rect().get_center())
	await _frames(2)
	var closed: bool = not book.visible
	_check(small_none and big_shown and opened and closed, "작은 창 아이콘 없음 %s, 큰 화면 아이콘 %s, 누르면 전화번호부 %s (캔버스 안 %s), [닫기] %s" % [
			small_none, big_shown, opened, book.get_global_rect(), closed])
	# 새 명함 → 알림 + 전화 아이콘 "!" (작은 창에도) → 누르면 큰 화면 전화번호부 + 명함 줄, "!" 꺼짐
	m.state.visit_cards = ["magician"]
	m.state.add_event({ "type": "card", "who": "magician" })
	await _frames(2)
	await Walk.to_small(self, m)
	await _frames(2)
	var alert_small: bool = phone.is_visible_in_tree() and phone.alert and m.canvas_rect.encloses(phone.get_global_rect())
	_click(phone.get_global_rect().get_center())
	await _frames(4)
	var book_ok: bool = m.is_full() and book.is_visible_in_tree() and book.visit.call_buttons.has("magician") and book.visit.call_buttons["magician"].is_visible_in_tree()
	await _frames(1)
	var alert_off: bool = not phone.alert and not m.phone_alert
	_check(alert_small and book_ok and alert_off, "새 명함: 작은 창 전화 '!' %s → 누르면 큰 화면 전화번호부 마술사 [전화] %s, '!' 꺼짐 %s" % [alert_small, book_ok, alert_off])
	# 2배에서도 전화번호부 창이 캔버스 안 (명함 4장 = 가장 길 때)
	m.state.visit_cards = Visitor.IDS.duplicate()
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(4)
		_check(m.canvas_rect.encloses(book.get_global_rect()), "%d배 전화번호부 창 %s가 캔버스 %s 밖" % [k, book.get_global_rect(), m.canvas_rect])
	root.size = BIG_SIZE
	await _frames(2)
	book.visible = false
	# 튜닝숍에 [방문] 탭이 없음
	await Walk.open_building(self, m, "tuning")
	_check(not m.panel.tab_buttons.has("visit") and _shown_tabs(m.panel).size() == Setting.part_ids(m.balance).size(), "튜닝숍 탭 줄에 [방문]이 남음 %s" % [_shown_tabs(m.panel)])


# ---------------- ⑨ ----------------

func _truck_picker() -> void:
	var p = m.panel
	Save.delete_file(TEST_SAVE)
	root.remove_child(m)
	m.free()
	m = await _launch()
	p = m.panel
	await Walk.open_building(self, m, "car_center")
	var one_ok: bool = not m.picker.button.is_visible_in_tree()   # v11 U63 위쪽 탈것 고르기
	await _agency()
	m.state.money = RICH
	Company.buy_helper(m.balance, m.state)   # 준비: 2호차 (사는 클릭은 ③)
	await _frames(2)
	var shown := {}
	for id: String in SHOPS:
		await Walk.open_building(self, m, id)
		await _frames(1)
		shown[id] = m.picker.button.is_visible_in_tree() and m.picker.count() == 2
	var want := { "car_center": true, "tuning": true, "wrap": true, "depot": false, "office": false }
	_check(one_ok and shown == want, "1대: 트럭 고르기 없음 %s / 2대: %s (기대 %s)" % [one_ok, shown, want])
	# 2호차를 고르면 정비소 [강화]가 그 트럭
	await Walk.open_tab(self, m, "car_center", "enhance")
	m.state.truck(1).star = 3
	await Walk.pick_vehicle(self, m, 1)
	_check(p.truck == 1 and p.engine._title.text == tr("GARAGE_TITLE") % 3, "[2호차] → 강화 제목 '%s'" % p.engine._title.text)


# ---------------- ⑩ ----------------

func _canvas_text() -> void:
	for id: String in SHOPS:
		await Walk.open_building(self, m, id)
		var in_canvas: Array = m.stage.find_children("*", "Control", true, false)
		_check(in_canvas.is_empty(), "%s: 캔버스 안에 글자·버튼 %d개 %s" % [id, in_canvas.size(), in_canvas])
		var labels: Array = m.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree())
		_check(not labels.is_empty() and labels.all(func(l): return not m.stage.is_ancestor_of(l)), "%s: 보이는 글자가 없거나 캔버스 안" % id)


# ---------------- ⑫ ----------------

func _village_layout() -> void:
	await _agency()
	await Walk.to_village(self, m)
	var vil = m.village
	var vpic = vil.picture
	var used := {}   # 건물 id → 그림 파일에서 투명 아닌 네모 (그림 좌표). 파일이 없으면 없음
	for id: String in SHOPS:
		var path := "res://art/style/building_%s.png" % Village.ART_NAMES[id]
		if ResourceLoader.exists(path):
			used[id] = Rect2((load(path) as Texture2D).get_image().get_used_rect())
	_check(vil.building_rects().size() == SHOPS.size(), "사무실까지 5채가 아님: %s" % [vil.building_rects().keys()])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		var rects: Dictionary = vil.building_rects()
		var tops := [["[뒤로]", m.back_button.get_global_rect()], ["[설정]", m.settings_button.get_global_rect()],
				["[작게]", m.small_button.get_global_rect()], ["구석 줄", m.town._hud.get_global_rect()], ["전화 아이콘", m.town.rush_button.get_global_rect()]]
		for id: String in rects:
			var r: Rect2 = rects[id]
			if used.has(id):   # 그림이 놓인 자리 + 투명 아닌 네모 = 누르는 자리
				var want: Rect2 = vil.view_rect(Rect2(vpic.art_rect(id).position + used[id].position, used[id].size))
				_check(r == want, "%d배 %s 누르는 자리 %s ≠ 그림 네모 %s" % [k, id, r, want])
			_check(m.canvas_rect.encloses(r), "%d배 %s %s 캔버스 %s 밖" % [k, id, r, m.canvas_rect])
			var sign_r: Rect2 = vil._signs[id].get_global_rect()
			_check(m.canvas_rect.encloses(sign_r), "%d배 %s 간판 %s 캔버스 밖" % [k, id, sign_r])
			_check(sign_r.position.y >= r.end.y, "%d배 %s 간판 %s가 그림 %s 아래가 아님" % [k, id, sign_r, r])
			for t in tops:
				_check(not r.intersects(t[1]) and not sign_r.intersects(t[1]), "%d배 %s(간판 포함) ↔ %s" % [k, id, t[0]])
			for id2: String in rects:
				_check(not sign_r.intersects(rects[id2]), "%d배 %s 간판 ↔ %s 그림" % [k, id, id2])
				if id2 > id:
					_check(not r.intersects(rects[id2]), "%d배 %s ↔ %s 누르는 자리 겹침" % [k, id, id2])
					_check(not sign_r.intersects(vil._signs[id2].get_global_rect()), "%d배 %s ↔ %s 간판 겹침" % [k, id, id2])
		var hr: Rect2 = vil.hint.get_global_rect()
		var target: Rect2 = rects[Feel.HINT_BUILDING]
		var tip: Vector2 = vil.to_view(vil.hint_tip())
		_check(absf(tip.x - target.get_center().x) <= k and absf(tip.y - target.position.y) <= k and hr.end.y < tip.y
				and absf(hr.get_center().x - tip.x) <= 1.0, "%d배 말풍선 %s 꼬리 끝 %s ≠ %s 그림 위 가운데 %s" % [k, hr, tip, Feel.HINT_BUILDING, target])
		_check(m.canvas_rect.encloses(hr), "%d배 말풍선 %s 캔버스 밖" % [k, hr])
		for id: String in rects:
			_check(not hr.intersects(rects[id]), "%d배 말풍선 ↔ %s" % [k, id])
		for t in tops:
			_check(not hr.intersects(t[1]), "%d배 말풍선 ↔ %s" % [k, t[0]])
	# 그림이 없어도 같은 자리 (도형 = 건물 자리 = 지금 그림 네모)
	var with_art: Dictionary = vil.building_rects()
	vpic.art_dir = "res://no_such_art/"
	vpic.load_arts()
	_check(vil.building_rects() == with_art, "그림을 가리니 자리가 바뀜: %s → %s" % [with_art, vil.building_rects()])
	vpic.art_dir = "res://art/style/"
	vpic.load_arts()
	root.size = BIG_SIZE
	await _frames(3)
	print("    캔버스 자리: %s" % [Feel.VILLAGE_SPOTS])


# ---------------- 도우미 ----------------

func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _until(cond: Callable, max_seconds: float) -> void:
	var t := 0.0
	while not cond.call() and t < max_seconds:
		await process_frame
		t += 1.0 / 60.0


func _check(ok: bool, what: String) -> void:
	if not ok:
		_now.append(what)


## 한 기준을 끝냄: 그 안의 확인이 다 맞으면 [통과], 아니면 [실패] + 틀린 것들
func _report(name: String) -> void:
	checks += 1
	if _now.is_empty():
		print("[통과] " + name)
	else:
		fails += 1
		print("[실패] " + name)
		for f in _now:
			print("      - " + f)
	_now = []


# ---------------- ⑭⑮⑯⑰ U7 ----------------

const LONG_NOTICE := "시험 알림: 업적 달성! 첫 배달 · 장거리 노선이 열렸어요 · 경험치 +200"   ## 알림 줄이 가장 길 때 (확인용)


func _village_bg() -> void:
	var vpic = m.village.picture
	var path := "res://art/style/" + Village.BG_ART
	var file := ResourceLoader.exists(path)
	_check((vpic.bg != null) == file, "마을 배경 그림 %s, 파일 %s" % [vpic.bg != null, file])
	_check(vpic.bg == null or Vector2i(vpic.bg.get_size()) == Feel.BIG_CANVAS, "마을 배경 그림 크기 %s (480x270이어야 늘리지 않고 맞음)" % [vpic.bg.get_size() if vpic.bg else null])
	vpic.art_dir = "res://no_such_art/"
	vpic.load_arts()
	_check(vpic.bg == null, "그림 폴더를 가렸는데 마을 배경 그림이 남음")
	vpic.art_dir = "res://art/style/"
	vpic.load_arts()
	print("    마을 배경: %s" % ("그림" if vpic.bg != null else "도형"))


## 마을 2·3·5배: 건물 바닥·간판이 풀밭 안, 간판 바탕, 알림 줄이 떠 있을 때 간판·말풍선과 안 겹침
func _village_grass() -> void:
	await _agency()   # 사무실까지 5채
	await Walk.to_village(self, m)
	var vil = m.village
	var grass: Vector2 = Feel.VILLAGE_GRASS
	for id: String in vil.spots():
		var bottom: float = vil.picture.spot_rect(id).end.y
		_check(bottom >= grass.x and bottom <= grass.y, "%s 바닥 y %s가 풀밭 %s 밖" % [id, bottom, grass])
	var hint_was: bool = vil.hint.visible
	vil.set_hint(true)   # 처음 말풍선도 같이 봄
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		await _show_notice(LONG_NOTICE)
		var note: Rect2 = m.town._notice.get_global_rect()
		_check(m.town._notice.is_visible_in_tree() and m.canvas_rect.encloses(note), "%d배 마을 알림 줄 %s가 안 보이거나 캔버스 밖" % [k, note])
		var hr: Rect2 = vil.hint.get_global_rect()
		_check(not hr.intersects(note), "%d배 말풍선 %s ↔ 알림 줄 %s" % [k, hr, note])
		for id: String in vil.spots():
			var board: Label = vil._signs[id]
			var sr: Rect2 = board.get_global_rect()
			var bottom: float = (sr.end.y - m.canvas_rect.position.y) / k   # 캔버스 좌표
			_check(bottom <= grass.y + 1.0, "%d배 %s 간판 바닥 y %.1f가 풀밭 아래(인도·길)로 내려감" % [k, id, bottom])
			_check(not sr.intersects(note) and not sr.intersects(hr), "%d배 %s 간판 %s ↔ 알림 줄 / 말풍선" % [k, id, sr])
			var plate := board.get_theme_stylebox("normal") as StyleBoxFlat
			_check(plate != null and plate.bg_color.a >= 0.5 and plate.bg_color.get_luminance() < 0.2 and board.get_theme_constant("outline_size") > 0,
					"%d배 %s 간판에 어두운 바탕·테두리가 없음 (%s)" % [k, id, plate])
	vil.set_hint(hint_was)
	root.size = BIG_SIZE
	await _frames(3)


## 가게 안: 왼쪽 위 줄·디버그 줄 숨김, 나오면 다시 보임
func _shop_hud() -> void:
	var town = m.town
	for id: String in SHOPS:
		await Walk.open_building(self, m, id)
		_check(m.view == m.View.SHOP and not town._hud.is_visible_in_tree() and not town._money_label.is_visible_in_tree() and not town._star_label.is_visible_in_tree()
				and not town._level_label.is_visible_in_tree(), "%s: 가게인데 왼쪽 위 줄이 보임" % id)
		_check(not m._debug_label.visible, "%s: 가게인데 디버그 줄이 보임 (대화창과 겹침)" % id)
	await Walk.to_village(self, m)
	var village_ok: bool = town._hud.is_visible_in_tree() and town._money_label.is_visible_in_tree()
	_check(village_ok and m._debug_label.visible == OS.is_debug_build(), "마을로 나왔는데 왼쪽 위 줄 %s / 디버그 줄 %s" % [village_ok, m._debug_label.visible])
	_click(m.back_button.get_global_rect().get_center())   # 마을 [뒤로] → 운전
	await _frames(2)
	_check(m.view == m.View.DRIVE and town._hud.is_visible_in_tree() and town._star_label.is_visible_in_tree(), "운전 화면인데 왼쪽 위 줄이 안 보임")


## 가게 안 알림 줄: 반투명 어두운 바탕, [뒤로] 줄 아래, 왼쪽 절반 안. 운전·마을도 같은 바탕 (v11 U44, 전엔 없음)
func _shop_notice() -> void:
	var town = m.town
	for id: String in SHOPS:
		await Walk.open_building(self, m, id)
		await _show_notice(LONG_NOTICE)
		var note: Rect2 = town._notice.get_global_rect()
		var left := Rect2(m.canvas_rect.position, Vector2(m.canvas_rect.size.x / 2.0, m.canvas_rect.size.y))
		var bg := town._notice.get_theme_stylebox("normal") as StyleBoxFlat
		_check(town._notice.is_visible_in_tree() and left.encloses(note) and note.position.y >= m.back_button.get_global_rect().end.y
				and not note.intersects(m.back_button.get_global_rect()), "%s: 알림 줄 %s가 왼쪽 절반 %s 안·[뒤로] 아래가 아님" % [id, note, left])
		_check(bg != null and bg.bg_color.a > 0.3 and bg.bg_color.a < 1.0 and bg.bg_color.get_luminance() < 0.2, "%s: 알림 줄 바탕이 반투명 어두운 색이 아님 (%s)" % [id, bg])
	for where: String in ["village", "drive"]:
		if where == "village":
			await Walk.to_village(self, m)
		else:
			_click(m.back_button.get_global_rect().get_center())   # 마을 [뒤로] → 운전
			await _frames(2)
		_check(m.view == (m.View.VILLAGE if where == "village" else m.View.DRIVE), "%s로 못 감 (화면 %s)" % [where, m.view])
		await _show_notice(LONG_NOTICE)
		var wbg := town._notice.get_theme_stylebox("normal") as StyleBoxFlat
		_check(wbg != null and wbg.bg_color.a >= 0.75 and wbg.bg_color.get_luminance() < 0.2, "%s 알림 줄에 어두운 바탕(알파 0.75 이상)이 없음 (v11 U44) %s" % [where, wbg])
	await Walk.to_small(self, m)


## 알림 줄에 text를 바로 띄움 (앞 알림 차례를 비우고. 준비)
func _show_notice(text: String) -> void:
	var town = m.town
	town._notice_queue.clear()
	if town._busy():
		(town._notice.get_meta(&"tween") as Tween).kill()
	town.notify(text, true)
	await _frames(2)


# ---------------- ⑬ Esc (U6 QA 메모) ----------------

func _esc() -> void:
	await Walk.open_building(self, m, "car_center")
	_click(m.settings_button.get_global_rect().get_center())   # 진짜 [설정]
	await _frames(2)
	var shop_open: bool = m.settings.visible
	_key(KEY_ESCAPE)
	await _frames(2)
	_check(shop_open and not m.settings.visible and m.view == m.View.SHOP, "가게 + 설정: Esc가 설정만 닫아야 (열림 %s → 설정 %s, 화면 %s)" % [shop_open, m.settings.visible, m.view])
	# 마을 화면(가게 [뒤로])에 다섯 창을 겹쳐 띄움 (전화번호부·설정은 진짜 클릭, 요약·NPC 대화·요일 창은 준비로 바로 띄움)
	await Walk.open_phone(self, m)
	_click(m.settings_button.get_global_rect().get_center())
	await _frames(2)
	var view0: int = m.view
	var wins := { "요약": m.popup, "NPC 대화": m.npc_dialog, "요일 창": m.call_dialog, "전화번호부": m.phone, "설정": m.settings }
	m.popup.open("x", "")
	m.npc_dialog.visible = true   # 같은 프레임에 Esc (손님 없는 날이라 다음 _process가 닫기 전에)
	m.call_dialog.visible = true
	var all_open: bool = wins.values().all(func(w): return w.visible)
	var closed := []
	for k in wins.size():
		_key(KEY_ESCAPE)   # push_input은 바로 처리
		for name: String in wins:
			if not closed.has(name) and not wins[name].visible:
				closed.append(name)
	_check(all_open and closed == wins.keys() and m.view == view0 and m.is_full(),
			"Esc %d번: 닫힌 순서 %s (기대 %s, 처음 다 열림 %s), 화면 %s → %s, 큰 화면 %s" % [wins.size(), closed, wins.keys(), all_open, view0, m.view, m.is_full()])
	_key(KEY_ESCAPE)   # 겹친 창이 없으니 한 단계 뒤로: 마을 → 운전
	await _frames(2)
	var back_one: bool = view0 == m.View.VILLAGE and m.view == m.View.DRIVE and m.is_full()
	_key(KEY_ESCAPE)   # 운전 → 작은 창
	await _frames(3)
	_check(back_one and not m.is_full(), "겹친 창을 다 닫은 뒤 Esc: 마을 → 운전 %s, 다시 Esc → 작은 창 %s" % [back_one, not m.is_full()])


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e)


# ---------------- ⑱ (U9) 잡담 중 Esc·[뒤로], 움직임 줄이기 ----------------

func _intro_back() -> void:
	var p = m.panel
	await Walk.to_village(self, m)
	_click(m.village.building_rects()["tuning"].get_center())
	await _frames(2)
	var esc_intro: bool = p.intro and m.view == m.View.SHOP
	_key(KEY_ESCAPE)
	await _frames(2)
	_check(esc_intro and m.view == m.View.VILLAGE and not p.dialog.visible, "잡담 중 Esc: 잡담 %s → 화면 %s (마을이어야)" % [esc_intro, m.view])
	_click(m.village.building_rects()["tuning"].get_center())
	await _frames(2)
	var back_intro: bool = p.intro and m.view == m.View.SHOP
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	_check(back_intro and m.view == m.View.VILLAGE and not p.dialog.visible, "잡담 중 [뒤로]: 잡담 %s → 화면 %s (마을이어야)" % [back_intro, m.view])
	Prefs.set_value("ui/reduce_motion", true)   # 준비 (설정 창 클릭은 check_v10d)
	_click(m.village.building_rects()["depot"].get_center())
	await _frames(2)
	_key(KEY_ENTER)
	var instant: bool = not p.intro and p.is_visible_in_tree() and p.picture.position.x == 0.0 and p.scale == Vector2.ONE and p.modulate.a == 1.0
	Prefs.set_value("ui/reduce_motion", false)
	_check(instant, "움직임 줄이기: 넘긴 그 자리에서 그림 x %s·판 크기 %s·투명 %s (0·1·1이어야)" % [p.picture.position.x, p.scale, p.modulate.a])


# ---------------- ⑲⑳ (U9) 큐브 고르기 박스 ----------------

## 준비: 게임 시간을 멈춤 (배송 돈·난수가 안 끼게. 뜸은 진짜 시간), 할 일 보상 안 끼게, 적재함은 처음 상태
func _cube_ready() -> void:
	Engine.time_scale = 0.0
	m.suspense_scale = 0.05
	m.state.quest_index = Quest.count(m.balance)
	m.state.money = RICH
	m.state.truck(0).settings.erase("cargo_box")
	await Walk.open_tab(self, m, "tuning", "cargo_box")
	await Walk.pick_vehicle(self, m, 0)   # ⑨에서 고른 보조 트럭 → 내 트럭 (탈것 고르기가 안 보이면 그대로)


func _cube_done() -> void:
	Engine.time_scale = 1.0
	m.suspense_scale = 1.0


func _roll() -> void:
	_click(m.panel.setting.roll_button.get_global_rect().get_center())
	await _until(func(): return not m.rolling, 5.0)
	await _frames(2)


func _cube_boxes() -> void:
	await _cube_ready()
	var st = m.panel.setting
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	await _roll()
	var ob: Rect2 = st.old_box.get_global_rect()
	var nb: Rect2 = st.new_box.get_global_rect()
	var buttons: Array = st._choose.find_children("*", "Button", true, false)
	_check(cp["pending"] != null and st.old_box.is_visible_in_tree() and st.new_box.is_visible_in_tree() and ob.end.x <= nb.position.x
			and absf(ob.position.y - nb.position.y) < 1.0 and buttons.is_empty() and not st.roll_button.disabled and st.roll_button.is_visible_in_tree(),
			"돌린 뒤: 왼쪽 박스 %s, 오른쪽 박스 %s, 고르는 화면 안 글자 버튼 %d개, [돌리기] 꺼짐 %s" % [ob, nb, buttons.size(), st.roll_button.disabled])
	var pend: Dictionary = cp["pending"].duplicate(true)
	_click(nb.get_center())
	await _frames(2)
	_check(cp["pending"] == null and cp["grade"] == pend["grade"] and cp["lines"] == pend["lines"] and not st._choose.is_visible_in_tree(),
			"오른쪽 박스 클릭: 고르는 중 %s, 등급 %d·줄 %s (새 것 %s)" % [cp["pending"] != null, cp["grade"], cp["lines"], pend])
	await _roll()
	var grade0: int = cp["grade"]
	var lines0: Array = cp["lines"].duplicate()
	_click(st.old_box.get_global_rect().get_center())
	await _frames(2)
	_check(cp["pending"] == null and cp["grade"] == grade0 and cp["lines"] == lines0 and not st._choose.is_visible_in_tree(),
			"왼쪽 박스 클릭: 고르는 중 %s, 등급 %d·줄 %s (예전 %d %s)" % [cp["pending"] != null, cp["grade"], cp["lines"], grade0, lines0])
	_cube_done()


func _reroll_same() -> void:
	await _cube_ready()
	var b = m.balance
	var s: GameState = m.state
	var st = m.panel.setting
	var t = s.truck(0)
	var start: Dictionary = t.part("cargo_box").duplicate(true)
	var money0 := s.money
	# A: 한 번 돌리고, 고르지 않고 10번 더 [돌리기]
	m.rng.seed = 4242
	await _roll()
	var old_text := _box_text(st, true)
	var a_seq := []
	var a_bad := []
	for i in 10:
		var on: bool = not st.roll_button.disabled
		await _roll()
		var cur: Dictionary = t.part("cargo_box")
		var want: Array = _expect_text(st, b, cur["pending"]) if cur["pending"] != null else []
		if not on or cur["pending"] == null or cur["grade"] != start["grade"] or cur["lines"] != start["lines"] \
				or _box_text(st, true) != old_text or _box_text(st, false) != want:
			a_bad.append("%d번째: [돌리기] %s, 지금 %d %s, 왼쪽 %s (처음 %s), 오른쪽 %s (기대 %s)" % [
					i + 1, on, cur["grade"], cur["lines"], _box_text(st, true), old_text, _box_text(st, false), want])
		else:
			a_seq.append(cur["pending"].duplicate(true))
	var a := [money0 - s.money, t.part("cargo_box")["counters"].duplicate()]
	_check(a_bad.is_empty(), "고르지 않고 다시 돌리기: %s" % "; ".join(a_bad))
	# B: 같은 처음 상태·같은 난수로, 매번 왼쪽 박스(예전 것)를 누르고 [돌리기]
	t.settings["cargo_box"] = start.duplicate(true)
	s.money = money0
	m.rng.seed = 4242
	await _roll()
	var b_seq := []
	for i in 10:
		_click(st.old_box.get_global_rect().get_center())
		await _frames(2)
		await _roll()
		b_seq.append(t.part("cargo_box")["pending"].duplicate(true))
	var bb := [money0 - s.money, t.part("cargo_box")["counters"].duplicate()]
	_check(a == bb and a_seq == b_seq and a_seq.size() == 10, "돈·천장 카운터: 안 고름 %s / 왼쪽 고름 %s, 새 결과 10개 같음 %s" % [a, bb, a_seq == b_seq])
	print("    11번 돌리기: 쓴 돈 %s, 천장 카운터 %s (안 고름 = 왼쪽 고름)" % [a[0], a[1]])
	_cube_done()


## 고르는 박스 글자 (등급 + 보이는 줄). old = 왼쪽
func _box_text(st, old: bool) -> Array:
	var out := [(st._old_grade if old else st._new_grade).text]
	for l: Label in (st._old_lines if old else st._new_lines).get_children():
		if l.visible:
			out.append(l.text)
	return out


## 박스에 보여야 할 글자 (pending { grade, lines })
func _expect_text(st, b, pend: Dictionary) -> Array:
	var out := [st.grade_name(pend["grade"])]
	for line in pend["lines"]:   # v11 C11: 줄 = { option, grade }. U23: 끝에 실제 수익 (line_income이 0이 아니면)
		var text: String = st.line_text(b, Setting.line_option(line), Setting.line_grade(line, pend["grade"]))
		var v: float = Setting.line_income(b, st._s, st.truck, st.selected, line)
		out.append(text if v == 0.0 else text + " " + SettingTab.income_text(v))
	if pend["lines"].is_empty():
		out.append(tr("SETTING_NO_LINES"))
	return out


# ---------------- ㉑~㉘ (U10) NPC 얼굴·말풍선 순서·대사 묶음·놓는 자리·반응 움직임, 길가 거리별 그림 ----------------

## 마을에서 id 가게를 진짜 클릭으로 들어감 (잡담 화면). want가 맞을 때까지 [뒤로] → 다시 (잡담은 난수라서)
func _enter(id: String, want := func(): return true) -> bool:
	for i in 40:
		await Walk.to_village(self, m)
		_click(m.village.building_rects()[id].get_center())
		await _frames(2)
		if want.call():
			return true
	return false


## 지금 NPC 얼굴이 웃는 그림인가
func _laughing() -> bool:
	var pic = m.panel.picture
	return pic.npc_laugh != null and pic.face() == pic.npc_laugh


## 진짜 시간 seconds 동안 NPC 반응 움직임 (프레임마다)
func _motions(seconds: float) -> Array:
	var out := []
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
		out.append(m.panel.picture.motion)
	return out


## 강화 한 번 (진짜 클릭, 뜸 동안 게임 시간 멈춤). want >= 0이면 그 결과가 나오게 씨앗을 고름 (check_garage와 같은 방법)
func _enhance(want := -1) -> void:
	var p = m.panel
	Engine.time_scale = 0.0
	if want >= 0:
		var probe := RandomNumberGenerator.new()
		for sd in 100000:
			probe.seed = sd
			if Enhance.roll(m.balance, m.state.truck(0).star, probe) == want:
				m.rng.seed = sd
				break
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _until(func(): return not m.enhancing, 5.0)
	Engine.time_scale = 1.0
	await _frames(1)


## ㉑ 사무실 NPC = npc_agency_normal (+ 웃음 npc_agency_laugh), 배경은 shop_office 그대로
func _agency_npc() -> void:
	await _agency()
	await _enter("office")
	var pic = m.panel.picture
	var file := "res://art/style/npc_agency_normal.png"
	_check(ResourceLoader.exists(file) and pic.npc != null and pic.npc.resource_path == file,
			"사무실 NPC 그림 %s (파일 %s 있음 %s)" % [pic.npc.resource_path if pic.npc != null else "도형", file, ResourceLoader.exists(file)])
	_check(pic.npc_laugh != null and pic.npc_laugh.resource_path == "res://art/style/npc_agency_laugh.png", "사무실 웃는 얼굴 그림이 안 읽힘")
	_check(Shop.NPC_ART_NAMES["office"] == "agency" and pic.bg != null and pic.bg.resource_path.ends_with("shop_office.png"),
			"사무실 배경은 shop_office 그대로여야: %s" % [pic.bg.resource_path if pic.bg != null else "도형"])


## ㉒ 정비소(웃음 그림 있음): 말풍선 1 잡담 → 2 용건 → 3·4·5 강화 결과 = 기본·기본·기본·웃음·기본
func _laugh_order() -> void:
	var p = m.panel
	var s: GameState = m.state
	s.money = RICH
	s.spares = 50
	s.truck(0).star = 10
	m.suspense_scale = 0.05
	var ok := await _enter("car_center", func(): return p._talk_key != "SHOP_TALK_GARAGE_3")   # [웃음] 줄이 아닌 잡담
	var faces := [_laughing()]
	_key(KEY_ENTER)
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(2)
	faces.append(_laughing())
	_click(p.tab_buttons["enhance"].get_global_rect().get_center())
	await _frames(2)
	var results := []
	for i in 3:
		await _enhance()
		results.append(p._result.text)
		faces.append(_laughing())
	_check(ok and faces == [false, false, false, true, false] and p.picture.npc_laugh != null,
			"정비소 말풍선 얼굴 (true = 웃음): %s (기대 기본·기본·기본·웃음·기본), 결과 %s" % [faces, results])
	print("    정비소 말풍선 1~5 웃음: %s" % [faces])


## ㉓ [웃음] 줄: 바로 웃는 얼굴, 글자에 표시가 안 보임, 세지 않음 (다음 용건 멘트 = 첫 말풍선 = 기본)
func _laugh_mark() -> void:
	var p = m.panel
	var ok := await _enter("car_center", func(): return p._talk_key == "SHOP_TALK_GARAGE_3")
	var raw := tr("SHOP_TALK_GARAGE_3")
	var mark := tr(Shop.LAUGH_MARK)
	var shown: String = p._talk.text
	var first := _laughing()
	_key(KEY_ENTER)
	await _frames(2)
	_check(ok and raw.begins_with(mark) and first and not shown.contains(mark) and not shown.contains("[") and shown == raw.trim_prefix(mark).strip_edges()
			and p._bubbles == 1 and not _laughing(),
			"[웃음] 줄 (들어감 %s): 웃음 %s, 보이는 글 '%s' (번역 '%s'), 다음 말풍선 수 %d·웃음 %s (1·false여야)" % [ok, first, shown, raw, p._bubbles, _laughing()])
	print("    [웃음] 줄: '%s' → 보이는 글 '%s'" % [raw, shown])


## ㉔ 튜닝숍 처음: 큐브 설명 묶음을 Enter·Space·클릭·Enter로 한 줄씩, 끝난 뒤에만 용건 + 메뉴 판, 두 번째엔 잡담
func _cube_intro() -> void:
	var p = m.panel
	var pic = p.picture
	ScreenMode.save_value(Shop.INTRO_SECTION, Shop.INTRO_KEY, false)   # 준비: 처음 온 것처럼
	await _enter("tuning")
	var lines := []
	var steps_ok := true
	var inputs := ["Enter", "Space", "클릭", "Enter"]
	for i in Shop.CUBE_INTRO.size():
		var key: String = Shop.CUBE_INTRO[i]
		lines.append(p._talk.text)
		var want_face = (pic.npc_laugh if pic.npc_laugh != null else pic.npc) if i == 3 else pic.npc
		steps_ok = steps_ok and p.intro and not p.is_visible_in_tree() and p._talk_key == key and p._talk.text == tr(key) \
				and pic.laugh == (i == 3) and pic.face() == want_face
		match inputs[i % inputs.size()]:
			"Enter": _key(KEY_ENTER)
			"Space": _key(KEY_SPACE)
			_: _click(m.canvas_rect.get_center())
		await _frames(2)
	var seen = ScreenMode.load_value(Shop.INTRO_SECTION, Shop.INTRO_KEY, false)
	_check(steps_ok and Shop.CUBE_INTRO.size() >= 3 and not p.intro and p.is_visible_in_tree() and p._talk_key == "SHOP_ASK_TUNING" and seen == true,
			"묶음: 줄마다 맞음 %s (넷째 줄 웃음 차례, 웃는 그림 없으면 기본), 끝 → 잡담 %s·판 %s·멘트 %s·봤다 %s" % [steps_ok, p.intro, p.is_visible_in_tree(), p._talk_key, seen])
	await _enter("tuning")
	_check(p._talk_key.begins_with("SHOP_TALK_TUNING_"), "튜닝숍 두 번째: 잡담이어야 하는데 %s" % p._talk_key)
	print("    큐브 설명 묶음: %s" % [lines])


## ㉔b U34 정비소 처음 사장 설명
func _garage_intro() -> void:
	var p = m.panel
	var b = m.balance
	var s = m.state
	ScreenMode.save_value(Shop.INTRO_SECTION, Shop.GARAGE_INTRO_KEY, false)   # 준비: 처음 온 것처럼
	var money0: int = s.money
	s.truck(0).star = 0
	s.money = 0   # 준비: 첫 강화 돈이 모자람
	await _enter("car_center")
	var first := -1
	for star in b.max_star:
		if Enhance.needs_spare(b, star):
			first = star
			break
	var cost := Economy.enhance_cost(b, 0, s)
	var want := {
		"SHOP_INTRO_GARAGE_4": "다만 +%d부터는 엔진이 퍼질 수 있어. 퍼지면 +%d로 내려가." % [first, b.broken_drop_to],
		"SHOP_INTRO_GARAGE_6": "첫 강화는 %s야. 돈이 모이면 다시 와. 그동안 마을 구경이나 해." % Fmt.money(cost),
	}
	var steps_ok := true
	var bad := []
	for i in Shop.GARAGE_INTRO.size():
		var key: String = Shop.GARAGE_INTRO[i]
		var ok: bool = p.intro and not p.is_visible_in_tree() and p._talk_key == key and p._talk.text == want.get(key, tr(key)) \
				and p.skip_button.is_visible_in_tree() and not p.replay_button.visible and m.canvas_rect.encloses(p.dialog.get_global_rect())
		if not ok:
			bad.append("%d '%s'" % [i + 1, p._talk.text])
		steps_ok = steps_ok and ok
		_key(KEY_ENTER)
		await _frames(2)
	_finish_open()
	await _frames(2)
	var seen = ScreenMode.load_value(Shop.INTRO_SECTION, Shop.GARAGE_INTRO_KEY, false)
	_check(steps_ok and not p.intro and p.is_visible_in_tree() and p._talk_key == "SHOP_ASK_GARAGE" and seen == true and p.replay_button.is_visible_in_tree()
			and not p.skip_button.visible and p.replay_button.text == "사장에게 다시 듣기",
			"정비소 처음 묶음: 줄마다 %s (틀린 줄 %s), 끝 → 잡담 %s·판 %s·멘트 %s·봤다 %s·[다시 듣기] %s" % [steps_ok, bad, p.intro, p.is_visible_in_tree(), p._talk_key, seen,
			p.replay_button.is_visible_in_tree()])
	await _enter("car_center")
	_check(p._talk_key.begins_with("SHOP_TALK_GARAGE_"), "정비소 두 번째: 잡담이어야 하는데 %s" % p._talk_key)
	await Walk.skip_talk(self, m)
	s.money = cost   # 이제 첫 강화 돈이 있음
	_click(p.replay_button.get_global_rect().get_center())
	await _frames(2)
	_check(p.intro and p._talk_key == Shop.GARAGE_INTRO[0] and p.skip_button.is_visible_in_tree(), "[사장에게 다시 듣기] 뒤 %s '%s'" % [p.intro, p._talk_key])
	for i in Shop.GARAGE_INTRO.size() - 1:
		_key(KEY_ENTER)
		await _frames(1)
	var ready_text := "첫 강화는 %s야. 지금 바로 해 볼래?" % Fmt.money(cost)
	_check(p._talk_key == "SHOP_INTRO_GARAGE_6" and p._talk.text == ready_text, "돈이 있을 때 6번째 '%s' (기대 '%s')" % [p._talk.text, ready_text])
	await Walk.skip_talk(self, m)
	_click(p.replay_button.get_global_rect().get_center())
	await _frames(2)
	_key(KEY_ENTER)   # 2번째 줄에서
	await _frames(1)
	_click(p.skip_button.get_global_rect().get_center())
	await _frames(2)
	_finish_open()
	_check(not p.intro and p.is_visible_in_tree() and p._talk_key == "SHOP_ASK_GARAGE" and p.replay_button.is_visible_in_tree(),
			"[건너뛰기] 뒤 잡담 %s 판 %s 멘트 %s" % [p.intro, p.is_visible_in_tree(), p._talk_key])
	print("    정비소 설명 4·6번째: '%s' / '%s'" % [want["SHOP_INTRO_GARAGE_4"], want["SHOP_INTRO_GARAGE_6"]])
	s.money = money0


## 메뉴 판이 튀어나오는 움직임을 끝까지 (판 자리가 바로 제자리)
func _finish_open() -> void:
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)


## ㉕㉖ 가게 5곳: NPC 몸 아래 끝 y=226·가로 가운데 (그림 있는 곳), 카운터(배경 아래 50칸)가 NPC 위 층. 잡담 화면(가운데)에서도
func _npc_place() -> void:
	var pic = m.panel.picture
	var feet := []
	for id: String in SHOPS:
		await _enter(id)
		await _frames(1)
		var intro_layers: Array = pic.layers.duplicate()
		var intro_x: float = pic.position.x
		await Walk.skip_talk(self, m)
		await _frames(1)
		if pic.npc != null:
			var used: Rect2i = pic.npc.get_image().get_used_rect()
			var foot: float = pic.npc_at.y + used.end.y
			var mid: float = pic.npc_at.x + pic.npc.get_width() / 2.0
			_check(foot == Feel.SHOP_NPC_FOOT_Y and absf(mid - Feel.BIG_CANVAS.x / 4.0) <= 1.0, "%s NPC 몸 아래 끝 y %s (226), 가로 가운데 %s (120)" % [id, foot, mid])
			if pic.npc_laugh != null:
				_check(pic.npc_laugh.get_size() == pic.npc.get_size(), "%s 웃는 그림 크기가 기본과 다름" % id)
			feet.append("%s 캔버스 y %d·몸 끝 %d" % [id, pic.npc_at.y, foot])
		var want := ["bg", "npc", "counter"] if pic.bg != null else ["bg", "npc"]
		_check(pic.layers == want and intro_layers == want and intro_x == Feel.BIG_CANVAS.x / 4.0 and pic.position.x == 0.0,
				"%s 층 %s (잡담 화면 %s, x %s → %s), 기대 %s" % [id, pic.layers, intro_layers, intro_x, pic.position.x, want])
	_check(Feel.SHOP_COUNTER == Rect2(0, 220, 240, 50) and Feel.SHOP_NPC_FOOT_Y == Feel.SHOP_COUNTER.position.y + 6.0, "카운터 = 배경 y 220~270, 몸 끝 = 카운터 윗선 + 6")
	# 배경 그림이 없으면 카운터를 따로 안 그림 (도형 카운터는 배경 층에)
	pic.art_dir = "res://no_such_art/"
	pic.set_shop("car_center")
	await _frames(2)
	_check(pic.layers == ["bg", "npc"], "그림이 없을 때 층 %s" % [pic.layers])
	pic.art_dir = "res://art/style/"
	pic.set_shop(m.panel.building)
	print("    NPC 자리: %s" % ", ".join(feet))


## ㉗ 숨쉬기(2초에 한 번 1칸)·튐(스페어 사기·강화 성공)·흔들림(강화 실패), 움직임 줄이기면 전부 0
func _npc_motion() -> void:
	var p = m.panel
	var s: GameState = m.state
	s.money = RICH
	s.spares = 50
	s.truck(0).star = 10
	m.suspense_scale = 0.05
	await Walk.open_tab(self, m, "car_center", "store")
	var calm := await _motions(Feel.NPC_BREATH_SECONDS * 1.2)
	var ys := {}
	for v: Vector2 in calm:
		ys[v.y] = true
	_check(ys.has(0.0) and ys.has(-Feel.NPC_BREATH_PX) and ys.size() == 2 and calm.all(func(v): return v.x == 0.0),
			"숨쉬기: y 값 %s (0과 −1만), x 늘 0 %s" % [ys.keys(), calm.all(func(v): return v.x == 0.0)])
	_click(p.engine._spare_button.get_global_rect().get_center())
	var hop := await _motions(Feel.NPC_BOUNCE_SECONDS + 0.1)
	var top: float = hop.map(func(v): return v.y).min()
	_check(top <= -2.0 and top >= -Feel.NPC_BOUNCE_PX and hop.back().y >= -Feel.NPC_BREATH_PX, "스페어 사기 → 튐 가장 높이 %s칸 (2~3), 끝 %s" % [top, hop.back()])
	_click(p.tab_buttons["enhance"].get_global_rect().get_center())
	await _frames(2)
	await _enhance(Enhance.Result.SUCCESS)
	var win := await _motions(Feel.NPC_BOUNCE_SECONDS)
	var win_top: float = win.map(func(v): return v.y).min()
	_check(win_top <= -2.0, "강화 성공 → 튐 가장 높이 %s칸" % win_top)
	await _enhance(Enhance.Result.FAIL)
	var shake := await _motions(Feel.NPC_SHAKE_SECONDS + 0.1)
	var xs: Array = shake.map(func(v): return v.x)
	_check(xs.min() < 0.0 and xs.max() > 0.0 and absf(xs.min()) <= Feel.NPC_SHAKE_PX and xs.back() == 0.0, "강화 실패 → 좌우 흔들림 x %s~%s, 끝 %s" % [xs.min(), xs.max(), xs.back()])
	Prefs.set_value("ui/reduce_motion", true)   # 준비 (설정 창 클릭은 check_v10d)
	await Walk.open_tab(self, m, "car_center", "store")
	_click(p.engine._spare_button.get_global_rect().get_center())
	var still := await _motions(Feel.NPC_BREATH_SECONDS * 1.2)
	_click(p.tab_buttons["enhance"].get_global_rect().get_center())
	await _frames(2)
	await _enhance(Enhance.Result.FAIL)
	still.append_array(await _motions(Feel.NPC_SHAKE_SECONDS))
	Prefs.set_value("ui/reduce_motion", false)
	_check(still.all(func(v): return v == Vector2.ZERO), "움직임 줄이기: 숨쉬기·튐·흔들림이 0이어야 하는데 %s" % [still.filter(func(v): return v != Vector2.ZERO).slice(0, 5)])
	m.suspense_scale = 1.0


## ㉘ 길가 물건 거리별 그림: 배율 → 100·50·25 (순수 함수), 그 그림이 있으면 그것, 없으면 원본 (이어 그리는 레일은 원본 그대로)
func _prop_tiers() -> void:
	var want := { 1.0: 100, 0.75: 100, 0.51: 100, 0.5: 50, 0.3: 50, 0.26: 50, 0.25: 25, 0.125: 25, 0.05: 25 }
	for sc: float in want:
		_check(Road.art_tier(sc) == want[sc], "배율 %s → %d (기대 %d)" % [sc, Road.art_tier(sc), want[sc]])
	_check(Road.tier_path("res://art/style/tree_green.png", 50) == "res://art/style/props/tree_green_50.png"
			and Road.tier_path("res://art/style/tree_green.png", 25) == "res://art/style/props/tree_green_25.png"
			and Road.tier_path("res://art/style/tree_green.png", 100) == "res://art/style/tree_green.png", "거리별 그림 경로")
	var s: GameState = m.state
	var stage0 := s.company_stage
	s.company_stage = GameState.SOLO   # 준비: 시골 길 (길가 그림이 있는 맵)
	await Walk.to_village(self, m)
	_click(m.back_button.get_global_rect().get_center())   # 마을 → 운전 화면
	await _frames(3)
	var tpic = m.town.picture
	_check(m.view == m.View.DRIVE and tpic.route == "town", "시골 운전 화면이 아님: 화면 %s, 길 %s" % [m.view, tpic.route])
	# 진짜 파일 (art/style/props, 2026-11-18 그림 페인 14장): 종류별 거리별 그림 경로 → 종류
	var arts: Dictionary = Feel.ROAD_MAPS["town"]["art"]
	var items := ["tree", "house", "bush"]   # 거리별 그림을 쓰는 길가 물건. 나머지(가드레일·울타리·돌담)는 이어 그리는 레일 = 원본
	var real := {}
	var sizes_ok := true
	for kind: String in arts:
		for path: String in arts[kind]:
			for tier: int in Feel.ROAD_ART_TIERS:
				var tp := Road.tier_path(path, tier)
				if ResourceLoader.exists(tp):
					real[tp] = kind
					var t: Texture2D = tpic.tex(tp)   # 원본을 tier%로 줄인 진짜 그림인가 (±1칸)
					var full := Vector2(tpic.tex(path).get_size()) * tier / 100.0
					sizes_ok = sizes_ok and t != null and t.resource_path == tp and absf(t.get_width() - full.x) <= 1.0 and absf(t.get_height() - full.y) <= 1.0
	_check(items.all(func(k): return arts[k].all(func(p): return real.has(Road.tier_path(p, 50)) and real.has(Road.tier_path(p, 25)))) and sizes_ok,
			"나무·집·덤불마다 진짜 _50·_25 파일 (크기 = 원본 1/2·1/4): 파일 %s, 크기 맞음 %s" % [real.keys(), sizes_ok])
	# 파일이 있으면: 먼 나무·집·덤불은 그 그림 (길가 한 바퀴를 두 번 훑어 모든 물건이 가까이~멀리 다 지나가게), 레일은 props 파일이 있어도 원본
	var seen := await _drawn_sweep(tpic)
	var used: Array = seen.keys().filter(func(k): return str(k).contains("/props/"))
	var rails: Array = arts.keys().filter(func(k): return k not in items)
	var item_props: Array = real.keys().filter(func(k): return real[k] in items)
	_check(item_props.size() == 8 and item_props.all(func(k): return seen.has(k)) and used.all(func(k): return real.has(k) and real[k] in items),
			"진짜 파일로 그림: 나무·집·덤불 거리별 그림 %d개 중 그린 것 %s, 안 그린 것 %s, 레일 것을 그림 %s" % [
			item_props.size(), used, item_props.filter(func(k): return not seen.has(k)), used.filter(func(k): return real.get(k, "") not in items)])
	_check(rails.all(func(k): return arts[k].all(func(p): return seen.has(p))), "레일은 원본으로 그려야: %s" % [rails.map(func(k): return [k, arts[k].map(func(p): return seen.has(p))])])
	# 가리면 (파일이 없는 척: 읽은 그림을 null로) → 원본. 되돌리면 다시 거리별 그림
	var keep := {}
	for tp: String in real:
		keep[tp] = tpic.tex(tp)
		tpic._tex[tp] = null
	var hidden := await _drawn_sweep(tpic)
	var hidden_props: Array = hidden.keys().filter(func(k): return str(k).contains("/props/"))
	_check(hidden_props.is_empty() and items.all(func(k): return arts[k].any(func(p): return hidden.has(p))),
			"가렸는데: 거리별 그림 %s (없어야), 나무·집·덤불 원본 %s" % [hidden_props, items.map(func(k): return [k, arts[k].any(func(p): return hidden.has(p))])])
	for tp: String in keep:
		tpic._tex[tp] = keep[tp]
	seen = await _drawn_sweep(tpic)
	_check(item_props.all(func(k): return seen.has(k)), "되돌렸는데 거리별 그림을 다 안 씀")
	print("    거리별 그림 파일 %d개 (레일 것 포함), 진짜로 쓴 것: %s, 가리면 거리별 그림 %d개" % [real.size(), used, hidden_props.size()])
	s.company_stage = stage0
	await _frames(2)


## 길가 한 바퀴(맵 sides 간격 12)를 두 번, 달린 거리 0.25씩 옮겨 가며 그린 것 모두 (check_v10b _draw_at과 같은 방법. 나무 두 가지가 번갈아 나와서 두 번)
func _drawn_sweep(tpic) -> Dictionary:
	var seen := {}
	tpic.set_process(false)
	for i in 96:
		tpic.travel = i * 0.25
		tpic.queue_redraw()
		await _frames(2)
		seen.merge(tpic.drawn)
	tpic.set_process(true)
	return seen
