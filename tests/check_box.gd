## v11 U27 택배 보관함 완료 기준 (docs/PROTOTYPE_V11.md "택배 보관함 > U27"), U30 인벤토리 10×10 (같은 문서 "택배 보관함 = 인벤토리 10×10 > U30").
## 진짜 게임 화면(main.tscn)에 진짜 클릭 (칸은 진짜 마우스 누름·움직임).
## 상자·분실물이 들어오게 하는 것(배송 1건마다 Box.tick_parcel을 여러 번 = 준비. 첫 상자는 배송 box_first.parcels건 뒤라 그 수를 채움)만 준비,
## 열기·다 열기·자동 열기·분실물·[돌리기]는 진짜 클릭.
## ① 보관함 아이콘: 큰 운전 화면·마을엔 늘 (0개면 수 없음), 작은 창엔 상자가 있을 때만. 아이콘 → 큰 화면 가운데 보관함 창
##    "택배 보관함" / "상자 0개 · 돌리기 무료권 0장" / U30 인벤토리: 묶음 줄 3칸 (무료권·스페어·명장 호출권 0) + 상자 칸 10×10 (빈 칸, 칸 한 변 캔버스 약 10~20칸) /
##    "보관함이 비었어요" / [한 번에 다 열기] 꺼짐 / [자동 열기: 꺼짐] / [닫기], 2·3·5배 캔버스 안 (칸 100개 다), Esc로 닫힘
## ② 물류센터 [보관함] 탭 = 같은 칸 (머리 줄·인벤토리·버튼, 칸이 메뉴 판 안)
## ③ 여는 연출 (show_opened, 진짜 프레임): 칸 위 가운데에 흔들림 → 뚜껑 → 열림, 내용 줄이 그 뒤 하나씩 (움직임 줄이기면 흔들림 없이 뚜껑부터)
##    → 잠깐 뒤 칸 위 상자가 닫히고 내용이 묶음 칸으로 날아감 (U30)
## ④ 내용 줄 글 (main.box_lines): 돈·무료권·스페어·도감·랩핑·명장 호출권, 다 열기는 돈·무료권·스페어·호출권을 합친 한 줄씩
## ⑤ 상자가 들어오면 알림 "…상자가 들어왔어요" + 아이콘 수·색 점 (황금 > 파랑)·커졌다 돌아옴, 작은 창에도 아이콘
## ⑥ U30 인벤토리 칸 = Box.list 차례, 칸에 마우스를 올리면 이름·설명 줄, 묶음 칸을 누르면 쓰는 곳 안내 (수 그대로) /
##    상자 칸 클릭 → Box.open_at → 칸 −1·그 종류 −1, 내용 줄 = box_lines(결과), 저장 / [한 번에 다 열기] → 0개, "상자 N개를 열었어요" / [자동 열기] → Box.auto_open·저장,
##    켠 동안 들어온 상자는 바로 열려 알림 "보관함 자동 열기: …" (보관함 0개)
## ⑦ 분실물: 알림, 보관함 창 분실물 칸 (U30: 머리 줄 묶음 뒤, 상자 100개가 차도 칸이 있게, 올리면 안내) → 묻는 창 [돌려주기] → 돈·경험치 알림 / 다음 분실물 [가지기] → 도감 알림
## ⑧ 꺼 둔 동안 상자 (Box.apply_offline) → 돌아왔을 때 요약 "택배 보관함에 상자 N개 (황금 N · 파란 테이프 N)"
## ⑨ ko·en 보관함 창·탭·내용 줄에 한글·키 없음 (en)
## ⑩ 돌리기 무료권이 있으면 튜닝숍 비용 줄 "돌리기 무료권 1장 사용 (남은 N장)" (Setting.try_roll이 무료권 먼저), [돌리기] 진짜 클릭 → 무료권 −1·돈 그대로
## ⑪ U31 [도감] 탭 (보관함 창·물류센터 탭 같은 칸): [보관함]/[도감] 진짜 클릭, 5×4 = Box.book 20개 차례,
##    보너스 줄 "지금 보너스: 상자 +N% · 황금 +N%", 세트 3줄 "모두 별 N개 → 보상 (n/20)", 칸에 올리면 모은 것 "이름 · N개 · 다음 단계 M개" /
##    안 모은 것 "??? · 아직 없어요", 2·3·5배 캔버스 안, 상자에서 물건이 나오면 "도감 +1" (v11 U60 머리 글 자리, 다른 글과 안 겹침·머리 글은 그동안 숨김), 단계·세트 알림 글 (알림은 만들어 넣음)
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_box.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")

