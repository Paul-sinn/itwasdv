## v11 U88 처음 안내 글 자리 + 장거리 맵 디버그 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 21 / U88"). 진짜 게임 화면(main.tscn)에 진짜 키.
## ① 큰 운전 화면 "튜토리얼 · 다음 할 일" 줄 = 오른쪽 위 전화 아이콘 바로 아래 (아이콘 줄 오른쪽 끝에 맞춤), 전화 아이콘이 없어도 같은 자리,
##    캔버스 안·위쪽 절반, 어두운 받침 (알림 줄과 같은 판). 작은 창은 예전처럼 숨김
## ② 안 겹침: 여러 줄 알림·×배 팝업·순위 오름 큰 글 ("1위 달성!" + 보너스)이 한꺼번에 떠도 아이콘·알림·팝업·큰 글과 안 겹침 (ko·en, 960×540·1920×1080)
## ③ F8 장거리 맵: 조건 없이 (내 트럭 +0) 누를 때마다 json long_job.jobs 차례 (고속도로 → 해안 → 사막 → 설산 → 처음), 바로 장거리 바퀴 (싣기도 넘겨 달리는 중) + 옆 화면 그림이 바로 그 맵 (앞에 깔린 조각 안 기다림),
##    의뢰 값은 진짜 LongJob.accept와 같음 (시간·배수), 디버그 줄에 F8·F9
## ④ F9 장거리 끝: +10 전 = 실패 알림 (의뢰 시계가 안 감), +10 이상 = 완료 알림·끝낸 수 +1, 둘 다 바로 주 노선 (달리는 중). 의뢰가 없으면 "의뢰 중이 아님"
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_quest_line.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_quest_line.json"
const TEST_SETTINGS := "user://test_quest_line_settings.cfg"
const SIZES := [Vector2i(960, 540), Vector2i(1920, 1080)]
const NOTICE := "할 일 끝! 첫 배송 +$10 · 경험치 +200\nLv.2! 포인트 +1\n업적 달성: 첫 배달"   ## 알림 줄 세 줄 (아이콘 왼쪽에서 아래로 길어짐)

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
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(960, 540))
	m.state.rush_enabled = false
	await _frames(3)
	await _spot()
	_report("① 다음 할 일 줄 = 오른쪽 위 전화 아이콘 바로 아래 (아이콘 없어도 같은 자리), 캔버스 안, 어두운 받침, 작은 창은 숨김")
	await _apart()
	_report("② 여러 줄 알림·×배 팝업·순위 오름 큰 글이 한꺼번에 떠도 안 겹침 (ko·en, 960×540·1920×1080)")
	await _f8()
	_report("③ F8 장거리 맵: +0에서도 누를 때마다 json 차례 맵, 바로 장거리 바퀴·옆 화면 그 맵, 의뢰 값 = LongJob.accept, 디버그 줄에 F8·F9")
	await _f9()
	_report("④ F9 장거리 끝: +10 전 = 실패, +10 이상 = 완료 (끝낸 수 +1), 둘 다 바로 주 노선, 의뢰가 없으면 '의뢰 중이 아님'")
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _spot() -> void:
	await Walk.to_drive(self, m)
	var town = m.town
	var q: Label = town._quest_label
	var no_phone: Rect2 = q.get_global_rect()
	var phone_before: bool = town.rush_button.is_visible_in_tree()
	m.phone_seen = true   # 첫 전화 뒤처럼 전화 아이콘이 늘 보이게
	await _real(1.0)   # 처음 보일 때 한 번 톡 (커졌다 돌아옴)이 끝난 뒤
	var r: Rect2 = q.get_global_rect()
	var ph: Rect2 = town.rush_button.get_global_rect()
	var gap: float = Feel.TOWN_ICON_GAP * town.text_scale
	var box: StyleBox = q.get_theme_stylebox("normal")
	var dark: bool = box is StyleBoxFlat and (box as StyleBoxFlat).bg_color.a >= 0.6 and (box as StyleBoxFlat).bg_color.v < 0.2
	print("    줄 '%s' %s (전화 아이콘 없을 때 %s), 전화 아이콘 %s" % [q.text, r, no_phone, ph])
	_check(q.is_visible_in_tree() and q.text.begins_with("튜토리얼") and not phone_before and town.rush_button.is_visible_in_tree()
			and r.position.y >= ph.end.y - 0.5 and r.position.y <= ph.end.y + gap + 1.0 and absf(r.end.x - ph.end.x) <= 1.0
			and no_phone.position.is_equal_approx(r.position) and m.canvas_rect.encloses(r) and r.end.y < m.canvas_rect.get_center().y,
			"줄 %s 보임 %s, 전화 아이콘 %s (전엔 %s), 아이콘 없을 때 %s" % [r, q.is_visible_in_tree(), ph, phone_before, no_phone])
	_check(dark, "받침 %s" % [box])
	m.screen.enter_small()
	await _frames(4)
	_check(not q.is_visible_in_tree(), "작은 창에서 보임 %s" % q.is_visible_in_tree())
	m.screen.enter_full()
	await _frames(3)


