## v11 U29 처음 2시간 할 일 글 완료 기준 (docs/PROTOTYPE_V11.md "처음 2시간 할 일 다시 짜기 > U29"). 진짜 게임 화면(main.tscn).
## ① 새 할 일 8개 (box_first·map_open·upgrade_3·minigame_first·box_5·roll_10·junk_5·small_10) 이름·설명이 ko·en에 있음 (번역 키 그대로 안 보임),
##    손으로 하는 것(상자·지도·짐 싣기·작은 창)은 팀장 대사 ("팀장: " / "Manager: "), 한글 화면 글에 "큐브" 없음 (화면 말은 "세팅 돌리기"), en에 한글 없음.
##    json quests에 그 id가 있으면 (C20 뒤) 큰 운전 화면 "다음 할 일" 줄·물류센터 [퀘스트] 이름·설명이 그 글 (없으면 그 부분은 [보류])
## ② 할 일 "작은 창으로 10분": 작은 창인 동안만 진짜 초를 Quest.note_small로 (state.small_seconds). 큰 화면에서는 안 셈, 게임 배속과 상관없이 진짜 초.
##    small_10 차례면 10분 채웠을 때 할 일 끝 (보상)
## 출력: 기준마다 "[통과] …" / "[실패] …" / "[보류] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_quest_text.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_quest_text.json"
const TEST_SETTINGS := "user://test_quest_text_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const NEW_IDS := ["box_first", "map_open", "upgrade_3", "minigame_first", "box_5", "roll_10", "junk_5", "small_10"]
const MANAGER := ["box_first", "map_open", "minigame_first", "small_10"]   ## 팀장 대사로 쓴 것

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
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)
	m = await _launch()

	await _texts()
	_report("① 새 할 일 8개 이름·설명 ko·en, 손으로 하는 것은 팀장 대사, '큐브' 없음, en에 한글 없음 (json에 있으면 화면 줄도)")
	await _small()
	_report("② 작은 창인 동안만 진짜 초를 note_small (큰 화면은 안 셈, 배속과 상관없이)")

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
	return main


func _texts() -> void:
	var b = m.balance
	var in_json := []
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		for id: String in NEW_IDS:
			var name := Fmt.quest_name(id)
			var desc := Fmt.quest_desc(id)
			_check(name != "QUEST_" + id.to_upper() and desc != "QUEST_" + id.to_upper() + "_DESC" and name != "" and desc != "", "%s %s 글 없음 '%s' / '%s'" % [loc, id, name, desc])
			if loc == "ko":
				_check(not (name + desc).contains("큐브"), "ko %s에 '큐브' '%s %s'" % [id, name, desc])
				_check(desc.begins_with("팀장: ") == MANAGER.has(id), "ko %s 팀장 대사 %s '%s'" % [id, MANAGER.has(id), desc])
			else:
				_check(_hangul.search(name + desc) == null and desc.begins_with("Manager: ") == MANAGER.has(id), "en %s '%s' / '%s'" % [id, name, desc])
		print("    %s: %s" % [loc, NEW_IDS.map(func(id): return Fmt.quest_name(id))])
	TranslationServer.set_locale("ko")
	for i in b.quests.size():
		if NEW_IDS.has(String(b.quests[i]["id"])):
			in_json.append(i)
	if in_json.is_empty():
		print("[보류] ① 화면 줄 (다음 할 일·물류센터 [퀘스트]) — json quests에 새 할 일이 아직 없음 (C20). C20 뒤 다시")
		return
	await Walk.to_drive(self, m)
	for i: int in in_json:
		var id := String(b.quests[i]["id"])
		m.state.quest_index = i   # 준비: 그 할 일 차례
		await _frames(2)
		_check(m.town._quest_label.text.begins_with("다음 할 일: %s " % Fmt.quest_name(id)), "%s 다음 할 일 줄 '%s'" % [id, m.town._quest_label.text])


func _small() -> void:
	await Walk.to_small(self, m)
	Engine.time_scale = 5.0   # 배속이어도 진짜 초
	var s0: float = m.state.small_seconds
	var t0 := Time.get_ticks_usec()
	await _frames(90)
	var real := (Time.get_ticks_usec() - t0) / 1000000.0
	var got: float = m.state.small_seconds - s0
	# 화면 없는 실행은 프레임 시간이 거칠어 진짜 초의 0.5~2.5배 안이면 통과 (게임 시간이면 배속 5배라 5배 근처)
	_check(m.screen.mode == ScreenMode.Mode.SMALL and got >= real * 0.5 and got <= real * 2.5, "작은 창 진짜 %.3f초 동안 note_small %.3f초 (0.5~2.5배 밖)" % [real, got])
	var qi := Quest.index_of(m.balance, "small_10")
	if qi < 0:
		print("[보류] ② small_10 끝 — json quests에 없음")
	else:
		m.state.quest_index = qi   # 준비: small_10 차례, 10분에서 0.3초 모자람
		m.state.small_seconds = 600.0 - 0.3
		await _frames(2)
		_check(Quest.current(m.balance, m.state).get("id", "") == "small_10", "9분 59.7초인데 small_10이 끝남")
		await _frames(120)
		_check(m.state.quest_index == qi + 1, "작은 창 10분을 채웠는데 small_10이 안 끝남 (차례 %d → %d, %.1f초)" % [qi, m.state.quest_index, m.state.small_seconds])
	await Walk.to_drive(self, m)
	var b0: float = m.state.small_seconds
	await _frames(60)
	_check(m.is_full() and is_equal_approx(m.state.small_seconds, b0), "큰 화면인데 note_small이 늘어남 (%.3f → %.3f)" % [b0, m.state.small_seconds])
	Engine.time_scale = 1.0
	print("    작은 창 진짜 %.2f초 → note_small %.2f초 (배속 5)" % [real, got])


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
