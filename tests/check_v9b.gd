## v9b 화면 완료 기준 자동 확인 (U1 퀘스트 대사 / U2 장거리 서는 곳·순위표 흔들림).
## ① "배송 N건" 할 일 9개(parcels_20 ~ parcels_3750, first_parcel 빼고. v11 C28: 20·100·250·550·1200·1700·2000·3500·3750)에 물류센터 팀장 의뢰 대사가 ko·en에 있음:
##    번역됨, "팀장: " / "Manager: "로 시작, en에 한글 없음, 대사 속 숫자 = 할 일 목표 하나뿐, 9개가 서로 다름
## ② 작은 창 → 마을 → 물류센터 건물 클릭 → [창고·할 일] (진짜 클릭) → 큰 화면 5가지(3배 이상) × ko·en × 9개:
##    짧은 이름은 그대로 ("배송 N건"), 설명 줄 = 대사, 캔버스 안·스크롤 칸 안, 두 줄 이하
## ③ (U2) 장거리 바퀴 (진짜 프레임): "+돈" 수 = Trip.stops (한 곳 상자 boxes_per_stop개 = "+돈" 하나), 전부 내 트럭 것,
##    배송 건수 = 실은 건수, "+돈"·팁 합 = 늘어난 돈. 시내는 Trip.stops = 실은 건수. main.merge_stops 자체 확인 (만든 이벤트로)
## ④ (U2) 순위표 흔들림: 라이벌이 다 자란 뒤 주를 바꿔 가며 (켠 채로) [순위표] 줄 = Company.rival_sales 큰 순서 + 내 줄 자리,
##    "다음 순위까지" = 나보다 큰 라이벌 중 가장 작은 값 − 내 매출, 라이벌 = 기준 × (1 ± rival_wobble), 같은 주엔 그대로.
##    준비 (시험 안에서만): 라이벌 하나를 내 매출과 같게 → 흔들림으로 순위가 바뀌는 주가 있음
## (⑤ 기존 확인은 run_tests + check_*.gd 전부)
## 현지 시각은 main.now_local_override로 고정 (2026-11-18 수요일 12:00부터). 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v9b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Main = preload("res://scripts/ui/main.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const DAY := 86400
const WOBBLE_WEEKS := 12   ## ④ 다 자란 뒤 몇 주를 볼까 (흔들림 부호가 반반이라 이만큼이면 순위가 양쪽으로 다 나옴)
const TEST_SAVE := "user://test_v9b.json"
const TEST_SETTINGS := "user://test_v9b_settings.cfg"
const FIT_SIZES := [Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1500, 1300), Vector2i(2200, 900)]
const PREFIX := { "ko": "팀장: ", "en": "Manager: " }
const MAX_LINES := 2

var fails := PackedStringArray()
var checks := 0
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")
var _number := RegEx.create_from_string("\\d[\\d,]*")
var now := 0   ## 2026-11-18 수요일 12:00 (현지)


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	now = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 18, "hour": 12, "minute": 0, "second": 0 })
	var b := Balance.load_file()
	var quests: Array = b.quests.filter(func(q): return q["kind"] == "parcels" and q["id"] != "first_parcel")

	_lines(quests)
	await _shown(b, quests)
	await _long_stops(b)
	_merge_self_check()
	await _wobble_rank(b)

	Engine.time_scale = 1.0
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## ① 번역 파일의 대사 9개 (ko·en)
func _lines(quests: Array) -> void:
	for locale: String in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		var bad := []
		var seen := {}
		for q: Dictionary in quests:
			var text := Fmt.quest_desc(q["id"])
			seen[text] = true
			if text.ends_with("_DESC") or not text.begins_with(PREFIX[locale]) or _numbers(text) != [int(q["target"])] \
					or (locale == "en" and _hangul.search(text) != null):
				bad.append("%s '%s'" % [q["id"], text])
			print("    %s %s: %s" % [locale, q["id"], text])
		_report(quests.size() == 9 and bad.is_empty() and seen.size() == quests.size(),
				"① %s 배송 할 일 %d개 대사: '%s'로 시작, 숫자 = 목표, 서로 다름 %d개, 번역됨·en에 한글 없음 %s" % [
				locale, quests.size(), PREFIX[locale].strip_edges(), seen.size(), bad])
	TranslationServer.set_locale("ko")


