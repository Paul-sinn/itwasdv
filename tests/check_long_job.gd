## v11 U25 장거리 의뢰 완료 기준 (docs/PROTOTYPE_V11.md "장거리 = 가끔 오는 의뢰 > U25"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 전화가 오게 하는 것(켜 둔 시간 돌리기 = LongJob.tick, Walk.ring_long)과 1위·단계는 준비로만, 받기·끄기·[도시 진출]은 진짜 클릭·진짜 프레임.
## ① 사무실 [트럭]: 노선 스위치 없음 (화면 코드가 Trip.set_route·route_mode·best_route·route_income·can_long을 안 부름),
##    내 트럭 줄 아래 "장거리 의뢰는 엔진 +10부터" (not LongJob.unlocked) / 열리면 "장거리 의뢰: 다음 전화를 기다리는 중".
##    의뢰가 없으면 창 닫기 = 저장만 (묻는 창 없음, 끄기 안 붙잡음)
## ② 전화: 벨 → 알림 "장거리 의뢰 전화가 왔어요!", 전화 아이콘 막대 (비율 = ring_left ÷ 벨 시간), 아이콘 → 묻는 창
##    "장거리 의뢰 전화" / "장거리 의뢰가 들어왔어요. 약 4시간 · 수익 2배 · 게임을 끄면 실패" (balance 값) / "m:ss 안에 받아야 해요" (= ring_left) / [받기] [거절].
##    [거절] → decline·저장, 창 닫힘. 다시 오면 작은 창에서 아이콘 → 큰 화면 + 창. 벨이 끝나면 창 닫힘 + "놓쳤어요"
## ③ [받기] → accept·저장, 운전 화면 왼쪽 위 "장거리 의뢰 h:mm:ss 남음 · 보너스 +N원" (= left_seconds·bonus_so_far, 캔버스 안, 다른 글자와 안 겹침,
##    마을·가게·작은 창은 숨김), 다음 바퀴부터 Trip.route_id "long" → 운전 화면·옆 화면 고속도로, 사무실 "장거리 의뢰: 진행 중 · h:mm:ss 남음"
## ④ 끄기 경고: 창 닫기(WM_CLOSE_REQUEST)·메뉴 [끝내기](quit_game) → "의뢰가 실패합니다. 계속 진행하시겠습니까?" [계속] [취소], 끄지 않음 (끄기 붙잡음),
##    작은 창이면 큰 화면으로. [취소] → 의뢰 그대로
## ⑤ [도시 진출] → 같은 경고 → [취소] 그대로 / [계속] → 확인 칸 (의뢰는 아직 그대로) → [진출하기] → 실패 알림 "장거리 의뢰 실패: 보너스 +N원을 못 받았어요" + 도시
## ⑥ 장거리 바퀴를 진짜 프레임으로 달리면 배수 몫이 쌓여 의뢰 줄 "보너스 +N원" (= bonus_so_far), 끝까지 → 완료 알림 한 번
##    "장거리 의뢰 완료! 보너스 +N원" (N = long_done pay = 세금 뗀 받은 돈 = 늘어난 돈), 의뢰 줄 숨김·끄기 붙잡음 풀림
## ⑦ ko·en 묻는 창 두 가지(전화·경고)가 2·3·5배에서 캔버스 안, en 글자에 한글·키 없음
## ⑧ (맨 끝) 의뢰 중 메뉴 [끝내기] → [계속] → LongJob.fail → 저장 (저장 파일에 의뢰 없음) → 끔
## v11 U26 지역: ② 창 제목 "장거리 의뢰: 해안도로" (LongJob.offer id → Fmt.job_name) / "2시간 · 수익 ×1.75 · 예상 보너스 +N원 · 게임을 끄면 실패" (offer 값,
##   offer 키가 다 있고 id가 Feel.SIDE_LONG_JOBS에 있는지도) + 작은 그림 (옆 화면 그 지역 한 장면). ③ 의뢰 줄 "해안도로 의뢰 … 남음 · 보너스 +N원"·사무실 "장거리 의뢰: 해안도로 진행 중 · …",
##   옆 화면 노선 키 = Feel.SIDE_LONG_JOBS[job_id].
## ⑨ 지역 4곳 (balance long_jobs): 이름 (고속도로·해안도로·사막·설산 고개), 작은 그림, 장거리 바퀴 옆 화면이 그 지역 조각 (<앞글자>_row·stop).
##   그림 11차 (해안 c1·사막 x1·설산 n1)가 들어와서 임시 빌리기 (Feel.SIDE_BORROW: 고속도로 h1 그림 + 지역 색)를 안 씀: 고속도로 조각마다 같은 이름의
##   그 지역 그림 파일·manifest 항목이 있고, 옆 화면이 그 파일을 읽고 (빌린 h1 아님) 색은 흰색, 작은 그림·장거리 바퀴 조각도 그 지역 것·흰색
## v11 U94 (C50 새 규칙: 의뢰 동안 내 트럭 돈은 쌓였다가 성공 때 한 번에, 끄기·포기 = 전부 못 받음):
##   ② 전화 글 "2시간 · 수익 ×2\n다 채우면 약 $N를 한 번에 받아요\n게임을 끄거나 포기하면 전부 못 받아요" (offer est_total)
##   ③ 의뢰 줄 "해안도로 의뢰 · 쌓인 돈 $N · h:mm:ss 남음" (bonus_so_far) + 오른쪽 [포기] (캔버스 안·안 겹침, 운전 화면에서만)
##   ④⑤ 경고 글 "의뢰가 실패해 쌓인 돈 $N 전부를 못 받아요. 계속할까요?", 실패 알림 "장거리 의뢰 실패: 쌓인 돈 $N 전부를 못 받았어요"
##   ⑥ 의뢰 중 배송 "+돈" 대신 "쌓임 +N" (payout_log [3]), 완료 = 운전 화면 가운데 큰 글 "장거리 의뢰 완료!" + 아래 줄 "+$N" (알림 줄 아님)
##   ⑩ [포기] → "장거리 의뢰 포기" 창 [포기하기] [취소] → [취소] 그대로 / [포기하기] → LongJob.fail("give_up")·저장·실패 알림 (쌓인 돈), 줄·버튼 숨김
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_long_job.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Ability = preload("res://scripts/core/ability.gd")
const Company = preload("res://scripts/core/company.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Walk = preload("res://tests/ui_walk.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_long_job.json"
const TEST_SETTINGS := "user://test_long_job_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }
const OLD_SWITCH := ["set_route(", "route_mode(", "best_route(", "route_income(", "can_long("]

var m: Node
var checks := 0
var fails := 0
var en_texts := []
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")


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

	await _office()
	_report("① 사무실 [트럭]: 노선 스위치 없음 (화면 코드도 안 부름), 잠김 '장거리 의뢰는 엔진 +N부터' / 열리면 '다음 전화를 기다리는 중', 의뢰가 없으면 창 닫기 = 저장만")
	await _call()
	_report("② 전화: 알림·아이콘 막대 (ring_left 비율) → 묻는 창 글 (balance 시간·배수)·남은 시간, [거절] → decline·저장, 작은 창 아이콘 → 큰 화면 + 창, 벨 흔들림이 끝나도 의뢰는 남음 (C61)")
	await _accept()
	_report("③ [받기] → accept·저장, 왼쪽 위 '장거리 의뢰 … 남음 · 보너스 +N원' (캔버스 안·안 겹침, 운전 화면에서만), 다음 바퀴 고속도로, 사무실 '진행 중'")
	await _quit_warn()
	_report("④ 창 닫기·메뉴 [끝내기] → (v11 U100) '게임을 끄면 멈춰요. 1시간 안에 다시 켜면 이어 가요…' [계속] [취소] (안 끔, 작은 창이면 큰 화면), [취소] → 의뢰 그대로")
	await _leave()
	_report("⑤ [도시 진출] → 경고 → [취소] 그대로 / [계속] → 확인 칸 → [진출하기] → 실패 알림 + 도시")
	await _done()
	_report("⑥ 장거리 바퀴를 달리면 '쌓임 +N'·쌓인 돈이 줄에 보임, 끝까지 → 가운데 큰 글 '장거리 의뢰 완료!' + '+$N' 한 번 (받은 돈 = long_done pay = 늘어난 돈), 의뢰 줄 숨김, 끄기 붙잡음 풀림")
	await _give_up()
	_report("⑩ U94 [포기] → 포기 창 (쌓인 돈) → [취소] 그대로 / [포기하기] → fail('give_up')·저장·실패 알림, 줄·버튼 숨김")
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		await _fit(loc == "en")
	TranslationServer.set_locale("ko")
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_check(bad.is_empty() and en_texts.size() >= 8, "en 글자 %d개 중 한글·키 %s" % [en_texts.size(), bad])
	print("    en: %s" % [en_texts])
	_report("⑦ ko·en 묻는 창 (전화·경고) 2·3·5배에서 캔버스 안, en 글자에 한글·키 없음")
	await _regions()
	_report("⑨ U26 지역 4곳: 이름·작은 그림·장거리 바퀴 옆 화면이 그 지역 조각, 해안·사막·설산은 빌리기 없이 진짜 그림 (그 파일·manifest, 흰색)")
	# ⑪ v11 U100 (C59) 다시 켰을 때 멈춘 의뢰를 이어 가면 (알림 long_resumed) 한 줄
	var n0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	m.state.add_event({ "type": "long_resumed", "id": "coast", "away": 120.0 })
	await _frames(3)
	var got: Array = (m.town.notices_shown + m.town._notice_queue).slice(n0)
	_check(got == ["장거리 의뢰를 이어 갑니다"], "이어 감 알림 %s" % [got])
	_report("⑪ U100 다시 켰을 때 이어 가면 알림 '장거리 의뢰를 이어 갑니다' 한 줄 %s" % [got])
	# ⑧ 맨 끝 (기다림 없이): [계속]이 진짜 quit()를 부름 → 이 스크립트의 quit()가 나중이라 이 종료 코드가 남음 (check_v10a ④와 같은 길)
	_check(await Walk.take_long(self, m), "의뢰를 못 받음")
	Save.delete_file(TEST_SAVE)
	m.screen.quit_game()
	_check(m.ask.visible and m.ask.reason == "quit", "[끝내기]에 묻는 창이 안 뜸")
	_click(m.ask.yes_button.get_global_rect().get_center())
	var saved = _saved_state()
	_check(saved != null and LongJob.active(saved) and LongJob.active(m.state), "저장 %s, 저장 파일 의뢰 %s (v11 U100: 멈춘 채 저장)" % [saved != null, saved != null and LongJob.active(saved)])
	_report("⑧ 의뢰 중 [끝내기] → [계속] → 실패시키지 않고 저장 (의뢰가 멈춘 채, v11 U100·C59) → 끔")
	_finish()


func _finish() -> void:
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	main.state.rush_enabled = false   # 급송 벨이 의뢰 전화 시계를 멈추지 않게
	await _frames(3)
	Engine.time_scale = 0.0   # 게임 시간 멈춤 (켜 둔 시간은 준비에서만 돌림)
	return main


# ---------------- ① ----------------

func _office() -> void:
	var b = m.balance
	var s = m.state
	s.money = Company.agency_price(b)   # 준비: 창업 (사무실 건물)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, s)
	await _frames(2)
	await Walk.open_tab(self, m, "office", "trucks")
	var o = m.panel.office
	await _frames(2)
	var lock: String = "장거리 의뢰는 엔진 +%d부터" % b.routes["long"]["unlock_star"]
	_check(not LongJob.unlocked(b, s) and o.long_line.is_visible_in_tree() and o.long_line.text == lock, "잠김 줄 '%s' (기대 '%s')" % [o.long_line.text, lock])
	var buttons: Array = o._pages[o.Page.TRUCKS].find_children("*", "Button", true, false)
	_check(not "route_buttons" in o and buttons.size() == 1 and buttons[0] == o.buy_button,
			"사무실 [트럭]에 구매 말고 버튼이 있음 (노선 스위치)")
	var found := []
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			var text := FileAccess.get_file_as_string("res://scripts/ui/" + f)
			for w: String in OLD_SWITCH:
				if text.contains("Trip." + w):
					found.append("%s: Trip.%s" % [f, w])
	_check(found.is_empty(), "화면 코드가 노선 스위치를 부름 %s" % [found])
	# 의뢰가 없으면 창 닫기 = 저장만
	Save.delete_file(TEST_SAVE)
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_check(FileAccess.file_exists(TEST_SAVE) and not m.ask.visible and not m.screen.quit_held, "의뢰 없이 창 닫기: 저장 %s, 묻는 창 %s, 붙잡음 %s" % [
			FileAccess.file_exists(TEST_SAVE), m.ask.visible, m.screen.quit_held])
	s.truck(0).star = b.routes["long"]["unlock_star"]   # 준비: 열림
	await _frames(2)
	_check(LongJob.unlocked(b, s) and o.long_line.text == "장거리 의뢰: 다음 전화를 기다리는 중", "엔진 +%d 열림 %s, 줄 '%s'" % [
			s.truck(0).star, LongJob.unlocked(b, s), o.long_line.text])


# ---------------- ② ----------------

func _call() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	await _drive()
	var log0: int = town.notices_shown.size() + town._notice_queue.size()
	_check(Walk.ring_long(m), "전화가 안 옴")
	await _frames(2)
	var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
	_check(got.has("장거리 의뢰 전화가 왔어요!"), "전화 알림이 없음 %s" % [got])
	var ratio: float = LongJob.ring_left(s, b) / b.long_ring_seconds
	_check(town.rush_button.is_visible_in_tree() and town.rush_button.bar and is_equal_approx(town.rush_button.ratio, ratio),
			"전화 아이콘 보임 %s 막대 %s 비율 %s (기대 %s)" % [town.rush_button.is_visible_in_tree(), town.rush_button.bar, town.rush_button.ratio, ratio])
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(2)
	var a = m.ask
	var o: Dictionary = LongJob.offer(s, b)   # U26 울리는 의뢰 (C17 ①)
	var title := "장거리 의뢰: %s" % Fmt.job_name(String(o.get("id", "")))
	_check(o.has("id") and o.has("hours") and o.has("mult") and o.has("est_total") and int(o["est_total"]) > 0 and Feel.SIDE_LONG_JOBS.has(o["id"]), "울리는 의뢰 offer %s" % [o])
	var text := "%s · 수익 ×%s\n다 채우면 약 %s를 한 번에 받아요\n게임을 끄면 멈춰요. %s 안에 다시 켜면 이어 가요 (넘으면 전부 못 받아요)" % [Fmt.away(float(o.get("hours", 0.0)) * 3600.0), Fmt.num(o.get("mult", 1.0)),
			Fmt.money(int(o.get("est_total", 0))), Fmt.away(b.long_resume_grace_seconds)]   # v11 U100
	var note := ""   # v11 U107 ③ (C61) 의뢰는 다음 전화까지 남음 → "N분 안에 받아야 해요" 글 없음
	_check(a.visible and a.reason == "call" and a._title.text == title and a._text.text == text and a._note.text == note and not a._note.visible
			and a.yes_button.text == "받기" and a.no_button.text == "거절" and m.canvas_rect.encloses(a.get_global_rect()),
			"전화 창 %s '%s' / '%s' / '%s' [%s] [%s]\n        (기대 '%s' / '%s' / '%s')" % [a.visible, a._title.text, a._text.text, a._note.text, a.yes_button.text, a.no_button.text, title, text, note])
	_check(town.side == null or (a._pic.is_visible_in_tree() and a.pic_parts.size() >= 5 and a._pic.size.x > 0.0), "작은 그림 %s 층 %d" % [a._pic.visible, a.pic_parts.size()])
	print("    전화 창: '%s' / '%s' / '%s' (offer %s, 그림 %d층)" % [a._title.text, a._text.text, a._note.text, o, a.pic_parts.size()])
	# [거절]
	Save.delete_file(TEST_SAVE)
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	var saved = _saved_state()
	_check(not a.visible and not LongJob.ringing(s) and not LongJob.active(s) and saved != null and not LongJob.ringing(saved) and not town.rush_button.bar,
			"[거절] 뒤 창 %s 벨 %s 저장 %s" % [a.visible, LongJob.ringing(s), saved != null])
	# 작은 창에서 아이콘 → 큰 화면 + 창
	_check(Walk.ring_long(m), "두 번째 전화가 안 옴")
	await Walk.to_small(self, m)
	await _frames(2)
	_check(town.rush_button.is_visible_in_tree(), "작은 창에 전화 아이콘이 안 보임")
	_click(town.rush_button.get_global_rect().get_center())
	await _frames(4)
	_check(m.is_full() and a.visible and a.reason == "call", "작은 창 아이콘 → 큰 화면 %s 창 %s" % [m.is_full(), a.visible])
	# 벨 흔들림이 끝남 → v11 C61·U107 ③: 의뢰는 다음 전화까지 남음 (창·아이콘 그대로, 놓침 알림 없음)
	log0 = town.notices_shown.size() + town._notice_queue.size()
	LongJob.tick(s, b, LongJob.ring_left(s, b) + 1.0, m.rng)   # 준비: 벨 시간이 지남 (알림은 state → main이 다음 프레임에)
	await _frames(2)
	got = (town.notices_shown + town._notice_queue).slice(log0)
	_check(a.visible and LongJob.ringing(s) and not got.has("장거리 의뢰 전화를 놓쳤어요"), "벨 끝: 창 %s 벨 %s 알림 %s" % [a.visible, LongJob.ringing(s), got])


# ---------------- ③ ----------------

func _accept() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	await _drive()
	Save.delete_file(TEST_SAVE)
	_check(await Walk.take_long(self, m), "[받기] 뒤 의뢰가 시작 안 됨")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))   # v11 C50: 진행 중 의뢰가 있는 저장은 불러올 때 실패 → 파일 글로 봄
	_check(raw is Dictionary and float(raw.get("long_left", 0.0)) > 0.0, "[받기] 뒤 저장 파일에 의뢰 없음 (long_left %s)" % [raw.get("long_left") if raw is Dictionary else raw])
	_check(m.screen.quit_held, "의뢰 중인데 끄기를 안 붙잡음")
	await _frames(2)
	var line: Label = town._long_label
	var place := Fmt.job_name(LongJob.job_id(s))   # U26 지역 이름
	var want := "%s 의뢰 · 쌓인 돈 %s · %s 남음" % [place, Fmt.money(LongJob.bonus_so_far(s)), Fmt.duration(LongJob.left_seconds(s, b))]
	var lr := line.get_global_rect()
	_check(line.is_visible_in_tree() and line.text == want and m.canvas_rect.encloses(lr), "의뢰 줄 '%s' (기대 '%s') %s" % [line.text, want, lr])
	var gb: Button = town.give_up_button   # U94 줄 오른쪽 [포기]
	var gr := gb.get_global_rect()
	_check(gb.is_visible_in_tree() and gb.text == "포기" and m.canvas_rect.encloses(gr) and gr.position.x >= lr.end.x and absf(gr.get_center().y - lr.get_center().y) <= 2.0,
			"[포기] 보임 %s '%s' %s (줄 %s)" % [gb.is_visible_in_tree(), gb.text, gr, lr])
	for x in [["왼쪽 위 줄", town._hud], ["×배", town._mult_label], ["시간당", town._hourly_label], ["배수", town._speed_label], ["기름값", town._fuel_label],
			["보너스", town._buff_label], ["다음 할 일", town._quest_label], ["탈것 고르기", m.picker.button], ["[마을로 가기]", m.to_village_button],
			["[▲]", town.fold_button], ["전화 아이콘", town.rush_button]]:
		for y in [["의뢰 줄", lr], ["[포기]", gr]]:
			if x[1].is_visible_in_tree() and y[1].intersects(x[1].get_global_rect()):
				_check(false, "%s %s ↔ %s %s" % [y[0], y[1], x[0], x[1].get_global_rect()])
	print("    의뢰 줄: '%s' [%s]" % [line.text, gb.text])
	# 다음 바퀴: 고속도로
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)   # 준비: 이번 바퀴를 끝냄
	Trip.advance(s, b, 0, 0.001, m.rng)
	await _frames(3)
	_check(Trip.route_id(s, 0, b) == "long" and town.picture.route == "long", "다음 바퀴 노선 '%s', 운전 화면 맵 '%s'" % [Trip.route_id(s, 0, b), town.picture.route])
	if town.side:
		var key: String = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(s), "long")   # U26 지역 맵
		_check(town.side.route_now == key, "옆 화면 노선 '%s' (기대 '%s', 의뢰 '%s')" % [town.side.route_now, key, LongJob.job_id(s)])
	# 마을·가게·작은 창은 숨김
	await Walk.to_village(self, m)
	_check(not line.is_visible_in_tree() and not gb.is_visible_in_tree(), "마을에 의뢰 줄·[포기]가 보임")
	await Walk.open_tab(self, m, "office", "trucks")
	var o = m.panel.office
	_check(not line.is_visible_in_tree(), "가게에 의뢰 줄이 보임")
	var office_want := "장거리 의뢰: %s 진행 중 · %s 남음" % [place, Fmt.duration(LongJob.left_seconds(s, b))]
	_check(o.long_line.text == office_want, "사무실 '%s' (기대 '%s')" % [o.long_line.text, office_want])
	await Walk.to_small(self, m)
	_check(not line.is_visible_in_tree() and not gb.is_visible_in_tree(), "작은 창에 의뢰 줄·[포기]가 보임")


