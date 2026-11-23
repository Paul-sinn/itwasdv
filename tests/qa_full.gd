## v11 C8 끝까지 가 보기: 진짜 main.tscn을 새 게임부터, 가볍게 하는 유저처럼 진짜 클릭으로 도시 1위(출시 엔딩)까지 빨리 감기.
## v11 C9 장: 창업 → 주택가 1위 → [도시 진출] (순위 화면 버튼, 확인 창 포함. 버튼이 없으면 Company.advance로 넘기고 막힌 곳에 적음) → 도시 1위.
##   1위 축하·엔딩 창이 뜨면 [계속하기]를 누름
## 확인 스크립트가 아니라 측정 도구 (보고는 _reports/qa_full.md). 진짜 저장·설정 파일은 안 건드림 (user://test_qa_full*).
##
## 실행 (--fixed-fps 60: 한 프레임 = 진짜 1/60초 × 배속):
##   <GODOT_CONSOLE> --headless --path <프로젝트> --fixed-fps 60 -s tests/qa_full.gd [-- --hours=2.5 --days=120 --scale=1500 --limit=560 --resume]
##   hours = 하루 켜 두는 게임 시간, days = 최대 날, scale = 달리는 동안 배속, limit = 진짜 초 (넘으면 그날 밤까지 저장하고 거기까지 보고)
##   --resume = 지난번 limit로 멈춘 곳(시험 저장 + user://test_qa_full_run.json 기록)부터 이어서 (명령 하나가 10분을 못 넘는 환경용)
##
## 하루: 켜 둔 hours시간 (달리는 동안 scale배속. 살펴볼 때는 게임 시간을 멈추고 클릭) → 저장 → main을 닫고 저장 파일 시각을
##   나머지 시간만큼 앞으로 → 다음 날 시각으로 main을 다시 띄움 (= 꺼둔 동안 수익·복귀 요약이 진짜 경로로)
## 유저 (tools/tune_sim.py 가볍게 유저와 같은 규칙, 다른 점은 맨 아래):
##   처음 켜 둔 3시간은 게임 1분마다, 그 뒤 30분마다 살펴봄. 번 돈의 20%는 세팅 몫, 개인 기사일 때 나머지의 50%는 창업 자금
##   살펴보기 순서: 능력치(돈벌이: 친절 → 협상 → 상하차) → 할 일이 시키는 사기(스페어·창고·야간팀·업그레이드) → 세팅(가장 낮은 등급 부품,
##   등급이 오르면 새 것) → 창고·야간팀·업그레이드(값 ≤ 하루 수입) → 창업 → 보조 트럭 → 주간 예고 전화(토요일, 지났으면 오늘) →
##   봉투(NPC 창 열고 닫음, 보험 안 듦, 복권 안 긁음) → 강화(가장 낮은 트럭, 퍼질 수 있는데 스페어가 없으면 스페어부터)
##   달리는 중 급송 벨 → 받음. 노선은 자동(기본) 그대로. 미니게임은 안 함
##   sim과 다른 점: 방문 날까지 돈을 모으지 않음, 급송을 다 받음(sim 50%), 세팅 고르기는 등급으로만 (값 비교 안 함)
## v11 C10 페르소나 (--persona=p1|p2a|p2b|p3, 지시서 v11 C10 [초안]): 요일별 켜 둔 시간·살펴보는 때·돈 쓰는 법만 바꿈 (그 밖은 위 유저 그대로, 미니게임 안 함)
##   p1 대학생: 월·수·금 2시간, 나머지 4시간. 켤 때 + 25분마다 + 끄기 1분 전
##   p2a 직장인(켜 두고 출근): 매일 20시간 켜 둠, 마지막 1시간(저녁)만 10분마다 살펴봄
##   p2b 직장인(주말 몰아서): 평일 1시간 (켤 때·끄기 1분 전만, 능력치·전화·봉투만 = 돈은 모음), 주말 5시간 30분마다
##   p3 게이머: 매일 10시간, 5분마다. 보조 트럭을 지금 살 수 있으면 트럭 값을 모음 (+18부터는 강화를 멈춤)
##   시작 저장 (--snap=1,3,7,14,21,30): N일을 다 보낸 다음 날 아침 켜기 직전 저장을 data/debug_starts/<페르소나>_d<N>.json으로
##   (+ "debug_off_seconds" = 그 밤 꺼 둔 초, "debug_summary" = 단계·장·시간당 등 요약. 불러오기는 Save.load_debug_start).
##   달력은 오늘보다 앞 월요일 9시에서 시작 (저장 날짜가 미래가 되지 않게)
extends SceneTree

const MAIN_SCENE := "res://scenes/main.tscn"
const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Walk = preload("res://tests/ui_walk.gd")

const TEST_SAVE := "user://test_qa_full.json"
const TEST_SETTINGS := "user://test_qa_full_settings.cfg"
const RUN_FILE := "user://test_qa_full_run.json"   ## --resume용: 멈춘 날까지의 기록
## 이어서 할 때 다시 읽는 기록 칸 (이 스크립트 변수 이름 그대로)
const RUN_KEYS := ["day", "on_total", "money_last", "fund", "set_fund", "stages", "stage_order", "last_new", "gaps", "idle_from", "last_off", "last_summary",
		"blocks", "block_keys", "routes_seen", "villages_seen", "counts", "ms", "now0", "sig_prev"]
