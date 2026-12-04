## v11 U107 다듬기 23 가 묶음 완료 기준 (docs/PROTOTYPE_V11.md "U107", 약속 _reports/core_v11_c61.md 맨 위 표). 진짜 게임 화면(main.tscn), 진짜 프레임·클릭.
## 준비 (상하차 줄·단계·돈·씨앗)만 손으로.
## ① 상하차 0초 트럭 (Trip.unload_zero): 서는 곳에서 안 서고 (옆 화면 look이 "stop"이 안 됨) 지나가며 상자를 문 앞으로 던짐 (tossed_to 늘어남), "+$" 글은 그대로.
##    0초가 아니고 느리면 그대로 섬. 움직임 줄이기면 나는 상자 없이 문 앞에 놓인 상자만
## ② 퍼지면 결과 아래 둘째 줄 "다시 +18까지 오르는 데 약 N" (Economy.climb_back_hours), 처음 +18에 닿으면 알림 "처음 +18! 스페어 엔진을 받았어요…" + 스페어 +1
## ③ 장거리 의뢰 전화: 처음 울리는 동안 아이콘 흔들림·막대, 눌러 연 가운데 창에 [×]·"N분 안에" 글 없음, [×]·Esc로 닫아도 의뢰·아이콘 남음 (다시 안 열림),
##    처음 울림이 끝나면 흔들림·막대 없이 "!" 만, 아이콘을 누르면 다시 열리고 뒤늦게 [받기] 됨
## ④ 정비소 [+17까지 한 번에]: +17 아래에서 보이고 진짜 클릭 → Enhance.bulk_safe 한 번 (+17까지 또는 돈이 모자랄 때까지), 결과 한 줄 "+A → +B · 성공 N · 실패 M · 쓴 돈 $X"
##    (쓴 돈 = 줄어든 돈), +18 (퍼질 수 있는 단계)에서는 안 보임, 돈이 모자라면 꺼짐
## ⑤ en 글에 한글·키 없음
## (작은 창 트럭 옆 "+N"을 뺀 것은 check_enhance_fx ⑨)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_polish23.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_polish23.json"
const TEST_SETTINGS := "user://test_polish23_settings.cfg"
const BIG := Vector2i(1440, 810)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣]")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = BIG
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG)
	m.screen.enter_full()
	await _frames(3)
	await _toss()
	_report("① 상하차 0초면 안 서고 문 앞으로 상자를 던짐 ('+$' 그대로), 0초가 아니면 섬, 움직임 줄이기면 상자만 놓임")
	await _destroy()
	_report("② 퍼지면 '다시 +18까지 오르는 데 약 N' 줄, 처음 +18이면 스페어 +1·알림")
	await _long_call()
	_report("③ 장거리 의뢰: 처음 울림만 흔들림·막대, 가운데 창 [×]·Esc로 닫아도 아이콘에 남음 ('!'), 다시 열고 뒤늦게 받기, 'N분 안에' 글 없음")
	await _bulk()
	_report("④ 정비소 [+17까지 한 번에] → bulk_safe 한 번, '+A → +B · 성공 N · 실패 M · 쓴 돈', +18에선 안 보임, 돈 모자라면 꺼짐")
	await _en()
	_report("⑤ en 글에 한글·키 없음")
	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 큰 운전 화면에서 sec초 (진짜) 굴리며 [멈춘 프레임 수, 던진 수, "+$" 수, 날던 상자 수, 놓인 상자 수]
func _drive(sec: float) -> Array:
	var side = m.town.side
	var stops := 0
	var t0: int = side.tossed_to.size()
	var p0: int = m.town.payouts_shown
	var fly := 0
	var rest := 0
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
		stops += 1 if side.look == "stop" else 0
		fly += side.fx_shown.filter(func(f): return f[0] == "parcel").size()
		rest += side.fx_shown.filter(func(f): return f[0] == "parcel_rest").size()
	return [stops, side.tossed_to.size() - t0, m.town.payouts_shown - p0, fly, rest]