# ---------------- ④ ----------------

func _quit_warn() -> void:
	var s = m.state
	var a = m.ask
	await _drive()
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _frames(2)
	_warn_shows("quit", "창 닫기")
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	_check(not a.visible and LongJob.active(s), "[취소] 뒤 창 %s 의뢰 %s" % [a.visible, LongJob.active(s)])
	m.screen.quit_game()   # 메뉴 [끝내기]와 같은 길
	await _frames(2)
	_warn_shows("quit", "메뉴 [끝내기]")
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	await Walk.to_small(self, m)
	m.screen.quit_game()
	await _frames(4)
	_check(m.is_full(), "작은 창에서 [끝내기] → 큰 화면이 안 됨")
	_warn_shows("quit", "작은 창 [끝내기]")
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	_check(not a.visible and LongJob.active(s), "작은 창 [취소] 뒤 창 %s 의뢰 %s" % [a.visible, LongJob.active(s)])


func _warn_shows(why: String, what: String) -> void:
	var a = m.ask
	var text := "의뢰가 실패해 쌓인 돈 %s 전부를 못 받아요. 계속할까요?" % Fmt.money(LongJob.bonus_so_far(m.state))
	if why == "quit":   # v11 U100 (C59) 끄면 멈춤
		text = "게임을 끄면 멈춰요. %s 안에 다시 켜면 이어 가요 (넘으면 전부 못 받아요)" % Fmt.away(m.balance.long_resume_grace_seconds)
	_check(a.visible and a.reason == why and a._title.text == "장거리 의뢰 중" and a._text.text == text
			and a.yes_button.text == "계속" and a.no_button.text == "취소" and m.canvas_rect.encloses(a.get_global_rect()) and LongJob.active(m.state),
			"%s: 창 %s (%s) '%s' / '%s' [%s] [%s], 의뢰 %s" % [what, a.visible, a.reason, a._title.text, a._text.text, a.yes_button.text, a.no_button.text, LongJob.active(m.state)])