const DAY := 86400
const SET_SHARE := 0.2        ## 번 돈 중 세팅 몫 (tune_sim SETTING_SHARE)
const SAVE_SHARE := 0.5       ## 개인 기사일 때 강화 몫 중 창업 자금 (tune_sim SAVE_SHARE)
const FIRST_HOURS := 3.0      ## 처음 켜 둔 이 시간은 자주 살펴봄
const FIRST_STEP := 60.0      ## 그동안 살펴보는 간격 (게임 초)
const CHECK_STEP := 1800.0    ## 그 뒤 간격
const GAP_LIMIT := 600.0      ## "할 일이 비는 구간" 기준 (켜 둔 게임 초, 10분)
const IDLE_LIMIT := 7200.0    ## 살펴봐도 누를 게 없는 상태가 이만큼(켜 둔 게임 초) 이어지면 막힌 곳
const ABILITY_ORDER := ["kind", "nego", "unload"]   ## tune_sim 돈벌이 빌드
const SAT := 5
## v11 C10 페르소나: hours = 요일(월~일)별 켜 둔 시간, step = 살펴보는 간격(게임 초), from = 그날 처음 살펴보는 켜 둔 시간(시),
## end = 끄기 1분 전에 한 번 더, hold = 그 요일엔 돈을 안 씀 (켤 때·끌 때만 살펴봄), payback = 살 수 있는 보조 트럭이 있으면 +18부터 강화를 멈춤
const PERSONAS := {
	"p1": { "hours": [2.0, 4.0, 2.0, 4.0, 2.0, 4.0, 4.0], "step": 1500.0, "end": true },
	"p2a": { "hours": [20.0, 20.0, 20.0, 20.0, 20.0, 20.0, 20.0], "step": 600.0, "from": 19.0 },
	"p2b": { "hours": [1.0, 1.0, 1.0, 1.0, 1.0, 5.0, 5.0], "step": 1800.0, "end": true, "hold": [true, true, true, true, true, false, false] },
	"p3": { "hours": [10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0], "step": 300.0, "payback": true },
}
const SNAP_DIR := "res://data/debug_starts"


## 오류·경고를 모으는 기록기 (error_watch.gd와 달리 멈추지 않고 끝에 보고)
class Watch extends Logger:
	var errors := PackedStringArray()
	var warnings := PackedStringArray()
	var _lock := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var what := "%s (%s:%d)" % [rationale if rationale != "" else code, file, line]
		_lock.lock()
		if error_type == ERROR_TYPE_WARNING:
			warnings.append(what)
		else:
			errors.append(what)
		_lock.unlock()


var b: Balance
var m: Node
var watch := Watch.new()
var hours := 2.5
var max_days := 120
var scale := 1500.0
var resume := false
var persona := ""             ## C10 --persona ("" = 가볍게 유저)
var snaps: Array = []         ## C10 --snap 날 목록 (N일을 보낸 다음 날 아침 저장을 남김)
var last_off := 0.0           ## 지난밤 꺼 둔 게임 초 (시작 저장의 debug_off_seconds)
var last_summary := {}        ## 지난밤 끌 때 요약 (시작 저장의 debug_summary)
var limit_ms := 560000
var started_ms := 0
var now0 := 0
var day := 0                  ## 0 = 1일째
var on_t := 0.0               ## 오늘 켜 둔 게임 초
var on_total := 0.0           ## 지금까지 켜 둔 게임 초
var money_last := 0          ## 지난 살펴보기 끝의 내 돈 − 아직 안 낸 기름값 (v11 C4: 기름값은 몇 바퀴마다 한꺼번에 빠져서)
var look_last := 0.0          ## 지난 살펴보기 때 오늘 켜 둔 게임 초
var fund := 0.0               ## 창업 자금
var set_fund := 0.0           ## 세팅 몫
var done := false
var cut := ""                 ## 다 못 가고 멈춘 이유

var stages := {}              ## 이름 → [날, 켜 둔 시간 합(시), 그날 켜 둔 시간(시)] (처음 된 때)
var stage_order: Array = []
var sig_prev: Array = []
var last_new := 0.0           ## 마지막으로 새로운 것이 생긴 켜 둔 시간 (on_total)
var gaps: Array = []          ## [날, 시작(켜 둔 시간 합, 시), 길이(분)]
var idle_from := -1.0         ## 누를 게 없던 살펴보기가 시작된 켜 둔 시간 (−1 = 아님)
var blocks: Array = []        ## [책임 후보, 날, 내용] (책임은 보고에서 다시 나눔)
var block_keys := {}          ## 같은 막힌 곳은 한 번만 (처음 날)
var routes_seen := {}         ## 노선 id → 처음 본 날
var villages_seen := {}       ## 옆 화면 마을 번호 → 처음 본 날 (사이 구간 표지판)
var ms := { "launch": 0, "drive": 0, "look": 0, "off": 0 }   ## 진짜 시간이 어디에 드나 (밀리초)
var counts := { "checks": 0, "idle_checks": 0, "presses": 0, "spares": 0, "rolls": 0, "depot": 0, "upgrades": 0, "abilities": 0,
		"helpers": 0, "calls": 0, "letters": 0, "rush": 0, "no_money": 0, "launches": 0 }


