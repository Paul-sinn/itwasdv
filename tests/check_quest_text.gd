## v11 U29 처음 2시간 할 일 글 완료 기준 (docs/PROTOTYPE_V11.md "처음 2시간 할 일 다시 짜기 > U29"). 진짜 게임 화면(main.tscn).
## ① 새 할 일 8개 (box_first·map_open·upgrade_3·minigame_first·box_5·roll_10·junk_5·small_10) 이름·설명이 ko·en에 있음 (번역 키 그대로 안 보임),
##    손으로 하는 것(상자·지도·짐 싣기·작은 창)은 팀장 대사 ("팀장: " / "Manager: "), 한글 화면 글에 "큐브" 없음 (화면 말은 "세팅 돌리기"), en에 한글 없음.
##    json quests에 그 id가 있으면 (C20 뒤) 큰 운전 화면 "다음 할 일" 줄·물류센터 [퀘스트] 이름·설명이 그 글 (없으면 그 부분은 [보류])
## ② 할 일 "작은 창으로 10분": 작은 창인 동안만 진짜 초를 Quest.note_small로 (state.small_seconds). 큰 화면에서는 안 셈, 게임 배속과 상관없이 진짜 초.
##    small_10 차례면 10분 채웠을 때 할 일 끝 (보상). 튜토리얼 마지막이라 그 할 일 알림에 축하 한 줄 "튜토리얼 끝! …" (한 번),
##    json 업적 tutorial_done이 small_10이면 랩핑 알림 (아니면 [보류], C20 고침 전)
## ③ C20 고침 튜토리얼 (Quest.tutorial_progress, 계산 전 임시 TutorialTemp): 튜토리얼 동안 큰 운전 화면 할 일 줄 = "튜토리얼 N/10 · 다음 할 일: 이름 n/m"
##    (첫 배송 뒤 1/10, small_10 차례 9/10), 끝난 뒤는 "다음 할 일: …"만, en "Tutorial N/10 · Next: …", 축하는 다른 할 일이 끝나도 다시 안 뜸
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
const TutorialTemp = preload("res://scripts/ui/tutorial_temp.gd")   ## main이 부르는 자리 (C20 고침이 오면 Quest.tutorial_progress)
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
	_report("② 작은 창인 동안만 진짜 초를 note_small (큰 화면은 안 셈, 배속과 상관없이), small_10 끝 = 튜토리얼 끝 축하 한 줄")
	await _tutorial()
	_report("③ 튜토리얼 동안 할 일 줄 '튜토리얼 N/10 · 다음 할 일: …', 끝난 뒤는 없음, en, 축하는 한 번만")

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
		_check(m.town._quest_label.text.contains("다음 할 일: %s " % Fmt.quest_name(id)), "%s 다음 할 일 줄 '%s'" % [id, m.town._quest_label.text])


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
		# 튜토리얼 끝 축하: small_10 알림에 한 줄 (작은 창은 글자 없이 notices_shown 차례로)
		var head := "할 일 끝! %s  +" % Fmt.quest_name("small_10")
		var shown := await _until(func(): return m.town.notices_shown.any(func(t): return String(t).begins_with(head)), 8.0)
		var notes: Array = m.town.notices_shown.filter(func(t): return String(t).begins_with(head))
		_check(shown and notes.size() == 1 and String(notes[0]).split("\n")[1] == "튜토리얼 끝! 이제 혼자서도 척척이네" and m.tutorial_seen,
				"튜토리얼 끝 알림 %s (축하 %s)" % [notes, m.tutorial_seen])
		var ach: Array = m.balance.achievements.filter(func(a): return a["id"] == "tutorial_done")
		if ach.is_empty() or String(ach[0].get("quest", "")) != "small_10":
			print("[보류] ② 튜토리얼 끝 랩핑 — json 업적 tutorial_done이 아직 '%s' (C20 고침에서 small_10으로)" % (ach[0].get("quest", "") if not ach.is_empty() else "없음"))
		else:
			var wrap_line := "랩핑 '%s' 받음" % tr("WRAP_ROOKIE")
			_check(await _until(func(): return m.town.notices_shown.any(func(t): return String(t).contains(wrap_line)), 8.0), "튜토리얼 끝 랩핑 알림 '%s' 없음 %s" % [wrap_line, m.town.notices_shown])
		print("    튜토리얼 끝 알림: %s" % [notes.map(func(t): return String(t).replace("\n", " / "))])
	await Walk.to_drive(self, m)
	var b0: float = m.state.small_seconds
	await _frames(60)
	_check(m.is_full() and is_equal_approx(m.state.small_seconds, b0), "큰 화면인데 note_small이 늘어남 (%.3f → %.3f)" % [b0, m.state.small_seconds])
	Engine.time_scale = 1.0
	print("    작은 창 진짜 %.2f초 → note_small %.2f초 (배속 5)" % [real, got])


## ③ 튜토리얼 줄 (②에서 튜토리얼을 끝낸 뒤: 차례를 앞으로 돌려 줄만 봄)
func _tutorial() -> void:
	var b = m.balance
	var town = m.town
	await Walk.to_drive(self, m)
	m.state.small_seconds = 0.0   # 준비: ②에서 채운 10분을 비움 (small_10 차례로 돌려도 바로 안 끝나게)
	for step: Array in [["parcels_20", 1], ["small_10", 9]]:
		m.state.quest_index = Quest.index_of(b, step[0])   # 준비: 그 할 일 차례
		await _frames(2)
		var tp := TutorialTemp.tutorial_progress(m.state, b)
		var want := "튜토리얼 %d/10 · 다음 할 일: %s " % [step[1], Fmt.quest_name(step[0])]
		_check(tp["done"] == step[1] and tp["total"] == 10 and town._quest_label.text.begins_with(want), "%s 차례 줄 '%s' (기대 '%s…', 진행 %s)" % [step[0], town._quest_label.text, want, tp])
		if step[0] == "parcels_20":
			TranslationServer.set_locale("en")
			await _frames(2)
			_check(town._quest_label.text.begins_with("Tutorial 1/10 · Next: ") and _hangul.search(town._quest_label.text) == null, "en 줄 '%s'" % town._quest_label.text)
			TranslationServer.set_locale("ko")
			await _frames(2)
		print("    %s 차례: '%s'" % [step[0], town._quest_label.text])
	m.state.quest_index = Quest.index_of(b, "small_10") + 1
	await _frames(2)
	var after: String = town._quest_label.text
	_check(after.begins_with("다음 할 일: ") and not after.contains("튜토리얼"), "튜토리얼 뒤 줄 '%s'" % after)
	# 축하는 한 번만: 다른 할 일이 끝나도 축하 줄 없음 (알림만 만들어 넣음)
	var id := String(Quest.current(b, m.state)["id"])
	m.state.add_event({ "type": "quest_done", "id": id, "xp": 0, "money": 0 })
	var head := "할 일 끝! %s  +" % Fmt.quest_name(id)
	var shown := await _until(func(): return town.notices_shown.any(func(t): return String(t).begins_with(head)), 20.0)
	var again: Array = town.notices_shown.filter(func(t): return String(t).begins_with(head) and String(t).contains("튜토리얼"))
	_check(shown and again.is_empty(), "튜토리얼 뒤 할 일 알림에 축하가 또 붙음 %s (뜸 %s)" % [again, shown])
	print("    튜토리얼 뒤: '%s'" % after)


func _until(cond: Callable, seconds: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < seconds * 1000.0:
		if cond.call():
			return true
		await process_frame
	return cond.call()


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
