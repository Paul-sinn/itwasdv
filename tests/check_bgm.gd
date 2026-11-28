## v11 다듬기 13 U64 배경음 + 자동차 라디오 완료 기준 (docs/PROTOTYPE_V11.md "다듬기 13", "더함", "더함 2"). 진짜 게임 화면(main.tscn)에 진짜 클릭·키.
## 소리 자체는 못 들음 (화면 없는 실행 = 소리 장치 없음). 재생 위치·곡 id·크기 값으로 봄 → 들어 볼 것은 보고에
## ① 표·파일: 곡 12개 (시골 3·주택가 5·도시 4) = art/inbox/bgm 그대로·읽힘 (길이 1분 넘음), 효과음 2개, 라디오 그림 17장 = art/inbox/radio 그대로,
##    Feel.RADIO_* 자리 = radio_layout.json, 방송·맵 이름 ko·en
## ② 곡 차례: 보는 맵(시골) 곡 1 → 끝나기 BGM_FADE초 전 다음 곡으로 겹쳐 넘김 (두 곡이 같이 울림 → BGM_FADE 진짜 초 뒤 앞 곡 멈춤), 끝 곡 → 처음
## ③ 장(보는 맵)이 바뀌면 곡이 그 맵 목록으로 (창업 → 주택가 곡, 시골로 보기 → 시골 곡), 가게·작은 창에서도 끊기지 않음
## ④ F2 배속·게임 멈춤과 상관없음: 소리 빠르기 1, 재생 위치·겹쳐 넘기기는 진짜 초
## ⑤ [설정] 배경음 줄: 막대 기본 60%·켜짐, 막대 → 크기·설정 파일, 끄기 → 안 틂, 켜기 → 다시, 다시 켜도 값 그대로, [기본값으로]
## ⑥ 라디오: 음표 아이콘 ([설정] 왼쪽, 2배 그림, 꺼지면 꺼짐 그림) → 판 열림 (오른쪽 위, 960×540·1440×810 캔버스 안, 위 단추·왼쪽 위 판과 안 겹침, 그림 조각 다 그림),
##    다시 누르기·밖 누르기·Esc → 닫힘
## ⑦ 라디오 조작 (진짜 클릭·휠): 누름 단추 = 방송 자동·시골·주택가·도시 (안 가 본 장도)·다음 곡, 오른쪽 손잡이 = 방송 안 곡 넘기기 (바늘이 그 곡 눈금),
##    U64c: 손잡이 왼쪽 반 = 앞·오른쪽 반 = 다음 (그림 밖 3칸까지, 끌기·오른쪽 단추 없음), 마우스를 올리면 양옆 ◀ ▶, 휠 = 판 어디서나 곡 (소리 손잡이 위만 크기),
##    눈금 창 누르기 = 다음 곡, 왼쪽 손잡이 = 크기 (설정 막대와 같은 값), 불 고리 = 끄기/켜기, 눈금 창 글 ("주택가 방송 · 1번 곡", 꺼짐), 효과음 (치직·딸깍, 크기 = 배경음 × 0.06·0.3, U64b), 저장·되살림, en
## 출력: 기준마다 "[통과] …" / "[실패] …", 마지막 줄 "확인 N개 중 M개 통과" (실패 있으면 종료 코드 1). 진짜 저장·설정 파일은 안 건드림
##
## 실행:
##   <GODOT_CONSOLE> --headless --path <프로젝트> -s tests/check_bgm.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")
const Company = preload("res://scripts/core/company.gd")
const Save = preload("res://scripts/core/save.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Radio = preload("res://scripts/ui/radio.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_bgm.json"
const TEST_SETTINGS := "user://test_bgm_settings.cfg"
const BIG_SIZE := Vector2i(960, 540)
const RADIO_ART := ["radio_body", "radio_needle", "radio_button_up", "radio_button_down", "radio_lamp_on", "radio_lamp_off", "icon_music", "icon_music_off",
		"radio_knob_0", "radio_knob_1", "radio_knob_2", "radio_knob_3", "radio_knob_4", "radio_knob_5", "radio_knob_6", "radio_knob_7"]

var m: Node
var checks := 0
var fails := 0
var _now: PackedStringArray = []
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
	_files()
	_report("① 곡 12개 (시골 3·주택가 5·도시 4)·효과음 2개·라디오 그림 17장 = inbox 그대로, 곡이 읽힘, 라디오 자리 = radio_layout.json, 방송·맵 이름 ko·en")
	await _start()
	await _order()
	_report("② 보는 맵 곡 차례: 첫 곡 → 끝나기 %s초 전 다음 곡으로 겹쳐 넘김 (두 곡이 같이 울리다 앞 곡 멈춤) → 끝 곡 다음은 처음" % Feel.BGM_FADE)
	await _maps()
	_report("③ 보는 맵이 바뀌면 그 맵 곡으로 겹쳐 넘김 (창업 → 주택가, 시골로 보기 → 시골), 가게·작은 창에서도 같은 곡이 이어짐")
	await _speed()
	_report("④ F2 배속(×60)·게임 멈춤(×0)과 상관없이 소리 빠르기 1, 재생·겹쳐 넘기기는 진짜 초")
	await _settings()
	_report("⑤ [설정] 배경음 줄: 막대 기본 60%·켜짐, 막대·끄기·켜기 → 설정 파일, 끄면 안 틂, 다시 켜도 값 그대로, [기본값으로]")
	await _radio_open()
	_report("⑥ 음표 아이콘 ([설정] 왼쪽, 2배 그림, 꺼짐 그림) → 라디오 판 (오른쪽 위, 960×540·1440×810 캔버스 안, 위 단추·왼쪽 위 판과 안 겹침, 그림 조각), 다시 누르기·밖·Esc → 닫힘")
	await _radio_use()
	_report("⑦ 라디오: 누름 단추 = 방송 4개 + 다음 곡, 오른쪽 손잡이 = 곡 넘기기 (왼쪽 반 앞·오른쪽 반 다음·그림 밖 3칸·◀ ▶·휠은 판 어디서나·눈금 창·바늘), 왼쪽 손잡이 = 크기 (반쪽 누르기·그 위 휠, 설정과 같은 값), 불 = 끄기/켜기, 눈금 창 글, 효과음, 저장·되살림, en")

	Engine.time_scale = 1.0
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	print("확인 %d개 중 %d개 통과" % [checks, checks - fails])
	quit(1 if fails > 0 else 0)


## 게임을 켜고 큰 운전 화면 (진행은 멈춤. 배경음은 진짜 시계라 그대로)
func _start() -> void:
	Engine.time_scale = 1.0
	root.size = Feel.BACK_SMALL_CANVAS
	m = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode): root.size = Feel.BACK_SMALL_CANVAS * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else BIG_SIZE)
	m.state.rush_enabled = false
	await _frames(3)
	Engine.time_scale = 0.0
	await Walk.to_drive(self, m)
	await _frames(3)


