## v11 다듬기 9 U58 돈을 달러로 완료 기준 (docs/PROTOTYPE_V11.md "U58"). 계산·저장·json은 원 그대로, 화면 글자만 ÷1000 해서 $ (1,000원 = $1).
## ① Fmt.money 모양 (지시서 예시 + 경계): $0.50 · $10 · $350 · $3.2K · $13.5K · $210K · $1.34M · $2.1B …, 늘 버림, 음수 "−$10", ko·en 같음
## ② 번역 파일: ko·en 글에 원·₩·억·만원이 없음 (돈 칸은 %s만), 옛 단위 키(FMT_MONEY_*)·숫자 표기 키(SETTINGS_NUMBERS*) 없음
## ③ 진짜 화면 960×540, ko·en: 운전 화면 왼쪽 위 판(펼침·접힌 알약)·정비소 [강화]·물류센터 [업그레이드]·사무실 [순위]·[장부]에서
##    보이는 글자 전부에 옛 돈 글자(숫자+원·만·억·조, ₩) 없음, 돈 줄엔 $ 있음, 좁은 자리 안 넘침 (판·알약·순위 줄·비용 줄이 판 안)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_dollar.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_dollar.json"
const TEST_SETTINGS := "user://test_dollar_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
## [원, 기대 글자] (지시서 모양 + 경계: $10 미만 센트, $1000 미만 정수, K·M·B·T 유효 숫자 3자리 버림, 음수)
const CASES := [
	[0, "$0"], [500, "$0.50"], [1000, "$1"], [1990, "$1.99"], [9999, "$9.99"], [10000, "$10"], [10999, "$10"], [350000, "$350"],
	[999999, "$999"], [1000000, "$1K"], [1234567, "$1.23K"], [3200000, "$3.2K"], [13500000, "$13.5K"], [210000000, "$210K"],
	[999999999, "$999K"], [1340000000, "$1.34M"], [2100000000000, "$2.1B"], [1000000000000000, "$1T"], [1234000000000000, "$1.23T"],
	[-10000, "−$10"], [-1500, "−$1.50"],
]

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _old := RegEx.create_from_string("\\d[\\d.,]*(원|만|억|조)|₩")   ## 옛 돈 글자 ("Lv.50 만렙"처럼 띄어 쓴 건 아님)


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)

	_shapes()
	_report("① Fmt.money 달러 모양 %d가지 (지시서 예시·경계·음수), ko·en 같음" % CASES.size())
	_csv()
	_report("② 번역 파일 ko·en 글에 원·₩·억·만원 없음, 옛 돈 단위·숫자 표기 키 없음")
	for loc: String in ["ko", "en"]:
		await _screens(loc)
		_report("③ %s 960×540 운전 화면 판·접힌 알약·정비소·물류센터·사무실 [순위]·[장부]: 옛 돈 글자 없음, 돈 줄에 $, 좁은 자리 안 넘침" % loc)

	Engine.time_scale = 1.0
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


# ---------------- ① ----------------

func _shapes() -> void:
	for loc: String in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		var bad := []
		for c: Array in CASES:
			if Fmt.money(c[0]) != c[1]:
				bad.append("%d → '%s' (기대 '%s')" % [c[0], Fmt.money(c[0]), c[1]])
		_check(bad.is_empty(), "%s %s" % [loc, bad])
	TranslationServer.set_locale("ko")
	print("    %s" % [CASES.map(func(c): return Fmt.money(c[0]))])


# ---------------- ② ----------------

func _csv() -> void:
	var f := FileAccess.open("res://locale/strings.csv", FileAccess.READ)
	var bad := []
	var keys := {}
	var money_re := RegEx.create_from_string("(%s|%d|\\d)\\s*원|₩|억|만원|\\bwon\\b")
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 3:
			continue
		keys[row[0]] = true
		for i in [1, 2]:
			if money_re.search(row[i]) != null:
				bad.append("%s: '%s'" % [row[0], row[i]])
	var gone := ["FMT_MONEY_GROUP", "FMT_MONEY_UNITS", "SETTINGS_NUMBERS", "SETTINGS_NUMBERS_AUTO", "SETTINGS_NUMBERS_KO", "SETTINGS_NUMBERS_EN"].filter(func(k): return keys.has(k))
	_check(bad.is_empty() and gone.is_empty() and keys.size() > 500, "원·₩ 글 %s, 남은 옛 키 %s (키 %d개)" % [bad.slice(0, 8), gone, keys.size()])


# ---------------- ③ ----------------

