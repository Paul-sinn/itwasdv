## v11 다듬기 5 U53 왼쪽 위 판 줄이기 + 접기·펼치기 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 5"). 진짜 게임 화면(main.tscn)에 진짜 클릭·키.
## ① 펼친 판이 예전(37339de, 같은 상태 960×540에서 277×154)보다 넓이·높이 둘 다 작음 (약 2/3), "+N" > "×N배" > 시간당 글 크기, 시간당은 예전 크기 그대로,
##    "속도 ×N"·"다음 강화" 줄은 한 단계 작게, 판이 글을 다 감쌈
## ① v11 U60 돈 글씨 = HUD_MONEY_FONT_SIZE (15: 달러 글이 짧아 레벨·순위와 같아 보여서), 레벨·순위 글보다 큼, "+N"보다 작음
## ② 판 [▲] 진짜 클릭 → 0.15초 동안 접힘 (중간 값이 보임) → 한 줄 알약 "+N 돈 ×N배" (U60 시간당·"· " 뺌, 펼친 판 너비 이하. 판 높이 = 첫 줄, 둘째 줄부터 숨김, 레벨 숨김),
##    [▼] 클릭 → 펼침. H 키도 같음. 움직임 줄이기면 바로. 작은 창·마을은 그대로 (버튼·알약 없음)
## ③ 접힘은 설정 파일 [ui] hud_folded에 저장 → 게임을 다시 켜면 처음부터 접힌 채 (움직임 없이). 기본은 펼침, [설정] [기본값으로](Prefs.reset)면 바로 펼침
## ④ 접힌 채 강화 성공: ×배 팝업(U49)이 뜨고 알약 글이 새 배수·시간당으로, 구간 색(U46 트럭 오라·"+N 달성")도 그대로
## ⑤ 처음 안내가 "다음 강화" 줄을 가리킬 때는 접혀 있어도 펼침 (저장값은 접힘 그대로) → 안내가 끝나면 다시 접힘
## ⑥ 펼침·접힘, ko·en, 두 트럭(위 가운데 탭)·알림이 떠 있을 때 판이 다른 글·아이콘·탭과 안 겹치고 캔버스 안.
##    v11 U60 접힌 알약 너비 ≤ 펼친 판 너비 (②의 +0 새 게임, ⑥ ko·en 큰 돈·2호차·대리점 순위·점, +25 "$987M". 단계를 바꾼 뒤 U83 시간당 드르륵이 끝나고 잼)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_hud_fold.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_hud_fold.json"
const TEST_SETTINGS := "user://test_hud_fold_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const OLD_PLATE := Vector2(277, 154)   ## 37339de (U53 전) 같은 상태(새 게임, 돈 7.6만, +0, 960×540 글자 배수 1.1)에서 잰 펼친 판
const MAX_RATIO := 0.75                ## 펼친 판 넓이·높이가 예전의 이 배 이하 (지시서 "약 2/3")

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
	await _start()

	await _size()
	_report("① 펼친 판이 예전보다 넓이·높이 다 작음 (약 2/3), '+N' > '×N배' > 시간당 (시간당 크기 그대로), 속도·다음 강화 줄 한 단계 작게, 판이 글을 감쌈, U60 돈 글씨 15 (레벨보다 큼)")
	await _fold()
	_report("② [▲] 클릭 → 0.15초 접힘 → 한 줄 알약 '+N 돈 ×N배' (U60 시간당·'· ' 뺌, 펼친 판 너비 이하), [▼] → 펼침, H 키도, 움직임 줄이기면 바로, 작은 창·마을 그대로")
	await _saved()
	_report("③ 접힘은 설정 파일에 저장 → 다시 켜도 접힌 채 (움직임 없이), 기본 펼침, [기본값으로]면 바로 펼침")
	await _popup()
	_report("④ 접힌 채 강화 성공: ×배 팝업·알약 새 글·구간 색 (트럭 오라·'+N 달성')")
	await _guide()
	_report("⑤ 처음 안내가 '다음 강화' 줄을 가리키면 접혀 있어도 펼침 (저장값 그대로) → 안내가 끝나면 다시 접힘")
	await _overlap()
	_report("⑥ 펼침·접힘 × ko·en, 두 트럭 (위쪽 탈것 고르기)·알림이 있을 때 판이 다른 글·아이콘·탈것 고르기와 안 겹치고 캔버스 안, U60 접힌 알약 너비 ≤ 펼친 판 너비")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 게임을 켜고 큰 운전 화면 (진행은 멈춤: 돈이 배송으로 안 바뀌게. 접기는 벽시계라 그대로 움직임)