func _apart() -> void:
	var town = m.town
	var s = m.state
	for loc: String in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		for size: Vector2i in SIZES:
			root.size = size
			await Walk.to_drive(self, m)
			await _real(Feel.TIER_SECONDS + 0.1)   # 앞 큰 글·팝업이 사라진 뒤
			town._notice_queue.clear()
			town.notify(NOTICE, true)
			s.truck(0).star += 1   # ×배 팝업 (main._watch_power)
			town.show_rank_up(1, 400000000)
			await _real(0.5)   # 알림이 다 나타남
			var q: Rect2 = town._quest_label.get_global_rect()
			var others := { "알림": town._notice, "×배": town.mult_pop, "시간당": town.hourly_pop, "큰 글": town.tier_label, "보너스": town.tier_sub,
					"전화": town.rush_button, "상자": town.box_button, "편지": town.letter_button }
			var hit := []
			var seen := []
			for k: String in others:
				var c: Control = others[k]
				if c.is_visible_in_tree():
					seen.append(k)
					if q.intersects(c.get_global_rect()):
						hit.append("%s %s" % [k, c.get_global_rect()])
			print("    %s %s: 줄 %s, 보인 것 %s, 알림 %s" % [loc, size, q, seen, town._notice.get_global_rect()])
			_check(hit.is_empty() and m.canvas_rect.encloses(q) and seen.has("알림") and seen.has("×배") and seen.has("큰 글"),
					"%s %s: 줄 %s 겹침 %s (보인 것 %s)" % [loc, size, q, hit, seen])
	TranslationServer.set_locale("ko")
	root.size = Vector2i(960, 540)
	await _frames(3)


func _f8() -> void:
	var s = m.state
	var b = m.balance
	await Walk.to_drive(self, m)
	await _frames(2)
	s.truck(0).star = 0
	var ids: Array = b.long_jobs.map(func(j): return j["id"])
	var bad := []
	for k in ids.size() + 1:
		var id: String = ids[k % ids.size()]
		var job: Dictionary = b.long_jobs[k % ids.size()]
		Walk.key(self, KEY_F8)
		await _frames(3)
		var side = m.town.side
		var want: String = Feel.SIDE_LONG_JOBS[id]
		var ok: bool = LongJob.active(s) and LongJob.job_id(s) == id and Trip.route_id(s, 0, b) == "long" and side.route_now == want and side.segs.all(func(sg): return sg[1] == want) and Trip.phase(b, s, 0) != "load" \
				and is_equal_approx(LongJob.left_seconds(s, b), Array(job["hours"]).min() * 3600.0) and is_equal_approx(s.long_mult, job["mult"]) \
				and m._last_cheat == tr("CHEAT_LONG") % Fmt.job_name(id)
		print("    F8 %d: 의뢰 %s 노선 %s 옆 화면 %s (%s) 남은 %.0f초 ×%s '%s'" % [k + 1, LongJob.job_id(s), Trip.route_id(s, 0, b), side.route_now, Trip.phase(b, s, 0),
				LongJob.left_seconds(s, b), s.long_mult, m._last_cheat])
		if not ok:
			bad.append("%d번째 %s (기대 %s / %s)" % [k + 1, LongJob.job_id(s), id, want])
	var line: String = m._debug_label.text
	_check(bad.is_empty(), "%s" % [bad])
	_check(m._debug_label.is_visible_in_tree() and line.contains("F8 장거리 맵") and line.contains("F9 장거리 끝"), "디버그 줄 '%s'" % line)


func _f9() -> void:
	var s = m.state
	var b = m.balance
	var main_route: String = b.chapters[s.company_stage]["route"]
	var long_maps: Array = Feel.SIDE_LONG_JOBS.values()
	# +10 전: 실패
	var n0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	Walk.key(self, KEY_F9)
	await _frames(3)
	var notes: Array = (Array(m.town.notices_shown) + m.town._notice_queue).slice(n0)
	var fail_ok: bool = not LongJob.active(s) and Trip.route_id(s, 0, b) == main_route and not long_maps.has(m.town.side.route_now) and m.town.side.segs.all(func(sg): return not long_maps.has(sg[1])) and Trip.phase(b, s, 0) != "load" \
			and notes.any(func(t): return t.begins_with("장거리 의뢰 실패")) and m._last_cheat == tr("CHEAT_LONG_FAIL")
	print("    F9 (+0): 노선 %s 옆 화면 %s 알림 %s '%s'" % [Trip.route_id(s, 0, b), m.town.side.route_now, notes, m._last_cheat])
	_check(fail_ok, "+0 끝: 의뢰 %s 노선 %s (기대 %s) 옆 화면 %s 알림 %s '%s'" % [LongJob.active(s), Trip.route_id(s, 0, b), main_route, m.town.side.route_now, notes, m._last_cheat])
	Walk.key(self, KEY_F9)
	await _frames(2)
	_check(m._last_cheat == tr("CHEAT_LONG_NONE"), "의뢰 없이 F9 '%s'" % m._last_cheat)
	# +10 이상: 완료
	s.truck(0).star = b.routes["long"]["unlock_star"]
	await _frames(2)
	Walk.key(self, KEY_F8)
	await _real(1.0)
	var done0: int = s.long_jobs
	n0 = m.town.notices_shown.size() + m.town._notice_queue.size()
	Walk.key(self, KEY_F9)
	await _frames(3)
	notes = (Array(m.town.notices_shown) + m.town._notice_queue).slice(n0)
	print("    F9 (+%d): 끝낸 수 %d → %d 노선 %s 알림 %s '%s'" % [s.truck(0).star, done0, s.long_jobs, Trip.route_id(s, 0, b), notes, m._last_cheat])
	_check(not LongJob.active(s) and s.long_jobs == done0 + 1 and Trip.route_id(s, 0, b) == main_route and not long_maps.has(m.town.side.route_now)
			and notes.any(func(t): return t.begins_with("장거리 의뢰 완료")) and m._last_cheat == tr("CHEAT_LONG_END"),
			"+10 끝: 의뢰 %s 끝낸 수 %d → %d 노선 %s 알림 %s '%s'" % [LongJob.active(s), done0, s.long_jobs, Trip.route_id(s, 0, b), notes, m._last_cheat])


func _real(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout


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
		for w in _now:
			print("      - " + w)
	_now.clear()