# ---------------- ① ----------------

func _files() -> void:
	var counts := [Feel.BGM_MAPS["rural"].size(), Feel.BGM_MAPS["suburb"].size(), Feel.BGM_MAPS["downtown"].size()]
	_check(counts == [3, 5, 4] and Feel.RADIO_STATIONS == ["auto", "rural", "suburb", "downtown"], "곡 수 %s, 방송 %s" % [counts, Feel.RADIO_STATIONS])
	var bad := []
	for map: String in Feel.BGM_MAPS:
		for id: String in Feel.BGM_MAPS[map]:
			var got := FileAccess.get_file_as_bytes(Feel.BGM_DIR + id + ".mp3")
			var s := load(Feel.BGM_DIR + id + ".mp3") as AudioStream if ResourceLoader.exists(Feel.BGM_DIR + id + ".mp3") else null
			if got.is_empty() or got != FileAccess.get_file_as_bytes("res://art/inbox/bgm/%s.mp3" % id) or s == null or s.get_length() < 60.0:
				bad.append(id)
	for n: String in ["radio_static", "radio_click"]:
		var p := Feel.SFX_DIR + n + ".wav"
		if not ResourceLoader.exists(p) or FileAccess.get_file_as_bytes(p) != FileAccess.get_file_as_bytes("res://art/inbox/sfx/%s.wav" % n):
			bad.append(n)
	for n: String in RADIO_ART:
		var p := Feel.RADIO_DIR + n + ".png"
		if not ResourceLoader.exists(p) or FileAccess.get_file_as_bytes(p) != FileAccess.get_file_as_bytes("res://art/inbox/radio/%s.png" % n):
			bad.append(n)
	_check(bad.is_empty(), "없거나 inbox와 다른 파일·안 읽히는 곡 %s" % [bad])
	# Feel 자리 = 그림 담당 자리표
	var lay = JSON.parse_string(FileAccess.get_file_as_string(Feel.RADIO_DIR + "radio_layout.json"))
	var want := {
		"몸통": [Vector2(lay["body"]["w"], lay["body"]["h"]), Feel.RADIO_SIZE],
		"눈금 창": [Rect2(lay["dial"]["x"], lay["dial"]["y"], lay["dial"]["w"], lay["dial"]["h"]), Feel.RADIO_DIAL],
		"바늘": [[lay["needle"]["x_min"], lay["needle"]["y"], lay["needle"]["w"], lay["needle"]["h"], lay["needle"]["x_max"]],
				[Feel.RADIO_NEEDLE.position.x, Feel.RADIO_NEEDLE.position.y, Feel.RADIO_NEEDLE.size.x, Feel.RADIO_NEEDLE.size.y, Feel.RADIO_NEEDLE_END]],
		"손잡이": [[Vector2(lay["knob_volume"]["x"], lay["knob_volume"]["y"]), Vector2(lay["knob_channel"]["x"], lay["knob_channel"]["y"]), float(lay["knob"]["w"])],
				[Feel.RADIO_KNOBS["volume"], Feel.RADIO_KNOBS["channel"], Feel.RADIO_KNOB_SIZE]],
		"누름 단추": [lay["buttons"].map(func(b): return Vector2(b["x"], b["y"])) + [Vector2(lay["button"]["w"], lay["button"]["h"])],
				Feel.RADIO_BUTTONS + [Feel.RADIO_BUTTON_SIZE]],
		"불": [[Rect2(lay["lamp"]["x"], lay["lamp"]["y"], lay["lamp"]["w"], lay["lamp"]["h"]), Rect2(lay["lamp"]["click"][0], lay["lamp"]["click"][1], lay["lamp"]["click"][2], lay["lamp"]["click"][3])],
				[Feel.RADIO_LAMP, Feel.RADIO_LAMP_CLICK]],
		"음표": [Vector2(lay["icon"]["w"], lay["icon"]["h"]), Feel.RADIO_ICON],
	}
	var off := []
	for k: String in want:
		if str(want[k][0]) != str(want[k][1]):
			off.append("%s %s ≠ %s" % [k, want[k][0], want[k][1]])
	_check(off.is_empty(), "Feel 라디오 자리가 radio_layout.json과 다름 %s" % [off])
	var names := []
	for loc in ["ko", "en"]:
		TranslationServer.set_locale(loc)
		for st: String in Feel.RADIO_STATIONS:
			names.append(tr("RADIO_STATION_" + st.to_upper()))
		for map: String in Feel.BGM_MAPS:
			names.append(tr("RADIO_MAP_" + map.to_upper()))
	TranslationServer.set_locale("ko")
	_check(not names.any(func(x): return x.begins_with("RADIO_")) and not names.slice(names.size() / 2).any(func(x): return _hangul.search(x) != null), "방송·맵 이름 %s" % [names])


