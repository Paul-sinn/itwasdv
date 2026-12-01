## v11 U93 오버부스트 주사위 → U101 터보 게이지 완료 기준 (이름은 check_dice 그대로) (docs/PROTOTYPE_V11.md "돌려도 됨 > U93", 약속은 _reports/core_v11_c49.md). 진짜 게임 화면 (main.tscn), 진짜 프레임.
## 준비만 손으로: 내 트럭 ECU 프로토타입 오버부스트 3줄 (check_town_hour와 같음), 게임 시간 배속.
## ① 시골 (구간 3): 구간이 바뀔 때마다 (새 바퀴 포함) 주사위 한 번 = 이 확인이 센 구간 바뀜 수, 주사위마다 걸림 = 그때 Trip.leg_boosted (구간 = Trip.boost_leg)
## ② 구르는 동안 (town.dice_hides) 불꽃 (truck.boosting)·배수 반짝임 없음, 떨어진 다음 프레임부터 = 지금 구간 boost_lap. 주사위는 캔버스 안
## ③ 걸린 게이지만 결과 때 "오버부스트!" (dice_texts = 보인 걸린 수 = 그동안 boost·boost_leg 알림 수), 결과 바늘 = 걸림 빨간 칸까지 (불꽃 색) / 안 걸림 빨간 칸 앞에서 내려감, 둘 다 나옴
## ④ 작은 창에서도 굴림 (보이는 트럭)
## ⑤ 움직임 줄이기: 구르지 않음 (굴린 프레임에 바로 떨어진 면)
## ⑥ 오버부스트 줄이 없으면 (Trip.overboost_chance 0) 주사위 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_dice.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Walk = preload("res://tests/ui_walk.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_dice.json"
const TEST_SETTINGS := "user://test_dice_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const LAP_REAL := 7.5   ## 한 바퀴 진짜 초 (구간 약 2.5초 > 주사위 1.9초)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []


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
	var b = m.balance
	var s = m.state
	_check(Trip.leg_count(b, s, 0) == 3, "시골 구간 수 %d (기대 3)" % Trip.leg_count(b, s, 0))
	var ecu: Dictionary = s.truck(0).part("ecu")   # 준비: 오버부스트 줄
	ecu["grade"] = 4
	ecu["lines"] = ["overboost", "overboost", "overboost"]
	_check(Trip.overboost_chance(b, s.truck(0)) > 0.0, "오버부스트 확률 0")
	await Walk.to_drive(self, m)
	var r := await _drive(3, 4.0 * LAP_REAL)
	_report("① 구간이 바뀔 때마다 주사위 한 번 (%d번 = 센 구간 바뀜 %d번, %d바퀴), 걸림 = Trip.leg_boosted" % [r["rolls"], r["legs"], r["laps"]])
	_check(r["hide_frames"] > 0, "구르는 프레임이 없음")
	_report("② 구르는 동안 불꽃·배수 반짝임 없음 (%d프레임), 떨어진 뒤 = boost_lap, 캔버스 안" % r["hide_frames"])
	_check(r["hits"] > 0 and r["misses"] > 0, "걸림 %d 안 걸림 %d (둘 다 있어야)" % [r["hits"], r["misses"]])
	_check(r["texts"] == r["hits"] and r["boost_events"] == r["hits"], "'오버부스트!' %d개, 알림 %d번 (기대 걸림 %d)" % [r["texts"], r["boost_events"], r["hits"]])
	_check(int(r.get("red", 0)) > 0, "걸린 게이지 바늘이 빨간 칸까지 안 감")   # v11 U101
	_report("③ 걸린 게이지만 결과 때 '오버부스트!' (걸림 %d · 안 걸림 %d), 바늘 빨간 칸 / 내려감" % [r["hits"], r["misses"]])
	await Walk.to_small(self, m)
	r = await _drive(1, 2.0 * LAP_REAL)
	_check(r["shown"] >= 1, "작은 창 보인 주사위 %d" % r["shown"])
	_report("④ 작은 창에서도 굴림 (%d번)" % r["rolls"])
	await Walk.to_drive(self, m)
	Prefs.set_value("ui/reduce_motion", true)
	r = await _drive(1, 2.0 * LAP_REAL, true)
	Prefs.set_value("ui/reduce_motion", false)
	_report("⑤ 움직임 줄이기: 구르지 않고 바로 떨어진 면 (%d번)" % r["rolls"])
	ecu["lines"] = []
	_check(Trip.overboost_chance(b, s.truck(0)) == 0.0, "줄을 뺐는데 확률 %s" % Trip.overboost_chance(b, s.truck(0)))
	var n0: int = m.town.dice_shown.size()
	await _drive(0, LAP_REAL * 1.2)
	_check(m.town.dice_shown.size() == n0 and not m.town._dice.visible, "줄 없이 주사위 %d번" % (m.town.dice_shown.size() - n0))
	_report("⑥ 오버부스트 줄이 없으면 주사위 없음")
	_finish()