# ---------------- ⑤ ----------------

func _leave() -> void:
	var b = m.balance
	var s = m.state
	var a = m.ask
	await _win()
	await Walk.open_tab(self, m, "office", "trucks")
	var o = m.panel.office
	await _frames(2)
	_check(Company.can_advance(b, s) and o.advance_button.is_visible_in_tree() and LongJob.blocks_advance(s),
			"[도시 진출] can_advance %s 보임 %s 막힘 %s" % [Company.can_advance(b, s), o.advance_button.is_visible_in_tree(), LongJob.blocks_advance(s)])
	_click(o.advance_button.get_global_rect().get_center())
	await _frames(2)
	_warn_shows("leave", "[도시 진출]")
	_check(not o.advance_box.visible, "경고와 같이 확인 칸이 열림")
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	_check(not a.visible and not o.advance_box.visible and LongJob.active(s) and Company.chapter(s) == 2, "[취소] 뒤 창 %s 칸 %s 의뢰 %s 장 %d" % [
			a.visible, o.advance_box.visible, LongJob.active(s), Company.chapter(s)])
	_click(o.advance_button.get_global_rect().get_center())
	await _frames(2)
	_click(a.yes_button.get_global_rect().get_center())
	await _frames(2)
	_check(o.advance_box.is_visible_in_tree() and LongJob.active(s), "[계속] 뒤 확인 칸 %s 의뢰 %s" % [o.advance_box.visible, LongJob.active(s)])
	var town = m.town
	var log0: int = town.notices_shown.size() + town._notice_queue.size()
	var lost: int = LongJob.bonus_so_far(s)
	_click(o.advance_yes.get_global_rect().get_center())
	await _frames(3)
	var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
	var want := "장거리 의뢰 실패: 쌓인 돈 %s 전부를 못 받았어요" % Fmt.money(lost)
	_check(not LongJob.active(s) and Company.chapter(s) == 3 and got.has(want), "[진출하기] 뒤 의뢰 %s 장 %d 알림 %s (기대 '%s')" % [LongJob.active(s), Company.chapter(s), got, want])
	await _frames(2)
	if m.ending.visible:   # 도시 1위 엔딩이 바로 뜨면 닫음
		_click(m.ending.close_button.get_global_rect().get_center())
		await _frames(2)