# ---------------- ② ----------------

func _order() -> void:
	var g = m.bgm
	var rural: Array = Feel.BGM_MAPS["rural"]
	_check(g.map_id == "rural" and g.track == rural[0] and g.players[0].playing and Prefs.get_value("audio/bgm_station") == "auto", "켜자마자 시골 첫 곡: 맵 %s 곡 '%s' 재생 %s" % [g.map_id, g.track, g.players[0].playing])
	var seen := [g.track]
	for i in rural.size():
		g.players[0].seek(g.players[0].stream.get_length() - Feel.BGM_FADE + 0.3)   # 끝나기 직전
		await _frames(3)
		var both: bool = g.players[0].playing and g.players[1].playing and g.fade < 1.0
		seen.append(g.track)
		await _real(Feel.BGM_FADE + 0.3)
		_check(both and not g.players[1].playing and g.fade == 1.0, "%d번째 넘기기: 두 곡 같이 %s, %s초 뒤 앞 곡 멈춤 %s (넘기는 정도 %.2f)" % [i + 1, both, Feel.BGM_FADE, not g.players[1].playing, g.fade])
	_check(seen == rural + [rural[0]], "곡 차례 %s (기대 %s + 처음)" % [seen, rural])
	print("    시골 곡 차례 %s" % [seen])