## ② 물류센터 [창고·할 일]: 이름 그대로, 설명 줄 = 대사, 큰 화면 5가지에서 캔버스 안
func _shown(b: Balance, quests: Array) -> void:
	for locale: String in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		Save.delete_file(TEST_SAVE)
		var m := await _launch()
		m.state.quest_index = b.quests.find(quests[0])   # 준비: 첫 배송 할 일 차례
		await _frames(2)
		await Walk.open_building(self, m, "depot")
		var p = m.panel
		var d = p.driver
		await Walk.open_tab(self, m, "depot", "quest")
		await _frames(2)
		var opened: bool = m.is_full() and p.building == "depot" and d.page == d.Page.QUEST
		var bad := []
		var most_lines := 0
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(2)
			var view: Rect2 = m.canvas_rect
			for q: Dictionary in quests:
				m.state.quest_index = b.quests.find(q)   # 준비: 그 할 일 차례
				await _frames(2)
				var label: Label = d._quest_desc
				var r := label.get_global_rect()
				most_lines = maxi(most_lines, label.get_line_count())
				if not label.is_visible_in_tree() or label.text != Fmt.quest_desc(q["id"]) or d._quest_name.text != Fmt.quest_name(q["id"]) \
						or _numbers(d._quest_name.text) != [int(q["target"])] or not view.encloses(r) \
						or not m.panel._scroll.get_global_rect().encloses(r) or not view.encloses(p.get_global_rect()) \
						or label.get_line_count() > MAX_LINES:
					bad.append("%s %s 이름 '%s' 설명 '%s' %s 줄 %d" % [size, q["id"], d._quest_name.text, label.text, r, label.get_line_count()])
		_report(opened and bad.is_empty(),
				"② %s 마을 물류센터 건물 클릭 → [퀘스트]: 큰 화면 %d가지 × 할 일 %d개, 이름 '배송 N건' 그대로·설명 줄 = 대사, 캔버스 안·스크롤 칸 안·%d줄 이하 (가장 많은 줄 %d) %s" % [
				locale, FIT_SIZES.size(), quests.size(), MAX_LINES, most_lines, bad])
		await _close(m)
	TranslationServer.set_locale("ko")


## ③ 장거리 바퀴: 창업 + 내 트럭 장거리 열림 → 시내 바퀴의 서는 곳 = 실은 건수 → 장거리 바퀴 하나를 진짜 프레임으로 (약 3초).
##    v11 U25: 장거리는 의뢰를 받았을 때만 (Walk.take_long: 전화 아이콘 → [받기] 진짜 클릭)
func _long_stops(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch()
	var s = m.state
	var town = m.town
	s.quest_index = Quest.count(b)   # 준비: 할 일 보상 돈이 안 끼게
	s.money += Company.agency_price(b)   # 준비: 창업 (시내)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(b, s)
	s.truck(0).star = b.routes["long"]["unlock_star"]   # 준비: 장거리 열림
	await _frames(2)
	var city_ok: bool = Trip.route_id(s, 0) == "city" and Trip.stops(b, s, 0) == Trip.lap_cargo(b, s, 0)
	var city_text := "시내 서는 곳 %d = 실은 %d건" % [Trip.stops(b, s, 0), Trip.lap_cargo(b, s, 0)]
	var took: bool = await Walk.take_long(self, m)
	city_ok = city_ok and took   # 의뢰를 받아야 다음 바퀴가 장거리
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)   # 준비: 이번 바퀴를 끝냄 → 다음 바퀴가 장거리로 출발
	Trip.advance(s, b, 0, 0.001, m.rng)
	await _frames(1)
	var n: int = Trip.lap_cargo(b, s, 0)
	var stops: int = Trip.stops(b, s, 0)
	var money0: int = s.money
	var bonus0: int = LongJob.bonus_so_far(s)   # v11 C50 의뢰 중 내 트럭 돈은 쌓임
	var tips0: int = m.tips_total
	var parcels0: int = m.parcels_total
	var log0: int = town.payout_log.size()
	Engine.time_scale = Trip.lap_seconds(b, s, 0) / 3.0   # 바퀴 하나를 진짜 약 3초에
	var done := await _until(func(): return m.parcels_total - parcels0 >= n, 15.0)
	Engine.time_scale = 0.0
	await _frames(2)
	var entries: Array = town.payout_log.slice(log0)
	var shown: int = m.tips_total - tips0
	var mine_ok := true
	for e: Array in entries:
		shown += e[1]
		mine_ok = mine_ok and e[0] == 0
	var parcels: int = m.parcels_total - parcels0
	_report(city_ok and done and Trip.route_id(s, 0) == "long" and stops < n and entries.size() == stops and mine_ok and parcels == n
			and s.money == money0 and entries.all(func(e): return e.size() > 3 and e[3]) and LongJob.bonus_so_far(s) - bonus0 >= shown and shown > 0,   # U94 '쌓임'
			"③ %s / 장거리 바퀴: 실은 %d건 → '+돈' %d개 = Trip.stops %d (한 곳 %d개), 전부 내 트럭 %s, 배송 %d건, '쌓임'·팁 합 %s ≤ 쌓인 돈 +%s (돈 +%s)" % [
			city_text, n, entries.size(), stops, b.routes["long"]["boxes_per_stop"], mine_ok, parcels, Fmt.money(shown), Fmt.money(LongJob.bonus_so_far(s) - bonus0), Fmt.money(s.money - money0)])
	await _close(m)