func _initialize() -> void:
	OS.add_logger(watch)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	for a in OS.get_cmdline_user_args():
		if a == "--resume":
			resume = true
		var kv: PackedStringArray = a.trim_prefix("--").split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"hours": hours = float(kv[1])
			"days": max_days = int(kv[1])
			"scale": scale = float(kv[1])
			"limit": limit_ms = int(kv[1]) * 1000
			"persona": persona = kv[1]
			"snap": snaps = Array(kv[1].split(",")).map(func(x): return int(x))
	if persona != "" and not PERSONAS.has(persona):
		print("qa_full: 모르는 페르소나 %s (%s)" % [persona, PERSONAS.keys()])
		quit(2)
		return
	started_ms = Time.get_ticks_msec()
	TranslationServer.set_locale("ko")
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)
	b = Balance.load_file()
	now0 = Time.get_unix_time_from_datetime_dict({ "year": 2026, "month": 11, "day": 23, "hour": 9, "minute": 0, "second": 0 })   # 월요일 9시 (현지)
	if persona != "":   # 시작 저장은 오늘 불러오므로 달력을 오늘보다 앞으로: (max_days + 7)일 전 그 주 월요일 9시
		var today := Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())
		var start := today - (max_days + 7) * DAY
		start -= Master.weekday(start) * DAY
		now0 = start - posmod(start, DAY) + 9 * 3600
	var before_ms := 0
	if resume and FileAccess.file_exists(RUN_FILE):
		var run = str_to_var(FileAccess.get_file_as_string(RUN_FILE))
		for k: String in RUN_KEYS:
			set(k, run[k])
		day = int(day)
		before_ms = int(ms.get("total", 0))
		print("qa_full: %d일째부터 이어서" % (day + 1))
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
		Save.delete_file(TEST_SAVE)
	started_ms -= before_ms   # 진짜 시간 합은 이어서 셈 (limit는 이번 실행만)
	print("qa_full: %s, 최대 %d일, 배속 %s, 시작 요일 %d (0 = 월)%s" % ["페르소나 %s %s" % [persona, PERSONAS[persona]] if persona != "" else "하루 %s시간 켜 둠" % hours,
			max_days, scale, Master.weekday(now0), ", 시작 저장 %s일 뒤" % [snaps] if not snaps.is_empty() else ""])
	var run_start := Time.get_ticks_msec()
	while day < max_days and not done and cut == "":
		if snaps.has(day) and day > 0:
			_snapshot()
		var t := Time.get_ticks_msec()
		await _launch()
		ms["launch"] += Time.get_ticks_msec() - t
		await _play_day()
		if done or cut != "":
			break
		t = Time.get_ticks_msec()
		await _go_off()
		ms["off"] += Time.get_ticks_msec() - t
		day += 1
		if Time.get_ticks_msec() - run_start > limit_ms and day < max_days:
			cut = "진짜 시간 %d초를 넘어 %d일째 밤에 멈춤 (--resume으로 이어서)" % [limit_ms / 1000, day]
			_save_run()
	if snaps.has(day) and day > 0 and not done and cut == "":   # 마지막 날 (--days = 마지막 --snap)
		_snapshot()
	if not done and cut == "":
		cut = "최대 %d일 안에 도시 1위를 못 함" % max_days
	_report()
	Engine.time_scale = 1.0
	quit(0 if done and watch.errors.is_empty() else 1)


# ---------------- 하루 ----------------

func _launch() -> void:
	Engine.time_scale = 0.0
	m = load(MAIN_SCENE).instantiate()
	root.size = m.small_canvas()
	m.save_path = TEST_SAVE
	m.now_local_override = now0 + day * DAY
	m.suspense_scale = 0.0   # 강화·돌리기 뜸 없이 (클릭 경로는 그대로)
	root.add_child(m)
	m.screen.mode_changed.connect(func(mode):
		root.size = m.small_canvas() * m.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	if m.town.side != null:
		m.town.side.sign_passed.connect(func(v): if not villages_seen.has(v): villages_seen[v] = day + 1)
	counts["launches"] += 1
	await Walk.frames(self, 3)
	look_last = 0.0
	if day == 0:
		money_last = m.state.money - m.state.fuel_due
		sig_prev = _sig()


func _play_day() -> void:
	on_t = 0.0
	var h_end := _hours_today() * 3600.0
	var next_look := _first_look()
	while on_t < h_end:
		pass
		if on_t >= next_look:
			Engine.time_scale = 0.0
			var t := Time.get_ticks_msec()
			await _look()
			ms["look"] += Time.get_ticks_msec() - t
			next_look = _next_look(h_end)
			if done:
				return
		Engine.time_scale = scale
		m.now_local_override = now0 + day * DAY + int(on_t)
		await process_frame
		var dt: float = m.get_process_delta_time()
		on_t += dt
		on_total += dt
		if Rush.is_ringing(m.state) and m.view == m.View.DRIVE and on_t >= _first_look() and not _holding():   # 페르소나는 보는 동안만 받음
			Walk.click(self, m.town.rush_button.get_global_rect().get_center())
			await process_frame
			if not Rush.is_ringing(m.state):
				counts["rush"] += 1
		_progress()
		if done:
			return


## 꺼 둠: 저장 → main 닫기 → 저장 시각을 (24 − hours)시간 앞으로 (다음에 띄우면 그만큼 꺼둔 동안)
func _go_off() -> void:
	Engine.time_scale = 0.0
	last_off = (24.0 - _hours_today()) * 3600.0
	last_summary = _summary()
	m._save()
	root.remove_child(m)
	m.queue_free()
	await process_frame
	var path := ProjectSettings.globalize_path(TEST_SAVE)
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY:
		_block("계산", "저장 파일을 못 읽음 (%d일째 밤)" % (day + 1))
		cut = "저장 파일이 깨짐"
		return
	d["saved_at_utc"] = Time.get_datetime_string_from_unix_time(int(Time.get_unix_time_from_system()) - int(last_off))
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d, "  ", false, true))
	f.close()


# ---------------- 살펴보기 ----------------

