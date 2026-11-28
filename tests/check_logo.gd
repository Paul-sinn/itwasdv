## v11 다듬기 6 U55 회사 로고 고르기 + 라이벌 돌려쓰기 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 6"). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## 내 로고 = GameState.logo (C31). 그림 = 그림 담당 A3 (art/style/logos/logo_NN.png 24칸·logo_NN_48.png 48칸)
## ① 그림 15 × (24칸, 48칸), 옛 번호 그림 64장은 art/inbox/logos_old (art/style에 없음)
## ② 라이벌 순서표: 내 로고 0~14 어느 것이든 시골 10·주택가 5·도시 8이 장 안에서 안 겹치고 내 것이 없음 (내 것을 뺀 14개만)
## ③ 새 게임: 큰 화면을 열면 "우리 회사 로고를 고르세요" (15칸 48칸 그림, [이걸로 시작]만, Esc로 안 닫힘) → 진짜 클릭 7번 → 미리보기 트럭에 7번 →
##    [이걸로 시작] → GameState.logo 7·저장·설정 파일 logo_picked, 다시 안 뜸, 운전 화면 우리 트럭 옆면 = 7번, 시골 라이벌 트럭 ≠ 7번.
##    시험 저장(logo_ask −1)이면 안 뜸 (다른 확인들이 그대로)
## ④ [설정] 회사 로고 줄 = 지금 로고 + [바꾸기] → 같은 창 ([이걸로 바꾸기]·[닫기]) → 3번 → 트럭·설정 줄 3번, [닫기]면 그대로
## ⑤ 사무실 [순위] (주택가·도시): 줄마다 로고, 내 줄 = 내 로고, 라이벌 = Logos.rival (안 겹침, 내 것 없음)
## ⑥ 다시 켜기: 로고 그대로, 고르는 창 안 뜸
## ⑦ en 글에 한글·키 없음, 고르는 창이 960×540·1440×810 캔버스 안
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_logo.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_logo.json"
const TEST_SETTINGS := "user://test_logo_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const SIZES := { "rural": 10, "suburb": 5, "downtown": 8 }

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
var _hangul := RegEx.create_from_string("[가-힣ㄱ-ㅎㅏ-ㅣ]")
var _big := BIG_SIZE


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	Save.delete_file(TEST_SAVE)

	_files()
	_report("① 로고 그림 15 × (24칸, 48칸), 옛 번호 그림 64장은 art/inbox/logos_old")
	_tables()
	_report("② 내 로고가 무엇이든 시골 10·주택가 5·도시 8 라이벌 로고가 장 안에서 안 겹치고 내 것이 없음")
	await _start(1)
	await _first()
	_report("③ 새 게임 큰 화면 → 고르는 창 ([이걸로 시작]만, Esc로 안 닫힘) → 7번 진짜 클릭·미리보기 → 시작 → GameState.logo·저장·다시 안 뜸·트럭 7번·시골 라이벌 ≠ 7, 시험 저장이면 안 뜸")
	await _settings()
	_report("④ [설정] 회사 로고 줄 = 지금 로고 + [바꾸기] → [이걸로 바꾸기] 3번 → 트럭·설정 줄 3번, [닫기]면 그대로")
	await _rank()
	_report("⑤ 사무실 [순위] 주택가·도시: 줄마다 로고, 내 줄 = 내 로고, 라이벌 로고 안 겹침·내 것 없음")
	await _restart()
	_report("⑥ 다시 켜기: 로고 3번 그대로, 고르는 창 안 뜸")
	await _en_fit()
	_report("⑦ en 고르는 창 글에 한글·키 없음, 창이 960×540·1440×810 캔버스 안")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 게임 켜기 (ask = main.logo_ask)
func _start(ask: int) -> void:
	Engine.time_scale = 1.0
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.logo_ask = ask
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else _big)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0


# ---------------- ① ----------------