## 준비: 모든 트럭 최대 단계·부품 최고 등급·매출 능력치 최대 (check_chapter _win과 같음) → 계산 쪽이 1위 판정 (몇 프레임)
func _win() -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
		s.abilities[id] = Ability.max_points(b, id)
	for i in s.trucks.size():
		s.truck(i).star = b.max_star
		for part: String in Setting.part_ids(b):
			var pt: Dictionary = s.truck(i).part(part)
			pt["grade"] = Setting.max_grade(b)
			var line: String = { "cargo_box": "cargo", "side_step": "unload_speed" }.get(part, "speed")
			pt["lines"] = []
			for k in Setting.line_count(b, Setting.max_grade(b)):
				pt["lines"].append(line)
	for i in 10:
		await _frames(2)
		if m.ending.visible:   # 주택가 1위 작은 축하 → [계속하기]
			_click(m.ending.close_button.get_global_rect().get_center())
		if Company.can_advance(b, s) and not m.ending.visible:
			break


# ---------------- ⑥ ----------------

func _done() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	await _drive()
	_check(await Walk.take_long(self, m), "도시에서 의뢰를 못 받음")
	# 진짜 프레임으로 달림 (한 바퀴 약 3초): 이번 바퀴가 끝나고 장거리 바퀴에서 배송해 배수 몫이 쌓이고 의뢰 시간이 흐를 때까지
	Engine.time_scale = Trip.lap_seconds(b, s, 0) / 3.0
	var pay0: int = town.payout_log.size()
	var t0 := Time.get_ticks_msec()
	var start_left: float = LongJob.left_seconds(s, b)
	while not (Trip.route_id(s, 0, b) == "long" and LongJob.bonus_so_far(s) > 0 and LongJob.left_seconds(s, b) < start_left - 60.0) \
			and Time.get_ticks_msec() - t0 < 20000:
		await process_frame
	Engine.time_scale = 0.0
	await _frames(2)
	var bonus: int = LongJob.bonus_so_far(s)
	var line_want := "%s 의뢰 · 쌓인 돈 %s · %s 남음" % [Fmt.job_name(LongJob.job_id(s)), Fmt.money(bonus), Fmt.duration(LongJob.left_seconds(s, b))]
	var banked: Array = town.payout_log.slice(pay0).filter(func(p): return p[0] == 0 and p.size() > 3 and p[3])
	_check(not banked.is_empty() and banked.all(func(p): return p[1] > 0) and banked.reduce(func(acc, p): return acc + p[1], 0) <= bonus,
			"의뢰 중 '쌓임 +N' %d개 %s (쌓인 돈 %d)" % [banked.size(), banked.slice(0, 3), bonus])
	_check(bonus > 0 and Trip.route_id(s, 0, b) == "long" and town._long_label.is_visible_in_tree() and town._long_label.text == line_want,
			"달린 뒤 보너스 %d 노선 '%s', 줄 보임 %s (화면 %s, 창 %s) '%s' (기대 '%s')" % [bonus, Trip.route_id(s, 0, b), town._long_label.is_visible_in_tree(),
			town.view, [m.ending.visible, m.ask.visible, m.popup.visible], town._long_label.text, line_want])
	print("    달린 뒤 의뢰 줄: '%s'" % town._long_label.text)
	var big0: int = town.long_done_shown.size()
	var money0: int = s.money
	var events: Array = LongJob.tick(s, b, LongJob.left_seconds(s, b) + 1.0, m.rng)   # 준비: 남은 켜 둔 시간이 지남 (알림은 state → main이 띄움)
	await _frames(2)
	var done: Array = events.filter(func(e): return e["type"] == "long_done")
	var pay: int = done[0]["pay"] if not done.is_empty() else -1
	var want := "장거리 의뢰 완료! +%s" % Fmt.money(pay)
	var got: Array = town.long_done_shown.slice(big0)
	_check(not done.is_empty() and done[0]["bonus"] == bonus and s.money - money0 == pay and got == [want]
			and town.tier_label.is_visible_in_tree() and town.tier_label.text == "장거리 의뢰 완료!" and town.tier_sub.text == "+" + Fmt.money(pay)
			and m.canvas_rect.encloses(town.tier_label.get_global_rect()),
			"완료: 큰 글 %s (기대 ['%s']) 보임 %s '%s' / '%s', 쌓인 돈 %s → 받은 돈 %s (돈 +%s)" % [got, want, town.tier_label.is_visible_in_tree(), town.tier_label.text,
			town.tier_sub.text, bonus, pay, s.money - money0])
	_check(not LongJob.active(s) and not town._long_label.visible and not m.screen.quit_held,
			"완료 뒤 의뢰 %s 줄 %s 붙잡음 %s" % [LongJob.active(s), town._long_label.visible, m.screen.quit_held])
	print("    완료: 쌓인 몫 %s → 세금 떼고 %s '%s'" % [Fmt.money(bonus), Fmt.money(pay), want])


