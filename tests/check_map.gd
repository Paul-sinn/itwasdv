## v11 U28 지도 완료 기준 (docs/PROTOTYPE_V11.md "지도 > U28"). 진짜 게임 화면(main.tscn)에 진짜 클릭 (지도 칸 씰도 진짜 마우스 누름·움직임).
## 창업·1위·장거리 의뢰는 준비로만. 지도 값은 계산 쪽 Company.map_list·view_map 그대로 비교
## ① [지도] 버튼: 큰 화면 운전·마을에만 (가게·작은 창 없음), [설정] 왼쪽·캔버스 안·위 버튼과 안 겹침
## ② [지도] → 지도 창 (할 일 "지도 열어 보기" 값 1): 제목·지도 칸 (480 × 배수, 그림이 없으면 도형)·씰 4개 (시골·주택가·도시·구름, 서로 안 겹침), 처음만 말풍선 (설정 파일), [닫기]·Esc, 2·3·5배 캔버스 안.
##    그림이 있으면 1:1 (world_map 480×270 = 지도 칸, 씰 32×32 = 반지름 × 2, seal_here 16×16)
## ③ 새 게임: 시골 열림·보는 동네 (트럭), 주택가 자물쇠 → 누르면 "주택가: 대리점 창업 (N원 / M원)" + 돈 막대, [여기로 가기] 없음,
##    도시 자물쇠 → "도시: 주택가 1위가 되면 열려요", 구름 → "다음 지역은 준비 중이에요", 씰에 마우스만 올려도 같은 줄
## ④ 창업 (주택가 열림) → 보는 동네 자동으로 주택가 → 시골 [여기로 가기] → 보는 동네 시골·창 닫힘·운전 화면·저장 파일에도 시골, 운전 장면 노선 town (보기만: 시간당 수입 글·순위 그대로),
##    도시 자물쇠 줄 "도시: 주택가 1위 (지금 N위)"
## ⑤ 장거리 의뢰 바퀴는 보는 동네가 시골이어도 의뢰 지역 맵 (의뢰가 먼저)
## ⑥ en 지도 글에 한글·키 없음
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_map.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Company = preload("res://scripts/core/company.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_map.json"
const TEST_SETTINGS := "user://test_map_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }

var m: Node
var checks := 0
var fails := 0
var en_texts := []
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
	m = await _launch()

	await _button()
	_report("① [지도] 버튼: 큰 화면 운전·마을에만, [설정] 왼쪽·캔버스 안·위 버튼과 안 겹침")
	await _dialog()
	_report("② 지도 창 (할 일 map_open): 제목·지도 칸·씰 4개, 처음만 말풍선, [닫기]·Esc, 2·3·5배 캔버스 안")
	await _locked()
	_report("③ 새 게임: 시골 보는 중 (트럭), 주택가 조건 줄 + 돈 막대·[여기로 가기] 없음, 도시 조건, 구름 준비 중, 올리기만 해도 같은 줄")
	await _revisit()
	_report("④ 창업 → 보는 동네 주택가 (자동) → 시골 [여기로 가기] → 보기만 시골 (저장에도, 노선 town, 시간당·순위 그대로), 도시 조건 '지금 N위'")
	await _long_first()
	_report("⑤ 장거리 의뢰 바퀴는 보는 동네가 시골이어도 의뢰 지역 맵")
	await _en()
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_check(bad.is_empty() and en_texts.size() >= 8, "en 글자 %d개 중 한글·키 %s" % [en_texts.size(), bad])
	print("    en: %s" % [en_texts])
	_report("⑥ en 지도 글에 한글·키 없음")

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
	await _frames(3)
	Engine.time_scale = 0.0
	return main


# ---------------- ① ----------------

func _button() -> void:
	var mb: Button = m.map_button
	_check(m.screen.mode == ScreenMode.Mode.SMALL and not mb.is_visible_in_tree(), "작은 창에 [지도]가 보임")
	await _drive()
	var r := mb.get_global_rect()
	_check(mb.is_visible_in_tree() and mb.text == "지도" and m.canvas_rect.encloses(r) and r.end.x <= m.settings_button.get_global_rect().position.x
			and not r.intersects(m.settings_button.get_global_rect()) and not r.intersects(m.small_button.get_global_rect()),
			"운전 화면 [지도] %s '%s' %s / [설정] %s" % [mb.is_visible_in_tree(), mb.text, r, m.settings_button.get_global_rect()])
	for icon in [m.town.letter_button, m.town.rush_button, m.town.box_button]:
		if icon.is_visible_in_tree() and icon.get_global_rect().intersects(r):
			_check(false, "[지도]가 아이콘 %s와 겹침" % icon.kind)
	await Walk.to_village(self, m)
	_check(mb.is_visible_in_tree(), "마을에 [지도]가 없음")
	await Walk.open_building(self, m, "depot")
	_check(not mb.is_visible_in_tree(), "가게에 [지도]가 보임")


# ---------------- ② ----------------

func _dialog() -> void:
	var d = m.map_dialog
	await _drive()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(3)
	_check(d.visible and d._title.text == "지도" and d.hint.visible and d.hint.text == "자물쇠를 누르면 여는 조건이 보여요. 연 동네는 언제든 다시 갈 수 있어요."
			and d.map.size.x > 0.0 and is_equal_approx(d.map.size.x / d.map.size.y, Feel.MAP_CANVAS.x / Feel.MAP_CANVAS.y) and d.info.text == "동네 도장을 눌러 보세요",
			"지도 창 %s '%s' 말풍선 %s '%s' 칸 %s 줄 '%s'" % [d.visible, d._title.text, d.hint.visible, d.hint.text, d.map.size, d.info.text])
	_check(Quest.value_of(m.state, { "kind": "map_open" }) == 1, "지도를 열었는데 할 일 '지도 열어 보기' 값 %d" % Quest.value_of(m.state, { "kind": "map_open" }))
	for id: String in Feel.MAP_SEALS:
		_check(d.map.get_global_rect().has_point(d.seal_global(id)), "씰 %s가 지도 칸 밖" % id)
		for other: String in Feel.MAP_SEALS:
			if other != id and Feel.MAP_SEALS[id].distance_to(Feel.MAP_SEALS[other]) <= Feel.MAP_SEAL_RADIUS * 2.0:
				_check(false, "씰 %s·%s가 겹침" % [id, other])
	var art: Texture2D = d._art(Feel.MAP_ART)
	var seal: Texture2D = d._art(Feel.MAP_SEAL_DIR + "seal_rural.png")
	var here: Texture2D = d._art(Feel.MAP_SEAL_DIR + "seal_here.png")
	_check((art == null or Vector2(art.get_size()) == Feel.MAP_CANVAS) and (seal == null or Vector2(seal.get_size()) == Vector2.ONE * Feel.MAP_SEAL_RADIUS * 2.0)
			and (here == null or Vector2(here.get_size()) == Feel.MAP_HERE_SIZE),
			"그림이 1:1이 아님: 지도 %s 씰 %s 트럭 %s" % [art.get_size() if art else null, seal.get_size() if seal else null, here.get_size() if here else null])
	print("    그림: 지도 %s, 씰 %s, 트럭 %s (없으면 도형)" % [art != null, seal != null, here != null])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(d.visible and m.canvas_rect.encloses(d.get_global_rect()), "지도 창 %d배 %s 캔버스 %s" % [k, d.get_global_rect(), m.canvas_rect])
	root.size = BIG_SIZE
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not d.visible and m.view == m.View.DRIVE, "Esc 뒤 창 %s 화면 %s" % [d.visible, m.view])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.visible and not d.hint.visible, "두 번째 열 때도 말풍선 (%s)" % d.hint.visible)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not d.visible, "[닫기] 뒤에도 창이 보임")