func _screens(loc: String) -> void:
	TranslationServer.set_locale(loc)
	Save.delete_file(TEST_SAVE)
	Engine.time_scale = 1.0
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	var s = m.state
	var b = m.balance
	s.money += Company.agency_price(b)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, s)   # 준비: 대리점 (사무실 [순위]·[장부])
	s.company_stage = GameState.AGENCY + 1   # 도시 (라이벌 8: 순위 줄이 가장 많고 이름이 긺)
	s.truck(0).star = 25
	s.money = 987654321000   # 큰 돈 "$987M"
	s.spares = 3   # 다음 강화 줄이 "스페어 필요" 대신 비용
	TranslationServer.set_locale(loc)
	await Walk.to_drive(self, m)
	await _frames(3)
	var t = m.town
	# 운전 화면 왼쪽 위 판 (펼침): 돈·시간당·다음 강화 줄에 $, 판 안
	var plate: Rect2 = t.hud_plate.get_global_rect()
	for l: Control in [t._money_label, t._hourly_label]:
		_check(l.is_visible_in_tree() and l.text.contains("$") and plate.grow(0.5).encloses(l.get_global_rect()),
				"%s 판: '%s' %s (판 %s)" % [loc, l.text, l.get_global_rect(), plate])
	_scan(loc + " 운전 화면")
	var big_money: int = s.money
	s.money = 0   # 다음 강화 줄: 돈이 모자랄 때만 비용 (다 차면 "강화 가능!", U40)
	await _frames(3)
	plate = t.hud_plate.get_global_rect()
	var nl: Label = t.next_line.label
	var hl: Label = t._hourly_label   # v11 U83 "다음 강화" 줄 대신 회사 시간당 (판 안)
	_check(not nl.is_visible_in_tree() and hl.is_visible_in_tree() and hl.text.contains("$") and plate.grow(0.5).encloses(hl.get_global_rect()),
			"%s 회사 시간당 줄: '%s' %s (판 %s), 다음 강화 줄 보임 %s" % [loc, hl.text, hl.get_global_rect(), plate, nl.is_visible_in_tree()])
	_scan(loc + " 운전 화면 (돈 0)")
	s.money = big_money
	await _frames(2)
	# 접힌 알약: "+N $… ×N배" 한 줄이 판 안 (U60 시간당은 뺌)
	t.set_folded(true)
	await _until(func(): return t._fold_k >= 1.0, 2.0)
	await _frames(2)
	plate = t.hud_plate.get_global_rect()
	for l: Control in [t._money_label, t._fold_mult]:
		_check(l.is_visible_in_tree() and plate.grow(0.5).encloses(l.get_global_rect()), "%s 알약: '%s' %s (판 %s)" % [loc, l.text, l.get_global_rect(), plate])
	_check(t._money_label.text.contains("$"), "%s 알약 돈 '%s'" % [loc, t._money_label.text])
	print("    %s 알약: %s %s (판 %s)" % [loc, t._money_label.text, t._fold_mult.text, plate.size])
	t.set_folded(false)
	await _until(func(): return t._fold_k <= 0.0, 2.0)
	# 정비소 [강화]: 비용 줄·시간당 줄에 $, 비용 줄이 판 안
	s.truck(0).star = 18
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var e = m.panel.engine
	var pr: Rect2 = m.panel.get_global_rect()
	_check(e._cost.text.contains("$") and e._income.text.contains("$") and pr.encloses(e._cost_row.get_global_rect()),
			"%s 정비소: '%s' '%s' 비용 줄 %s (판 %s)" % [loc, e._cost.text, e._income.text, e._cost_row.get_global_rect(), pr])
	_scan(loc + " 정비소")
	# 물류센터 [업그레이드]
	await Walk.open_tab(self, m, "depot", "upgrade")
	await _frames(3)
	_scan(loc + " 물류센터")
	# 사무실 [순위]: 줄마다 $, 판 안 (도시 9줄)
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(3)
	var o = m.panel.office
	pr = m.panel.get_global_rect()
	var rows: Array = o.rank_rows.filter(func(l): return l.is_visible_in_tree())
	# v11 U62 "넘으면 +$…"가 붙은 줄은 en 긴 이름이면 두 줄로 접혀도 됨 (한 줄에 안 들어감). 판 밖(오른쪽·아래)으로는 안 나감
	var wide: Array = rows.filter(func(l): return not l.text.contains("$") or l.get_global_rect().end.x > pr.end.x + 0.5 or l.get_global_rect().end.y > pr.end.y + 0.5 or l.get_line_count() > (2 if l.text.contains(" · 넘으면 +") or l.text.contains(" · pass for +") else 1))
	_check(rows.size() >= 9 and wide.is_empty() and o._rank_next.text.contains("$"),
			"%s 순위 줄 %d개, 넘치거나 $ 없음 %s, 다음 순위 '%s' (판 %s)" % [loc, rows.size(), wide.map(func(l): return [l.text, l.get_global_rect(), l.get_line_count()]), o._rank_next.text, pr])
	print("    %s 순위: %s" % [loc, rows.map(func(l): return l.text)])
	_scan(loc + " 순위")
	# 사무실 [장부]
	await Walk.open_tab(self, m, "office", "books")
	await _frames(3)
	_check(o._sales.text.contains("$") and o._profit.text.contains("$"), "%s 장부 '%s' '%s'" % [loc, o._sales.text, o._profit.text])
	_scan(loc + " 장부")
	m.queue_free()
	await _frames(2)


## 지금 보이는 글자 전부에 옛 돈 글자가 없나
func _scan(where: String) -> void:
	var old := _texts(m).filter(func(x): return _old.search(x) != null)
	_check(old.is_empty(), "%s 옛 돈 글자 %s" % [where, old])


func _texts(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is CanvasItem and not (c as CanvasItem).visible:
			continue
		if (c is Label or c is Button) and (c as Control).is_visible_in_tree() and String(c.text) != "":
			out.append(String(c.text))
		out.append_array(_texts(c))
	return out


# ---------------- 도구 ----------------

func _until(ok: Callable, sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while not ok.call() and Time.get_ticks_msec() < end:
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
