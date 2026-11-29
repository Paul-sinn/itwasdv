## v11 다듬기 4 U50 강화 연출 "계기판" 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 4" 확인). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 결과는 계산(Enhance.try_enhance)이 정한 그대로, 계기판은 늦게 보여 줄 뿐. 굴리기는 조이기 + 긴장이 끝날 때 (예전 뜸 자리).
## ① 긴장 길이: 조이기 GAUGE_TIGHTEN + 긴장 (+0~+9 0.3, +10~+17 0.8, +18~ 1.8초), 그동안 돈·단계·횟수 그대로, +18 둘레 빨간 깜빡·떨림, 퍼짐 확률 있으면 경고등
## ② 결과 셋: 성공 "+N → +M" 불꽃·번쩍 / 유지 "그대로 +N" 김 / 퍼짐 "엔진 퍼짐… +15" + 스페어 글, 유리 깨짐·연기·빨강 → 다 본 뒤 예전 퍼짐 결과 글
##    (다듬기 5 ㄱ: 퍼짐 결과 한마디가 웃는 얼굴 차례여도 정비소 사장은 기본 얼굴)
## ③ 조이기·긴장 중 아무 데나 누르면 바로 굴림, 결과 중 누르면 바로 닫힘
## ④ 설정 "강화 연출 짧게" → 조이기·긴장 각 GAUGE_SHORT초
## ⑤ 움직임 줄이기 → 떨림·번쩍·불꽃·김 없이 바늘과 글만
## ⑥ 여러 번 (씨앗 없이) 결과가 계산 결과와 늘 같음, 한 번 누를 때 돈·단계가 한 프레임에서만 바뀜
## ⑦ +0~+9는 결과가 뜨자마자 [강화]를 다시 누를 수 있음 (계기판이 다시 시작)
## ⑧ 계기판은 큰 화면 왼쪽 그림 안, U49 팝업은 계기판이 사라진 뒤
## ⑨ U51 작은 창 트럭 오른쪽에 "+N" (구간 색, 어두운 외곽선, 창 안), 단계가 바뀌면 글·색도. 큰 화면엔 없음
## ⑩ v11 U67 (다듬기 15 1·3번): 그림 계기판 틀 밖으로 잘린 둥근 테를 칸으로 채움 (맨 윗줄 = 원 위 끝, 그림 안 칸 없음),
##    960×540·1440×810 성공 결과 중 원 위 끝이 캔버스·창 안 + 채움을 그림, 성공 불꽃 순간 burst 한 번 (구간 처음 넘음 여부 = 계기판 first_tier), 유지는 burst 없음,
##    운전 화면으로 오면 치고 나감 + 반짝임 (흰 윤곽·별, 치고 나감 안에 끝남), 길 라이벌 추월 치고 나감은 반짝임 없음 (움직임 줄이기면 치고 나감째 없음 = town 그대로)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_enhance_fx.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Gauge = preload("res://scripts/ui/gauge.gd")
const Power = preload("res://scripts/ui/power.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_enhance_fx.json"
const TEST_SETTINGS := "user://test_enhance_fx_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _seen := {}   ## 지난 누르기 동안 계기판이 그린 것 { 종류: true } (단계별: "build:shake" / "result:burst")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	root.size = BIG_SIZE
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.state.rush_enabled = false
	ScreenMode.save_value(m.panel.INTRO_SECTION, m.panel.GARAGE_INTRO_KEY, true)   # 정비소 사장 첫 설명은 본 것으로
	Prefs.set_value("ui/guide", false)
	await _frames(3)
	m.screen.enter_full()
	await _frames(3)
	Engine.time_scale = 0.0   # 배송이 m.rng·돈을 안 쓰게 (계기판 시계는 진짜 초)
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	await _frames(2)

	await _tension()
	_report("① 긴장 길이 = 조이기 %.1f + (+0~+9 %.1f, +10~+17 %.1f, +18~ %.1f초), 그동안 돈·단계 그대로, +18 둘레 빨강·떨림, 퍼짐 확률 있으면 경고등" % [
			Feel.GAUGE_TIGHTEN, Feel.GAUGE_TENSION[0][1], Feel.GAUGE_TENSION[1][1], Feel.GAUGE_TENSION[2][1]])
	await _results()
	_report("② 결과: 성공 '+N → +M' 불꽃·번쩍 / 유지 '그대로 +N' 김 / 퍼짐 '엔진 퍼짐… +15'·스페어 글·유리 깨짐 → 다 본 뒤 예전 퍼짐 글, 퍼진 직후 사장 기본 얼굴")
	await _skip()
	_report("③ 조이기·긴장 중 아무 데나 누르면 바로 굴림, 결과 중 누르면 바로 닫힘")
	await _short()
	_report("④ 설정 '강화 연출 짧게' → 조이기·긴장 각 %.1f초" % Feel.GAUGE_SHORT)
	await _calm()
	_report("⑤ 움직임 줄이기 → 떨림·번쩍·불꽃·김 없이 바늘과 글만")
	await _same()
	_report("⑥ 씨앗 없이 여러 번: 계기판 결과 = 계산 결과, 한 번 누를 때 돈·단계는 한 프레임에서만 바뀜")
	await _again()
	_report("⑦ +0~+9는 결과가 뜨자마자 [강화]를 다시 누를 수 있음")
	await _place()
	_report("⑧ 계기판은 큰 화면 왼쪽 그림 안, U49 팝업은 계기판이 사라진 뒤")
	await _small_tag()
	_report("⑨ U51 작은 창 트럭 오른쪽 '+N' (구간 색·어두운 외곽선·창 안), 단계가 바뀌면 글·색도, 큰 화면엔 없음")
	await _u67()
	_report("⑩ U67 계기판 둥근 테 채움 (원 위 끝이 캔버스 안, 960·1440), 성공 불꽃 순간 burst 한 번·유지는 없음, 운전 화면 치고 나감 + 반짝임 (안에 끝남), 추월 치고 나감은 반짝임 없음")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


# ---------------- 도우미 ----------------

func _prep(star: int) -> void:
	var t = m.state.truck(0)
	t.star = star
	m.state.money = 1000000000000
	m.state.spares = 10
	await _frames(2)


func _seed_for(want: int) -> void:
	var c := Enhance.chances_for(m.balance, m.state, 0)
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want:
			m.rng.seed = k
			return


func _tries() -> int:
	var t = m.state.truck(0)
	return t.success_count + t.fail_count + t.destroy_count


## [강화]를 진짜로 누르고 조이기·긴장이 끝날 때까지 (또는 skip_after프레임 뒤 아무 데나 누름). [진짜 초, 그동안 돈·단계·횟수 그대로]
func _press(skip_after := -1) -> Array:
	var t = m.state.truck(0)
	var before := [m.state.money, t.star, _tries()]
	_seen.clear()
	await _click_held(m.panel.engine._enhance_button.get_global_rect().get_center())
	var t0: int = m.gauge._at
	var same := true
	var n := 0
	while m.gauge.phase == "build" and n < 5000:
		for f: Array in m.gauge.fx_shown:
			_seen["build:" + str(f[0])] = true
		same = same and [m.state.money, t.star, _tries()] == before
		if n == skip_after:
			var at: Vector2 = m.canvas_rect.position + m.canvas_rect.size * Vector2(0.1, 0.15)
			await _click_held(at)
		await process_frame
		n += 1
	return [(Time.get_ticks_msec() - t0) / 1000.0, same]


## 계기판 결과를 끝까지 (보이는 것 모음)
func _watch_result() -> void:
	var n := 0
	while m.gauge.phase == "result" and n < 5000:
		for f: Array in m.gauge.fx_shown:
			_seen["result:" + str(f[0])] = true
		await process_frame
		n += 1
	while m.enhancing and n < 6000:
		await process_frame
		n += 1
	await _frames(1)


# ---------------- ① ----------------

func _tension() -> void:
	m.suspense_scale = 1.0
	for star: int in [5, 12, 18]:
		await _prep(star)
		_seed_for(Enhance.Result.FAIL)
		var destroy: bool = Enhance.chances_for(m.balance, m.state, 0)["destroy"] > 0.0
		var want := Feel.GAUGE_TIGHTEN + Gauge.tension(star)
		var got: Array = await _press()
		_check(got[0] >= want - 0.03 and got[0] <= want + 0.2, "+%d 조이기+긴장 %.2f초 (기대 %.2f)" % [star, got[0], want])
		_check(got[1], "+%d 뜸 동안 돈·단계·횟수가 바뀜" % star)
		var hot := star >= 18
		_check(_seen.has("build:rim") == hot and _seen.has("build:shake") and _seen.has("build:lamp") == destroy,
				"+%d 둘레 빨강 %s (기대 %s) 떨림 %s 경고등 %s (퍼짐 확률 %s)" % [star, _seen.has("build:rim"), hot, _seen.has("build:shake"), _seen.has("build:lamp"), destroy])
		await _watch_result()


# ---------------- ② ----------------

func _results() -> void:
	m.suspense_scale = 0.5
	var p = m.panel
	await _prep(12)
	_seed_for(Enhance.Result.SUCCESS)
	await _press()
	var text: String = m.gauge.label.text
	await _watch_result()
	_check(text == "+12 → +13" and _seen.has("result:burst") and _seen.has("result:flash"), "성공 '%s' 불꽃 %s 번쩍 %s" % [text, _seen.has("result:burst"), _seen.has("result:flash")])
	await _prep(12)
	_seed_for(Enhance.Result.FAIL)
	await _press()
	text = m.gauge.label.text
	await _watch_result()
	_check(text == "그대로 +12" and _seen.has("result:puff") and not _seen.has("result:burst"), "유지 '%s' 김 %s" % [text, _seen.has("result:puff")])
	await _prep(18)
	_seed_for(Enhance.Result.DESTROY)
	p._bubbles = Feel.SHOP_LAUGH_EVERY - 1   # 다음 말풍선 = 웃는 얼굴 차례 (퍼짐 결과 한마디)
	await _press()
	var drop: int = m.state.truck(0).star
	text = m.gauge.label.text
	var note: String = m.gauge.note_label.text
	var early: String = p._result.text   # 계기판 결과 중에는 예전 퍼짐 글이 아직 없음
	await _watch_result()
	_check(text == "엔진 퍼짐… +%d" % drop and note == tr("RESULT_DESTROY_NOTE") % [drop, m.state.spares] and drop == m.balance.broken_drop_to,
			"퍼짐 '%s' / '%s' (+%d)" % [text, note, drop])
	_check(_seen.has("result:crack") and _seen.has("result:smoke") and _seen.has("result:red") and _seen.has("result:lamp"),
			"퍼짐 그림 %s" % [_seen.keys()])
	_check(early != tr("RESULT_DESTROY") and p._result.text == tr("RESULT_DESTROY"), "예전 퍼짐 글: 계기판 중 '%s' → 뒤 '%s'" % [early, p._result.text])
	var pic = p.picture
	_check(pic.npc_laugh != null and p._bubbles % Feel.SHOP_LAUGH_EVERY == 0 and pic.face() != pic.npc_laugh,
			"퍼짐 직후 사장 얼굴: 웃음 차례(말풍선 %d)인데 웃는 얼굴 %s (웃음 그림 %s)" % [p._bubbles, pic.face() == pic.npc_laugh, pic.npc_laugh != null])


# ---------------- ③ ----------------

func _skip() -> void:
	m.suspense_scale = 1.0
	await _prep(18)
	_seed_for(Enhance.Result.SUCCESS)
	var n0 := _tries()
	var got: Array = await _press(3)
	_check(got[0] < 0.5 and m.gauge.skipped and _tries() == n0 + 1 and m.gauge.phase == "result" and m.gauge.label.text == "+18 → +19",
			"긴장 중 누름: %.2f초 만에 굴림 (기대 %.1f초보다 훨씬 빨리) 건너뜀 %s 횟수 +%d '%s'" % [got[0], Feel.GAUGE_TIGHTEN + Gauge.tension(18), m.gauge.skipped, _tries() - n0, m.gauge.label.text])
	m.gauge.skipped = false
	await _frames(3)
	await _click_held(m.canvas_rect.position + m.canvas_rect.size * Vector2(0.1, 0.15))
	_check(m.gauge.phase == "" and m.gauge.skipped and not m.gauge.visible, "결과 중 누름: 계기판 '%s' 보임 %s" % [m.gauge.phase, m.gauge.visible])
	await _watch_result()


# ---------------- ④ ----------------

func _short() -> void:
	m.suspense_scale = 1.0
	Prefs.set_value("ui/fx_short", true)
	await _prep(18)
	_seed_for(Enhance.Result.FAIL)
	var got: Array = await _press()
	var want := Feel.GAUGE_SHORT * 2.0
	_check(got[0] >= want - 0.03 and got[0] <= want + 0.2, "짧게 +18 조이기+긴장 %.2f초 (기대 %.2f)" % [got[0], want])
	await _watch_result()
	Prefs.set_value("ui/fx_short", false)


# ---------------- ⑤ ----------------

func _calm() -> void:
	m.suspense_scale = 0.5
	Prefs.set_value("ui/reduce_motion", true)
	var shown := {}
	for want: int in [Enhance.Result.SUCCESS, Enhance.Result.FAIL, Enhance.Result.DESTROY]:
		await _prep(18)
		_seed_for(want)
		await _press()
		var text: String = m.gauge.label.text
		await _watch_result()
		shown.merge(_seen)
		_check(text != "", "움직임 줄이기 결과 %d 글이 없음" % want)
	var moving: Array = shown.keys().filter(func(k): return k.get_slice(":", 1) in ["shake", "rim", "burst", "flash", "puff", "crack", "smoke", "red"])
	_check(moving.is_empty() and shown.has("build:needle") and shown.has("result:needle"), "움직임 줄이기인데 %s (바늘 %s)" % [moving, shown.has("result:needle")])
	Prefs.set_value("ui/reduce_motion", false)


# ---------------- ⑥ ----------------

func _same() -> void:
	m.suspense_scale = 0.05
	m.balance.rank_reward_hours = 0.0   # 준비: 순위 보상 끔 (v11 C35 json 0.57: 강화로 순위가 오르면 다음 배송에 보너스 돈 → 이 확인은 강화 돈만 봄)
	m.balance.rank_reward_top_hours = 0.0
	var kinds := { "success": 0, "fail": 0, "destroy": 0 }
	for k in 24:
		await _prep([3, 12, 18, 19, 20, 21][k % 6])
		var t = m.state.truck(0)
		var before := [t.success_count, t.fail_count, t.destroy_count]
		var s0: int = t.star
		var money_frames := 0
		var star_frames := 0
		var last := [m.state.money, t.star]
		await _click_held(m.panel.engine._enhance_button.get_global_rect().get_center())
		var n := 0
		while (m.gauge.phase != "" or m.enhancing) and n < 3000:
			if m.state.money != last[0]:
				money_frames += 1
			if t.star != last[1]:
				star_frames += 1
			last = [m.state.money, t.star]
			await process_frame
			n += 1
		var calc := "success" if t.success_count > before[0] else ("fail" if t.fail_count > before[1] else ("destroy" if t.destroy_count > before[2] else "?"))
		_check(m.gauge.result == calc, "%d번째 (+%d): 계기판 '%s' ≠ 계산 '%s'" % [k, s0, m.gauge.result, calc])
		_check(money_frames <= 1 and star_frames <= 1, "%d번째: 돈 %d번·단계 %d번 바뀜" % [k, money_frames, star_frames])
		if kinds.has(calc):
			kinds[calc] += 1
	print("    씨앗 없이 24번: %s" % [kinds])


# ---------------- ⑦ ----------------

func _again() -> void:
	m.suspense_scale = 1.0
	await _prep(3)
	_seed_for(Enhance.Result.SUCCESS)
	await _press()
	await _frames(1)
	var ready: bool = not m.enhancing and not m.panel.engine._enhance_button.disabled and m.gauge.phase == "result"
	var n0 := _tries()
	_seed_for(Enhance.Result.SUCCESS)
	await _click_held(m.panel.engine._enhance_button.get_global_rect().get_center())
	_check(ready and m.gauge.phase == "build" and m.enhancing, "+4 결과 중 [강화]: 바로 누를 수 있음 %s, 계기판 '%s'" % [ready, m.gauge.phase])
	while m.gauge.phase == "build":
		await process_frame
	_check(_tries() == n0 + 1 and m.state.truck(0).star == 5, "다시 누른 강화: 횟수 +%d, +%d" % [_tries() - n0, m.state.truck(0).star])
	await _watch_result()


# ---------------- ⑧ ----------------

func _place() -> void:
	m.suspense_scale = 0.5
	await _prep(12)
	_seed_for(Enhance.Result.SUCCESS)
	var n0: int = m.town.powers_shown.size()
	await _click_held(m.panel.engine._enhance_button.get_global_rect().get_center())
	await _frames(2)
	var left := Rect2(m.canvas_rect.position, Vector2(m.canvas_rect.size.x / 2.0, m.canvas_rect.size.y))
	var dial: Rect2 = m.gauge.dial
	_check(left.encloses(dial) and dial.size.x > left.size.x * 0.3, "계기판 %s (왼쪽 그림 %s)" % [dial, left])
	var early := false
	var n := 0
	while m.gauge.active() and n < 3000:
		early = early or m.town.powers_shown.size() > n0
		await process_frame
		n += 1
	await _frames(3)
	_check(not early and m.town.powers_shown.size() == n0 + 1, "U49 팝업: 계기판 중에 뜸 %s, 뒤에 %d개" % [early, m.town.powers_shown.size() - n0])


# ---------------- ⑨ U51 ----------------

func _small_tag() -> void:
	var town = m.town
	var t = m.state.truck(0)
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
	await _frames(3)
	_check(not town.star_tag.is_visible_in_tree(), "큰 화면에 작은 창 '+N'이 보임")
	m.screen.enter_small()
	root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale
	await _frames(4)
	for star: int in [3, 12, 20]:
		t.star = star
		await _frames(3)
		var tag: Label = town.star_tag
		var tr_view: Vector2 = town.to_view(town._truck_rect().end)
		var tr_mid: Vector2 = town.to_view(town._truck_rect().get_center())
		var r := tag.get_global_rect()
		_check(tag.is_visible_in_tree() and tag.text == "+%d" % star and tag.get_theme_color("font_color") == Power.tier_color(Power.tier(star))
				and tag.get_theme_constant("outline_size") > 0 and r.position.x >= tr_view.x - 1.0 and absf(r.get_center().y - tr_mid.y) <= r.size.y
				and Rect2(Vector2.ZERO, Vector2(root.size)).encloses(r),
				"작은 창 +%d: '%s' 보임 %s 색 %s 자리 %s (트럭 오른쪽 끝 %s, 창 %s)" % [star, tag.text, tag.is_visible_in_tree(), tag.get_theme_color("font_color"), r, tr_view, root.size])
	m.screen.enter_full()
	root.size = BIG_SIZE
	await _frames(3)


# ---------------- ⑩ U67 ----------------

func _u67() -> void:
	var g: Array = Feel.GAUGE_ART_RIM
	var cells: Array = Gauge.rim_cells()
	var base: Vector2i = Gauge.fx("gauge_base").get_size()
	var rows: Array = cells.map(func(c): return c[0].y)
	_check(not cells.is_empty() and rows.min() == floori(g[1] - g[2]) and not cells.any(func(c): return Rect2i(Vector2i.ZERO, base).has_point(c[0])),
			"테 칸 %d개, 맨 윗줄 %s (기대 %d)" % [cells.size(), rows.min() if rows.size() else null, floori(g[1] - g[2])])
	var bursts := []
	var on_burst := func(first: bool): bursts.append([first, m.gauge.first_tier, m.gauge._secs()])
	m.gauge.burst.connect(on_burst)
	m.suspense_scale = 0.5
	var axis := Gauge._v2(Gauge.man().get("gauge_base", {}).get("axis"), Vector2(48, 48))
	for size: Vector2i in [Vector2i(960, 540), Vector2i(1440, 810)]:
		root.size = size
		await _frames(3)
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(2)
		if m.panel._open_tween != null and m.panel._open_tween.is_valid():
			m.panel._open_tween.custom_step(1.0)
		await _prep(7)
		_seed_for(Enhance.Result.SUCCESS)
		var n0 := bursts.size()
		await _press()
		var tops := []
		var rim := false
		var k := 0
		while m.gauge.phase == "result" and k < 3000:
			var ak: int = m.gauge.art_scale()
			var c: Vector2 = m.gauge.dial.get_center()
			tops.append(c.y + (g[1] - g[2] - axis.y) * ak)
			rim = rim or m.gauge.fx_shown.any(func(f): return f[0] == "rim_fill")
			await process_frame
			k += 1
		await _watch_result()
		print("    %s: 원 위 끝 %.1f~%.1f (캔버스 위 %.1f), 테 채움 %s, burst %s" % [size, tops.min(), tops.max(), m.canvas_rect.position.y, rim, bursts.slice(n0)])
		_check(not tops.is_empty() and tops.min() >= maxf(0.0, m.canvas_rect.position.y) and rim and bursts.size() == n0 + 1 and bursts[-1][0] == bursts[-1][1]
				and bursts[-1][2] >= Feel.GAUGE_SWING, "%s 원 위 끝 %s 테 %s burst %s" % [size, tops.min() if tops.size() else null, rim, bursts.slice(n0)])
	root.size = BIG_SIZE
	await _frames(3)
	await _prep(7)   # 유지 → burst 없음
	_seed_for(Enhance.Result.FAIL)
	var nf := bursts.size()
	await _press()
	await _watch_result()
	_check(bursts.size() == nf, "유지인데 burst %s" % [bursts.slice(nf)])
	m.gauge.burst.disconnect(on_burst)
	# 운전 화면: 치고 나감 + 반짝임 (지난 성공의 트럭 위 글이 운전 화면에서 뜸)
	await _prep(7)
	_seed_for(Enhance.Result.SUCCESS)
	await _press()
	await _watch_result()
	var side = m.town.side
	Engine.time_scale = 1.0   # 옆 화면 연출 시계가 흐르게 (이 확인의 마지막 차례라 배송이 돌아도 됨)
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
	var seen := []
	for i in 240:
		await process_frame
		if side.glint_left > 0.0:
			seen.append([side.glint_left, side.kick_left, side.fx_shown.any(func(f): return f[0] == "glint")])
		elif not seen.is_empty():
			break
	print("    반짝임 %d프레임 (처음 %s)" % [seen.size(), seen[0] if seen.size() else null])
	_check(seen.size() > 3 and seen.all(func(x): return x[0] <= x[1] + 0.0001) and seen.slice(1).any(func(x): return x[2]),
			"반짝임 %s" % [seen.slice(0, 4)])
	side.kick()   # 길 라이벌 추월 = 치고 나가기만
	await _frames(3)
	_check(side.kick_left > 0.0 and side.glint_left == 0.0, "추월 치고 나감에 반짝임 %s" % side.glint_left)
	_check(Feel.SIDE_GLINT_SECONDS <= Feel.SIDE_KICK_SECONDS, "반짝임 %s초 > 치고 나감 %s초" % [Feel.SIDE_GLINT_SECONDS, Feel.SIDE_KICK_SECONDS])


# ---------------- 공통 ----------------

## 사람 클릭: 옮김 → 누름 → 몇 프레임 뒤 뗌
func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(1)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)
		await _frames(1)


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
