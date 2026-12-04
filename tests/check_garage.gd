## 큰 화면 차고 자동 확인 (v1 3단계 → v3 U2 ② → v10a 창 틀): 진짜 게임 화면(main.tscn)에 진짜 키·마우스 입력을 넣어서 확인한다.
## - 작은 창: 차고 안 보임, 치트 F1~F6, "+돈"·"스페어 엔진 +1" 글자가 180x270 안, 복귀 팝업은 큰 화면을 열 때
## - 작은 창 → 마을 → 정비소 클릭 → 큰 화면 가게 (v10c 정비소 [강화]·[상점] + [설정] + [작게])
## - ② +0~+29 강화 비용이 Economy.enhance_cost와 같음, 스페어 표시 (U33 "필요/가진 수": +18 스페어 0 = 빨간 "스페어 1/0", 사면 "1/1",
##   퍼지면 줄면서 깜빡, +15 = "스페어 0/0 · 이 단계는 안 퍼져요"),
##   +18에서 스페어 0이면 강화 버튼 꺼짐 + 이유 글, 스페어를 사면(진짜 클릭) 켜짐,
##   퍼지면 스페어 −1·+15·통계 +1·트럭 계속 달림, 강화 직후 저장
## - 강화 뜸·결과·통계, 큰 화면 3배 이상(1440x810 / 1920x1080 / 2560x1440 / 3440x1440) + 창 모드에서 아무렇게나 바꾼 크기에서
##   차고·버튼이 캔버스(정수배, 남는 곳 검정) 안에 다 들어오고 서로 안 겹치나 (2배 960x540에서 넘치는 것은 check_v10a [참고])
## - [설정] → 전체 화면 / 창 모드 고르기 (기본 창 모드), [작게] → 작은 창
## 화면 없는 실행에서는 창 크기가 안 바뀌므로, 화면이 바뀔 때 이 스크립트가 창 크기를 대신 바꿔 준다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_garage.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const EngineTab = preload("res://scripts/ui/engine_tab.gd")
const Road = preload("res://scripts/ui/road.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const TEST_SAVE := "user://test_town_garage.json"
const TEST_SETTINGS := "user://test_garage_settings.cfg"   ## [설정]에서 고른 값이 저장되는 곳 (진짜 설정 말고)
const FULL_SIZES := [Vector2i(1440, 810), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3440, 1440)]
const WINDOWED_SIZES := [Vector2i(1500, 1000), Vector2i(1700, 900), Vector2i(2000, 1200), Vector2i(1500, 1300)]

