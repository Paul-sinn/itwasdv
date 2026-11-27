## v10a 창 틀 완료 기준 (docs/PROTOTYPE_V10A.md "화면 없는 확인"). 진짜 게임 화면(main.tscn)에 진짜 키·마우스 입력을 넣는다.
## ① 큰 화면 정수배: UI_PLAN 9.1 표 모니터 7개가 표와 같은 배수·여백, 창 모드 처음은 한 칸 작게, 최소 2배
## ② 작은 창 사각형: 처음 자리(오른쪽 아래·작업표시줄 위), 저장된 자리, 화면 밖 → 되돌림, 1배·2배, 모니터 2개
## ③ 누르기 vs 끌기 판정 (순수 함수)
## ④ 작은 창 ↔ 큰 화면 200번 오가도 상태가 맞음 (누르기·[작게] 진짜 클릭, 방식 바꾸기·저장 포함)
##    + 지운 check_switch.gd에서 옮긴 것 (띠와 무관, 화면 없이 돌던 것): 설정 파일이 없으면 큰 화면 기본 = 창 모드,
##      이미 그 화면이면 아무 일 없음 (작은 창에서 enter_small → 신호 없음, enter_full 두 번 → 신호 한 번),
##      set_full_style → full_style_changed 한 번·저장, 같은 방식 또 → 신호 없음, 큰 화면에서 방식 바꿔도 큰 화면 그대로·mode_changed 없음,
##      Esc → 작은 창, 작은 창에서 Esc → 그대로, 작은 창 오른쪽 버튼 누르기만 → 메뉴 없음·뗄 때 한 번, 큰 화면 오른쪽 클릭 → 메뉴 없음,
##      끄기 (메뉴 "끄기"와 같은 quit_game) → 저장 파일 (맨 끝)
## ⑤ 큰 화면 흐름: 운전 → 마을 → 건물 4개 + 사무실 → 뒤로 → 닫기, 그동안 돈이 계속 오름
## ⑥ 작은 창: 돈·배수·아이콘이 창 안, 급송 전화는 바로 받음, 봉투는 큰 화면 + NPC 창, 끌기·오래 누르기·오른쪽 클릭·2배
## ⑦ 글자 노드는 원래 해상도 층 (캔버스 SubViewport 안에 글자·버튼 0)
## ⑧ 띠 코드·글자·설정 값이 안 남음 (grep)
## ⑨ 기존 확인 전부는 이 파일 밖 (run_tests + check_*.gd)
## ⑩ (v10b U4, 진짜 창 실패 31~58줄) 큰 화면 모양 기억: 최대화 → 큰 화면 안에서 풀기 → 최소화 → 되살릴 모양 = 창 모드·그 자리
##    (예전: 나갈 때만 기억해서 낡은 "최대화"로 되살아나 계속 최대화. 지금은 큰 화면 동안 매 프레임 기억 → 진짜 창에서만 보임)
## [참고] 큰 화면 2배(960x540)에서 캔버스 밖으로 넘치는 건물 화면·창 목록 (고치지 않고 보고용)
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10a.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const Village = preload("res://scripts/ui/village.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v10a.json"
const TEST_SETTINGS := "user://test_v10a_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)   ## 큰 화면 창 (1080p 모니터의 창 모드 처음 크기, 3배)
const ROUNDS := 200

var m: Node
var start_style := -1   ## 켰을 때 큰 화면 방식 (설정 파일 없음 → 창 모드여야 함, ④)
var checks := 0
var fails := 0
var _now: PackedStringArray = []   ## 지금 기준의 실패들


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	_pure_scale()
	_report("① 큰 화면 정수배: 9.1 표 7개 배수·여백, 창 모드 처음 한 칸 작게, 최소 2배")
	_pure_small()
	_report("② 작은 창 자리: 오른쪽 아래·작업표시줄 위, 저장된 자리, 화면 밖 되돌림, 1배·2배, 모니터 2개")
	_pure_press()
	_report("③ 누르기 vs 끌기 판정")

	# 진짜 게임 화면 (진짜 저장·설정 파일은 안 건드림)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = Feel.SMALL_CANVAS
	m = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	# 화면 없는 실행은 창 크기가 안 바뀌어서 대신 바꿈 (작은 창 = 캔버스 × 배수, 큰 화면 = 1440x810)
	m.screen.mode_changed.connect(func(mode): root.size = _small_size() if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.screen.small_scale_changed.connect(func(_k): if m.screen.mode == ScreenMode.Mode.SMALL: root.size = _small_size())
	start_style = m.screen.full_style
	await _frames(3)

	await _small_window()
	_report("⑥ 작은 창: 돈·배수·아이콘 창 안, 급송 바로 받음, 봉투 → 큰 화면 + NPC 창, 끌기·오래 누르기·오른쪽 클릭·2배")
	await _flow()
	_report("⑤ 큰 화면 흐름: 운전 → 마을 → 건물 4개 + 사무실 → 뒤로 → 닫기, 돈이 계속 오름")
	await _text_layer()
	_report("⑦ 글자·버튼은 원래 해상도 층 (캔버스 안 글자 0), 작은 창·운전·마을·가게 모두")
	await _switch_signals()
	await _round_trips()
	_report("④ 작은 창 ↔ 큰 화면 %d번 (누르기·[작게] 클릭, 방식 바꾸기·저장) + 같은 화면 다시 → 신호 없음, 방식 신호 한 번, Esc, 오른쪽 버튼" % ROUNDS)
	await _remember_shape()
	_report("⑩ 큰 화면 모양 기억: 최대화 → 풀기 → 최소화 → 되살릴 모양 = 창 모드·그 자리 (매 프레임 부르기·되살리기는 진짜 창 확인)")
	_grep_strip()
	_report("⑧ 띠 코드·글자·설정 값이 안 남음")
	print("[참고] ⑨ 기존 확인(run_tests + check_*.gd)은 이 파일 밖에서 따로 돌림")
	await _overflow_at_2x()

	Engine.time_scale = 1.0
	# ④ (check_switch에서 옮김) 끄기 = 메뉴 "끄기"와 같은 길 → main이 WM_CLOSE_REQUEST에서 저장. quit_game이 부른 quit()보다
	# 아래 quit()가 나중이라 이 종료 코드가 남음 (그래서 맨 끝, 기다림 없이)
	Save.delete_file(TEST_SAVE)
	m.screen.quit_game()
	_check(FileAccess.file_exists(TEST_SAVE), "끄기(quit_game): 저장 파일이 안 생김")
	_report("④ 끄기 (메뉴 '끄기'와 같은 quit_game) → 저장 파일 생김")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _small_size() -> Vector2i:
	return Feel.SMALL_CANVAS * m.screen.small_scale


# ---------------- ①②③ 순수 계산 ----------------

func _pure_scale() -> void:
	# 9.1 표: [모니터, 배수, 남는 곳(한쪽)]
	var table := [
		[Vector2i(1920, 1080), 4, Vector2i(0, 0)], [Vector2i(3840, 2160), 8, Vector2i(0, 0)],
		[Vector2i(2560, 1440), 5, Vector2i(80, 45)], [Vector2i(2560, 1080), 4, Vector2i(320, 0)],
		[Vector2i(3440, 1440), 5, Vector2i(520, 45)], [Vector2i(5120, 1440), 5, Vector2i(1360, 45)],
		[Vector2i(1366, 768), 2, Vector2i(203, 114)],
	]
	for row: Array in table:
		var k := DesktopWindow.big_scale(row[0])
		var r := DesktopWindow.canvas_rect(row[0], Feel.BIG_CANVAS, k)
		_check(k == row[1] and r.position == row[2] and r.size == Feel.BIG_CANVAS * k,
				"%s: %d배 여백 %s (표: %d배 여백 %s)" % [row[0], k, r.position, row[1], row[2]])
	for row: Array in [[Vector2i(1920, 1080), 3], [Vector2i(1366, 768), 2], [Vector2i(3840, 2160), 7], [Vector2i(2560, 1440), 4], [Vector2i(1024, 600), 2]]:
		var k := DesktopWindow.big_default_scale(row[0])
		_check(k == row[1], "창 모드 처음 배수 %s: %d (기대 %d)" % [row[0], k, row[1]])
	# 창 크기를 마우스로 바꿈 → 가장 큰 정수배 + 검은 여백, 2배보다 작으면 2배
	for row: Array in [[Vector2i(1500, 1000), 3], [Vector2i(2200, 800), 2], [Vector2i(960, 540), 2], [Vector2i(800, 450), 2]]:
		_check(DesktopWindow.big_scale(row[0]) == row[1], "창 %s: %d배 (기대 %d)" % [row[0], DesktopWindow.big_scale(row[0]), row[1]])
	_check(Feel.BIG_CANVAS * Feel.BIG_MIN_SCALE == Vector2i(960, 540), "가장 작은 큰 화면이 960x540이 아님")


func _pure_small() -> void:
	for c: Vector2i in [Feel.SMALL_CANVAS, Feel.BACK_SMALL_CANVAS]:   # v11: 옆 화면 가로 480x270 / 옛 뒤 화면 세로 180x270
		_pure_small_for(c)


## 작은 창 캔버스 c (w x h)일 때 자리 계산
func _pure_small_for(c: Vector2i) -> void:
	var w := c.x
	var h := c.y
	var one := [Rect2i(0, 0, 1920, 1040)]   # 1080p, 작업표시줄 아래 40
	var corner := Rect2i(1920 - w, 1040 - h, w, h)
	var corner2 := Rect2i(1920 - 2 * w, 1040 - 2 * h, 2 * w, 2 * h)
	_check(DesktopWindow.small_rect(one, 0, null, 1, c) == corner, "%s 처음 자리 1배: %s" % [c, DesktopWindow.small_rect(one, 0, null, 1, c)])
	_check(DesktopWindow.small_rect(one, 0, null, 2, c) == corner2, "%s 처음 자리 2배: %s" % [c, DesktopWindow.small_rect(one, 0, null, 2, c)])
	_check(DesktopWindow.small_rect([Rect2i(0, 40, 1920, 1040)], 0, null, 1, c) == Rect2i(1920 - w, 1080 - h, w, h), "%s 작업표시줄이 위에 있을 때 오른쪽 아래가 아님" % c)
	_check(DesktopWindow.small_rect(one, 0, Vector2i(100, 100), 1, c) == Rect2i(100, 100, w, h), "%s 저장된 자리를 안 씀" % c)
	_check(DesktopWindow.small_rect(one, 0, Vector2i(5000, 100), 1, c) == corner, "%s 화면 밖 자리가 오른쪽 아래로 안 돌아옴" % c)
	_check(DesktopWindow.small_rect(one, 0, Vector2i(1800, 900), 1, c) == corner, "%s 반쯤 나간 자리를 화면 안으로 안 당김" % c)
	_check(DesktopWindow.small_rect(one, 0, Vector2i(1700, 700), 2, c) == corner2, "%s 2배로 키웠더니 화면 밖으로 나감" % c)
	# 모니터 2개: 주 모니터 + 왼쪽에 큰 모니터
	var two := [Rect2i(0, 0, 1920, 1040), Rect2i(-2560, 0, 2560, 1400)]
	_check(DesktopWindow.small_rect(two, 0, Vector2i(-500, 300), 1, c) == Rect2i(-500, 300, w, h), "%s 둘째 모니터에 둔 자리를 안 씀" % c)
	_check(DesktopWindow.small_rect(two, 1, null, 1, c) == Rect2i(-w, 1400 - h, w, h), "%s 주 모니터가 둘째일 때 그 오른쪽 아래가 아님" % c)
	_check(DesktopWindow.small_rect([Rect2i(0, 0, 1920, 1040)], 0, Vector2i(-500, 300), 1, c) == corner, "%s 모니터를 뺐는데 안 돌아옴" % c)
	_check(DesktopWindow.small_rect([], 0, null, 1, c) == Rect2i(0, 0, w, h), "%s 모니터 정보가 없을 때" % c)


func _pure_press() -> void:
	var cases := [[0.0, 0.1, true, "tap"], [5.9, 0.2, true, "tap"], [6.0, 0.1, false, "drag"], [2.0, 0.6, true, "none"],
		[2.0, 0.3, false, "wait"], [30.0, 2.0, true, "drag"], [0.0, Feel.TAP_MAX_SECONDS, true, "tap"]]
	for c: Array in cases:
		var got := DesktopWindow.press_kind(c[0], c[1], c[2])
		_check(got == c[3], "움직임 %.1f 누름 %.2f초 뗌 %s → %s (기대 %s)" % [c[0], c[1], c[2], got, c[3]])


# ---------------- ⑥ 작은 창 ----------------

func _small_window() -> void:
	var town = m.town
	var win := Rect2(Vector2.ZERO, Vector2(root.size))
	_check(m.screen.mode == ScreenMode.Mode.SMALL and root.size == Feel.SMALL_CANVAS, "처음이 작은 창 %s가 아님: %s" % [Feel.SMALL_CANVAS, root.size])
	_check(m.canvas_scale == 1 and m.stage.size == Feel.SMALL_CANVAS, "작은 창 캔버스 %s × %d" % [m.stage.size, m.canvas_scale])
	_check(not m.panel.visible and not m.small_button.visible and not m.settings_button.visible and not m.to_village_button.visible, "작은 창에 큰 화면 버튼·건물 화면이 보임")
	_check(town._money_label.is_visible_in_tree() and win.encloses(town._money_label.get_global_rect()), "작은 창 돈이 창 안에 안 보임")
	_check(town._speed_label.is_visible_in_tree() and town._speed_label.text == tr("DRIVE_SPEED_HUD") % "1.00" and win.encloses(town._speed_label.get_global_rect()),
			"속도 배수 자리 '%s'가 창 안에 안 보임" % town._speed_label.text)
	_check(not town._quest_label.is_visible_in_tree() and not town._star_label.is_visible_in_tree() and not town._hourly_label.is_visible_in_tree(),
			"작은 창에 돈·배수·아이콘 밖의 글자가 보임")
	# "+돈": 트럭 위, 창 안
	town.show_payout(1234)
	await _frames(1)
	var pay: Label = town.payouts().back()
	var truck_top: float = town.to_view(town.truck.body_rect().position).y
	_check(win.encloses(pay.get_global_rect()) and pay.get_global_rect().end.y <= truck_top + 1.0, "작은 창 '+돈'이 트럭 위·창 안이 아님: %s" % pay.get_global_rect())

	# 급송 전화 → 아이콘 → 누르면 큰 화면 없이 받음
	m.state.rush_left = 0
	m.state.rush_next = 0.2
	await _until(func(): return town.rush_button.is_visible_in_tree(), 3.0)
	var phone: Rect2 = town.rush_button.get_global_rect()
	_check(win.encloses(phone), "급송 전화 아이콘이 창 밖: %s" % phone)
	_click(phone.get_center())
	await _frames(2)
	_check(m.screen.mode == ScreenMode.Mode.SMALL and Rush.parcels_left(m.state) > 0 and not Rush.is_ringing(m.state), "급송 전화 아이콘을 눌렀는데 바로 안 받음 (큰 화면 %s)" % (m.screen.mode == ScreenMode.Mode.FULL))
	m.state.rush_left = 0
	m.state.rush_enabled = false   # 준비: 아래 주간 전화가 같은 아이콘을 씀

	# 주간 예고 전화 → 전화 아이콘 → 큰 화면 + 요일 창 → 오늘 고름 → 작게(Esc) → 봉투 → 큰 화면 + NPC 창
	await _pending("magician")
	await _until(func(): return town.rush_button.is_visible_in_tree(), 2.0)
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(3)
	_check(m.screen.mode == ScreenMode.Mode.FULL and m.call_dialog.is_visible_in_tree(), "주간 전화 아이콘 → 큰 화면 요일 창이 아님")
	_click(m.call_dialog.day_buttons[Master.weekday(m.now_local())].get_global_rect().get_center())
	await _frames(3)
	var at_drive: bool = m.view == m.View.DRIVE and m.phone.visible   # v10c U2: 전화 아이콘은 가게를 안 열고 운전 화면 위 전화번호부 + 요일 창
	_key(KEY_ESCAPE)   # Esc는 겹친 창(전화번호부)부터 닫음 (U6 QA 메모)
	await _frames(2)
	var book_closed: bool = not m.phone.visible and m.screen.mode == ScreenMode.Mode.FULL
	_key(KEY_ESCAPE)   # 겹친 창이 없으니 한 단계 뒤로: 운전 화면 → 작은 창
	await _frames(3)
	win = Rect2(Vector2.ZERO, Vector2(root.size))
	_check(at_drive and book_closed and m.screen.mode == ScreenMode.Mode.SMALL and Visitor.today(m.state) == "magician",
			"오늘 방문을 고르고 (운전 화면 %s) Esc → 전화번호부만 닫힘 %s, 다시 Esc → 작은 창이 아님" % [at_drive, book_closed])
	await _until(func(): return town.letter_button.is_visible_in_tree(), 2.0)
	var letter: Rect2 = town.letter_button.get_global_rect()
	_check(win.encloses(letter) and town.letter_button.alert, "봉투(느낌표)가 작은 창 안에 없음: %s" % letter)
	_click(letter.get_center())
	await _frames(3)
	_check(m.screen.mode == ScreenMode.Mode.FULL and m.npc_dialog.is_visible_in_tree() and m.npc_dialog.who == "magician", "봉투 → 큰 화면 + NPC 창이 아님")
	_click(m.small_button.get_global_rect().get_center())
	await _frames(3)

	# 끌기: 누른 채 움직이면 옮기기 (큰 화면 안 열림), 그 자리 저장
	var start: Rect2i = DesktopWindow.small_rect(DesktopWindow.usable_rects(), DisplayServer.get_primary_screen(), m.screen.small_pos, 1)
	_press(Vector2(60, 200))
	_move(Vector2(64, 202))   # 아직 끌기 아님 (6픽셀 안)
	_move(Vector2(100, 190))
	_release(Vector2(100, 190))
	await _frames(2)
	var saved: Variant = ScreenMode.load_small_pos()
	_check(m.screen.mode == ScreenMode.Mode.SMALL, "끌었는데 큰 화면이 열림")
	_check(m.screen.small_pos == start.position + Vector2i(40, -10) and saved == m.screen.small_pos,
			"끈 자리 %s / 저장 %s (기대 %s)" % [m.screen.small_pos, saved, start.position + Vector2i(40, -10)])
	# 오래 누르고 떼면 아무 일 없음
	_press(Vector2(60, 200))
	await create_timer(Feel.TAP_MAX_SECONDS + 0.15, true, false, true).timeout
	_release(Vector2(60, 200))
	await _frames(2)
	_check(m.screen.mode == ScreenMode.Mode.SMALL, "오래 눌렀다 뗐는데 큰 화면이 열림")
	# 오른쪽 클릭 → 메뉴 (화면 없는 실행은 알림 영역 아이콘이 없어 신호만)
	var asked := [0]
	m.screen.menu_asked.connect(func(): asked[0] += 1)
	_click(Vector2(90, 150), MOUSE_BUTTON_RIGHT)
	await _frames(1)
	_check(asked[0] == 1 and m.screen.mode == ScreenMode.Mode.SMALL, "오른쪽 클릭 메뉴 요청 %d번 (기대 1)" % asked[0])
	# 크기 2배 (메뉴 항목이 부르는 함수) → 360x540, 글자도 2배, 저장
	var font1: int = town._money_label.get_theme_font_size("font_size")
	m.screen.set_small_scale(2)
	await _frames(2)
	win = Rect2(Vector2.ZERO, Vector2(root.size))
	_check(root.size == Feel.SMALL_CANVAS * 2 and m.canvas_scale == 2 and ScreenMode.load_small_scale() == 2, "2배: 창 %s 배수 %d 저장 %d" % [root.size, m.canvas_scale, ScreenMode.load_small_scale()])
	_check(town._money_label.get_theme_font_size("font_size") == font1 * 2 and win.encloses(town._money_label.get_global_rect()), "2배 작은 창 글자가 2배가 아님")
	m.screen.set_small_scale(1)
	await _frames(2)
	_check(ScreenMode.load_small_scale() == 1 and m.canvas_scale == 1, "1배로 안 돌아옴")


# ---------------- ⑦ 글자 층 ----------------

func _text_layer() -> void:
	for step in ["small", "drive", "village", "shop"]:
		match step:
			"drive":
				_tap_small()
				await _frames(3)
			"village":
				_click(m.to_village_button.get_global_rect().get_center())
				await _frames(2)
			"shop":
				_click(m.village.building_rects()["tuning"].get_center())
				await _frames(3)
		var in_canvas: Array = m.stage.find_children("*", "Control", true, false)
		_check(in_canvas.is_empty(), "%s: 캔버스 안에 글자·버튼 %d개 (%s)" % [step, in_canvas.size(), in_canvas])
		var labels: Array = m.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree())
		_check(not labels.is_empty() and labels.all(func(l): return not m.stage.is_ancestor_of(l)), "%s: 보이는 글자가 없거나 캔버스 안에 있음" % step)
		_check(m.stage_rect.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and m.stage_rect.get_rect() == m.canvas_rect
				and m.canvas_rect.size == Vector2(m.stage.size * m.canvas_scale), "%s: 캔버스 붙이는 곳 %s (NEAREST·정수배 아님)" % [step, m.stage_rect.get_rect()])
	_click(m.small_button.get_global_rect().get_center())
	await _frames(3)


# ---------------- ⑤ 큰 화면 흐름 ----------------

func _flow() -> void:
	m.state.truck(0).star = 12
	_key(KEY_F2)   # 60배속 (돈이 빨리 오름)
	await _frames(1)
	_tap_small()
	await _frames(3)
	_check(m.screen.mode == ScreenMode.Mode.FULL and m.view == m.View.DRIVE and m.to_village_button.is_visible_in_tree()
			and not m.back_button.is_visible_in_tree() and not m.panel.visible, "누르기 → 큰 운전 화면이 아님")
	_check(m.canvas_scale == 3 and m.canvas_rect == Rect2(0, 0, 1440, 810), "1440x810 큰 화면이 3배 꽉이 아님: %s" % m.canvas_rect)
	_check(m.town._hourly_label.is_visible_in_tree() and m.town._quest_label.is_visible_in_tree() and m.town._star_label.is_visible_in_tree(),
			"큰 운전 화면에 시간당 수입·다음 할 일·강화 단계가 안 보임")
	await _money_rises("운전 화면")
	_click(m.to_village_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.view == m.View.VILLAGE and m.village.is_visible_in_tree() and m.back_button.is_visible_in_tree(), "[마을로 가기] → 마을 화면이 아님")
	_check(m.village.hint.is_visible_in_tree(), "처음 마을에 '건물을 눌러보세요'가 없음")
	await _money_rises("마을 화면")
	for id: String in Village.BUILDINGS:
		var r: Rect2 = m.village.building_rects()[id]
		_move(r.get_center())
		await _frames(1)
		_check(m.village.hovered == id and m.village._name_tag.is_visible_in_tree(), "%s에 마우스를 올렸는데 빛남·이름표가 없음" % id)
		_click(r.get_center())
		await _frames(3)
		await Walk.skip_talk(self, m)   # U9 잡담 → 메뉴 판
		_check(m.view == m.View.SHOP and m.panel.is_visible_in_tree() and m.panel.building == id,
				"마을 %s → 가게 %s" % [id, m.panel.building])
		_check(not m.village.hint.visible, "건물을 눌렀는데 말풍선이 남음")
		if id == "depot":
			await _money_rises("건물 화면")
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
		_check(m.view == m.View.VILLAGE and not m.panel.visible, "%s 화면 [뒤로] → 마을이 아님" % id)
	# 빈 땅을 누르면 아무 일 없음
	_click(m.village.to_view(Vector2(240, 263)))   # 길 아래 땅
	await _frames(2)
	_check(m.view == m.View.VILLAGE, "마을 빈 땅을 눌렀더니 화면이 바뀜")
	_check(not m.village.building_rects().has("office"), "창업 전인데 사무실 건물이 있음")
	m.state.company_stage = GameState.AGENCY   # 준비: 대리점 (창업 흐름은 check_v7a)
	await _frames(2)
	var office: Rect2 = m.village.building_rects().get("office", Rect2())
	_check(office.has_area() and m.canvas_rect.encloses(office), "창업 뒤 사무실 건물이 없거나 캔버스 밖: %s" % office)
	_click(office.get_center())
	await _frames(3)
	_check(m.view == m.View.SHOP and m.panel.building == "office", "사무실 → 사무실 화면이 아님 (%s)" % m.panel.building)
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.view == m.View.DRIVE and m.to_village_button.is_visible_in_tree(), "마을 [뒤로] → 운전 화면이 아님")
	_click(m.small_button.get_global_rect().get_center())
	await _frames(3)
	_check(m.screen.mode == ScreenMode.Mode.SMALL and m.view == m.View.DRIVE, "[작게] → 작은 창이 아님")
	await _money_rises("작은 창")
	m.state.company_stage = GameState.SOLO
	_key(KEY_F2)
	await _frames(1)