func _files() -> void:
	var bad := []
	for n in GameState.LOGO_COUNT:
		for big: bool in [false, true]:
			var p := Logos.path(n, big)
			var t: Texture2D = load(p) as Texture2D if ResourceLoader.exists(p) else null
			var want := 48 if big else 24
			if t == null or t.get_width() != want or t.get_height() != want:
				bad.append(p)
	var old_left := []
	for i in 64:
		if FileAccess.file_exists("res://art/style/logos/%d.png" % i):
			old_left.append(i)
	var moved := DirAccess.get_files_at("res://art/inbox/logos_old").size()
	_check(bad.is_empty() and old_left.is_empty() and moved >= 64 and Logos.path(GameState.LOGO_COUNT) == "" and Logos.path(-1) == "",
			"없거나 크기가 틀린 그림 %s, art/style에 남은 옛 그림 %s, inbox로 옮긴 것 %d" % [bad, old_left, moved])


# ---------------- ② ----------------

func _tables() -> void:
	var bad := []
	for mine in GameState.LOGO_COUNT:
		for ch: String in SIZES:
			var list := Logos.of_chapter(ch, mine)
			var uniq := {}
			for n in list:
				uniq[n] = true
			if list.size() != SIZES[ch] or uniq.size() != list.size() or list.has(mine) or list.any(func(n): return n < 0 or n >= GameState.LOGO_COUNT):
				bad.append("%s 내 것 %d → %s" % [ch, mine, list])
			if not Feel.RIVAL_LOGOS[ch].has(mine) and list != Array(Feel.RIVAL_LOGOS[ch]):
				bad.append("%s 내 것 %d이 표에 없는데 바뀜 %s" % [ch, mine, list])
	_check(bad.is_empty(), "순서표 %s" % [bad.slice(0, 4)])
	print("    표: 시골 %s / 주택가 %s / 도시 %s" % [Feel.RIVAL_LOGOS["rural"], Feel.RIVAL_LOGOS["suburb"], Feel.RIVAL_LOGOS["downtown"]])


# ---------------- ③ ----------------

func _first() -> void:
	var d = m.logo_dialog
	_check(not d.visible, "작은 창인데 고르는 창이 뜸")
	await Walk.to_drive(self, m)
	await _frames(3)
	var icons: int = d.buttons.filter(func(b): return b.icon != null and b.icon.get_width() == 48).size()
	_check(d.is_visible_in_tree() and d.first and d._title.text == "우리 회사 로고를 고르세요" and d.ok_button.text == "이걸로 시작" and not d.close_button.visible
			and d.buttons.size() == GameState.LOGO_COUNT and icons == GameState.LOGO_COUNT and m.canvas_rect.encloses(d.get_global_rect()),
			"새 게임 큰 화면: 창 %s 처음 %s 제목 '%s' 버튼 '%s' 닫기 %s 로고 칸 %d (48칸 그림 %d) 자리 %s" % [
			d.is_visible_in_tree(), d.first, d._title.text, d.ok_button.text, d.close_button.visible, d.buttons.size(), icons, d.get_global_rect()])
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(d.is_visible_in_tree() and m.is_full(), "Esc로 처음 고르는 창이 닫힘 (또는 작은 창으로)")
	await _click_held(d.buttons[7].get_global_rect().get_center())
	await _frames(2)
	var pv: Dictionary = d.preview_shown
	_check(d.choice == 7 and d.buttons[7].button_pressed and d.buttons.filter(func(x): return x.button_pressed).size() == 1 and pv.get("logo", "") == Logos.path(7) and pv.get("truck", false)
			and d.preview.get_global_rect().encloses(pv["at"]) and m.state.logo == 0,
			"7번 클릭: 고름 %d 눌림 %s 미리보기 %s (아직 저장 전 logo %d)" % [d.choice, d.buttons[7].button_pressed, pv, m.state.logo])
	await _click_held(d.ok_button.get_global_rect().get_center())
	await _frames(3)
	var saved: Dictionary = Save.read_file(TEST_SAVE, m.balance)
	var st = saved.get("state")
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	_check(not d.visible and m.state.logo == 7 and st != null and st.logo == 7 and cfg.get_value("first_run", "logo_picked", false) == true and m.logo_picked,
			"[이걸로 시작]: 창 %s logo %d 저장 %s 설정 파일 %s" % [d.visible, m.state.logo, st.logo if st != null else null, cfg.get_value("first_run", "logo_picked", null)])
	await _frames(5)
	_check(not d.visible, "고른 뒤에 또 뜸")
	# 운전 화면: 우리 트럭 옆면 = 7번, 시골 라이벌 트럭 ≠ 7번
	var side = m.town.side
	if side:
		await _frames(2)
		var mine: Array = side.logos_shown.filter(func(l): return l[0] == -1 and side.truck_drawn.encloses(l[1]))
		_check(mine.size() == 1 and mine[0][2] == Logos.path(7), "트럭 옆면 로고 %s (기대 %s)" % [mine, Logos.path(7)])
		side.passer = {}
		side.spawn_passer("rival_truck")
		side.passer["x"] = 200.0
		await _frames(2)
		var rival: Array = side.logos_shown.filter(func(l): return l[0] == Feel.SIDE_RIVAL)
		var want_rival := Logos.path(Logos.rival("rural", Feel.SIDE_RIVAL, 7))
		_check(not rival.is_empty() and rival[0][2] == want_rival and want_rival != Logos.path(7), "시골 라이벌 트럭 로고 %s (기대 %s, 내 것 %s)" % [rival, want_rival, Logos.path(7)])
		side.passer = {}
	# 시험 저장이면 안 뜸 (logo_ask −1: 진짜 저장일 때만)
	var keep: bool = m.logo_picked
	m.logo_picked = false
	m.logo_ask = -1
	_check(not m._logo_wanted(), "시험 저장(logo_ask −1)인데 고르는 창을 띄우려 함")
	m.logo_ask = 1
	m.logo_picked = keep


