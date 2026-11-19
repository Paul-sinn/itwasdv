## v10d 완료 기준 자동 확인 (설정 정리 + 가볍게 켜 두기, docs/PROTOTYPE_V10D.md). 진짜 게임 화면(main.tscn)에 진짜 클릭을 넣어서 본다.
## ① 프레임 고르기 순수 함수 (DesktopWindow.frame_limit): 작은 창 30, 최소화 10, 큰 화면 0 (+ 큰 화면 창 크기로 고를 수 있는 배수)
## ② 작은 창 ↔ 큰 화면을 오갈 때 Engine.max_fps가 그 값 (작은 창 누르기·[작게]·오른쪽 클릭 메뉴 "설정")
## ③ dt 1/10·1/30·1/60로 같은 게임 시간(600초)을 돌린 뒤 돈·배송 수·바퀴 수가 같음 (같은 난수 씨앗, 허용 오차 = 마지막 프레임 한 번치),
##    길 그림도 지난 시간 기준 (0.1초 한 번 = 1/60초 여섯 번)
## ④ 움직임 줄이기: 켜면 속도 단계 효과·터보 불꽃·트럭 떨림·번쩍임·화면 흔들림 0, 길 흐름 1배, 끄면 원래대로, 다시 켜도 유지
## ⑤ 설정 창 묶음 3개, 값을 바꾸면 settings.cfg에 들어가고 다시 읽으면 같음, 틀린 값 → 기본값, [기본값으로]
## ⑥ 오른쪽 클릭 메뉴 작은 창 크기 ↔ 설정 창 값이 같음
## ⑦ 2배·3배·5배 큰 화면에서 설정 창이 캔버스 안 (ko·en)
## ⑧ 기존 확인은 run_tests + check_*.gd 따로
## 진짜 저장·설정 파일은 건드리지 않는다. Engine.max_fps는 ②에서만 바꾸고 0으로 되돌린다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v10d.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const Trip = preload("res://scripts/core/trip.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const TrayIcon = preload("res://scripts/ui/tray_icon.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_v10d.json"
const TEST_SETTINGS := "user://test_v10d_settings.cfg"
const GAME_SECONDS := 600.0
const STEPS := [0.1, 1.0 / 30.0, 1.0 / 60.0]   ## ③ 프레임 길이 (10·30·60fps)
const FX := ["wind", "afterimage", "turbo", "speed_lines", "light_streak"]   ## 속도 단계 효과 (Road.acts)
const FIT_SIZES := [Vector2i(960, 540), Vector2i(1440, 810), Vector2i(2400, 1350)]   ## ⑦ 큰 화면 2·3·5배

var fails := PackedStringArray()
var checks := 0
var now := 0   ## 고정 현지 시각 (2026-11-18 수요일 12:00)


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	now = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 })

	_pure()
	await _fps()
	await _same_game()
	await _reduce_motion()
	await _settings_values()
	await _menu_sync()
	await _fit()

	ScreenMode.headless_fps = false
	Engine.max_fps = 0
	Engine.time_scale = 1.0
	TranslationServer.set_locale("ko")
	_clean()
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


# ---------------- ① 순수 함수 ----------------

func _pure() -> void:
	var got := [DesktopWindow.frame_limit(true, false), DesktopWindow.frame_limit(true, true), DesktopWindow.frame_limit(false, false), DesktopWindow.frame_limit(false, true)]
	_report(got == [Feel.SMALL_FPS, Feel.HIDDEN_FPS, 0, Feel.HIDDEN_FPS] and Feel.SMALL_FPS == 30 and Feel.HIDDEN_FPS == 10,
			"① 프레임 고르기: 작은 창 %d, 작은 창 최소화 %d, 큰 화면 %d (0 = 제한 없음), 큰 화면 최소화 %d" % got)
	var monitors := { Vector2i(1366, 728): [2], Vector2i(1920, 1040): [2, 3], Vector2i(2560, 1400): [2, 3, 4, 5], Vector2i(3840, 2080): [2, 3, 4, 5, 6, 7] }
	var bad := []
	for usable: Vector2i in monitors:
		if DesktopWindow.big_scales(usable) != monitors[usable]:
			bad.append("%s → %s" % [usable, DesktopWindow.big_scales(usable)])
	_report(bad.is_empty(), "① 큰 화면 창 크기로 고를 수 있는 배수 = 2배부터 모니터 쓸 수 있는 영역에 들어가는 것까지 (768 → 2배, 1080p → 2·3배, 1440p → 2~5배, 4K → 2~7배) %s" % [bad])


