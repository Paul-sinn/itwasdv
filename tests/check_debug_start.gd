## v11 U21 디버그 "페르소나로 시작" 완료 기준 (docs/PROTOTYPE_V11.md "페르소나 4명으로 재기 > U21"). 진짜 게임 화면(main.tscn)에 진짜 키·클릭을 넣는다.
## 시작 저장은 시험 폴더에 직접 만든다 (보통 저장 + "debug_off_seconds" 그 밤 꺼 둔 초. C10 qa_full이 만드는 것과 같은 모양). 진짜 data/debug_starts·저장은 안 건드림
## ① 작은 창에서 F7 → 큰 화면 가운데 창: 유저마다 이름 줄 + 날 버튼 (유저·날 순서, 글 = "N일째 · +단계 · 장 · 시간당 · 돈" = 그 저장 상태의 값),
##    (U24: 유저 이름 = 페르소나 v2 "A 퇴근 후 직장인"…, 번역 키가 없는 유저는 파일 이름 앞부분 그대로)
##    시작 저장이 아닌 파일은 안 나옴, 백업이 없으면 [내 저장으로 돌아가기] 없음
## ② 날 버튼 클릭 → 내 저장이 백업 파일로 남음, 게임이 그 저장으로 (돈·단계·장), 꺼 둔 시간 = 파일의 꺼 둔 초, 꺼 둔 동안 번 돈 창이 뜸, 창 닫힘
## ③ 다른 날로 또 바꿔도 백업은 처음 내 저장 그대로, [내 저장으로 돌아가기] 보임
## ④ [내 저장으로 돌아가기] → 내 저장 (돈·단계·장) 으로, 백업 지움
## ⑤ Esc로 창부터 닫힘, 2·3·5배에서 창이 캔버스 안
## ⑥ 진짜 시작 저장 (res://data/debug_starts, C10 qa_full이 만든 것): 파일마다 버튼 하나 (안 읽히는 파일 없음), 유저 이름이 번역됨 (U24: 페르소나 v2 A~E 다섯)
## 출력: 기준마다 "[통과] …" 또는 "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1)
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_debug_start.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_debug_start.json"
const TEST_SETTINGS := "user://test_debug_start_settings.cfg"
const TEST_DIR := "user://test_debug_starts/"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }
## 시험 시작 저장: 파일 이름 → [돈, 내 트럭 단계, 회사 단계, 꺼 둔 초]
## U24 페르소나 v2 이름 (a~e) + 번역 키가 없는 유저(zz)는 파일 이름 앞부분 그대로
const STARTS := { "a_d1.json": [999, 2, 1, 7200], "b_d3.json": [123456, 5, 0, 10800], "b_d1.json": [500, 0, 0, 3600], "zz_d2.json": [77, 1, 0, 600] }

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
	_make_starts()
	m = await _launch()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.mine_path()))
	m.debug_starts_dir = TEST_DIR
	m._cheat_reset()
	m.state.money = 4242   # 준비: 내 저장
	m.state.truck(0).star = 7
	m._save()
	await _frames(2)

	await _open_list()
	_report("① 작은 창 F7 → 큰 화면 창: 유저 이름 줄 + 날 버튼 (유저·날 순서, 글 = 그 저장 값), 시작 저장 아닌 파일 없음, 백업 없으면 [돌아가기] 없음")
	await _pick()
	_report("② 날 버튼 → 내 저장 백업, 그 저장으로 (돈·단계·장), 꺼 둔 시간 = 파일 값, 꺼 둔 동안 번 돈 창, 창 닫힘")
	await _pick_again()
	_report("③ 다른 날로 또 바꿔도 백업은 처음 내 저장, [내 저장으로 돌아가기] 보임")
	await _back()
	_report("④ [내 저장으로 돌아가기] → 내 저장으로, 백업 지움")
	await _esc_fit()
	_report("⑤ Esc로 창부터 닫힘, 2·3·5배에서 캔버스 안")
	_real_starts()
	_report("⑥ 진짜 시작 저장 (data/debug_starts) 파일마다 버튼, 유저 이름 번역됨")

	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE.get_basename() + "_mine.json"))
	for f: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR.path_join(f)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 시험 시작 저장 3개 + 시작 저장이 아닌 파일 1개