# ---------------- ④ ----------------

func _settings() -> void:
	var d = m.logo_dialog
	var st = m.settings
	m.open_settings()
	await _frames(3)
	_check(st.is_visible_in_tree() and st.logo_icon.texture != null and st.logo_icon.texture.resource_path == Logos.path(7) and st.logo_button.text == "바꾸기",
			"[설정] 회사 로고 줄: 그림 %s 버튼 '%s'" % [st.logo_icon.texture.resource_path if st.logo_icon.texture else null, st.logo_button.text])
	await _click_held(st.logo_button.get_global_rect().get_center())
	await _frames(3)
	_check(d.is_visible_in_tree() and not d.first and d.ok_button.text == "이걸로 바꾸기" and d.close_button.is_visible_in_tree() and d.choice == 7 and d.buttons[7].button_pressed
			and d.buttons.filter(func(x): return x.button_pressed).size() == 1,
			"[바꾸기] → 창 %s 처음 %s 버튼 '%s' 닫기 %s 고름 %d" % [d.is_visible_in_tree(), d.first, d.ok_button.text, d.close_button.visible, d.choice])
	await _click_held(d.buttons[3].get_global_rect().get_center())
	await _click_held(d.ok_button.get_global_rect().get_center())
	await _frames(3)
	_check(not d.visible and m.state.logo == 3 and st.logo_icon.texture != null and st.logo_icon.texture.resource_path == Logos.path(3),
			"3번으로 바꿈: 창 %s logo %d 설정 줄 %s" % [d.visible, m.state.logo, st.logo_icon.texture.resource_path if st.logo_icon.texture else null])
	# [닫기]면 그대로
	await _click_held(st.logo_button.get_global_rect().get_center())
	await _click_held(d.buttons[11].get_global_rect().get_center())
	await _click_held(d.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not d.visible and m.state.logo == 3, "[닫기] 뒤 logo %d (그대로 3이어야)" % m.state.logo)
	m.settings.visible = false
	await _frames(2)
	var side = m.town.side
	if side:
		var mine: Array = side.logos_shown.filter(func(l): return l[0] == -1 and side.truck_drawn.encloses(l[1]))
		_check(mine.size() == 1 and mine[0][2] == Logos.path(3), "바꾼 뒤 트럭 옆면 로고 %s" % [mine])