# ---------------- ③ ----------------

func _maps() -> void:
	var g = m.bgm
	var s = m.state
	s.money += Company.agency_price(m.balance)
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
	Company.found(m.balance, s)   # 주택가 장
	await _frames(3)
	var both: bool = g.players[1].playing
	_check(g.map_id == "suburb" and g.track == Feel.BGM_MAPS["suburb"][0] and both, "창업 뒤 맵 %s 곡 '%s', 겹쳐 넘김 %s" % [g.map_id, g.track, both])
	Company.set_view_map(s, "rural")   # 시골로 보기 (그림만)
	await _frames(3)
	_check(g.map_id == "rural" and g.track == Feel.BGM_MAPS["rural"][0], "시골로 보기 → 맵 %s 곡 '%s'" % [g.map_id, g.track])
	Company.set_view_map(s, "suburb")
	await _frames(3)
	var t0: String = g.track
	await Walk.open_building(self, m, "car_center")   # 가게
	await _frames(3)
	var shop_ok: bool = g.track == t0 and g.players[0].playing
	await Walk.to_small(self, m)   # 작은 창
	await _frames(3)
	var small_ok: bool = g.track == t0 and g.players[0].playing and not m.radio.visible
	_check(shop_ok and small_ok, "가게에서 곡 그대로 %s, 작은 창에서 곡 그대로 %s ('%s')" % [shop_ok, small_ok, g.track])
	await Walk.to_drive(self, m)
	await _frames(3)


# ---------------- ④ ----------------

func _speed() -> void:
	var g = m.bgm
	var rows := []
	for ts: float in [60.0, 0.0]:
		Engine.time_scale = ts
		g.skip(1)   # 새로 넘기기 시작
		await _frames(1)
		var p0: float = g.players[0].get_playback_position()
		await _real(0.6)
		var moved: float = g.players[0].get_playback_position() - p0
		rows.append("×%s: 0.6초 동안 재생 %.2f초, 넘기는 정도 %.2f" % [ts, moved, g.fade])
		_check(g.players[0].pitch_scale == 1.0 and AudioServer.playback_speed_scale == 1.0 and moved > 0.3 and moved < 1.0 and g.fade > 0.25 and g.fade < 0.75,
				"배속 ×%s: 빠르기 %s·%s, 재생 %.2f초, 넘기는 정도 %.2f" % [ts, g.players[0].pitch_scale, AudioServer.playback_speed_scale, moved, g.fade])
	Engine.time_scale = 0.0
	print("    %s" % [rows])


# ---------------- ⑤ ----------------

