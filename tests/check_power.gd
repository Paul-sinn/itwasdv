## v11 다듬기 3 "강해진 것이 눈에 보이게" 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 3"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 값은 계산 쪽 함수 그대로 비교 (Trip.hourly_net·hourly_net_at, GameState.new_game)
## ① U45 배송력 글: 큰 운전 화면 왼쪽 위 "배송력 N" = 보는 트럭 Trip.hourly_net 반올림, 정비소 [강화] "배송력 N → M" (M = hourly_net_at 다음 단계), 최고 단계 "배송력 N"
## ② 정비소 [강화] 성공 (진짜 클릭) → 가게 화면 가운데 위(왼쪽 그림 가운데) "배송력 N ▲ +차이" 금색, 숫자가 드르륵 올라감 (보이는 값이 늘기만 하고 끝 = 새 값),
##    POWER_SECONDS 뒤 사라짐. 운전 화면으로 돌아오면 트럭 위 "+3 → +4"만 (시간당 줄 없음)
## ③ 운전 화면에서 무엇으로든 오름 → 위 버튼 줄 아래 가운데, 왼쪽 위 판·알림과 안 겹침
## ④ 내려감 → 회색 "배송력 N ▼ −차이", 드르륵 없음 (첫 프레임부터 끝 값)
## ⑤ 움직임 줄이기 → 오를 때도 첫 프레임부터 끝 값
## ⑥ 트럭 탭을 바꾸면 그 트럭 배송력 (팝업 없음), 작은 창에서 바뀐 것은 팝업 없음 (큰 화면으로 와도)
## ⑦ U47 "처음보다 ×N배" = 지금 배송력 ÷ 새 게임 내 트럭 배송력, 소수 한 자리·100배부터 정수, 팝업 아래 줄·정비소 [강화] 줄
## ⑧ en 글에 한글·키 없음
## ⑨ U46 구간 (+5·+10·+15·+18·+20·+25)마다 옆모습 겹 (둘레 빛 +10, 잔상 +18, 불티 +20, 무지개 +25가 돎, 달리면 김 +5·불꽃 +15), 색 = 구간 색,
##    트럭 탭 글자 색 = 구간 색, 작은 창 뒷모습 겹, 가게에서 구간을 처음 넘으면 운전 화면에 "+10 달성" + 번쩍 (다시 넘으면 없음, 움직임 줄이기면 글만)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_power.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_power.json"
const TEST_SETTINGS := "user://test_power_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)

var m: Node
var checks := 0
var fails := 0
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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	ScreenMode.save_value(m.panel.INTRO_SECTION, m.panel.GARAGE_INTRO_KEY, true)   # 정비소 사장 첫 설명은 본 것으로 (check_hook ③에서 봄)
	Prefs.set_value("ui/guide", false)   # 안내 말풍선이 가리키는 곳은 check_hook·v11
	await _frames(3)
	Engine.time_scale = 0.0   # 배송으로 돈·값이 바뀌지 않게 (팝업 시간은 진짜 초)

	await _text()
	_report("① U45 (U47 새 게임 = ×1.0배) 왼쪽 위 '배송력 N' = 보는 트럭 Trip.hourly_net 반올림, 정비소 '배송력 N → M' (다음 단계 hourly_net_at), 최고 단계 '배송력 N'")
	await _shop_up()
	_report("② 정비소 [강화] 성공 → 가게 왼쪽 그림 가운데 위 '배송력 N ▲ +차이' 금색·드르륵, 몇 초 뒤 사라짐, 운전 화면 트럭 위는 '+3 → +4'만")
	await _drive_up()
	_report("③ 운전 화면에서 오름 → 위 가운데, 왼쪽 위 판·알림과 안 겹침")
	await _down()
	_report("④ 내려감 → 회색 '▼ −차이', 드르륵 없음")
	await _calm()
	_report("⑤ 움직임 줄이기 → 오를 때도 바로 끝 값")
	await _quiet()
	_report("⑥ 트럭 탭 바꾸기·작은 창에서 바뀐 것은 팝업 없음, 탭을 바꾸면 그 트럭 배송력")
	await _times()
	_report("⑦ U47 '처음보다 ×N배' = 배송력 ÷ 새 게임 내 트럭 배송력 (소수 한 자리, 100배부터 정수), 팝업 아래·정비소 [강화]")
	await _en()
	_report("⑧ en 글에 한글·키 없음")
	await _aura()
	_report("⑨ U46 구간마다 옆모습·뒷모습 겹·색, 탭 글자 색, 처음 넘으면 '+10 달성' + 번쩍 (한 번만, 움직임 줄이기면 글만)")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _power(i := 0) -> int:
	return roundi(Trip.hourly_net(m.balance, m.state, i))