func _make_starts() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	var now := int(Time.get_unix_time_from_system())
	for f: String in STARTS:
		var v: Array = STARTS[f]
		var s := GameState.new_game()
		s.money = v[0]
		s.truck(0).star = v[1]
		s.company_stage = v[2]
		var d := Save.to_dict(s, now - 999999)   # 저장 시각은 load_debug_start가 고침
		d["debug_off_seconds"] = v[3]
		_write(TEST_DIR.path_join(f), JSON.stringify(d))
	_write(TEST_DIR.path_join("notes.txt"), "not a start save")


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _launch() -> Node:
	root.size = Feel.BACK_SMALL_CANVAS
	var main: Node = load(MAIN_SCENE).instantiate()
	main.save_path = TEST_SAVE
	root.add_child(main)
	main.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * main.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	await _frames(3)
	return main


## 날 버튼 글 (그 시작 저장 상태의 값)
func _want_text(f: String) -> String:
	var v: Array = STARTS[f]
	var s := GameState.new_game()
	s.money = v[0]
	s.truck(0).star = v[1]
	s.company_stage = v[2]
	var b = m.balance
	return "%d일째 · +%d · %s · 시간당 %s원 · %s원" % [int(f.get_slice("_d", 1).to_int()), v[1], tr("CHAPTER_" + Company.chapter_id(b, s).to_upper()),
			Fmt.money(int(Company.hourly_net(b, s))), Fmt.money(v[0])]


func _button_for(f: String) -> Button:
	var p = m.persona
	for i in p._entries.size():
		if String(p._entries[i]["path"]).get_file() == f:
			return p.day_buttons[i]
	return null


# ---------------- ① ----------------

func _open_list() -> void:
	await Walk.to_small(self, m)
	Walk.key(self, KEY_F7)
	await _frames(4)
	var p = m.persona
	_check(m.is_full() and p.visible and p._title.text == "페르소나로 시작 (디버그)", "큰 화면 %s 창 %s '%s'" % [m.is_full(), p.visible, p._title.text])
	var heads := []
	var texts := []
	for c in p._list.get_children():
		if c is Label:
			heads.append(c.text)
		elif c is Button:
			texts.append(c.text)
	var want_heads := ["A 퇴근 후 직장인", "B 대학생", "zz"]
	var want_texts := [_want_text("a_d1.json"), _want_text("b_d1.json"), _want_text("b_d3.json"), _want_text("zz_d2.json")]
	_check(heads == want_heads and texts == want_texts, "줄 %s / %s\n        (기대 %s / %s)" % [heads, texts, want_heads, want_texts])
	_check(not p.back_button.visible and p.close_button.is_visible_in_tree(), "백업이 없는데 [돌아가기] %s" % p.back_button.visible)
	_check(m.canvas_rect.encloses(p.get_global_rect()), "창 %s가 캔버스 밖" % p.get_global_rect())
	print("    %s" % [texts])


# ---------------- ② ----------------

func _pick() -> void:
	var p = m.persona
	var btn := _button_for("b_d3.json")
	_check(btn != null, "b_d3 버튼이 없음")
	if btn == null:
		return
	_click(btn.get_global_rect().get_center())
	await _frames(3)
	var s = m.state
	var mine := Save.read_file(m.mine_path(), m.balance)
	_check(mine["status"] == Save.Status.OK and mine["state"].money == 4242 and mine["state"].truck(0).star == 7, "백업 %s" % mine["status"])
	_check(s.truck(0).star == 5 and Company.chapter(s) == 1 and s.money >= 123456, "그 저장으로: 단계 %d 장 %d 돈 %d" % [s.truck(0).star, Company.chapter(s), s.money])
	var away: float = m.offline_report.get("away_seconds", -1.0)
	_check(absf(away - 10800.0) < 30.0, "꺼 둔 시간 %.0f초 (기대 10800)" % away)
	_check(m.popup.visible and m.popup._main_label.text != "" and not p.visible, "꺼 둔 동안 창 %s '%s', 페르소나 창 %s" % [m.popup.visible, m.popup._main_label.text, p.visible])
	print("    b 3일째: 돈 %s원, 꺼 둔 %.0f초, 창 '%s'" % [Fmt.money(s.money), away, m.popup._main_label.text])
	_click_popup_away()
	await _frames(2)