# ---------------- ⑩ U94 [포기] ----------------

func _give_up() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	var a = m.ask
	await _drive()
	_check(await Walk.take_long(self, m), "포기 확인: 의뢰를 못 받음")
	s.long_bonus = 12345   # 준비: 쌓인 돈 (달린 것처럼)
	await _frames(2)
	var gb: Button = town.give_up_button
	_check(gb.is_visible_in_tree(), "[포기]가 안 보임")
	var lost := Fmt.money(12345)
	_click(gb.get_global_rect().get_center())
	await _frames(2)
	var text := "포기하면 쌓인 돈 %s 전부를 못 받아요. 포기할까요?" % lost
	_check(a.visible and a.reason == "give_up" and a._title.text == "장거리 의뢰 포기" and a._text.text == text and a.yes_button.text == "포기하기"
			and a.no_button.text == "취소" and m.canvas_rect.encloses(a.get_global_rect()),
			"포기 창 %s (%s) '%s' / '%s' [%s] [%s] (기대 '%s')" % [a.visible, a.reason, a._title.text, a._text.text, a.yes_button.text, a.no_button.text, text])
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	_check(not a.visible and LongJob.active(s) and LongJob.bonus_so_far(s) == 12345, "[취소] 뒤 창 %s 의뢰 %s 쌓인 돈 %d" % [a.visible, LongJob.active(s), LongJob.bonus_so_far(s)])
	_click(gb.get_global_rect().get_center())
	await _frames(2)
	Save.delete_file(TEST_SAVE)
	var log0: int = town.notices_shown.size() + town._notice_queue.size()
	var money0: int = s.money
	_click(a.yes_button.get_global_rect().get_center())
	await _frames(3)
	var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
	var want := "장거리 의뢰 실패: 쌓인 돈 %s 전부를 못 받았어요" % lost
	var saved = _saved_state()
	_check(not a.visible and not LongJob.active(s) and s.money == money0 and got.has(want) and saved != null and not LongJob.active(saved)
			and not town._long_label.visible and not gb.visible and not m.screen.quit_held,
			"[포기하기] 뒤 창 %s 의뢰 %s 돈 %+d 알림 %s (기대 '%s') 저장 %s 줄 %s [포기] %s 붙잡음 %s" % [a.visible, LongJob.active(s), s.money - money0, got, want,
			saved != null and not LongJob.active(saved), town._long_label.visible, gb.visible, m.screen.quit_held])
	print("    포기: '%s' → '%s'" % [a._text.text, want])