func _start() -> void:
	Engine.time_scale = 1.0
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	await _drive()


func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)
	await _frames(2)


func _plate() -> Rect2:
	return m.town.hud_plate.get_global_rect()


func _fs(l: Control) -> int:
	return l.get_theme_font_size("font_size")


# ---------------- ① ----------------

func _size() -> void:
	var t = m.town
	m.state.money = 76000   # 예전 판을 잰 상태
	await _frames(3)
	var p := _plate()
	print("    펼친 판 %s (예전 %s) → 넓이 %.0f%% 높이 %.0f%%, 글자 배수 %.2f" % [p.size, OLD_PLATE, p.size.x / OLD_PLATE.x * 100.0, p.size.y / OLD_PLATE.y * 100.0, t.text_scale])
	_check(is_equal_approx(t.text_scale, 1.1), "글자 배수 %.2f (예전 판을 잰 배수 1.1이 아님)" % t.text_scale)
	_check(p.size.x <= OLD_PLATE.x * MAX_RATIO and p.size.y <= OLD_PLATE.y * MAX_RATIO, "펼친 판 %s 가 예전 %s의 %.2f배를 넘음" % [p.size, OLD_PLATE, MAX_RATIO])
	var star := _fs(t._star_label)
	var mult := _fs(t._mult_label)
	var hourly := _fs(t._hourly_label)
	var k: float = t.text_scale
	_check(star > mult and mult >= hourly and hourly == roundi(Feel.HUD_HOURLY_FONT_SIZE * k) and _fs(t._speed_label) <= hourly   # v11 U83 회사 시간당 크게
			and t.next_line.label.get_theme_font_size("font_size") < roundi(14 * k),
			"글 크기 +N %d ×배 %d 시간당 %d 속도 %d 다음 강화 %d" % [star, mult, hourly, _fs(t._speed_label), t.next_line.label.get_theme_font_size("font_size")])
	var inside: bool = [t._hud, t._mult_label, t._hourly_label, t._speed_label, t.fold_button].all(func(c): return c.visible and p.encloses(c.get_global_rect()))
	_check(inside and m.canvas_rect.encloses(p), "판 %s 이 글·버튼을 다 감싸지 않음 또는 캔버스 밖" % p)
	var cost: int = Economy.enhance_cost(m.balance, 0, m.state) + Enhance.insure_fee(m.state, m.balance, 0)
	_check(not t.next_line.visible and t.next_line.label.text == "다음 강화 +0 → +1 · %s" % Fmt.money(cost), "다음 강화 줄은 판에서 빠짐 (v11 U83, 값만 안내용) '%s' 보임 %s" % [t.next_line.label.text, t.next_line.visible])
	_check(t.fold_button.text == "▲" and not t._fold_mult.visible and t._level_label.visible, "펼친 판: 버튼 '%s' 알약 %s 레벨 %s" % [t.fold_button.text, t._fold_mult.visible, t._level_label.visible])
	var money := _fs(t._money_label)
	_check(money == roundi(Feel.HUD_MONEY_FONT_SIZE * k) and Feel.HUD_MONEY_FONT_SIZE == 15 and money > _fs(t._level_label) and money > _fs(t._rank_label) and money < star,
			"U60 돈 글씨 %d (기대 15 × %.2f), 레벨 %d, 순위 %d, +N %d" % [money, k, _fs(t._level_label), _fs(t._rank_label), star])


# ---------------- ② ----------------