## 떠 있는 팝업을 지움 (다음 기준이 앞 팝업과 섞이지 않게)
func _clear() -> void:
	m.town._power_left = 0.0
	m.town._apply_visibility()


func _times_want(i := 0) -> String:
	var base := roundi(Trip.hourly_net(m.balance, GameState.new_game(), 0))
	var r := float(_power(i)) / float(base)
	return "처음보다 ×%s배" % ("%d" % roundi(r) if r >= 100.0 else "%.1f" % r)


# ---------------- ① ----------------

func _text() -> void:
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	var town = m.town
	await _drive()
	_check(t.star == 0 and _times_want() == "처음보다 ×1.0배", "U47 새 게임 +0인데 '%s'" % _times_want())   # 처음 상태 = 새 게임
	t.star = 3
	await _frames(2)
	_check(town._hourly_label.is_visible_in_tree() and town._hourly_label.text == "배송력 %s" % Fmt.count(_power()),
			"운전 화면 '%s' (기대 '배송력 %s')" % [town._hourly_label.text, Fmt.count(_power())])
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var want := "배송력 %s → %s" % [Fmt.count(_power()), Fmt.count(roundi(Trip.hourly_net_at(b, s, 0, 4)))]
	_check(m.panel.engine._income.text == want, "정비소 '%s' (기대 '%s')" % [m.panel.engine._income.text, want])
	t.star = b.max_star
	await _frames(2)
	_check(m.panel.engine._income.text == "배송력 %s" % Fmt.count(_power()), "최고 단계 정비소 '%s'" % m.panel.engine._income.text)
	t.star = 3
	await _drive()
	_clear()


# ---------------- ② ----------------

func _shop_up() -> void:
	var s = m.state
	var t = s.truck(0)
	var town = m.town
	var p = m.panel
	s.money = 1000000000000
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(1)
	_clear()
	var old := _power()
	var n0: int = town.powers_shown.size()
	m.suspense_scale = 0.05
	_seed_for(Enhance.Result.SUCCESS, t.star)
	await _click_held(p.engine._enhance_button.get_global_rect().get_center())
	var seen: Array[int] = []   # 팝업이 뜬 뒤 드르륵 동안 보인 값 (강화 결과 연출과 같이 돔)
	var waited := 0
	while waited < 2000 and (seen.is_empty() or town._power_t < Feel.POWER_ROLL_SECONDS):
		if town.power_pop.visible and town.powers_shown.size() > n0:
			seen.append(town._power_value())
		await process_frame
		waited += 1
	await _until_done()
	await _frames(1)
	var new := _power()
	var want := "배송력 %s ▲ +%s" % [Fmt.count(new), Fmt.count(new - old)]
	var rolled: bool = seen.size() >= 3 and seen[0] < new and range(1, seen.size()).all(func(k): return seen[k] >= seen[k - 1])
	_check(t.star == 4 and town.powers_shown.size() == n0 + 1 and town.powers_shown.back() == want, "팝업 글 %s (기대 '%s', +%d)" % [town.powers_shown.slice(n0), want, t.star])
	_check(rolled and seen.back() == new and town.power_pop.text == want, "드르륵: 본 값 %d개 %s…%s, 끝 '%s'" % [seen.size(), seen.slice(0, 3), seen.slice(-2), town.power_pop.text])
	var pr: Rect2 = town.power_pop.get_global_rect()
	var left := Rect2(m.canvas_rect.position, Vector2(m.canvas_rect.size.x / 2.0, m.canvas_rect.size.y))
	_check(m.view == m.View.SHOP and town.power_pop.is_visible_in_tree() and town.power_pop.get_theme_color("font_color") == Feel.COLOR_STAR
			and left.encloses(pr) and absf(pr.get_center().x - left.get_center().x) <= 2.0 and pr.position.y >= m.back_button.get_global_rect().end.y - 1.0,
			"가게 팝업 자리 %s (왼쪽 절반 %s) 색 %s" % [pr, left, town.power_pop.get_theme_color("font_color")])
	_check(town.power_times.is_visible_in_tree() and town.power_times.get_global_rect().position.y >= pr.end.y - 1.0, "팝업 아래 ×배 줄 %s" % town.power_times.get_global_rect())
	await create_timer(Feel.POWER_SECONDS - Feel.POWER_ROLL_SECONDS + 0.3, true, false, true).timeout
	await _frames(1)
	_check(not town.power_pop.is_visible_in_tree() and not town.power_times.is_visible_in_tree(), "%s초 뒤에도 남음" % Feel.POWER_SECONDS)
	await _drive()
	_check(town.hooks_shown.back() == "+3 → +4", "트럭 위 '%s' (기대 '+3 → +4'만)" % town.hooks_shown.back())
	town._hook_left = 0.0
	_clear()


