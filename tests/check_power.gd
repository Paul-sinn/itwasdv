## v11 다듬기 3 "강해진 것이 눈에 보이게" 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 3"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 값은 계산 쪽 함수 그대로 비교 (Trip.hourly_net·hourly_net_at, GameState.new_game)
## (U49: "배송력"이라는 말은 버림. 시간당 = 보는 트럭 Trip.hourly_net 반올림, ×N배 = 시간당 ÷ 새 게임 내 트럭 시간당 (GameState.new_game))
## ① U49 큰 운전 화면 왼쪽 위 "+N" 아래 "×N배" (금색, "+N" 다음으로 크게), 그 아래 "시간당 +N원", 속도 배수는 "속도 ×N".
##    정비소 [강화] "시간당 N원 → 성공하면 M원" (M = hourly_net_at 다음 단계) + "처음보다 ×a배 → ×b배" (초반 한 단계도 오른 게 보이게), 최고 단계는 한 값
## ② 정비소 [강화] 성공 (진짜 클릭) → 가게 화면 가운데 위(왼쪽 그림 가운데) 큰 줄 "×a배 → ×b배" 금색 + 아래 줄 "시간당 N원 ▲ +차이원",
##    값이 드르륵 올라감 (보이는 값이 늘기만 하고 끝 = 새 값), 두 줄 다 U45 팝업(20)보다 작지 않음, POWER_SECONDS 뒤 사라짐. 운전 화면 트럭 위는 "+3 → +4"만
## ③ 운전 화면에서 무엇으로든 오름 → 위 버튼 줄 아래 가운데, 왼쪽 위 판·알림과 안 겹침
## ④ 내려감 → 두 줄 다 회색 "×b배 → ×a배" / "시간당 N원 ▼ −차이원", 드르륵 없음 (첫 프레임부터 끝 값)
## ⑤ 움직임 줄이기 → 오를 때도 첫 프레임부터 끝 값
## ⑥ 트럭을 바꾸면 (v11 U63 위쪽 탈것 고르기) 그 트럭 ×배·시간당 (팝업 없음), 작은 창에서 바뀐 것은 팝업 없음 (큰 화면으로 와도)
## ⑦ U47 ×N배 = 2배 미만 소수 두 자리 (U49 rec49: 한 자리면 ×1.00 → ×1.04가 그대로 보임)·그 위 한 자리·100배부터 정수, 왼쪽 위·정비소 [강화] 줄
## ⑧ en 글에 한글·키·"power" 없음, strings.csv에 "배송력" 글·키 없음
## ⑨ U46 구간 (+5·+10·+15·+18·+20·+25)마다 옆모습 겹 (둘레 빛 +10, 잔상 +18, 불티 +20, 무지개 +25가 돎, 달리면 김 +5·불꽃 +15), 색 = 구간 색,
##    탈것 고르기 버튼 글자 색 = 구간 색, 작은 창 뒷모습 겹, 가게에서 구간을 처음 넘으면 운전 화면에 "+10 달성" + 번쩍 (다시 넘으면 없음, 움직임 줄이기면 글만)
## ⑩ U48 길 라이벌 트럭 = 순위표 내 바로 위 회사 (1위면 바로 아래): 이름·로고 (U55 Logos.rival)·빠르기 = 우리 배수 × 매출 비율 (0.6~1.6),
##    위 회사는 뒤에서 와서 나를 지나침, 1위면 아래 회사를 내가 따라잡음, v11 U61 1장(시골)도 시골 순위표 바로 위 회사 (시골 로고 순서표). 순위가 오른 순간 넘은 회사 트럭이 나오고
##    내가 휙 지나가면 "○○ 추월! N위" + 치고 나감. 강화 성공 글이 뜨면 길 라이벌과 거리가 더 좁혀짐. en 글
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
const Logos = preload("res://scripts/ui/logos.gd")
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
	_report("① U49 (새 게임 = ×1.0배) 왼쪽 위 '×N배' (금색, +N 다음 크기)·'시간당 +N원'·'속도 ×N', 정비소 '시간당 N원 → 성공하면 M원' + '처음보다 ×a배 → ×b배' (+0도 오른 게 보임), 최고 단계 한 값")
	await _shop_up()
	_report("② 정비소 [강화] 성공 → 가게 왼쪽 그림 가운데 위 '×a배 → ×b배' 금색 + '시간당 N원 ▲ +차이원'·드르륵 (두 줄 다 20 이상), 몇 초 뒤 사라짐, 운전 화면 트럭 위는 '+3 → +4'만")
	await _drive_up()
	_report("③ 운전 화면에서 오름 → 위 가운데, 왼쪽 위 판·알림과 안 겹침")
	await _down()
	_report("④ 내려감 → 두 줄 다 회색 '×b배 → ×a배' / '▼ −차이', 드르륵 없음")
	await _calm()
	_report("⑤ 움직임 줄이기 → 오를 때도 바로 끝 값")
	await _quiet()
	_report("⑥ 트럭 바꾸기 (탈것 고르기)·작은 창에서 바뀐 것은 팝업 없음, 바꾸면 그 트럭 ×배·시간당")
	await _times()
	_report("⑦ U47 ×N배 = 시간당 ÷ 새 게임 내 트럭 시간당 (2배 미만 두 자리·그 위 한 자리·100배부터 정수), 왼쪽 위·정비소 [강화]")
	await _en()
	_report("⑧ en 글에 한글·키·power 없음, strings.csv에 '배송력' 없음")
	await _aura()
	_report("⑨ U46 구간마다 옆모습·뒷모습 겹·색, 탭 글자 색, 처음 넘으면 '+10 달성' + 번쩍 (한 번만, 움직임 줄이기면 글만)")
	await _rivals()
	_report("⑩ U48 길 라이벌 = 바로 위 회사 (1위면 아래)·로고·빠르기, 순위 오른 순간 넘은 회사 추월 '○○ 추월! N위', 강화 성공 뒤 거리 좁혀짐, 시골도 바로 위 회사")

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