func _look() -> void:
	var s: GameState = m.state
	counts["checks"] += 1
	var earned := s.money - s.fuel_due - money_last
	if earned > 0:
		set_fund += earned * SET_SHARE
		if s.company_stage == GameState.SOLO:
			fund += earned * (1.0 - SET_SHARE) * SAVE_SHARE
	elif on_t - look_last >= 600.0:
		counts["no_money"] += 1
		_block("계산", "켜 둔 10분 넘게 돈이 안 늘어남 (%d일째 켜 둔 %.1f시간, 번 돈 %d)" % [day + 1, on_t / 3600.0, earned])
	look_last = on_t
	var acted := 0
	if _holding():   # p2b 평일: 돈은 모으고 능력치·전화·봉투만
		acted += await _abilities()
		acted += await _visitors()
		if m.screen.mode == ScreenMode.Mode.FULL:
			await _clear()
			await Walk.to_small(self, m)
		money_last = s.money - s.fuel_due
		_progress()
		return
	acted += await _abilities()
	acted += await _quest_buy()
	acted += await _settings()
	acted += await _depot()
	acted += await _found()
	acted += await _advance()
	acted += await _helpers()
	acted += await _visitors()
	acted += await _enhance()
	if m.screen.mode == ScreenMode.Mode.FULL:
		await _clear()
		await Walk.to_small(self, m)
	money_last = s.money - s.fuel_due
	fund = minf(fund, float(s.money))
	set_fund = clampf(set_fund, 0.0, maxf(0.0, s.money - fund))
	if acted == 0:
		counts["idle_checks"] += 1
		if idle_from < 0.0:
			idle_from = on_total
		elif on_total - idle_from >= IDLE_LIMIT:
			_block("계산", "살펴봐도 누를 게 없음 %.1f시간째 (%d일째. 강화 %s원 모자람 · 할 일 '%s')" % [(on_total - idle_from) / 3600.0, day + 1,
					_need_text(), m._quest_line()], "idle%d" % int(idle_from))
	else:
		idle_from = -1.0
	if Quest.current(b, s).is_empty():
		_stage("할 일 목록 끝")
	_progress()


## 오늘 켜 두는 시간 (페르소나면 요일별)
func _hours_today() -> float:
	return PERSONAS[persona]["hours"][Master.weekday(now0 + day * DAY)] if persona != "" else hours


## 오늘 돈을 안 쓰는 날인가 (p2b 평일)
func _holding() -> bool:
	return persona != "" and PERSONAS[persona].get("hold", [false, false, false, false, false, false, false])[Master.weekday(now0 + day * DAY)]


## 그날 처음 살펴보는 켜 둔 게임 초
func _first_look() -> float:
	return PERSONAS[persona].get("from", 0.0) * 3600.0 if persona != "" else 0.0


## 방금 살펴본 뒤 다음에 살펴볼 켜 둔 게임 초 (h_end = 그날 끄는 때)
func _next_look(h_end: float) -> float:
	if persona == "":
		return on_t + (FIRST_STEP if on_total < FIRST_HOURS * 3600.0 else CHECK_STEP)
	var p: Dictionary = PERSONAS[persona]
	var nxt := INF if _holding() else on_t + float(p["step"])
	if p.get("end", false) and on_t < h_end - 60.0:
		nxt = minf(nxt, h_end - 60.0)
	return nxt


## 끌 때 요약 (시작 저장 고르는 화면용): 페르소나·날·장·단계·트럭·돈·시간당 내 돈·켜 둔 시간 합
func _summary() -> Dictionary:
	var s: GameState = m.state
	return { "persona": persona, "day": day + 1, "chapter": Company.chapter(s), "chapter_id": Company.chapter_id(b, s), "rank": Company.rank(b, s),
			"star": s.truck(0).star, "trucks": s.trucks.size(), "money": s.money, "hourly_net": Company.hourly_net(b, s),
			"on_hours": snappedf(on_total / 3600.0, 0.01), "driver_level": s.driver_level }


## 시작 저장: 지금 시험 저장(지난밤 끈 그대로) + 꺼 둔 초 + 요약 → data/debug_starts/<페르소나>_d<보낸 날>.json
func _snapshot() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path(TEST_SAVE)))
	if typeof(d) != TYPE_DICTIONARY:
		_block("계산", "시작 저장: 시험 저장을 못 읽음 (%d일 뒤)" % day)
		return
	d["debug_off_seconds"] = int(last_off)
	d["debug_summary"] = last_summary
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SNAP_DIR))
	var path := "%s/%s_d%d.json" % [SNAP_DIR, persona if persona != "" else "light", day]
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d, "  ", false, true))
	f.close()
	print("시작 저장: %s (%s)" % [path, last_summary])


## 강화에 쓸 수 있는 돈 = 돈 − 창업 자금 − 세팅 몫
func _budget() -> int:
	return maxi(0, m.state.money - int(fund) - int(set_fund))


func _abilities() -> int:
	var s: GameState = m.state
	var n := 0
	while Ability.points_left(s) > 0 and n < 60:
		var pick := ""
		for id: String in ABILITY_ORDER + Ability.ids(b):
			if pick == "" and Ability.can_add(b, s, id):
				pick = id
		if pick == "":
			break
		await _open_tab("depot", "driver")
		var btn: Button = m.panel.driver.add_buttons.get(pick)
		var before := Ability.points(s, pick)
		if btn == null or btn.disabled or not btn.is_visible_in_tree():
			_block("화면", "능력치 포인트가 남았는데 [+] (%s)를 누를 수 없음" % pick)
			break
		Walk.click(self, btn.get_global_rect().get_center())
		await Walk.frames(self, 2)
		if Ability.points(s, pick) == before:
			_block("화면", "능력치 [+] (%s)를 눌러도 안 오름" % pick)
			break
		n += 1
	counts["abilities"] += n
	return n