# ---------------- ② Engine.max_fps ----------------

func _fps() -> void:
	_clean()
	ScreenMode.headless_fps = true
	var m := await _launch()
	var seen := [Engine.max_fps]
	Walk.tap_small(self, m)
	await _frames(3)
	seen.append(Engine.max_fps if m.is_full() else -1)
	Walk.click(self, m.small_button.get_global_rect().get_center())   # [작게]
	await _frames(3)
	seen.append(Engine.max_fps if not m.is_full() else -1)
	m.screen.settings_asked.emit()   # 오른쪽 클릭 메뉴 "설정" (화면 없으면 메뉴가 안 떠서 고른 신호만)
	await _frames(3)
	seen.append(Engine.max_fps if m.is_full() and m.settings.visible else -1)
	_press_esc()   # 설정 창 닫기
	await _frames(2)
	_press_esc()   # 운전 → 작은 창
	await _frames(3)
	seen.append(Engine.max_fps if not m.is_full() else -1)
	_report(seen == [30, 0, 30, 0, 30], "② Engine.max_fps: 켤 때 작은 창 %d → 누르기 → 큰 화면 %d → [작게] %d → 메뉴 \"설정\" 큰 화면 %d → Esc 두 번 작은 창 %d" % seen)
	await _close(m)
	ScreenMode.headless_fps = false
	Engine.max_fps = 0


# ---------------- ③ 프레임 수와 상관없는 계산 ----------------

func _same_game() -> void:
	_clean()
	var m := await _launch()
	var results := []
	for dt: float in STEPS:
		m.state = GameState.new_game()   # 급송 벨도 켜진 채 (시간 기준으로 울리고 놓침. 벨은 안 받음)
		m.rng.seed = 20261117
		var t: Object = m.state.truck(0)
		var laps := 0
		var clock := 0.0
		for i in roundi(GAME_SECONDS / dt):
			m._process(dt)
			if t.lap_clock < clock:
				laps += 1
			clock = t.lap_clock
		results.append([m.state.money, m.state.parcels_total, laps])
	var ref: Array = results[2]
	var per_parcel := ceili(float(ref[0]) / maxi(1, ref[1]))   # 마지막 프레임 한 번치 = 배송 하나
	var ok: bool = ref[1] > 0 and ref[2] > 0
	for r: Array in results:
		ok = ok and absi(r[0] - ref[0]) <= per_parcel and absi(r[1] - ref[1]) <= 1 and absi(r[2] - ref[2]) <= 1
	_report(ok, "③ 게임 %d초를 10·30·60fps로: 돈·배송 수·바퀴 수 %s (같은 씨앗, 허용 = 배송 하나 %d원)" % [GAME_SECONDS, results, per_parcel])

	# 길 그림: 0.1초 한 번 = 1/60초 여섯 번 (프레임이 낮아도 같은 거리). U14b: 땅 거리는 계산 진행도 × 구간 길이라 게임을 그만큼 돌림 (달리는 구간 안)
	var pic = m.town.picture
	var tk: Object = m.state.truck(0)
	var c := 0.0
	while true:
		tk.lap_clock = c + 0.25
		var later: float = Trip.lap_stop_progress(m.balance, m.state, 0)
		tk.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == "drive" and floorf(later) == floorf(Trip.lap_stop_progress(m.balance, m.state, 0)):
			break
		c += 0.05
	m._process(0.0)
	var t0: float = pic.travel
	m._process(0.1)
	var one: float = pic.travel - t0
	for i in 6:
		m._process(1.0 / 60.0)
	var six: float = pic.travel - t0 - one
	_report(one > 0.0 and is_equal_approx(one, six), "③ 길 그림도 지난 시간 기준: 0.1초 한 번 %.4f = 1/60초 여섯 번 %.4f" % [one, six])
	await _close(m)