## U49 기대 글 (값은 계산 함수, 글 형식은 지시서대로 여기서 따로 맞춤)
func _base() -> int:
	return roundi(Trip.hourly_net(m.balance, GameState.new_game(), 0))


## 시간당 v → 처음보다 배수 글 (100배부터 정수, 2배 미만은 소수 두 자리, 그 사이 한 자리. digits = 2면 두 자리)
func _x(v: int, digits := 0) -> String:
	var r := float(v) / float(_base())
	return "%d" % roundi(r) if r >= 100.0 else ("%.2f" if digits == 2 or r < 2.0 else "%.1f") % r


## "×a배 → ×b배" (같아 보이면 둘 다 두 자리)
func _pair(a: int, b: int) -> String:
	var d := 2 if _x(a) == _x(b) and a != b and float(b) / float(_base()) < 100.0 else 0
	return "×%s배 → ×%s배" % [_x(a, d), _x(b, d)]


## 팝업 두 줄 (다 올라간 뒤)
func _pop_want(old: int, new: int) -> String:
	return _pair(old, new) + "\n" + ("시간당 %s ▲ +%s" if new > old else "시간당 %s ▼ −%s") % [Fmt.money(new), Fmt.money(absi(new - old))]


func _pop_text() -> String:
	return m.town.mult_pop.text + "\n" + m.town.hourly_pop.text


# ---------------- ① ----------------