# ---------------- ③ ----------------

func _drive_up() -> void:
	var town = m.town
	var t = m.state.truck(0)
	town.notify("알림 확인용 한 줄입니다 조금 길게", true)
	var old := _power()
	t.star += 1   # 무엇으로 올랐든 (세팅·능력치·업그레이드도 같은 길: 배송력 값만 봄)
	await _frames(2)
	var want := "배송력 %s ▲ +%s" % [Fmt.count(_power()), Fmt.count(_power() - old)]
	var pr: Rect2 = town.power_pop.get_global_rect().merge(town.power_times.get_global_rect())
	var top: float = m.settings_button.get_global_rect().end.y
	_check(m.view == m.View.DRIVE and town.power_pop.is_visible_in_tree() and town.powers_shown.back() == want, "운전 화면 팝업 '%s' (기대 '%s')" % [town.powers_shown.back(), want])
	_check(m.canvas_rect.encloses(pr) and absf(pr.get_center().x - m.canvas_rect.get_center().x) <= 2.0 and pr.position.y >= top - 1.0
			and not pr.intersects(town.hud_plate.get_global_rect()) and not (town._notice.visible and pr.intersects(town._notice.get_global_rect())),
			"자리 %s 캔버스 %s 위 줄 %s 판 %s 알림 %s" % [pr, m.canvas_rect, top, town.hud_plate.get_global_rect(), town._notice.get_global_rect()])
	town._notice_queue.clear()
	_clear()


# ---------------- ④ ----------------

func _down() -> void:
	var town = m.town
	var t = m.state.truck(0)
	var old := _power()
	t.star -= 2
	await _frames(1)
	await _frames(1)
	var want := "배송력 %s ▼ −%s" % [Fmt.count(_power()), Fmt.count(old - _power())]
	_check(town.power_pop.is_visible_in_tree() and town.power_pop.text == want and town.powers_shown.back() == want
			and town.power_pop.get_theme_color("font_color") == Feel.COLOR_POWER_DOWN,
			"내려감 '%s' (기대 '%s') 색 %s" % [town.power_pop.text, want, town.power_pop.get_theme_color("font_color")])
	_clear()


# ---------------- ⑤ ----------------

func _calm() -> void:
	var town = m.town
	var t = m.state.truck(0)
	Prefs.set_value("ui/reduce_motion", true)
	var old := _power()
	t.star += 2
	await _frames(1)
	await _frames(1)
	var want := "배송력 %s ▲ +%s" % [Fmt.count(_power()), Fmt.count(_power() - old)]
	_check(town.power_pop.is_visible_in_tree() and town.power_pop.text == want, "움직임 줄이기 첫 프레임 '%s' (기대 '%s')" % [town.power_pop.text, want])
	Prefs.set_value("ui/reduce_motion", false)
	_clear()


# ---------------- ⑥ ----------------

func _quiet() -> void:
	var s = m.state
	var town = m.town
	s.money = 1000000000000
	s.company_stage = GameState.AGENCY   # 보조 트럭은 대리점부터 (준비로만)
	_check(Company.buy_helper(m.balance, s), "2호차를 못 들임")
	await _frames(3)
	_clear()
	var n: int = town.powers_shown.size()
	await _click_held(town.truck_tabs[1].get_global_rect().get_center())
	await _frames(3)
	_check(town.view_truck == 1 and town._hourly_label.text == "배송력 %s" % Fmt.count(_power(1)) and _power(1) != _power(0) and town.powers_shown.size() == n,
			"2호차 탭: '%s' (기대 '배송력 %s', 내 트럭 %s), 팝업 %s" % [town._hourly_label.text, Fmt.count(_power(1)), Fmt.count(_power(0)), town.powers_shown.slice(n)])
	await _click_held(town.truck_tabs[0].get_global_rect().get_center())
	await _frames(3)
	await Walk.to_small(self, m)
	s.truck(0).star += 1
	await _frames(3)
	await _drive()
	await _frames(2)
	_check(town.powers_shown.size() == n and not town.power_pop.is_visible_in_tree(), "작은 창에서 오른 것이 팝업 %s" % [town.powers_shown.slice(n)])