# ---------------- ⑦ ----------------

func _fit(en: bool) -> void:
	var a = m.ask
	await _drive()
	_check(Walk.ring_long(m), "크기 확인: 전화가 안 옴")
	await _frames(2)
	_click(m.town.rush_button.get_global_rect().get_center())
	await _frames(2)
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(a.visible and m.canvas_rect.encloses(a.get_global_rect()), "%s 전화 창 %d배 %s 캔버스 %s" % ["en" if en else "ko", k, a.get_global_rect(), m.canvas_rect])
	if en:
		en_texts.append_array([a._title.text, a._text.text, a._note.text, a.yes_button.text, a.no_button.text])
	_click(a.yes_button.get_global_rect().get_center())
	await _frames(2)
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(a.visible and a.reason == "quit" and m.canvas_rect.encloses(a.get_global_rect()), "%s 경고 창 %d배 %s" % ["en" if en else "ko", k, a.get_global_rect()])
	if en:
		en_texts.append_array([a._title.text, a._text.text, a.yes_button.text, a.no_button.text, m.town._long_label.text, m.town.give_up_button.text])
	root.size = BIG_SIZE
	_click(a.no_button.get_global_rect().get_center())
	await _frames(2)
	var log0: int = m.town.long_done_shown.size()
	LongJob.tick(m.state, m.balance, LongJob.left_seconds(m.state, m.balance) + 1.0, m.rng)   # 준비: 의뢰를 끝냄
	await _frames(2)
	if en:   # 이 언어로 뜬 완료 글만 (U94 가운데 큰 글)
		en_texts.append_array(m.town.long_done_shown.slice(log0))