func _text() -> void:
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	var town = m.town
	await _drive()
	_check(t.star == 0 and _x(_power()) == "1.00", "새 게임 +0인데 ×%s" % _x(_power()))   # 처음 상태 = 새 게임
	t.star = 3
	await _frames(2)
	await create_timer(Feel.POWER_ROLL_SECONDS + 0.1, true, false, true).timeout   # v11 U83 시간당이 오르면 드르륵 (벽시계)
	await _frames(1)
	var hud := [town._mult_label.text, town._hourly_label.text, town._speed_label.text]
	var fs := func(l: Label) -> int: return l.get_theme_font_size("font_size")
	_check(town._mult_label.is_visible_in_tree() and hud[0] == "×%s배" % _x(_power()) and hud[1] == "시간당 +%s" % Fmt.money(_power()) and hud[2].begins_with("속도 ×")
			and town._mult_label.get_global_rect().position.y >= town._hud.get_global_rect().end.y - 1.0 - roundf(Feel.HUD_LINE_PULL * town.text_scale)   # U53 글꼴 빈 여백만큼 겹침
			and town._hourly_label.get_global_rect().position.y >= town._mult_label.get_global_rect().end.y - 1.0 - roundf(Feel.HUD_LINE_PULL * town.text_scale)
			and fs.call(town._mult_label) > fs.call(town._money_label) and fs.call(town._mult_label) < fs.call(town._star_label)
			and town._mult_label.get_theme_color("font_color") == Feel.COLOR_STAR,
			"운전 화면 왼쪽 위 %s (기대 '×%s배', '시간당 +%s', '속도 ×…'), 글 크기 +N %d ×배 %d 돈 %d" % [
			hud, _x(_power()), Fmt.money(_power()), fs.call(town._star_label), fs.call(town._mult_label), fs.call(town._money_label)])
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	var nxt := roundi(Trip.hourly_net_at(b, s, 0, 4))
	var want := ["시간당 %s → 성공하면 %s" % [Fmt.money(_power()), Fmt.money(nxt)], "처음보다 " + _pair(_power(), nxt)]
	var got := [m.panel.engine._income.text, m.panel.engine.times_label.text]
	_check(got == want, "정비소 %s (기대 %s)" % [got, want])
	t.star = 0   # 초반 한 단계 (×1.00 → ×1.04쯤): 2배 미만은 두 자리라 오른 게 보임
	await _frames(2)
	var first: String = m.panel.engine.times_label.text
	_check(first == "처음보다 " + _pair(_power(), roundi(Trip.hourly_net_at(b, s, 0, 1))) and first.get_slice(" → ", 0).trim_prefix("처음보다 ") != first.get_slice(" → ", 1),
			"+0 정비소 '%s' (오른 게 보여야)" % first)
	t.star = b.max_star
	await _frames(2)
	got = [m.panel.engine._income.text, m.panel.engine.times_label.text]
	want = ["시간당 %s" % Fmt.money(_power()), "처음보다 ×%s배" % _x(_power())]
	_check(got == want, "최고 단계 정비소 %s (기대 %s)" % [got, want])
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
		if town.mult_pop.visible and town.powers_shown.size() > n0:
			seen.append(town._power_value())
		await process_frame
		waited += 1
	await _until_done()
	await _frames(1)
	var new := _power()
	var want := _pop_want(old, new)
	var rolled: bool = seen.size() >= 3 and seen[0] < new and range(1, seen.size()).all(func(k): return seen[k] >= seen[k - 1])
	_check(t.star == 4 and town.powers_shown.size() == n0 + 1 and town.powers_shown.back() == want, "팝업 글 %s (기대 '%s', +%d)" % [town.powers_shown.slice(n0), want, t.star])
	_check(rolled and seen.back() == new and _pop_text() == want, "드르륵: 본 값 %d개 %s…%s, 끝 '%s'" % [seen.size(), seen.slice(0, 3), seen.slice(-2), _pop_text()])
	var least := roundi(20 * town.text_scale)   # U45 팝업 글 20보다 작아지지 않게
	_check(town.mult_pop.get_theme_font_size("font_size") >= least and town.hourly_pop.get_theme_font_size("font_size") >= least,
			"팝업 글 크기 %d / %d (기대 %d 이상)" % [town.mult_pop.get_theme_font_size("font_size"), town.hourly_pop.get_theme_font_size("font_size"), least])
	var pr: Rect2 = town.mult_pop.get_global_rect()
	var left := Rect2(m.canvas_rect.position, Vector2(m.canvas_rect.size.x / 2.0, m.canvas_rect.size.y))
	_check(m.view == m.View.SHOP and town.mult_pop.is_visible_in_tree() and town.mult_pop.get_theme_color("font_color") == Feel.COLOR_STAR
			and left.encloses(pr) and absf(pr.get_center().x - left.get_center().x) <= 2.0 and pr.position.y >= m.back_button.get_global_rect().end.y - 1.0,
			"가게 팝업 자리 %s (왼쪽 절반 %s) 색 %s" % [pr, left, town.mult_pop.get_theme_color("font_color")])
	_check(town.hourly_pop.is_visible_in_tree() and town.hourly_pop.get_global_rect().position.y >= pr.end.y - 1.0, "팝업 아래 시간당 줄 %s" % town.hourly_pop.get_global_rect())
	await create_timer(Feel.POWER_SECONDS - Feel.POWER_ROLL_SECONDS + 0.3, true, false, true).timeout
	await _frames(1)
	_check(not town.mult_pop.is_visible_in_tree() and not town.hourly_pop.is_visible_in_tree(), "%s초 뒤에도 남음" % Feel.POWER_SECONDS)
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
	t.star += 1   # 무엇으로 올랐든 (세팅·능력치·업그레이드도 같은 길: 시간당 값만 봄)
	await _frames(2)
	var want := _pop_want(old, _power())
	var pr: Rect2 = town.mult_pop.get_global_rect().merge(town.hourly_pop.get_global_rect())
	var top: float = m.settings_button.get_global_rect().end.y
	_check(m.view == m.View.DRIVE and town.mult_pop.is_visible_in_tree() and town.powers_shown.back() == want, "운전 화면 팝업 '%s' (기대 '%s')" % [town.powers_shown.back(), want])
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
	var want := _pop_want(old, _power())
	_check(town.mult_pop.is_visible_in_tree() and _pop_text() == want and town.powers_shown.back() == want
			and town.mult_pop.get_theme_color("font_color") == Feel.COLOR_POWER_DOWN and town.hourly_pop.get_theme_color("font_color") == Feel.COLOR_POWER_DOWN,
			"내려감 '%s' (기대 '%s') 색 %s" % [_pop_text(), want, town.mult_pop.get_theme_color("font_color")])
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
	var want := _pop_want(old, _power())
	_check(town.mult_pop.is_visible_in_tree() and _pop_text() == want, "움직임 줄이기 첫 프레임 '%s' (기대 '%s')" % [_pop_text(), want])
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
	await Walk.pick_vehicle(self, m, 1)
	await _frames(3)
	await create_timer(Feel.POWER_ROLL_SECONDS + 0.1, true, false, true).timeout   # v11 U83 시간당이 오르면 드르륵 (벽시계)
	await _frames(1)
	_check(town.view_truck == 1 and town._mult_label.text == "×%s배" % _x(_power(1)) and town._hourly_label.text == "전체 시간당 +%s" % Fmt.money(_power(0) + _power(1))   # v11 U83 회사 전체
			and _power(1) != _power(0) and town.powers_shown.size() == n,
			"2호차 고르기: '%s' '%s' (기대 ×%s배, 내 트럭 ×%s배), 팝업 %s" % [town._mult_label.text, town._hourly_label.text, _x(_power(1)), _x(_power(0)), town.powers_shown.slice(n)])
	await Walk.pick_vehicle(self, m, 0)
	await _frames(3)
	await Walk.to_small(self, m)
	s.truck(0).star += 1
	await _frames(3)
	await _drive()
	await _frames(2)
	_check(town.powers_shown.size() == n and not town.mult_pop.is_visible_in_tree(), "작은 창에서 오른 것이 팝업 %s" % [town.powers_shown.slice(n)])