# ---------------- ⑤ ----------------

func _rank() -> void:
	var s = m.state
	var b = m.balance
	for stage: int in [GameState.AGENCY, GameState.AGENCY + 1]:
		s.company_stage = stage   # 준비: 장 (주택가 · 도시)
		await _frames(2)
		await Walk.open_tab(self, m, "office", "rank")
		await _frames(3)
		var o = m.panel.office
		var ch: String = Company.chapter_id(b, s)
		var rank: int = Company.rank(b, s)
		var shown := []
		var bad := []
		for row in o.rank_rows.size():
			if not o.rank_rows[row].is_visible_in_tree():
				continue
			var icon: TextureRect = o.rank_logos[row]
			var p: String = icon.texture.resource_path if icon.texture != null else ""
			shown.append(p)
			if not icon.is_visible_in_tree() or icon.get_global_rect().end.x > o.rank_rows[row].get_global_rect().position.x + 1.0:
				bad.append("줄 %d 로고 자리 %s" % [row, icon.get_global_rect()])
			if row == rank - 1 and p != Logos.path(3):
				bad.append("내 줄 %d 로고 %s" % [row, p])
		var rivals := shown.duplicate()
		if rank >= 1 and rank <= rivals.size():
			rivals.remove_at(rank - 1)
		var uniq := {}
		for p in rivals:
			uniq[p] = true
		var want := Logos.of_chapter(ch, 3).map(func(n): return Logos.path(n))
		_check(bad.is_empty() and shown.size() == SIZES[ch] + 1 and uniq.size() == rivals.size() and not rivals.has(Logos.path(3)) and not rivals.has("")
				and rivals.all(func(p): return want.has(p)),
				"%s 순위 (내 자리 %d): 로고 %s, 문제 %s" % [ch, rank, shown.map(func(p): return p.get_file()), bad])
		print("    %s 순위 로고 (내 자리 %d): %s" % [ch, rank, shown.map(func(p): return p.get_file())])
	s.company_stage = GameState.SOLO
	await _frames(2)
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		Walk.click(self, m.back_button.get_global_rect().get_center())
		await _frames(2)


# ---------------- ⑥ ----------------

func _restart() -> void:
	m._save()
	root.remove_child(m)
	m.queue_free()
	await _frames(2)
	await _start(1)
	_check(m.state.logo == 3 and m.logo_picked, "다시 켠 뒤 logo %d 골랐음 %s" % [m.state.logo, m.logo_picked])
	await Walk.to_drive(self, m)
	await _frames(3)
	_check(not m.logo_dialog.visible, "다시 켠 큰 화면에 고르는 창이 또 뜸")


# ---------------- ⑦ ----------------

func _en_fit() -> void:
	var d = m.logo_dialog
	var bad := []
	for loc in ["en", "ko"]:
		TranslationServer.set_locale(loc)
		for size: Vector2i in [Vector2i(960, 540), Vector2i(1440, 810)]:
			_big = size
			root.size = size
			await _frames(3)
			d.open(m.state.logo, true)
			m._fit(d)
			await _frames(3)
			var r: Rect2 = d.get_global_rect()
			if not m.canvas_rect.encloses(r):
				bad.append("%s %s 창 %s 캔버스 %s" % [loc, size, r, m.canvas_rect])
			if loc == "en":
				for t: String in [d._title.text, d._sub.text, d.ok_button.text, m.settings.logo_button.text]:
					if _hangul.search(t) != null or t.contains("LOGO_") or t.contains("SETTINGS_"):
						bad.append("en '%s'" % t)
			print("    %s %s 고르는 창 %s" % [loc, size, r.size])
			d.visible = false
	m.logo_picked = true
	_check(bad.is_empty(), "%s" % [bad])
	_big = BIG_SIZE
	root.size = BIG_SIZE


# ---------------- 도구 ----------------

func _click_held(pos: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = pos
	mm.global_position = pos
	root.push_input(mm)
	await _frames(2)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev)
		await _frames(3)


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