func _toss() -> void:
	var s = m.state
	var b = m.balance
	var step: Dictionary = s.truck(0).part("side_step")
	await Walk.to_drive(self, m)
	await _frames(3)
	Engine.time_scale = 8.0
	var normal := await _drive(6.0)   # 준비 전: 상하차 0초 아님 (+0, 느림) → 섬
	step["grade"] = Setting.max_grade(b)   # 준비: 사이드 스텝 상하차 속도 줄 셋 (프로토타입)
	step["lines"] = [{ "option": "unload_speed", "grade": step["grade"] }, { "option": "unload_speed", "grade": step["grade"] }, { "option": "unload_speed", "grade": step["grade"] }]
	var zero := Trip.unload_zero(b, s, 0)
	await _frames(3)
	var side = m.town.side
	var zs: Array = await _drive(8.0)
	Prefs.set_value("ui/reduce_motion", true)
	await create_timer(1.5, true, false, true).timeout   # 켜기 전에 던져 날던 상자가 다 내려앉게
	var calm: Array = await _drive(8.0)
	Prefs.set_value("ui/reduce_motion", false)
	Engine.time_scale = 1.0
	print("    0초 아님 [선 프레임, 던짐, +$, 나는 상자, 놓인 상자] %s / 0초 (%s, 줄임 %s) %s / 움직임 줄이기 %s" % [normal, zero, Trip.unload_cut(b, s, 0), zs, calm])
	_check(zero and side.zero_unload and side.spray, "준비: 상하차 0초 %s, 옆 화면 zero_unload %s spray %s" % [zero, side.zero_unload, side.spray])
	_check(normal[0] > 0, "0초가 아닐 때 선 프레임 %d (기대 > 0)" % normal[0])
	_check(zs[0] == 0 and zs[1] >= 2 and zs[2] >= 2 and zs[3] > 0, "0초: 선 프레임 %d 던짐 %d '+$' %d 나는 상자 %d" % [zs[0], zs[1], zs[2], zs[3]])
	_check(calm[0] == 0 and calm[1] >= 2 and calm[3] == 0 and calm[4] > 0, "움직임 줄이기: 선 %d 던짐 %d 나는 상자 %d 놓인 상자 %d" % [calm[0], calm[1], calm[3], calm[4]])
	step["lines"] = []