func _fold() -> void:
	var t = m.town
	var open := _plate()
	await _click_held(t.fold_button.get_global_rect().get_center())
	await _real(Feel.HUD_FOLD_SECONDS * 0.4)
	var mid: float = t._fold_k
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(2)
	var p := _plate()
	var row: Rect2 = Rect2(t._hud.global_position, t._hud.get_combined_minimum_size())
	var pad := roundf(Feel.HUD_PLATE_PAD * t.text_scale)
	_check(t.folded and t._fold_k == 1.0 and mid > 0.0 and mid < 1.0, "클릭 뒤 접힘 %s, 끝 값 %.2f, 움직이는 중간 값 %.2f" % [t.folded, t._fold_k, mid])
	_check(absf(p.size.y - (row.size.y + pad * 2.0)) <= 1.0 and p.size.y < open.size.y * 0.5, "접힌 판 높이 %.0f (첫 줄 %.0f + 여백, 펼침 %.0f)" % [p.size.y, row.size.y, open.size.y])
	var hidden: bool = [t._mult_label, t._hourly_label, t._speed_label, t.next_line, t._level_label].all(func(c): return not c.is_visible_in_tree())
	var want := ["+%d" % m.state.truck(0).star, tr("DRIVE_HOURLY_PILL") % Fmt.money(m.company_hourly())]   # v11 U83 알약 = 회사 전체 시간당
	var got := [t._star_label.text, t._fold_mult.text]
	var pill_texts: Array = t._hud.get_children().filter(func(c): return c is Label and c.is_visible_in_tree()).map(func(c): return c.text)
	_check(hidden and t._money_label.is_visible_in_tree() and t._fold_mult.is_visible_in_tree() and got == want and t.fold_button.text == "▼",
			"알약: 둘째 줄부터 숨김 %s, 돈 %s, 글 %s (기대 %s, 알약 글 %s), 버튼 '%s'" % [hidden, t._money_label.is_visible_in_tree(), got, want, pill_texts, t.fold_button.text])
	_check(p.size.x <= open.size.x + 0.5, "U60 접힌 알약 너비 %.0f > 펼친 판 %.0f (%s)" % [p.size.x, open.size.x, pill_texts])
	_check(p.encloses(t.fold_button.get_global_rect()) and p.encloses(Rect2(row.position, row.size)), "접힌 판 %s 이 첫 줄 %s·버튼 %s 을 안 감쌈" % [p, row, t.fold_button.get_global_rect()])
	print("    접힌 판 %s (펼친 판 %s): '%s %s %s'" % [p.size, open.size, t._star_label.text, t._money_label.text, t._fold_mult.text])
	# [▼] → 펼침
	await _click_held(t.fold_button.get_global_rect().get_center())
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(2)
	_check(not t.folded and t._fold_k == 0.0 and not t.next_line.is_visible_in_tree() and _plate().is_equal_approx(open),
			"다시 펼침: 접힘 %s 값 %.2f 판 %s (처음 %s)" % [t.folded, t._fold_k, _plate(), open])
	# H 키
	Walk.key(self, KEY_H)
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(2)
	_check(t.folded and t._fold_k == 1.0, "H 키로 안 접힘 (%s %.2f)" % [t.folded, t._fold_k])
	Walk.key(self, KEY_H)
	await _frames(2)
	_check(not t.folded, "H 키로 안 펼침")
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	# 움직임 줄이기면 바로
	Prefs.set_value("ui/reduce_motion", true)
	t.toggle_fold()
	await _frames(2)
	_check(t._fold_k == 1.0 and not t.next_line.is_visible_in_tree(), "움직임 줄이기인데 바로 안 접힘 (%.2f)" % t._fold_k)
	Prefs.set_value("ui/reduce_motion", false)
	# 접힌 채 작은 창·마을: 그대로 (작은 창 "속도 ×N"은 보이고 진하게, 버튼·알약 없음)
	await Walk.to_small(self, m)
	await _frames(3)
	_check(t._speed_label.is_visible_in_tree() and t._speed_label.modulate.a == 1.0 and not t.fold_button.is_visible_in_tree() and not t._fold_mult.is_visible_in_tree(),
			"작은 창: 속도 %s (투명도 %.2f), 버튼 %s, 알약 %s" % [t._speed_label.is_visible_in_tree(), t._speed_label.modulate.a, t.fold_button.is_visible_in_tree(), t._fold_mult.is_visible_in_tree()])
	await _drive()
	await Walk.to_village(self, m)
	await _frames(2)
	_check(not t.fold_button.is_visible_in_tree() and not t._fold_mult.is_visible_in_tree() and t._level_label.is_visible_in_tree(), "마을: 버튼 %s 알약 %s 레벨 %s" % [
			t.fold_button.is_visible_in_tree(), t._fold_mult.is_visible_in_tree(), t._level_label.is_visible_in_tree()])
	await _drive()
	_check(t.folded and t._fold_k == 1.0 and t._fold_mult.is_visible_in_tree(), "운전 화면으로 돌아오니 접힘이 풀림 (%s %.2f)" % [t.folded, t._fold_k])


# ---------------- ③ ----------------

