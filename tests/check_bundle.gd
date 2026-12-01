## v11 U95 묶음 배송 연출 완료 기준 (docs/PROTOTYPE_V11.md "U95", 약속은 _reports/core_v11_c51.md 맨 위 표). 진짜 게임 화면 (main.tscn), 진짜 프레임.
## 준비만 손으로: 내 트럭 사이드 스텝 프로토타입 = 연쇄 묶음 1줄 + 묶음 배송 2줄 (C51 빌드 bundle), 게임 시간 배속.
## ① 배송 알림 bundle n이 오면 보이는 트럭 위 "+$N ×2" (n = 1), 이어지면 (n ≥ 2) "+$N ×2 N연속!" + 글자가 BUNDLE_FONT_STEP씩 커짐 (BUNDLE_FONT_STEPS_MAX까지),
##    금색·어두운 판 (알림과 같은 바탕), 보인 묶음 글 수 = 보이는 트럭 bundle 알림 수, 3연속 이상이 한 번은 나옴
## ② 효과음 bundle: 묶음 글마다 한 번, 높이 = 2^(min(BUNDLE_SEMITONES × (n − 1), 최대) ÷ 12) → 이어질수록 올라감, 소리 파일이 있음
## ③ 튜닝숍 [세팅] 사이드 스텝 설명 두 줄 "묶음 배송: 집마다 N% 확률로 배달 돈 2배" (Trip.bundle_chance) / "연쇄 묶음: 묶음이 터지면 다음 집도 N% 확률로 또" (bundle_again_chance)
## ⑤ (v11 U105) 묶음이 이어지다 끊기면 (2연속 이상) 트럭 위 "묶음 합계 +$N (M연속)" 한 번: 합 = 그 묶음 동안 "+$" 글 금액 합 (팁 뺌), 끊긴 배송의 "+$" 글보다 위,
##    BUNDLE_TOTAL_FONT_SIZE (가장 큰 "N연속!"보다 큼), 금색·어두운 판. 1연속에서 끊기면 없음
## ④ 화면 코드가 옛 연속 배송을 안 읽음 (scripts/ui에 lap_chain·show_chain·chain_run·"chain" 알림 없음), en 글 (×2·N in a row!)에 한글 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_bundle.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Walk = preload("res://tests/ui_walk.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_bundle.json"
const TEST_SETTINGS := "user://test_bundle_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const LAP_REAL := 12.0   ## 한 바퀴 진짜 초

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣]")
var _total_seen := {}            ## U105 본 "묶음 합계" 글
var _total_plate_bad: Array = []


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
	var step: Dictionary = s.truck(0).part("side_step")   # 준비: 프로토타입 연쇄 묶음 1 + 묶음 배송 2
	step["grade"] = Setting.max_grade(b)
	step["lines"] = ["bundle_chain", "bundle", "bundle"]
	_check(Trip.bundle_chance(b, s, 0) > 0.0 and Trip.bundle_again_chance(b, s, 0) > Trip.bundle_chance(b, s, 0),
			"묶음 확률 %s / 이어짐 %s" % [Trip.bundle_chance(b, s, 0), Trip.bundle_again_chance(b, s, 0)])
	await Walk.to_drive(self, m)
	await _frames(2)
	var town = m.town
	var b0: int = town.bundles_shown.size()
	var p0: int = town.payout_log.size()   # U105
	var t0n: int = town.bundle_totals_shown.size()
	var s0: int = m.bgm.sfx_log.size()
	var plate_bad := []
	Engine.time_scale = Trip.lap_seconds(b, s, 0) / LAP_REAL
	var t0 := Time.get_ticks_msec()
	var seen_labels := {}
	while Time.get_ticks_msec() - t0 < 45000:
		await process_frame
		for l: Label in town.payouts():   # 떠 있는 묶음 글은 어두운 판 위
			if l.text.begins_with("묶음 합계") and not _total_seen.has(l):   # U105 합계도 금색·어두운 판
				_total_seen[l] = true
				var tsb := l.get_theme_stylebox("normal") as StyleBoxFlat
				if tsb == null or not tsb.bg_color.is_equal_approx(Feel.COLOR_NOTICE_BG) or not l.get_theme_color("font_color").is_equal_approx(Feel.COLOR_BUNDLE):
					_total_plate_bad.append(l.text)
			if seen_labels.has(l) or not l.text.contains("×"):
				continue
			seen_labels[l] = true
			var sb := l.get_theme_stylebox("normal") as StyleBoxFlat
			if sb == null or not sb.bg_color.is_equal_approx(Feel.COLOR_NOTICE_BG):
				plate_bad.append(l.text)
		var got: Array = town.bundles_shown.slice(b0)
		if got.size() >= 6 and got.any(func(x): return x[1] >= 3) and town.bundle_totals_shown.size() - t0n >= 2:   # U105 합계도 두 번
			break
	Engine.time_scale = 0.0
	var p1: int = town.payout_log.size()   # U105 운전 화면에서 본 것까지만 (뒤에 가게로 가면 합계 글은 안 뜸)
	var t1: int = town.bundle_totals_shown.size()
	var got: Array = town.bundles_shown.slice(b0)
	var x2 := "×%s" % Fmt.num(b.bundle_mult)
	var text_bad := []
	for x: Array in got:
		var n: int = x[1]
		var want_size: int = Feel.PAYOUT_FONT_SIZE + Feel.BUNDLE_FONT_STEP * mini(n - 1, Feel.BUNDLE_FONT_STEPS_MAX)
		var run_ok: bool = (n < 2 and not String(x[2]).contains("연속")) or (n >= 2 and String(x[2]).ends_with("%s %d연속!" % [x2, n]))
		if x[0] != 0 or not String(x[2]).begins_with("+$") or not String(x[2]).contains(x2) or not run_ok or x[3] != want_size:
			text_bad.append(x)
	_check(got.size() >= 3 and got.any(func(x): return x[1] >= 3) and text_bad.is_empty() and plate_bad.is_empty(),
			"묶음 글 %d개, 3연속 이상 %s, 틀린 글 %s, 판 없는 글 %s" % [got.size(), got.any(func(x): return x[1] >= 3), text_bad.slice(0, 3), plate_bad.slice(0, 3)])
	print("    묶음 글: %s" % [got.slice(0, 8).map(func(x): return "%s (%d)" % [x[2], x[3]])])
	_report("① 묶음이 터지면 '+$N ×2', 이어지면 'N연속!' + 글자 커짐, 금색·어두운 판 (%d개)" % got.size())
	var snd: Array = m.bgm.sfx_log.slice(s0).filter(func(e): return e[0] == "bundle")
	var pitch_bad := []
	for k in mini(snd.size(), got.size()):
		var n: int = got[k][1]
		var want: float = pow(2.0, minf(Feel.BUNDLE_SEMITONES * (n - 1), Feel.BUNDLE_SEMITONES_MAX) / 12.0)
		if not is_equal_approx(float(snd[k][1]), want):
			pitch_bad.append([n, snd[k][1], want])
	var rising := false
	for k in range(1, mini(got.size(), snd.size())):
		if got[k][1] == got[k - 1][1] + 1 and float(snd[k][1]) > float(snd[k - 1][1]):
			rising = true
	_check(snd.size() == got.size() and pitch_bad.is_empty() and rising and ResourceLoader.exists(Feel.SFX_DIR + "bundle.wav"),
			"효과음 %d번 (글 %d개), 높이 틀림 %s, 이어질 때 올라감 %s, 파일 %s" % [snd.size(), got.size(), pitch_bad.slice(0, 3), rising, ResourceLoader.exists(Feel.SFX_DIR + "bundle.wav")])
	print("    효과음 높이: %s" % [snd.slice(0, 8).map(func(e): return snapped(float(e[1]), 0.001))])
	_report("② 효과음 bundle: 묶음 글마다, 이어질수록 높이 올라감 (반음 %s씩, 최대 %s)" % [Feel.BUNDLE_SEMITONES, Feel.BUNDLE_SEMITONES_MAX])
	await _setting_notes()
	_report("③ 튜닝숍 [세팅] 사이드 스텝 설명: 묶음 배송 확률·연쇄 묶음 확률 (Trip.bundle_chance·bundle_again_chance)")
	var found := []
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			var text := FileAccess.get_file_as_string("res://scripts/ui/" + f)
			for w: String in ["lap_chain", "show_chain", "chain_run", "e.get(\"chain\"", "SETTING_CHAIN_NOTE", "CHAIN_GAP"]:
				if text.contains(w):
					found.append("%s: %s" % [f, w])
	TranslationServer.set_locale("en")
	var en := [tr("TOWN_BUNDLE_X") % "2", tr("TOWN_BUNDLE_RUN") % 3, tr("SETTING_BUNDLE_NOTE") % "5%", tr("SETTING_BUNDLE_CHAIN_NOTE") % "79%"]
	TranslationServer.set_locale("ko")
	_check(found.is_empty() and en.all(func(x): return _hangul.search(x) == null and not x.contains("TOWN_") and not x.contains("SETTING_")),
			"옛 연속 배송 읽기 %s, en %s" % [found, en])
	print("    en: %s" % [en])
	_report("④ 화면 코드에 옛 연속 배송 (lap_chain 등) 없음, en 글에 한글·키 없음")
	_totals(town.payout_log.slice(p0, p1), town.bundle_totals_shown.slice(t0n, t1))
	_report("⑤ 묶음이 끊기면 '묶음 합계 +$N (M연속)' 한 번 (합 = 그 묶음 '+$' 합, 2연속 이상만, 끊긴 '+$' 위, 더 큰 글·금색 판)")
	_finish()