## ③ main.merge_stops 자체 확인: 한 곳(같은 house) 상자 3개 + 팁 2번 + 스페어 → "+돈" 하나 (돈 합·상자 3·VIP·급송) + 팁 하나 + 스페어,
##    다음 곳은 따로, 새 바퀴(오버부스트) 뒤 같은 집 번호도 따로
func _merge_self_check() -> void:
	var ev := [
		_parcel(0, 100, "normal", false), { "type": "tip", "pay": 10, "gross": 10 },
		_parcel(0, 100, "vip", false), { "type": "spare" },
		_parcel(0, 100, "large", true), { "type": "tip", "pay": 5, "gross": 5 },
		_parcel(1, 200, "normal", false), { "type": "boost" }, _parcel(1, 50, "normal", false),
	]
	var out: Array = Main.merge_stops(ev)
	var types := out.map(func(e): return e["type"])
	var first: Dictionary = out[0] if out.size() > 0 else {}
	var ok: bool = types == ["parcel", "tip", "spare", "parcel", "boost", "parcel"] \
			and first.get("pay") == 300 and first.get("gross") == 330 and first.get("boxes") == 3 and first.get("kind") == "vip" and first.get("rush") == true \
			and out[1]["pay"] == 15 and out[3]["pay"] == 200 and out[3]["boxes"] == 1 and out[5]["pay"] == 50 and out[5]["boxes"] == 1 \
			and ev[0]["pay"] == 100 and ev[1]["pay"] == 10   # 받은 이벤트는 안 바뀜
	_report(ok, "③ merge_stops: 한 곳 상자 3개 → '+돈' 하나 (돈 합 300·상자 3·VIP·급송) + 팁 합 15 + 스페어, 다음 곳·새 바퀴는 따로 %s" % [out])


func _parcel(house: int, pay: int, kind: String, rush: bool) -> Dictionary:
	return { "type": "parcel", "pay": pay, "gross": pay + pay / 10, "house": house, "kind": kind, "rush": rush }