# ---------------- ④ 움직임 줄이기 ----------------

func _reduce_motion() -> void:
	_clean()
	var m := await _launch()
	Engine.time_scale = 1.0   # 떨림·번쩍임이 진짜 시간으로 끝나게 (게임 시간 0이면 트럭 떨림이 안 끝남)
	await Walk.to_drive(self, m)
	var before := _motion(m)
	await _wait(1.3)   # 꺼짐 상태에서 시작한 떨림·번쩍임·흔들림(1초)이 끝날 때까지
	await _open_settings(m)
	var on_btn: Button = m.settings.pref_buttons["ui/reduce_motion"][true]
	Walk.click(self, on_btn.get_global_rect().get_center())
	await _frames(2)
	var saved: bool = ScreenMode.load_value("ui", "reduce_motion", null) == true
	var on := _motion(m)
	await _frames(3)
	var on_after := _motion_after(m)
	Walk.click(self, m.settings.pref_buttons["ui/reduce_motion"][false].get_global_rect().get_center())
	await _frames(2)
	var off := _motion(m)
	await _frames(3)
	var off_after := _motion_after(m)
	await _wait(1.3)
	_report(before["fx"].size() == FX.size() and before["flow"] == Feel.ROAD_FLOW_CAP and before["turbo"] and before["flash"],
			"④ 움직임 줄이기 꺼짐(기본): 15배에서 효과 %s, 길 흐름 %.1f배, 터보 불꽃 %s, 번쩍임 %s" % [before["fx"], before["flow"], before["turbo"], before["flash"]])
	_report(saved and on["fx"].is_empty() and on["flow"] == 1.0 and not on["turbo"] and not on["flash"] and on_after["calm"] and on["label"].contains("15"),
			"④ [움직임 줄이기 켜기] → 설정 파일 %s, 효과 %s, 길 흐름 %.1f배, 터보 불꽃 %s, 번쩍임 %s, 트럭 떨림·가게 번쩍임·화면 흔들림 없음 %s, 배수 글자는 그대로 '%s'" % [
			saved, on["fx"], on["flow"], on["turbo"], on["flash"], on_after, on["label"]])
	_report(off == before and not off_after["calm"], "④ [끄기] → 원래대로: 효과 %s, 길 흐름 %.1f배, 흔들림 다시 %s" % [off["fx"], off["flow"], off_after])

	# 켜 둔 채 껐다 켜기
	Walk.click(self, m.settings.pref_buttons["ui/reduce_motion"][true].get_global_rect().get_center())
	await _frames(2)
	await _close(m)
	m = await _launch()
	await Walk.to_drive(self, m)
	await _open_settings(m)
	var again := _motion(m)
	_report(Prefs.get_value("ui/reduce_motion") == true and m.settings.pref_buttons["ui/reduce_motion"][true].button_pressed and again["fx"].is_empty() and again["flow"] == 1.0,
			"④ 다시 켜도 움직임 줄이기 켜짐 (설정 창 [켜기] 눌린 모양 %s, 효과 %s, 길 흐름 %.1f배)" % [m.settings.pref_buttons["ui/reduce_motion"][true].button_pressed, again["fx"], again["flow"]])
	await _close(m)