# ---------------- ③ ----------------

func _locked() -> void:
	var b = m.balance
	var s = m.state
	var d = m.map_dialog
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.entry("rural").get("viewing", false) and d.entry("rural").get("unlocked", false) and not d.entry("suburb").get("unlocked", true), "처음 목록 %s" % [d.entries])
	_click(d.seal_global("suburb"))
	await _frames(2)
	var want := "주택가: 대리점 창업 (%s원 / %s원)" % [Fmt.money(s.money), Fmt.money(Company.agency_price(b))]
	_check(d.picked == "suburb" and d.info.text == want and d.bar.is_visible_in_tree() and is_equal_approx(d.bar.value, minf(s.money, Company.agency_price(b)))
			and not d.go_button.visible, "주택가 '%s' (기대 '%s') 막대 %s %s [여기로 가기] %s" % [d.info.text, want, d.bar.visible, d.bar.value, d.go_button.visible])
	_click(d.seal_global("downtown"))
	await _frames(2)
	_check(d.info.text == "도시: 주택가 1위가 되면 열려요" and not d.bar.visible and not d.go_button.visible, "도시 '%s'" % d.info.text)
	_click(d.seal_global("unknown"))
	await _frames(2)
	_check(d.info.text == "다음 지역은 준비 중이에요" and not d.go_button.visible, "구름 '%s'" % d.info.text)
	_move(d.seal_global("suburb"))   # 마우스만 올려도
	await _frames(2)
	_check(d.hovered == "suburb" and d.info.text == want, "올렸을 때 '%s'" % d.info.text)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ④ ----------------