func _settings() -> void:
	var g = m.bgm
	Walk.click(self, m.settings_button.get_global_rect().get_center())
	await _frames(3)
	var st = m.settings
	var on_btn: Button = st.pref_buttons["audio/bgm_on"][true]
	var off_btn: Button = st.pref_buttons["audio/bgm_on"][false]
	_check(st.visible and st.bgm_slider.is_visible_in_tree() and st.bgm_slider.value == 60.0 and on_btn.button_pressed and m.canvas_rect.encloses(st.get_global_rect()),
			"설정 창 배경음 줄: 막대 %s (기대 60), 켜짐 %s, 창 %s 캔버스 안" % [st.bgm_slider.value, on_btn.button_pressed, st.get_global_rect()])
	st.bgm_slider.value = 30   # 막대 (진짜 끌기 대신 값: 신호는 같음)
	await _frames(3)
	_check(Prefs.get_value("audio/bgm_volume") == 30 and _cfg("audio", "bgm_volume") == 30 and is_equal_approx(g.players[0].volume_db, linear_to_db(0.3 * g.fade)),
			"막대 30 → 값 %s, 파일 %s, 소리 %.1f dB" % [Prefs.get_value("audio/bgm_volume"), _cfg("audio", "bgm_volume"), g.players[0].volume_db])
	Walk.click(self, off_btn.get_global_rect().get_center())
	await _frames(3)
	_check(g.track == "" and not g.players[0].playing and not g.players[1].playing and _cfg("audio", "bgm_on") == false and m.music_button.icon == Radio.icon(2, false),
			"끄기 → 곡 '%s' 재생 %s, 파일 %s, 음표 꺼짐 그림 %s" % [g.track, g.players[0].playing, _cfg("audio", "bgm_on"), m.music_button.icon == Radio.icon(2, false)])
	Walk.click(self, on_btn.get_global_rect().get_center())
	await _frames(3)
	_check(g.track != "" and g.players[0].playing and m.music_button.icon == Radio.icon(2, true), "켜기 → 곡 '%s'" % g.track)
	Walk.click(self, st.close_button.get_global_rect().get_center())
	await _frames(2)
	# 다시 켜도 그대로
	await _restart()
	_check(Prefs.get_value("audio/bgm_volume") == 30 and Prefs.get_value("audio/bgm_on") and m.bgm.track != "", "다시 켠 뒤 크기 %s 켜짐 %s 곡 '%s'" % [Prefs.get_value("audio/bgm_volume"), Prefs.get_value("audio/bgm_on"), m.bgm.track])
	# [기본값으로]
	Walk.click(self, m.settings_button.get_global_rect().get_center())
	await _frames(3)
	Walk.click(self, m.settings.defaults_button.get_global_rect().get_center())
	await _frames(3)
	_check(Prefs.get_value("audio/bgm_volume") == 60 and m.settings.bgm_slider.value == 60.0 and Prefs.get_value("audio/bgm_station") == "auto", "[기본값으로] 크기 %s 막대 %s" % [Prefs.get_value("audio/bgm_volume"), m.settings.bgm_slider.value])
	Walk.click(self, m.settings.close_button.get_global_rect().get_center())
	await _frames(2)


# ---------------- ⑥ ----------------