# ---------------- ⑨ U26 지역 ----------------

## 지역마다: 이름, 작은 그림 (thumb), 의뢰가 끝난 뒤 그 지역 맵 키로 장거리 바퀴 (준비: town.long_map·lap_route) → 옆 화면 조각·색
func _regions() -> void:
	var b = m.balance
	var s = m.state
	var town = m.town
	var side = town.side
	var names := []
	await _drive()
	if side:   # 그림 11차: 빌리던 고속도로 조각마다 그 지역 진짜 그림·manifest 항목을 읽나
		var raw: Dictionary = side.read_manifest(side.dir + "manifest.json")["files"]
		var h1_names: Array = raw.keys().filter(func(n): return String(n).begins_with("h1_"))
		for head: String in Feel.SIDE_BORROW:
			var missing := []
			for hn: String in h1_names:
				var n: String = head + hn.substr(2)
				var t: Texture2D = side.tex(n)
				if not raw.has(n) or t == null or t.resource_path != side.dir + n + ".png" or side.tint_of(n) != Color.WHITE:
					missing.append("%s (manifest %s, 파일 %s, 색 %s)" % [n, raw.has(n), t.resource_path if t else "없음", side.tint_of(n)])
			_check(h1_names.size() >= 10 and missing.is_empty(), "%s: 고속도로 조각 %d개 중 진짜 그림이 아닌 것 %s" % [head, h1_names.size(), missing])
		print("    진짜 그림: c1·x1·n1 각각 %d조각 (고속도로 조각마다 그 지역 파일·manifest, 흰색)" % h1_names.size())
	for j: Dictionary in b.long_jobs:
		var id: String = j["id"]
		names.append(Fmt.job_name(id))
		var key: String = Feel.SIDE_LONG_JOBS.get(id, "")
		_check(key != "", "지역 '%s'가 Feel.SIDE_LONG_JOBS에 없음" % id)
		if side == null or key == "":
			continue
		var head: String = Feel.SIDE_VILLAGES[Feel.SIDE_ROUTE_VILLAGES[key]["villages"][0]][1]
		var want_tint := Color.WHITE   # 그림 11차 뒤로는 모든 지역이 제 그림 (빌린 색 없음)
		var thumb: Array = side.thumb(key)
		_check(thumb.size() >= 5 and thumb.all(func(p): return p[2] == want_tint), "%s 작은 그림 %d층, 색 %s (기대 %s)" % [id, thumb.size(), thumb.map(func(p): return p[2]).slice(0, 2), want_tint])
		town.long_map = key   # 준비: 그 지역 의뢰의 장거리 바퀴 (의뢰는 끝난 상태라 main이 안 바꿈)
		s.truck(0).lap_route = "long"
		side.cut()
		await _frames(3)
		for k in 3:   # 다듬기 26 준비: 앞 칸들이 남긴 땅이 터널 안·앞이면 (화면이 터널 조각뿐) 그 터널 뒤로 옮겨 봄
			if not side.pieces_shown.any(func(pc): return pc[0] == "row" and String(pc[2]).contains("tunnel")):
				break
			var rw: Array = side._layer("row")
			var tn: Array = side._tunnel_near(side.travel * rw[1], side._piece_w(rw))
			if tn.is_empty():
				break
			side.travel = (tn[0] + tn[1] + 1) * side._piece_w(rw) / rw[1]
			side.cut()
			await _frames(3)
		var rows: Array = side.pieces_shown.filter(func(pc): return pc[0] == "row").map(func(pc): return String(pc[2]))
		var mine: Array = rows.filter(func(n): return n.begins_with(head + "_"))
		_check(side.route_now == key and not mine.is_empty() and side.tint_of(mine[0]) == want_tint,
				"%s 옆 화면 노선 '%s' 조각 %s (그 지역 것 %s), 색 %s (기대 %s)" % [id, side.route_now, rows, mine, side.tint_of(mine[0]) if not mine.is_empty() else null, want_tint])
	_check(names == ["고속도로", "해안도로", "사막", "설산 고개"], "지역 이름 %s" % [names])
	print("    지역: %s" % [names])
	s.truck(0).lap_route = ""
	town.long_map = "long"
	if side:
		side.cut()
	await _frames(2)


# ---------------- 도우미 ----------------

## 큰 운전 화면으로 (Walk.to_drive는 가게에서 마을까지만 → 마을이면 [뒤로] 한 번 더)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)
	_check(m.view == m.View.DRIVE and m.is_full(), "운전 화면으로 못 감 (화면 %s)" % m.view)


func _saved_state():
	var r := Save.read_file(TEST_SAVE, m.balance)
	return r["state"] if r["status"] == Save.Status.OK else null


func _untranslated(x: String) -> bool:
	for prefix in ["LONG_", "NOTICE_", "TOWN_", "OFFICE_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(ok: bool, what: String) -> void:
	if not ok:
		_now.append(what)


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