## 이 화면에 있는 동안 돈이 오르나 (60배속, 진짜 4초까지)
func _money_rises(where: String) -> void:
	var before: int = m.state.money
	await _until(func(): return m.state.money > before, 4.0)
	_check(m.state.money > before, "%s에 있는 동안 돈이 안 오름 (%d)" % [where, before])


# ---------------- ④ 200번 오가기 ----------------

## 지운 check_switch.gd(prototype-v9b 83~89줄·199~208줄·_check_tray·_check_town_menu)의 띠와 무관한 화면 없는 확인
func _switch_signals() -> void:
	var screen = m.screen
	if screen.mode == ScreenMode.Mode.FULL:
		screen.enter_small()
		await _frames(1)
	_check(start_style == ScreenMode.FullStyle.WINDOWED, "설정 파일이 없으면 큰 화면 기본은 창 모드 (켰을 때 %d)" % start_style)
	var modes := []
	var styles := []
	var asks := [0]
	var on_mode := func(md): modes.append(md)
	var on_style := func(st): styles.append(st)
	var on_ask := func(): asks[0] += 1
	screen.mode_changed.connect(on_mode)
	screen.full_style_changed.connect(on_style)
	screen.menu_asked.connect(on_ask)
	# 이미 그 화면이면 아무 일 없음 (신호 안 보냄)
	screen.enter_small()
	_check(modes.is_empty(), "작은 창에서 enter_small() → 신호가 오면 안 됨: %s" % [modes])
	screen.enter_full()
	screen.enter_full()
	_check(modes == [ScreenMode.Mode.FULL], "enter_full() 두 번 → 신호는 FULL 한 번: %s" % [modes])
	await _frames(1)
	# 방식 바꾸기 (큰 화면에서): full_style_changed 한 번 + 설정 파일, 같은 방식으로 또 → 신호 없음. 큰 화면 그대로, mode_changed 없음
	for style in [ScreenMode.FullStyle.FULLSCREEN, ScreenMode.FullStyle.WINDOWED]:
		styles.clear()
		screen.set_full_style(style)
		_check(screen.full_style == style and styles == [style] and ScreenMode.load_full_style() == style,
				"set_full_style(%d): 값 %d, 신호 %s (한 번이어야 함), 설정 파일 %d" % [style, screen.full_style, styles, ScreenMode.load_full_style()])
		styles.clear()
		screen.set_full_style(style)
		_check(styles.is_empty(), "같은 방식(%d)으로 또 바꾸면 신호가 오면 안 됨: %s" % [style, styles])
	_check(screen.mode == ScreenMode.Mode.FULL and modes == [ScreenMode.Mode.FULL], "큰 화면에서 방식을 바꿨더니 화면이 바뀜: %s" % [modes])
	# 큰 화면 오른쪽 클릭 → 메뉴 없음
	_click(m.canvas_rect.get_center(), MOUSE_BUTTON_RIGHT)
	await _frames(1)
	_check(asks[0] == 0 and screen.mode == ScreenMode.Mode.FULL, "큰 화면 오른쪽 클릭: 메뉴를 띄우면 안 됨 (%d번)" % asks[0])
	# Esc → 작은 창, 작은 창에서 Esc → 그대로
	_key(KEY_ESCAPE)
	await _frames(1)
	_check(screen.mode == ScreenMode.Mode.SMALL and modes == [ScreenMode.Mode.FULL, ScreenMode.Mode.SMALL], "Esc: 작은 창이 아니거나 신호 %s" % [modes])
	_key(KEY_ESCAPE)
	await _frames(1)
	_check(screen.mode == ScreenMode.Mode.SMALL and modes.size() == 2, "작은 창에서 Esc: 그대로여야 함 (신호 %s)" % [modes])
	# 작은 창 오른쪽 버튼: 누르기만 하면 메뉴 없음, 뗄 때 한 번, 창 그대로
	var spot := Vector2(root.size) * Vector2(0.5, 0.6)
	_mouse(spot, true, MOUSE_BUTTON_RIGHT)
	await _frames(1)
	_check(asks[0] == 0, "작은 창 오른쪽 버튼을 누르기만 했는데 메뉴를 띄우려 함")
	_mouse(spot, false, MOUSE_BUTTON_RIGHT)
	await _frames(1)
	_check(asks[0] == 1 and screen.mode == ScreenMode.Mode.SMALL and modes.size() == 2, "작은 창 오른쪽 클릭: 메뉴 한 번·작은 창 그대로여야 함 (%d번)" % asks[0])
	screen.mode_changed.disconnect(on_mode)
	screen.full_style_changed.disconnect(on_style)
	screen.menu_asked.disconnect(on_ask)


