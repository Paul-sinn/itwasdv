## v9b U1 화면 완료 기준 자동 확인 (퀘스트 대사).
## ① "배송 N건" 할 일 11개(parcels_20 ~ parcels_3750, first_parcel 빼고)에 물류센터 팀장 의뢰 대사가 ko·en에 있음:
##    번역됨, "팀장: " / "Manager: "로 시작, en에 한글 없음, 대사 속 숫자 = 할 일 목표 하나뿐, 11개가 서로 다름
## ② 작은 화면 물류센터 건물 클릭 → [창고·할 일] (진짜 클릭) → 큰 화면 5가지 × ko·en × 11개:
##    짧은 이름은 그대로 ("배송 N건"), 설명 줄 = 대사, 창 안·스크롤 칸 안, 두 줄 이하
## (③ 기존 확인은 run_tests + check_*.gd 전부. U2 순위표·장거리 Trip.stops는 계산 합친 뒤)
## 진짜 저장·설정 파일은 건드리지 않는다.
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_v9b.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄
const MAIN_SCENE := "res://scenes/main.tscn"
const Balance = preload("res://scripts/core/balance.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SAVE := "user://test_v9b.json"
const TEST_SETTINGS := "user://test_v9b_settings.cfg"
const FIT_SIZES := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(3440, 1440), Vector2i(1280, 1300), Vector2i(2200, 800)]
const PREFIX := { "ko": "팀장: ", "en": "Manager: " }
const MAX_LINES := 2

var fails := PackedStringArray()
var checks := 0
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")
var _number := RegEx.create_from_string("\\d[\\d,]*")


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	var b := Balance.load_file()
	var quests: Array = b.quests.filter(func(q): return q["kind"] == "parcels" and q["id"] != "first_parcel")

	_lines(quests)
	await _shown(b, quests)

	Engine.time_scale = 1.0
	TranslationServer.set_locale("ko")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails.size()])
	for f in fails:
		print("  [실패] " + f)
	print("전부 통과" if fails.is_empty() else "실패 있음")
	quit(0 if fails.is_empty() else 1)


## ① 번역 파일의 대사 11개 (ko·en)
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
		_report(quests.size() == 11 and bad.is_empty() and seen.size() == quests.size(),
				"① %s 배송 할 일 %d개 대사: '%s'로 시작, 숫자 = 목표, 서로 다름 %d개, 번역됨·en에 한글 없음 %s" % [
				locale, quests.size(), PREFIX[locale].strip_edges(), seen.size(), bad])
	TranslationServer.set_locale("ko")


## ② 물류센터 [창고·할 일]: 이름 그대로, 설명 줄 = 대사, 큰 화면 5가지에서 안 넘침
func _shown(b: Balance, quests: Array) -> void:
	for locale: String in ["ko", "en"]:
		TranslationServer.set_locale(locale)
		Save.delete_file(TEST_SAVE)
		var m := await _launch()
		var town = m.town
		m.state.quest_index = b.quests.find(quests[0])   # 준비: 첫 배송 할 일 차례
		await _frames(2)
		_click(town.building_rects()["depot"].get_center())
		await _frames(3)
		var p = m.panel
		var d = p.driver
		_click(d.depot_page_button.get_global_rect().get_center())
		await _frames(2)
		var opened: bool = m.is_full() and p.building == "depot" and d.page == d.Page.DEPOT
		var bad := []
		var most_lines := 0
		for size: Vector2i in FIT_SIZES:
			root.size = size
			await _frames(2)
			var view := Rect2(Vector2.ZERO, Vector2(size))
			for q: Dictionary in quests:
				m.state.quest_index = b.quests.find(q)   # 준비: 그 할 일 차례
				await _frames(2)
				var label: Label = d._quest_desc
				var r := label.get_global_rect()
				most_lines = maxi(most_lines, label.get_line_count())
				if not label.is_visible_in_tree() or label.text != Fmt.quest_desc(q["id"]) or d._quest_name.text != Fmt.quest_name(q["id"]) \
						or _numbers(d._quest_name.text) != [int(q["target"])] or not view.encloses(r) \
						or not d._depot_scroll.get_global_rect().encloses(r) or not view.encloses(p.get_global_rect()) \
						or label.get_line_count() > MAX_LINES:
					bad.append("%s %s 이름 '%s' 설명 '%s' %s 줄 %d" % [size, q["id"], d._quest_name.text, label.text, r, label.get_line_count()])
		_report(opened and bad.is_empty(),
				"② %s 물류센터 건물 클릭 → [창고·할 일]: 큰 화면 %d가지 × 할 일 %d개, 이름 '배송 N건' 그대로·설명 줄 = 대사, 창 안·스크롤 칸 안·%d줄 이하 (가장 많은 줄 %d) %s" % [
				locale, FIT_SIZES.size(), quests.size(), MAX_LINES, most_lines, bad])
		await _close(m)
	TranslationServer.set_locale("ko")


## 글 속 숫자들 (쉼표 뺌)
func _numbers(text: String) -> Array:
	return _number.search_all(text).map(func(x): return int(x.get_string().replace(",", "")))


## 작은 화면 크기로 띄움 (게임 시간은 멈춤, 급송 벨 끔)
func _launch() -> Node:
	Engine.time_scale = 1.0
	root.size = Feel.SMALL_SIZE
	var m: Node = load(MAIN_SCENE).instantiate()
	m.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_SIZE if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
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


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails.append(text)
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
