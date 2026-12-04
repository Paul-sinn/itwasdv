## v11 U82 튜닝숍·정비소 글 줄이기 (docs/PROTOTYPE_V11.md "다듬기 20" U82). 진짜 게임 화면(main.tscn)에 진짜 클릭.
## ① 튜닝숍: 천장 = 막대 (카운터 ÷ 천장) + 옆 작은 "n/m", 판에 "등급업 확률" 없음, [?] 창에는 등급이 오를 확률·N번 안에는 꼭 (v11 U99 세 줄)
## ② 정비소 [강화] +5·+18: 판에 보이는 글 = 제목 "엔진 +N" + "→ +N+1"·속도 "×A → ×B" (U84 덧, 단계 줄 바로 아래)·스페어·경고 한 줄·[강화]·다음 구간 (그 밖 숫자 줄 없음)
##    v11 U111: + 정보판 돈·성공·유지·퍼짐 3칸 (Enhance.chances_for, 같은 크기)·"성공하면 시간당 +$N" (다음 단계 − 지금)·[강화] 안 비용. "성공 확률"·"비용" 줄은 숨김
## ③ [?] → 창에 판에서 뺀 줄 (v11 U99 5줄 이하: 시간당·성공/실패/퍼짐·퍼짐 뒤), 값은 계산 함수 그대로
## ④ en 글에 한글·키 없음
## 출력: "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과". 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_shop_text.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const Road = preload("res://scripts/ui/road.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_shop_text.json"
const TEST_SETTINGS := "user://test_shop_text_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)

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
	s.money = 1000000000000

	# ① 튜닝숍
	var t = s.truck(0)
	t.star = 5
	var p: Dictionary = t.part("cargo_box")
	p["grade"] = 1
	p["counters"][1] = 3
	await Walk.open_tab(self, m, "tuning", "cargo_box")
	await _frames(3)
	var st = m.panel.setting
	await _frames(2)
	var cap: int = Setting.ceiling(b, 1)
	var panel_texts: Array = _texts(st)
	var gauge_ok: bool = st.ceil_bar.is_visible_in_tree() and is_equal_approx(st.ceil_bar.value, 100.0 * 3 / cap) and st._up.text == "3/%d" % cap
	var no_up: bool = not panel_texts.any(func(x): return x.contains("등급업 확률"))
	m._open_odds("cargo_box")
	await _frames(2)
	var odds_ok: bool = m.odds.visible and m.odds.notes.text.split("\n").has("등급이 오를 확률 %s · %d번 안에는 꼭 올라요" % [Fmt.percent(Setting.up_chance(b, 1, s)), cap - 3])   # v11 U99 [?] 세 줄 중 둘째
	var odds_text: String = m.odds.notes.text.replace("\n", " / ")
	m.odds.visible = false
	_report(gauge_ok and no_up and odds_ok, "① 튜닝숍 천장 막대 %.1f%% '%s' (천장 %d), 판에 등급업 확률 없음 %s, [?] 창 '%s'" % [st.ceil_bar.value, st._up.text, cap, no_up, odds_text])

	# ②·③ 정비소 [강화] +5 / +18
	var rows := []
	var bad := []
	for star: int in [5, 18]:
		t.star = star
		s.spares = 1
		await Walk.open_tab(self, m, "car_center", "enhance")
		await _frames(3)
		var e = m.panel.engine
		var shown: Array = _texts(e._engine_box)
		var c: Dictionary = Enhance.chances_for(b, s, 0)
		var allowed: Array = [e._title.text, e._title_next.text, e._speed.text, e._speed_next.text, e._spares.text, e._chances.text, e._danger.text, e._wait.text, e._cost.text, e._repair_note.text, e.repair_button.text, e.tier_label.text, "?", e._enhance_button.text, e.premium_button.text, e.to_car_button.text, e.bulk_button.text,   # v11 U107 ⑤ [+N까지 한 번에]
				e._money.text, e.gain_label.text, e.cost_in.text] + e.cell_names.map(func(l): return l.text) + e.cell_pcts.map(func(l): return l.text)   # v11 U111
		var extra: Array = shown.filter(func(x): return not allowed.has(x))
		var pv := Enhance.preview(s, b, 0)
		var speed_ok: bool = e._speed.text == tr("GARAGE_SPEED_FROM") % Road.mult_text(pv["mult_now"]) and e._speed_next.text == tr("DRIVE_SPEED") % Road.mult_text(pv["mult_next"]) 				and e._speed_next.is_visible_in_tree() and e._speed_row.get_parent().get_index() == e._title_row.get_index() + 1   # U84 덧 단계 줄 바로 아래 (U111 정보판 둘째 줄)
		var gain := roundi(Trip.hourly_net_at(b, s, 0, star + 1)) - Power.of(b, s, 0)
		var cells_ok: bool = e.cell_pcts.map(func(l): return l.text) == [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])] \
				and e.cells.all(func(x): return (x.size - e.cells[0].size).abs().x <= 1.0 and x.size.y == e.cells[0].size.y and x.is_visible_in_tree()) and e.gain_label.text == tr("GARAGE_GAIN") % Fmt.money(gain) \
				and e.cost_in.text == Fmt.money(Economy.enhance_cost(b, star, s)) and not e._chances.is_visible_in_tree() and not e._cost.is_visible_in_tree()   # v11 U111
		var panel_ok: bool = speed_ok and cells_ok and e._title_next.text == "→ +%d" % (star + 1) and e._chances.text == tr("GARAGE_SUCCESS") % Fmt.percent(c["success"]) and extra.is_empty() \
				and e._enhance_button.is_visible_in_tree() and e.tier_label.is_visible_in_tree()
		e.help_button.pressed.emit()
		await _frames(2)
		var now := Power.of(b, s, 0)
		var nxt := roundi(Trip.hourly_net_at(b, s, 0, star + 1))
		var want := [tr("GARAGE_CHANCES") % [Fmt.percent(c["success"]), Fmt.percent(c["fail"]), Fmt.percent(c["destroy"])],
				tr("GARAGE_HOURLY_NEXT") % [Fmt.money(now), Fmt.money(nxt)]]
		if c["destroy"] > 0.0:
			want.append(e._danger_note.text)
		var notes: String = m.odds.notes.text
		var help_ok: bool = m.odds.visible and want.all(func(x): return notes.contains(x)) and notes.split("\n").size() <= 5 and not notes.contains(e._speed.text) \
				and m.odds.title.text == tr("GARAGE_DETAIL_TITLE") % star   # v11 U99 5줄 이하
		rows.append("+%d 판 %s / [?] %s" % [star, shown, notes.replace("\n", " | ")])
		if not panel_ok or not help_ok:
			bad.append("+%d 판 %s 속도 %s 3칸·시간당·비용 %s %s (남는 글 %s) [?] %s %s" % [star, panel_ok, speed_ok, cells_ok,
					[e.cells.map(func(x): return x.size), e.gain_label.text, gain, e.cost_in.text], extra, help_ok, want])
		m.odds.visible = false
	for r: String in rows:
		print("    " + r)
	_report(bad.is_empty(), "②·③ 정비소 [강화] +5·+18: 판 = 단계 → 다음 단계·속도 ×A → ×B·스페어·성공 확률·경고 한 줄·비용·[강화]·다음 구간, [?] 창 = 실패·퍼짐·시간당·퍼지면 (U99 5줄 이하) %s" % [bad])

	# ④ en
	TranslationServer.set_locale("en")
	await _frames(2)
	m.panel.engine.help_button.pressed.emit()
	await _frames(2)
	var en: Array = _texts(m.panel.engine._engine_box) + [m.odds.title.text, m.odds.notes.text]
	m.odds.visible = false
	TranslationServer.set_locale("ko")
	var en_bad := en.filter(func(x): return _hangul.search(x) != null or x.begins_with("GARAGE_"))
	_report(en_bad.is_empty(), "④ en 정비소 판·[?] 창에 한글·키 없음 %s" % [en_bad])

	Engine.time_scale = 1.0
	root.remove_child(m)
	m.queue_free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## n 아래 화면에 보이는 글 (Label·Button, 빈 글 뺌)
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