# ---------------- ⑦ U47 ----------------

func _times() -> void:
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	var town = m.town
	var base := _base()
	_check(Power.base(b) == base and base > 0, "처음 시간당 %d (기대 %d)" % [Power.base(b), base])
	var hundred := -1   # 100배를 넘는 첫 단계 (정수 표기 확인용)
	var two := -1       # 2배를 넘는 첫 단계 (한 자리 표기)
	for k in b.max_star + 1:
		t.star = k
		if two < 0 and float(_power()) / float(base) >= 2.0:
			two = k
		if float(_power()) / float(base) >= 100.0:
			hundred = k
			break
	_check(two >= 0, "최고 단계까지 2배를 안 넘음")   # 이때 저장 (대리점·2호차)은 +0부터 2배 넘을 수 있음. 2배 미만 두 자리는 ① 새 게임에서
	for k: int in ([0, 7, two] + ([hundred] if hundred >= 0 else [])):
		t.star = k
		await _frames(2)
		var digits: int = town._mult_label.text.get_slice(".", 1).length() - 1 if town._mult_label.text.contains(".") else 0   # "×1.04배" → 2
		_check(town._mult_label.text == "×%s배" % _x(_power()) and digits == (2 if k < two else 1), "+%d 왼쪽 위 '%s' (기대 '×%s배')" % [k, town._mult_label.text, _x(_power())])
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(2)
		var want := "처음보다 " + (_pair(_power(), roundi(Trip.hourly_net_at(b, s, 0, k + 1))) if k < b.max_star else "×%s배" % _x(_power()))
		_check(m.panel.engine.detail_lines().has(want) and m.panel.engine.times_label.text == want, "+%d 정비소 '%s' (기대 '%s')" % [k, m.panel.engine.times_label.text, want])
		await _drive()
		_clear()
	if hundred < 0:
		print("    [참고] 최고 단계까지 100배를 안 넘어 정수 표기는 못 봄")
	else:
		_check(not _x(_power()).contains("."), "100배 넘는데 소수 '%s'" % _x(_power()))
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
	var texts: Array = [town._mult_label.text, town._hourly_label.text, town._speed_label.text, town.mult_pop.text, town.hourly_pop.text]
	t.star -= 1
	await _frames(2)
	texts.append_array([town.mult_pop.text, town.hourly_pop.text])
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(2)
	texts.append_array([m.panel.engine._income.text, m.panel.engine.times_label.text])
	print("    en: %s" % [texts])
	var key := RegEx.create_from_string("[A-Z]+_[A-Z_]+")
	_check(texts.all(func(x): return x != "" and not _hangul.search(x) and not key.search(x) and not x.to_lower().contains("power")), "en %s" % [texts])
	var csv := FileAccess.get_file_as_string("res://locale/strings.csv")   # U49 "배송력"은 글 파일 어디에도 없음 (ko·en·키)
	_check(csv.contains("DRIVE_MULT") and not csv.contains("배송력") and not csv.contains("POWER") and not csv.to_lower().contains("delivery power"), "strings.csv에 배송력 글이 남음")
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
	var outlines: Array = []   # 구간마다 윤곽 테두리 빛 두께 (구간이 오를수록 두꺼워짐)
	for star: int in want:
		if star > b.max_star:
			continue
		t.star = star
		await _frames(3)
		var n: int = want[star]
		var fx: Array = town.side.fx_shown.filter(func(f): return f[0] == "aura")
		if n == 0:
			_check(fx.is_empty() and m.picker.visible and not m.picker.button.has_theme_color_override("font_color"), "+%d 겹이 있음 %s (또는 탈것 고르기 글자 색)" % [star, fx])
			continue
		var layers: Array = fx[0][2] if not fx.is_empty() else []
		var ok: bool = not fx.is_empty() and fx[0][1] == n and layers.has("glow") == (n >= 2) and layers.has("afterimage") == (n >= 4) \
				and layers.has("sparks") == (n >= 5) and layers.has("rainbow") == (n >= 6) and (not layers.has("steam") or layers.has("flame") == (n >= 3))
		_check(ok, "+%d 옆모습 구간 %s 겹 %s (기대 구간 %d)" % [star, fx[0][1] if not fx.is_empty() else -1, layers, n])
		# 조율자 rec46 뒤: 한눈에 보이는 크기 (윤곽 빛, 차 밑 빛 = 트럭 길이·알파 0.8+, 불꽃 두께 = 트럭 높이 1/3, 잔상 실루엣 3겹, 불티 8개·4칸)
		var sz: Dictionary = fx[0][4] if not fx.is_empty() else {}
		var tr_size: Vector2 = town.side.truck_rect().size
		var big: bool = sz.get("outline", 0.0) >= 1.0 and (n < 2 or (sz.has("glow") and sz["glow"][0] >= tr_size.x and sz["glow"][1] >= 0.8)) 				and (n < 3 or not sz.has("flame") or sz["flame"].y >= tr_size.y / 3.0 - 0.01) and (n < 4 or sz.get("echo", 0) == 3) 				and (n < 5 or sz.get("sparks", Vector2.ZERO) == Vector2(8, 4))
		_check(big, "+%d 겹 크기 %s (트럭 %s)" % [star, sz, tr_size])
		outlines.append(sz.get("outline", 0.0))
		_check(not ResourceLoader.exists("res://art/style/fx/aura_tier_01.png") or layers.has("aura_art"), "+%d 그림 오라(aura_tier)가 없음 %s" % [star, layers])   # U46 그림 (A1)
		if n < 6:
			_check(not fx.is_empty() and fx[0][3] == Feel.STAR_TIERS[n - 1][1], "+%d 겹 색 %s" % [star, fx[0][3] if not fx.is_empty() else null])
		_check(m.picker.visible and m.picker.button.get_theme_color("font_color") == Power.tier_color(n), "+%d 탈것 고르기 글자 색 %s" % [star, m.picker.button.get_theme_color("font_color")])
	_check(outlines.size() >= 2 and outlines.back() > outlines[0] and range(1, outlines.size()).all(func(k): return outlines[k] >= outlines[k - 1]),
			"윤곽 빛이 구간 따라 안 두꺼워짐 %s" % [outlines])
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