## ③ 튜닝숍 [세팅] 사이드 스텝 칸의 설명 줄
func _setting_notes() -> void:
	var b = m.balance
	var s = m.state
	s.truck(0).star = maxi(s.truck(0).star, Setting.unlock_star(b, "side_step"))   # 준비: 사이드 스텝 칸이 열림 (단계·회사 단계)
	s.company_stage = maxi(s.company_stage, Setting.unlock_stage(b, "side_step"))
	await Walk.open_building(self, m, "tuning")
	var st = m.panel.setting
	await Walk.open_setting(self, m)
	await _frames(2)
	Walk.click(self, st.part_buttons["side_step"].get_global_rect().get_center())
	await _frames(3)
	var want := [tr("SETTING_BUNDLE_NOTE") % Fmt.percent(Trip.bundle_chance(b, s, 0)), tr("SETTING_BUNDLE_CHAIN_NOTE") % Fmt.percent(Trip.bundle_again_chance(b, s, 0))]
	var lines: PackedStringArray = st._effect.text.split("\n")
	_check(st._effect.is_visible_in_tree() and want.all(func(w): return lines.has(w)), "설명 줄 %s (기대 %s)" % [lines, want])
	print("    설명: %s" % [lines])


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


## U105 payout_log [트럭, 금액, 기름값, 쌓임, 묶음 n]로 묶음 동안 합을 따로 다시 세어 "묶음 합계"와 견줌
func _totals(log: Array, shown: Array) -> void:
	var want := []
	var sum := 0
	var n := 0
	for e: Array in log:
		var k: int = e[4] if e.size() > 4 else 0
		if k > 0 and k >= n:
			sum += int(e[1])
			n = k
			continue
		if n >= 2:
			want.append([sum, n])
		sum = int(e[1]) if k > 0 else 0
		n = k
	var got: Array = shown.map(func(x): return [x[1], x[2]])
	var texts: Array = shown.map(func(x): return x[3])
	var bad_text: Array = shown.filter(func(x): return x[3] != "묶음 합계 +%s (%d연속)" % [Fmt.money(x[1]), x[2]])
	var bad_place: Array = shown.filter(func(x): return x[5] != INF and x[4] > float(x[5]) + 0.5)
	var plate_ok := not _total_seen.is_empty() and _total_plate_bad.is_empty()
	var size_ok := Feel.BUNDLE_TOTAL_FONT_SIZE > Feel.PAYOUT_FONT_SIZE + Feel.BUNDLE_FONT_STEP * Feel.BUNDLE_FONT_STEPS_MAX
	print("    묶음 합계: %s (다시 센 것 %s)" % [texts, want])
	_check(not got.is_empty() and got == want and bad_text.is_empty() and bad_place.is_empty() and plate_ok and size_ok,
			"합계 %s / 기대 %s, 틀린 글 %s, '+$' 아래로 %s, 판·색 %s, 글자 %s" % [got, want, bad_text, bad_place, plate_ok, size_ok])