## ⑩ 진짜 창(최대화·최소화)은 화면 없이 못 만들어서, 진짜 창에서 실패한 순서를 note_big으로 그대로 넣어 봄.
## 큰 화면 동안 매 프레임 부르는 것(_process)과 되살리기(_on_tray_full → _apply_big)는 진짜 창 확인(check_window.ps1)만 봄
## (화면 없는 실행은 게임이 돌면 창 모드를 최소화(1)로 알려 줘서 매 프레임 기억을 여기서 못 봄)
func _remember_shape() -> void:
	var screen = m.screen
	if screen.full_style != ScreenMode.FullStyle.WINDOWED:
		screen.set_full_style(ScreenMode.FullStyle.WINDOWED)
	screen.enter_full()
	await _frames(1)
	var r := Rect2i(2620, 50, 1477, 831)   # 진짜 창 확인의 창 모드 자리
	screen.note_big(Window.MODE_WINDOWED, r)
	screen.note_big(Window.MODE_MAXIMIZED, Rect2i(2560, 23, 3440, 1369))   # 최대화 (자리는 기억 안 함)
	_check(screen._big_maximized and screen._big_rect == r, "최대화: 기억 = 최대화 + 그 전 창 모드 자리여야 (최대화 %s, 자리 %s)" % [screen._big_maximized, screen._big_rect])
	screen.note_big(Window.MODE_WINDOWED, r)   # 큰 화면 안에서 최대화 풀기
	screen.note_big(Window.MODE_MINIMIZED, Rect2i(-32000, -32000, 160, 28))   # 최소화 (모양은 그대로 둬야)
	_check(not screen._big_maximized and screen._big_rect == r,
			"최대화 → 풀기 → 최소화: 되살릴 모양이 창 모드·그 자리가 아님 (최대화 %s, 자리 %s)" % [screen._big_maximized, screen._big_rect])
	screen.note_big(Window.MODE_MAXIMIZED, r)
	screen.note_big(Window.MODE_MINIMIZED, r)
	_check(screen._big_maximized, "최대화한 채 최소화: 되살릴 모양이 최대화가 아님")
	screen.note_big(Window.MODE_WINDOWED, r)
	screen.enter_small()
	await _frames(1)