func _destroy() -> void:
	var s = m.state
	var b = m.balance
	var p = m.panel
	var t = s.truck(0)
	var risky := Enhance.first_risky_star(b)
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	m.suspense_scale = 0.05
	Engine.time_scale = 0.0   # 뜸 동안 배송 난수가 안 끼게
	# 처음 +18: +17에서 성공 → 스페어 +1·알림
	t.star = risky - 1
	s.spares = 0
	s.money = 10 ** 12
	await _frames(3)   # [강화]가 켜지게 (판은 매 프레임 refresh)
	_seed_for(Enhance.Result.SUCCESS, risky - 1)
	Walk.click(self, p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()
	await _frames(3)
	var want_notice := "처음 +%d! 스페어 엔진을 받았어요: 퍼져도 한 번은 막아 줘요" % risky
	var told: Array = (m.town.notices_shown + m.town._notice_queue).filter(func(x): return x.contains(want_notice))   # 앞 알림이 떠 있으면 줄을 섬
	print("    +%d 성공: 단계 +%d 스페어 %d, 알림 %s" % [risky - 1, t.star, s.spares, told])
	_check(t.star == risky and s.spares == 1 and told.size() == 1, "처음 +%d: 단계 %d 스페어 %d 알림 %s" % [risky, t.star, s.spares, told])
	# 퍼짐 → 둘째 줄
	await create_timer(Feel.DESTROY_SHAKE_DURATION + 0.2, true, false, true).timeout
	_seed_for(Enhance.Result.DESTROY, risky)
	var from: int = t.star
	Walk.click(self, p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()
	await _frames(3)
	var hours := Economy.climb_back_hours(b, s, 0, from)
	var lines: PackedStringArray = p._result_note.text.split("\n")
	var want := "다시 +%d까지 오르는 데 약 %s" % [from, Fmt.away(hours * 3600.0)]
	print("    퍼짐 +%d → +%d: '%s' / %s (약 %.1f시간)" % [from, t.star, p._result.text, lines, hours])
	_check(p._result.text == tr("RESULT_DESTROY") and lines.size() == 2 and lines[1] == want and hours > 0.0 and p._result_note.is_visible_in_tree(),
			"퍼짐 결과 '%s' / %s (기대 둘째 줄 '%s')" % [p._result.text, lines, want])
	Engine.time_scale = 1.0
	m.suspense_scale = 1.0
	await create_timer(Feel.DESTROY_SHAKE_DURATION + 0.2, true, false, true).timeout


func _long_call() -> void:
	var s = m.state
	var b = m.balance
	var t = m.town
	await Walk.to_drive(self, m)
	await _frames(3)
	Engine.time_scale = 0.0
	s.company_stage = maxi(s.company_stage, 1)   # 준비: 장거리 의뢰가 오는 단계
	var rang := Walk.ring_long(m)
	await _frames(3)
	var icon = t.rush_button
	var fresh: Array = [icon.visible, icon.wiggle, icon.bar, icon.alert]
	Walk.click(self, icon.get_global_rect().get_center())
	await _frames(3)
	var ask = m.ask
	var opened: bool = ask.visible and ask.reason == "call" and ask.close_button.is_visible_in_tree()
	var note_off: bool = not ask._note.visible
	Walk.click(self, ask.close_button.get_global_rect().get_center())
	await _frames(5)
	var closed_x: bool = not ask.visible and LongJob.ringing(s) and icon.visible
	Walk.click(self, icon.get_global_rect().get_center())
	await _frames(3)
	var reopened: bool = ask.visible
	Walk.key(self, KEY_ESCAPE)
	await _frames(5)
	var closed_esc: bool = not ask.visible and LongJob.ringing(s) and m.is_full()
	LongJob.tick(s, b, b.long_ring_seconds + 5.0, m.rng)   # 처음 울림이 끝남 (의뢰는 다음 전화까지 남음)
	await _frames(3)
	var later: Array = [icon.visible, icon.wiggle, icon.bar, icon.alert, LongJob.ringing(s), LongJob.ring_left(s, b)]
	Walk.click(self, icon.get_global_rect().get_center())
	await _frames(3)
	var reopened2: bool = ask.visible and ask.reason == "call" and not ask._note.visible
	Walk.click(self, ask.yes_button.get_global_rect().get_center())
	await _frames(3)
	var taken: bool = LongJob.active(s)
	print("    울림 %s, 처음 [보임, 흔들림, 막대, !] %s, 창 %s ([×] %s, 'N분' 글 없음 %s), [×] 닫힘 %s, 다시 엶 %s, Esc 닫힘 %s, 처음 울림 뒤 %s, 다시 엶 %s, 뒤늦게 받기 %s" % [
			rang, fresh, opened, ask.close_button.visible, note_off, closed_x, reopened, closed_esc, later, reopened2, taken])
	_check(rang and fresh == [true, true, true, false], "처음 울림 [보임, 흔들림, 막대, !] %s" % [fresh])
	_check(opened and note_off and closed_x and reopened and closed_esc, "창 %s 글 없음 %s [×] %s 다시 %s Esc %s" % [opened, note_off, closed_x, reopened, closed_esc])
	_check(later[0] and not later[1] and not later[2] and later[3] and later[4] and reopened2 and taken, "처음 울림 뒤 %s, 다시 엶 %s, 받기 %s" % [later, reopened2, taken])
	LongJob.fail(s, b, "give_up")   # 뒤 확인에 안 끼게
	await _frames(3)
	Engine.time_scale = 1.0


func _bulk() -> void:
	var s = m.state
	var b = m.balance
	var p = m.panel
	var t = s.truck(0)
	var risky := Enhance.first_risky_star(b)
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	Engine.time_scale = 0.0
	t.star = 10
	s.money = Economy.enhance_cost(b, 10, s) - 1
	await _frames(3)
	var bb: Button = p.engine.bulk_button
	var short_off: bool = bb.is_visible_in_tree() and bb.disabled and bb.text == "+%d까지 한 번에" % (risky - 1)
	s.money = 10 ** 12
	await _frames(3)
	var m0: int = s.money
	var n0: int = m.bulk_results.size()
	Walk.click(self, bb.get_global_rect().get_center())
	await _frames(3)
	var r: Dictionary = m.bulk_results[-1] if m.bulk_results.size() > n0 else {}
	var want := "+%d → +%d · 성공 %d · 실패 %d · 쓴 돈 %s" % [r.get("from", -1), r.get("to", -1), r.get("success", -1), r.get("fail", -1), Fmt.money(r.get("spent", -1))]
	print("    돈 모자람 꺼짐 %s ('%s'), 누름 → %s, 글 '%s', 돈 %d → %d, 버튼 보임 %s" % [short_off, bb.text, r, p._result.text, m0, s.money, bb.is_visible_in_tree()])
	_check(short_off, "돈 모자람: 보임 %s 꺼짐 %s 글 '%s'" % [bb.is_visible_in_tree(), bb.disabled, bb.text])
	_check(m.bulk_results.size() == n0 + 1 and r["from"] == 10 and r["to"] == risky and t.star == risky and r["presses"] == r["success"] + r["fail"]
			and r["spent"] == m0 - s.money and p._result.text == want, "결과 %s 글 '%s' (기대 '%s')" % [r, p._result.text, want])
	_check(not bb.is_visible_in_tree() and p.engine._enhance_button.is_visible_in_tree(), "+%d에서 [한 번에] 보임 %s" % [risky, bb.is_visible_in_tree()])
	Engine.time_scale = 1.0


func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(2)
	var texts := [tr("RESULT_CLIMB_BACK") % [18, Fmt.away(7200.0)], tr("RESULT_BULK") % [10, 17, 6, 2, "$1K"], tr("GARAGE_BULK") % 17, tr("NOTICE_FIRST_SPARE") % 18]
	print("    en: %s" % [texts])
	for x: String in texts:
		_check(_hangul.search(x) == null and not x.contains("_"), "en 글 '%s'" % x)
	TranslationServer.set_locale("ko")


## 이 단계에서 다음 굴리기가 want가 나오게 m.rng 씨앗을 고른다 (check_garage와 같음)
func _seed_for(want: int, star: int) -> void:
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.roll(m.balance, star, probe) == want:
			m.rng.seed = k
			return


func _until_done() -> void:
	var waited := 0
	while m.enhancing and waited < 600:
		await process_frame
		waited += 1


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
	_now.clear()