var m: Node
var fails := PackedStringArray()
var checks := 0
var full_size := Vector2i(1600, 900)   ## 큰 화면일 때 창 크기 (창 담당 대신)


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")   # 아래에서 한국어 글자를 비교함 (OS 언어와 상관없이)
	root.size = Feel.SMALL_CANVAS
	# 진짜 설정 파일(user://settings.cfg)을 안 건드리게 (screen_mode.gd의 settings_path. 없으면 아무 일 없음)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	m = load(MAIN_SCENE).instantiate()
	Save.delete_file(TEST_SAVE)
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else full_size)
	await _frames(3)
	var b = m.balance
	var p = m.panel
	var t = m.state.truck(0)

	# 1) 작은 창: 운전 장면만, 차고 안 보임
	_check(m.screen.mode == ScreenMode.Mode.SMALL, "처음 화면이 작은 창이 아님")
	_check(not p.visible, "작은 창인데 차고가 보임")
	_check(not m.small_button.visible and not m.settings_button.visible, "작은 창인데 [작게]/[설정]이 보임")
	_check_small("처음")

	# 1-2) 작은 화면에서도 치트 F1~F6
	_key(KEY_F4)
	await _frames(1)
	_check(t.star == 1, "작은 화면 F4: 단계 %d" % t.star)
	var money0: int = m.state.money
	_key(KEY_F1)
	await _frames(1)
	_check(m.state.money - money0 >= int(Trip.hourly_income(b, m.state, 0)), "작은 화면 F1: 돈 %d → %d" % [money0, m.state.money])
	_key(KEY_F6)
	await _frames(1)
	_check(m.state.spares == 1, "작은 화면 F6: 스페어 %d개 (기대 1)" % m.state.spares)
	_key(KEY_F5)
	await _frames(2)
	_check(m.state.spares == 0 and t.star == 1, "작은 화면 F5(+1): 스페어 %d개, 단계 %d (기대 0개, +1 그대로)" % [m.state.spares, t.star])
	var lap0: float = Trip.lap_progress(b, m.state, 0)
	var parcels0: int = m.parcels_total
	await _frames(20)
	_check(not m.town.truck._smoke.is_empty(), "작은 창 F5: 퍼짐 연기가 안 남")
	var smoke: Rect2 = m.town.truck.smoke_rect()
	_check(smoke.has_area() and Rect2(Vector2.ZERO, Vector2(Feel.SMALL_CANVAS)).intersects(smoke), "작은 창 연기 자리가 캔버스 밖: %s" % smoke)
	_check_small("퍼짐 연기")
	_key(KEY_F2)
	await _frames(1)
	_check(Engine.time_scale == Feel.CHEAT_TIME_SCALE, "작은 창 F2: 배속이 안 켜짐")
	await create_timer(0.5, true, false, true).timeout   # 진짜 0.5초 = 게임 30초
	_check(Trip.lap_progress(b, m.state, 0) != lap0 or m.parcels_total > parcels0, "작은 창 F5 뒤에도 트럭이 계속 달려야 함")
	_key(KEY_F2)
	await _frames(1)
	_check(Engine.time_scale == 1.0, "작은 화면 F2 두 번: 배속이 안 꺼짐")
	_key(KEY_F3)
	await _frames(1)
	t = m.state.truck(0)
	_check(t.star == 0 and m.state.spares == 0 and m.state.money < Trip.parcel_pay(b, m.state, 0) * 2, "작은 화면 F3: 처음 상태가 아님")
	m.state.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # 준비: F3 뒤 새 상태도 시골 1위는 한 것으로 (v11 U61: 단계를 올리면 시골 1위 축하 창이 [설정]을 가림)
	m.state.master_unlocked = true   # 준비: F3 뒤 새 상태도 명장이 열린 채로 (v6b~v8: 요일 고르기 창이 버튼을 가려서. v9는 창 없이 전화 아이콘만, 난수 순서가 그대로이게 둠)
	_check(m.screen.mode == ScreenMode.Mode.SMALL and not p.visible, "치트 키를 눌렀더니 작은 화면이 아니게 됨")

	# 1-3) 복귀 팝업: 작은 창에서는 안 뜨고(글자를 줄임) 큰 화면을 처음 열 때 캔버스 가운데. [확인]은 팝업만 닫음 (작은 창으로 안 감)
	m.offline_report = { "money": 1234000, "parcels": 1234, "spares": 1, "hours": 8.0, "xp": 0, "full": true, "ignored": false, "away_seconds": 7.99 * 3600.0 }
	m._open_return_popup("")
	await _frames(2)
	_check(not m.popup.visible, "작은 창에 복귀 팝업이 뜸")
	Walk.tap_small(self, m)
	await _frames(3)
	_check(m.screen.mode == ScreenMode.Mode.FULL and m.popup.visible and m.canvas_rect.encloses(m.popup.get_rect()), "큰 화면을 열었는데 복귀 팝업이 캔버스 안에 안 뜸: %s" % m.popup.get_rect())
	var ok_button: Button = m.popup.find_children("*", "Button", true, false)[0]
	_click(ok_button.get_global_rect().get_center())
	await _frames(2)
	_check(not m.popup.visible, "팝업 [확인]을 눌렀는데 안 닫힘")
	_check(m.screen.mode == ScreenMode.Mode.FULL, "팝업 [확인]을 눌렀더니 작은 창으로 감")
	await Walk.to_small(self, m)

	# 1-4) "+금액"·"스페어 엔진 +1" 글자: 트럭 위에서 떠오름, 작은 창 180x270 안
	for i in 5:
		m.town.show_spare()
		m.town.show_payout(85)
	await _frames(1)
	var small_win := Rect2(Vector2.ZERO, Vector2(Feel.SMALL_CANVAS))
	for l: Label in m.town.payouts():
		var r := Rect2(l.position, l.get_combined_minimum_size())
		_check(small_win.encloses(r) and r.position.y - float(l.get_meta(&"rise")) >= -0.5, "작은 창 '%s' 글자가 창 밖으로 나감: %s" % [l.text, r])

	# 2) 작은 창 → 마을 → 정비소 클릭 → 큰 화면 정비소 [강화] (v10c)
	await Walk.open_tab(self, m, "car_center", "enhance")
	_check(m.screen.mode == ScreenMode.Mode.FULL, "마을 정비소를 클릭했는데 큰 화면이 아님")
	_check(p.visible and p.building == "car_center" and m.small_button.visible and m.settings_button.visible, "큰 화면인데 정비소/[작게]/[설정]이 안 보임")
	m.state.money = 0
	await _frames(1)
	_check(p.engine._enhance_button.visible and p.engine._enhance_button.disabled, "0원인데 강화 버튼이 눌림 상태")
	_check(p.engine._wait.visible and p.engine._wait.text.begins_with("강화 비용 부족 · 약 "), "돈 모자랄 때 '강화 비용 부족 · 약 N분 뒤 가능'이 없음: '%s'" % p.engine._wait.text)
	# 스페어 사기 버튼은 정비소 [상점] 탭에 (v10c)
	await Walk.open_tab(self, m, "car_center", "store")
	_check(p.engine._spare_button.is_visible_in_tree() and p.engine._spare_button.disabled, "0원인데 정비소 [상점] 스페어 사기 버튼이 눌림 상태")
	await Walk.open_tab(self, m, "car_center", "enhance")
	_check(m.canvas_rect == Rect2(DesktopWindow.canvas_rect(full_size, Feel.BIG_CANVAS, DesktopWindow.big_scale(full_size))),
			"큰 화면 캔버스가 정수배 가운데가 아님: %s" % m.canvas_rect)
	# 건물 화면 왼쪽(NPC 자리)을 클릭해도 아무 일 없음 (작은 창으로 안 감, 건물 화면도 그대로)
	_click(m.canvas_rect.position + Vector2(60, 200) * m.canvas_scale)
	await _frames(2)
	_check(m.screen.mode == ScreenMode.Mode.FULL and p.building == "car_center" and m.view == m.View.SHOP, "가게 왼쪽(NPC·대화창)을 클릭했더니 화면이 바뀜")
	_check_layout("큰 화면 처음")

	# 3) F4로 +0 → +30. 단계마다 비용 = Economy.enhance_cost, 퍼질 수 있으면 스페어 없을 때 이유 글
	var cost_ok := true
	var spare_rule_ok := true
	var preview_bad := []   # v11 U12: "속도 ×지금 →" "×성공하면" "시간당 수익 +N.N%" = Enhance.preview, 막대 채운 칸 = 단계, 굵은 눈금 = power_gain이 바뀌는 칸
	var ticks := []
	for k in range(1, b.power_gain.size()):
		if b.power_gain[k] != b.power_gain[k - 1]:
			ticks.append(k)
	var shown_lines := []
	for star in range(0, b.max_star):
		_preview_check(star, ticks, preview_bad, shown_lines)
		_check(t.star == star, "F4 %d번째: 단계 %d (기대 %d)" % [star, t.star, star])
		var want_cost := tr("GARAGE_COST") % Fmt.money(Economy.enhance_cost(b, star, m.state))
		if p.engine._cost.text != want_cost:
			cost_ok = false
			print("    +%d 비용 글자 '%s' (기대 '%s')" % [star, p.engine._cost.text, want_cost])
		var danger: bool = b.destroy[star] > 0.0
		var spare_block: bool = Enhance.block_reason(m.state, b, 0) == Enhance.Block.NO_SPARE   # v11 U82 경고는 한 줄: 스페어 필요가 먼저, "퍼지면 +15"는 [?] 창
		_check(p.engine._danger.visible == (danger and not spare_block) and p.engine._danger_note.visible == danger
				and p.engine.detail_lines().has(p.engine._danger_note.text) == danger,
				"+%d: '퍼질 확률'·'퍼지면 스페어로 +15' 표시가 %s여야 함" % [star, "보임" if danger else "숨김"])
		if danger != (p.engine._wait.visible and p.engine._wait.text == tr("GARAGE_NEED_SPARE") and p.engine._enhance_button.disabled):
			spare_rule_ok = false
			print("    +%d 스페어 0개: 버튼 꺼짐 %s, 이유 글 '%s'" % [star, p.engine._enhance_button.disabled, p.engine._wait.text])
		_check(p.engine._chances.text.contains("성공"), "+%d: 확률 줄이 비어 있음" % star)
		_check(m.canvas_rect.encloses(p.get_global_rect()), "+%d: 차고가 캔버스 밖으로 나감 %s" % [star, p.get_global_rect()])
		_key(KEY_F4)
		await _frames(1)
	_report(cost_ok, "② +0~+%d 강화 비용 글자 = Economy.enhance_cost" % (b.max_star - 1))
	_report(spare_rule_ok, "② 퍼질 수 있는 단계(+18~)에서만 스페어 0개면 강화 버튼 꺼짐 + 이유 글 '%s'" % tr("GARAGE_NEED_SPARE"))
	_preview_check(b.max_star, ticks, preview_bad, shown_lines)
	_report(preview_bad.is_empty() and ticks.size() > 0,
			"② U12 [강화] +0~+%d: 속도 줄·시간당 수익 줄 = Enhance.preview (최고 단계는 지금 배수만), 엔진 힘 막대 %d칸 채운 칸 = 단계, 굵은 눈금 칸 %s = power_gain이 바뀌는 칸, 다음 칸 깜빡임 (움직임 줄이기면 켜 둔 채) %s %s" % [
			b.max_star, b.max_star, ticks, shown_lines, preview_bad.slice(0, 4)])
	_check(t.star == b.max_star, "F4를 30번 눌렀는데 +30이 아님: %d" % t.star)
	_check(not p.engine._enhance_button.visible and p.engine._title.text.contains("최대"), "+30인데 강화 버튼이 보이거나 '(최대)'가 없음")
	_key(KEY_F4)
	await _frames(1)
	_check(t.star == b.max_star, "+30에서 F4를 더 눌렀더니 넘어감: %d" % t.star)

	# 4) +18: 돈은 넉넉, 스페어 0 → 버튼 꺼짐 + 이유 글. 눌러도 아무 일 없음
	t.star = 18
	m.state.spares = 0
	m.state.money = Economy.enhance_cost(b, 18, m.state) + Economy.spare_price(b)
	await _frames(1)
	var blocked: bool = p.engine._enhance_button.disabled and p.engine._wait.visible and p.engine._wait.text == tr("GARAGE_NEED_SPARE")
	var before_block: int = t.success_count + t.fail_count + t.destroy_count
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _frames(2)
	blocked = blocked and not m.enhancing and t.success_count + t.fail_count + t.destroy_count == before_block
	_report(blocked and p.engine._spares.text == "스페어 1/0" and p.engine._spares.get_theme_color("font_color") == Feel.COLOR_DANGER
			and p.engine.to_car_button.is_visible_in_tree(),
			"② +18 스페어 0개: 강화 버튼 꺼짐 + 이유 글 '%s', 눌러도 강화 안 됨, 개수 표시 '%s'" % [p.engine._wait.text, p.engine._spares.text])

	# 5) 정비소 [상점]에서 스페어 사기 버튼을 진짜로 클릭 → 스페어 1개, [강화] 버튼 켜짐
	await Walk.open_tab(self, m, "car_center", "store")
	_check(not p.engine._spare_button.disabled, "+18: 스페어값이 있는데 [상점] 사기 버튼이 꺼짐")
	_click(p.engine._spare_button.get_global_rect().get_center())
	await _frames(2)
	var car_result: String = p.engine._car_result.text
	await Walk.open_tab(self, m, "car_center", "enhance")
	var cost18 := Economy.enhance_cost(b, 18, m.state)
	_report(m.state.spares == 1 and m.state.money >= cost18 and m.state.money < cost18 + Economy.spare_price(b) and p.engine._spares.text == "스페어 1/1"
			and p.engine._spares.get_theme_color("font_color") == Feel.COLOR_TEXT and not p.engine._enhance_button.disabled and not p.engine._wait.visible and car_result.contains("스페어"),
			"② 정비소 [상점] 스페어 사기 클릭 → 스페어 %d개 ('%s'), 돈 −%s, [강화] 버튼 켜짐, 결과 '%s'" % [
			m.state.spares, p.engine._spares.text, Fmt.money(Economy.spare_price(b)), car_result])
	_check(Save.read_file(TEST_SAVE, b)["state"].spares == 1, "스페어를 산 뒤 바로 저장이 안 됨")

	# 6) 퍼짐: 다음 굴리기가 퍼짐이 나오게 씨앗을 골라 진짜로 클릭 → 스페어 −1, +15, 통계 +1, 트럭 계속 달림
	# 뜸 동안 배송이 나면 같은 난수 생성기(스페어 드랍)를 써서 결과가 바뀜 → 그동안 게임 시간을 멈춤 (뜸은 진짜 시간)
	m.suspense_scale = 0.05
	Engine.time_scale = 0.0
	_seed_for(Enhance.Result.DESTROY, 18)
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()
	Engine.time_scale = 1.0
	await _frames(1)
	var smoked: bool = not m.town.truck._smoke.is_empty()   # 퍼진 바로 뒤 (연기는 1.6초라 아래 한 바퀴 기다린 뒤엔 사라졌을 수 있음)
	var saved = Save.read_file(TEST_SAVE, b)["state"]
	var want15 := "스페어 1/0" if Enhance.needs_spare(b, b.broken_drop_to) else "스페어 0/0 · 이 단계는 안 퍼져요"
	_report(m.state.spares == 0 and t.star == b.broken_drop_to and t.destroy_count == 1 and p.engine._spares.text == want15
			and p.engine.blink != null and p.engine.blink.is_valid()
			and p._result.text == tr("RESULT_DESTROY") and p._result_note.text.split("
")[0] == tr("RESULT_DESTROY_NOTE") % [b.broken_drop_to, 0],   # v11 U107 둘째 줄 "다시 +18까지 오르는 데 약 N"
			"② 퍼짐 → 스페어 %d개 ('%s', 기대 '%s', 깜빡 %s), +%d, 퍼짐 %d번, 결과 '%s' / '%s'" % [m.state.spares, p.engine._spares.text, want15,
			p.engine.blink != null and p.engine.blink.is_valid(), t.star, t.destroy_count, p._result.text, p._result_note.text])
	_report(saved.truck(0).star == b.broken_drop_to and saved.spares == 0, "강화 직후 저장 (저장 파일: +%d, 스페어 %d개)" % [saved.truck(0).star, saved.spares])
	var parcels1: int = m.parcels_total
	var lap_s: float = Trip.lap_seconds(b, m.state, 0)
	var at0 := "%s %.1f / %.1f초" % [Trip.phase(b, m.state, 0), t.lap_clock, lap_s]
	var c0: float = t.lap_clock
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	var t_end := Time.get_ticks_msec() + int(lap_s / Feel.CHEAT_TIME_SCALE * 1000.0) + 500   # 다듬기 26: 한 바퀴 안 (전엔 게임 30초. 싣기·긴 바퀴 처음이면 30초 안에 배송이 없을 수 있음)
	while m.parcels_total == parcels1 and Time.get_ticks_msec() < t_end:
		await process_frame
	Engine.time_scale = 1.0
	_report(m.parcels_total > parcels1,
			"② 퍼진 뒤에도 트럭이 계속 달리고 배송함 (고장 상태 없음): 한 바퀴 안에 배송 %d건 (처음 %s, 바퀴 시계 %.1f → %.1f)" % [m.parcels_total - parcels1, at0, c0, t.lap_clock])
	_check(smoked, "퍼졌는데 연기가 안 남")

	# 7) 강화 버튼을 진짜로 클릭 → 뜸 → 결과 반영, 통계. 결과 글자는 v0 패널보다 크게
	await create_timer(Feel.DESTROY_SHAKE_DURATION, true, false, true).timeout   # 퍼짐 흔들림이 끝나야 버튼 자리가 맞음
	m.suspense_scale = 1.0
	m.state.money = 1000000000000
	m.state.spares = 10
	await _frames(3)   # 이유 줄이 사라져 버튼 자리가 바뀜 → 다시 배치된 뒤에 누름
	for i in 5:
		var before: int = t.success_count + t.fail_count + t.destroy_count
		_click(p.engine._enhance_button.get_global_rect().get_center())
		await _frames(1)
		_check(m.enhancing and p.engine._enhance_button.disabled, "%d번째: 누른 뒤 뜸(버튼 잠김)이 없음" % i)
		_check(t.success_count + t.fail_count + t.destroy_count == before, "%d번째: 뜸이 끝나기 전에 결과가 나옴" % i)
		_click(p.engine._enhance_button.get_global_rect().get_center())   # 뜸 중에 또 눌러도 무시돼야 함
		await _until_done()
		var after: int = t.success_count + t.fail_count + t.destroy_count
		_check(after == before + 1, "%d번째: 한 번 눌렀는데 횟수가 %d 늘어남" % [i, after - before])
	_check(p._result.text != "", "강화 결과가 안 보임")
	_check(p._result.get_theme_font_size("font_size") > Feel.PANEL_TEXT_SIZE, "결과 글자가 v0 패널보다 크지 않음")
	_check(p.engine._title.get_theme_font_size("font_size") > Feel.PANEL_TITLE_SIZE, "차고 제목이 v0 패널보다 크지 않음")
	# 흔들림 연출(진짜 시간)이 끝날 때까지 기다림. 흔들리는 동안은 화면 전체가 조금씩 밀려 있음
	await create_timer(maxf(Feel.DESTROY_SHAKE_DURATION, Feel.FAIL_SHAKE_DURATION) + 0.1, true, false, true).timeout
	await _frames(2)
	_check(m.position == Vector2.ZERO and p.position == p.home, "흔들림이 끝났는데 제자리로 안 돌아옴")
	await _success_then_drive()

	# 8) 여러 창 크기에서 차고가 가장 길 때 / +30일 때 다 들어오나
	for size in FULL_SIZES:
		await _check_states_at(size, "%dx%d" % [size.x, size.y])

	# 9) [설정] → (기본 창 모드) 전체 화면 → 창 모드 고르기 → 창 크기를 아무렇게나 바꿔도 안 깨짐 → 전체 화면으로 되돌리기
	full_size = Vector2i(1600, 900)
	root.size = full_size
	await _frames(3)
	_click(m.settings_button.get_global_rect().get_center())
	await _frames(2)
	var st = m.settings
	_check(st.visible, "[설정]을 눌렀는데 설정 화면이 안 뜸")
	_check(m.canvas_rect.encloses(st.get_global_rect()), "설정 화면이 캔버스 밖으로 나감: %s" % st.get_global_rect())
	_check(m.screen.full_style == ScreenMode.FullStyle.WINDOWED and st.windowed_button.button_pressed and not st.fullscreen_button.button_pressed,
			"설정 화면이 지금 값(기본 창 모드)을 안 보여줌")
	_click(st.fullscreen_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.screen.full_style == ScreenMode.FullStyle.FULLSCREEN and st.fullscreen_button.button_pressed, "[전체 화면]을 눌렀는데 전체 화면이 아님")
	_click(st.windowed_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.screen.full_style == ScreenMode.FullStyle.WINDOWED, "[창 모드]를 눌렀는데 screen.full_style이 창 모드가 아님")
	_check(st.windowed_button.button_pressed and not st.fullscreen_button.button_pressed, "[창 모드]가 고른 상태로 안 보임")
	for size in WINDOWED_SIZES:
		full_size = size
		root.size = size
		await _frames(3)
		_check_layout("창 모드 %dx%d" % [size.x, size.y])
		_check(m.canvas_rect.encloses(st.get_global_rect()), "창 모드 %dx%d: 설정 화면이 캔버스 밖으로 나감" % [size.x, size.y])
	full_size = Vector2i(1600, 900)
	root.size = full_size
	await _frames(2)
	_click(st.fullscreen_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.screen.full_style == ScreenMode.FullStyle.FULLSCREEN, "[전체 화면]을 눌렀는데 전체 화면이 아님")
	_click(st.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not st.visible, "[닫기]를 눌렀는데 설정 화면이 안 닫힘")

	# 10) [작게] → 작은 창. 돈·단계는 그대로
	var star_before: int = t.star
	var money_before: int = m.state.money
	_click(m.small_button.get_global_rect().get_center())
	await _frames(2)
	_check(m.screen.mode == ScreenMode.Mode.SMALL, "[작게]를 눌렀는데 작은 창이 아님")
	_check(not p.visible and not m.settings.visible and not m.small_button.visible, "작은 창인데 차고/설정/[작게]가 보임")
	_check(t.star == star_before and m.state.money >= money_before, "화면을 바꿨더니 단계/돈이 바뀜")
	_check(m.canvas_scale == 1 and m.town.zoom == 1, "작은 창 배수가 1이 아님: %d" % m.canvas_scale)
	_check_small("[작게] 뒤")

	# 11) F3 → 처음부터
	_key(KEY_F3)
	await _frames(1)
	t = m.state.truck(0)
	# 돈: 그 한 프레임 사이에 배송이 끝나 몇 원 받았을 수 있음
	_check(t.star == 0 and m.state.money < Trip.parcel_pay(b, m.state, 0) * 2 and m.state.spares == 0 and t.success_count + t.fail_count + t.destroy_count == 0,
			"F3 뒤 처음 상태가 아님: +%d %d원 스페어 %d개" % [t.star, m.state.money, m.state.spares])

	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## 이 창 크기에서 차고가 가장 길 때(퍼질 수 있는 단계 + 스페어 없음 + "엔진 퍼짐!" 결과 두 줄), +30일 때 다 들어오나
func _check_states_at(size: Vector2i, tag: String) -> void:
	full_size = size
	root.size = size
	var b = m.balance
	var t = m.state.truck(0)
	t.star = 18
	m.state.spares = 0
	m.state.money = 0
	m.panel.show_result(tr("RESULT_DESTROY"), Feel.COLOR_DANGER, Feel.DESTROY_TEXT_SIZE, tr("RESULT_DESTROY_NOTE") % [b.broken_drop_to, 0] + "
" + tr("RESULT_CLIMB_BACK") % [18, "123시간 45분"])   # v11 U107 셋째 줄
	await _frames(3)
	_check_layout(tag + " +18 스페어 없음·돈 모자람·퍼짐 결과")
	t.star = b.max_star
	await _frames(3)
	_check_layout(tag + " +30")
	m.panel.clear_result()


## U12 [강화] 이 단계 (F4로 올린 뒤 한 프레임): 글자 = Enhance.preview, 막대
func _preview_check(star: int, ticks: Array, bad: Array, shown: Array) -> void:
	var e = m.panel.engine
	var pv := Enhance.preview(m.state, m.balance, 0)
	var at_max: bool = star >= m.balance.max_star
	var want := [tr("GARAGE_SPEED" if at_max else "GARAGE_SPEED_FROM") % Road.mult_text(pv["mult_now"]), tr("DRIVE_SPEED") % Road.mult_text(pv["mult_next"])]   # v11 U99 "시간당 수익 +N%" 줄은 뺌
	var got := [e._speed.text, e._speed_next.text]
	if star in [0, 9, 10, m.balance.max_star]:
		shown.append("+%d '%s %s'" % ([star] + (got if not at_max else [got[0], ""])))
	if got != want or e._speed_next.visible == at_max or not e._speed.is_visible_in_tree() or Array(e.detail_lines()).any(func(x): return x.begins_with(e._speed.text)) \
			or e._bar.star != star or e._bar.cells != m.balance.max_star or e._bar.ticks != ticks or not e._bar.is_visible_in_tree() \
			or (pv["mult_next"] <= pv["mult_now"]) != at_max or e._speed_next.get_theme_color("font_color") != Feel.COLOR_SETTING_GAIN_BETTER:
		bad.append("+%d: 글자 %s (기대 %s), 막대 %d칸 중 %d, 눈금 %s" % [star, got, want, e._bar.cells, e._bar.star, e._bar.ticks])
	var keep = Prefs.get_value("ui/reduce_motion")
	Prefs.set_value("ui/reduce_motion", false)
	var blinks: bool = EngineTab.PowerBar.lit_at(0.1) != EngineTab.PowerBar.lit_at(Feel.ENGINE_BAR_BLINK * 0.75)
	Prefs.set_value("ui/reduce_motion", true)
	var still: bool = EngineTab.PowerBar.lit_at(0.1) and EngineTab.PowerBar.lit_at(Feel.ENGINE_BAR_BLINK * 0.75)
	Prefs.set_value("ui/reduce_motion", keep)
	if star == 0 and not (blinks and still):
		bad.append("다음 칸 깜빡임 %s, 움직임 줄이기면 켜 둔 채 %s" % [blinks, still])


## U12: 강화 성공을 진짜로 눌러 → 글자가 새 단계 preview로 바뀜 → [뒤로] 마을 → [뒤로] 운전 화면이 처음 뜰 때 배수 글자가 한 번 튐 (마을 → 운전을 또 해도 안 튐) → 정비소로
func _success_then_drive() -> void:
	var p = m.panel
	var t = m.state.truck(0)
	var town = m.town
	Engine.time_scale = 0.0
	_seed_for(Enhance.Result.SUCCESS, t.star)
	var star0: int = t.star
	_click(p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()
	await _frames(2)
	var pv := Enhance.preview(m.state, m.balance, 0)
	var text_ok: bool = t.star > star0 and p.engine._speed.text == tr("GARAGE_SPEED_FROM") % Road.mult_text(pv["mult_now"]) \
			and p.engine._speed_next.text == tr("DRIVE_SPEED") % Road.mult_text(pv["mult_next"]) and p.engine._bar.star == t.star
	var pops0: int = town.speed_pops
	var tw0: Variant = town._speed_label.get_meta(&"pop_tween") if town._speed_label.has_meta(&"pop_tween") else null
	_click(m.back_button.get_global_rect().get_center())   # 가게 → 마을
	await _frames(2)
	var at_village: int = town.speed_pops
	_click(m.back_button.get_global_rect().get_center())   # 마을 → 운전
	await _frames(2)
	var at_drive: int = town.speed_pops
	# 튐이 시작됐나 = 새 커지기 트윈 (scale을 한 순간에 재면 TRANS_BACK이 1 아래로 내려가는 때에 걸려 프레임이 느린 PC에서 흔들림)
	var popped: bool = town._speed_label.has_meta(&"pop_tween") and town._speed_label.get_meta(&"pop_tween") != tw0
	_click(m.to_village_button.get_global_rect().get_center())
	await _frames(2)
	_click(m.back_button.get_global_rect().get_center())
	await _frames(2)
	Engine.time_scale = 1.0
	_report(text_ok and m.view == m.View.DRIVE and at_village == pops0 and at_drive == pops0 + 1 and popped and town.speed_pops == pops0 + 1,
			"② U12 강화 성공 +%d → +%d: 속도 줄 '%s %s'·막대 = 새 단계, 마을에선 안 튀고 운전 화면이 처음 뜰 때 배수 글자 한 번 튐 (%d → %d → %d), 마을 → 운전을 또 해도 그대로 %d" % [
			star0, t.star, p.engine._speed.text, p.engine._speed_next.text, pops0, at_village, at_drive, town.speed_pops])
	await Walk.open_tab(self, m, "car_center", "enhance")


## 이 단계에서 다음 굴리기가 want가 나오게 m.rng 씨앗을 고른다
func _seed_for(want: int, star: int) -> void:
	var probe := RandomNumberGenerator.new()
	for s in 100000:
		probe.seed = s
		if Enhance.roll(m.balance, star, probe) == want:
			m.rng.seed = s
			return


## 강화 뜸이 끝날 때까지 (최대 600프레임)
func _until_done() -> void:
	var waited := 0
	while m.enhancing and waited < 600:
		await process_frame
		waited += 1


func _report(ok: bool, text: String) -> void:
	_check(ok, text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])


## 큰 화면 배치: 차고·버튼이 캔버스(정수배, 3배 이상) 안에 다 들어오고 서로 안 겹치나
func _check_layout(tag: String) -> void:
	var canvas: Rect2 = m.canvas_rect
	var pr: Rect2 = m.panel.get_global_rect()
	var sb: Rect2 = m.small_button.get_global_rect()
	var gb: Rect2 = m.settings_button.get_global_rect()
	var bb: Rect2 = m.back_button.get_global_rect()
	_check(m.canvas_scale >= 3 and _win().encloses(canvas), "%s: 캔버스 %s (%d배)" % [tag, canvas, m.canvas_scale])
	_check(canvas.encloses(pr), "%s: 차고가 캔버스 밖으로 나감 %s (캔버스 %s)" % [tag, pr, canvas])
	_check(canvas.encloses(sb) and canvas.encloses(gb) and canvas.encloses(bb), "%s: [작게]/[설정]/[뒤로]가 캔버스 밖으로 나감" % tag)
	_check(not pr.intersects(sb) and not pr.intersects(gb) and not sb.intersects(gb) and not bb.intersects(pr), "%s: 버튼끼리 또는 차고와 겹침" % tag)
	if m.panel.engine.is_visible_in_tree():   # U12: 속도 줄·엔진 힘 막대가 판 폭 안 (판 안 세로 스크롤은 허용)
		for c: Control in [m.panel.engine._speed_row, m.panel.engine._bar]:   # v11 U84 덧 속도 줄은 다시 판에
			var r: Rect2 = c.get_global_rect()
			_check(r.size.x > 0.0 and r.position.x >= pr.position.x - 0.5 and r.end.x <= pr.end.x + 0.5, "%s: U12 %s가 판 폭 밖 %s (판 %s)" % [tag, c.get_class(), r, pr])
	_check(m.panel.ui_scale() >= Feel.GARAGE_SCALE * Feel.FULL_UI_SCALE_MIN - 0.001, "%s: 차고 배수가 너무 작음 %.2f" % [tag, m.panel.ui_scale()])
	if m._debug_label.visible:
		_check(_win().encloses(m._debug_label.get_global_rect()) or m._debug_label.get_global_rect().position.x >= 0.0,
				"%s: 디버그 줄이 창 밖" % tag)


## 작은 창: 돈 글자가 창 안에 보이고, 큰 화면 것(차고·버튼)은 안 보임
func _check_small(tag: String) -> void:
	var win := Rect2(Vector2.ZERO, Vector2(Feel.SMALL_CANVAS))
	_check(m.town._money_label.is_visible_in_tree() and win.encloses(m.town._money_label.get_global_rect()), "%s: 작은 창 돈이 창 안에 안 보임" % tag)
	_check(not m.panel.visible and not m.small_button.visible, "%s: 작은 창에 큰 화면 것이 보임" % tag)


func _win() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(root.size))


func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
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


func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails.append(what)