func _round_trips() -> void:
	var changes := [0]
	m.screen.mode_changed.connect(func(_mode): changes[0] += 1)
	var star: int = m.state.truck(0).star
	var money: int = m.state.money
	var bad := 0
	for i in ROUNDS:
		if i % 20 == 10:   # 큰 화면 방식 바꾸기 (설정 파일에 저장되고 다시 읽힘)
			m.screen.set_full_style(ScreenMode.FullStyle.FULLSCREEN if m.screen.full_style == ScreenMode.FullStyle.WINDOWED else ScreenMode.FullStyle.WINDOWED)
			if ScreenMode.load_full_style() != m.screen.full_style:
				bad += 1
		if i % 2 == 0:
			_tap_small()   # 진짜 누르기
		else:
			m.screen.enter_full()
		await _frames(1)
		var big_ok: bool = m.screen.mode == ScreenMode.Mode.FULL and m.canvas_scale == 3 and m.stage.size == Feel.BIG_CANVAS \
				and m.view == m.View.DRIVE and m.small_button.visible and not m.panel.visible
		if i % 3 == 0:
			_click(m.small_button.get_global_rect().get_center())   # 진짜 [작게]
		else:
			m.screen.enter_small()
		await _frames(1)
		var small_ok: bool = m.screen.mode == ScreenMode.Mode.SMALL and m.canvas_scale == 1 and m.stage.size == Feel.SMALL_CANVAS \
				and not m.small_button.visible and m.town.view == "small"
		if not (big_ok and small_ok):
			bad += 1
			if bad <= 3:
				_check(false, "%d번째: 큰 화면 %s / 작은 창 %s" % [i + 1, big_ok, small_ok])
	_check(bad == 0, "%d번 중 %d번 상태가 틀림" % [ROUNDS, bad])
	_check(changes[0] == ROUNDS * 2, "화면 바뀜 신호 %d번 (기대 %d)" % [changes[0], ROUNDS * 2])
	_check(m.state.truck(0).star == star and m.state.money >= money, "오가는 동안 강수·돈이 바뀜")