# ---------------- ⑦ U47 ----------------

func _times() -> void:
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	var town = m.town
	var base := roundi(Trip.hourly_net(b, GameState.new_game(), 0))
	_check(Power.base(b) == base and base > 0, "처음 배송력 %d (기대 %d)" % [Power.base(b), base])
	var hundred := -1   # 100배를 넘는 첫 단계 (정수 표기 확인용)
	for k in b.max_star + 1:
		t.star = k
		if float(_power()) / float(base) >= 100.0:
			hundred = k
			break
	for k: int in ([0, 7] + ([hundred] if hundred >= 0 else [])):
		t.star = k
		await _frames(2)
		var want := _times_want()
		_check(town.power_times.text == want or not town.power_times.visible, "+%d 팝업 아래 '%s' (기대 '%s')" % [k, town.power_times.text, want])
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(2)
		_check(m.panel.engine.times_label.is_visible_in_tree() and m.panel.engine.times_label.text == want, "+%d 정비소 '%s' (기대 '%s')" % [k, m.panel.engine.times_label.text, want])
		await _drive()
		_clear()
	if hundred < 0:
		print("    [참고] 최고 단계까지 100배를 안 넘어 정수 표기는 못 봄")
	else:
		_check(not _times_want().contains("."), "100배 넘는데 소수 '%s'" % _times_want())
	t.star = 0
	await _frames(2)
	_clear()


# ---------------- ⑧ ----------------

func _en() -> void:
	TranslationServer.set_locale("en")
	var town = m.town
	var t = m.state.truck(0)
	t.star += 1
	await _frames(2)
	var texts: Array = [town._hourly_label.text, town.power_pop.text, town.power_times.text]
	t.star -= 1
	await _frames(2)
	texts.append(town.power_pop.text)
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	texts.append_array([m.panel.engine._income.text, m.panel.engine.times_label.text])
	print("    en: %s" % [texts])
	_check(texts.all(func(x): return x != "" and not _hangul.search(x) and not x.begins_with("POWER_") and not x.contains("_POWER")), "en %s" % [texts])
	TranslationServer.set_locale("ko")
	await _drive()
	_clear()


# ---------------- ⑨ U46 ----------------