func _finish() -> void:
	Engine.time_scale = 1.0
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
	main.state.rush_enabled = false
	main.balance.routes["long"]["unlock_star"] = main.balance.max_star + 1   # 장거리 전화가 안 오게
	main.rng.seed = 20261130
	await _frames(3)
	return main


## 배속으로 달리며 프레임마다 봄 (min_laps 바퀴 이상 또는 limit 진짜 초까지, 걸림·안 걸림이 다 나오면 일찍 끝). instant = 움직임 줄이기 (구르는 프레임 없음).
## 끝에 시간을 멈추고 마지막 주사위가 떨어질 때까지 기다림 (벽시계)
func _drive(min_laps: int, limit: float, instant := false) -> Dictionary:
	var b = m.balance
	var s = m.state
	var town = m.town
	var t = s.truck(0)
	var out := { "rolls": 0, "legs": 0, "laps": 0, "hits": 0, "misses": 0, "texts": 0, "boost_events": 0, "hide_frames": 0, "shown": 0 }
	var d0: int = town.dice_shown.size()
	var x0: int = town.dice_texts
	var e0: int = m.boosts_found
	var seen := [t.lap_clock, Trip.boost_leg(b, s, 0)]
	var hid_before := false
	var bad := []
	Engine.time_scale = Trip.lap_seconds(b, s, 0) / LAP_REAL
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < limit * 1000.0:
		await process_frame
		var leg := Trip.boost_leg(b, s, 0)
		if t.lap_clock < seen[0]:
			out["laps"] += 1
		if leg != seen[1] or t.lap_clock < seen[0]:
			out["legs"] += 1
		seen = [t.lap_clock, leg]
		var hides: bool = town.dice_hides(0)
		if hides:
			out["hide_frames"] += 1
			if town.trucks[0].boosting or town._boosting:
				bad.append("구르는 중 불꽃 %s 반짝임 %s" % [town.trucks[0].boosting, town._boosting])
		elif not hid_before and town.trucks[0].boosting != t.boost_lap and Trip.overboost_chance(b, t) > 0.0:
			bad.append("떨어진 뒤 불꽃 %s ≠ boost_lap %s" % [town.trucks[0].boosting, t.boost_lap])
		hid_before = hides
		if instant and hides:
			bad.append("움직임 줄이기인데 구름")
		if town._dice.visible and not m.canvas_rect.encloses(town._dice.get_global_rect()):
			bad.append("주사위 캔버스 밖 %s" % town._dice.get_global_rect())
		for dr: Array in town.dice_shown.slice(d0 + out["rolls"]):
			out["rolls"] += 1
			out["shown"] += 1 if dr[3] else 0
			out["hits" if dr[1] else "misses"] += 1
			if dr[1] != Trip.leg_boosted(s, 0, dr[2]) or dr[2] != leg:
				bad.append("주사위 %s ≠ 구간 %d 걸림 %s" % [dr, leg, Trip.leg_boosted(s, 0, leg)])
		if town._dice_landed and town._dice.visible and town._dice_which == 0:   # v11 U101 결과: 걸림 = 빨간 칸까지 (불꽃 색), 안 걸림 = 빨간 칸 앞에서 내려감
			var want: bool = town._dice_hit
			var v: float = town._dice.value
			if town._dice.hit != want or (want and v < Feel.TURBO_SWEEP - 0.001) or (not want and (v > Feel.TURBO_SWEEP + 0.001 or v >= Feel.TURBO_RED_FROM)):
				bad.append("결과 바늘 %.2f 걸림색 %s (걸림 %s)" % [v, town._dice.hit, want])
			if want and v >= Feel.TURBO_RED_FROM:
				out["red"] = int(out.get("red", 0)) + 1
		if min_laps > 0 and out["laps"] >= min_laps and (min_laps < 3 or (out["hits"] > 0 and out["misses"] > 0)):
			break
	Engine.time_scale = 0.0
	await _real(Feel.DICE_ROLL_SECONDS + 0.3)   # 마지막 주사위가 떨어짐
	Engine.time_scale = 1.0
	out["texts"] = town.dice_texts - x0
	out["boost_events"] = m.boosts_found - e0
	var want: int = out["legs"] if Trip.overboost_chance(b, t) > 0.0 else 0
	_check(out["rolls"] == want and (min_laps == 0 or out["rolls"] >= 3 * min_laps), "주사위 %d번 (기대 %d), 센 구간 바뀜 %d번 (%d바퀴)" % [out["rolls"], want, out["legs"], out["laps"]])
	_check(bad.is_empty(), "%s" % [bad.slice(0, 5)])
	print("    %s" % [out])
	return out


func _real(seconds: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < seconds * 1000.0:
		await process_frame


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