func _radio_open() -> void:
	var r = m.radio
	var mb: Button = m.music_button
	for size: Vector2i in [BIG_SIZE, Vector2i(1440, 810)]:
		root.size = size
		await _frames(3)
		var sb: Rect2 = m.settings_button.get_global_rect()
		var b := mb.get_global_rect()
		_check(mb.is_visible_in_tree() and b.end.x <= sb.position.x and absf(b.get_center().y - sb.get_center().y) <= 1.0 and mb.icon.get_size() == Feel.RADIO_ICON * 2.0
				and (not m.map_button.visible or not b.intersects(m.map_button.get_global_rect())),
				"%s 음표 %s (설정 %s, 그림 %s)" % [size, b, sb, mb.icon.get_size()])
		Walk.click(self, b.get_center())
		await _frames(3)
		var rr: Rect2 = r.get_global_rect()
		var plate: Rect2 = m.town.hud_plate.get_global_rect()
		var tops := [m.small_button, m.settings_button, mb, m.map_button].filter(func(c): return c.is_visible_in_tree() and rr.intersects(c.get_global_rect()))
		_check(r.visible and m.canvas_rect.encloses(rr) and rr.size == Feel.RADIO_SIZE * 2.0 and absf(rr.end.x - m.small_button.get_global_rect().end.x) <= 1.0
				and tops.is_empty() and not rr.intersects(plate),
				"%s 라디오 %s (캔버스 %s, 왼쪽 위 판 %s, 겹친 위 단추 %d개)" % [size, rr, m.canvas_rect, plate, tops.size()])
		var art: Array = ["radio_body", "radio_needle", "radio_button_up", "radio_button_down", "radio_lamp_on"].filter(func(n): return not r.drawn.has(n))
		_check(art.is_empty() and not r.drawn.keys().any(func(k): return String(k).begins_with("shape:")), "%s 안 그린 조각 %s, 그린 것 %s" % [size, art, r.drawn.keys()])
		Walk.click(self, b.get_center())
		await _frames(2)
		_check(not r.visible, "%s 음표 다시 → 안 닫힘" % size)
	root.size = BIG_SIZE
	await _frames(3)
	Walk.click(self, m.music_button.get_global_rect().get_center())
	await _frames(2)
	Walk.click(self, m.canvas_rect.position + m.canvas_rect.size * Vector2(0.5, 0.55))   # 운전 화면 가운데
	await _frames(2)
	var outside: bool = not r.visible
	Walk.click(self, m.music_button.get_global_rect().get_center())
	await _frames(2)
	Walk.key(self, KEY_ESCAPE)
	await _frames(2)
	_check(outside and not r.visible and m.is_full(), "밖 누르기 → 닫힘 %s, Esc → 닫힘 %s (큰 화면 그대로 %s)" % [outside, not r.visible, m.is_full()])


# ---------------- ⑦ ----------------