const MAIN_SCENE := "res://scenes/main.tscn"
const Box = preload("res://scripts/core/box.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_box.json"
const TEST_SETTINGS := "user://test_box_settings.cfg"
const BIG_SIZE := Vector2i(1440, 810)
const SIZES := { 2: Vector2i(960, 540), 3: Vector2i(1440, 810), 5: Vector2i(2400, 1350) }
const FILL_PARCELS := 4000   ## 준비: 상자·분실물이 들어올 때까지 Box.tick_parcel을 부르는 최대 수 (갈색 10분 1개 꼴 = 배송 수십 건)

var m: Node
var checks := 0
var fails := 0
var en_texts := []
var _log0 := 0    ## 준비(_fill) 전 알림 수 (⑤)
var _pops0 := 0   ## 준비 전 보관함 아이콘 커짐 수 (⑤)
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

	await _icon_dialog()
	_report("① 보관함 아이콘 (큰 화면 늘·작은 창은 상자 있을 때만) → 보관함 창: 제목·머리 줄·인벤토리 (묶음 3칸 + 10×10)·비었어요·[다 열기] 꺼짐·[자동 열기]·[닫기], 2·3·5배 캔버스 안, Esc")
	m.state.boxes_opened = 0
	await _depot_tab()
	_report("② 물류센터 [보관함] 탭 = 같은 칸 (머리 줄·인벤토리·버튼, 메뉴 판 안)")
	await _animation()
	_report("③ 여는 연출: 칸 위 흔들림 → 뚜껑 → 열림 → 내용 줄 하나씩 (움직임 줄이기면 뚜껑부터) → 묶음 칸으로 날아감")
	_lines()
	_report("④ 내용 줄 글: 돈·무료권·스페어·도감·랩핑·명장 호출권, 다 열기는 같은 것 합침")
	_check(await _fill(), "Box.tick_parcel %d번 뒤에도 상자가 안 들어옴" % FILL_PARCELS)
	await _arrive()
	_report("⑤ 새 상자 알림·아이콘 수·색 점 (황금 > 파랑)·커졌다 돌아옴, 작은 창 아이콘")
	await _open()
	_report("⑥ 인벤토리 칸 = 칸 목록 차례, 올리면 이름·설명, 묶음 칸 안내 / 상자 칸 클릭 → open_at (칸 −1, 내용 줄 = box_lines, 저장) / [한 번에 다 열기] → 0개 / [자동 열기] → Box.auto_open·저장, 켠 동안 자동으로 열림 알림")
	await _lost()
	_report("⑦ 분실물: 알림, 분실물 칸 → [돌려주기] 돈·경험치 알림 / [가지기] 도감 알림")
	await _offline()
	_report("⑧ 꺼 둔 동안 상자 (Box.apply_offline) → 돌아왔을 때 요약 줄")
	await _ticket_cost()
	_report("⑩ 돌리기 무료권: 튜닝숍 비용 줄 '돌리기 무료권 1장 사용 (남은 N장)', [돌리기] → 무료권 −1·돈 그대로 (U35: 할 일 ticket_first 값 +1)")
	await _first_tip()
	_report("⑫ U35 첫 상자 (C24 = 돌리기 무료권 1장): 칸 위 결과 아래 '돌리기 무료권: 튜닝숍에서 돈 없이 한 번 돌릴 수 있어요', 닫힌 뒤 안내 줄에도, 두 번째 상자엔 없음")
	await _book()
	_report("⑪ [도감] 탭: 5×4 = Box.book 20개, 보너스 줄·세트 3줄, 올리면 이름·수·다음 단계 / ???, 2·3·5배 캔버스 안, '도감 +1' (U60 다른 글과 안 겹침), 단계·세트 알림, 물류센터 탭도")
	await _en()
	var bad := en_texts.filter(func(x): return _untranslated(String(x)))
	_check(bad.is_empty() and en_texts.size() >= 10, "en 글자 %d개 중 한글·키 %s" % [en_texts.size(), bad])
	print("    en: %s" % [en_texts])
	_report("⑨ en 보관함 창·탭·내용 줄에 한글·키 없음")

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
	Engine.time_scale = 0.0   # 게임 시간 멈춤 (상자는 준비에서만)
	return main


# ---------------- ① ----------------

func _icon_dialog() -> void:
	var town = m.town
	var icon = town.box_button
	_check(m.screen.mode == ScreenMode.Mode.SMALL and not icon.is_visible_in_tree(), "작은 창·상자 0개인데 보관함 아이콘이 보임")
	await _drive()
	_check(not icon.is_visible_in_tree(), "U41 상자를 받은 적 없는데 큰 화면 보관함 아이콘이 보임")
	m.state.boxes_opened = 1   # U41 상자를 연 적 있음 → 큰 화면엔 늘 (지금 0개). ② 앞에서 0으로 되돌림 (⑫ 첫 상자 안내)
	await _frames(2)
	await create_timer(Feel.STAR_POP_DURATION + 0.1, true, false, true).timeout   # 처음 보일 때 톡이 끝난 뒤 자리를 잼
	_check(icon.is_visible_in_tree() and icon.count == 0 and m.canvas_rect.encloses(icon.get_global_rect()), "큰 운전 화면 보관함 아이콘 %s 수 %d" % [icon.is_visible_in_tree(), icon.count])
	for other in [town.letter_button, town.rush_button]:
		if other.is_visible_in_tree() and other.get_global_rect().intersects(icon.get_global_rect()):
			_check(false, "보관함 아이콘이 다른 아이콘과 겹침")
	await Walk.to_village(self, m)
	_check(icon.is_visible_in_tree(), "마을에 보관함 아이콘이 없음")
	_click(icon.get_global_rect().get_center())
	await _frames(3)
	var d = m.box_dialog
	var t = d.tab
	var stacks_ok: bool = t.grid.stacks.map(func(st): return st[0]) == Feel.BOX_STACKS and t.grid.stacks.all(func(st): return st[1] == 0)
	_check(d.visible and d._title.text == "택배 보관함" and t.head.text == "상자 0개 · 돌리기 무료권 0장" and t.hint.text == "보관함이 비었어요"
			and t.cells.is_empty() and stacks_ok and t.open_all_button.disabled
			and t.auto_button.text == "자동 열기: 꺼짐" and d.close_button.text == "닫기",
			"보관함 창 %s '%s' / '%s' / '%s' / 칸 %d 묶음 %s / [%s] 꺼짐 %s / [%s]" % [d.visible, d._title.text, t.head.text, t.hint.text,
			t.cells.size(), t.grid.stacks, t.open_all_button.text, t.open_all_button.disabled, t.auto_button.text])
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		var last: Rect2 = t.grid.cell_rect({ "where": "box", "index": Feel.BOX_GRID.x * Feel.BOX_GRID.y - 1 })
		var cell_px: float = last.size.x / m.canvas_scale   # 칸 한 변 (캔버스 칸)
		_check(d.visible and m.canvas_rect.encloses(d.get_global_rect()) and d.get_global_rect().encloses(t.grid.get_global_rect())
				and t.grid.get_global_rect().has_point(t.grid.get_global_rect().position + last.end - Vector2.ONE) and cell_px >= 10.0 and cell_px <= 20.0,
				"보관함 창 %d배 %s 캔버스 %s, 칸 %s (캔버스 %.1f칸)" % [k, d.get_global_rect(), m.canvas_rect, t.grid.get_global_rect(), cell_px])
	root.size = BIG_SIZE
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(not d.visible and m.view == m.View.VILLAGE, "Esc 뒤 창 %s 화면 %s" % [d.visible, m.view])
	_click(icon.get_global_rect().get_center())
	await _frames(2)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	_check(not d.visible, "[닫기] 뒤에도 창이 보임")


# ---------------- ② ----------------

func _depot_tab() -> void:
	await Walk.open_tab(self, m, "depot", "box")
	await _frames(2)
	var t = m.panel.driver.box
	_check(t.is_visible_in_tree() and t.head.text == "상자 0개 · 돌리기 무료권 0장" and t.grid.is_visible_in_tree() and t.grid.stacks.size() == Feel.BOX_STACKS.size()
			and t.open_all_button.is_visible_in_tree() and t.auto_button.is_visible_in_tree() and m.canvas_rect.encloses(m.panel.get_global_rect())
			and m.panel.get_global_rect().grow(1.0).encloses(t.grid.get_global_rect()),
			"물류센터 [보관함] 탭 보임 %s '%s', 칸 %s 메뉴 판 %s" % [t.is_visible_in_tree(), t.head.text, t.grid.get_global_rect(), m.panel.get_global_rect()])


# ---------------- ③ ----------------

func _animation() -> void:
	var t = m.panel.driver.box
	var lines := ["+$12", "돌리기 무료권 1장"]
	var tickets0: int = t.grid.stacks[0][1]
	t.show_opened("gold", lines, { "ticket": 1 })   # 연출 틀만 (내용은 ⑥에서 진짜 Box.open_at)
	var seen := []
	var t0 := Time.get_ticks_msec()
	while not t.revealed() and Time.get_ticks_msec() - t0 < 3000:
		if seen.is_empty() or seen[-1] != t.stage.phase:
			seen.append(t.stage.phase)
		await process_frame
	seen.append(t.stage.phase)
	var texts: Array = t.item_lines.map(func(l): return l.text)
	_check(seen.slice(0, 3) == ["shake", "lid", "open"] and t.revealed() and texts == lines and t.stage.kind == "gold" and t.stage.is_visible_in_tree()
			and t.grid.get_global_rect().encloses(t.overlay.get_global_rect()),
			"연출 차례 %s, 내용 줄 %s (기대 %s), 칸 위 %s / 칸 %s" % [seen, texts, lines, t.overlay.get_global_rect(), t.grid.get_global_rect()])
	print("    연출 차례: %s" % [seen])
	var flew := false   # 다 보인 뒤 잠깐 → 칸 위 상자 닫힘 + 묶음 칸으로 날아감
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000 and not flew:
		flew = not t.overlay.visible and t.grid.flying()
		await process_frame
	_check(flew and t.hint.text == " · ".join(lines) and t.grid.held.get("ticket", 0) == 1, "날아감 %s (칸 위 %s), 안내 줄 '%s', 날아오는 중 %s" % [
			flew, t.overlay.visible, t.hint.text, t.grid.held])
	t0 = Time.get_ticks_msec()
	while t.grid.flying() and Time.get_ticks_msec() - t0 < 3000:
		await process_frame
	_check(t.grid.held.is_empty() and t.grid.stacks[0][1] == tickets0, "날아온 뒤 묶음 수 빼기 %s" % [t.grid.held])
	# 다 열기처럼 줄이 많으면 Feel.BOX_SHOW_LINES줄까지 + "…외 N개", 안내 줄은 2줄까지
	var many := []
	for i in 12:
		many.append("도감: 고무 오리 %d" % i)
	t.show_opened("brown", many)
	_check(t.item_lines.size() == Feel.BOX_SHOW_LINES and t.item_lines[-1].text == "…외 %d개" % (12 - Feel.BOX_SHOW_LINES + 1) and t.hint.max_lines_visible == 2,
			"줄 많을 때 %s" % [t.item_lines.map(func(l): return l.text)])
	await _frames(60)
	Prefs.set_value("ui/reduce_motion", true)
	t.show_opened("brown", ["+$0"])
	_check(t.stage.phase == "lid", "움직임 줄이기인데 흔들림부터 (%s)" % t.stage.phase)
	await _frames(30)
	Prefs.set_value("ui/reduce_motion", false)


# ---------------- ④ ----------------

func _lines() -> void:
	var items := [{ "type": "money", "amount": 12000, "id": "" }, { "type": "ticket", "amount": 2, "id": "" }, { "type": "spare", "amount": 1, "id": "" },
			{ "type": "junk", "amount": 0, "id": "rubber_duck" }, { "type": "master_call", "amount": 1, "id": "" }, { "type": "money", "amount": 3000, "id": "" }]
	var one: Array = m.box_lines(items)
	var want_one := ["+$12", "돌리기 무료권 2장", "스페어 엔진 1개", "도감: 고무 오리", "명장 호출권 1장", "+$3"]
	_check(one == want_one, "하나씩 %s (기대 %s)" % [one, want_one])
	var merged: Array = m.box_lines(items, true)
	var want_merged := ["+$15", "돌리기 무료권 2장", "스페어 엔진 1개", "명장 호출권 1장", "도감: 고무 오리"]
	_check(merged == want_merged, "합침 %s (기대 %s)" % [merged, want_merged])
	_check(m.balance.box_junk.size() > 0 and m.balance.box_lost["items"].size() > 0, "json 잡동사니·분실물 목록이 비었음")
	for id: String in m.balance.box_junk:   # json 잡동사니마다 이름 (번역 키 BOX_JUNK_<ID>)
		var l: String = m.box_lines([{ "type": "junk", "amount": 0, "id": id }])[0]
		_check(not l.contains("BOX_JUNK_"), "도감 이름 번역 없음 '%s'" % l)
	for id: String in m.balance.box_lost["items"]:   # 분실물 이름 (LOST_ITEM_<ID>)
		_check(tr("LOST_ITEM_" + id.to_upper()) != "LOST_ITEM_" + id.to_upper(), "분실물 이름 번역 없음 '%s'" % id)


# ---------------- ⑤~⑧ (진짜 규칙) ----------------

## 준비: 상자가 들어올 때까지 배송 1건씩 (Box.tick_parcel, 확률은 Trip처럼 한 번 계산해 넘김). 새 게임 첫 상자는 배송 box_first.parcels건 뒤라
## 그 건수를 채움. 들어오면 true (껍데기면 false)
func _fill() -> bool:
	var s = m.state
	await _drive()   # ⑤: 큰 운전 화면 (아이콘이 보여야 커짐), 준비 전 알림·커짐 수
	_log0 = m.town.notices_shown.size() + m.town._notice_queue.size()
	_pops0 = m.town.box_pops
	s.parcels_total = maxi(s.parcels_total, int(m.balance.box_first["parcels"]))
	var p: Array = Box.parcel_chances(m.balance, s)
	for i in FILL_PARCELS:
		Box.tick_parcel(s, m.balance, 0, m.rng, p)
		if _total() > 0:
			return true
	return false


func _total() -> int:
	var n := Box.count(m.state)
	return n.values().reduce(func(a, c): return a + c, 0)


func _arrive() -> void:
	var town = m.town
	var log0 := _log0
	var pops0 := _pops0
	await _frames(3)   # 준비에서 들어온 상자 알림 (state → main)
	var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
	_check(got.any(func(x): return String(x).ends_with("들어왔어요") or String(x).ends_with("들어왔어요!")), "새 상자 알림이 없음 %s" % [got])
	var n := Box.count(m.state)
	var dot: Color = Feel.COLOR_BOX["gold"] if n.get("gold", 0) > 0 else (Feel.COLOR_BOX_TAPE["blue"] if n.get("blue", 0) > 0 else Color.TRANSPARENT)
	_check(town.box_button.count == _total() and town.box_button.dot == dot and town.box_pops > pops0, "아이콘 수 %d (기대 %d) 점 %s 커짐 %d → %d" % [
			town.box_button.count, _total(), town.box_button.dot, pops0, town.box_pops])
	await Walk.to_small(self, m)
	_check(town.box_button.is_visible_in_tree(), "상자가 있는데 작은 창에 보관함 아이콘이 없음")


func _open() -> void:
	var s = m.state
	await _drive()
	_click(m.town.box_button.get_global_rect().get_center())
	await _frames(3)
	var t = m.box_dialog.tab
	var p0: Array = Box.parcel_chances(m.balance, s)
	while _total() < 4:   # 준비: 칸이 몇 개 있게
		Box.tick_parcel(s, m.balance, 0, m.rng, p0)
	await _frames(2)
	_check(t.cells == Box.list(s) and t.cells.size() == _total() + int(Box.lost_pending(s)), "칸 %s ≠ 칸 목록 %s" % [t.cells, Box.list(s)])
	var at: int = t.cells.size() - 1   # 가장 뒤 상자 칸 (분실물 말고)
	while at > 0 and t.cells[at]["kind"] == "lost":
		at -= 1
	var kind := String(t.cells[at]["kind"])
	_move(t.grid.cell_global({ "where": "box", "index": at }))
	await _frames(2)
	_check(t.hint.text == tr("BOX_CELL_" + kind.to_upper()), "%s 칸에 올렸는데 안내 줄 '%s'" % [kind, t.hint.text])
	_click(t.grid.cell_global({ "where": "stack", "index": 0 }))
	await _frames(2)
	var tickets0 := Box.tickets(s)
	_check(t.hint.text == "돌리기 무료권 ×%d · 튜닝숍 [세팅 돌리기]에서 돈 대신 먼저 써요" % tickets0 and Box.tickets(s) == tickets0, "무료권 칸 안내 '%s'" % t.hint.text)
	var before: int = Box.count(s).get(kind, 0)
	var cells0: int = t.cells.size()
	Save.delete_file(TEST_SAVE)
	_click(t.grid.cell_global({ "where": "box", "index": at }))
	await _frames(2)
	_check(Box.count(s).get(kind, 0) == before - 1 and t.cells.size() == cells0 - 1 and t.stage.is_visible_in_tree() and t.stage.kind == kind and FileAccess.file_exists(TEST_SAVE),
			"%s 칸 클릭 뒤 수 %d → %d, 칸 %d → %d, 연출 %s, 저장 %s" % [kind, before, Box.count(s).get(kind, 0), cells0, t.cells.size(), t.stage.kind, FileAccess.file_exists(TEST_SAVE)])
	var t0 := Time.get_ticks_msec()
	while not t.revealed() and Time.get_ticks_msec() - t0 < 3000:
		await process_frame
	_check(t.revealed() and t.item_lines.size() > 0, "내용 줄이 안 나옴")
	print("    %s 상자: %s" % [kind, t.item_lines.map(func(l): return l.text)])
	# 다 열기: 두 개 이상 쌓은 뒤
	var p: Array = Box.parcel_chances(m.balance, s)
	while _total() < 3:
		Box.tick_parcel(s, m.balance, 0, m.rng, p)
	var n := _total()
	await _frames(2)
	_click(t.open_all_button.get_global_rect().get_center())
	await _frames(2)
	_check(_total() == 0 and t.item_lines.size() > 0 and t.item_lines[0].text == "상자 %d개를 열었어요" % n, "다 열기 뒤 %d개, 첫 줄 '%s'" % [
			_total(), t.item_lines[0].text if t.item_lines.size() > 0 else ""])
	# 자동 열기
	_click(t.auto_button.get_global_rect().get_center())
	await _frames(2)
	var saved = _saved_state()
	_check(Box.auto_open(s) and t.auto_button.text == "자동 열기: 켜짐" and saved != null and Box.auto_open(saved), "자동 열기 켬: %s '%s'" % [Box.auto_open(s), t.auto_button.text])
	var log0: int = m.town.notices_shown.size() + m.town._notice_queue.size()
	for i in FILL_PARCELS:   # 준비: 켠 동안 상자 하나 (들어오는 대로 열림. 알림은 state → main이 다음 프레임에)
		Box.tick_parcel(s, m.balance, 0, m.rng, p)
		if s._events.any(func(e): return e.get("type") == "box"):
			break
	await _frames(3)
	var got: Array = (m.town.notices_shown + m.town._notice_queue).slice(log0)
	_check(_total() == 0 and got.any(func(x): return String(x).begins_with("보관함 자동 열기: ")), "자동 열기 중 상자: 보관함 %d개, 알림 %s" % [_total(), got])
	print("    자동 열기 알림: %s" % [got.filter(func(x): return String(x).begins_with("보관함 자동 열기"))])
	_click(t.auto_button.get_global_rect().get_center())
	await _frames(2)
	_check(not Box.auto_open(s), "자동 열기 끔이 안 됨")


func _lost() -> void:
	var s = m.state
	var town = m.town
	var p: Array = Box.parcel_chances(m.balance, s)
	for kept in [false, true]:
		for i in FILL_PARCELS * 200:   # 분실물은 갈색의 1/200 꼴
			if Box.lost_pending(s):
				break
			Box.tick_parcel(s, m.balance, 0, m.rng, p)
		_check(Box.lost_pending(s), "분실물이 안 들어옴")
		await _frames(2)
		var t = m.box_dialog.tab
		if not m.box_dialog.visible:
			_click(town.box_button.get_global_rect().get_center())
			await _frames(2)
		await _frames(2)
		_check(t.grid.lost and t.cells[-1]["kind"] == "lost", "분실물 칸이 없음 (상자 %d개) %s" % [t.grid.cells.size(), t.cells.slice(-2)])
		_move(t.grid.cell_global(t.grid.lost_cell()))
		await _frames(2)
		_check(t.hint.text == "분실물 · 눌러서 돌려주기 / 가지기", "분실물 칸 안내 '%s'" % t.hint.text)
		_click(t.grid.cell_global(t.grid.lost_cell()))
		await _frames(2)
		var a = m.ask
		_check(a.visible and a.reason == "lost" and a.yes_button.text == "돌려주기" and a.no_button.text == "가지기", "분실물 창 %s (%s) [%s] [%s]" % [a.visible, a.reason, a.yes_button.text, a.no_button.text])
		var log0: int = town.notices_shown.size() + town._notice_queue.size()
		_click((a.no_button if kept else a.yes_button).get_global_rect().get_center())
		await _frames(2)
		var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
		_check(not Box.lost_pending(s) and not a.visible and got.any(func(x): return String(x).begins_with("분실물을 가졌어요" if kept else "주인에게 돌려줬어요")),
				"%s 뒤 남음 %s 알림 %s" % ["[가지기]" if kept else "[돌려주기]", Box.lost_pending(s), got])


func _offline() -> void:
	var b = m.balance
	var s = m.state
	var got: Dictionary = Box.apply_offline(s, b, 3 * 3600.0, m.rng)
	m.offline_report = { "away_seconds": 3 * 3600.0, "ignored": false, "money": 0, "full": false, "parcels": 0, "spares": 0, "xp": 0, "boxes": got }
	var lines: PackedStringArray = m._offline_lines()
	var n: int = got.get("brown", 0) + got.get("blue", 0) + got.get("gold", 0)
	var want := "택배 보관함에 상자 %d개 (황금 %d · 파란 테이프 %d)" % [n, got.get("gold", 0), got.get("blue", 0)]
	_check(n == 0 or (lines.size() == 2 and lines[1].contains(want)), "꺼 둔 3시간 상자 %s → 요약 %s (기대 '%s')" % [got, lines, want])
	print("    꺼 둔 3시간 상자 %s" % [got])
	m.offline_report = {}


# ---------------- ⑩ ----------------

func _ticket_cost() -> void:
	var s = m.state
	while Box.tickets(s) < 2:   # 준비: 무료권 2장 이상 (갈색 상자 내용)
		var p: Array = Box.parcel_chances(m.balance, s)
		Box.tick_parcel(s, m.balance, 0, m.rng, p)
		if _total() > 0:
			Box.open_all(s, m.balance, m.rng)
	s.take_events()
	await Walk.open_setting(self, m)
	await _frames(2)
	var st = m.panel.setting
	var tickets := Box.tickets(s)
	var want := "돌리기 무료권 1장 사용 (남은 %d장)" % tickets
	_check(st._cost.is_visible_in_tree() and st._cost.text == want and not st.roll_button.disabled, "비용 줄 '%s' (기대 '%s'), [돌리기] 꺼짐 %s" % [st._cost.text, want, st.roll_button.disabled])
	var money0: int = s.money
	var used0: int = Quest.value_of(s, { "kind": "tickets_used" })
	m.suspense_scale = 0.1
	var at: Rect2 = st.roll_button.get_global_rect()
	_click(at.get_center())
	await _frames(2)
	var rolled: bool = m.rolling
	for i in 600:   # 뜸이 끝날 때까지
		if not m.rolling:
			break
		await process_frame
	m.suspense_scale = 1.0
	_check(Box.tickets(s) == tickets - 1 and s.money == money0, "[돌리기] 뒤 무료권 %d → %d, 돈 %d → %d (돌림 %s, 버튼 %s 화면 %s 가게 %s)" % [
			tickets, Box.tickets(s), money0, s.money, rolled, at, m.view, m.panel.building])
	_check(Quest.value_of(s, { "kind": "tickets_used" }) == used0 + 1, "무료권으로 돌렸는데 할 일 tickets_used %d → %d" % [used0, Quest.value_of(s, { "kind": "tickets_used" })])
	print("    튜닝숍 비용 줄: '%s'" % want)


# ---------------- ⑫ U35 첫 상자 안내 ----------------

func _first_tip() -> void:
	var s = m.state
	var tip := "돌리기 무료권: 튜닝숍에서 돈 없이 한 번 돌릴 수 있어요"
	await _drive()
	while _total() < 2:   # 준비: 상자 2개 이상
		Box.tick_parcel(s, m.balance, 0, m.rng, Box.parcel_chances(m.balance, s))
	s.boxes_opened = 0   # 준비: 처음 여는 것처럼
	s.take_events()
	_click(m.town.box_button.get_global_rect().get_center())
	await _frames(2)
	var t = m.box_dialog.tab
	var tickets0 := Box.tickets(s)
	_click(t.grid.cell_global({ "where": "box", "index": 0 }))
	var t0 := Time.get_ticks_msec()
	while not t.tip_label.visible and Time.get_ticks_msec() - t0 < 4000:
		await process_frame
	var texts: Array = t.item_lines.map(func(l): return l.text)
	_check(t.tip_label.visible and t.tip_label.text == tip and t.revealed() and texts == ["돌리기 무료권 1장"] and Box.tickets(s) == tickets0 + 1
			and t.overlay.get_global_rect().encloses(t.tip_label.get_global_rect()) and m.canvas_rect.encloses(t.overlay.get_global_rect()),
			"첫 상자: 안내 %s '%s', 내용 %s, 무료권 %d → %d, 칸 위 %s" % [t.tip_label.visible, t.tip_label.text, texts, tickets0, Box.tickets(s), t.overlay.get_global_rect()])
	await create_timer(Feel.BOX_TIP_SECONDS * 0.5, true, false, true).timeout
	_check(t.overlay.visible and t.tip_label.visible, "안내가 있는데 칸 위 결과가 금방 닫힘")
	t0 = Time.get_ticks_msec()
	while t.overlay.visible and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	_move(t.get_global_rect().position + Vector2(1, 1))   # 칸 밖 → 안내 줄 = 연 결과
	await _frames(2)
	_check(not t.overlay.visible and t.hint.text.ends_with(tip), "닫힌 뒤 안내 줄 '%s'" % t.hint.text)
	_click(t.grid.cell_global({ "where": "box", "index": 0 }))   # 두 번째 상자
	t0 = Time.get_ticks_msec()
	while not t.revealed() and Time.get_ticks_msec() - t0 < 4000:
		await process_frame
	await _frames(2)
	_check(not t.tip_label.visible and t._tip == "", "두 번째 상자에도 안내 '%s'" % t.tip_label.text)
	await _frames(90)
	_click(m.box_dialog.close_button.get_global_rect().get_center())
	await _frames(2)
	print("    첫 상자 안내: '%s'" % tip)


# ---------------- ⑪ U31 도감 ----------------

func _book() -> void:
	var s = m.state
	var b = m.balance
	var town = m.town
	await _drive()
	_click(town.box_button.get_global_rect().get_center())
	await _frames(2)
	var d = m.box_dialog
	var t = d.tab
	var first := String(Box.book(s, b)[0]["id"])
	s.box_book[first] = maxi(3, int(s.box_book.get(first, 0)))   # 준비: 첫 물건은 3개 모은 것으로 (단계 1, 다음 5)
	_click(t.book_tab_button.get_global_rect().get_center())
	await _frames(2)
	var want: Array = Box.book(s, b)
	var bonus: Dictionary = Box.book_bonus(s, b)
	var sets: Array = Box.book_sets(s, b)
	_check(t.page == "book" and t.book.is_visible_in_tree() and not t.grid.is_visible_in_tree() and not t.open_all_button.is_visible_in_tree()
			and t.book.entries == want and want.size() == Feel.BOOK_GRID.x * Feel.BOOK_GRID.y,
			"[도감] 탭 %s 칸 %d개 (기대 %d) 보관함 칸 보임 %s" % [t.page, t.book.entries.size(), want.size(), t.grid.is_visible_in_tree()])
	var bonus_text := "지금 보너스: 상자 +%s%% · 황금 +%s%%" % [t._pct(float(bonus["drop"])), t._pct(float(bonus["gold"]))]
	_check(t._pct(1.025) == "2.5" and t._pct(1.04) == "4" and t._pct(1.0) == "0", "보너스 퍼센트 글 %s %s %s" % [t._pct(1.025), t._pct(1.04), t._pct(1.0)])
	_check(t.book_bonus.text == bonus_text, "보너스 줄 '%s' (기대 '%s')" % [t.book_bonus.text, bonus_text])
	var set_lines: Array = t.book_sets.filter(func(l): return l.visible).map(func(l): return l.text)
	_check(set_lines.size() == sets.size() and sets.size() == 3 and set_lines.all(func(x): return String(x).begins_with("모두 별 ") and String(x).contains(" → ")),
			"세트 줄 %s" % [set_lines])
	print("    도감: '%s' / %s" % [t.book_bonus.text, set_lines])
	var got_i := -1
	var none_i := -1
	for i in want.size():
		if int(want[i]["count"]) > 0 and got_i < 0:
			got_i = i
		if int(want[i]["count"]) == 0 and none_i < 0:
			none_i = i
	_move(t.book.cell_global(got_i))
	await _frames(2)
	var e: Dictionary = want[got_i]
	var cell := "%s · %d개 · 다음 단계 %d개" % [tr("BOX_JUNK_" + String(e["id"]).to_upper()), int(e["count"]), int(e["next"])]
	_check(t.hint.text == cell, "모은 칸 안내 '%s' (기대 '%s')" % [t.hint.text, cell])
	_move(t.book.cell_global(none_i))
	await _frames(2)
	_check(none_i < 0 or t.hint.text == "??? · 아직 없어요", "안 모은 칸 안내 '%s'" % t.hint.text)
	for k: int in SIZES:
		root.size = SIZES[k]
		await _frames(3)
		_check(m.canvas_rect.encloses(d.get_global_rect()) and d.get_global_rect().encloses(t.book.get_global_rect()), "도감 창 %d배 %s 캔버스 %s" % [k, d.get_global_rect(), m.canvas_rect])
	root.size = BIG_SIZE
	await _frames(2)
	# 단계·세트 알림 (알림만 만들어 넣음: 규칙은 계산 쪽)
	var log0: int = town.notices_shown.size() + town._notice_queue.size()
	s.add_event({ "type": "book_step", "id": e["id"], "step": 1 })
	s.add_event({ "type": "book_set", "step": 1 })
	await _frames(3)
	var got: Array = (town.notices_shown + town._notice_queue).slice(log0)
	var step_text := "도감: %s 별 1개! (%d개 모음)" % [tr("BOX_JUNK_" + String(e["id"]).to_upper()), int(e["count"])]
	_check(got.has(step_text) and got.has("도감 세트 완성! " + tr("BOOK_REWARD_" + String(sets[0]["reward"]).to_upper())), "도감 알림 %s (기대 '%s')" % [got, step_text])
	# 상자에서 물건 → "도감 +1" ([보관함] 탭에서 진짜 클릭, 물건이 나올 때까지 몇 번)
	_click(t.box_tab_button.get_global_rect().get_center())
	await _frames(2)
	var bumped := false
	var p: Array = Box.parcel_chances(b, s)
	for tries in 40:
		while _total() == 0:
			Box.tick_parcel(s, b, 0, m.rng, p)
		await _frames(2)
		_click(t.grid.cell_global({ "where": "box", "index": 0 }))
		await _frames(2)
		if t.bumps.any(func(l): return l.text == "도감 +1"):
			bumped = true
			break
	_check(bumped, "물건이 나왔는데 '도감 +1'이 안 뜸 (또는 40번 안에 물건이 안 나옴)")
	# v11 U60 "도감 +1"이 다른 글과 안 겹침 (보이는 동안 몇 번): 창 안 보이는 Label·Button 글 칸과 안 겹침, 머리 글은 그동안 숨김 → 사라지면 다시
	var lap := []
	for i in 4:
		for bl: Label in t.bumps:
			var br := bl.get_global_rect()
			for c in d.find_children("*", "", true, false):
				if c != bl and (c is Label or c is Button) and c.is_visible_in_tree() and c.text != "" and c.modulate.a > 0.0 and br.intersects(c.get_global_rect()):
					lap.append("'%s' %s ↔ '%s' %s" % [bl.text, br, c.text, c.get_global_rect()])
			if not d.get_global_rect().encloses(br) or t.head.modulate.a != 0.0:
				lap.append("창 %s 밖 %s 또는 머리 글 투명도 %.1f" % [d.get_global_rect(), br, t.head.modulate.a])
		await _frames(6)
	await create_timer(Feel.BOOK_BUMP_SECONDS + 0.2, true, false, true).timeout
	_check(lap.is_empty() and t.bumps.is_empty() and t.head.modulate.a == 1.0, "U60 '도감 +1' 겹침 %s, 남은 것 %d, 머리 글 투명도 %.1f" % [lap.slice(0, 4), t.bumps.size(), t.head.modulate.a])
	await _frames(30)
	_click(d.close_button.get_global_rect().get_center())
	await _frames(2)
	# 물류센터 [보관함] 탭에서도 [도감]
	await Walk.open_tab(self, m, "depot", "box")
	await _frames(2)
	var dt = m.panel.driver.box
	_click(dt.book_tab_button.get_global_rect().get_center())
	await _frames(2)
	_check(dt.page == "book" and dt.book.is_visible_in_tree() and m.panel.get_global_rect().grow(1.0).encloses(dt.book.get_global_rect()),
			"물류센터 [도감] %s 칸 %s 메뉴 판 %s" % [dt.page, dt.book.get_global_rect(), m.panel.get_global_rect()])
	_click(dt.box_tab_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑨ ----------------

func _en() -> void:
	TranslationServer.set_locale("en")
	await _frames(2)
	await _drive()
	_click(m.town.box_button.get_global_rect().get_center())
	await _frames(3)
	var t = m.box_dialog.tab
	en_texts.append_array([m.box_dialog._title.text, t.head.text, t.hint.text, t.open_all_button.text, t.auto_button.text, m.box_dialog.close_button.text])
	en_texts.append_array(["brown", "blue", "gold", "lost"].map(func(k): return tr("BOX_CELL_" + k.to_upper())))
	en_texts.append_array(Feel.BOX_STACKS.map(func(id): return tr("BOX_STACK_" + id.to_upper()) % 2))
	_click(t.book_tab_button.get_global_rect().get_center())   # U31 도감 탭
	await _frames(2)
	en_texts.append_array([t.box_tab_button.text, t.book_tab_button.text, t.book_bonus.text, t.hint.text, tr("BOOK_BUMP") % 1, tr("BOOK_CELL_NONE"),
			tr("NOTICE_BOOK_STEP") % ["Rubber duck", 2, 5], tr("NOTICE_BOOK_SET") % tr("BOOK_REWARD_DECO_BOOK")])
	en_texts.append_array(t.book_sets.filter(func(l): return l.visible).map(func(l): return l.text))
	en_texts.append_array(Array(m.balance.box_junk).map(func(id): return tr("BOX_JUNK_" + id.to_upper())))
	_click(t.box_tab_button.get_global_rect().get_center())
	await _frames(2)
	en_texts.append_array(m.box_lines([{ "type": "money", "amount": 12000, "id": "" }, { "type": "ticket", "amount": 2, "id": "" }, { "type": "spare", "amount": 1, "id": "" },
			{ "type": "junk", "amount": 0, "id": "rubber_duck" }, { "type": "master_call", "amount": 1, "id": "" }]))
	en_texts.append_array([tr("NOTICE_BOX_BROWN"), tr("NOTICE_BOX_BLUE"), tr("NOTICE_BOX_GOLD"), tr("NOTICE_LOST"), tr("LOST_TEXT"), tr("RETURN_BOX") % [3, 1, 1]])
	_click(m.box_dialog.close_button.get_global_rect().get_center())
	await _frames(2)
	TranslationServer.set_locale("ko")


# ---------------- 도우미 ----------------

## 큰 운전 화면으로 (Walk.to_drive는 가게에서 마을까지만 → 마을이면 [뒤로] 한 번 더)
func _drive() -> void:
	await Walk.to_drive(self, m)
	if m.view == m.View.VILLAGE:
		_click(m.back_button.get_global_rect().get_center())
		await _frames(2)


func _saved_state():
	var r := Save.read_file(TEST_SAVE, m.balance)
	return r["state"] if r["status"] == Save.Status.OK else null


func _untranslated(x: String) -> bool:
	for prefix in ["BOX_", "LOST_", "NOTICE_", "RETURN_"]:
		if x.contains(prefix):
			return true
	return _hangul.search(x) != null


func _click(pos: Vector2) -> void:
	Walk.click(self, pos)


## 마우스만 움직임 (누르지 않음)
func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	root.push_input(e)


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