## 보이는 트럭이 15배로 달릴 때 그리는 것 (main이 다음 프레임에 진짜 값으로 덮기 전에 바로 읽음) + 번쩍임 시작
func _motion(m: Node) -> Dictionary:
	m.town.set_drive("long", 15.0, "drive", 1.0, false, "")
	var pic = m.town.picture
	var truck = m.town.trucks[m.town.view_truck]
	truck.modulate = Color.WHITE
	truck.flash(1.0)
	var flashed: bool = truck.modulate != Color.WHITE
	truck.modulate = Color.WHITE
	# 다음 프레임에 떨리나 (_motion_after): 트럭 엔진 떨림, 가게 판 번쩍임, 화면 흔들림
	truck.shake(1.0, 4.0)
	m.panel.flash(Color(1, 1, 1, 0.8), 1.0)
	m._shake(func(o): m.position = o, 20.0, 1.0)
	return { "fx": FX.filter(func(f): return pic.acts.has(f)), "flow": Road.flow(pic.mult, "drive", 0), "turbo": truck.turbo and truck.flaming(), "flash": flashed,
			"label": m.town._speed_label.text }


## _motion 뒤 몇 프레임: 떨림·번쩍임·흔들림이 하나도 없으면 calm
func _motion_after(m: Node) -> Dictionary:
	var truck = m.town.trucks[m.town.view_truck]
	var calm: bool = truck._shake_offset == Vector2.ZERO and m.panel._flash.color.a == 0.0 and m.position == Vector2.ZERO
	return { "calm": calm, "shake": truck._shake_offset, "flash": m.panel._flash.color.a, "screen": m.position }


# ---------------- ⑤ 설정 값 ----------------