## 할 일이 사라는 것 (스페어·창고·야간팀·업그레이드)
func _quest_buy() -> int:
	var q := Quest.current(b, m.state)
	match q.get("kind", ""):
		"spares_bought":
			if _budget() >= b.spare_price:
				return await _buy_spare()
		"warehouse", "night":
			if Depot.can_upgrade(b, m.state, q["kind"]) and _budget() >= Depot.price(b, m.state, q["kind"]):
				return await _depot_buy(q["kind"])
		"upgrades":
			var id := _cheapest_upgrade()
			if id != "" and _budget() >= Upgrade.price(b, m.state, id):
				return await _upgrade_buy(id)
	return 0


func _settings() -> int:
	var s: GameState = m.state
	var n := 0
	while n < 40:
		var best: Array = []   # [등급, 트럭, 부품]
		for i in s.trucks.size():
			for part: String in b.setting_parts:
				if not Setting.unlocked(b, s, i, part):
					continue
				var p: Dictionary = s.truck(i).part(part)
				if p["pending"] != null:
					await _open_setting(i, part)
					Walk.click(self, m.panel.setting.old_box.get_global_rect().get_center())   # 옛 고르기가 남음 → 예전 것
					await Walk.frames(self, 2)
				if p["grade"] >= Balance.SETTING_GRADES - 1:
					continue
				if best.is_empty() or p["grade"] < best[0]:
					best = [p["grade"], i, part]
		if best.is_empty():
			break
		var cost := Setting.roll_cost(b, best[0], s)
		if set_fund < cost or s.money < cost:
			break
		await _open_setting(best[1], best[2])
		var st = m.panel.setting
		if st.roll_button.disabled or not st.roll_button.is_visible_in_tree():
			_block("화면", "세팅 몫이 있는데 [돌리기]가 꺼짐 (%s, 이유 글 '%s')" % [best[2], st._wait.text if st._wait.visible else ""])
			break
		var rolls := s.setting_rolls
		Walk.click(self, st.roll_button.get_global_rect().get_center())
		for k in 10:
			await process_frame
			if not m.rolling:
				break
		var pend = s.truck(best[1]).part(best[2])["pending"]
		if s.setting_rolls == rolls or pend == null:
			_block("화면", "[돌리기]를 눌러도 안 돌아감 (%s)" % best[2])
			break
		set_fund -= cost
		Walk.click(self, (st.new_box if pend["grade"] > best[0] else st.old_box).get_global_rect().get_center())
		await Walk.frames(self, 2)
		if s.truck(best[1]).part(best[2])["pending"] != null:
			_block("화면", "예전 것 / 새 것 칸을 눌러도 안 골라짐 (%s)" % best[2])
			break
		n += 1
		_stage("첫 세팅 돌리기")
	counts["rolls"] += n
	return n


func _depot() -> int:
	var n := 0
	var daily := _daily()
	for kind in ["warehouse", "night"]:
		while Depot.can_upgrade(b, m.state, kind) and Depot.price(b, m.state, kind) <= mini(_budget(), int(daily)):
			if await _depot_buy(kind) == 0:
				break
			n += 1
	while m.state.company_stage == GameState.SOLO and n < 30:
		var id := _cheapest_upgrade()
		if id == "" or Upgrade.price(b, m.state, id) > mini(_budget(), int(daily)):
			break
		if await _upgrade_buy(id) == 0:
			break
		n += 1
	return n


func _found() -> int:
	var s: GameState = m.state
	if s.company_stage != GameState.SOLO or fund < b.agency_price or s.money < b.agency_price:
		return 0
	await _open_tab("depot", "upgrade")
	var btn: Button = m.panel.driver.found_button
	if btn == null or btn.disabled or not btn.is_visible_in_tree():
		_block("화면", "창업 자금이 있는데 [창업]을 누를 수 없음")
		return 0
	for k in 2:
		Walk.click(self, btn.get_global_rect().get_center())
		await Walk.frames(self, 2)
	if s.company_stage != GameState.AGENCY:
		_block("화면", "[창업]을 두 번 눌러도 대리점이 안 됨")
		return 0
	fund = 0.0
	return 1


## [도시 진출] (v11 C9): 사무실 [순위]에서 "진출" 버튼을 누르고, 확인 창이 뜨면 그 버튼도 (3번까지).
## 버튼이 없거나 눌러도 안 넘어가면(화면 U20 전) Company.advance로 넘기고 막힌 곳(화면)에 적음
func _advance() -> int:
	var s: GameState = m.state
	if not Company.can_advance(b, s):
		return 0
	var before := s.company_stage
	await _open_tab("office", "rank")
	for k in 3:
		var btn := _find_button(m, "진출")
		if btn == null or s.company_stage != before:
			break
		Walk.click(self, btn.get_global_rect().get_center())
		await Walk.frames(self, 2)
	if s.company_stage == before:
		_block("화면", "[도시 진출] 버튼을 못 찾거나 눌러도 안 넘어가 계산 함수(Company.advance)로 넘김")
		Company.advance(b, s)
	return 1