# ---------------- ⑧ grep ----------------

func _grep_strip() -> void:
	# 지운 파일
	for path in ["res://scripts/ui/click_region.gd", "res://scripts/ui/route.gd", "res://tests/check_desktop.gd", "res://tests/check_desktop.ps1",
			"res://tests/check_switch.ps1", "res://tests/soak_desktop.ps1", "res://tests/test_click_region.gd", "res://tests/test_route.gd"]:
		_check(not FileAccess.file_exists(path), "지울 파일이 남음: %s" % path)
	# 화면 코드·프로젝트 설정에 띠 코드
	var words := ["mouse_passthrough", "transparent_bg", "ClickRegion", "click_region", "Route.build", "strip/", "apply_strip",
		"visible_rects", "TOWN_ROAD", "TOWN_HOUSE", "CITY_SPANS", "TOWN_SIZE", "Feel.SMALL_SIZE", "const SMALL_SIZE", "per_pixel_transparency", "window/size/transparent", "transparent_background"]
	var files := ["res://project.godot"]
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			files.append("res://scripts/ui/" + f)
	for f: String in files:
		var text := FileAccess.get_file_as_string(f)
		for w: String in words:
			_check(not text.contains(w), "%s에 띠 코드 '%s'" % [f.get_file(), w])
	# 띠 설정 글자
	var csv := FileAccess.get_file_as_string("res://locale/strings.csv")
	for key in ["SETTINGS_GROUP_STRIP", "SETTINGS_ON_TOP", "SETTINGS_OPACITY", "SETTINGS_STRIP_SIZE", "SETTINGS_CORNER", "SETTINGS_MONITOR", "TOWN_TUNING_BUTTON", "TRAY_SMALL"]:
		_check(not csv.contains("\n" + key), "번역 파일에 띠 글자 키 %s" % key)
	_check(not csv.contains(",띠,"), "번역 파일에 '띠' 글자")
	# 설정 값
	for key: String in Prefs.DEFAULTS:
		_check(not key.begins_with("strip/"), "설정 값에 띠 '%s'" % key)
	_check(not m.settings.pref_buttons.keys().any(func(k): return String(k).begins_with("strip/")), "[설정]에 띠 줄이 남음")