func _settings_values() -> void:
	_clean()
	var m := await _launch()
	await _open_settings(m)
	var st = m.settings
	var heads := _visible_texts(st)
	var groups: bool = ["SETTINGS_GROUP_SMALL", "SETTINGS_GROUP_BIG", "SETTINGS_GROUP_OTHER"].all(func(k): return heads.has(tr(k)))
	var rows: bool = ["SETTINGS_SMALL_SIZE", "SETTINGS_SMALL_ON_TOP", "SETTINGS_SCREEN", "SETTINGS_WINDOW_SIZE", "SETTINGS_LANGUAGE", "SETTINGS_NUMBERS",
			"SETTINGS_NOTICES", "SETTINGS_RUSH", "SETTINGS_REDUCE_MOTION", "SETTINGS_DEFAULTS"].all(func(k): return heads.has(tr(k)))
	var first := [st.small_scale_buttons[1].button_pressed, st.on_top_on_button.button_pressed, st.windowed_button.button_pressed,
			st.big_scale_buttons.keys(), st.big_scale_buttons[m.screen.big_scale_now()].button_pressed, st.pref_buttons["ui/reduce_motion"][false].button_pressed]
	_report(groups and rows and first == [true, true, true, [2, 3], true, true],
			"⑤ 설정 창 묶음 3개 (작은 창·큰 화면·그 밖) + 줄 10개, 처음 값: 작은 창 1배·항상 위 켜기·창 모드·창 크기 %s 중 처음 배수·움직임 줄이기 끄기 %s" % [st.big_scale_buttons.keys(), first])

	# 바꾸기: 클릭 → 파일
	for b: Button in [st.small_scale_buttons[2], st.on_top_off_button, st.big_scale_buttons[3], st.pref_buttons["ui/reduce_motion"][true]]:
		Walk.click(self, b.get_global_rect().get_center())
		await _frames(2)
	Walk.click(self, st.fullscreen_button.get_global_rect().get_center())
	await _frames(2)
	var locked: bool = st.big_scale_buttons.values().all(func(b): return b.disabled)
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	var in_file := [cfg.get_value("small", "scale", null), cfg.get_value("small", "on_top", null), cfg.get_value("screen", "window_scale", null),
			cfg.get_value("screen", "full_style", null), cfg.get_value("ui", "reduce_motion", null)]
	var live := [m.screen.small_scale, m.screen.small_on_top, m.screen.big_scale_now(), m.screen.full_style, Prefs.get_value("ui/reduce_motion")]
	_report(in_file == [2, false, 3, "fullscreen", true] and live == [2, false, 3, ScreenMode.FullStyle.FULLSCREEN, true] and locked,
			"⑤ [2배]·항상 위 [끄기]·창 크기 [3배]·움직임 줄이기 [켜기]·[전체 화면] → settings.cfg %s, 게임 값 %s, 전체 화면이면 창 크기 버튼 못 누름 %s" % [in_file, live, locked])

	# 다시 읽으면 같음 (껐다 켜기)
	await _close(m)
	m = await _launch()
	await _open_settings(m)
	st = m.settings
	var reread := [m.screen.small_scale, m.screen.small_on_top, m.screen.big_scale_now(), m.screen.full_style, Prefs.get_value("ui/reduce_motion")]
	var shown := [st.small_scale_buttons[2].button_pressed, st.on_top_off_button.button_pressed, st.big_scale_buttons[3].button_pressed,
			st.fullscreen_button.button_pressed, st.pref_buttons["ui/reduce_motion"][true].button_pressed]
	_report(reread == live and not shown.has(false), "⑤ 다시 켜도 같음 %s, 설정 창 눌린 모양 %s" % [reread, shown])

	# [기본값으로]
	Walk.click(self, st.defaults_button.get_global_rect().get_center())
	await _frames(3)
	cfg = ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	var after := [m.screen.small_scale, m.screen.small_on_top, m.screen.big_scale, m.screen.full_style, Prefs.get_value("ui/reduce_motion"),
			cfg.has_section_key("screen", "window_scale"), cfg.has_section_key("ui", "reduce_motion")]
	var shown_def := [st.small_scale_buttons[1].button_pressed, st.on_top_on_button.button_pressed, st.big_scale_buttons[m.screen.big_scale_now()].button_pressed,
			st.windowed_button.button_pressed, st.pref_buttons["ui/reduce_motion"][false].button_pressed]
	_report(after == [1, true, 0, ScreenMode.FullStyle.WINDOWED, false, false, false] and not shown_def.has(false),
			"⑤ [기본값으로] → 작은 창 1배·항상 위·창 크기 처음 배수(파일에서 지움)·창 모드·움직임 줄이기 끄기 %s, 눌린 모양 %s" % [after, shown_def])
	await _close(m)

	# 틀린 값 (손으로 고친 파일) → 기본값
	_clean()
	cfg = ConfigFile.new()
	cfg.set_value("small", "scale", 5)
	cfg.set_value("small", "on_top", "no")
	cfg.set_value("screen", "window_scale", 99)
	cfg.set_value("ui", "reduce_motion", 1)
	cfg.save(TEST_SETTINGS)
	m = await _launch()
	var odd := [m.screen.small_scale, m.screen.small_on_top, m.screen.big_scale_now(), Prefs.get_value("ui/reduce_motion")]
	var odd2 := ScreenMode.load_big_scale()
	await _close(m)
	cfg = ConfigFile.new()
	cfg.set_value("screen", "window_scale", "3")
	cfg.save(TEST_SETTINGS)
	_report(odd == [1, true, DesktopWindow.big_default_scale(Feel.HEADLESS_USABLE), false] and odd2 == 99 and ScreenMode.load_big_scale() == 0,
			"⑤ 틀린 값 (작은 창 5배, 항상 위 \"no\", 창 크기 99배·\"3\", 움직임 줄이기 1) → 기본값 %s (99배는 모니터에 안 들어가 처음 배수로 씀)" % [odd])


# ---------------- ⑥ 오른쪽 클릭 메뉴 ↔ 설정 창 ----------------