func _revisit() -> void:
	var b = m.balance
	var s = m.state
	var d = m.map_dialog
	s.money = Company.agency_price(b)   # 준비: 창업 (클릭은 check_chapter)
	Company.found(b, s)
	await _frames(3)
	var hourly_text: String = m.town._hourly_label.text
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_check(d.entry("suburb").get("viewing", false) and d.entry("suburb").get("current", false), "창업 뒤 보는 동네가 주택가가 아님 %s" % [d.entries])
	_check(d.info.text == "동네 도장을 눌러 보세요", "창업 뒤 처음 줄 '%s'" % d.info.text)
	_click(d.seal_global("downtown"))
	await _frames(2)
	var rank := Company.rank(b, s)
	_check(d.info.text == "도시: 주택가 1위 (지금 %d위)" % rank, "도시 '%s' (지금 %d위)" % [d.info.text, rank])
	_click(d.seal_global("rural"))
	await _frames(2)
	_check(d.info.text == "시골 · 보기만 바뀌어요 (돈·순위는 그대로)" and d.go_button.is_visible_in_tree() and d.go_button.text == "여기로 가기", "시골 '%s' [%s] %s" % [
			d.info.text, d.go_button.text, d.go_button.visible])
	Save.delete_file(TEST_SAVE)
	_click(d.go_button.get_global_rect().get_center())
	await _frames(3)
	var side = m.town.side
	_check(not d.visible and m.view == m.View.DRIVE and Company.view_map(s) == "rural" and m.town.picture.route == "town"
			and (side == null or side.route_now == "town") and Trip.route_id(s, 0, b) == "city",
			"[여기로 가기] 뒤 창 %s 화면 %s 보는 동네 '%s' 맵 '%s' 옆 화면 '%s' (돈 버는 노선 '%s')" % [d.visible, m.view, Company.view_map(s), m.town.picture.route,
			side.route_now if side else "-", Trip.route_id(s, 0, b)])
	var saved := Save.read_file(TEST_SAVE, b)
	_check(saved["status"] == Save.Status.OK and saved["state"].view_map == "rural", "[여기로 가기] 뒤 저장 파일 %s 보는 동네 '%s'" % [
			saved["status"], saved["state"].view_map if saved["state"] else "-"])
	_check(m.town._hourly_label.text == hourly_text and m.town._rank_label.text.contains("%d" % rank), "보기만인데 글이 바뀜: 시간당 '%s' → '%s', 순위 '%s'" % [
			hourly_text, m.town._hourly_label.text, m.town._rank_label.text])
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	_click(d.seal_global("rural"))
	await _frames(2)
	_check(d.entry("rural").get("viewing", false) and d.info.text == "시골 · 지금 보고 있는 동네" and not d.go_button.visible, "다시 연 시골 '%s'" % d.info.text)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑤ ----------------

func _long_first() -> void:
	var b = m.balance
	var s = m.state
	s.truck(0).star = b.routes["long"]["unlock_star"]   # 준비: 장거리 의뢰 열림
	await _frames(2)
	_check(await Walk.take_long(self, m), "의뢰를 못 받음")
	s.truck(0).lap_clock = Trip.lap_seconds(b, s, 0)   # 준비: 이번 바퀴를 끝냄 → 장거리
	Trip.advance(s, b, 0, 0.001, m.rng)
	await _frames(3)
	var key: String = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(s), "long")
	var side = m.town.side
	_check(Company.view_map(s) == "rural" and m.town.picture.route == "long" and (side == null or side.route_now == key),
			"의뢰 바퀴: 보는 동네 '%s' 맵 '%s' 옆 화면 '%s' (기대 '%s')" % [Company.view_map(s), m.town.picture.route, side.route_now if side else "-", key])
	LongJob.fail(s, b, "leave")   # 되돌림
	s.take_events()


# ---------------- ⑥ ----------------

func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(2)
	var d = m.map_dialog
	await _drive()
	_click(m.map_button.get_global_rect().get_center())
	await _frames(2)
	en_texts.append_array([m.map_button.text, d._title.text, d.hint.text, d.info.text, d.close_button.text])
	for id: String in ["suburb", "downtown", "unknown", "rural"]:
		_click(d.seal_global(id))
		await _frames(2)
		en_texts.append(d.info.text)
	en_texts.append(d.go_button.text)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	TranslationServer.set_locale("ko")


# ---------------- 도우미 ----------------

## 큰 운전 화면으로 (Walk.to_drive는 가게에서 마을까지만 → 마을이면 [뒤로] 한 번 더)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)


## 마우스만 움직임 (누르지 않음)
func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


func _untranslated(x: String) -> bool:
	for prefix in ["MAP_", "CHAPTER_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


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