# ---------------- [참고] 2배에서 넘치는 것 ----------------

func _overflow_at_2x() -> void:
	_tap_small()
	await _frames(2)
	root.size = Vector2i(960, 540)
	await _frames(3)
	var canvas: Rect2 = m.canvas_rect
	var p = m.panel
	var screens := [["정비소 [강화]", "car_center", "enhance", -1], ["정비소 [상점]", "car_center", "store", -1], ["튜닝숍 [적재함]", "tuning", "cargo_box", -1],
		["랩핑샵", "wrap", "", -1],
		["물류센터 [퀘스트]", "depot", "quest", -1], ["물류센터 [주간 목표]", "depot", "weekly", -1], ["물류센터 [업그레이드]", "depot", "upgrade", -1], ["물류센터 [기사]", "depot", "driver", -1]]
	m.state.company_stage = GameState.AGENCY
	for tab: String in ["trucks", "rank", "books"]:
		screens.append(["사무실 [%s]" % tab, "office", tab, -1])
	var over := []
	for sc: Array in screens:
		m.open_building(sc[1])
		await Walk.skip_talk(self, m)   # U9 잡담 → 메뉴 판
		if sc[2] != "":
			p.show_tab(sc[2])
		await _frames(3)
		var r: Rect2 = p.get_global_rect()
		if not canvas.encloses(r):
			over.append("%s %dx%d (아래로 %d 넘침)" % [sc[0], r.size.x, r.size.y, maxi(0, int(r.end.y - canvas.end.y))])
	m.show_view(m.View.DRIVE)
	for d: Array in [["설정", m.settings, func(): m.open_settings()], ["NPC 대화", m.npc_dialog, func(): m.npc_dialog.open(m.balance, { "who": "insurer", "event": "recovery", "insured": false, "bonus": "" })],
			["요일 고르기", m.call_dialog, func(): m.call_dialog.open("master", [0, 1, 2, 3, 4, 5, 6])]]:
		d[2].call()
		await _frames(2)
		var sz: Vector2 = d[1].get_combined_minimum_size()   # NPC 창은 그 NPC가 오늘 안 왔으면 main이 바로 닫아서 크기로 잼
		if sz.x > canvas.size.x or sz.y > canvas.size.y:
			over.append("%s %dx%d" % [d[0], sz.x, sz.y])
		d[1].visible = false
	m.state.company_stage = GameState.SOLO
	print("[참고] 2배(960x540)에서 캔버스 밖으로 넘침 %d개: %s" % [over.size(), ", ".join(over) if not over.is_empty() else "없음"])
	root.size = BIG_SIZE
	await _frames(2)


# ---------------- 도우미 ----------------

## check_v9과 같음: 이번 주 손님이 정해지고 요일을 아직 안 고른 상태
func _pending(id: String) -> void:
	var s = m.state
	var t: int = m.now_local()
	s.master_unlocked = true
	await _frames(2)   # 새 주면 Visitor.tick이 먼저 굴림 (그 뒤 덮어씀)
	s.visit_week = Master.week_index(t)
	s.visit_who = id
	s.visit_weekday = -1
	s.visit_status = ""
	s.master_bonus = ""
	await _frames(2)


## 작은 창 가운데를 짧게 누름 (아이콘·글자 없는 길 쪽)
func _tap_small() -> void:
	var at := Vector2(root.size) * Vector2(0.5, 0.6)
	_press(at)
	_release(at)


func _click(pos: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for pressed in [true, false]:
		_mouse(pos, pressed, button)


func _press(pos: Vector2) -> void:
	_mouse(pos, true, MOUSE_BUTTON_LEFT)


func _release(pos: Vector2) -> void:
	_mouse(pos, false, MOUSE_BUTTON_LEFT)


func _mouse(pos: Vector2, pressed: bool, button: MouseButton) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e)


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