# ---------------- ⑩ U48 ----------------

func _rivals() -> void:
	var s = m.state
	var b = m.balance
	var town = m.town
	await _drive()
	var side = town.side
	# 1장 시골: v11 U61부터 시골도 순위 (C34) → 시골 순위표 바로 위 회사 (1위면 아래), 로고 = 시골 순서표
	s.company_stage = 0   # 개인 기사 (1장)
	await _frames(2)
	var rnames := Company.rival_names(b, s)
	var rrk := Company.rank(b, s)
	var rk_k := rnames.size() - rrk + 1 if rrk >= 2 else rnames.size() - 1
	_check(side.road_rival.get("name", "") == tr(rnames[rk_k]) and side.road_rival.get("logo", -9) == Logos.rival("rural", rk_k, s.logo),
			"시골 %d위 길 라이벌 %s (기대 '%s')" % [rrk, side.road_rival, tr(rnames[rk_k])])
	town._overtake = {}   # 시골에서 순위가 올라 잡힌 추월은 버림 (아래는 대리점)
	side.overtake = {}
	# 대리점: 내 트럭이 꼴찌 → 바로 위 회사 = 가장 낮은 라이벌, 나보다 빠름
	var th := rank_prep(b, s)
	_check(th > 0, "준비: 내 트럭 단계로 라이벌을 넘게 못 맞춤 (트럭 %d대)" % s.trucks.size())
	if th <= 0:
		return
	s.truck(0).star = th - 1
	await _frames(3)
	var names := Company.rival_names(b, s)
	var sales := Company.rival_sales(b, s)
	var n := sales.size()
	var rk0 := Company.rank(b, s)
	var k := n - rk0 + 1
	var mine := Company.hourly_sales(b, s)
	var want_ratio := clampf(sales[k] / mine, Feel.SIDE_RIVAL_RATIO.x, Feel.SIDE_RIVAL_RATIO.y)
	var rr: Dictionary = side.road_rival
	_check(rk0 == n + 1 and rr.get("name", "") == tr(names[k]) and rr.get("logo", -9) == Logos.rival("suburb", k, s.logo) and is_equal_approx(float(rr.get("ratio", 0.0)), want_ratio)
			and sales[k] > mine, "꼴찌 %d위: 길 라이벌 %s (기대 '%s' 비율 %.3f)" % [rk0, rr, tr(names[k]), want_ratio])
	side._ours = side.mult   # 준비: 우리 트럭이 달리는 중
	side.look = "drive"      # v11 U81 땅이 흐름 (지나가는 차 화면 빠르기 = 자기 빠르기 − 땅)
	side.surge_until = 0     # 앞 기준의 강화 성공 글 뒤 좁혀짐은 끝난 것으로
	side.passer = {}
	side.spawn_passer("rival_truck")
	var drive_px: float = minf(side.mult, Feel.ROAD_FLOW_CAP) * Feel.SIDE_PASS_PX   # v11 U84 화면 빠르기 = 달리는 땅 × (비율 − 1), 머무는 시간 상한만큼은 차이 남
	_check(side.passer["v"] > 0.0 and side.passer["x"] < 0.0 and is_equal_approx(side.passer["v"], maxf(drive_px * want_ratio - drive_px, Feel.BIG_CANVAS.x / Feel.SIDE_PASS_STAY)),
			"위 회사 트럭이 뒤에서 와서 지나쳐야 함: %s (우리 배수 %.2f)" % [side.passer, side.mult])
	side.passer["x"] = 200.0
	await _frames(2)
	var logo_path: String = Logos.path(Logos.rival("suburb", k, s.logo))   # v11 U55 그 장 순서표 (내 로고 뺌)
	_check(side.logos_shown.any(func(l): return l[2] == logo_path), "그 회사 로고 %s가 안 그려짐 %s" % [logo_path, side.logos_shown])
	# 강화 성공 글 → 길 라이벌과 거리가 더 좁혀짐
	side._ours = side.mult   # v11 U84 라이벌은 우리가 서면 같이 섬 → 달리는 중에 잼
	side.look = "drive"
	var v0: float = side.passer_speed("rival_truck")
	town.pend_hook(0, th - 2, th - 1)
	town._show_hook()
	var g0: float = side.ground_px()   # v11 U81 자기 빠르기에서 SIDE_SURGE_PX를 뺌 (0 아래 = 뒤로는 안 감)
	_check(side.surging() and is_equal_approx(side.passer_speed("rival_truck"), maxf(v0 + g0 - Feel.SIDE_SURGE_PX, 0.0) - g0) and side.passer_speed("rival_truck") < v0,
			"강화 성공 뒤 빠르기 %.1f → %.1f (surge %s)" % [v0, side.passer_speed("rival_truck"), side.surging()])
	side.surge_until = 0
	town._hook_left = 0.0
	# 순위 오름 → 넘은 회사 트럭이 나오고 내가 휙 지나감 → "○○ 추월! N위"
	side.passer = {}
	s.truck(0).star = th
	await _frames(2)
	var rk1 := Company.rank(b, s)
	var passed: String = tr(names[n - rk1])
	_check(rk1 == rk0 - 1 and side.overtake.get("name", "") == passed and side.overtake.get("rank", 0) == rk1
			and is_equal_approx(float(side.overtake.get("ratio", -1.0)), clampf(sales[n - rk1] / Company.hourly_sales(b, s), Feel.SIDE_RIVAL_RATIO.x, Feel.SIDE_RIVAL_RATIO.y)),
			"순위 %d → %d, 넘은 회사 %s (기대 '%s', 비율 = 그 회사 매출 ÷ 내 매출)" % [rk0, rk1, side.overtake, passed])
	var p0: int = town.passes_shown.size()
	var tk0 = s.truck(0)   # v11 U81 준비: 짐 싣기가 끝나 달리는 중 (서 있으면 넘은 회사 트럭도 섬)
	while Trip.phase(b, s, 0) == "load" and tk0.lap_clock < Trip.lap_seconds(b, s, 0):
		tk0.lap_clock += 0.25
	Engine.time_scale = 1.0   # 옆 화면 차는 진짜 초로 움직임
	var t0 := Time.get_ticks_msec()
	while town.passes_shown.size() == p0 and Time.get_ticks_msec() - t0 < 30000:   # v11 U81 넘은 회사도 땅보다 빨리 뒤로 안 감 (U84 차이 ≥ 화면 너비 ÷ SIDE_PASS_STAY)
		await process_frame
	var kicked: bool = side.kick_left > 0.0
	var want := "%s 추월! %d위" % [passed, rk1]
	_check(town.passes_shown.slice(p0) == [want] and town.tier_label.is_visible_in_tree() and town.tier_label.text == want and kicked,
			"추월 글 %s (기대 '%s') 보임 %s 치고 나감 %s" % [town.passes_shown.slice(p0), want, town.tier_label.is_visible_in_tree(), kicked])
	Engine.time_scale = 0.0
	# 1위 → 길 라이벌 = 바로 아래 회사, 내가 따라잡음
	for extra in 40:
		if Company.rank(b, s) == 1:
			break
		var tk = s.truck(0).get_script().new()
		tk.star = b.max_star
		s.trucks.append(tk)
	await _frames(3)
	rr = side.road_rival
	var below := n - 1
	_check(Company.rank(b, s) == 1 and rr.get("name", "") == tr(names[below]) and float(rr.get("ratio", 9.0)) <= 1.0, "1위: 길 라이벌 %s (기대 '%s')" % [rr, tr(names[below])])
	side._ours = side.mult
	side.look = "drive"
	side.passer = {}
	side.spawn_passer("rival_truck")
	_check(side.passer["v"] < 0.0, "1위인데 아래 회사 트럭이 더 빠름 %s" % [side.passer])
	side.passer = {}
	TranslationServer.set_locale("en")
	var en := tr("DRIVE_OVERTAKE") % ["Alley Parcel", 4]
	TranslationServer.set_locale("ko")
	_check(not _hangul.search(en) and not en.begins_with("DRIVE_"), "en '%s'" % en)