func _radio_use() -> void:
	var r = m.radio
	var g = m.bgm
	Walk.click(self, m.music_button.get_global_rect().get_center())
	await _frames(2)
	# 누름 단추: 방송
	var rows := []
	for i in Feel.RADIO_STATIONS.size():
		var order: int = [2, 3, 1, 0][i]   # 주택가 → 도시 → 시골 → 자동
		Walk.click(self, r.button_global(order))
		await _frames(3)
		var st: String = Feel.RADIO_STATIONS[order]
		var list: Array = Feel.BGM_MAPS[g.station_map()]
		rows.append("%s '%s' '%s'" % [st, g.track, r.dial_label.text])
		_check(Prefs.get_value("audio/bgm_station") == st and _cfg("audio", "bgm_station") == st and list.has(g.track) and g.sfx_player.stream == load(Feel.SFX_DIR + "radio_static.wav")
				and is_equal_approx(g.sfx_player.volume_db, linear_to_db(Prefs.get_value("audio/bgm_volume") / 100.0 * 0.06))   # U64b 치직 = 배경음 × 0.06
				and (st == "auto" or (g.station_map() == st and r.dial_label.text == tr("RADIO_DIAL") % [tr("RADIO_STATION_" + st.to_upper()), list.find(g.track) + 1])),
				"단추 %d → 방송 %s (파일 %s) 곡 '%s' 글 '%s' 효과음 %s %.1f dB" % [order, Prefs.get_value("audio/bgm_station"), _cfg("audio", "bgm_station"), g.track, r.dial_label.text, g.sfx_player.stream, g.sfx_player.volume_db])
	print("    방송: %s" % [rows])
	# 오른쪽 손잡이 (U64c: 왼쪽 반 = 앞 곡, 오른쪽 반 = 다음 곡, 그림 밖 RADIO_KNOB_HIT_PAD칸까지, 끌기·오른쪽 단추 없음)·휠 (판 어디서나)·눈금 창·
	# 다음 곡 단추: 지금 방송(자동 = 주택가) 안 곡 넘기기, 바늘, 손잡이 그림 한 칸씩
	var list: Array = g.playlist()
	var i0: int = list.find(g.track)
	var ck: Vector2 = r.knob_global("channel")
	var q: float = Feel.RADIO_KNOB_SIZE / 4.0 * r._k   # 손잡이 반의 가운데
	var edge: float = (Feel.RADIO_KNOB_SIZE / 2.0 + Feel.RADIO_KNOB_HIT_PAD - 0.5) * r._k   # 그림 밖 넓이 끝 바로 안
	var out: float = (Feel.RADIO_KNOB_SIZE / 2.0 + Feel.RADIO_KNOB_HIT_PAD + 1.0) * r._k   # 넓이 바로 밖 (몸통)
	var body: Vector2 = r.global_position + Vector2(40, 52) * r._k   # 스피커 살 (손잡이·단추·불이 아닌 곳)
	var steps := [["오른쪽 반 누르기", func(): Walk.click(self, ck + Vector2(q, 0)), 1], ["왼쪽 반 누르기", func(): Walk.click(self, ck - Vector2(q, 0)), -1],
			["그림 밖 오른쪽 끝", func(): Walk.click(self, ck + Vector2(edge, 0)), 1], ["그림 밖 왼쪽 끝", func(): Walk.click(self, ck - Vector2(edge, 0)), -1],
			["넓이 밖 몸통 (그대로)", func(): Walk.click(self, ck + Vector2(out, 0)), 0],
			["몸통에서 휠 위", func(): _wheel(body, true), 1], ["손잡이 위 휠 아래", func(): _wheel(ck, false), -1],
			["눈금 창 누르기", func(): Walk.click(self, r.global_position + Feel.RADIO_DIAL.get_center() * r._k), 1],
			["다음 곡 단추", func(): Walk.click(self, r.button_global(4)), 1],
			["오른쪽 단추 (없앰, 그대로)", func(): Walk.click(self, ck + Vector2(q, 0), MOUSE_BUTTON_RIGHT), 0],
			["끌기 (없앰, 누른 한 칸만)", func(): _drag(ck + Vector2(q, 0), Vector2(Feel.RADIO_KNOB_SIZE * 3.0 * r._k, 0)), 1]]
	var want := i0
	for s: Array in steps:
		var turns0: int = r.knob_turns
		s[1].call()
		want = (want + s[2] + list.size()) % list.size()
		await _real(Feel.RADIO_NEEDLE_SECONDS + 0.1)
		_check(g.track == list[want] and is_equal_approx(r.needle_x, Radio.needle_at(want, list.size())) and r.knob_turns - turns0 == s[2]
				and r.dial_label.text == tr("RADIO_DIAL_AUTO") % [tr("RADIO_MAP_" + g.station_map().to_upper()), want + 1],
				"%s → 곡 '%s' (기대 '%s'), 바늘 %.1f (기대 %.1f), 손잡이 %+d칸 (기대 %+d), 글 '%s'" % [s[0], g.track, list[want], r.needle_x, Radio.needle_at(want, list.size()),
				r.knob_turns - turns0, s[2], r.dial_label.text])
	# U64c 마우스를 손잡이에 올리면 양옆 ◀ ▶, 몸통이면 없음
	_move(ck + Vector2(q, 0))
	await _frames(2)
	var hint_on: bool = r.hover_knob == "channel" and r._hover_next and r.drawn.has("hint:channel")
	_move(r.knob_global("volume") - Vector2(q, 0))
	await _frames(2)
	var hint_vol: bool = r.hover_knob == "volume" and not r._hover_next and r.drawn.has("hint:volume") and not r.drawn.has("hint:channel")
	_move(body)
	await _frames(2)
	_check(hint_on and hint_vol and r.hover_knob == "" and not r.drawn.keys().any(func(n): return String(n).begins_with("hint:")),
			"손잡이에 마우스 → ◀ ▶ (채널 %s, 소리 %s), 몸통 → 없음 (%s)" % [hint_on, hint_vol, r.hover_knob])
	# 왼쪽 손잡이 = 크기 (설정 막대와 같은 값): 오른쪽 반 = 크게, 왼쪽 반 = 작게, 그 위 휠 = 크기 (곡은 그대로)
	var vk: Vector2 = r.knob_global("volume")
	var track0: String = g.track
	Walk.click(self, vk + Vector2(q, 0))
	await _frames(2)
	var up: int = Prefs.get_value("audio/bgm_volume")
	Walk.click(self, vk - Vector2(q, 0))
	await _frames(2)
	var left: int = Prefs.get_value("audio/bgm_volume")
	_wheel(vk, false)
	await _frames(2)
	var down: int = Prefs.get_value("audio/bgm_volume")
	m.open_settings()
	await _frames(2)
	_check(up == 70 and left == 60 and down == 50 and g.track == track0 and _cfg("audio", "bgm_volume") == 50 and m.settings.bgm_slider.value == 50.0,
			"크기 손잡이: 오른쪽 반 → %d (기대 70), 왼쪽 반 → %d (기대 60), 그 위 휠 아래 → %d (기대 50), 곡 '%s' (그대로 '%s'), 파일 %s, 설정 막대 %s" % [
			up, left, down, g.track, track0, _cfg("audio", "bgm_volume"), m.settings.bgm_slider.value])
	m.close_settings()
	await _frames(2)
	if not r.visible:
		Walk.click(self, m.music_button.get_global_rect().get_center())
		await _frames(2)
	# 불 고리 = 끄기/켜기 (딸깍, 크기 = 배경음 × 0.3)
	Walk.click(self, r.lamp_global())
	await _frames(3)
	var off_ok: bool = not Prefs.get_value("audio/bgm_on") and g.track == "" and r.dial_label.text == tr("RADIO_OFF") and g.sfx_player.stream == load(Feel.SFX_DIR + "radio_click.wav") \
			and is_equal_approx(g.sfx_player.volume_db, linear_to_db(0.5 * 0.3)) and r.drawn.has("radio_lamp_off")   # U64b 딸깍 = 배경음 × 0.3
	Walk.click(self, r.lamp_global())
	await _frames(3)
	_check(off_ok and Prefs.get_value("audio/bgm_on") and g.track != "" and r.drawn.has("radio_lamp_on"), "불 → 꺼짐 %s ('%s'), 다시 → 켜짐 '%s'" % [off_ok, r.dial_label.text, g.track])
	# 저장·되살림: 도시 방송·크기 50
	Walk.click(self, r.button_global(3))
	await _frames(3)
	await _restart()
	_check(Prefs.get_value("audio/bgm_station") == "downtown" and Prefs.get_value("audio/bgm_volume") == 50 and Feel.BGM_MAPS["downtown"].has(m.bgm.track),
			"다시 켠 뒤 방송 %s 크기 %s 곡 '%s'" % [Prefs.get_value("audio/bgm_station"), Prefs.get_value("audio/bgm_volume"), m.bgm.track])
	# en
	TranslationServer.set_locale("en")
	Walk.click(self, m.music_button.get_global_rect().get_center())
	await _frames(3)
	var en: String = m.radio.dial_label.text
	_check(_hangul.search(en) == null and en.begins_with("City FM"), "en 눈금 창 '%s'" % en)
	TranslationServer.set_locale("ko")
	Prefs.set_value("audio/bgm_station", "auto")


# ---------------- 도구 ----------------

func _restart() -> void:
	root.remove_child(m)
	m.queue_free()
	await process_frame
	await _start()


func _cfg(section: String, key: String) -> Variant:
	var cfg := ConfigFile.new()
	cfg.load(TEST_SETTINGS)
	return cfg.get_value(section, key, null)


## U64c 끌기 (누름 → 4번 나눠 움직임 → 뗌): 끌기는 없앰 = 누른 한 칸만
func _drag(from: Vector2, by: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = from
	e.global_position = from
	root.push_input(e)
	for i in 4:
		var mv := InputEventMouseMotion.new()
		mv.position = from + by * (i + 1) / 4.0
		mv.global_position = mv.position
		mv.relative = by / 4.0
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(mv)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = from + by
	up.global_position = up.position
	root.push_input(up)


func _move(pos: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	root.push_input(mv)


func _wheel(pos: Vector2, up: bool) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		root.push_input(e)


## 진짜 초 기다리기 (진행이 멈춰 있어도)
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
		for x in _now:
			print("    - " + x)
	_now.clear()