## root 아래 보이고 켜진 버튼 중 글자에 text가 든 첫 버튼 (없으면 null)
func _find_button(root: Node, text: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		var btn := n as Button
		if btn.is_visible_in_tree() and not btn.disabled and btn.text.contains(text):
			return btn
	return null


func _helpers() -> int:
	var s: GameState = m.state
	var n := 0
	while Company.helper_price(b, s) >= 0 and _budget() >= Company.helper_price(b, s):
		await _open_tab("office", "trucks")
		var btn: Button = m.panel.office.buy_button
		var before := s.trucks.size()
		if btn == null or btn.disabled or not btn.is_visible_in_tree():
			_block("화면", "보조 트럭 값이 있는데 [보조 트럭 사기]를 누를 수 없음")
			break
		Walk.click(self, btn.get_global_rect().get_center())
		await Walk.frames(self, 2)
		if s.trucks.size() == before:
			_block("화면", "[보조 트럭 사기]를 눌러도 안 삼")
			break
		n += 1
	counts["helpers"] += n
	return n


func _visitors() -> int:
	var s: GameState = m.state
	var n := 0
	var now: int = m.now_local()
	if not Rush.is_ringing(s) and not Visitor.pick_days(s, now).is_empty():
		await _to_drive()
		Walk.click(self, m.town.rush_button.get_global_rect().get_center())
		await Walk.frames(self, 3)
		var dc = m.call_dialog
		if not dc.visible:
			_block("화면", "주간 예고 전화가 있는데 전화 아이콘을 눌러도 요일 창이 안 뜸")
		else:
			var pick: Button = dc.day_buttons[SAT] if dc.day_buttons[SAT].is_visible_in_tree() else null
			for btn: Button in dc.day_buttons:
				if pick == null and btn.is_visible_in_tree():
					pick = btn
			if pick != null:
				Walk.click(self, pick.get_global_rect().get_center())
				await Walk.frames(self, 2)
				counts["calls"] += 1
				n += 1
	if Visitor.today(s) != "" and m.town.letter_button.is_visible_in_tree() and m.town.letter_button.alert:
		await _to_drive()
		Walk.click(self, m.town.letter_button.get_global_rect().get_center())
		await Walk.frames(self, 3)
		var d = m.npc_dialog
		if not d.visible:
			_block("화면", "봉투에 느낌표가 있는데 눌러도 NPC 창이 안 뜸 (%s)" % Visitor.today(s))
		else:
			_stage("첫 방문 NPC (%s)" % d.who)
			Walk.click(self, (d.no_button if d.no_button.is_visible_in_tree() else d.close_button).get_global_rect().get_center())
			await Walk.frames(self, 2)
			counts["letters"] += 1
			n += 1
	return n


func _enhance() -> int:
	var s: GameState = m.state
	var n := 0
	while n < 400:
		var i := -1
		for k in s.trucks.size():
			if s.truck(k).star < b.max_star and (i < 0 or s.truck(k).star < s.truck(i).star):
				i = k
		if i < 0:
			break
		if PERSONAS.get(persona, {}).get("payback", false) and s.truck(i).star >= 18 and Company.helper_price(b, s) >= 0:
			break   # p3: 지금 살 수 있는 보조 트럭 값을 모음
		var why := Enhance.block_reason(s, b, i)
		if why == Enhance.Block.NO_SPARE:
			if _budget() < b.spare_price or await _buy_spare() == 0:
				break
			continue
		if why != Enhance.Block.NONE or _budget() < Economy.enhance_cost(b, s.truck(i).star, s):
			break
		await _open_tab("car_center", "enhance")
		await _pick_truck(i)
		var btn: Button = m.panel.engine._enhance_button
		if btn.disabled or not btn.is_visible_in_tree():
			var w = m.panel.engine._wait
			_block("화면", "강화할 돈이 있는데 [강화]가 꺼짐 (+%d, 이유 글 '%s')" % [s.truck(i).star, w.text if w.visible else ""])
			break
		var tries := s.truck(i).success_count + s.truck(i).fail_count + s.truck(i).destroy_count
		Walk.click(self, btn.get_global_rect().get_center())
		for k in 10:
			await process_frame
			if not m.enhancing:
				break
		if s.truck(i).success_count + s.truck(i).fail_count + s.truck(i).destroy_count == tries:
			_block("화면", "[강화]를 눌러도 안 굴려짐 (+%d)" % s.truck(i).star)
			break
		n += 1
		_progress()
	counts["presses"] += n
	return n


# ---------------- 사기 (진짜 클릭) ----------------

func _buy_spare() -> int:
	await _open_tab("car_center", "store")
	var btn: Button = m.panel.engine._spare_button
	var before: int = m.state.spares
	if btn == null or btn.disabled or not btn.is_visible_in_tree():
		_block("화면", "스페어 살 돈이 있는데 [스페어 사기]를 누를 수 없음")
		return 0
	Walk.click(self, btn.get_global_rect().get_center())
	await Walk.frames(self, 2)
	if m.state.spares == before:
		_block("화면", "[스페어 사기]를 눌러도 안 삼")
		return 0
	counts["spares"] += 1
	return 1


func _depot_buy(kind: String) -> int:
	await _open_tab("depot", "upgrade")
	var btn: Button = m.panel.driver.buy_buttons.get(kind)
	var before := Depot.level(m.state, kind)
	if btn == null or btn.disabled or not btn.is_visible_in_tree():
		_block("화면", "%s 올릴 돈이 있는데 [올리기]를 누를 수 없음" % kind)
		return 0
	Walk.click(self, btn.get_global_rect().get_center())
	await Walk.frames(self, 2)
	if Depot.level(m.state, kind) == before:
		_block("화면", "%s [올리기]를 눌러도 안 오름" % kind)
		return 0
	counts["depot"] += 1
	return 1


func _upgrade_buy(id: String) -> int:
	await _open_tab("depot", "upgrade")
	var btn: Button = m.panel.driver.center_buttons.get(id)
	var before := Upgrade.level(m.state, id)
	if btn == null or btn.disabled or not btn.is_visible_in_tree():
		_block("화면", "업그레이드(%s) 살 돈이 있는데 [값]을 누를 수 없음" % id)
		return 0
	Walk.click(self, btn.get_global_rect().get_center())
	await Walk.frames(self, 2)
	if Upgrade.level(m.state, id) == before:
		_block("화면", "업그레이드(%s) [값]을 눌러도 안 삼" % id)
		return 0
	counts["upgrades"] += 1
	return 1


func _cheapest_upgrade() -> String:
	var pick := ""
	if not Upgrade.enabled(b):
		return pick
	for id: String in Balance.UPGRADE_IDS:
		if m.state.company_stage == GameState.SOLO and Upgrade.level(m.state, id) < Upgrade.max_level(b, id):
			if pick == "" or Upgrade.price(b, m.state, id) < Upgrade.price(b, m.state, pick):
				pick = id
	return pick


# ---------------- 화면 다니기 ----------------

func _to_drive() -> void:
	await Walk.to_drive(self, m)
	await _clear()


## 겹친 창(복귀 요약·NPC·요일·전화번호부·설정)이 있으면 Esc로 닫음 (없으면 안 누름: Esc는 한 단계 뒤로라서)
func _clear() -> void:
	for k in 6:
		if not m.is_full():
			return
		if m.ending.visible:   # 1위 축하·엔딩 창: [계속하기]
			var go := _find_button(m.ending, "")
			if go != null:
				Walk.click(self, go.get_global_rect().get_center())
				await Walk.frames(self, 1)
				continue
		var open := false
		for w: Control in [m.popup, m.minigame, m.npc_dialog, m.call_dialog, m.phone, m.settings]:
			open = open or w.visible
		if not open:
			return
		Walk.key(self, KEY_ESCAPE)
		await Walk.frames(self, 1)


func _open_tab(building: String, tab: String) -> void:
	if m.is_full() and m.view == m.View.SHOP and m.panel.building == building and m.panel.current_tab() == tab:
		return   # 이미 그 탭 (강화를 여러 번 누를 때 마을을 다시 안 거침)
	if not m.is_full():
		await _to_drive()
	await _clear()
	await Walk.open_tab(self, m, building, tab)
	await _clear()


func _open_setting(i: int, part: String) -> void:
	await _open_tab("tuning", part)
	await _pick_truck(i)


func _pick_truck(i: int) -> void:
	if m.panel.truck == i:
		return
	if i < m.panel.truck_buttons.size() and m.panel.truck_buttons[i].is_visible_in_tree():
		Walk.click(self, m.panel.truck_buttons[i].get_global_rect().get_center())
		await Walk.frames(self, 2)
	if m.panel.truck != i:
		_block("화면", "트럭 고르기에서 %d번 트럭을 못 고름" % i)


# ---------------- 기록 ----------------

## 하루 수입 (켜 둔 시간 + 꺼둔 동안, 지금 창고·야간팀) = tune_sim daily
func _daily() -> float:
	var h := Company.hourly_net(b, m.state)
	return h * (hours + minf(24.0 - hours, Depot.cap_hours(b, m.state)) * Depot.rate(b, m.state))


func _need_text() -> String:
	var s: GameState = m.state
	var i := 0
	for k in s.trucks.size():
		if s.truck(k).star < s.truck(i).star:
			i = k
	return str(maxi(0, Economy.enhance_cost(b, s.truck(i).star, s) - _budget()))


func _sig() -> Array:
	var s: GameState = m.state
	var stars := 0
	var grades := 0
	for t in s.trucks:
		stars += t.star
		for part: String in b.setting_parts:
			grades += t.part(part)["grade"]
	var ups := 0
	for id in s.depot_upgrades:
		ups += s.depot_upgrades[id]
	return [s.quest_index, s.driver_level, s.achievements_done.size(), stars, s.company_stage, s.trucks.size(), s.warehouse_level,
			s.night_level, ups, grades, s.wraps.size(), s.master_unlocked, s.long_unlocked, s.contracts.size(), s.rank_first_done]


## 프레임마다·살펴본 뒤: 새로운 것(할 일·레벨·업적·강화·사기·세팅·회사)이 생겼나, 단계, 노선
func _progress() -> void:
	var s: GameState = m.state
	var sig := _sig()
	if sig != sig_prev:
		if on_total - last_new > GAP_LIMIT:
			gaps.append([day + 1, last_new / 3600.0, (on_total - last_new) / 60.0])
		last_new = on_total
		sig_prev = sig
	var top := 0
	for t in s.trucks:
		top = maxi(top, t.star)
	if s.parcels_total > 0:
		_stage("첫 배달")
	for star in [1, 5, 10, 15, 18, 20, 22]:
		if top >= star:
			_stage("엔진 +%d" % star)
	if s.company_stage >= GameState.AGENCY:
		_stage("창업 (2장 주택가)")
		var where := "주택가" if Company.chapter(s) == 2 else "도시"
		var r := Company.rank(b, s)
		for want in [5, 3, 2]:
			if r <= want:
				_stage("%s %d위 안" % [where, want])
	if s.chapter_firsts.has(2):
		_stage("주택가 1위 (2장 끝)")
	if Company.chapter(s) >= 3:
		_stage("도시 진출 (3장)")
	for k in range(1, s.trucks.size()):
		if s.trucks.size() > k:
			_stage("보조 트럭 %d대" % k)
	if s.long_unlocked:
		_stage("장거리 열림")
	if s.long_laps > 0:
		_stage("장거리 첫 바퀴")
	if not s.contracts.is_empty():
		_stage("기업 계약 1")
	if m.town.side != null and not routes_seen.has(m.town.side.route_now):
		routes_seen[m.town.side.route_now] = day + 1
	if Company.ending(s, b)["done"]:
		_stage("도시 1위 (출시 엔딩)")
		done = true


func _stage(name: String) -> void:
	if not stages.has(name):
		stages[name] = [day + 1, on_total / 3600.0, on_t / 3600.0]
		stage_order.append(name)


## who = 책임 후보 (계산 / 화면 / 지시서). 같은 key는 처음 한 번만
func _block(who: String, what: String, key := "") -> void:
	var k := key if key != "" else what.get_slice(" (", 0)
	if block_keys.has(k):
		block_keys[k] += 1
		return
	block_keys[k] = 1
	blocks.append([who, day + 1, what, k])


## --resume용 기록 (그날 밤 저장까지 끝낸 뒤)
func _save_run() -> void:
	ms["total"] = Time.get_ticks_msec() - started_ms
	var run := {}
	for k: String in RUN_KEYS:
		run[k] = get(k)
	var f := FileAccess.open(RUN_FILE, FileAccess.WRITE)
	f.store_string(var_to_str(run))
	f.close()


func _report() -> void:
	var s: GameState = m.state if is_instance_valid(m) and m.state != null else null
	print("\n==== qa_full 결과 ====")
	if cut.contains("--resume"):
		day -= 1   # 멈춘 밤 = 지난 날
	print("끝: %s (%d일째, 켜 둔 시간 합 %.1f시간, 진짜 %.0f초, main 띄움 %d번)" % ["도시 1위 (출시 엔딩)" if done else cut, day + 1, on_total / 3600.0,
			(Time.get_ticks_msec() - started_ms) / 1000.0, counts["launches"]])
	if s != null:
		var e := Company.ending(s, b)
		print("엔딩: %s" % [e])
		print("상태: 내 트럭 +%d, 트럭 %d대 %s, 회사 단계 %d, 순위 %d (다음까지 %.0f), 돈 %d, 기사 Lv%d, 할 일 %d/%d, 창고 Lv%d·야간팀 Lv%d, 세팅 돌린 횟수 %d" % [
				s.truck(0).star, s.trucks.size(), s.trucks.map(func(t): return t.star), s.company_stage, Company.rank(b, s), Company.next_gap(b, s),
				s.money, s.driver_level, s.quest_index, Quest.count(b), s.warehouse_level, s.night_level, s.setting_rolls])
	print("\n[단계] 이름 | 날 | 켜 둔 시간 합 | 그날 켜 둔 시간")
	for name in stage_order:
		var v: Array = stages[name]
		print("  %s | %d일째 | %.2f시간 | %.2f시간" % [name, v[0], v[1], v[2]])
	print("\n[할 일이 10분 넘게 빈 구간] %d곳 (처음 %s시간은 1분마다 살펴봄, 그 뒤 30분마다라 30분 근처는 살펴보는 간격 때문)" % [gaps.size(), FIRST_HOURS])
	var early := gaps.filter(func(g): return g[1] < FIRST_HOURS)
	print("  처음 %s시간 안: %d곳 %s" % [FIRST_HOURS, early.size(), early.map(func(g): return "%d일째 %.2f시간부터 %.0f분" % [g[0], g[1], g[2]])])
	var longest := gaps.duplicate()
	longest.sort_custom(func(x, y): return x[2] > y[2])
	print("  가장 긴 10곳: %s" % [longest.slice(0, 10).map(func(g): return "%d일째 %.1f시간부터 %.0f분" % [g[0], g[1], g[2]])])
	var buckets := { "10~30분": 0, "30~60분": 0, "1~3시간": 0, "3시간 넘게": 0 }
	for g in gaps:
		buckets["10~30분" if g[2] < 30.5 else ("30~60분" if g[2] < 60 else ("1~3시간" if g[2] < 180 else "3시간 넘게"))] += 1
	print("  길이별: %s" % [buckets])
	print("\n[막힌 곳] %d가지" % blocks.size())
	for x in blocks:
		print("  (%s) %d일째: %s%s" % [x[0], x[1], x[2], " — %d번" % block_keys[x[3]] if block_keys[x[3]] > 1 else ""])
	print("\n[화면 전환] 노선(옆 화면 route_now): %s / 사이 구간 표지판으로 바뀐 동네(Feel.SIDE_VILLAGES 번호 → 처음 날): %s" % [routes_seen, villages_seen])
	var names := Feel.SIDE_VILLAGES.map(func(v): return v[1])
	print("  동네 이름: %s" % [villages_seen.keys().map(func(v): return names[v] if v < names.size() else str(v))])
	print("\n[횟수] %s" % [counts])
	ms["drive"] = Time.get_ticks_msec() - started_ms - ms["launch"] - ms["look"] - ms["off"]
	print("[진짜 시간(밀리초)] %s" % [ms])
	print("\n[오류] %d개 %s" % [watch.errors.size(), Array(watch.errors).slice(0, 8)])
	var warn_kinds := {}
	for w in watch.warnings:
		warn_kinds[w] = warn_kinds.get(w, 0) + 1
	print("[경고] %d개 (종류 %d) %s" % [watch.warnings.size(), warn_kinds.size(), warn_kinds.keys().slice(0, 8)])