## v11 U48 준비 (확인·녹화만): 대리점 + 보조 트럭을 +최고로 늘려, 내 트럭 단계만 올리면 가장 낮은 라이벌을 넘게 함.
## 넘는 내 트럭 단계를 돌려줌 (그 아래 단계면 꼴찌). 못 맞추면 −1
static func rank_prep(b, s) -> int:
	s.company_stage = 1   # GameState.AGENCY
	if s.chapter_week < 0 and s.weekly_week >= 0:
		s.chapter_week = s.weekly_week   # 창업한 주 (Company.found와 같게. 모르면 Master.tick이 채워 라이벌 값이 바뀜)
	while s.trucks.size() > 1:
		s.trucks.pop_back()
	var low: float = Company.rival_sales(b, s)[0]
	for extra in 40:
		s.truck(0).star = b.max_star
		if Company.hourly_sales(b, s) > low:
			break
		var tk = s.truck(0).get_script().new()
		tk.star = b.max_star
		s.trucks.append(tk)
	s.truck(0).star = 0   # 내 트럭 +0이면 low 아래가 되게 마지막 보조 트럭 단계를 내림
	var last = s.truck(s.trucks.size() - 1)
	while s.trucks.size() > 1 and last.star > 0 and Company.hourly_sales(b, s) > low:
		last.star -= 1
	for st in b.max_star + 1:
		s.truck(0).star = st
		if Company.hourly_sales(b, s) > low:
			return st if st > 0 else -1
	return -1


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