func _aura() -> void:
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	var town = m.town
	await _drive()
	var want := { 0: 0, 4: 0, 5: 1, 10: 2, 15: 3, 18: 4, 20: 5, 25: 6 }   # 단계 → 구간 (지시서 표)
	for star: int in want:
		if star > b.max_star:
			continue
		t.star = star
		await _frames(3)
		var n: int = want[star]
		var fx: Array = town.side.fx_shown.filter(func(f): return f[0] == "aura")
		if n == 0:
			_check(fx.is_empty() and not town.truck_tabs[0].has_theme_color_override("font_color"), "+%d 겹이 있음 %s" % [star, fx])
			continue
		var layers: Array = fx[0][2] if not fx.is_empty() else []
		var ok: bool = not fx.is_empty() and fx[0][1] == n and layers.has("glow") == (n >= 2) and layers.has("afterimage") == (n >= 4) \
				and layers.has("sparks") == (n >= 5) and layers.has("rainbow") == (n >= 6) and (not layers.has("steam") or layers.has("flame") == (n >= 3))
		_check(ok, "+%d 옆모습 구간 %s 겹 %s (기대 구간 %d)" % [star, fx[0][1] if not fx.is_empty() else -1, layers, n])
		if n < 6:
			_check(not fx.is_empty() and fx[0][3] == Feel.STAR_TIERS[n - 1][1], "+%d 겹 색 %s" % [star, fx[0][3] if not fx.is_empty() else null])
		_check(town.truck_tabs[0].get_theme_color("font_color") == Power.tier_color(n), "+%d 탭 글자 색 %s" % [star, town.truck_tabs[0].get_theme_color("font_color")])
	if b.max_star >= 25:   # +25 무지개는 돎 (움직임 줄이기면 그대로). 옆 화면 연출 시계는 게임 배속을 따라서 이때만 1배로
		var c0: Color = town.side.fx_shown.filter(func(f): return f[0] == "aura")[0][3]
		Engine.time_scale = 1.0
		await create_timer(0.4, true, false, true).timeout
		await _frames(1)
		Engine.time_scale = 0.0
		var c1: Color = town.side.fx_shown.filter(func(f): return f[0] == "aura")[0][3]
		_check(c0 != c1, "+25 무지개가 안 돎 %s %s" % [c0, c1])
	# 작은 창 뒷모습
	t.star = 18
	await Walk.to_small(self, m)
	await _frames(3)
	var rear = town.trucks[0]
	var rear_want: Array = ["steam", "glow", "afterimage"] if rear.flaming() else ["steam", "glow", "flame", "afterimage"]   # 오버부스트·성공 불꽃 중이면 그 불꽃만
	_check(rear.tier == 4 and rear.aura_layers() == rear_want, "작은 창 +18 뒷모습 구간 %d 겹 %s (기대 %s, 그림은 진짜 창 녹화)" % [rear.tier, rear.aura_layers(), rear_want])
	await _drive()
	# 가게에서 +9 → +10 (구간을 처음 넘음) → 운전 화면 "+10 달성" + 번쩍
	t.star = 9
	s.stats["best_star"] = 9   # 준비: 회사 최고 단계 +9 (Stats.best_star)
	for i in range(1, s.trucks.size()):
		s.truck(i).star = 0
	var n0: int = town.tiers_shown.size()
	await _enhance_in_shop(Enhance.Result.SUCCESS)
	_check(t.star == 10 and town.tiers_shown.size() == n0 and not town.tier_label.is_visible_in_tree(), "가게에서 글이 먼저 뜸 (+%d) %s" % [t.star, town.tiers_shown.slice(n0)])
	await _drive()
	await _frames(1)
	var flashed: bool = town.side.fx_shown.any(func(f): return f[0] == "tier_flash")
	var lr: Rect2 = town.tier_label.get_global_rect()
	_check(town.tier_label.is_visible_in_tree() and town.tiers_shown.slice(n0) == ["+10 달성"] and town.tier_label.get_theme_color("font_color") == Feel.STAR_TIERS[1][1]
			and flashed and m.canvas_rect.encloses(lr) and absf(lr.get_center().x - m.canvas_rect.get_center().x) <= 2.0 and not lr.intersects(town._hook_top.get_global_rect()),
			"처음 넘음: 글 %s %s 번쩍 %s 자리 %s (트럭 위 글 %s)" % [town.tier_label.is_visible_in_tree(), town.tiers_shown.slice(n0), flashed, lr, town._hook_top.get_global_rect()])
	await create_timer(Feel.TIER_SECONDS + 0.2, true, false, true).timeout
	await _frames(1)
	_check(not town.tier_label.is_visible_in_tree(), "%s초 뒤에도 남음" % Feel.TIER_SECONDS)
	# +10 → +11: 같은 구간 → 글 없음
	await _enhance_in_shop(Enhance.Result.SUCCESS)
	await _drive()
	_check(town.tiers_shown.size() == n0 + 1, "같은 구간인데 글 %s" % [town.tiers_shown.slice(n0)])
	# 움직임 줄이기: +14 → +15 글만 (번쩍 없음)
	Prefs.set_value("ui/reduce_motion", true)
	t.star = 14
	await _enhance_in_shop(Enhance.Result.SUCCESS)
	await _drive()
	await _frames(1)
	_check(t.star != 15 or (town.tiers_shown.back() == "+15 달성" and not town.side.fx_shown.any(func(f): return f[0] == "tier_flash")),
			"움직임 줄이기: +%d 글 %s 번쩍 %s" % [t.star, town.tiers_shown.slice(n0), town.side.fx_shown.filter(func(f): return f[0] == "tier_flash")])
	Prefs.set_value("ui/reduce_motion", false)
	town._hook_left = 0.0
	town._tier_left = 0.0
	_clear()


## 정비소 [강화]를 want 씨앗으로 진짜 클릭 (돈은 넉넉히)
func _enhance_in_shop(want: int) -> void:
	var p = m.panel
	m.state.money = 1000000000000
	m.state.spares = 5
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	if p._open_tween != null and p._open_tween.is_valid():
		p._open_tween.custom_step(1.0)
	await _frames(1)
	m.suspense_scale = 0.05
	_seed_for(want, m.state.truck(0).star)
	await _click_held(p.engine._enhance_button.get_global_rect().get_center())
	await _until_done()


# ---------------- 도우미 ----------------

func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(2)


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


## 사람 클릭: 옮김 → 누름 → 몇 프레임 뒤 뗌
func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)
		if pressed:
			await _frames(6)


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