func _menu_sync() -> void:
	_clean()
	var m := await _launch()
	# 화면 없으면 알림 영역 아이콘을 안 만들어서, screen_mode._ready와 같은 연결로 메뉴만 붙임 (메뉴 고르기 = tray.choose)
	var tray := TrayIcon.new()
	m.screen.tray = tray
	tray.scale_picked.connect(m.screen.set_small_scale)
	tray.settings_pressed.connect(func(): m.screen.settings_asked.emit())
	var asked := [0]
	m.screen.menu_asked.connect(func(): asked[0] += 1)
	Walk.click(self, m.canvas_rect.get_center(), MOUSE_BUTTON_RIGHT)   # 작은 창 오른쪽 클릭 → 메뉴
	await _frames(2)
	tray.choose(TrayIcon.Item.SCALE_2)
	await _frames(2)
	tray.choose(TrayIcon.Item.SETTINGS)
	await _frames(3)
	var st = m.settings
	var a := [asked[0], m.screen.small_scale, st.visible, st.small_scale_buttons[2].button_pressed, st.small_scale_buttons[1].button_pressed]
	Walk.click(self, st.small_scale_buttons[1].get_global_rect().get_center())   # 설정 창 [1배] → 메뉴 점
	await _frames(2)
	var b := [m.screen.small_scale, tray.small_scale]
	tray.choose(TrayIcon.Item.SCALE_2)   # 설정 창이 열린 채 메뉴(알림 영역 아이콘)에서 2배 → 설정 창도
	await _frames(2)
	var c := [st.small_scale_buttons[2].button_pressed, st.small_scale_buttons[1].button_pressed, tray.small_scale]
	_report(a == [1, 2, true, true, false] and b == [1, 1] and c == [true, false, 2],
			"⑥ 오른쪽 클릭 메뉴 [작은 창 2배] → 메뉴 [설정] → 설정 창 2배 %s, 설정 창 [1배] → 메뉴 점 1배 %s, 열린 채 메뉴 2배 → 설정 창 2배 %s" % [a, b, c])
	m.screen.tray = null
	tray.free()
	await _close(m)


# ---------------- ⑦ 2·3·5배에서 설정 창이 캔버스 안 ----------------

func _fit() -> void:
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		_clean()
		var m := await _launch()
		await Walk.to_drive(self, m)
		var st = m.settings
		var bad := []
		var sizes := []
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(3)
			await _open_settings(m)
			var view: Rect2 = m.canvas_rect
			var sr: Rect2 = st.get_global_rect()
			sizes.append("%d배 %dx%d" % [m.canvas_scale, int(sr.size.x), int(sr.size.y)])
			if not st.visible or not view.encloses(sr):
				bad.append("창 %s 캔버스 %s 설정 창 %s" % [size, view, sr])
			for btn: Button in st.find_children("*", "Button", true, false):
				if not btn.is_visible_in_tree() or not sr.encloses(btn.get_global_rect()) or btn.text == "":
					bad.append("%s [%s] %s" % [size, btn.text, btn.get_global_rect()])
			Walk.click(self, st.close_button.get_global_rect().get_center())
			await _frames(2)
		_report(bad.is_empty() and sizes.size() == 3 and m.canvas_scale == 5, "⑦ %s 설정 창이 큰 화면 2·3·5배 캔버스 안 (버튼 전부) %s %s" % [loc, sizes, bad])
		await _close(m)
	TranslationServer.set_locale("ko")


# ---------------- 도우미 ----------------

## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 급송 벨 끔). 저장·설정은 지금 있는 시험 파일 그대로
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.state.rush_enabled = false   # 벨이 난수·아이콘을 끼우지 않게
	Engine.time_scale = 0.0
	await _frames(3)
	return m


## 큰 화면 [설정] (작은 창이면 먼저 큰 화면). 이미 열렸으면 그대로
func _open_settings(m: Node) -> void:
	if not m.is_full():
		await Walk.to_drive(self, m)
	if not m.settings.visible:
		Walk.click(self, m.settings_button.get_global_rect().get_center())
		await _frames(2)


func _close(m: Node) -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame


## 시험 저장·설정 파일 지우고 Prefs도 기본값으로
func _clean() -> void:
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Prefs.read_file()


## n 아래 보이는 Label·Button 글자 전부
func _visible_texts(n: Node) -> Array:
	var out := []
	for c in n.find_children("*", "", true, false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and c.text != "":
			out.append(c.text)
	return out


func _press_esc() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.physical_keycode = KEY_ESCAPE
	ev.pressed = true
	root.push_input(ev)
	var up := ev.duplicate()
	up.pressed = false
	root.push_input(up)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