## ④ 순위표 흔들림
func _wobble_rank(b: Balance) -> void:
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	var m := await _launch()
	var s = m.state
	var mb: Balance = m.balance
	s.money += Company.agency_price(mb)   # 준비: 창업 (창업 주 = 지금 주)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(mb, s)
	await _frames(2)
	var mine := Company.hourly_sales(mb, s)
	var mid: int = mb.chapters[1]["rivals"].size() / 2
	var base := PackedFloat64Array()   # 시험 안에서만: 10%씩 벌어진 라이벌, 가운데가 내 매출 (흔들림 ±2%로는 순서가 안 바뀜)
	for k in mb.chapters[1]["rivals"].size():
		base.append(mine * pow(1.1, k - mid))
	mb.chapters[1]["rivals"] = base
	await Walk.open_building(self, m, "office")
	var o = m.panel.office
	await Walk.open_tab(self, m, "office", "rank")
	await _frames(2)
	var bad := []
	var ranks := {}   ## 나온 순위 → 그 주 "다음 순위까지" 글 (보고용)
	for w in WOBBLE_WEEKS:
		var wk: int = mb.rival_growth_weeks + w   # 다 자란 뒤
		m.now_local_override = now + wk * 7 * DAY   # 켠 채로 주가 바뀜
		await _frames(3)
		var got := Company.rival_sales(mb, s)
		var rank := 1
		var gap := INF
		for k in got.size():
			var size := absf(got[k] / base[k] - 1.0)
			if size < mb.rival_wobble[0] - 1e-9 or size > mb.rival_wobble[1] + 1e-9:
				bad.append("%d주 라이벌 %d 흔들림 %.4f" % [wk, k, size])
			if got[k] > mine:
				rank += 1
				gap = minf(gap, got[k] - mine)
		var want_rows := _rank_rows(got, mine, rank, Company.rival_trucks(mb, s), Company.rival_names(mb, s))
		var rows: Array = o.rank_rows.map(func(l): return l.text.split(" · 넘으면 +")[0].split(" · pass for +")[0])   # v11 U62 넘으면 보너스 꼬리는 check_rank
		var want_next := tr("RANK_TOP_SUBURB") if rank == 1 else tr("RANK_NEXT") % Fmt.money(ceili(gap))
		var next_text: String = o._rank_next.text
		await _frames(2)   # 같은 주에 다시 그려도 그대로
		var again: Array = o.rank_rows.map(func(l): return l.text.split(" · 넘으면 +")[0].split(" · pass for +")[0])   # v11 U62 넘으면 보너스 꼬리는 check_rank
		if s.weekly_week - s.chapter_week != wk or Company.rank(mb, s) != rank or rows != want_rows or next_text != want_next or again != rows:
			bad.append("%d주: 순위 %d (계산 %d), 줄 %s ≠ %s, '%s' ≠ '%s'" % [wk, rank, Company.rank(mb, s), rows, want_rows, next_text, want_next])
		ranks[rank] = next_text
	_report(bad.is_empty() and ranks.size() >= 2 and o.is_visible_in_tree(),
			"④ 순위표 다 자란 뒤 %d주: 라이벌 = 기준 × (1 ± %s~%s), 줄 = 매출 큰 순서 + 내 자리, '다음 순위까지' 맞음, 같은 주엔 그대로, 흔들림으로 바뀐 순위 %s %s" % [
			WOBBLE_WEEKS, Fmt.percent(mb.rival_wobble[0]), Fmt.percent(mb.rival_wobble[1]), ranks, bad])
	await _close(m)


## 순위표에 있어야 할 줄 (위에서부터): 라이벌은 매출 큰 순서 + "트럭 N대" (v9c, trucks = Company.rival_trucks), 내 줄은 rank번째
func _rank_rows(got: PackedFloat64Array, mine: float, rank: int, trucks: Array, names: Array) -> Array:   # U20 names = Company.rival_names
	var order := range(got.size())
	order.sort_custom(func(x, y): return got[x] > got[y])
	var rows := order.map(func(k): return [tr(names[k]), trucks[k], Fmt.money(int(got[k]))])
	rows.insert(rank - 1, [tr("RANK_ME"), Fmt.money(int(mine))])
	var out := []
	for row in rows.size():
		var r: Array = rows[row]
		out.append(tr("RANK_ROW") % [row + 1, r[0], r[1]] if r.size() == 2 else tr("RANK_RIVAL_ROW") % [row + 1, r[0], r[1], r[2]])
	return out


## 글 속 숫자들 (쉼표 뺌)
func _numbers(text: String) -> Array:
	return _number.search_all(text).map(func(x): return int(x.get_string().replace(",", "")))


## 작은 창 크기로 띄움 (현지 시각 고정, 게임 시간은 멈춤, 급송 벨 끔)
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_CANVAS
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	m.now_local_override = now
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	m.state.rush_enabled = false
	Engine.time_scale = 0.0
	await _frames(3)
	return m


func _close(m: Node) -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame


func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)


## cond가 참이 될 때까지 프레임을 돌림 (진짜 시간 seconds까지). 됐으면 true
func _until(cond: Callable, seconds: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call():
		if Time.get_ticks_msec() - t0 > seconds * 1000.0:
			return false
		await process_frame
	return true


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