# ---------------- ③ ----------------

func _pick_again() -> void:
	Walk.key(self, KEY_F7)
	await _frames(3)
	var p = m.persona
	_check(p.visible and p.back_button.is_visible_in_tree() and p.back_button.text == "내 저장으로 돌아가기", "[돌아가기] %s '%s'" % [p.back_button.visible, p.back_button.text])
	_click(_button_for("a_d1.json").get_global_rect().get_center())
	await _frames(3)
	var mine := Save.read_file(m.mine_path(), m.balance)
	_check(mine["status"] == Save.Status.OK and mine["state"].money == 4242, "두 번째에 백업이 바뀜 (돈 %d)" % (mine["state"].money if mine["status"] == Save.Status.OK else -1))
	_check(Company.chapter(m.state) == 2 and m.state.truck(0).star == 2, "a 1일째로: 장 %d 단계 %d" % [Company.chapter(m.state), m.state.truck(0).star])
	_click_popup_away()
	await _frames(2)


# ---------------- ④ ----------------

func _back() -> void:
	Walk.key(self, KEY_F7)
	await _frames(3)
	var p = m.persona
	_click(p.back_button.get_global_rect().get_center())
	await _frames(3)
	var s = m.state
	_check(s.truck(0).star == 7 and Company.chapter(s) == 1 and s.money >= 4242 and s.money < 123456, "내 저장으로: 단계 %d 장 %d 돈 %d" % [s.truck(0).star, Company.chapter(s), s.money])
	_check(not FileAccess.file_exists(m.mine_path()) and not p.visible, "백업 남음 %s, 창 %s" % [FileAccess.file_exists(m.mine_path()), p.visible])
	_click_popup_away()
	await _frames(2)


# ---------------- ⑤ ----------------

func _esc_fit() -> void:
	await Walk.to_drive(self, m)
	Walk.key(self, KEY_F7)
	await _frames(3)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not m.persona.visible and m.is_full() and m.view == m.View.DRIVE, "Esc 뒤 창 %s 큰 화면 %s" % [m.persona.visible, m.is_full()])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		Walk.key(self, KEY_F7)
		await _frames(3)
		_check(m.canvas_rect.encloses(m.persona.get_global_rect()), "%d배 창 %s가 캔버스 %s 밖" % [k, m.persona.get_global_rect(), m.canvas_rect])
		m.persona.visible = false
	root.size = BIG_SIZE
	await _frames(2)


# ---------------- ⑥ ----------------

func _real_starts() -> void:
	m.debug_starts_dir = "res://data/debug_starts/"
	var files := Array(DirAccess.get_files_at(m.debug_starts_dir)).filter(func(f): return f.ends_with(".json"))
	var entries: Array = m.persona_entries()
	var names := {}
	for e: Dictionary in entries:
		names[tr("PERSONA_" + String(e["persona"]).to_upper())] = true
	_check(not files.is_empty() and entries.size() == files.size(), "시작 저장 %d개 중 버튼 %d개" % [files.size(), entries.size()])
	_check(not names.keys().any(func(n): return String(n).begins_with("PERSONA_")), "번역 안 된 유저 이름 %s" % [names.keys()])
	var v2 := ["A 퇴근 후 직장인", "B 대학생", "C 종일 켜 두는 재택", "D 효율 게이머", "E 찍먹 (한번 해 보는 사람)"]   # U24 페르소나 v2 (C14 ③ 시작 저장)
	_check(names.keys().all(func(n): return v2.has(n)) and names.size() == v2.size(), "유저 이름 %s ≠ 페르소나 v2 %s" % [names.keys(), v2])
	print("    진짜 시작 저장 %d개: %s" % [entries.size(), entries.map(func(e): return "%s %d일 +%d %s" % [e["persona"], e["day"], e["star"], e["chapter"]])])
	m.debug_starts_dir = TEST_DIR


# ---------------- 도우미 ----------------

## 꺼 둔 동안 창이 떠 있으면 Esc로 닫음 (다음 F7 창과 안 겹치게)
func _click_popup_away() -> void:
	if m.popup.visible:
		Walk.key(self, KEY_ESCAPE)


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
