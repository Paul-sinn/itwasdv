## v11 U111 정비소·튜닝숍 판 = A18c 조각 그림 (docs/PROTOTYPE_V11.md "다듬기 26" U111). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## ① 지금 장 (시골·주택가·도시 = company_stage 0·1·2)에 따라 정비소 판 테두리·탭·게이지·아래 장식이 그 장 그림, 튜닝숍은 decor_tuning,
##    다른 가게 (물류센터)는 평평한 판. 그림 판 [강화]는 가게 머리 줄을 숨기고 돈은 정보판에, 빨간 퍼짐 테두리 없음
## ② 성공·유지·퍼짐 3칸: 같은 크기 (반올림 1픽셀), 값 = Enhance.chances_for (+5 안 퍼짐 / +18 퍼짐)
## ③ "성공하면 시간당 +$N" = 다음 단계 시간당 − 지금 (Trip.hourly_net_at·Power.of)
## ④ [강화] 버튼 안 비용 = Economy.enhance_cost, 버튼 안 아래쪽. 돈이 모자라면 못 누르고 button_disabled 그림
## ⑤ 960×540·1440×810·1600×900 × 세 장, 보험사 날 (수리 스위치·수리비 줄까지): 줄이 판 안 (스크롤 없이), 줄끼리 안 겹침,
##    한 줄 조각의 글이 조각 가운데 (글 줄 높이가 조각보다 커도 조각 높이 그대로), 수리 스위치가 [강화]와 안 겹침.
##    아래 장식은 내용이 다 들어갈 때만: 960 보험사 날에 돈이 모자라 이유 줄이 늘면 장식을 빼고 스크롤 없이 다 들어감, 돈이 되면 장식 다시
## ⑥ en: 판 글에 한글·키 없음
## ⑦ 말 정리: 운전 화면 큰 배수 "수익 ×N", 스펙 창 엔진 줄 "속도 ×N" = 정비소 속도 숫자, 글 파일 ko에 "출력"·"×N배" 없음
## ⑧ 그림 폴더가 없으면 평평한 판 (테두리 StyleBoxFlat, 3칸·시간당·비용 글은 그대로)
## 출력: "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과". 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_panel_skin.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Master = preload("res://scripts/core/master.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const PanelSkin = preload("res://scripts/ui/panel_skin.gd")
const Power = preload("res://scripts/ui/power.gd")
const Road = preload("res://scripts/ui/road.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_panel_skin.json"
const TEST_SETTINGS := "user://test_panel_skin_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const REGIONS := ["rural", "suburb", "city"]   # company_stage 0·1·2

var m: Node
var checks := 0
var fails := 0
var _hangul := RegEx.create_from_string("[가-힣]")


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
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	var s = m.state
	var b = m.balance
	var t = s.truck(0)
	s.money = 1000000000000
	t.star = 18
	s.spares = 1

	# ① 장마다 그림
	var bad := []
	for k in REGIONS.size():
		s.company_stage = k
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(3)
		var p = m.panel
		var e = p.engine
		var r: String = REGIONS[k]
		var kk: int = p._k
		var frame: StyleBox = p.get_theme_stylebox("panel")
		var ok: bool = p.skin == r and e.region == r and e._bar.region == r and frame is StyleBoxTexture \
				and frame.texture == PanelSkin.tex(r, "frame_9", kk) and p.decor == PanelSkin.tex(r, "decor", kk) \
				and p.tab_buttons["enhance"].get_theme_stylebox("pressed").texture == PanelSkin.tex(r, "tab_on", kk) \
				and p.tab_buttons["store"].get_theme_stylebox("normal").texture == PanelSkin.tex(r, "tab_off", kk) \
				and not p._header.visible and e._money.is_visible_in_tree() and e._money.text == Fmt.money(s.money) \
				and e.danger and p._style.border_color != Feel.COLOR_DANGER
		if not ok:
			bad.append("%s: 판 '%s' 엔진 '%s' 테두리 %s 머리 줄 %s 돈 '%s' 퍼짐 %s 테두리 색 %s" % [r, p.skin, e.region, frame, p._header.visible,
					e._money.text, e.danger, p._style.border_color])
		await Walk.open_building(self, m, "tuning")
		await _frames(3)
		if m.panel.skin != r or m.panel.decor != PanelSkin.tex(r, "decor_tuning", kk):
			bad.append("%s 튜닝숍: 판 '%s' 장식 %s" % [r, m.panel.skin, m.panel.decor])
	await Walk.open_building(self, m, "depot")
	await _frames(3)
	var flat_ok: bool = m.panel.skin == "" and m.panel.get_theme_stylebox("panel") == m.panel._style and m.panel.decor == null
	_report(bad.is_empty() and flat_ok, "① 장마다 정비소·튜닝숍 판 그림 (테두리·탭·게이지·장식), 머리 줄 숨김·돈은 정보판, 빨간 테두리 없음 / 물류센터는 평평 %s %s" % [bad, flat_ok])

	# ②·③·④ 3칸·시간당·비용 (도시, +5 / +18)
	bad = []
	for star: int in [5, 18]:
		t.star = star
		s.money = 1000000000000
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(3)
		var e = m.panel.engine
		var c: Dictionary = Enhance.chances_for(b, s, 0)
		var pcts: Array = e.cell_pcts.map(func(l): return l.text)
		var want := [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])]
		var sizes: Array = e.cells.map(func(x): return x.size)
		var same: bool = e.cells.all(func(x): return absf(x.size.x - e.cells[0].size.x) <= 1.0 and x.size.y == e.cells[0].size.y and x.is_visible_in_tree())
		var names_ok: bool = e.cell_names.map(func(l): return l.text) == [tr("GARAGE_CELL_SUCCESS"), tr("GARAGE_CELL_KEEP"), tr("GARAGE_CELL_DESTROY")]
		var gain := roundi(Trip.hourly_net_at(b, s, 0, star + 1)) - Power.of(b, s, 0)
		var gain_ok: bool = e.gain_label.text == tr("GARAGE_GAIN") % Fmt.money(gain) and e.gain_label.is_visible_in_tree()
		var cost := Economy.enhance_cost(b, star, s)
		var br: Rect2 = e._enhance_button.get_global_rect()
		var cr: Rect2 = e.cost_in.get_global_rect()
		var cost_ok: bool = e.cost_in.text == Fmt.money(cost) and br.encloses(cr) and cr.get_center().y > br.get_center().y \
				and e._enhance_button.get_theme_stylebox("normal").texture == PanelSkin.tex("city", "button_normal", m.panel._k) and not e._enhance_button.disabled
		s.money = cost - 1
		await _frames(3)
		var off_ok: bool = e._enhance_button.disabled and e._enhance_button.get_theme_stylebox("disabled").texture == PanelSkin.tex("city", "button_disabled", m.panel._k) \
				and e._wait.is_visible_in_tree()
		if pcts != want or not same or not names_ok or not gain_ok or not cost_ok or not off_ok:
			bad.append("+%d 칸 %s (기대 %s) 크기 %s 이름 %s / 시간당 '%s' (기대 %s) / 비용 '%s' 버튼 %s 비용 칸 %s %s / 모자람 %s" % [star, pcts, want, sizes, names_ok,
					e.gain_label.text, Fmt.money(gain), e.cost_in.text, br, cr, cost_ok, off_ok])
		print("    +%d 3칸 %s · %s · 비용 %s" % [star, pcts, e.gain_label.text, e.cost_in.text])
	_report(bad.is_empty(), "②·③·④ 성공·유지·퍼짐 같은 크기 3칸 = Enhance.chances_for, '성공하면 시간당 +$N', [강화] 안 비용·모자라면 회색 그림 %s" % [bad])

	# ⑤ 창 크기 × 장, 보험사 날
	var now: int = m.now_local()
	s.master_unlocked = true
	s.visit_week = Master.week_index(now)
	s.visit_who = "insurer"
	s.visit_weekday = Master.weekday(now)
	s.visit_status = ""
	t.star = 18
	s.money = 1000000000000
	bad = []
	var seen := []
	for size: Vector2i in [BIG_SIZE, Vector2i(1440, 810), Vector2i(1600, 900)]:
		for k in REGIONS.size():
			s.company_stage = k
			await Walk.open_tab(self, m, "car_center", "enhance")
			root.size = size
			await _frames(4)
			var e = m.panel.engine
			var view: Rect2 = m.panel._scroll.get_global_rect()
			var rows: Array = e._engine_box.get_children().filter(func(x): return x is Control and x.visible and x != e._more)
			var out := []
			for i in rows.size():
				var rr: Rect2 = rows[i].get_global_rect()
				if not view.grow(0.5).encloses(rr):
					out.append("%s 판 밖 %s" % [rows[i].get_class(), rr])
				if i > 0 and rows[i - 1].get_global_rect().end.y > rr.position.y + 0.5:
					out.append("%d·%d 겹침" % [i - 1, i])
			for box: PanelContainer in e._skins:
				var inner: Control = box.get_child(0).get_child(0)
				if box.is_visible_in_tree() and inner is Label and absf(inner.get_global_rect().get_center().y - box.get_child(0).get_global_rect().get_center().y) > 1.0:
					out.append("'%s' 글이 조각 가운데가 아님" % inner.text)
			if e.repair_button.get_global_rect().grow(-0.5).intersects(e._enhance_button.get_global_rect()):   # 반 픽셀은 봐줌 (check_insure와 같이)
				out.append("수리 스위치 %s가 [강화] %s와 겹침" % [e.repair_button.get_global_rect(), e._enhance_button.get_global_rect()])
			if not e.repair_button.is_visible_in_tree() or not e._repair_note.is_visible_in_tree() or m.panel._scroll.get_v_scroll_bar().visible:
				out.append("수리 스위치 %s 수리비 줄 %s 스크롤 %s" % [e.repair_button.is_visible_in_tree(), e._repair_note.is_visible_in_tree(), m.panel._scroll.get_v_scroll_bar().visible])
			seen.append("%dx%d %s ×%d" % [size.x, size.y, REGIONS[k], m.panel._k])
			if not out.is_empty():
				bad.append("%dx%d %s: %s" % [size.x, size.y, REGIONS[k], out])
	root.size = BIG_SIZE
	s.company_stage = 0
	await _frames(4)
	var rich_on: bool = m.panel.decor_on
	s.money = 0
	await _frames(4)
	var eg = m.panel.engine
	var short_ok: bool = eg._wait.is_visible_in_tree() and not m.panel.decor_on and not m.panel._scroll.get_v_scroll_bar().visible \
			and m.panel._scroll.get_global_rect().grow(0.5).encloses(eg._repair_note.get_global_rect())
	s.money = 1000000000000
	await _frames(4)
	if not (rich_on and short_ok and m.panel.decor_on):
		bad.append("장식: 돈 됨 %s → 모자람 (이유 줄 %s) 끔·스크롤 없이 다 들어감 %s → 다시 %s" % [rich_on, eg._wait.is_visible_in_tree(), short_ok, m.panel.decor_on])
	_report(bad.is_empty(), "⑤ 창 크기 3 × 장 3, 보험사 날 (스위치·수리비 줄): 줄이 판 안·안 겹침·글이 조각 가운데, 넘치면 아래 장식 뺌 %s %s" % [seen, bad])

	# ⑥ en
	TranslationServer.set_locale("en")
	await _frames(3)
	var en: Array = _texts(m.panel.engine._engine_box) + _texts(m.panel._box)
	TranslationServer.set_locale("ko")
	await _frames(3)
	var en_bad := en.filter(func(x): return _hangul.search(x) != null or x.begins_with("GARAGE_"))
	_report(en_bad.is_empty(), "⑥ en 그림 판 글에 한글·키 없음 %s" % [en_bad])

	# ⑦ 말 정리
	var pv := Enhance.preview(s, b, 0)
	var spec: Array = m._spec_data(0)["rows"].filter(func(x): return x["name"] == tr("SPEC_ENGINE"))
	var spec_ok: bool = spec.size() == 1 and spec[0]["value"] == tr("SPEC_ENGINE_VALUE") % [t.star, Road.mult_text(pv["mult_now"])] \
			and spec[0]["value"].contains("속도 ×") and m.panel.engine._speed.text == tr("GARAGE_SPEED_FROM") % Road.mult_text(pv["mult_now"])
	var ko := []
	for line: String in FileAccess.get_file_as_string("res://locale/strings.csv").split("\n"):
		ko.append(line.get_slice(",", 1))
	var words_ok: bool = not ko.any(func(x): return x.contains("출력") or x.contains("배 →") or x.ends_with("%s배"))
	await Walk.to_drive(self, m)
	await _frames(3)
	var hud: String = m.town._mult_label.text
	var hud_ok: bool = hud == tr("DRIVE_MULT") % Power.times_num(b, s, 0) and hud.begins_with("수익 ×")
	_report(spec_ok and words_ok and hud_ok, "⑦ 말 정리: 운전 화면 '%s', 스펙 엔진 줄 '%s' = 정비소 '%s', ko 글에 '출력'·'×N배' 없음 %s" % [hud,
			spec[0]["value"] if spec.size() == 1 else spec, m.panel.engine._speed.text, words_ok])

	# ⑧ 그림 없음
	PanelSkin.dir = "res://tests/no_such_panel/"
	s.company_stage = 1
	await Walk.open_tab(self, m, "car_center", "enhance")
	await _frames(3)
	var e2 = m.panel.engine
	var none_ok: bool = m.panel.skin == "" and m.panel.get_theme_stylebox("panel") == m.panel._style and e2.region == "" and m.panel._header.visible \
			and e2.cells[0].get_theme_stylebox("panel") is StyleBoxEmpty and e2.cell_pcts[0].is_visible_in_tree() and e2.gain_label.is_visible_in_tree() \
			and e2.cost_in.text != "" and e2._enhance_button.is_visible_in_tree()
	PanelSkin.dir = "res://art/style/panel/"
	_report(none_ok, "⑧ 그림 폴더가 없으면 평평한 판 (3칸·시간당·버튼 안 비용은 그대로) 판 '%s' 머리 줄 %s" % [m.panel.skin, m.panel._header.visible])

	Engine.time_scale = 1.0
	root.remove_child(m)
	m.queue_free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


func _texts(n: Node) -> Array:
	var out := []
	for c: Node in n.find_children("*", "Control", true, false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and c.text != "":
			out.append(c.text)
	return out


func _frames(k: int) -> void:
	for i in k:
		await process_frame


func _report(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