func _saved() -> void:
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	_check(cfg.get_value("ui", "hud_folded", null) == true, "설정 파일 [ui] hud_folded = %s" % cfg.get_value("ui", "hud_folded", null))
	_check(Prefs.DEFAULTS["ui/hud_folded"] == false, "기본값이 펼침이 아님")
	# 다시 켬
	m.queue_free()
	await _frames(2)
	Prefs.read_file()
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	_check(m.town.folded and m.town._fold_k == 1.0, "다시 켠 뒤 처음부터 접힘이 아님 (%s %.2f)" % [m.town.folded, m.town._fold_k])
	await _frames(2)
	Engine.time_scale = 0.0
	await _drive()
	_check(m.town._fold_k == 1.0 and m.town._fold_mult.is_visible_in_tree() and not m.town.next_line.is_visible_in_tree(), "다시 켠 큰 운전 화면이 접힌 알약이 아님")
	# 펼치면 파일도 false
	m.town.toggle_fold()
	cfg.load(TEST_SETTINGS)
	_check(cfg.get_value("ui", "hud_folded", null) == false, "펼친 뒤 파일 %s" % cfg.get_value("ui", "hud_folded", null))
	m.town.toggle_fold()
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	# [기본값으로] = Prefs.reset → 화면도 바로 펼침
	Prefs.reset()
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(2)
	_check(not m.town.folded and m.town._fold_k == 0.0 and m.town._hourly_label.is_visible_in_tree(), "기본값으로 뒤 안 펼침 (%s %.2f)" % [m.town.folded, m.town._fold_k])
	m.town.set_folded(true)
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)


# ---------------- ④ ----------------

func _popup() -> void:
	var t = m.town
	var s = m.state
	s.truck(0).star = 4
	await _frames(3)
	t.powers_shown.clear()
	var before: String = t._fold_mult.text
	s.truck(0).star = 5   # 강화 성공과 같은 값 바뀜 (main._watch_power가 시간당이 바뀐 것을 봄)
	t.pend_tier(0, 5)
	t._show_tier()
	await _frames(3)
	var want_mult := "×%s배" % Power.times_num(m.balance, s, 0)
	_check(t.folded and t.mult_pop.is_visible_in_tree() and not t.powers_shown.is_empty() and t._fold_mult.text.begins_with("+") and t._fold_mult.text != before,   # v11 U83 알약 = 회사 시간당 (드르륵 중)
			"접힌 채 팝업 %s (%s), 알약 '%s' (기대 '%s', 전 '%s')" % [t.mult_pop.is_visible_in_tree(), t.powers_shown, t._fold_mult.text, want_mult, before])
	_check(t.side == null or t.side.aura_tier == Power.tier(5), "구간 색 (트럭 오라) %s" % (t.side.aura_tier if t.side else -1))
	_check(t.tier_label.is_visible_in_tree() and t.tier_label.text.contains("+5"), "'+5 달성' 글 %s '%s'" % [t.tier_label.is_visible_in_tree(), t.tier_label.text])
	var p := _plate()
	_check(not p.intersects(t.mult_pop.get_global_rect()) and not p.intersects(t.tier_label.get_global_rect()), "판 %s ↔ 팝업 %s / 달성 글 %s" % [p, t.mult_pop.get_global_rect(), t.tier_label.get_global_rect()])
	s.truck(0).star = 0
	await _real(Feel.POWER_SECONDS + 0.2)


# ---------------- ⑤ ----------------

func _guide() -> void:
	var t = m.town
	var s = m.state
	Prefs.set_value("ui/guide", true)
	s.truck(0).star = 0
	m.guide_village = false
	s.parcels_total = 1
	s.money = 0
	await _frames(3)
	_check(t.folded and t.is_folded() and m.guide_step() == "village" and not m.guide.visible, "돈 모자람: 접힘 %s 단계 '%s' 말풍선 %s" % [t.is_folded(), m.guide_step(), m.guide.visible])
	s.money = Economy.enhance_cost(m.balance, 0, s) + Enhance.insure_fee(s, m.balance, 0)
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(3)
	var nl: Rect2 = m.to_village_button.get_global_rect()   # v11 U83 "다음 강화" 줄이 없어 [마을로 가기]를 가리킴, 판은 접힌 채
	_check(not t.force_open and t.is_folded() and not t.next_line.is_visible_in_tree() and m.guide.visible and m.guide.target == nl,
			"안내가 [마을로 가기]를 가리킴: 접힘 %s 줄 %s 말풍선 %s 자리 %s ([마을로 가기] %s)" % [t.is_folded(), t.next_line.is_visible_in_tree(), m.guide.visible, m.guide.target, nl])
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	_check(t.folded and cfg.get_value("ui", "hud_folded", null) == true, "안내 때 저장값이 바뀜 (%s %s)" % [t.folded, cfg.get_value("ui", "hud_folded", null)])
	s.truck(0).star = 1   # 강화함 → 안내가 다음 단계로 (돈이 없어 "다음 강화" 줄을 안 가리킴)
	s.money = 0
	await _real(Feel.HUD_FOLD_SECONDS + 0.1)
	await _frames(3)
	_check(not t.force_open and t._fold_k == 1.0, "안내가 끝났는데 안 접힘 (단계 '%s' 펼침 %s 값 %.2f)" % [m.guide_step(), t.force_open, t._fold_k])
	Prefs.set_value("ui/guide", false)
	s.truck(0).star = 0


# ---------------- ⑥ ----------------

func _overlap() -> void:
	var t = m.town
	var s = m.state
	s.money = 1000000000000
	s.company_stage = GameState.AGENCY   # 위 가운데 탈것 고르기 (v11 U63)가 보이게 2호차 (준비로만)
	_check(Company.buy_helper(m.balance, s), "2호차를 못 들임")
	s.money = 123456789
	await _frames(3)
	var widths := {}   # U60 [언어, 단계, 접힘] → 판 너비
	for star: int in [3, 25]:   # +25 = 대리점 1위 근처 큰 돈·긴 배수 (아래 돈 "$987M")
		s.truck(0).star = star
		s.money = 123456789 if star == 3 else 987654321000
		await _real(maxf(Feel.POWER_ROLL_SECONDS, Feel.STAR_POP_DURATION) + 0.2)   # U83 시간당 드르륵·톡이 끝난 뒤 잼 (도는 중이면 펼침·접힘이 서로 다른 숫자)
		await _pill_widths(widths, star)
	s.truck(0).star = 0
	s.money = 123456789
	_check(widths.keys().all(func(k): return k[2] == false or widths[k] <= widths[[k[0], k[1], false]] + 0.5), "U60 접힌 알약 너비 ≤ 펼친 판 %s" % [widths])
	print("    U60 판 너비 [언어, 단계, 접힘]: %s" % [widths])
	TranslationServer.set_locale("ko")
	t.set_folded(false)


## ⑥ 펼침·접힘 × ko·en: 겹침·캔버스 + 판 너비 기록
func _pill_widths(widths: Dictionary, star: int) -> void:
	var t = m.town
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		for fold in [false, true]:
			t.set_folded(fold)
			await _real(Feel.HUD_FOLD_SECONDS + 0.1)
			t.notify(tr("DRIVE_MULT") % "1.0", true)   # 오른쪽 위 알림 한 줄
			await _frames(3)
			var p := _plate()
			var bad := []
			for x in [["탈것 고르기", m.picker.button], ["알림", t._notice], ["편지", t.letter_button], ["전화", t.rush_button], ["보관함", t.box_button], ["다음 할 일", t._quest_label],
					["[마을로 가기]", m.to_village_button], ["[지도]", m.map_button], ["[설정]", m.settings_button], ["[작게]", m.small_button]]:
				if x[1].is_visible_in_tree() and p.intersects(x[1].get_global_rect()):
					bad.append("%s %s" % [x[0], x[1].get_global_rect()])
			for c: Control in [t._fold_mult, t.fold_button, t._hud]:
				if c.is_visible_in_tree() and not p.encloses(c.get_global_rect()):
					bad.append("판 밖 %s" % c.get_global_rect())
			_check(bad.is_empty() and m.canvas_rect.encloses(p) and m.picker.button.is_visible_in_tree(), "%s %s 판 %s: %s (탈것 고르기 %s)" % [loc, "접힘" if fold else "펼침", p, bad, m.picker.button.is_visible_in_tree()])
			widths[[loc, star, fold]] = p.size.x
			var texts := []   # 판 너비를 정한 글 (보이는 줄마다 글·너비)
			for c: Control in [t._hud, t._mult_label, t._hourly_label, t._speed_label]:
				if c.is_visible_in_tree():
					texts.append("%s %d" % [c.text if c is Label else " ".join(c.get_children().filter(func(x): return x is Label and x.is_visible_in_tree()).map(func(x): return x.text)), c.get_global_rect().end.x - p.position.x])
			print("    %s +%d %s 판 %s %s" % [loc, star, "접힘" if fold else "펼침", p.size, texts])


# ---------------- 도구 ----------------

## 진짜 초 기다리기 (진행이 멈춰 있어도)
func _real(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout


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
			await _frames(2)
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
	_now = []
