## 게임 시작점. 숫자(balance)와 상태(game_state)를 들고, 동네와 건물 화면에 보여주고,
## 매 프레임 Trip.advance로 트럭 0을 진행시켜 배송 이벤트("+돈", 스페어 엔진)를 동네에 띄우고,
## 버튼·치트 키를 scripts/core 함수로 연결한다.
## 확률·가격·돈 계산은 하지 않는다 → scripts/core/
##
## v10a 창 틀 (UI_PLAN 3.3·4장·5.3·9.1. 창 다루기는 screen_mode.gd, 창 사각형 계산은 desktop_window.gd):
##   그림은 작은 캔버스(stage: SubViewport. 작은 창 180x270 / 큰 화면 480x270)에 도형으로 그리고 정수배로 붙임(NEAREST),
##   남는 곳은 검정. 글자·버튼·건물 화면·설정·대화 창은 원래 해상도 층(이 노드 아래)에. 창 크기가 바뀔 때마다 _layout()
##   작은 세로 창: 운전 장면(town.gd) + 돈·"×1.00"·아이콘·"+돈". 짧게 누르면 큰 화면, 누른 채 움직이면 옮기기, 오른쪽 클릭 메뉴
##   큰 가로 화면: ① 운전(town) → [마을로 가기] → ② 마을(village.gd) → 건물 → ③ 가게(shop.gd, v10c: 왼쪽 NPC·대화창, 오른쪽 메뉴 판).
##     각 화면 [뒤로], 오른쪽 위 [설정] [작게]. Esc = 겹친 창(요약·NPC 대화·요일 창·전화번호부·설정)이 있으면 위 창부터 닫고, 없으면 한 단계 뒤로 (가게 → 마을 → 운전 → 작은 창). 어느 화면이든 트럭은 계속 달림 (계산은 _process가 매 프레임)
##   v1~v9의 띠(투명 창·클릭 통과·꼬불길 동네)는 v10a에서 지움 (git에는 남음)
## v3: 돈은 정수. 화면 트럭은 연출이고, 자리만 계산 쪽 바퀴 진행(Trip.lap_progress)에서 정한다
## v4: 차고 [세팅] 칸 → Setting.try_roll / Setting.choose (굴리기·고르기는 scripts/core/setting.gd)
## v5: 계산 쪽 알림(state.take_events: 할 일 끝·레벨업·만렙·강화 첫 달성)을 프레임마다 꺼내 동네에 하나씩,
##     차고 [기사·물류센터] → Depot.upgrade, 강화·세팅·스페어·올리기 직후 Quest.check (바로 반응하게)
## v6-bal: 처음 켰을 때 작은 화면 말풍선 "건물을 눌러보세요". 건물·작은 버튼을 한 번 누르면(open_building) 다시 안 뜸
## v5b: 물류센터 능력치 [+] → Ability.add, [초기화] → Ability.reset (직후 저장). 팁 이벤트 → 동네 "팁!",
##      찍을 포인트가 남으면 구석 줄 점, 꺼둔 동안 노하우 경험치 한 줄
## v6b: 현지 시각(now_local)을 만들어 Master.tick(켤 때는 꺼둔 동안 계산보다 먼저, 그 뒤 프레임마다)·Rush.tick(프레임마다).
##      대형·VIP·급송 "+금액", 급송 전화 말풍선 [받기] → Rush.accept, [설정] 급송 전화 켜기/끄기, 주간 목표 달성 알림
##      명장 방문 중이면 마을 튜닝숍 테두리
## v7a: 매 프레임 모든 트럭을 Trip.advance (보조 트럭도 띠에서 달리고 "+금액" = 내 돈으로 들어온 금액).
##      강화·세팅은 튜닝숍 트럭 탭에서 고른 트럭(panel.truck). 능력치·급송·구석 줄 "+N"은 늘 내 트럭(트럭 0).
##      물류센터 [창업] 두 번째 누름 → Company.found → 알림·저장. 꺼둔 동안 요약에 대리점이면 직원 몫·세금 줄
##      U2: 대리점이면 띠에 사무실 건물·구석 줄 "N위"(Company.rank), 사무실 [보조 트럭 사기] → Company.buy_helper → 저장,
##      처음 1위(rank_first 이벤트) → 알림
## v7-bal: NPC가 온 날(명장·보험사·마술사·부품상) 띠·큰 화면 오른쪽 위 편지봉투 + 느낌표 → 누르면 큰 화면 + NPC 대화 창(npc_dialog.gd).
##      한 번 열면 그날은 느낌표만 꺼짐. 급송 전화는 전화 아이콘 → 큰 화면 없이 Rush.accept.
##      누가 왔는지는 _visitor_info() 한 곳 (Visitor.today). 강화 칸 [고급 스페어 쓰기] → state.use_premium → 저장,
##      퍼지면 r["premium"]으로 "+17에서 다시"(고급 스페어) 구분. 특별 NPC 방문·주간 보상 돈 → 동네 알림
##      v11 U97 (C54): 옛 보험 가입·보험료·제휴 할인·복구 보험은 지움. 보험사 날 정비소 [터지면 보험사 수리] 스위치 → Enhance.set_repair_on → 저장,
##      켠 채 퍼지면 계산 쪽이 수리비를 내고 단계 그대로 (결과 FAIL + insured + repair) → 계기판 "보험이 막았다! −$N"
## v7b: 이번 바퀴 노선이 "long"인 트럭은 띠에서 화면 밖으로 나갔다 돌아오고(truck.far), "+금액"은 나간 쪽 가장자리, 나가 있는 동안
##      구석 "장거리 배송 중 · N분 N초". 사무실 [시내] [장거리] → Trip.set_route → 저장. 장거리 열림(long_unlocked) → 동네 알림
##      U2: 프레임마다 Contract.tick (기업 계약 체결·돈), 체결(contract) → 동네 알림, 꺼둔 동안 요약에 계약 줄
## v8a: 띠·큰 화면 트럭마다 입힌 랩핑(TruckState.wrap), 프레임마다 Stats.tick(켜 둔 시간 = 진짜 초)·Achievement.check.
##      업적 알림은 그 프레임에 달성한 것을 한 알림으로: 1개면 "업적 달성: 이름", 여러 개(옛 저장 첫 프레임 등)면 "업적 N개 달성!",
##      보상 랩핑이 있으면 아래 줄 "랩핑 '…' 받음" (여러 개면 "랩핑 N개 받음")
##      물류센터 업그레이드 [값] → Upgrade.buy → 알림·저장, 튜닝숍 [랩핑] [값] → Wrap.buy, [입히기]/[벗기기] → Wrap.wear (고른 트럭) → 저장
## v8b: 설정 값은 Prefs (prefs.gd). 켤 때 읽고, 고른 언어가 있으면 화면을 만들기 전에 적용.
##      [설정] 고르기 → Prefs.set_value → 적용 (언어: 번역 바꾸기 → 언어가 바뀌면 화면 글자를 retranslate로 다시),
##      [기본값으로] → Prefs.reset + 큰 화면 방식도 창 모드로 (게임 저장은 안 건드림)
## v9: 주간 방문 (Visitor). 전화 아이콘(급송 벨이 없을 때)이 주간 예고 전화 → 큰 화면 튜닝숍 [방문] 칸 + 요일 고르는 창(call_dialog.gd),
##     요일 → Visitor.pick_day → 저장·알림 "○요일에 뵙겠습니다". 방문한 날은 명장도 편지봉투 + NPC 창.
##     놓침(visit_missed) → 안내 멘트 하나 (알림 끄기여도 보임), 명함(card) → 알림 + [방문] 칸 "!",
##     [방문] 칸 전화번호부 [전화] → Visitor.recall → 되면 저장 + NPC 창, 안 되면 거절 멘트
##     U2: 트럭마다 사이드 스텝 등급 → 띠·큰 화면 트럭 그림 발판·파워게이트 (truck.step, 안 열렸으면 −1)
## v9c: 장거리 돌발 상황(incident 이벤트 flat/drowsy) → 알림 한 줄 "내 트럭 · 타이어 펑크! …" (멈춘 그림·연속 배송 그림은 v10b)
## v10d: [설정] 묶음 3개 (작은 창 크기·항상 위 / 큰 화면 방식·창 크기 / 그 밖) → screen_mode.gd·Prefs. 움직임 줄이기(Prefs ui/reduce_motion)면
##      화면 흔들림(_shake) 안 함 (트럭 떨림·번쩍임·속도 단계 효과는 truck.gd·shop.gd·town.gd가 같은 값을 봄).
##      프레임 제한은 screen_mode.gd. 계산은 지금처럼 지난 시간(delta)으로 돌려서 프레임 수와 상관없음 (check_v10d ③)
## v11 U25 장거리 = 가끔 오는 의뢰: 프레임마다 LongJob.tick (알림은 계산 쪽이 state에 넣음 → take_events: 전화·놓침·완료·실패). 벨은 급송과 같은 전화 아이콘 + 막대 →
##      누르면 묻는 창(ask_dialog.gd) "장거리 의뢰가 들어왔어요…" [받기] = LongJob.accept / [거절] = decline (→ 저장).
##      의뢰 중: 운전 화면 왼쪽 위 "장거리 의뢰 1:02:05 남음 · 보너스 +N원", 끄기 붙잡음 (screen.hold_quit) →
##      창 닫기·메뉴 [끝내기]·사무실 [도시 진출]이면 "의뢰가 실패합니다…" [계속] [취소].
##      끄기 [계속] = 저장 → 끔 (v11 U100·C59: 의뢰는 멈춘 채 저장, 1시간 안에 다시 켜면 이어 감 → 알림 long_resumed "장거리 의뢰를 이어 갑니다"), [도시 진출] [계속] = 확인 칸 → [진출하기]에서 LongJob.fail("leave") → Company.advance.
##      사무실 노선 스위치(Trip.set_route)는 지움
## v11 U27 택배 보관함 (Box): 운전 화면·마을 보관함 아이콘 (상자 수 + 황금·파랑 색 점, 늘면 커졌다 돌아옴) → 보관함 창 (box_dialog.gd) = 물류센터 [보관함] 탭과 같은 칸 (box_tab.gd):
##      상자 그림 → Box.open → 흔들림·뚜껑·내용 줄, [한 번에 다 열기] = Box.open_all, [자동 열기] = Box.set_auto_open (→ 저장).
##      분실물 [분실물 보기] → 묻는 창 [돌려주기] = Box.lost_return / [가지기] = lost_keep → 알림. 새 상자·분실물 알림 (box / lost_found),
##      켤 때 꺼 둔 동안 상자 (Box.apply_offline, Trip.apply_offline 뒤) → 돌아왔을 때 요약 한 줄
## v11 U28 지도: 위 버튼 줄 [지도] (큰 화면 운전·마을, [설정] 왼쪽) → 지도 창 (map_dialog.gd, Company.map_list) + Quest.note_map_open → 저장, 처음이면 말풍선 (설정 파일).
##      연 동네 [여기로 가기] → Company.set_view_map → 저장 → 창 닫고 운전 화면. 운전 장면 노선 = 보는 동네 (Company.view_map → Feel.MAP_VIEW_ROUTES, 보기만.
##      장거리 의뢰 바퀴는 의뢰 지역이 먼저). 돈·순위 글은 그대로
## v11 U29 할 일 글 (box_first·map_open·upgrade_3·minigame_first·box_3·roll_10·junk_5·small_10), 작은 창인 동안 진짜 초를 Quest.note_small
##      C20 고침 튜토리얼 (Quest.tutorial_progress): 튜토리얼 동안 할 일 줄 "튜토리얼 3/10 · 다음 할 일: …",
##      튜토리얼을 끝낸 할 일 알림에 축하 한 줄 (켤 때 이미 끝났으면 안 띄움). 랩핑은 업적 알림 (rookie)
## v11 U26 의뢰마다 지역 (LongJob.offer·job_id): 전화 창 = 지역 이름·작은 그림(town.side.thumb)·시간·배수·예상 보너스, 의뢰 줄·사무실 줄에 지역 이름 (Fmt.job_name),
##      옆 화면 장거리 바퀴 = 그 지역 맵 (town.long_map ← Feel.SIDE_LONG_JOBS)
## v11 U94 장거리 새 규칙 (C50: 의뢰 동안 내 트럭 돈은 쌓였다가 성공 때 한 번에, 끄기·포기 = 전부 못 받음): 전화 창 = 운행 시간·배수·받을 총수입 어림 (offer est_total) +
##      "끄거나 포기하면 전부 못 받아요", 의뢰 줄 "쌓인 돈 · 남은 시간" (bonus_so_far) 옆 [포기] → 묻는 창 → LongJob.fail("give_up") → 저장,
##      끄기·[도시 진출] 경고에 쌓인 돈, 의뢰 중 배송·팁은 "+돈" 대신 "쌓임 +N" (알림 banked), 성공 = 가운데 큰 글 + 받은 돈 (town.show_long_done)
## v11 U95 묶음 배송 (C51): 배송 알림 bundle n → 트럭 위 "+$N ×2" (n ≥ 2면 "N연속!"·글자 커짐, town.show_payout) + 효과음 bundle 높이가 n마다 올라감.
##      옛 연속 배송 (옆집 건너뛰기·그 바퀴 칸 읽기·알림·기사 뛰어가기)은 지움
## v11 U93 오버부스트 주사위 (C49): 트럭마다 구간 번호 (Trip.boost_leg)·바퀴 시계를 지켜보다 구간이 바뀌면 (새 바퀴 포함) town.roll_dice (그 구간 Trip.leg_boosted).
##      오버부스트 줄이 없으면 (Trip.overboost_chance 0) 안 굴림. 알림 boost (첫 구간)·boost_leg (중간 구간)은 둘 다 "오버부스트!" (town이 주사위가 떨어질 때 띄움),
##      구르는 동안은 불꽃·배수 반짝임을 안 보임 (town.dice_hides)
extends Control

const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Contract = preload("res://scripts/core/contract.gd")
const Box = preload("res://scripts/core/box.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Master = preload("res://scripts/core/master.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Gear = preload("res://scripts/core/gear.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Tier = preload("res://scripts/core/tier.gd")
const EngineTab = preload("res://scripts/ui/engine_tab.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const Wrap = preload("res://scripts/core/wrap.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Achievement = preload("res://scripts/core/achievement.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Power = preload("res://scripts/ui/power.gd")
const Town = preload("res://scripts/ui/town.gd")
const Village = preload("res://scripts/ui/village.gd")
const DesktopWindow = preload("res://scripts/ui/desktop_window.gd")
const Truck = preload("res://scripts/ui/truck.gd")
const Shop = preload("res://scripts/ui/shop.gd")
const ReturnPopup = preload("res://scripts/ui/return_popup.gd")
const SettingsPanel = preload("res://scripts/ui/settings_panel.gd")
const CallDialog = preload("res://scripts/ui/call_dialog.gd")
const PhoneDialog = preload("res://scripts/ui/phone_dialog.gd")
const NpcDialog = preload("res://scripts/ui/npc_dialog.gd")
const MinigameDialog = preload("res://scripts/ui/minigame_dialog.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const EndingDialog = preload("res://scripts/ui/ending_dialog.gd")
const LogoDialog = preload("res://scripts/ui/logo_dialog.gd")
const Logos = preload("res://scripts/ui/logos.gd")
const PersonaDialog = preload("res://scripts/ui/persona_dialog.gd")
const OddsDialog = preload("res://scripts/ui/odds_dialog.gd")
const HelperDialog = preload("res://scripts/ui/helper_dialog.gd")
const RankPopup = preload("res://scripts/ui/rank_popup.gd")
const AskDialog = preload("res://scripts/ui/ask_dialog.gd")
const BoxDialog = preload("res://scripts/ui/box_dialog.gd")
const BoxTab = preload("res://scripts/ui/box_tab.gd")
const MapDialog = preload("res://scripts/ui/map_dialog.gd")
const SettingTab = preload("res://scripts/ui/setting_tab.gd")
const Guide = preload("res://scripts/ui/guide.gd")
const Gauge = preload("res://scripts/ui/gauge.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Bgm = preload("res://scripts/ui/bgm.gd")
const Radio = preload("res://scripts/ui/radio.gd")
const VehiclePicker = preload("res://scripts/ui/vehicle_picker.gd")
const SpecPanel = preload("res://scripts/ui/spec_panel.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")
const SideView = preload("res://scripts/ui/side_view.gd")   ## v11 U108 day_look (F11 시각 이름)
const Road = preload("res://scripts/ui/road.gd")   ## v11 U111 스펙 엔진 줄 속도 글

const AUTOSAVE_SECONDS := 30.0        ## 30초마다 저장 (배속과 상관없이 진짜 30초)
const TRUCK := 0   ## 내 트럭 번호 (구석 줄 "+N", 치트 키). 강화·세팅은 panel.truck (튜닝숍 트럭 탭)
const SIDE_STEP := "side_step"   ## 트럭 그림에 등급 외형을 그리는 세팅 부품 (balance.json 부품 id)
const KIND_RANK := { "normal": 0, "large": 1, "vip": 2 }   ## 장거리 한 곳 "+돈"을 합칠 때 앞에 붙일 글자 (VIP > 대형 > 보통)
## 방문을 놓쳤을 때 안내 멘트 (이유마다 하나를 골라 띄움. 연출이라 결과와 상관없음)
const MISSED_KEYS := {
	"no_show": ["VISIT_MISSED_SHOW_1", "VISIT_MISSED_SHOW_2", "VISIT_MISSED_SHOW_3", "VISIT_MISSED_SHOW_4"],
	"no_call": ["VISIT_MISSED_CALL_1", "VISIT_MISSED_CALL_2", "VISIT_MISSED_CALL_3", "VISIT_MISSED_CALL_4"],
}
## v9c 장거리 돌발 상황 kind → 알림 글 (트럭 이름 하나)
const INCIDENT_KEYS := { "flat": "NOTICE_INCIDENT_FLAT", "drowsy": "NOTICE_INCIDENT_DROWSY" }
## 처음 말풍선을 봤는지 (설정 파일 settings.cfg에. 게임 저장 파일 아님)
const HINT_SECTION := "first_run"
const HINT_KEY := "building_hint_seen"
const MAP_HINT_KEY := "map_hint_seen"   ## v11 U28 지도 처음 말풍선을 봤나 (같은 [first_run] 묶음)
const PHONE_SEEN_KEY := "phone_seen"   ## v11 U41 전화 아이콘을 연 적 있나 (첫 전화·명함 → 그 뒤 큰 화면엔 늘. 같은 [first_run] 묶음)
const LOGO_PICKED_KEY := "logo_picked"   ## v11 U55 회사 로고를 골랐나 (같은 [first_run] 묶음. 고르기 전이면 큰 화면을 열 때 고르는 창)
const GUIDE_VILLAGE_KEY := "guide_village_seen"   ## v11 U19 처음 안내 "마을로 가기"를 했나 (같은 [first_run] 묶음)
## v11 U19 처음 10분 안내 차례 [지시서]: 첫 배달 → 마을로 가기 → 정비소 첫 강화 → 튜닝숍 첫 세팅 → 물류센터 능력치.
## 단계 → 끝났나 볼 할 일 종류 (Quest.value_of ≥ 1. 마을은 설정 파일 깃발)
const NEXT_KINDS := { Enhance.Block.NONE: "ready", Enhance.Block.NO_MONEY: "money", Enhance.Block.NO_SPARE: "spare", Enhance.Block.MAX_STAR: "" }   ## v11 U39 "다음 강화" 줄 모양 (Enhance.block_reason → town.set_next_enhance)
const GUIDE_STEPS := { "parcel": "parcels", "village": "", "enhance": "star", "setting": "setting_rolls", "ability": "abilities" }

## 저장 파일 위치. 확인 스크립트는 진짜 저장을 건드리지 않게 add_child 전에 바꾼다.
var save_path := Save.DEFAULT_PATH
## v11 U106 디버그 기록 (출시 때 디버그 줄과 같이 없앰): { "keys": { "F1": 누른 수, … }, "rank1": { "장 번호": { seconds_on, f1, date } } }.
## shortcut: 계산 쪽 Save가 stats는 Stats.COUNTERS 숫자 칸만 읽어서 저장 옆 파일 <저장 이름>_debug.json에 따로 둠, save.json에 넣으려면 계산 쪽 칸 추가
var debug_log := {}
const DEBUG_KEYS := [KEY_F1, KEY_F2, KEY_F4, KEY_F5, KEY_F6, KEY_F8, KEY_F9]   ## 돈·시간·진행을 건너뛰는 디버그 키 (F3 처음부터·F7 페르소나는 안 셈)
## 게임 숫자 파일 위치 (확인 스크립트가 시험용 json을 쓸 때 add_child 전에 바꿈. 진짜 게임은 data/balance.json)
var balance_path := Balance.DEFAULT_PATH
## 현지 시각을 바꿔 넣기 (확인 스크립트용. 0 이상이면 now_local()이 이 값). 켤 때부터 쓰려면 add_child 전에
var now_local_override := -1
## v11 U108 낮밤 시각 고정 (0~24시, 음수 = 컴퓨터 시각). 화면 없는 실행 (확인)은 _ready에서 한낮으로 = 밤에 돌려도 결과가 같게. 녹화는 record_drive --hour
var hour_override := -1.0
var clock_shift := 0.0   ## v11 U108 디버그 F11로 앞당긴 시 (출시 때 뺌)
## v11 운전 화면 모양: "side" 옆 화면 / "back" 뒤에서 보는 옛 화면 (Feel.DRIVE_VIEW). 옛 화면 확인 스크립트는 add_child 전에 "back"으로
var drive_view: String = Feel.DRIVE_VIEW


## 작은 창 캔버스 (1배 = 창 크기): 옆 화면은 가로 480x270 (그림 그대로, 사용자 확정 2026-11-19), 옛 뒤 화면은 세로 180x270
## v11 U112: 옆 화면은 가로를 늘린 폭 (screen.small_size: 480 ~ 모니터 폭, 세로 그대로)
func small_canvas() -> Vector2i:
	if drive_view != "side":
		return Feel.BACK_SMALL_CANVAS
	return screen.small_size() if screen != null else Feel.SIDE_SMALL_CANVAS

## 큰 화면 안 세 화면 (UI_PLAN 5.3)
enum View { DRIVE, VILLAGE, SHOP }
const VIEW_NAMES := ["drive", "village", "shop"]   ## town.layout에 넘기는 이름 (View 순서)


var balance: Balance
var state: GameState
var town: Town               ## 운전 화면 (작은 창 + 큰 화면 ①)
var village: Village         ## 마을 화면 (큰 화면 ②)
var panel: Shop             ## 가게 오른쪽 메뉴 판 (큰 화면 ③에서만 보임. 왼쪽 그림·대화창도 panel이 가짐)
var popup: ReturnPopup
var screen: ScreenMode       ## 작은 창 / 큰 화면 오가기 (창 다루기는 전부 여기)
var stage: SubViewport       ## 그림 캔버스 (작은 창 180x270 / 큰 화면 480x270)
var stage_rect: TextureRect  ## 캔버스를 정수배로 붙이는 곳 (NEAREST)
var view := View.DRIVE       ## 큰 화면 안 지금 화면 (작은 창으로 가면 운전으로)
var canvas_rect := Rect2()   ## 캔버스가 놓인 곳 (창 좌표). 밖은 검은 여백
var canvas_scale := 1        ## 캔버스 정수배
var small_button: Button     ## 큰 화면 [작게] (닫기 → 작은 창)
var settings_button: Button  ## 큰 화면 [설정] (오른쪽 위, 어느 화면에서나)
var to_village_button: Button   ## 큰 운전 화면 [마을로 가기]
var back_button: Button      ## 마을·가게 [뒤로] (가게 → 마을 → 운전)
var route_button: Button     ## v11 U17 큰 운전 화면 [지름길 찾기] (급송을 받은 뒤 한 번, [마을로 가기] 왼쪽)
var settings: SettingsPanel  ## [설정]을 누르면 가운데 뜨는 설정 창
var phone: PhoneDialog       ## v10c U2 전화번호부 창 (전화 아이콘 → 큰 화면 가운데. 예전 튜닝숍 [방문] 칸)
var helper_ready := -1       ## v11 U102 보조 트럭을 살 수 있나 (지난 프레임, -1 = 아직 모름: 켤 때 이미 살 수 있으면 알림 안 함)
var phone_alert := false     ## 새 명함을 아직 전화번호부에서 안 봄 (전화 아이콘 "!". 저장 안 함)
var call_dialog: CallDialog  ## 주간 예고 전화: 요일 고르는 창 (큰 화면 가운데, 전화번호부 창 위)
var npc_dialog: NpcDialog    ## NPC 대화 창 (편지봉투를 누르면 큰 화면 가운데)
var minigame: MinigameDialog ## v11 U17 미니게임 창 (짐 싣기·지름길·복권, 큰 화면 가운데)
var ending: EndingDialog     ## v11 U19 1장 엔딩 창 (큰 화면 가운데)
var logo_dialog: LogoDialog  ## v11 U55 "우리 회사 로고를 고르세요" (새 게임 처음·[설정] [바꾸기])
var logo_picked := false     ## U55 로고를 골랐나 (설정 파일 [first_run] logo_picked)
## U55 새 게임 로고 고르기를 띄울지: −1 = 진짜 저장(Save.DEFAULT_PATH)일 때만 (확인 스크립트는 시험 저장이라 안 뜸), 1 = 늘 (녹화·check_logo), 0 = 안 띄움. add_child 전에
var logo_ask := -1
var guide: Guide             ## v11 U19 처음 10분 안내 (큰 화면 위, 클릭은 그대로 아래로)
var gauge: Gauge             ## v11 U50 강화 연출 계기판 (정비소 [강화], 왼쪽 그림 위)
var phone_seen := false      ## v11 U41 전화가 울렸거나 명함 알림이 뜬 적 있나 (설정 파일)
var unlocks := {}            ## v11 U41 지난 프레임에 열려 있던 것 { "map", "box", "phone", "dot" } (처음 프레임은 그대로 보임, 그 뒤 새로 열리면 톡)
var _pop_wait := {}          ## U41 새로 열렸는데 아직 화면에 안 보여 톡을 기다리는 것
var unlock_pops: Array[String] = []   ## U41 톡 튀며 나타난 것 (확인용)
var _power_last := -1         ## v11 U45 지난 프레임 시간당 (_power_truck의, _power_state 기준). 바뀌면 팝업
var _power_truck := -1
var _power_state: GameState = null
var _rank_last := 0           ## v11 U48 지난 프레임 순위 (_rank_state·_rank_chapter 기준). 좋아지면 넘은 회사 트럭을 길에
var _rank_state: GameState = null
var _rank_chapter := ""
var _shop_from: View = View.VILLAGE   ## v11 U42 가게 [뒤로]·Esc로 갈 곳 (View.VILLAGE, "다음 강화" 줄로 왔으면 View.DRIVE). open_building이 마을로 되돌림
var guide_village := false   ## 처음 안내 "마을로 가기"를 했나 (마을 화면을 한 번 보면 true, 설정 파일)
var persona: PersonaDialog   ## v11 U21 디버그 F7 "페르소나로 시작" 창 (큰 화면 가운데)
var odds: OddsDialog         ## v11 U22 세팅 [?] 확률 창 (큰 화면 가운데)
var helper_dialog: HelperDialog   ## v11 U98 보조 트럭 기사 작은 창 (사무실 호차 줄 [기사 Lv.N] → 큰 화면 가운데)
var rank_popup: RankPopup         ## v11 U104 왼쪽 위 판 "N위" 누르면 그 아래 순위 팝업 (사무실 [순위]를 짧게)
var auto_log: Array = []          ## v11 U103 이번 자동 돌리기 [진짜 ms, 멈출 이유 ("" = 계속)] (확인용)
var auto_stops: Array = []        ## U103 멈춘 [이유, 돌린 수] (확인용)
var bulk_results: Array = []      ## v11 U107 ⑤ [+17까지 한 번에] 결과 (Enhance.bulk_safe, 확인용)
var climb_backs_shown: Array = [] ## U107 ② 퍼졌을 때 보인 아래 글 (확인용)
var bundle_sum := {}              ## v11 U105 트럭마다 이어지는 묶음 배송 { "sum": "+$" 합, "n": 이어진 수 } (끊기면 "묶음 합계" 한 번)
var ask: AskDialog           ## v11 U25 장거리 의뢰 전화 / 의뢰 실패 경고 창 (큰 화면 가운데, 맨 위). U27 분실물 [돌려주기] [가지기]도
var box_dialog: BoxDialog    ## v11 U27 택배 보관함 창 (보관함 아이콘 → 큰 화면 가운데)
var map_dialog: MapDialog    ## v11 U28 지도 창 ([지도] → 큰 화면 가운데)
var map_button: Button       ## v11 U28 위 버튼 줄 [지도] (큰 화면 운전·마을)
var music_button: Button     ## v11 U64 위 버튼 줄 음표 아이콘 ([설정] 왼쪽) → 라디오 판. 배경음이 꺼지면 흐림
var bgm: Bgm                 ## U64 배경음 (보는 맵 곡 목록, 작은 창·가게에서도 이어짐)
var radio: Radio             ## U64 자동차 라디오 판 (오른쪽 위)
var spec_panel: SpecPanel    ## v11 U66 트럭 스펙 판 (큰 운전 화면에서 트럭을 누르면 위 가운데)
var streaks := {}            ## v11 U71 트럭 번호 → 이어진 강화 성공 수 (표시만, 저장 안 함)
var _earned_seen := -1       ## v11 U71 지난 프레임 누적 수익 (−1 = 아직 안 잼). 10배 자리를 넘으면 알림
var cheers_shown: Array = [] ## 확인: 띄운 작은 축하 글
var picker: VehiclePicker    ## v11 U63 위쪽 가운데 탈것 고르기 (버튼 하나 + 펼침 목록, 큰 운전 화면·탈것 가게, 탈것이 둘 이상일 때)
var specials_flashed := 0    ## v11 U23 특수 옵션 줄이 나와 번쩍인 수 (확인용)
var graduations_shown: Array = []   ## v11 U23 축하를 띄운 졸업 스티커 (확인용)
var debug_starts_dir := "res://data/debug_starts/"   ## U21 시작 저장 폴더 (확인 스크립트는 시험 폴더로 바꿈)
var ending_pending := 0      ## 처음 1위가 됐는데 아직 축하·엔딩 창을 못 띄운 장 (0 = 없음. 작은 창이었음 → 큰 화면을 열 때). U20: 2 = 주택가 1위, 3 = 도시 1위
## 편지봉투를 연 방문 (_letter_key). 같은 방문이면 느낌표를 끔. 저장 안 함 (껐다 켜면 그날 느낌표가 한 번 더 뜸)
var _letter_read := ""
var rng := RandomNumberGenerator.new()
## 처음 말풍선 "건물을 눌러보세요"를 이미 봤나 (마을에서 건물을 한 번 누르면 true. 마을 화면에서 false일 때만 뜸)
var hint_seen := false
var tutorial_seen := false   ## 튜토리얼 끝 축하를 이미 했나 (켜거나 저장을 다시 읽을 때 이미 끝났으면 true → 안 띄움)
## 켰을 때 작은 창이라 아직 못 띄운 복귀 팝업 [큰 글자, 작은 글자] (큰 화면을 처음 열 때 띄움. 작은 창은 글자를 줄임)
var _popup_pending: Array = []

## 켰을 때 넣은 꺼둔 동안 (Trip.apply_offline 결과 + away_seconds):
##   { money, parcels, spares, hours, xp, full, ignored, away_seconds }.
## 저장이 없었으면 빈 묶음
var offline_report := {}
var incident_kinds := {}   ## 트럭 번호 → 이번 바퀴 돌발 종류 "flat"/"drowsy" (incident 이벤트. 운전 장면 갓길·휴게소 그림)

## 켠 뒤로 배송 이벤트로 번 돈(팁 포함) · 배송 수 · 받은 스페어 수 · 팁 수와 팁 돈 (확인용)
var earned_total := 0
var parcels_total := 0
var spares_found := 0
var boosts_found := 0
var _leg_seen := {}   ## v11 U93 트럭마다 지난 진행 뒤 [바퀴 시계, 구간 번호] (구간이 바뀌면 주사위)
var tips_found := 0
var tips_total := 0

# F2 배속 측정: 배속을 켠 순간부터 게임 시간과 번 돈을 잰다
var _measuring := false
var _measure_seconds := 0.0
var _measure_earned := 0
var _measure_hourly := 0.0
var _debug_label: Label
var _font_tag: Label   ## v11 U113 디버그 F10 글꼴 조합 이름 (화면 위 가운데 잠깐)
var _last_cheat := ""
var _bg: ColorRect
var _ui_scale := 1.0               ## 큰 화면 건물 화면·설정·대화 창 배수 (캔버스가 1600x900이면 1)

## 강화 뜸 중 (결과 기다리는 중). 이때는 강화·돌리기 버튼을 또 눌러도 무시
var enhancing := false
## 세팅 돌리기 뜸 중. 이때도 강화·돌리기 버튼을 또 눌러도 무시
var rolling := false
## 뜸(결과 나오기 전 기다림) 길이 배수. 확인 스크립트가 여러 번 누를 때만 줄임 (1 = 그대로)
var suspense_scale := 1.0


func _ready() -> void:
	if hour_override < 0.0 and DisplayServer.get_name() == "headless":
		hour_override = 12.0
	get_tree().node_added.connect(_line_language)   # U60 새로 만드는 글 칸마다 (이미 있는 것은 아래 _line_language_all)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 빈 곳 클릭은 _unhandled_input에서 처리
	Prefs.read_file()
	if Feel.FONT_SET != 0:   # v11 U113 게임 글꼴 (0 = 지금 글꼴 그대로라 안 건드림)
		Fonts.apply(get_tree(), Feel.FONT_SET)
	if Prefs.get_value("ui/locale") != "":   # 안 골랐으면 Godot이 이미 PC 언어 (한국어가 아니면 en)
		TranslationServer.set_locale(Prefs.locale())
	_line_language_all()
	rng.randomize()
	balance = Balance.load_file(balance_path)
	if not balance.is_ok():
		_show_fatal(balance.errors)
		return

	state = GameState.new_game()
	var load_notice := _load_save()
	tutorial_seen = _tutorial_done()
	hint_seen = ScreenMode.load_value(HINT_SECTION, HINT_KEY, false) == true
	guide_village = ScreenMode.load_value(HINT_SECTION, GUIDE_VILLAGE_KEY, false) == true
	logo_picked = ScreenMode.load_value(HINT_SECTION, LOGO_PICKED_KEY, false) == true
	phone_seen = ScreenMode.load_value(HINT_SECTION, PHONE_SEEN_KEY, false) == true

	# 창: 작은 세로 창 ↔ 큰 가로 화면 (화면 없는 테스트는 값만)
	screen = ScreenMode.new()
	screen.small_canvas = small_canvas()   # v11: 작은 창 모양 (창을 처음 놓기 전에)
	add_child(screen)
	screen.mode_changed.connect(_on_mode_changed)
	screen.small_width_changed.connect(func(_w): _layout())   # v11 U112 작은 창 가로를 늘림
	screen.small_scale_changed.connect(func(_k):   # 설정 창 또는 오른쪽 클릭 메뉴에서 바꿈 → 설정 창 값도 같게
		_layout()
		_show_screen_settings())
	screen.settings_asked.connect(_on_settings_asked)

	# 바탕: 큰 화면 정수배로 남는 곳 (검정)
	_bg = ColorRect.new()
	_bg.color = Feel.COLOR_LETTERBOX
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	# 그림 캔버스: 작은 SubViewport에 도형을 그리고 정수배로 붙임 (글자는 아래 원래 해상도 층)
	stage = SubViewport.new()
	stage.size = small_canvas()
	stage.disable_3d = true
	stage.gui_disable_input = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stage.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	stage.snap_2d_transforms_to_pixel = true
	stage.snap_2d_vertices_to_pixel = true
	add_child(stage)
	stage_rect = TextureRect.new()
	stage_rect.texture = stage.get_texture()
	stage_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage_rect.stretch_mode = TextureRect.STRETCH_SCALE
	stage_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_rect)

	town = Town.new()
	if drive_view == "side":
		town.make_side(randi())   # 조각 섞기 씨앗 = 연출용 난수 (게임 난수 rng는 안 건드림)
	add_child(town)
	stage.add_child(town.picture)
	if town.side:   # 옆 화면 캔버스는 운전 캔버스 안 (먼저 그려짐) + 그 그림을 붙이는 것
		stage.add_child(town.side_stage)
		stage.add_child(town.side_show)
	village = Village.new()
	add_child(village)
	stage.add_child(village.picture)

	panel = Shop.new()
	add_child(panel)
	add_child(panel.dialog)
	stage.add_child(panel.picture)
	panel.engine.enhance_pressed.connect(_on_enhance_pressed)
	panel.engine.bulk_pressed.connect(_on_bulk_pressed)   # v11 U107 ⑤
	panel.engine.spare_pressed.connect(_on_spare_pressed)
	panel.replay_pressed.connect(_replay_garage)   # U34
	panel.engine.premium_toggled.connect(_on_premium_toggled)
	panel.engine.repair_toggled.connect(_on_repair_toggled)   # v11 U97
	panel.engine.help_pressed.connect(_open_engine_help)   # v11 U82
	panel.setting.roll_pressed.connect(_on_roll_pressed)
	panel.setting.choose_pressed.connect(_on_choose_pressed)
	panel.setting.auto_toggled.connect(_on_auto_toggled)   # v11 U103
	panel.setting.fuse_pressed.connect(func(part: String, g: int): _after_gear(Gear.fuse(balance, state, part, g)))   # v11 U114
	panel.setting.fuse_all_pressed.connect(func(): _after_gear(Gear.fuse_all(balance, state) > 0))
	panel.setting.gear_auto_toggled.connect(func(on: bool): Gear.set_auto(balance, state, on); _after_gear(true))
	panel.setting.wanted_pressed.connect(func(part: String): _after_gear(Gear.set_wanted(balance, state, part)))
	panel.driver.upgrade_pressed.connect(_on_upgrade_pressed)
	panel.driver.ability_pressed.connect(_on_ability_pressed)
	panel.driver.reset_pressed.connect(_on_ability_reset)
	panel.driver.found_pressed.connect(_on_found_pressed)
	panel.driver.center_upgrade_pressed.connect(_on_center_upgrade_pressed)
	panel.driver.load_pressed.connect(_open_load)
	panel.driver.record.ending_pressed.connect(_open_ending)
	panel.wrap.buy_pressed.connect(_on_wrap_buy_pressed)
	panel.wrap.wear_pressed.connect(_on_wrap_wear_pressed)
	panel.office.buy_pressed.connect(_on_helper_buy_pressed)
	panel.office.advance_blocked.connect(_ask_fail.bind("leave"))
	panel.office.advance_pressed.connect(_on_advance_pressed)
	_open_pending_setting()

	small_button = _top_button("SMALL_ESC", func(): screen.enter_small())
	settings_button = _top_button("SETTINGS", func(): close_settings() if settings.visible else open_settings())
	to_village_button = _top_button("DRIVE_TO_VILLAGE", func(): show_view(View.VILLAGE))
	back_button = _top_button("VIEW_BACK", func(): show_view(_shop_from if view == View.SHOP else View.DRIVE))   # U42 줄로 왔으면 [뒤로] 한 번에 운전 화면
	route_button = _top_button("MINIGAME_ROUTE_OPEN", _open_route)
	map_button = _top_button("MAP_BUTTON", _open_map)
	route_button.visible = false
	music_button = _top_button("", func(): radio.visible = not radio.visible)   # U64 음표 → 라디오 판 (다시 누르면 닫힘)
	for st in ["normal", "hover", "pressed", "hover_pressed"]:   # 아이콘만이라 위아래 여백을 줄여 글자 단추 높이에 맞춤
		var sb := music_button.get_theme_stylebox(st).duplicate() as StyleBox
		sb.content_margin_top = Feel.MUSIC_BUTTON_PAD
		sb.content_margin_bottom = Feel.MUSIC_BUTTON_PAD
		music_button.add_theme_stylebox_override(st, sb)
	bgm = Bgm.new()
	add_child(bgm)
	radio = Radio.new()
	radio.bgm = bgm
	radio.toggle_button = music_button
	radio.visible = false
	add_child(radio)
	spec_panel = SpecPanel.new()   # U66
	add_child(spec_panel)
	picker = VehiclePicker.new()   # U63 라디오 판 다음 (창들은 그 위)
	picker.picked.connect(_pick_vehicle)
	picker.visible = false
	add_child(picker)

	_debug_label = Town.make_label(Feel.DEBUG_FONT_SIZE, Feel.COLOR_DEBUG)
	add_child(_debug_label)

	guide = Guide.new()   # 가게·마을·운전 화면 위, 창들(설정·대화·미니게임·엔딩) 아래
	add_child(guide)
	gauge = Gauge.new()   # U50 안내 말풍선 위
	gauge.burst.connect(func(first: bool): bgm.sfx("enhance_tier" if first else "enhance_up"))   # v11 U67 성공 불꽃 순간 효과음 (파일이 없으면 조용함)
	add_child(gauge)

	settings = SettingsPanel.new()
	settings.visible = false
	add_child(settings)
	settings.style_picked.connect(_on_style_picked)
	settings.close_pressed.connect(close_settings)
	settings.rush_picked.connect(_on_rush_picked)
	settings.pref_picked.connect(_on_pref_picked)
	settings.defaults_pressed.connect(_on_defaults_pressed)
	settings.small_scale_picked.connect(screen.set_small_scale)   # 바뀌면 small_scale_changed → 설정 창 값
	settings.on_top_picked.connect(func(on):
		screen.set_small_on_top(on)
		_show_screen_settings())
	settings.big_scale_picked.connect(func(k):
		screen.set_big_scale(k)
		_show_screen_settings())
	town.rush_accept_pressed.connect(_on_rush_accept)
	town.give_up_pressed.connect(_ask_fail.bind("give_up"))   # v11 U94 의뢰 줄 [포기]
	town.bundle_mult = balance.bundle_mult   # v11 U95 묶음 "×2" 글자
	screen.full_style_changed.connect(func(_style): _show_screen_settings())

	phone = PhoneDialog.new()
	phone.visible = false
	add_child(phone)
	phone.visit.call_pressed.connect(_on_recall)
	phone.close_pressed.connect(func(): phone.visible = false)

	call_dialog = CallDialog.new()
	call_dialog.visible = false
	add_child(call_dialog)
	call_dialog.day_picked.connect(_on_day_picked)
	call_dialog.close_pressed.connect(func(): call_dialog.visible = false)
	town.call_pressed.connect(_open_call)

	npc_dialog = NpcDialog.new()
	npc_dialog.visible = false
	add_child(npc_dialog)
	npc_dialog.close_pressed.connect(func(): npc_dialog.visible = false)
	npc_dialog.scratch_pressed.connect(_open_scratch)
	town.letter_pressed.connect(_open_letter)

	minigame = MinigameDialog.new()
	minigame.visible = false
	add_child(minigame)
	minigame.load_finished.connect(_on_load_finished)
	minigame.route_finished.connect(_on_route_finished)
	minigame.card_picked.connect(_on_card_picked)
	minigame.close_pressed.connect(func(): minigame.visible = false)

	ending = EndingDialog.new()
	ending.visible = false
	add_child(ending)
	ending.close_pressed.connect(func(): ending.visible = false)

	logo_dialog = LogoDialog.new()   # U55 설정 창보다 위
	logo_dialog.visible = false
	add_child(logo_dialog)
	logo_dialog.picked.connect(_on_logo_picked)
	logo_dialog.close_pressed.connect(func(): logo_dialog.visible = false)
	settings.logo_pressed.connect(func():
		logo_dialog.open(state.logo, false)
		_fit(logo_dialog))

	odds = OddsDialog.new()
	odds.visible = false
	add_child(odds)
	odds.close_pressed.connect(func(): odds.visible = false)
	panel.setting.odds_pressed.connect(_open_odds)
	helper_dialog = HelperDialog.new()   # v11 U98
	helper_dialog.visible = false
	add_child(helper_dialog)
	helper_dialog.close_pressed.connect(func(): helper_dialog.visible = false)
	helper_dialog.add_pressed.connect(_on_helper_ability)
	helper_dialog.reset_pressed.connect(_on_helper_reset)
	panel.office.driver_pressed.connect(_open_helper_driver)
	rank_popup = RankPopup.new()   # v11 U104
	rank_popup.visible = false
	add_child(rank_popup)
	rank_popup.close_pressed.connect(func(): rank_popup.visible = false)
	town.rank_pressed.connect(func():
		rank_popup.visible = not rank_popup.visible
		if rank_popup.visible:
			rank_popup.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
			_place_rank_popup())

	persona = PersonaDialog.new()
	persona.visible = false
	add_child(persona)
	persona.picked.connect(_on_persona_picked)
	persona.back_pressed.connect(_on_persona_back)
	persona.close_pressed.connect(func(): persona.visible = false)

	map_dialog = MapDialog.new()
	map_dialog.visible = false
	add_child(map_dialog)
	map_dialog.go_pressed.connect(_on_map_go)
	map_dialog.close_pressed.connect(func(): map_dialog.visible = false)

	box_dialog = BoxDialog.new()
	box_dialog.visible = false
	add_child(box_dialog)
	box_dialog.close_pressed.connect(func(): box_dialog.visible = false)
	town.box_pressed.connect(_open_box)
	for bt: BoxTab in [box_dialog.tab, panel.driver.box]:   # 보관함 창과 물류센터 [보관함] 탭이 같은 칸
		bt.open_at_pressed.connect(_on_box_open_at.bind(bt))
		bt.open_all_pressed.connect(_on_box_open_all.bind(bt))
		bt.auto_toggled.connect(_on_box_auto)
		bt.lost_pressed.connect(_open_lost)

	popup = ReturnPopup.new()
	popup.visible = false
	add_child(popup)

	ask = AskDialog.new()
	ask.visible = false
	add_child(ask)
	ask.yes_pressed.connect(_on_ask_yes)
	ask.no_pressed.connect(_on_ask_no)
	ask.close_pressed.connect(func(): ask.visible = false)   # v11 U107 ③ 의뢰는 아이콘에 남음

	var autosave := Timer.new()
	autosave.name = "Autosave"
	autosave.wait_time = AUTOSAVE_SECONDS
	autosave.ignore_time_scale = true
	autosave.autostart = true
	autosave.timeout.connect(_save)
	add_child(autosave)

	get_viewport().size_changed.connect(_layout)
	_layout()

	_open_return_popup(load_notice)
	_save()   # 꺼둔 동안 수익을 넣었으면 바로 저장 (다시 켰을 때 두 번 받지 않게)


## 큰 화면 위 버튼 하나 (글자 = 번역 키)
func _top_button(key: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	add_child(b)
	return b


func is_full() -> bool:
	return screen.mode == ScreenMode.Mode.FULL


## 작은 창 ↔ 큰 화면이 바뀜: 작은 창으로 가면 다음에 운전 화면부터, 큰 화면을 처음 열면 미뤄 둔 복귀 팝업
func _on_mode_changed(mode: ScreenMode.Mode) -> void:
	if mode == ScreenMode.Mode.SMALL:
		view = View.DRIVE
	elif not _popup_pending.is_empty():
		_popup_show(_popup_pending, _popup_pending[2] if _popup_pending.size() > 2 else false)
		_popup_pending = []
	_layout()


## 큰 화면 안 화면 바꾸기 (운전 / 마을 / 가게)
func show_view(v: View) -> void:
	view = v
	phone.visible = false   # 전화번호부는 운전·마을 화면 위 창 (화면을 바꾸면 닫힘)
	if v != View.VILLAGE:
		village.set_hover("")
	_layout()


## 창 크기·화면이 바뀌면 다시 배치 (mode_changed, size_changed, show_view)
func _layout() -> void:
	if not is_inside_tree():
		return   # 트리에서 빠진 뒤 창 크기 신호가 늦게 와도 (확인 스크립트가 main을 바꿔 끼울 때)
	var win := Vector2i(get_viewport_rect().size)
	var full := is_full()
	var canvas := Feel.BIG_CANVAS if full else small_canvas()
	canvas_scale = DesktopWindow.big_scale(win) if full else maxi(1, DesktopWindow.fit_scale(win, canvas))
	canvas_rect = Rect2(DesktopWindow.canvas_rect(win, canvas, canvas_scale))
	stage.size = canvas
	stage_rect.position = canvas_rect.position
	stage_rect.size = canvas_rect.size
	town.picture.visible = (not full or view == View.DRIVE) and town.side == null
	if town.side:
		town.side_show.visible = not full or view == View.DRIVE
	village.picture.visible = full and view == View.VILLAGE
	village.visible = full and view == View.VILLAGE
	panel.picture.visible = full and view == View.SHOP
	panel.visible = full and view == View.SHOP and not panel.intro   # U9: 잡담 중엔 메뉴 판 없음 (대화창만)
	panel.dialog.visible = full and view == View.SHOP
	small_button.visible = full
	settings_button.visible = full
	to_village_button.visible = full and view == View.DRIVE
	music_button.visible = full   # U64 어느 화면에서나 (라디오 판은 작게 하면 닫힘)
	map_button.visible = full and view != View.SHOP and map_unlocked()   # U28 운전·마을 (작은 창 없음), U41 갈 동네가 2개 이상이거나 할 일이 지도 차례부터
	back_button.visible = full and view != View.DRIVE
	if not full:
		settings.visible = false
		call_dialog.visible = false  # 작게 하면 닫힘 (전화 아이콘은 고를 때까지 남음)
		phone.visible = false
		npc_dialog.visible = false   # 작게 하면 닫힘 (편지봉투는 그날 동안 남음)
		minigame.visible = false     # 작게 하면 닫힘 (끝나기 전이면 아무것도 안 줌)
		ending.visible = false       # 작게 하면 닫힘 (물류센터 [기록]에서 다시 볼 수 있음)
		logo_dialog.visible = false  # U55 작게 하면 닫힘 (안 골랐으면 큰 화면을 다시 열 때 또)
		persona.visible = false
		odds.visible = false
		helper_dialog.visible = false   # U98
		rank_popup.visible = false      # U104
		ask.visible = false          # 작게 하면 닫힘 (전화는 벨이 끝날 때까지 아이콘에 남음, 끄기 경고는 [취소]와 같음)
		box_dialog.visible = false   # 작게 하면 닫힘 (상자는 보관함에 그대로)
		map_dialog.visible = false
		radio.visible = false
	_debug_label.visible = full and OS.is_debug_build() and view != View.SHOP   # U7: 가게는 왼쪽 아래 대화창과 겹쳐서 숨김 (치트 키는 그대로)
	village.set_hint(full and view == View.VILLAGE and not hint_seen)

	if not full:
		# 작은 창: 글자도 정수배 그대로 (1배 = 원래 크기)
		_ui_scale = 1.0
		town.small_canvas = Vector2(canvas)   # v11 U112 늘린 폭
		town.layout(canvas_rect.position, canvas_scale, canvas_scale, "small", 0.0)
		return

	# 큰 화면: 위쪽 줄 [뒤로]·[설정] [작게], 운전 화면은 오른쪽 아래 [마을로 가기]. 건물 화면·창들은 캔버스 크기 기준 배수
	var by_size := minf(canvas_rect.size.y / Feel.FULL_REF_SIZE.y, canvas_rect.size.x / Feel.FULL_REF_SIZE.x)
	_ui_scale = clampf(by_size, Feel.FULL_UI_SCALE_MIN, Feel.FULL_UI_SCALE_MAX)
	var m := Feel.FULL_MARGIN * _ui_scale
	for b in [small_button, settings_button, to_village_button, back_button, map_button]:
		b.add_theme_font_size_override("font_size", int(roundf(Feel.PANEL_BUTTON_SIZE * _ui_scale)))
		b.reset_size()
	small_button.position = Vector2(canvas_rect.end.x - m * 0.5 - small_button.size.x, canvas_rect.position.y + m * 0.5)
	settings_button.position = small_button.position - Vector2(settings_button.size.x + m * 0.5, 0)
	music_button.icon = Radio.icon(2 if canvas_scale >= 2 else 1, Bgm.is_on())   # U64 [설정] 왼쪽 음표 (A6 권함 2배), [지도]는 그 왼쪽
	music_button.custom_minimum_size = Vector2.ONE * settings_button.size.y
	music_button.reset_size()
	music_button.position = settings_button.position - Vector2(music_button.size.x + m * 0.5, (music_button.size.y - settings_button.size.y) / 2.0)
	map_button.position = music_button.position - Vector2(map_button.size.x + m * 0.5, 0)   # U28 [설정] 왼쪽 (U64 음표 왼쪽)
	radio.place(small_button.position.x + small_button.size.x, small_button.position.y + small_button.size.y + m * 0.5, canvas_scale)
	picker.place(canvas_rect.get_center().x, small_button.position.y, Feel.PANEL_BUTTON_SIZE * _ui_scale,   # U63 위 버튼 줄 가운데, 목록은 라디오 판 왼쪽까지
			canvas_rect.position.x + m * 0.5, radio.position.x - m * 0.5, _ui_scale)
	back_button.position = canvas_rect.position + Vector2(m * 0.5, m * 0.5)
	to_village_button.position = canvas_rect.end - to_village_button.size - Vector2(m * 0.5, m * 0.5)
	route_button.add_theme_font_size_override("font_size", int(roundf(Feel.PANEL_BUTTON_SIZE * _ui_scale)))
	route_button.reset_size()
	route_button.position = to_village_button.position - Vector2(route_button.size.x + m * 0.5, 0)
	var top := small_button.position.y + small_button.size.y + m * 0.25 - canvas_rect.position.y   # 위 버튼 줄 높이
	var text_k := canvas_scale * Feel.BIG_TEXT_PER_SCALE
	town.layout(canvas_rect.position, canvas_scale, text_k, VIEW_NAMES[view], top)
	village.layout(canvas_rect.position, canvas_scale, text_k)
	_fit_settings()
	call_dialog.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	phone.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	npc_dialog.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	ask.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	box_dialog.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	for bt: BoxTab in [box_dialog.tab, panel.driver.box]:   # U30 인벤토리 칸 = 캔버스 칸 × 정수배
		bt.set_canvas_scale(canvas_scale)
	map_dialog.set_ui_scale(_ui_scale)
	map_dialog.place(canvas_rect, canvas_scale)   # U30 지도 = 캔버스 전체 (그림 1:1 정수배)
	_fit(minigame)
	_fit(ending)
	_fit(logo_dialog)
	_debug_label.add_theme_font_size_override("font_size", int(roundf(Feel.DEBUG_FONT_SIZE * _ui_scale)))
	panel.set_ui_scale(Feel.GARAGE_SCALE * _ui_scale)
	panel.layout(canvas_rect.position, canvas_scale, top)   # 가게: 오른쪽 메뉴 판은 위 버튼 줄 아래, 대화창은 왼쪽 아래
	var debug_h := _debug_label.get_combined_minimum_size().y if _debug_label.visible else 0.0
	_debug_label.position = Vector2(canvas_rect.position.x + m * 0.5, canvas_rect.end.y - m * 0.25 - debug_h)


## 설정 창 배수: 다른 창과 같은 배수, 캔버스 높이에 안 들어가면(v10d 묶음 3개, 2배 큰 화면) 들어갈 때까지 조금씩 줄임.
## 창 크기 줄은 열 때 버튼이 생겨서 높이가 바뀜 → 열 때도 부름
func _fit_settings() -> void:
	_fit(settings)


## 창을 다른 창과 같은 배수로, 캔버스 높이에 안 들어가면 들어갈 때까지 조금씩 줄임 (설정 창, v11 U17 미니게임 창: 판마다 높이가 다름)
func _fit(c: Control) -> void:
	var k := Feel.GARAGE_SCALE * _ui_scale
	c.set_ui_scale(k)
	for i in 8:   # 0.95씩 8번 = 66%까지
		if c.get_combined_minimum_size().y <= canvas_rect.size.y:
			return
		k *= 0.95
		c.set_ui_scale(k)


## v11 U104 순위 팝업: 채우고 "N위" 글 바로 아래 (캔버스 안으로)
func _place_rank_popup() -> void:
	rank_popup.refresh(balance, state)
	rank_popup.reset_size()
	var r := town.rank_rect()
	var p := Vector2(r.position.x, r.end.y + Feel.RANK_POPUP_GAP)
	rank_popup.position = p.clamp(canvas_rect.position, canvas_rect.end - rank_popup.size).round()


## 가운데에 놓을 창 (설정·요일·NPC·복귀 팝업): 캔버스 가운데
func _center(c: Control) -> void:
	c.reset_size()
	c.position = (canvas_rect.position + (canvas_rect.size - c.size) / 2.0).max(canvas_rect.position)


func _process(delta: float) -> void:
	var t := state.truck(TRUCK)
	var now := now_local()
	Master.tick(state, balance, now, rng)
	Rush.tick(state, balance, delta, rng)
	LongJob.tick(state, balance, delta, rng)   # 알림은 state에도 들어감 (돌려준 목록은 안 씀: 두 번 뜸)
	if LongJob.active(state):   # U26 옆 화면 지역 맵 (set_drive보다 먼저. 끝난 뒤에도 그 장거리 바퀴 끝까지 그대로)
		town.long_map = Feel.SIDE_LONG_JOBS.get(LongJob.job_id(state), "long")
	Contract.tick(state, balance, delta)
	Stats.tick(state, delta / Engine.time_scale if Engine.time_scale > 0.0 else delta)   # 켜 둔 시간은 진짜 초 (F2 배속과 상관없이)
	if not is_full():   # U29 할 일 "작은 창으로 10분": 작은 창인 진짜 초
		Quest.note_small(state, delta / Engine.time_scale if Engine.time_scale > 0.0 else delta)
	Achievement.check(state, balance)
	town.set_truck_count(state.trucks.size())
	town.set_logo(state.logo)   # v11 U55
	town.set_truck_stars(state.trucks.map(func(t): return t.star))   # U36 구간 겹·작은 창 "+N"
	if not (is_full() and view == View.DRIVE):   # U66 운전 화면을 떠나면 닫힘·손 모양 되돌림
		spec_panel.visible = false
		if town.side != null and town.side.hover_truck:
			town.side.hover_truck = false
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_watch_earned()   # v11 U71
	if spec_panel.visible:
		spec_panel.set_spec(_spec_data(_vehicle_now()))
		spec_panel.keep = [_truck_window_rect(), picker.button.get_global_rect(), picker.list.get_global_rect() if picker.list.visible else Rect2()]   # 탈것 고르기는 판을 안 닫음
		_place_spec()
	picker.visible = _picker_on()   # U63 탈것 고르기 (보일 때만 목록 자료를 만듦)
	if picker.visible:
		picker.set_list(_vehicle_groups(), _vehicle_now())
	for i in state.trucks.size():
		_advance_truck(i, delta)
	# 운전 장면 (v10b): 보이는 트럭의 노선·진짜 배수·하는 일·남는 정차 몫·오버부스트·돌발 종류 (여기서만 넣음).
	# U6: 다음에 설 곳이 다가오게 구간 진행·서는 곳 수·이번 바퀴 연속 배송 곳 (돌발 종류는 이번 바퀴에 걸렸을 때만: lap_delay > 0)
	var v := town.view_truck
	var vt := state.truck(v)
	bgm.map_id = Company.truck_view_map(state, v)   # U64 보는 맵 곡
	var note := Radio.icon(2 if canvas_scale >= 2 else 1, Bgm.is_on())   # 꺼지면 icon_music_off
	if music_button.icon != note:
		music_button.icon = note
	var route := Trip.route_id(state, v, balance)
	town.lap_route = route   # v11 U65 옆 화면 땅 빠르기는 돈 버는 노선 길이 (보는 동네는 그림만: 시골을 봐도 주택가 빠르기)
	if route != "long":   # U28 보기만: 보는 동네 그림 (장거리 바퀴는 의뢰 지역이 먼저)
		route = Feel.MAP_VIEW_ROUTES.get(Company.truck_view_map(state, v), route)   # U36 트럭마다 보이는 동네
	town.load_secs = _load_seconds(v) if Trip.phase(balance, state, v) == "load" else 0.0   # v11 U109 "짐 싣는 중" 막대가 처음 싣기부터 차오르게
	town.set_drive(route, Trip.speed_mult(balance, state, v), Trip.phase(balance, state, v),
			Trip.unload_left(balance, state, v), vt.boost_lap and not town.dice_hides(v), incident_kinds.get(v, "") if vt.lap_delay > 0.0 else "",
			Trip.lap_stop_progress(balance, state, v), Trip.stops(balance, state, v), vt.lap_clock, vt.lap_delay,
			v == TRUCK and Trip.laps_to_fuel(balance, state) == 1)   # v11 U11: 이번 바퀴 끝에 주유 → 옆 화면 물류센터 앞 주유소
	if town.side:   # v11 U108 낮밤: 옆 화면 색조·밤 불빛, 마을 그림도 같은 색조
		town.side.set_hour(day_hour())
		village.picture.modulate = town.side.day_tint
	if town.side:   # v11 U23 보이는 트럭 짐칸 옆 졸업 스티커 (TruckState.stickers 차례)
		town.side.stickers = vt.stickers.map(func(k): return [k["kind"], k["perfect"]])
		town.side.proto_trail = proto_parts(v) >= Feel.PROTO_TRAIL_PARTS and Prefs.get_value("ui/truck_fx")   # U37 빛 꼬리 (v11 U77 트럭 이펙트를 끄면 없음)
	_show_events(state.take_events())
	screen.hold_quit(LongJob.active(state))
	town.set_long_job(LongJob.active(state), LongJob.left_seconds(state, balance), LongJob.bonus_so_far(state), Fmt.job_name(LongJob.job_id(state)))
	town.set_hud(state.money, state.truck(_vehicle_now()).star, state.driver_level)   # v11 U63 보고 7: 큰 "+N" = 보는 탈것 (가게면 고른 트럭)
	town.set_mult(Power.times_num(balance, state, v), company_hourly(), state.trucks.size())   # v11 U49 보는 트럭 "×N배", U83 회사 전체 시간당
	if not gauge.active():   # U50 계기판이 다 보여 준 뒤에 U49 팝업 (지시서 "그 뒤")
		_watch_power()
	else:
		var cr := canvas_rect   # 큰 화면 왼쪽 그림 = 캔버스 왼쪽 절반 (가게 팝업과 같은 자리 기준)
		var rad := minf(cr.size.x / 2.0, cr.size.y) * Feel.GAUGE_RADIUS
		gauge.dial = Rect2(Vector2(cr.position.x + cr.size.x / 4.0, cr.position.y + cr.size.y * Feel.GAUGE_CENTER_Y) - Vector2(rad, rad), Vector2(rad, rad) * 2.0)
	_watch_rank()
	var nb := Enhance.block_reason(state, balance, v)   # v11 U39 보는 트럭의 다음 강화 (비용, 막힌 까닭은 계산 쪽 그대로)
	town.set_next_enhance(NEXT_KINDS[nb], vt.star, 0 if nb == Enhance.Block.MAX_STAR else Economy.enhance_cost(balance, vt.star, state),
			state.money)
	town.set_fuel_due(state.fuel_due if Trip.laps_to_fuel(balance, state) == 1 or state.fuel_debt > 0 else 0)   # U41 다음 바퀴가 주유이거나 외상일 때만
	var buff := Minigame.load_buff(state)   # v11 U17 짐 싣기 보너스 남은 바퀴
	town.set_load_buff(buff["laps"], buff["bonus"])
	_check_unlocks()
	town.set_point_dot(Ability.points_left(state) > 0 and unlocks["dot"])   # U41 안내가 능력치 단계에 온 뒤부터
	var fusable := Gear.fusable(balance, state)   # v11 U114 합성할 수 있음 → 왼쪽 위 판 부품 아이콘·마을 튜닝숍 간판 점
	town.set_gear_dot(fusable[0][0] if not fusable.is_empty() else "", fusable[0][1] + 1 if not fusable.is_empty() else 0)
	village.set_tuning_alert(not fusable.is_empty())
	_helper_hint()
	var long_ring: bool = LongJob.ringing(state) and not Rush.is_ringing(state)   # U25 의뢰 벨 (급송 벨이 먼저)
	town.set_rush(Rush.is_ringing(state) or long_ring, LongJob.ring_left(state, balance) / balance.long_ring_seconds if long_ring
			else state.rush_ring / balance.rush_ring_seconds, Rush.parcels_left(state),
			not long_ring or LongJob.ring_left(state, balance) > 0.0)   # v11 U107 ③ (C61) 처음 울림만 막대·흔들림, 그 뒤 다음 전화까지 느낌표
	town.set_quest(_quest_line())
	var boxes := Box.count(state)   # U27 보관함 아이콘: 수 + 황금(먼저)·파랑 색 점
	town.set_box(boxes.values().reduce(func(a, c): return a + c, 0),
			Feel.COLOR_BOX["gold"] if boxes.get("gold", 0) > 0 else (Feel.COLOR_BOX_TAPE["blue"] if boxes.get("blue", 0) > 0 else Color.TRANSPARENT))
	for bt: BoxTab in [box_dialog.tab, panel.driver.box]:
		if bt.is_visible_in_tree():
			bt.show_state(Box.list(state), _box_stacks(), Box.auto_open(state))
			if bt.page == "book":   # U31 도감 탭
				bt.show_book(Box.book(state, balance), Box.book_bonus(state, balance), Box.book_sets(state, balance))
	village.set_guest(Visitor.today(state))   # 명장 → 정비소, 마술사 → 튜닝숍 테두리 (가게 안 도형은 shop.refresh)
	var can_pick := not Visitor.pick_days(state, now).is_empty()
	town.set_call(can_pick)
	town.set_book(phone_alert)
	if call_dialog.visible and not can_pick:
		call_dialog.visible = false   # 주가 바뀜
	var visitor := _visitor_info()
	town.set_letter(visitor["who"] != "", _letter_key(visitor) != _letter_read)
	if npc_dialog.visible and npc_dialog.who != visitor["who"]:
		npc_dialog.visible = false   # 날이 바뀌어 NPC가 떠남
	village.set_office(true)   # v11 U61 시골(개인 기사)에도 사무실 [순위] (C34 시골 순위)
	town.set_rank(Company.rank(balance, state))
	if panel.dialog.visible:   # 가게 화면 (잡담 중에도: 이벤트 NPC 도형)
		panel.refresh(balance, state)
	if popup.visible:
		_place_popup()
	if settings.visible:
		_center(settings)
	if phone.visible:
		phone.refresh(balance, state)
		_center(phone)
	if call_dialog.visible:
		_center(call_dialog)
	if npc_dialog.visible:
		_center(npc_dialog)
	route_button.visible = is_full() and view == View.DRIVE and Minigame.route_ready(state) and not minigame.visible
	if minigame.visible:
		_center(minigame)
	if ending_pending > 0 and is_full() and not popup.visible:
		_open_ending()
	if ending.visible:
		_center(ending)
	if _logo_wanted() and is_full() and not logo_dialog.visible and not popup.visible and not ending.visible:   # U55 새 게임 처음 로고 고르기
		logo_dialog.open(state.logo, true)
		_fit(logo_dialog)
	if logo_dialog.visible:
		_center(logo_dialog)
	if persona.visible:
		_center(persona)
	if odds.visible:
		_center(odds)
	if helper_dialog.visible:   # U98 트럭이 없어지거나 (F3) 잠기면 닫음
		if helper_dialog.truck >= state.trucks.size() or not Ability.unlocked(state, helper_dialog.truck):
			helper_dialog.visible = false
		else:
			helper_dialog.refresh(balance, state)
			_center(helper_dialog)
	if box_dialog.visible:
		_center(box_dialog)
	if rank_popup.visible:   # U104 순위 글이 안 보이면 (가게·작은 창) 닫음
		if town.rank_shown():
			_place_rank_popup()
		else:
			rank_popup.visible = false
	if map_dialog.visible:
		map_dialog.refresh(Company.map_list(state, balance), _truck_maps(), town.view_truck)
	if ask.visible:
		_refresh_ask()
	_show_guide()
	if _measuring:
		_measure_seconds += delta
	if _debug_label.visible:
		_update_debug_label()


## v11 U105 묶음 배송이 이어지다 끊기면 (묶음이 아닌 배송이 오거나 새 묶음이 1부터) 이어진 동안의 "+$" 합 → 트럭 위 "묶음 합계 +$N (M연속)" 한 번 크게 (2연속 이상만).
## amount = 그 배송 "+$" 글 금액 (팁은 뺌)
func _bundle_step(i: int, bundle: int, amount: int) -> void:
	var run: Dictionary = bundle_sum.get(i, {})
	if bundle > 0 and bundle >= int(run.get("n", 0)):   # 이어짐 (한 집 상자 여럿 = 같은 n)
		bundle_sum[i] = { "sum": int(run.get("sum", 0)) + amount, "n": bundle }
		return
	if int(run.get("n", 0)) >= 2:
		town.show_bundle_total(run["sum"], run["n"], i)
	bundle_sum.erase(i)
	if bundle > 0:   # 끊긴 바로 다음 집이 또 새 묶음
		bundle_sum[i] = { "sum": amount, "n": bundle }


## 트럭 i를 delta초 진행 (Trip.advance) → 배송 이벤트("+금액" = 내 돈으로 들어온 금액)를 운전 장면 그 트럭 위에 (보이는 트럭만 글자)
func _advance_truck(i: int, delta: float) -> void:
	var events := Trip.advance(state, balance, i, delta, rng)
	if Trip.route_id(state, i, balance) == "long":   # 장거리: 서는 곳마다 "+돈" 하나 (v9b: 한 곳 상자 5개 = 5건 몫)
		events = merge_stops(events)
	_watch_leg(i)   # v11 U93 알림 처리 (오버부스트! 글)보다 먼저 굴림
	var sprite: Truck = town.trucks[i]
	sprite.boosting = state.truck(i).boost_lap and not town.dice_hides(i)   # U93 주사위가 구르는 동안은 결과를 안 보임
	sprite.wrap = state.truck(i).wrap   # v8a: 입힌 랩핑대로 차체 색
	# v9: 사이드 스텝 등급대로 발판·파워게이트 (안 열렸으면 없음)
	sprite.step = state.truck(i).part(SIDE_STEP)["grade"] if Setting.unlocked(balance, state, i, SIDE_STEP) else -1
	for e in events:
		match e["type"]:
			"parcel":
				var bundle := int(e.get("bundle", 0))   # v11 U95 묶음 배송 (C51: 이 집 돈은 이미 × bundle_mult, n = 이어진 수)
				town.show_payout(e.get("banked", e["pay"]), e.get("kind", "normal"), e.get("rush", false), i, e.get("fuel", 0), e.has("banked"), bundle)   # U94 의뢰 중 = 쌓인 금액
				_bundle_step(i, bundle, e.get("banked", e["pay"]))   # U105 ("+$" 글 뒤: 합계는 그 위에)
				if bundle > 0 and town.shows(i):   # 이어질수록 높게 (보이는 트럭만)
					bgm.sfx("bundle", pow(2.0, minf(Feel.BUNDLE_SEMITONES * (bundle - 1), Feel.BUNDLE_SEMITONES_MAX) / 12.0))
				earned_total += e["pay"]
				parcels_total += e.get("boxes", 1)
				if _measuring:
					_measure_earned += e["pay"] - e.get("fuel", 0)   # v11 C4: 시간당 수입(기름값 뺀 순수익)과 견줌
			"fuel":   # v11 C4·U11: 내 트럭 바퀴 끝 주유 (돈은 계산 쪽이 이미 뺌) → 트럭 위 "-N원"·외상, "주유 중"
				town.show_fuel(e["paid"], e["left"])
			"spare":   # 바로 앞 배송에서 나옴
				town.show_spare(i)
				spares_found += 1
			"boost", "boost_leg":   # 이 구간은 오버부스트 (트럭 뒤 불꽃은 boosting으로 구간 내내. v11 C49 boost = 바퀴 첫 구간, boost_leg = 중간 구간)
				town.show_boost(i)
				boosts_found += 1
			"incident":   # 장거리 바퀴 출발 때 펑크·졸음 (돈은 그대로, 그 바퀴만 늦어짐)
				incident_kinds[i] = e["kind"]   # 운전 장면 갓길·휴게소 그림 (둘 다 걸리면 나중 것)
				town.notify(func(): return tr(INCIDENT_KEYS[e["kind"]]) % (tr("TRUCK_TAB_MINE") if i == 0 else tr("TRUCK_TAB_HELPER") % (i + 1)))
			"tip":   # 바로 앞 배송에서 팁 (돈은 계산 쪽이 이미 더함) → "+금액" 옆에 "팁!"
				town.show_tip(e.get("banked", e["pay"]), i)   # U94 의뢰 중 = 쌓인 금액
				earned_total += e["pay"]
				tips_found += 1
				tips_total += e["pay"]
				if _measuring:
					_measure_earned += e["pay"]


## v11 U93 트럭 i의 구간이 바뀌었으면 (구간 번호가 달라짐·새 바퀴 = 바퀴 시계가 줄어듦) 주사위 (그 구간 걸렸나). 처음 본 프레임·오버부스트 줄 없음 = 안 굴림
func _watch_leg(i: int) -> void:
	var t := state.truck(i)
	var leg := Trip.boost_leg(balance, state, i)
	var was: Array = _leg_seen.get(i, [])
	_leg_seen[i] = [t.lap_clock, leg]
	if not was.is_empty() and (leg != was[1] or t.lap_clock < was[0]) and Trip.overboost_chance(balance, t) > 0.0:
		town.roll_dice(i, Trip.leg_boosted(state, i, leg), leg)


## 장거리 (v9b): 한 곳(같은 "house"가 이어짐)에서 내린 상자들의 배송 이벤트를 하나로 → "+돈" 하나 = 그 곳 상자 수(boxes)만큼의 돈.
## 대형·VIP·급송 글자는 하나라도 있으면 붙임, 그 곳 팁도 합쳐 하나 (합친 "+돈" 바로 뒤라 그 옆에 붙음). 스페어·오버부스트는 그대로
static func merge_stops(events: Array) -> Array:
	var out := []
	var at := -1       ## out에서 지금 곳 합친 배송의 자리
	var tip_at := -1   ## out에서 지금 곳 합친 팁의 자리
	for e: Dictionary in events:
		match e["type"]:
			"parcel":
				if at >= 0 and out[at]["house"] == e["house"]:
					var p: Dictionary = out[at]
					p["pay"] += e["pay"]
					p["gross"] += e["gross"]
					p["fuel"] = p.get("fuel", 0) + e.get("fuel", 0)
					if e.has("banked"):   # v11 U94 의뢰 중 쌓인 금액
						p["banked"] = p.get("banked", 0) + e["banked"]
					p["boxes"] += 1
					p["rush"] = p["rush"] or e["rush"]
					if KIND_RANK[e["kind"]] > KIND_RANK[p["kind"]]:
						p["kind"] = e["kind"]
				else:
					at = out.size()
					tip_at = -1
					out.append(e.merged({ "boxes": 1 }))
			"tip":
				if tip_at >= 0:
					out[tip_at]["pay"] += e["pay"]
					out[tip_at]["gross"] += e["gross"]
					if e.has("banked"):
						out[tip_at]["banked"] = out[tip_at].get("banked", 0) + e["banked"]
				else:
					tip_at = out.size()
					out.append(e.duplicate())
			_:
				if e["type"] == "boost":   # 새 바퀴: 집 번호가 0부터 다시
					at = -1
				out.append(e)
	return out


# ---------------- 저장 · 꺼둔 동안 수익 ----------------

## 저장 파일을 읽어 상태를 되살리고 꺼둔 동안을 넣는다 (Trip.apply_offline).
## 알려줄 일(백업에서 살림 / 옛 형식 파일을 남김 / 깨져서 새로 시작)이 있으면 그 글자를 돌려준다.
func _load_save() -> String:
	var r := Save.read_file(save_path, balance)
	_load_debug(r["status"] == Save.Status.OK)   # v11 U106 새 판이면 0부터
	var broken_name := save_path.get_file() + ".broken"
	match r["status"]:
		Save.Status.OK:
			state = r["state"]
			var away := Time.get_unix_time_from_system() - float(r["saved_at"])
			Master.tick(state, balance, now_local(), rng)   # 주가 바뀐 뒤 켰으면 꺼둔 동안 배송이 새 주에 들어가게 (먼저)
			var rank_before := Company.rank(balance, state)   # v11 U69 꺼 둔 동안 바뀐 것 (계산이 이미 하는 것만: 순위·기사 레벨)
			var level_before := state.driver_level
			offline_report = Trip.apply_offline(state, balance, away)
			offline_report["away_seconds"] = away
			offline_report["rank_before"] = rank_before
			offline_report["level_before"] = level_before
			offline_report["rank_after"] = Company.rank(balance, state)   # 꺼 둔 동안만 (켠 뒤 할 일 보상 레벨업 등은 안 셈)
			offline_report["level_after"] = state.driver_level
			offline_report["boxes"] = Box.apply_offline(state, balance, away, rng)   # U27 꺼 둔 동안 들어온 상자 (Trip 뒤)
			if r["recovered"]:
				push_warning("저장 파일이 깨져서 백업에서 살림: " + r["error"])
				return tr("LOAD_RECOVERED") % broken_name
		Save.Status.NONE:
			if r["old_kept"] != "":
				return tr("LOAD_OLD_KEPT") % r["old_kept"].get_file()
		Save.Status.BROKEN:
			push_warning("저장 파일이 깨져서 새로 시작: " + r["error"])
			return tr("LOAD_BROKEN") % broken_name
	return ""


## 복귀 팝업: 알릴 일(notice)이 있으면 그게 큰 글자, 꺼둔 동안 요약은 아래 작은 글자로.
## 작은 창이면 큰 화면을 처음 열 때까지 미룸 (_on_mode_changed)
func _open_return_popup(notice: String) -> void:
	var away_lines := _offline_lines()
	var lines := []
	if notice != "":
		lines = [notice, "\n".join(away_lines)]
	elif not away_lines.is_empty():
		lines = [away_lines[0], away_lines[1]]
	if lines.is_empty():
		return
	if is_full():
		_popup_show(lines, notice == "")
	else:
		_popup_pending = lines + [notice == ""]


## 복귀 팝업 열기: 알림이 없는 꺼 둔 동안 요약이면 v11 U69 금액이 차오름 (그 밖은 글 그대로)
func _popup_show(lines: Array, count: bool) -> void:
	var away: float = offline_report.get("away_seconds", -1.0)
	if count and away >= 0.0 and not offline_report.get("ignored", true):
		popup.open_count(tr("RETURN_MAIN"), Fmt.away(away), offline_report["money"], lines[1])
	else:
		popup.open(lines[0], lines[1])


## 돌아왔을 때 요약 두 줄 [큰 글자, 작은 글자]: 번 돈 / 배송·스페어 (+ 노하우 경험치) + 창고가 꽉 찼는지.
## 저장이 없었거나 3분 안에 다시 켰으면(계산 쪽 ignored) 빈 목록. 시계가 거꾸로 갔으면 0원인 이유
func _offline_lines() -> PackedStringArray:
	if offline_report.is_empty():
		return PackedStringArray()
	var away: float = offline_report["away_seconds"]
	if away < 0.0:   # 계산 쪽은 ignored로 주지만, 0원인 이유를 알려 줌
		return PackedStringArray([tr("RETURN_MAIN_ZERO"), tr("RETURN_CLOCK_BACK") % Fmt.away(away)])
	if offline_report["ignored"]:
		return PackedStringArray()
	var main_text := tr("RETURN_MAIN") % [Fmt.away(away), Fmt.money(offline_report["money"])]
	var cap := Fmt.num(Depot.cap_hours(balance, state))
	var rate := Fmt.percent(Depot.rate(balance, state))
	var rule := tr("RETURN_FULL") % [cap, rate] if offline_report["full"] else tr("RETURN_NOTE") % [rate, cap]
	var note := tr("RETURN_DETAIL") % [offline_report["parcels"], offline_report["spares"]]
	if offline_report["xp"] > 0:   # 노하우가 있을 때만 (꺼둔 동안 경험치)
		note += "\n" + tr("RETURN_XP") % offline_report["xp"]
	if offline_report.get("contract", 0) > 0:   # 기업 계약 번 돈 (세금 떼기 전. 세금은 아래 줄에 같이)
		note += "\n" + tr("RETURN_CONTRACT") % Fmt.money(offline_report["contract"])
	var got: Dictionary = offline_report.get("boxes", {})   # U27 꺼 둔 동안 들어온 상자 (없으면 줄 없음)
	var box_n: int = got.get("brown", 0) + got.get("blue", 0) + got.get("gold", 0)
	if box_n > 0:
		note += "\n" + tr("RETURN_BOX") % [box_n, got.get("gold", 0), got.get("blue", 0)]
	var gear: Dictionary = offline_report.get("gear", {})   # v11 U114 (C65) 꺼 둔 동안 모인 부품 (없으면 줄 없음)
	if int(gear.get("count", 0)) > 0:
		note += "\n" + tr("RETURN_GEAR") % int(gear["count"]) + (" · " + tr("RETURN_GEAR_SOLD") % Fmt.money(gear["money"]) if int(gear.get("money", 0)) > 0 else "")
	if Company.stage(state) >= GameState.AGENCY:   # 대리점이면 뗀 것 (위 큰 글자 돈 = 떼고 난 내 돈)
		note += "\n" + tr("RETURN_STAFF_TAX") % [Fmt.money(offline_report["staff"]), Fmt.money(offline_report["tax"])]
	note += "\n" + rule
	var changed := _offline_changes()   # v11 U69 그동안 바뀐 것
	if changed != "":
		note = changed + "\n" + note
	return PackedStringArray([main_text, note])


## v11 U69 꺼 둔 동안 바뀐 것 (계산이 이미 한 것만): 순위가 올랐으면 "순위 5위 → 3위", 기사 레벨이 올랐으면 "기사 레벨 7 → 8". 없으면 ""
func _offline_changes() -> String:
	var out := PackedStringArray()
	var rb: int = offline_report.get("rank_before", 0)
	var ra: int = offline_report.get("rank_after", 0)
	if rb > 0 and ra > 0 and ra < rb:
		out.append(tr("RETURN_RANK_UP") % [rb, ra])
	var lb: int = offline_report.get("level_before", 0)
	var la: int = offline_report.get("level_after", 0)
	if lb > 0 and la > lb:
		out.append(tr("RETURN_LEVEL_UP") % [lb, la])
	return "\n".join(out)


## 큰 운전 화면 "다음 할 일" 한 줄: 이름 + 진행 "3/20" (튜토리얼 동안은 앞에 "튜토리얼 3/10 · "). 다 끝났으면 "다음 할 일 없음"
func _quest_line() -> String:
	var q := Quest.current(balance, state)
	if q.is_empty():
		return tr("QUEST_NONE")
	var pr := Quest.progress(balance, state)
	var tp := Quest.tutorial_progress(state, balance)
	if tp["done"] < tp["total"]:
		return tr("TOWN_QUEST_TUTORIAL") % [tp["done"], tp["total"], Fmt.quest_name(q["id"]), mini(pr[0], pr[1]), pr[1]]
	if q.get("kind", "") == "agency" and Company.found_lock(balance, state) == "rank1":   # v11 U61 창업은 시골 1위부터
		return tr("TOWN_QUEST_RANK1") % [Fmt.quest_name(q["id"]), Company.rank(balance, state)]
	return tr("TOWN_QUEST") % [Fmt.quest_name(q["id"]), mini(pr[0], pr[1]), pr[1]]


## 튜토리얼 할 일을 다 끝냈나
func _tutorial_done() -> bool:
	var tp := Quest.tutorial_progress(state, balance)
	return tp["done"] >= tp["total"]


## 계산 쪽 알림 → 동네 알림 (동네가 하나씩 차례로 띄움).
## 할 일 끝·강화 첫 달성 바로 뒤에 온 레벨업·만렙은 같은 알림에 줄을 더해 하나로 (한 번에 여러 레벨이면 마지막 레벨, 포인트는 합)
func _show_events(events: Array) -> void:
	var cur := {}
	var gift := []    # v11 U114 확정 지급 부품 (한 줄로)
	var fused := []   # U114 이번 프레임 합성
	var achieved := []   # 이번 프레임에 달성한 업적 (마지막에 한 알림으로)
	var helper_levels := {}   # U98 트럭 → 이번 프레임 마지막 레벨
	for e: Dictionary in events:
		match e["type"]:
			"tier_reached":   # v11 U67 엔진 구간에 처음 닿음 (그 트럭)
				var tk: int = Tier.list(balance).map(func(x): return int(x["star"])).find(int(e["star"]))
				var who: String = tr("TRUCK_TAB_MINE") if int(e["truck"]) == 0 else tr("TRUCK_TAB_HELPER") % (int(e["truck"]) + 1)
				town.notify(tr("NOTICE_TIER") % [who, int(e["star"]), Fmt.tier_perks(Tier.perks(balance, tk))])
			"achievement":
				achieved.append(e)
			"part_drop":   # v11 U114 (C65) 켜 둔 동안 드랍 → 다음 배달한 집에서 부품 아이콘이 트럭으로. 확정 지급은 한 줄 알림
				if e.get("gift", false):
					gift.append(e)
				else:
					town.drop_part(e["part"], int(e["grade"]), tr("GEAR_DROP_TEXT") % [panel.setting.grade_name(e["grade"]), panel.setting.part_name(e["part"])])
			"fused":
				fused.append(e)
			"part_graduated":
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_GEAR_GRADUATED") % panel.setting.part_name(e["part"]) }
			"part_sold":
				town.notify(func(): return tr("NOTICE_GEAR_SOLD") % [int(e["count"]), Fmt.money(e["money"])])
			"wanted_changed":
				if e["part"] != "":
					town.notify(func(): return tr("NOTICE_GEAR_WANTED") % panel.setting.part_name(e["part"]))
			"quest_done":
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_QUEST") % [Fmt.quest_name(e["id"]), Fmt.money(e["money"]), e["xp"]] }
				if not tutorial_seen and _tutorial_done():   # 이 할 일로 튜토리얼 끝 → 축하 한 줄 (한 번만)
					tutorial_seen = true
					cur["tutorial"] = true
			"milestone":
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_MILESTONE") % [e["star"], e["xp"]] }
			"level_up":
				cur["level"] = e["level"]
				cur["points"] = cur.get("points", 0) + e["points"]
			"max_level":
				cur["max"] = true
			"helper_level_up":   # v11 U98 (C56) 보조 기사 레벨업: 조용한 한 줄 (트럭마다 이번 프레임 마지막 레벨)
				helper_levels[int(e["truck"])] = int(e["level"])
			"weekly_done":   # 경험치 보상으로 레벨업하면 그 줄이 이 알림에 붙음
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_WEEKLY") % [Fmt.money(e["money"]), Fmt.count(e["xp"])] }
			"visitor":   # NPC가 옴 (명장 포함. 그날 한 번. 부품상은 선물이 이미 들어옴)
				_notify(cur)
				var on := Visitor.master_bonuses_on(state, balance)   # 방문 처리 바로 뒤 = 그날 켜진 명장 보너스 (알림 = 판, U56)
				cur = { "head": func(): return _visitor_notice(e, on) }
			"visit_missed":   # 방문을 놓침 (돈이 걸린 일이라 알림 끄기여도 띄움)
				var missed: String = MISSED_KEYS[e["reason"]].pick_random()
				town.notify(func(): return tr(missed) % _npc_name(e["who"]), true)
			"card":   # 명함 (튜닝숍 [방문] 칸 "!"는 그 칸을 열 때까지)
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_CARD") % _npc_name(e["who"]) }
				phone_alert = true   # 전화 아이콘 "!" (전화번호부를 열면 꺼짐)
			"agency_founded":   # 창업 할 일 끝 알림은 다음 Quest.check에서 따로
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_AGENCY") }
			"rank_first", "chapter_first":   # 지금 장에서 처음 1위 (계산 쪽이 장마다 한 번). U61 1장 = 시골 1위·U20 2장 = 주택가 1위 작은 축하, 3장 = 엔딩 창 (작은 창이면 큰 화면을 열 때).
				# 옛 이름 rank_first (C9 ① 전)도 같이: 장 번호가 없으면 지금 장. 같은 장이 두 번 오면 한 번만
				var k := clampi(e.get("chapter", Company.chapter(state)), 1, 3)
				_note_rank1(k)   # v11 U106
				if ending_pending != k:
					_notify(cur)
					cur = { "head": func(): return tr("NOTICE_CHAPTER_FIRST_%d" % k) }
					ending_pending = k
			"chapter_advance":   # [도시 진출]을 누름 → 축하 알림 (새 라이벌 수 = 그 장 라이벌)
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_CHAPTER_ADVANCE") % Company.rival_names(balance, state).size() }
			"long_call":   # U25 장거리 의뢰 전화가 옴 (벨은 전화 아이콘 막대)
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_LONG_CALL") }
			"first_spare":   # v11 U107 ② (C61) 어느 트럭이든 처음 +18 → 스페어 1개 선물
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_FIRST_SPARE") % Enhance.first_risky_star(balance) }
			"long_resumed":   # v11 U100 (C59) 유예 안에 다시 켜서 멈춘 의뢰를 이어 감
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_LONG_RESUMED") }
			"long_call_missed":
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_LONG_MISSED") }
			"long_done":   # U94 쌓인 돈이 한 번에 들어옴 (pay = 세금 뗀 받은 돈): 운전 화면·작은 창 = 가운데 큰 글, 아니면 알림
				_notify(cur)
				cur = {}
				town.show_long_done(int(e.get("pay", e["bonus"])))
			"long_failed":   # 돈이 걸린 일이라 알림 끄기여도 띄움
				town.notify(func(): return tr("NOTICE_LONG_FAILED") % Fmt.money(e.get("lost", 0)), true)
			"box":   # U27 새 상자 (아이콘은 set_box가 커졌다 돌아옴, 작은 창에서도). 꺼 둔 동안이면 count, 자동 열기면 items (연 내용)
				_notify(cur)
				cur = { "head": _box_notice.bind(e) }
			"lost_found":   # U27 분실물 (보관함 창 [분실물 보기])
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_LOST") }
			"book_step":   # U31 도감 물건 단계 달성
				_notify(cur)
				cur = { "head": _book_step_notice.bind(e) }
			"book_set":   # U31 도감 세트 (20종 전부 그 단계)
				_notify(cur)
				cur = { "head": _book_set_notice.bind(e) }
			"long_unlocked":   # 어느 트럭이 처음 +10 (v11 C34b 시골부터, 계산 쪽이 한 번만 보냄)
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_LONG_UNLOCKED") }
			"rank_up":   # v11 U62 이 장에서 처음 오른 순위 (오른 칸마다, money = 받은 보너스. json 숫자 전이면 0 → 금액 줄 없음)
				_notify(cur)
				cur = {}
				town.show_rank_up(int(e["rank"]), int(e.get("money", 0)))
			"contract":   # 기업 계약 체결 (hourly = 그 계약 시간당, 협상 반영)
				_notify(cur)
				cur = { "head": func(): return tr("NOTICE_CONTRACT") % Fmt.money(e["hourly"]) }
	_notify(cur)
	_notify_achievements(achieved)
	for i: int in helper_levels:
		var lv: int = helper_levels[i]
		town.notify(func(): return tr("NOTICE_HELPER_LEVEL") % [tr("TRUCK_TAB_HELPER") % (i + 1), lv])
	_show_gear(gift, fused)   # v11 U114


## 업적 알림 한 개로 묶기 (옛 저장을 읽은 첫 프레임에 한꺼번에 달성해도 알림이 줄줄이 안 뜨게):
## 1개 "업적 달성: 이름" / 여러 개 "업적 N개 달성!", 받은 랩핑이 있으면 아래 줄 (1개 이름, 여러 개 수)
func _notify_achievements(list: Array) -> void:
	if not list.is_empty():
		town.notify(_achievements_text.bind(list))   # U11 [QA]: 언어를 바꾸면 town이 다시 부름


func _achievements_text(list: Array) -> String:
	var lines := PackedStringArray()
	if list.size() == 1:
		lines.append(tr("NOTICE_ACHIEVEMENT") % tr("ACH_" + String(list[0]["id"]).to_upper()))
	else:
		lines.append(tr("NOTICE_ACHIEVEMENTS") % list.size())
	var wraps := list.filter(func(e): return e["wrap"] != "")
	if wraps.size() == 1:
		lines.append(tr("NOTICE_WRAP_GOT") % tr("WRAP_" + String(wraps[0]["wrap"]).to_upper()))
	elif wraps.size() > 1:
		lines.append(tr("NOTICE_WRAPS_GOT") % wraps.size())
	return "\n".join(lines)


func _notify(n: Dictionary) -> void:
	if n.has("head") or n.has("level") or n.has("max"):
		town.notify(_notice_text.bind(n))   # U11 [QA]: 언어를 바꾸면 town이 다시 부름


## 알림 글자: 머리 줄 (Callable) + 레벨업·만렙 줄
func _notice_text(n: Dictionary) -> String:
	var lines := PackedStringArray()
	if n.has("head"):
		lines.append(n["head"].call())
	if n.has("tutorial"):
		lines.append(tr("NOTICE_TUTORIAL_DONE"))
	if n.has("level"):
		lines.append(tr("NOTICE_LEVEL") % [n["level"], n["points"]])
	if n.has("max"):
		lines.append(tr("NOTICE_MAX_LEVEL") % Driver.max_level(balance))
	return "\n".join(lines)


## 복귀 팝업: 캔버스 가운데
func _place_popup() -> void:
	_center(popup)


func _save() -> void:
	if state == null:
		return
	var err := Save.write_file(save_path, state, int(Time.get_unix_time_from_system()))
	if err != OK:
		push_warning("저장 실패 (오류 %d): %s" % [err, save_path])
	_save_debug()


## v11 U106 디버그 기록 파일 (저장 옆). 새 판 (저장이 없음·깨짐)이면 지우고 0부터
func _debug_path() -> String:
	return save_path.get_basename() + "_debug.json"


func _load_debug(keep: bool) -> void:
	debug_log = {}
	if keep and FileAccess.file_exists(_debug_path()):
		var d = JSON.parse_string(FileAccess.get_file_as_string(_debug_path()))
		if d is Dictionary:
			debug_log = d
	elif not keep:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_debug_path()))


func _save_debug() -> void:
	if debug_log.is_empty():
		return
	var f := FileAccess.open(_debug_path(), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(debug_log))


## U106 디버그 키 key (KEY_F1 등) 누른 수. 기록 파일 이름은 OS.get_keycode_string ("F1")
func debug_count(key: Key) -> int:
	return int(debug_log.get("keys", {}).get(OS.get_keycode_string(key), 0))


## U106 장 k에서 1위를 처음 찍은 때 (이미 있으면 그대로): 켜 둔 초·F1 수·현지 날짜
func _note_rank1(k: int) -> void:
	var r1: Dictionary = debug_log.get_or_add("rank1", {})
	if not r1.has(str(k)):
		r1[str(k)] = { "seconds_on": float(state.stats.get("seconds_on", 0.0)), "f1": debug_count(KEY_F1),
				"date": Time.get_datetime_string_from_unix_time(now_local(), true) }


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:   # 창 닫기·메뉴 [끝내기] (U25: 의뢰 중이면 끄기를 붙잡아 둠 → 묻는 창)
		if LongJob.active(state):
			_ask_fail("quit")
		else:
			_save()
	elif what == NOTIFICATION_WM_MOUSE_EXIT and village != null:
		village.set_hover("")   # 마우스가 창 밖으로 나가면 빛남·이름표 끔
	elif what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and state != null:
		# 언어가 바뀜 (설정 또는 확인 스크립트): 한 번만 만든 글자들을 다시 쓰고 글자 폭이 바뀌었으니 다시 배치
		_line_language_all()
		propagate_call("retranslate")
		_layout()


## v11 U60 한국어는 낱말(띄어쓰기) 단위로만 줄바꿈: 글 칸(Label·Button) 언어 = Feel.KO_LINE_LANGUAGE (빈 값이면 Godot가 지금 언어 "ko"로
## 한글 글자 사이에서도 끊음). 다른 언어는 빈 값 그대로
func _line_language(n: Node) -> void:
	if n is Label or n is Button:
		n.language = Feel.KO_LINE_LANGUAGE if TranslationServer.get_locale().begins_with("ko") else ""


func _line_language_all() -> void:
	for n in get_tree().root.find_children("*", "", true, false):
		_line_language(n)


## 언어를 바꾸면 (propagate_call): 한 번만 넣은 글자. 열린 NPC 대화 창은 새 언어로 다시 염
func retranslate() -> void:
	small_button.text = tr("SMALL_ESC")
	settings_button.text = tr("SETTINGS")
	to_village_button.text = tr("DRIVE_TO_VILLAGE")
	back_button.text = tr("VIEW_BACK")
	route_button.text = tr("MINIGAME_ROUTE_OPEN")
	map_button.text = tr("MAP_BUTTON")
	if npc_dialog.visible:
		npc_dialog.open(balance, _visitor_info())
	if call_dialog.visible:
		call_dialog.open(call_dialog.who, Visitor.pick_days(state, now_local()))
	if ask.visible and ask.reason == "call":
		_open_long_call()
	elif ask.visible and ask.reason == "lost":
		_open_lost()
	elif ask.visible:
		_ask_fail(ask.reason)


# ---------------- 설정 (큰 화면) ----------------

func open_settings() -> void:
	if not is_full():
		return
	_show_screen_settings()
	settings.show_rush(state.rush_enabled)
	settings.show_prefs()
	settings.show_logo(state.logo)   # v11 U55
	_fit_settings()
	settings.visible = true


## 설정 창에 작은 창·큰 화면 지금 값 (열 때, 고른 뒤, 메뉴에서 작은 창 크기를 바꿨을 때)
func _show_screen_settings() -> void:
	settings.show_style(screen.full_style)
	settings.show_small(screen.small_scale, screen.small_on_top)
	settings.show_big_scale(screen.big_scale_choices(), screen.big_scale_now(), screen.full_style == ScreenMode.FullStyle.WINDOWED)


func close_settings() -> void:
	settings.visible = false


## 작은 창 메뉴 "설정": 큰 화면(운전) + 설정 창
func _on_settings_asked() -> void:
	screen.enter_full()
	open_settings()


## [설정] 급송 요청 전화 켜기/끄기 → 게임 저장에 (끄면 벨이 안 울림. 울리던 벨도 Rush.tick이 끔)
func _on_rush_picked(on: bool) -> void:
	state.rush_enabled = on
	settings.show_rush(on)
	_save()


## [설정] Prefs 값 고름 → 저장 → 적용. 언어는 번역을 바꾸면 NOTIFICATION_TRANSLATION_CHANGED로 글자를 다시 씀,
## 숫자 표기·알림은 다음 그리기부터 (Fmt.money·town.notify가 Prefs를 봄)
func _on_pref_picked(key: String, value: Variant) -> void:
	if Prefs.set_value(key, value) and key == "ui/locale":
		TranslationServer.set_locale(Prefs.locale())
	settings.show_prefs()


## [기본값으로] → 설정 파일의 [ui]를 기본값으로 + 큰 화면 창 모드·처음 크기, 작은 창 1배·항상 위 (게임 저장·급송 전화·작은 창 자리는 그대로)
func _on_defaults_pressed() -> void:
	Prefs.reset()
	screen.reset_settings()
	TranslationServer.set_locale(Prefs.locale())
	_layout()
	open_settings()


## 급송 전화 [받기] → Rush.accept (벨이 울릴 때만) → 저장. U25: 장거리 의뢰 벨이면 묻는 창
func _on_rush_accept() -> void:
	if Rush.accept(state, balance):
		_save()
	elif LongJob.ringing(state):
		_open_long_call()


## U25 장거리 의뢰 전화 창, 남은 벨 시간은 매 프레임 _refresh_ask. 작은 창이면 큰 화면으로.
## U26 울리는 의뢰 (LongJob.offer): 제목 = 지역 이름, 작은 그림 = 그 지역 옆 화면 한 장면 (SideView.thumb),
## U94 "3시간 · 수익 ×2" / "다 채우면 약 $N를 한 번에 받아요" (est_total) / "게임을 끄거나 포기하면 전부 못 받아요" (세 줄)
func _open_long_call() -> void:
	var o: Dictionary = LongJob.offer(state, balance)   # 울리는 동안은 늘 있음 (C17 ①)
	var id := String(o.get("id", ""))
	var pic: Array = town.side.thumb(Feel.SIDE_LONG_JOBS.get(id, "long")) if town.side else []
	ask.open("call", tr("LONG_CALL_TITLE") % Fmt.job_name(id),
			tr("LONG_CALL_TEXT") % [Fmt.away(float(o.get("hours", 0.0)) * 3600.0), Fmt.num(o.get("mult", 1.0)), Fmt.money(int(o.get("est_total", 0))),
					Fmt.away(balance.long_resume_grace_seconds)],   # v11 U100 "게임을 끄면 멈춰요. 1시간 안에 다시 켜면 이어 가요" 
			tr("LONG_ACCEPT"), tr("LONG_DECLINE"), Feel.COLOR_LONG, pic)
	ask.close_button.visible = true   # v11 U107 ③
	_show_ask()


## U25 의뢰 실패 경고 (why = "quit" 창 닫기·[끝내기] / "leave" [도시 진출] / U61 "found" [창업] / U94 "give_up" 의뢰 줄 [포기]). 작은 창이면 큰 화면으로.
## U94 글에 지금 쌓인 돈 (못 받게 되는 돈)
func _ask_fail(why: String) -> void:
	var lost := Fmt.money(LongJob.bonus_so_far(state))
	if why == "give_up":
		ask.open(why, tr("LONG_GIVEUP_TITLE"), tr("LONG_GIVEUP_TEXT") % lost, tr("LONG_GIVEUP_GO"), tr("LONG_WARN_CANCEL"), Feel.COLOR_DANGER)
	elif why == "quit":   # v11 U100 (C59) 끄면 멈춤 → 유예 안에 켜면 이어 감
		ask.open(why, tr("LONG_WARN_TITLE"), tr("LONG_QUIT_TEXT") % Fmt.away(balance.long_resume_grace_seconds), tr("LONG_WARN_GO"), tr("LONG_WARN_CANCEL"), Feel.COLOR_DANGER)
	else:
		ask.open(why, tr("LONG_WARN_TITLE"), tr("LONG_WARN_TEXT") % lost, tr("LONG_WARN_GO"), tr("LONG_WARN_CANCEL"), Feel.COLOR_DANGER)
	_show_ask()


func _show_ask() -> void:
	_refresh_ask()
	if not is_full():
		screen.enter_full()


## 보이는 동안 매 프레임: 전화면 남은 벨 시간 (벨이 끝나면 닫음), 경고는 의뢰가 끝났으면 닫음
func _refresh_ask() -> void:
	if ask.reason == "call":   # v11 U107 ③ (C61) 의뢰는 다음 전화까지 남음: [×]·Esc로 닫아도 아이콘에 남고 다시 열림, "N분 안에" 글 없음
		if not LongJob.ringing(state):
			ask.visible = false
	elif ask.reason == "lost":   # U27 분실물이 남아 있는 동안
		ask.visible = Box.lost_pending(state)
	else:
		ask.visible = LongJob.active(state)
	if ask.visible:
		_center(ask)


## [받기] / [계속]: 전화 → LongJob.accept → 저장, 끄기 → 저장 → 끔 (U100: 의뢰는 멈춤, 실패시키지 않음), [도시 진출] → 확인 칸 (실패는 [진출하기]에서)
func _on_ask_yes() -> void:
	ask.visible = false
	match ask.reason:
		"call":
			if LongJob.accept(state, balance):
				_save()
		"quit":   # v11 U100 (C59) fail("quit")을 부르지 않음: 의뢰가 멈춘 채 저장 → 유예 안에 켜면 이어 감
			_save()
			get_tree().quit()
		"give_up":   # v11 U94 [포기] → 실패 (알림은 state로 다음 프레임) → 저장
			LongJob.fail(state, balance, "give_up")
			_save()
		"leave":
			panel.office.advance_box.visible = true
		"found":   # v11 U61 의뢰 중 [창업] → 의뢰 실패 (알림은 state로 다음 프레임) 뒤 창업
			LongJob.fail(state, balance, "leave")
			_found()
		"lost":   # U27 [돌려주기] → 돈 + 경험치 알림 → 저장
			var r: Dictionary = Box.lost_return(state, balance)
			if not r.is_empty():
				town.notify(func(): return tr("LOST_RETURNED") % [Fmt.money(int(r["money"])), Fmt.count(int(r["xp"]))])
				_save()


## [거절] / [취소]: 전화면 LongJob.decline → 저장 (경고는 닫기만)
func _on_ask_no() -> void:
	ask.visible = false
	if ask.reason == "call" and LongJob.ringing(state):
		LongJob.decline(state)
		_save()
	elif ask.reason == "lost":   # U27 [가지기] → 도감 알림 → 저장
		var r: Dictionary = Box.lost_keep(state, balance)
		if not r.is_empty():
			var key := "LOST_KEPT_NEW" if r.get("new", false) else "LOST_KEPT"
			town.notify(func(): return tr(key) % tr("LOST_ITEM_" + String(r["id"]).to_upper()))
			_save()


# ---------------- U28 지도 ----------------

## [지도] → 지도 창 (Company.map_list) + 할 일 "지도 열어 보기" (Quest.note_map_open) → 저장. 처음이면 말풍선 (설정 파일에 봤다고)
func _open_map() -> void:
	map_dialog.open(Company.map_list(state, balance), _truck_maps(), town.view_truck)
	var first: bool = ScreenMode.load_value(HINT_SECTION, MAP_HINT_KEY, false) != true
	map_dialog.show_hint(first)
	if first:
		ScreenMode.save_value(HINT_SECTION, MAP_HINT_KEY, true)
	Quest.note_map_open(state)
	_save()
	map_dialog.place(canvas_rect, canvas_scale)


## U36 트럭마다 보이는 동네 (트럭 차례)
func _truck_maps() -> Array:
	return range(state.trucks.size()).map(func(i): return Company.truck_view_map(state, i))


## 연 동네 [여기로 가기] → 지금 운전 화면 트럭의 보이는 동네 (U36 Company.set_truck_view_map, 보기만) → 저장 → 창 닫고 운전 화면 +
##   알림 "시골로 왔어요 (보기만 바뀜)" / 보조 트럭이면 "2호차가 시골로 갔어요 (보기만 바뀜)" (U32)
func _on_map_go(id: String) -> void:
	var i := town.view_truck
	if not Company.set_truck_view_map(state, i, id):
		return
	_save()
	map_dialog.visible = false
	if town.side:
		town.side.cut()   # 고른 동네 그림을 바로 (앞에 깔린 조각이 다 지나갈 때까지 안 기다림)
	show_view(View.DRIVE)
	_notify({ "head": _map_go_text.bind(i, id) })


## U32/U36 [여기로 가기] 알림 글 (언어를 바꾸면 다시 부름)
func _map_go_text(i: int, id: String) -> String:
	var where := tr("CHAPTER_" + id.to_upper())
	return tr("NOTICE_MAP_GO") % where if i == 0 else tr("NOTICE_MAP_GO_TRUCK") % [tr("TRUCK_TAB_HELPER") % (i + 1), where]


# ---------------- U27 택배 보관함 ----------------

## 보관함 아이콘 → 큰 화면 가운데 보관함 창 (작은 창이면 큰 화면으로)
func _open_box() -> void:
	box_dialog.visible = true
	box_dialog.tab.show_state(Box.list(state), _box_stacks(), Box.auto_open(state))
	_center(box_dialog)
	if not is_full():
		screen.enter_full()


## U30 보관함 묶음 칸 [[id, 수], …] (Feel.BOX_STACKS 차례): 돌리기 무료권·스페어 엔진·명장 호출권
func _box_stacks() -> Array:
	return [["ticket", Box.tickets(state)], ["spare", state.spares], ["call", state.box_calls]]


## 연 내용 → 묶음 칸으로 날아갈 것 { 묶음 id: 수 } (무료권·스페어·명장 호출권만)
func _box_fly(items: Array) -> Dictionary:
	var to := { "ticket": "ticket", "spare": "spare", "master_call": "call" }
	var out := {}
	for it: Dictionary in items:
		var id: String = to.get(String(it["type"]), "")
		if id != "":
			out[id] = out.get(id, 0) + int(it.get("amount", 0))
	return out


## U31 연 내용 중 도감으로 간 물건 수 ("도감 +N")
func _book_n(items: Array) -> int:
	return items.filter(func(it): return String(it["type"]) == "junk").size()


## U31 도감 단계 달성 알림: "도감: 고무 오리 별 2개! (5개 모음)"
func _book_step_notice(e: Dictionary) -> String:
	var id := String(e["id"])
	var n := 0
	for it: Dictionary in Box.book(state, balance):
		if it["id"] == id:
			n = int(it["count"])
	return tr("NOTICE_BOOK_STEP") % [tr("BOX_JUNK_" + id.to_upper()), int(e["step"]), n]


## U31 도감 세트 완성 알림: "도감 세트 완성! 트럭 장식"
func _book_set_notice(e: Dictionary) -> String:
	var reward := ""
	for st: Dictionary in Box.book_sets(state, balance):
		if int(st["step"]) == int(e["step"]):
			reward = String(st["reward"])
	return tr("NOTICE_BOOK_SET") % tr("BOOK_REWARD_" + reward.to_upper())


## U30 상자 칸 → Box.open_at (그 칸) → 칸 위에 여는 연출 + 내용 줄 → 묶음 칸으로 날아감 → 저장
func _on_box_open_at(index: int, bt: BoxTab) -> void:
	var kind := String(bt.cells[index]["kind"]) if index < bt.cells.size() else "brown"
	var tip := _first_box_tip()
	var r := Box.open_at(state, balance, index, rng)
	if r.is_empty():
		return
	bt.show_opened(kind, box_lines(r["items"]), _box_fly(r["items"]), tip)
	bt.book_bump(_book_n(r["items"]))
	_save()


## U35 처음 여는 상자면 (C24: 내용 = 돌리기 무료권) 결과 아래 안내 "돌리기 무료권: 튜닝숍에서 돈 없이 한 번 돌릴 수 있어요" (열기 전에 물어봄)
func _first_box_tip() -> String:
	return tr("BOX_FIRST_TICKET_TIP") if state.boxes_opened == 0 else ""


## [한 번에 다 열기] → Box.open_all → "상자 N개를 열었어요" + 합친 내용 줄 (가장 좋은 상자 그림으로 연출) → 저장
func _on_box_open_all(bt: BoxTab) -> void:
	var tip := _first_box_tip()
	var rs: Array = Box.open_all(state, balance, rng)
	if rs.is_empty():
		return
	var items := []
	var best := 0
	for r: Dictionary in rs:
		items.append_array(r["items"])
		best = maxi(best, Feel.BOX_KINDS.find(String(r.get("kind", "brown"))))
	bt.show_opened(Feel.BOX_KINDS[best], [tr("BOX_OPENED_ALL") % rs.size()] + box_lines(items, true), _box_fly(items), tip)
	bt.book_bump(_book_n(items))
	_save()


## 새 상자 알림 글 (box 알림): 자동 열기로 열렸으면 "보관함 자동 열기: +1.2만원 · …", 아니면 "황금 상자가 들어왔어요!" (꺼 둔 동안 여러 개면 " ×3")
func _box_notice(e: Dictionary) -> String:
	var opened: Array = e.get("items", [])
	if not opened.is_empty():
		return tr("NOTICE_BOX_OPENED") % " · ".join(box_lines(opened))
	var n := int(e.get("count", 1))
	return tr("NOTICE_BOX_" + String(e["kind"]).to_upper()) + (" " + tr("BOX_COUNT") % n if n > 1 else "")


## [자동 열기] 켜기·끄기 → Box.set_auto_open → 저장
func _on_box_auto(on: bool) -> void:
	Box.set_auto_open(state, on)
	_save()


## [분실물 보기] → 묻는 창 [돌려주기] [가지기] (분실물이 없으면 안 뜸)
func _open_lost() -> void:
	if not Box.lost_pending(state):
		return
	ask.open("lost", tr("LOST_TITLE"), tr("LOST_TEXT"), tr("LOST_RETURN"), tr("LOST_KEEP"), Feel.COLOR_BOX["lost"])
	_show_ask()


## 상자 내용 → 화면 줄 ("+1.2만원", "돌리기 무료권 2장", "스페어 엔진 1개", "도감: 고무 오리", "랩핑: …", "명장 호출권 1장").
## merge = 같은 종류를 합침 (다 열기: 돈·무료권·스페어·호출권은 합계 한 줄, 도감·랩핑은 이름마다)
func box_lines(items: Array, merge := false) -> Array:
	var sums := {}
	var out := []
	for it: Dictionary in items:
		var type := String(it["type"])
		var n := int(it.get("amount", 0))
		if merge and type in ["money", "ticket", "spare", "master_call"]:
			sums[type] = sums.get(type, 0) + n
			continue
		out.append(_box_line(type, n, String(it.get("id", ""))))
	var head := []
	for type: String in ["money", "ticket", "spare", "master_call"]:
		if sums.has(type):
			head.append(_box_line(type, sums[type], ""))
	return head + out


func _box_line(type: String, n: int, id: String) -> String:
	match type:
		"money": return tr("BOX_ITEM_MONEY") % Fmt.money(n)
		"ticket": return tr("BOX_ITEM_TICKET") % n
		"spare": return tr("BOX_ITEM_SPARE") % n
		"junk": return tr("BOX_ITEM_JUNK") % tr("BOX_JUNK_" + id.to_upper())
		"wrap": return tr("BOX_ITEM_WRAP") % tr("WRAP_" + id.to_upper())
		"master_call": return tr("BOX_ITEM_MASTER") % n
	return type


## 오늘 와 있는 NPC: { who: "master" / "insurer" / "magician" / "dealer" / "",
##   bonuses: 명장 보너스 id들 (v11 U56 Visitor.master_bonuses_on, 명장 날 셋 다), scratch: 복권을 긁을 수 있나 }. 한 주에 한 명 (계산 쪽 규칙). 효과 숫자는 대화 창이 balance에서 읽음
func _visitor_info() -> Dictionary:
	return { "who": Visitor.today(state), "bonuses": Visitor.master_bonuses_on(state, balance), "scratch": Minigame.scratch_ready(state, balance) }


## NPC 이름 (대화 창과 같은 번역 키)
func _npc_name(id: String) -> String:
	return tr(NpcDialog.NAMES[id])


## NPC 방문 알림 (계산 쪽 { "type": "visitor", "who", "gift" }, v11 C54부터 event는 늘 빈 글자). 명장은 머리 줄 + 켜진 보너스 줄들 (on = Visitor.master_bonuses_on)
func _visitor_notice(e: Dictionary, on: Array) -> String:
	match e["who"]:
		"master":
			return tr("NOTICE_MASTER_TODAY") + "\n" + Fmt.master_lines(balance.master_bonuses, on)
		"insurer":
			return tr("NOTICE_VISITOR_INSURER")   # v11 U97 오늘은 수리 스위치
		"magician":
			return tr("NOTICE_VISITOR_MAGICIAN") % Fmt.num(balance.magician_up_mult)
		"dealer":
			return tr("NOTICE_VISITOR_DEALER") % e.get("gift", 0)
	return ""


## 이 방문을 가리키는 글자 (NPC + 현지 날짜 번호). 편지봉투를 열었나 비교용
func _letter_key(info: Dictionary) -> String:
	return "%s:%d" % [info["who"], floori(float(now_local()) / Master.SECONDS_PER_DAY)]


## 편지봉투 → 느낌표 끔 → (작은 창이면 큰 화면으로) NPC 대화 창
func _open_letter() -> void:
	var info := _visitor_info()
	if info["who"] == "":
		return
	_letter_read = _letter_key(info)
	town.set_letter(true, false)
	npc_dialog.open(balance, info)
	if not is_full():
		screen.enter_full()


# ---------------- 미니게임 (v11 U17. 안 해도 손해 없음, 끝까지 해야 보너스) ----------------

## 물류센터 [짐 싣기] [시작] → 퍼즐 창 (쿨타임이면 아무 일 없음). 판 씨앗은 화면이 고름 (보너스는 점수로만 정해짐)
func _open_load() -> void:
	if Minigame.load_ready(state, balance):
		minigame.open_load(Minigame.load_puzzle(balance, randi()))
		_fit(minigame)


## 다 놓음·시간 끝·[그만] → 쿨타임 시작 + 적재량 보너스 → 저장
func _on_load_finished(score: float) -> void:
	minigame.show_load_result(Minigame.apply_load(state, balance, score))
	_save()


## 운전 화면 [지름길 찾기] (급송을 받은 뒤 한 번)
func _open_route() -> void:
	if Minigame.route_ready(state):
		minigame.open_route(Minigame.route_puzzle(balance, randi()))
		_fit(minigame)


## 집을 다 이음 → 그 급송 보상 배수 → 저장
func _on_route_finished(order: Array) -> void:
	minigame.show_route_result(Minigame.apply_route(state, balance, minigame.puzzle, order))
	_save()


## 중고 부품상 대화 [복권 긁기] → 대화 창 닫고 카드 3장 (상은 계산 쪽이 굴림, 고르기 전엔 안 보임)
func _open_scratch() -> void:
	if not Minigame.scratch_ready(state, balance):
		return
	npc_dialog.visible = false
	minigame.open_scratch(Minigame.scratch_cards(state, balance, rng))
	_fit(minigame)


## 카드 한 장 → 그 상을 받음 → 저장 → 나머지 2장도 공개
func _on_card_picked(i: int) -> void:
	minigame.reveal(i, Minigame.apply_scratch(state, balance, minigame.cards, i))
	_save()


# ---------------- 1장 엔딩·처음 안내 (v11 U19) ----------------

## 엔딩 값 (Company.ending { chapter, done, my_sales, top_rival_sales, days, final_chapter })
func ending_info() -> Dictionary:
	return Company.ending(state, balance)


## 축하·엔딩 창 (처음 1위 뒤 큰 화면 / 물류센터 [기록] [엔딩 다시 보기]). U20: k = 2면 주택가 1위 작은 축하 (막대 없음), U61 k = 1 시골 1위 작은 축하,
## 아니면 엔딩 (Company.ending)
func _open_ending(k := 0) -> void:
	k = k if k > 0 else ending_pending
	k = k if k > 0 else 3   # [엔딩 다시 보기] = 도시 1위 엔딩
	ending_pending = 0
	ending.open(ending_info() if k == 3 else {}, k)
	_fit(ending)
	if not is_full():
		screen.enter_full()


## v11 U83 회사 전체 시간당 = 모든 트럭 Power.of 합 (탈것 고르기의 트럭별 "hourly"와 같은 값을 더함. 직원 몫·세금·기름값·정비비 뺀 내 돈)
func company_hourly() -> int:
	var sum := 0
	for i in state.trucks.size():
		sum += Power.of(balance, state, i)
	return sum


## v11 U45 ×배 팝업: 보는 트럭 (가게면 고른 트럭)의 시간당이 지난 프레임과 다르면 town.show_power (같은 트럭·같은 저장일 때만,
## 트럭을 바꾸거나 새 게임·불러오기면 값만 받음). 강화·세팅·능력치·업그레이드 등 무엇으로 바뀌었든 Trip.hourly_net 그대로. 작은 창은 값만 따라감
func _watch_power() -> void:
	var i: int = panel.truck if view == View.SHOP else town.view_truck
	var now := Power.of(balance, state, i)
	if i == _power_truck and state == _power_state and now != _power_last and is_full():
		town.show_power(_power_last, now, Power.base(balance))
	_power_truck = i
	_power_state = state
	_power_last = now


## v11 U48 길 라이벌 트럭 = 지금 장 순위표 내 바로 위 회사 (1위면 바로 아래): 이름·로고 (U55 Logos.rival: 그 장 순서표, 내 로고 뺌)·빠르기 비율
## (그 회사 Company.rival_sales ÷ 내 Company.hourly_sales, SIDE_RIVAL_RATIO로 자름. 그림만). Company.rank가 좋아진 순간 (같은 저장·같은 장)
## 넘은 회사 (이제 내 바로 아래, v11 U84 같은 식의 빠르기 비율도)를 town.pend_overtake. 1장(순위 없음)은 빈 것 = 예전 라이벌 트럭
func _watch_rank() -> void:
	var rk := Company.rank(balance, state)
	var sales := Company.rival_sales(balance, state)
	var names := Company.rival_names(balance, state)
	var ch := Company.chapter_id(balance, state)
	var n := sales.size()
	var road := {}
	var mine := maxf(Company.hourly_sales(balance, state), 1.0)
	if rk > 0 and n > 0:
		var k := n - rk + 1 if rk >= 2 else n - 1   # 오름차순 = 위 회사가 뒤쪽
		road = { "name": tr(names[k]), "logo": _rival_logo(ch, k), "ratio": clampf(sales[k] / mine, Feel.SIDE_RIVAL_RATIO.x, Feel.SIDE_RIVAL_RATIO.y) }
	town.set_road_rival(road)
	if state == _rank_state and ch == _rank_chapter and _rank_last > 0 and rk > 0 and rk < _rank_last:
		town.pend_overtake({ "name": tr(names[n - rk]), "logo": _rival_logo(ch, n - rk), "rank": rk,
				"ratio": clampf(sales[n - rk] / mine, Feel.SIDE_RIVAL_RATIO.x, Feel.SIDE_RIVAL_RATIO.y) })
	_rank_state = state
	_rank_chapter = ch
	_rank_last = rk


func _rival_logo(chapter: String, k: int) -> int:   # v11 U55 내 로고를 뺀 그 장 순서표 (Logos.rival)
	return Logos.rival(chapter, k, state.logo)


## v11 U55 새 게임 로고 고르기를 띄울 때인가 (안 골랐고, 진짜 저장이거나 logo_ask = 1)
func _logo_wanted() -> bool:
	return not logo_picked and (logo_ask == 1 or (logo_ask == -1 and save_path == Save.DEFAULT_PATH))


## U55 고르는 창 [이걸로 시작]·[이걸로 바꾸기] → GameState.logo·저장, 처음이면 골랐다고 설정 파일에
func _on_logo_picked(n: int) -> void:
	state.logo = clampi(n, 0, GameState.LOGO_COUNT - 1)
	_save()
	if not logo_picked:
		logo_picked = true
		ScreenMode.save_value(HINT_SECTION, LOGO_PICKED_KEY, true)
	logo_dialog.visible = false
	settings.show_logo(state.logo)


## v11 U41 처음엔 숨겼다가 열리면 보이는 것: 지도 = 갈 동네 2개 이상 (Company.map_list) 또는 할 일이 지도 차례 또는 연 적 있음 (튜토리얼 map_open이 안 막히게)
func map_unlocked() -> bool:
	return Company.map_list(state, balance).filter(func(e): return e["unlocked"]).size() >= 2 or state.map_opened \
			or Quest.current(balance, state).get("id", "") == "map_open"


## U41 지금 열린 것: 지도·보관함 (첫 상자 뒤)·전화 (첫 전화·명함 뒤)·레벨 옆 점 (안내가 능력치 단계 뒤, 안내를 껐으면 늘).
## 지난 프레임에 닫혀 있다 열린 것은 처음 보일 때 한 번 톡 (움직임 줄이기면 그냥). 켜자마자(첫 프레임) 열려 있던 것은 톡 없이
func _check_unlocks() -> void:
	if town.phone_alert() and not phone_seen:   # 지금 벨·예고 전화·새 명함 → 그 뒤로 전화 아이콘은 늘
		phone_seen = true
		ScreenMode.save_value(HINT_SECTION, PHONE_SEEN_KEY, true)
	var st := guide_step()
	var now := {
		"map": map_unlocked(),
		"box": Box.count(state).values().reduce(func(a, c): return a + c, 0) > 0 or state.boxes_opened > 0 or state.box_first > 0,
		"phone": phone_seen or not state.visit_cards.is_empty() or state.visit_weekday >= 0 or state.visit_status != "" or state.long_jobs > 0,
		"dot": st == "" or GUIDE_STEPS.keys().find(st) >= GUIDE_STEPS.keys().find("ability"),
	}
	for k: String in now:
		if now[k] and unlocks.has(k) and not unlocks[k]:
			_pop_wait[k] = true
	var map_changed: bool = unlocks.get("map", now["map"]) != now["map"]
	unlocks = now
	town.set_unlocks(now["box"], now["phone"])
	if map_changed:
		_layout()
	for k: String in _pop_wait.keys():
		var c: Control = { "map": map_button, "box": town.box_button, "phone": town.rush_button, "dot": town.point_dot }[k]
		if c.is_visible_in_tree() and is_full():   # 새로 나타나는 곳은 큰 화면 (작은 창 전화·상자 아이콘은 예전부터 울릴 때·있을 때만 보임)
			_pop_wait.erase(k)
			unlock_pops.append(k)
			if not Prefs.get_value("ui/reduce_motion"):
				town.pop(c)


## 지금 안내 단계 ("" = 다 했거나 설정에서 끔). U41: "마을로 가기"는 강화를 했으면 한 것으로 (U39 줄로 마을을 안 거쳐도 다음 안내로)
func guide_step() -> String:
	if not Prefs.get_value("ui/guide"):
		return ""
	for st: String in GUIDE_STEPS:
		var done: bool = (guide_village or state.truck(TRUCK).star >= 1) if st == "village" else Quest.value_of(state, { "kind": GUIDE_STEPS[st] }) >= 1
		if not done:
			return st
	return ""


## 안내 단계 st를 지금 화면에서 가리킬 컨트롤 (그 화면에 없으면 null): 그 건물로 가는 길 → 그 탭 → 그 버튼
func guide_control(st: String) -> Control:
	var shop := { "enhance": "car_center", "setting": "tuning", "ability": "depot" }
	match view:
		View.DRIVE:   # U41 강화는 돈이 찼을 때만 (v11 U83 "다음 강화" 줄이 없어져 [마을로 가기]), 마을로 가기는 강화 돈이 될 때까지 말풍선 없음
			if st == "enhance":
				return to_village_button if town.next_line.kind == "ready" else null
			return null if st == "parcel" or st == "village" else to_village_button
		View.SHOP:
			if not shop.has(st) or panel.building != shop[st]:
				return back_button
			match st:
				"enhance":
					return panel.engine._enhance_button if panel.current_tab() == "enhance" else panel.tab_buttons["enhance"]
				"setting":
					return panel.setting.roll_button
				"ability":
					return panel.driver.add_buttons.values()[0] if panel.current_tab() == "driver" and not panel.driver.add_buttons.is_empty() \
							else panel.tab_buttons["driver"]
	return null


## 안내 그리기: 큰 화면, 겹친 창이 없고, 가리킬 것이 보일 때만. 첫 배달은 운전 화면의 트럭, 마을이면 그 건물
func _show_guide() -> void:
	if view == View.VILLAGE and is_full() and not guide_village:
		guide_village = true
		ScreenMode.save_value(HINT_SECTION, GUIDE_VILLAGE_KEY, true)
	var st := guide_step()
	if st in ["village", "setting", "ability"] and town.next_line.kind == "ready":   # U41 6·7: "강화 가능!"이면 안내는 강화가 먼저
		st = "enhance"
	if st == "parcel" and Trip.phase(balance, state, town.view_truck) == "load":   # v11 U109 싣는 동안은 트럭 위 "짐 싣는 중" 말풍선·막대가 보이게 (안내가 덮었음), 안내는 출발한 뒤
		st = ""
	var busy := not is_full() or (view == View.SHOP and panel.intro) or [logo_dialog, ask, popup, map_dialog, box_dialog, ending, persona, odds, helper_dialog, minigame, npc_dialog, call_dialog, phone, settings].any(func(w): return w.visible)
	town.set_force_open(false)   # v11 U53 안내가 판의 "다음 강화" 줄을 가리킬 때 접힌 판을 펼쳤음 (U83 줄 없음)
	var r := Rect2()
	var below := false   # U41 줄 아래에 (위의 왼쪽 위 글을 안 가림). v11 U83 줄 없음 → [마을로 가기] 기본 자리
	var clear := Rect2()
	if st != "" and not busy:
		var shop := { "enhance": "car_center", "setting": "tuning", "ability": "depot" }
		if st == "parcel" and view == View.DRIVE:
			var t: Rect2 = town._truck_rect()
			r = Rect2(town.to_view(t.position), t.size * town.zoom)
		elif view == View.VILLAGE and shop.has(st):
			r = village.building_rects().get(shop[st], Rect2())
		else:
			var c := guide_control(st)
			if c != null and c.is_visible_in_tree():
				r = c.get_global_rect()
				if c == panel.engine._enhance_button:   # U44 [강화] 위 비용 줄을 안 가리게 아래로
					below = true
	guide.size = get_viewport_rect().size
	var text := tr("GUIDE_NEXT" if st == "enhance" and view == View.DRIVE else "GUIDE_%s" % st.to_upper()) if st != "" else ""   # U41 줄을 가리킬 때
	guide.point(st, r, text, Feel.GARAGE_SCALE * _ui_scale, below, clear)


## 지금 현지 시각 = 현지 시각을 1970-01-01 0시(현지)부터 센 초 (Master가 요일·주를 셈). 확인 스크립트는 now_local_override
func now_local() -> int:
	if now_local_override >= 0:
		return now_local_override
	return Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())


## 전화 아이콘 (급송 벨이 없을 때) → 큰 화면 전화번호부 창 ("!" 끔) + 주간 예고 전화가 와 있으면 그 위에 요일 고르는 창 (남은 요일만).
## 작은 창이면 큰 화면 (운전)으로
func _open_call() -> void:
	phone_alert = false
	phone.visible = true
	phone.refresh(balance, state)
	var days := Visitor.pick_days(state, now_local())
	if not days.is_empty():
		call_dialog.open(Visitor.week_who(state), days)
	if not is_full():
		screen.enter_full()


## 요일 고르는 창 → Visitor.pick_day (고르면 못 바꿈) → 창 닫음·저장·알림 "○요일에 뵙겠습니다"
func _on_day_picked(day: int) -> void:
	if not Visitor.pick_day(state, day, now_local()):
		return
	call_dialog.visible = false
	_save()
	var who := Visitor.week_who(state)
	town.notify(func(): return tr("CALL_REPLY") % [_npc_name(who), Fmt.day_name(day)])
	phone.refresh(balance, state)


## 전화번호부 [전화] → Visitor.recall: 되면 오늘 방문 (저장 + 전화번호부 닫고 NPC 창), 안 되면 거절 멘트
func _on_recall(id: String) -> void:
	if not Visitor.recall(state, balance, id, now_local(), rng):
		phone.visit.show_refused(id)
		return
	_save()
	phone.visible = false
	_open_letter()


## 전체 화면 / 창 모드 고름 → 창 바꾸기·저장은 screen_mode.gd. 실제로 바뀐 값을 다시 표시
func _on_style_picked(style: ScreenMode.FullStyle) -> void:
	screen.set_full_style(style)
	_show_screen_settings()


# ---------------- 강화 · 스페어 ----------------

## 강화 버튼: U50 계기판 조이기·긴장 (= 뜸) → 굴리기(enhance.gd) → 계기판 결과 reveal + 결과 연출 → 저장
## 굴리기는 뜸이 끝난 뒤에 한다 (뜸 동안 꺼도 돈이 안 빠짐. 뜸 중 아무 데나 누르면 바로 굴림). 보험사 수리 스위치를 켰으면 퍼질 때 수리비·막기는 계산 쪽이 알아서
func _on_enhance_pressed() -> void:
	var i := panel.truck   # 누른 순간 고른 트럭 (뜸 동안 탭을 바꿔도 이 트럭에)
	if enhancing or rolling or Enhance.block_reason(state, balance, i) != Enhance.Block.NONE:
		return
	enhancing = true
	var star := state.truck(i).star
	var danger := Enhance.needs_spare(balance, star)
	panel.begin_suspense()
	var wait := gauge.start(star, Enhance.chances_for(balance, state, i)["destroy"] > 0.0, suspense_scale)
	if danger:
		town.trucks[i].shake(wait, Feel.ENGINE_SHAKE_PX)   # 트럭 자기 좌표라 동네가 커지면 같이 커짐
	await gauge.built   # 진짜 시간 (배속과 상관없이), 눌러서 건너뛰면 바로

	i = mini(i, state.trucks.size() - 1)   # 뜸 동안 F3(처음부터)이면 트럭이 줄어듦
	var t := state.truck(i)   # 뜸 동안 F3(처음부터)이면 상태가 바뀌어서 다시 읽음
	var star_before := t.star
	var best_before := Stats.best_star(state)   # v11 U46 구간을 처음 넘었나 (회사 전체 최고 단계)
	var r := Enhance.try_enhance(state, balance, i, rng)
	if r["result"] == Enhance.Result.SUCCESS:   # v11 U71 연속 성공 (유지·보험·퍼짐이면 끊김)
		streaks[i] = int(streaks.get(i, 0)) + 1
	elif r["result"] != Enhance.Result.BLOCKED:
		streaks[i] = 0
	var streak: int = streaks.get(i, 0)
	var cheer := tr("CHEER_STREAK") % streak if streak >= Feel.CHEER_STREAK_FROM else ""
	var reached: Array = r.get("tiers", [])   # v11 U67 이번 성공으로 처음 닿은 구간 단계들 → 계기판 큰 불꽃 + 아래 글 "구간 달성: 적재 +1건"
	if not reached.is_empty():
		var tk: int = Tier.list(balance).map(func(x): return int(x["star"])).find(int(reached[-1]))
		cheer = tr("TIER_REACHED") % Fmt.tier_perks(Tier.perks(balance, tk)) + ("  " + cheer if cheer != "" else "")
	if cheer != "":
		cheers_shown.append(cheer)
	panel.end_suspense()
	Quest.check(state, balance)   # 다음 할 일이 바로 반응하게 (알림은 다음 프레임에 동네로)
	_save()   # 기획서 15.5: 강화 버튼 직후 저장 (퍼짐은 계기판을 다 본 뒤 연출이라 그 전에)
	var fx := panel.ui_scale()   # 흔들림 세기: 차고 크기에 맞춰
	match r["result"]:   # U50 계기판 reveal (유리 위 글은 U40 트럭 위 글과 같은 글)
		Enhance.Result.SUCCESS:
			var n := Power.tier(t.star)
			gauge.reveal("success", tr("DRIVE_HOOK_UP") % [star_before, t.star], cheer, Power.tier_color(n) if n > 0 else Feel.COLOR_STAR,
					n > Power.tier(best_before) or not reached.is_empty(), suspense_scale)
		Enhance.Result.FAIL when r["insured"]:   # v11 U70 퍼짐이 떴지만 보험이 막음 = 터질 뻔 → 방패. U97 낸 수리비 "보험이 막았다! −$N"
			gauge.reveal("insured", tr("GAUGE_INSURED") % Fmt.money(r["repair"]), tr("DRIVE_HOOK_KEEP") % t.star, Feel.COLOR_INSURED, false, suspense_scale)
		Enhance.Result.FAIL:
			gauge.reveal("fail", tr("DRIVE_HOOK_KEEP") % t.star, "", Color.WHITE, false, suspense_scale)
		Enhance.Result.BLOCKED:
			gauge.cancel()
	match r["result"]:
		Enhance.Result.SUCCESS:
			# 명장 "2단계" 보너스로 두 단계 올랐으면 "+2!"
			panel.show_result(tr("RESULT_DOUBLE" if r["double"] else "RESULT_SUCCESS") % [star_before, t.star], Feel.COLOR_SUCCESS)
			panel.celebrate()
			if i == TRUCK:   # 구석 줄 "+N"은 내 트럭 단계
				town.pop_star()
			town.pend_speed_pop(i)   # v11 U12: 운전 화면으로 돌아오면 배수 글자가 한 번 튐
			town.pend_hook(i, star_before, t.star)   # v11 U40 트럭 위 "+3 → +4" (오른 시간당은 U45 팝업이 바로)
			if Power.tier(t.star) > Power.tier(best_before):   # v11 U46 구간을 처음 넘음 → 운전 화면에서 번쩍 + "+10 달성"
				town.pend_tier(i, t.star)
			town.trucks[i].flash(Feel.FLASH_DURATION)
			town.trucks[i].boost(Feel.BOOST_DURATION)
		Enhance.Result.FAIL when r["insured"]:   # 퍼짐이 떴지만 보험사 수리 (수리비를 내고 단계 그대로, 스페어 안 씀)
			panel.show_result(tr("RESULT_INSURED") % [Fmt.money(r["repair"]), t.star], Feel.COLOR_INSURED)
			town.pend_hook(i, star_before, t.star)   # U40 "그대로 +N"
		Enhance.Result.FAIL:
			town.pend_hook(i, star_before, t.star)   # U40 "그대로 +N" (앞서 오른 게 있으면 그 글자 그대로)
			panel.show_result(tr("RESULT_FAIL"), Feel.COLOR_FAIL)
			panel.picture.shake()
			_shake(func(o): panel.position = panel.home + o, Feel.FAIL_SHAKE_PX * fx, Feel.FAIL_SHAKE_DURATION)
		Enhance.Result.DESTROY:
			# 스페어 엔진을 자동으로 써서 내려감 (보통 +15, 고급 스페어면 +17). 트럭은 계속 달림
			var note := tr("RESULT_DESTROY_NOTE") % [r["drop_to"], state.spares]
			if r["premium"]:
				note = tr("RESULT_DESTROY_PREMIUM") % [r["drop_to"], state.premium_spares]
			if r["premium"]:   # v11 U70 고급 스페어로 +17에 멈춤 = 보통 퍼짐과 다른 금색 한 줄
				gauge.reveal("premium", tr("GAUGE_PREMIUM") % r["drop_to"], note, Color.WHITE, false, suspense_scale)
			else:
				gauge.reveal("destroy", tr("GAUGE_DESTROY") % r["drop_to"], note, Color.WHITE, false, suspense_scale)
			await gauge.revealed   # U50 계기판 유리가 깨지는 것을 다 본 뒤 예전 퍼짐 연출 그대로 (눌러서 건너뛰면 바로)
			var back := Economy.climb_back_hours(balance, state, i, int(r["from"]))   # v11 U107 ② (C61) 다시 오르는 평균 돈 ÷ 시간당 내 돈 (버는 돈 0 = INF면 줄 없음)
			if back > 0.0 and not is_inf(back):
				note += "\n" + tr("RESULT_CLIMB_BACK") % [int(r["from"]), Fmt.away(back * 3600.0)]
			climb_backs_shown.append(note)
			panel.show_result(tr("RESULT_DESTROY"), Feel.COLOR_DANGER, Feel.DESTROY_TEXT_SIZE, note, false)   # 퍼진 직후 사장은 웃지 않음
			town.clear_hook()   # U40 퍼짐은 지금 연출 그대로 (트럭 위 글자 없음)
			town.trucks[i].smoke_burst(Feel.DESTROY_SMOKE_BURST)
			_shake(func(o): position = o, Feel.DESTROY_SHAKE_PX * fx, Feel.DESTROY_SHAKE_DURATION)
		Enhance.Result.BLOCKED:
			panel.clear_result()
	panel.refresh(balance, state)
	enhancing = false


## v11 U109 트럭 i의 이번 바퀴 짐 싣기 초 = Trip.phase가 "load"에서 바뀌는 바퀴 시계 (반으로 나눠 찾기, 1/1000초까지).
## shortcut: 계산 쪽에 싣는 초 공개 함수가 없어 (Trip._load) 바퀴 시계를 잠깐 바꿔 Trip.phase로 재고 바로 되돌림. Trip.load_seconds 같은 약속이 생기면 그것으로
func _load_seconds(i: int) -> float:
	var t := state.truck(i)
	var keep := t.lap_clock
	var lo := 0.0
	var hi := Trip.lap_seconds(balance, state, i)
	while hi - lo > 0.001:
		t.lap_clock = (lo + hi) / 2.0
		if Trip.phase(balance, state, i) == "load":
			lo = t.lap_clock
		else:
			hi = t.lap_clock
	t.lap_clock = keep
	return hi


## v11 U107 ⑤ 정비소 [+17까지 한 번에] → Enhance.bulk_safe (C61: 퍼질 수 없는 단계에서 돈이 되는 동안 한 번씩 누른 것과 같이) → 결과 한 줄
## "+12 → +17 · 성공 N · 실패 M · 쓴 돈 $X" (계기판 뜸 없이 바로). 올랐으면 [강화] 성공처럼 축하·운전 화면 트럭 위 글·구간 번쩍
func _on_bulk_pressed() -> void:
	var i := panel.truck
	if enhancing or rolling or Enhance.needs_spare(balance, state.truck(i).star) or Enhance.block_reason(state, balance, i) != Enhance.Block.NONE:
		return
	var best_before := Stats.best_star(state)
	var r := Enhance.bulk_safe(state, balance, i, rng)
	if r["presses"] <= 0:
		return
	streaks[i] = 0   # U71 연속 성공 글은 한 번씩 누를 때만
	bulk_results.append(r)
	Quest.check(state, balance)
	_save()
	var t := state.truck(i)
	var up: bool = r["to"] > r["from"]
	panel.show_result(tr("RESULT_BULK") % [r["from"], r["to"], r["success"], r["fail"], Fmt.money(r["spent"])], Feel.COLOR_SUCCESS if up else Feel.COLOR_FAIL)
	if up:
		panel.celebrate()
		if i == TRUCK:
			town.pop_star()
		town.pend_speed_pop(i)
		town.pend_hook(i, r["from"], t.star)
		if Power.tier(t.star) > Power.tier(best_before):
			town.pend_tier(i, t.star)
		town.trucks[i].flash(Feel.FLASH_DURATION)
	panel.refresh(balance, state)


## 흔들기: seconds 동안 px 세기로 시작해 0으로 줄어드는 떨림을 setter에 넣는다 (진짜 시간). 움직임 줄이기면 안 함
func _shake(setter: Callable, px: float, seconds: float) -> void:
	if Prefs.get_value("ui/reduce_motion"):
		return
	var jitter := func(t: float) -> void:
		setter.call(Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * px * (1.0 - t))
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_method(jitter, 0.0, 1.0, seconds)
	tw.tween_callback(func(): setter.call(Vector2.ZERO))


## [고급 스페어 쓰기] 켜기/끄기 → state.use_premium (퍼질 때 고급을 먼저 쓸지는 계산 쪽) → 저장
func _on_premium_toggled(on: bool) -> void:
	state.use_premium = on
	_save()


## v11 U97 [터지면 보험사 수리] 스위치 → Enhance.set_repair_on (보험사가 온 날만 바뀜, 켠 것은 그날 동안) → 저장
func _on_repair_toggled(on: bool) -> void:
	if Enhance.set_repair_on(state, on):
		_save()


## 스페어 엔진 구매 (언제든, 돈이 있으면)
func _on_spare_pressed() -> void:
	if state.buy_spare(balance):
		panel.show_spare_bought(tr("RESULT_SPARE_BOUGHT") % state.spares)
		panel.picture.bounce()
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


# ---------------- 세팅 돌리기 ----------------

## [돌리기]: 짧은 뜸 → 굴리기(setting.gd) → 예전 것 / 새 것 고르는 화면 → 저장
## 굴리기는 뜸이 끝난 뒤에 한다 (뜸 동안 꺼도 돈이 안 빠짐)
## U9: 고르지 않고 다시 돌리면 = 예전 것 고르고 돌리기 (v10c C2: Setting.try_reroll. 못 돌리면 새 결과를 안 버림)
func _on_roll_pressed(part: String) -> void:
	var i := panel.truck   # 누른 순간 고른 트럭
	if enhancing or rolling or Setting.reroll_block(state, balance, i, part) != Setting.Block.NONE:
		return
	rolling = true
	panel.setting.begin_suspense()
	await get_tree().create_timer(Feel.SETTING_SUSPENSE * suspense_scale, true, false, true).timeout   # 진짜 시간

	i = mini(i, state.trucks.size() - 1)   # 뜸 동안 F3(처음부터)이면 트럭이 줄어듦
	var before: int = state.truck(i).part(part)["grade"]
	var r := Setting.try_reroll(state, balance, i, part, rng)
	panel.setting.end_suspense()
	var after := before
	if r["ok"]:
		after = state.truck(i).part(part)["pending"]["grade"]
		if not r["grade_up"]:
			panel.setting.show_roll_result(part, before, after, r["pity"])
		panel.picture.bounce()
		Quest.check(state, balance)
		_save()   # 돌린 직후 저장 (고르기 전에 꺼도 다음에 고름)
	panel.refresh(balance, state)
	if r["ok"]:   # U23 새 박스 줄을 하나씩 → U22 세 줄이 전부 부품 등급이면 반짝임 (다 나온 뒤)
		var pend: Dictionary = state.truck(i).part(part)["pending"]
		if r["grade_up"]:   # v11 U68 등급업 큰 연출 (건너뛸 수 없음): 멈춤 → 터짐 (결과 글·등급 색 번쩍·소리) → 새 등급 → 트럭에 끼우는 컷
			await panel.setting.grade_up_show(before, after, r["pity"], suspense_scale, func():
				panel.setting.show_roll_result(part, before, after, r["pity"])
				var c: Color = Feel.SETTING_GRADE_COLORS[after]
				c.a = Feel.SETTING_FLASH_ALPHA
				panel.flash(c, Feel.SETTING_FLASH_DURATION)
				bgm.sfx("setting_gradeup"))
		await panel.setting.reveal_lines(pend["lines"].size(), suspense_scale, _on_line_revealed.bind(pend),
				pend["lines"].map(func(l): return Setting.line_grade(l, pend["grade"])))
		if SettingTab.all_top(pend["lines"], pend["grade"]):
			panel.setting.sparkle()
	rolling = false


## v11 U103 [자동 돌리기] 켬 → 돈이 되는 동안 SETTING_AUTO_SECONDS마다 돌림 (예전 것을 남기고 = [돌리기]와 같은 try_reroll, 짧게: 뜸·줄 공개 없음).
## 멈춤: ① 등급업 ② 새 결과의 시간당 수익 %가 지금 것보다 높음 ③ 특수 줄 ④ 돈 모자람 ⑤ 다시 누름 (+ 다른 부품·트럭·화면으로 가면).
## 멈추면 마지막 결과를 [돌리기]처럼 보여 주고 (등급업 연출·줄 공개·특수 번쩍) 고르는 화면 그대로 (자동으로 고르지 않음), 저장
func _on_auto_toggled(on: bool) -> void:
	if not on or rolling or enhancing:   # 끄기 = 도는 중이면 다음 차례에 멈춤 (⑤)
		return
	var i := panel.truck
	var part: String = panel.setting.selected
	if Setting.reroll_block(state, balance, i, part) != Setting.Block.NONE:
		panel.setting.auto_button.set_pressed_no_signal(false)
		return
	rolling = true
	auto_log.clear()
	var n := 0
	var why := ""
	var r := {}
	var before: int = state.truck(i).part(part)["grade"]
	panel.setting.clear_result()
	while true:
		if not panel.setting.auto_button.button_pressed or panel.truck != i or panel.setting.selected != part or not panel.setting.is_visible_in_tree():
			why = "off"
			break
		if Setting.reroll_block(state, balance, i, part) != Setting.Block.NONE:
			why = "money"
			break
		before = state.truck(i).part(part)["grade"]
		r = Setting.try_reroll(state, balance, i, part, rng)
		if not r["ok"]:
			why = "money"
			break
		n += 1
		why = auto_stop_reason(i, part, r)
		auto_log.append([Time.get_ticks_msec(), why])
		panel.setting.auto_count = n
		panel.refresh(balance, state)
		if why != "":
			break
		await get_tree().create_timer(Feel.SETTING_AUTO_SECONDS * suspense_scale, true, false, true).timeout   # 진짜 시간
		if i >= state.trucks.size():   # 도는 동안 F3(처음부터)
			why = "off"
			break
	panel.setting.auto_count = -1
	auto_stops.append([why, n])
	if n > 0:
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)
	if why in ["up", "special", "better"]:   # 마지막 결과를 [돌리기]처럼 (등급업 큰 연출 → 줄 공개 → 특수 번쩍)
		var pend: Dictionary = state.truck(i).part(part)["pending"]
		var after: int = pend["grade"]
		if r["grade_up"]:
			await panel.setting.grade_up_show(before, after, r["pity"], suspense_scale, func():
				panel.setting.show_roll_result(part, before, after, r["pity"])
				var c: Color = Feel.SETTING_GRADE_COLORS[after]
				c.a = Feel.SETTING_FLASH_ALPHA
				panel.flash(c, Feel.SETTING_FLASH_DURATION)
				bgm.sfx("setting_gradeup"))
		await panel.setting.reveal_lines(pend["lines"].size(), suspense_scale, _on_line_revealed.bind(pend),
				pend["lines"].map(func(l): return Setting.line_grade(l, pend["grade"])))
		if SettingTab.all_top(pend["lines"], pend["grade"]):
			panel.setting.sparkle()
	if why != "up" and n > 0:
		panel.setting.show_auto_stop(why, n)
	rolling = false


## U103 방금 자동으로 돌린 결과 r에서 멈출 이유: "up" 등급업 / "special" 특수 줄 / "better" 새 결과 시간당 수익 %가 지금 것보다 높음 (보이는 0.1% 자리에서) / "" 계속
func auto_stop_reason(i: int, part: String, r: Dictionary) -> String:
	if r.get("grade_up", false):
		return "up"
	var pend = state.truck(i).part(part)["pending"]
	if pend == null:
		return ""
	if pend["lines"].any(func(l): return Setting.is_special(balance, Setting.line_option(l))):
		return "special"
	var gain := Setting.income_gain(state, balance, i, part)
	if roundi(float(gain.get("new", gain["now"])) * 1000.0) > roundi(float(gain["now"]) * 1000.0):
		return "better"
	return ""


## U23 새 줄 하나가 보인 순간: 특수 옵션이면 가게 화면 번쩍 + 소리 자리
func _on_line_revealed(i: int, pend: Dictionary) -> void:
	if not Setting.is_special(balance, Setting.line_option(pend["lines"][i])):
		return
	specials_flashed += 1
	panel.flash(Feel.COLOR_SETTING_SPECIAL_FLASH, Feel.SETTING_SPECIAL_FLASH_SECONDS)
	# 소리 자리: 특수 옵션 뜸 (소리는 음원이 생기면 여기서)


## U23 졸업: 고른 뒤 트럭 i의 스티커가 새로 생겼거나 perfect가 됐으면 축하 (가게 대화창 한마디 + 금색 번쩍). before = 고르기 전 stickers 복사
func _celebrate_graduation(i: int, part: String, before: Array) -> void:
	for k: Dictionary in state.truck(i).stickers:
		if k["part"] != part or before.has(k):
			continue
		graduations_shown.append(k.duplicate())
		var key := "SETTING_GRAD_JUNK" if k["kind"] == "junk3" else ("SETTING_GRAD_PERFECT" if k["perfect"] else "SETTING_GRAD")
		panel.setting.show_graduation(tr(key) % [panel.setting.part_name(part), tr("SETTING_GRAD_" + String(k["kind"]).to_upper())])
		panel.flash(Feel.COLOR_SETTING_GRAD_FLASH, Feel.SETTING_SPECIAL_FLASH_SECONDS)
		return


## 예전 것 / 새 것 고르기 → 저장
func _on_choose_pressed(part: String, take_new: bool) -> void:
	var i := panel.truck
	if rolling or state.truck(i).part(part)["pending"] == null:
		return
	var stickers_before: Array = state.truck(i).stickers.duplicate(true)
	Setting.choose(state, i, part, take_new)
	panel.setting.show_choice(take_new)
	_celebrate_graduation(i, part, stickers_before)   # U23 (졸업 기록은 Setting이 고를 때 남김)
	Quest.check(state, balance)   # 새 것을 고르면 등급이 바뀜 (세팅 등급 할 일)
	_save()   # 고른 직후 저장
	panel.refresh(balance, state)


# ---------------- 기사·물류센터 ----------------

## 물류센터 [창업] 두 번째 누름 → Company.found (돈이 모자라면 그대로) → 다음 할 일 바로 확인 → 저장. 알림은 agency_founded 이벤트로.
## v11 U61 장거리 의뢰 중이면 [도시 진출]처럼 "의뢰가 실패합니다" 묻는 창 → [계속]이면 LongJob.fail("leave") → 창업 (_on_ask_yes)
func _on_found_pressed() -> void:
	if LongJob.blocks_advance(state):
		_ask_fail("found")
		return
	_found()


func _found() -> void:
	if Company.found(balance, state):
		panel.driver.show_founded()
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


## 창고 확장 / 야간 배송팀 [올리기] → Depot.upgrade → 다음 할 일 바로 확인 → 저장
func _on_upgrade_pressed(kind: String) -> void:
	if Depot.upgrade(balance, state, kind):
		Quest.check(state, balance)
		panel.driver.show_bought(kind)
		panel.picture.bounce()
		_save()   # 산 직후 저장
	panel.refresh(balance, state)


## 물류센터 업그레이드 [값] → Upgrade.buy (개인 기사·돈·레벨은 계산 쪽이 봄) → 알림 → 저장
func _on_center_upgrade_pressed(id: String) -> void:
	if Upgrade.buy(balance, state, id):
		panel.driver.show_upgraded(id)
		panel.picture.bounce()
		var lv := Upgrade.level(state, id)
		town.notify(func(): return tr("NOTICE_UPGRADE") % [tr("UPGRADE_" + id.to_upper()), lv])
		_save()
	panel.refresh(balance, state)


## 튜닝숍 [랩핑] [값] → Wrap.buy (보상용·가진 것·돈 모자람이면 그대로) → 저장
func _on_wrap_buy_pressed(id: String) -> void:
	if Wrap.buy(balance, state, id):
		panel.picture.bounce()
		_save()
	panel.refresh(balance, state)


## [입히기] / [벗기기] ("") → 고른 트럭(튜닝숍 트럭 탭)에 Wrap.wear → 저장. 띠 트럭은 다음 프레임 _advance_truck이 바꿈
func _on_wrap_wear_pressed(id: String) -> void:
	if Wrap.wear(state, panel.truck, id):
		_save()
	panel.refresh(balance, state)


## 사무실 [보조 트럭 사기] → Company.buy_helper (돈이 모자라거나 다 샀으면 그대로) → 다음 할 일 바로 확인 → 저장.
## 띠의 트럭은 다음 프레임 set_truck_count가 늘림
func _on_helper_buy_pressed() -> void:
	if Company.buy_helper(balance, state):
		panel.office.refresh(balance, state)   # 새 줄을 만든 뒤 커지게
		panel.office.show_bought(Company.helper_count(state))
		panel.picture.bounce()
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


## U20 사무실 [도시 진출] → 확인 칸 [진출하기] → Company.advance (못 하면 그대로) → 다음 할 일 바로 확인 → 저장. 축하는 chapter_advance 알림
func _on_advance_pressed() -> void:
	if LongJob.blocks_advance(state):   # U25 [도시 진출]에서 묻는 창 [계속]을 거쳐 옴 → 의뢰 실패 (알림은 state로 다음 프레임) 뒤 진출
		LongJob.fail(state, balance, "leave")
	if Company.advance(balance, state):
		panel.picture.bounce()
		Quest.check(state, balance)
		_save()
	panel.refresh(balance, state)


## v11 U102 보조 트럭 사라는 안내 (매 프레임): 다음 보조 트럭 값 (Company.helper_price, 이 장에서 더 못 사면 -1)의 절반 이상 모이면 판 맨 아래
## "N호차까지 $M 남음 · 약 N시간 뒤" (Economy.seconds_to_afford), 살 수 있게 된 순간 한 번 알림, 살 수 있거나 보조 기사 포인트가 남으면 순위 옆·마을 사무실 점
func _helper_hint() -> void:
	var price := Company.helper_price(balance, state)
	var ready := price > 0 and state.money >= price
	var text := ""
	if price > 0 and not ready and state.money * 2 >= price:
		text = tr("TOWN_HELPER_HINT") % [tr("TRUCK_TAB_HELPER") % (Company.helper_count(state) + 2), Fmt.money(price - state.money),
				Fmt.wait_text(Economy.seconds_to_afford(price, state.money, Company.hourly_net(balance, state)))]
	town.set_helper_hint(text)
	var points := false
	for i in range(1, state.trucks.size()):
		points = points or (Ability.unlocked(state, i) and Ability.points_left(state, i) > 0)
	town.set_office_dot(ready or points)
	village.set_office_alert(ready or points)
	if ready and helper_ready == 0:
		town.notify(tr("NOTICE_HELPER_READY"))
	helper_ready = 1 if ready else 0


## 능력치 [+] → Ability.add (포인트 없거나 최대면 그대로) → 찍은 직후 저장
func _on_ability_pressed(id: String) -> void:
	if Ability.add(balance, state, id):
		panel.driver.show_added(id)
		_save()
	panel.refresh(balance, state)


## [초기화] 두 번째 누름 → 전부 0 (포인트는 돌려받음) → 저장
func _on_ability_reset() -> void:
	Ability.reset(state)
	_save()
	panel.refresh(balance, state)


## v11 U98 사무실 호차 줄 [기사 Lv.N] → 그 기사 작은 창 (도시 전이면 버튼이 잠겨 안 옴)
func _open_helper_driver(i: int) -> void:
	if i < state.trucks.size() and Ability.unlocked(state, i):
		helper_dialog.open(balance, state, i)
		_fit(helper_dialog)


## U98 작은 창 [+] → 그 기사 Ability.add (포인트 없음·최대·잠김이면 그대로) → 저장
func _on_helper_ability(id: String) -> void:
	if Ability.add(balance, state, id, helper_dialog.truck):
		helper_dialog.show_added(id)
		_save()
	helper_dialog.refresh(balance, state)
	panel.refresh(balance, state)


## U98 작은 창 [초기화] 두 번째 누름 → 그 기사만 0 (포인트 돌려받음) → 저장
func _on_helper_reset() -> void:
	Ability.reset(state, helper_dialog.truck)
	_save()
	helper_dialog.refresh(balance, state)
	panel.refresh(balance, state)


## 고르다 만 부품이 있으면 튜닝숍을 그 트럭·그 부품 탭으로 열어 둔다 (껐다 켜도 고르는 화면이 다시 뜸)
func _open_pending_setting() -> void:
	for i in state.trucks.size():
		var t := state.truck(i)
		for part in Setting.part_ids(balance):
			if t.settings.has(part) and t.part(part)["pending"] != null:
				panel.show_building("tuning")
				panel.pick_truck(i)
				panel.show_tab(part)
				return


## 트럭 i에 고르다 만 부품이 있나
func _pending_at(i: int) -> bool:
	var t := state.truck(i)
	return Setting.part_ids(balance).any(func(part): return t.settings.has(part) and t.part(part)["pending"] != null)


# ---------------- v11 U63 탈것 고르기 ----------------

## 위쪽 탈것 고르기가 보일 때: 큰 화면 운전 화면, 탈것 가게 (메뉴 판이 열린 뒤), 탈것이 둘 이상
func _picker_on() -> bool:
	return is_full() and state.trucks.size() > 1 and (view == View.DRIVE or (view == View.SHOP and panel.building in Shop.TRUCK_SHOPS and not panel.intro))


## 지금 보는 탈것 번호 (가게면 가게가 고른 트럭 = 운전 화면과 같음)
func _vehicle_now() -> int:
	return panel.truck if view == View.SHOP else town.view_truck


## 목록 자료: 묶음 = 탈것 종류 (지금은 트럭 하나. 배·비행기가 오면 묶음을 더하고 번호를 이어 붙임), 줄 = 이름·단계·구간 색·시간당·강화 가능
func _vehicle_groups() -> Array:
	var items := []
	for i in state.trucks.size():
		var star := state.truck(i).star
		var n := Power.tier(star)
		items.append({ "name": tr("TRUCK_TAB_MINE") if i == 0 else tr("TRUCK_TAB_HELPER") % (i + 1), "star": star,
				"color": Power.tier_color(n) if n > 0 else null, "hourly": Power.of(balance, state, i),
				"ready": Enhance.block_reason(state, balance, i) == Enhance.Block.NONE })
	return [{ "name": tr("VEHICLE_GROUP_TRUCK"), "icon": null, "items": items }]


## 탈것 i를 봄 (목록 줄·키보드 1~9·←/→): 운전 화면과 가게가 같은 탈것
func _pick_vehicle(i: int) -> void:
	i = clampi(i, 0, state.trucks.size() - 1)
	town.pick_truck(i)
	if panel.truck != i:
		panel.pick_truck(i)


## v11 U71 누적 수익이 10배 자리(CHEER_MONEY_FROM_DOLLARS 달러부터)를 처음 넘으면 작은 알림 한 번 (켠 첫 프레임은 재기만, 여러 자리를 한 번에 넘으면 큰 것 하나)
func _watch_earned() -> void:
	var earned := int(state.stats.get("money_earned", 0))
	if _earned_seen >= 0:
		var was := _money_digits(_earned_seen)
		var now := _money_digits(earned)
		if now > was:
			var text := tr("CHEER_MONEY") % Fmt.money(int(pow(10.0, now)) * 1000)
			cheers_shown.append(text)
			town.notify(text)
	_earned_seen = earned


## 누적 수익 달러의 10배 자리 (CHEER_MONEY_FROM_DOLLARS 아래면 0): $1K~ = 3, $10K~ = 4 …
static func _money_digits(v: int) -> int:
	var dollars := v / 1000
	return 0 if dollars < Feel.CHEER_MONEY_FROM_DOLLARS else floori(log(float(dollars)) / log(10.0) + 1e-9)


## v11 U66 옆 화면 트럭 (그린 자리) 창 좌표
func _truck_window_rect() -> Rect2:
	var r: Rect2 = town.side.truck_drawn if town.side != null else Rect2()
	return Rect2(town.to_view(r.position), r.size * town.zoom)


## U66 스펙 판 자리: 캔버스 가운데, 위 버튼 줄 아래. 라디오 판이 열려 있으면 그 왼쪽으로 비킴 (960×540에서 겹침)
func _place_spec() -> void:
	var k := Feel.GARAGE_SCALE * _ui_scale
	if not is_equal_approx(spec_panel._scale, k):
		spec_panel.set_ui_scale(k)
	spec_panel.reset_size()
	var top := small_button.get_global_rect().end.y + Feel.FULL_MARGIN * _ui_scale * 0.5
	var x := canvas_rect.get_center().x - spec_panel.size.x / 2.0
	if radio.visible:
		x = minf(x, radio.get_global_rect().position.x - Feel.FULL_MARGIN * _ui_scale * 0.5 - spec_panel.size.x)
	spec_panel.position = Vector2(roundf(x), roundf(top))


## U66 스펙 판 줄 (보는 탈것 i, 값은 계산 쪽 함수 그대로. 0인 합계는 뺌). 탈것 종류는 main이 정함 (지금은 트럭)
func _spec_data(i: int) -> Dictionary:
	var b := balance
	var t := state.truck(i)
	var cut := Trip.unload_cut(b, state, i)
	var lines := Setting.total(b, t, "unload_speed")
	var scent := 0.0   # 잡옵 방향제 (상하차 짝) 줄 합
	for p: Dictionary in t.settings.values():
		for line in p["lines"]:
			if Setting.line_option(line) == "junk_scent":
				scent += Setting.option_value(b, "junk_scent", Setting.line_grade(line, p["grade"]))
	var zero := Trip.unload_zero(b, state, i)
	# v11 U80 상하차 속도 줄: 값은 합계 숫자 하나 (80%에서 안 자름, 막대·"/ 80%" 없음). 사이드 스텝(상하차 튜닝)이 열린 뒤에만 나눔 작은 글·0초 금색·
	# 말풍선 "80% 이상부터 상하차 0초" (마우스를 줄에 올리면). 열리기 전엔 값만
	var step_open := Setting.unlocked(b, state, i, "side_step")
	var unload := { "name": tr("SPEC_UNLOAD"), "value": tr("SPEC_UNLOAD_VALUE") % Fmt.percent(cut) }
	if step_open:
		unload["note"] = tr("SPEC_UNLOAD_ZERO") if zero else tr("SPEC_UNLOAD_NOTE") % [Fmt.percent(maxf(0.0, cut - lines)), Fmt.percent(lines - scent), Fmt.percent(scent)]
		unload["color"] = Feel.COLOR_UNLOAD_ZERO if zero else null
		unload["tip"] = tr("SPEC_UNLOAD_TIP") % Fmt.percent(b.unload_zero_at)
	var rows := [
		{ "name": tr("SPEC_ENGINE"), "value": tr("SPEC_ENGINE_VALUE") % [t.star, Road.mult_text(Enhance.preview(state, b, i)["mult_now"])] },   # v11 U111 말 정리: 엔진 = "속도" 하나 (정비소와 같은 숫자)
		unload,
		{ "name": tr("SPEC_SPEED"), "value": "+" + Fmt.percent(Setting.total(b, t, "speed")) },
	]
	if not Tier.list(b).is_empty():   # v11 U67 엔진 구간 줄: 받은 덤 합 + 다음 구간
		var cur := Tier.current_star(b, t)
		var got := Fmt.tier_perks(EngineTab._tier_sum(b, t))
		var nx := Tier.next_star(b, t)
		var nk: int = Tier.list(b).map(func(x): return int(x["star"])).find(nx)
		rows.insert(1, { "name": tr("SPEC_TIER"), "value": ("+%d · %s" % [cur, got]) if cur > 0 else tr("SPEC_TIER_NONE"),
				"note": tr("SPEC_TIER_NOTE") % [nx, Tier.steps_left(b, t), Fmt.tier_perks(Tier.perks(b, nk))] if nx >= 0 else "" })
	var route := Trip.route_id(state, i, b)
	var fare_all := Setting.total(b, t, "fare_all")
	var fare_route := Setting.total(b, t, route + "_fare") if b.setting_options.has(route + "_fare") else 0.0
	if fare_all + fare_route > 0.0:
		rows.append({ "name": tr("SPEC_FARE"), "value": "+" + Fmt.percent(fare_all + fare_route), "note": tr("SPEC_FARE_NOTE") % [Fmt.percent(fare_all), Fmt.percent(fare_route)] })
	rows.append({ "name": tr("SPEC_CARGO"), "value": tr("SPEC_CARGO_VALUE") % Trip.lap_cargo(b, state, i) })
	for k: Array in [["overboost", "SPEC_BOOST"], ["fuel_cut", "SPEC_FUEL"], ["maint_cut", "SPEC_MAINT"]]:
		var v := Setting.total(b, t, k[0])
		if v > 0.0:
			rows.append({ "name": tr(k[1]), "value": "+" + Fmt.percent(v) })
	# shortcut: 한 바퀴 나눔은 Trip._avg_lap_at 안쪽 함수(_load·_drive_at·_avg_stops·_stop·_avg_delay)를 그대로 부름 (약속에 나눔 함수가 없어서). Trip에 생기면 그것으로
	var boost := minf(Setting.total(b, t, "overboost"), 1.0)
	var stop_n: float = Trip._avg_stops(b, state, i)
	var parts := [Trip._load(b, state, i), Trip._drive_at(b, state, i, t.star, false) * (1.0 - boost) + Trip._drive_at(b, state, i, t.star, true) * boost,
			stop_n * Trip._stop(b, state, i), Trip._avg_delay(b, state, i)]
	var secs := parts.map(func(x): return tr("SPEC_SECONDS") % x)
	var note := tr("SPEC_LAP_NOTE") % [secs[0], secs[1], secs[2], roundi(stop_n)]
	rows.append({ "name": tr("SPEC_LAP"), "value": tr("SPEC_SECONDS") % Trip.avg_lap_seconds(b, state, i), "parts": parts,
			"note": note + (" " + tr("SPEC_LAP_DELAY") % secs[3] if parts[3] >= 0.5 else "") })
	rows.append({ "name": tr("SPEC_HOURLY"), "value": "+" + Fmt.money(Power.of(b, state, i)), "color": Feel.COLOR_STAR })
	var who := tr("TRUCK_TAB_MINE") if i == 0 else tr("TRUCK_TAB_HELPER") % (i + 1)
	return { "title": tr("VEHICLE_STAR") % [who, t.star], "rows": rows }


## 위에 뜨는 창 (자식 순서 거꾸로: Esc가 위에서부터 닫음)
func _overlays() -> Array:
	return [logo_dialog, ask, popup, map_dialog, box_dialog, persona, odds, helper_dialog, rank_popup, ending, minigame, npc_dialog, call_dialog, phone, settings, radio, picker.list, spec_panel]


# ---------------- 클릭 · 치트 키 ----------------

func _unhandled_input(event: InputEvent) -> void:
	if state == null:
		return
	var mouse := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	if not is_full():
		# 작은 창: 짧게 누르면 큰 화면, 누른 채 움직이면 옮기기 (판정은 screen_mode → desktop_window.press_kind).
		# 아이콘(편지봉투·전화) 위 클릭은 아이콘이 먼저 가져가서 여기로 안 옴
		if mouse != null and mouse.button_index == MOUSE_BUTTON_LEFT:
			var at := _screen_pos(mouse.position)
			if mouse.pressed:
				screen.small_press(at)
			elif screen.small_release(at):
				view = View.DRIVE
				screen.enter_full()
			get_viewport().set_input_as_handled()
			return
		if motion != null:
			var at := _screen_pos(motion.position)
			screen.small_motion(at)
			# v11 U112 왼쪽·오른쪽 끝 = 가로 늘리기 (좌우 화살표)
			Input.set_default_cursor_shape(Input.CURSOR_HSIZE if screen.is_resizing() or screen.resize_side(at) != 0 else Input.CURSOR_ARROW)
			return

		# 오른쪽 클릭 → 메뉴 (큰 화면 열기 / 크기 / 설정 / 끄기). 누를 때 말고 뗄 때 띄운다
		# (누르자마자 띄우면 떼는 순간 마우스 밑 메뉴 항목이 눌릴 수 있음)
		if mouse != null and not mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			screen.open_menu_at_mouse()
			return
	elif view == View.SHOP and panel.intro:
		# U9 가게 잡담 중: Enter·Space·클릭 → 용건 멘트 + 메뉴 판 (Esc는 아래에서 한 단계 뒤로, [뒤로]·[설정]·[작게]는 버튼이 먼저 가져감)
		var k := event as InputEventKey
		if (mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT) \
				or (k != null and k.pressed and not k.echo and k.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
			panel.skip_talk()
			get_viewport().set_input_as_handled()
			return
	elif view == View.DRIVE and town.side != null:   # v11 U66 트럭에 마우스 = 손 모양·옅은 테두리, 누르면 스펙 판 (다시 누르면 닫힘)
		var tr_rect := _truck_window_rect()
		if motion != null:
			var on := tr_rect.has_point(motion.position)
			if on != town.side.hover_truck:
				town.side.hover_truck = on
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if on else Input.CURSOR_ARROW)
		elif mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT and tr_rect.has_point(mouse.position):
			spec_panel.visible = not spec_panel.visible
			if spec_panel.visible:
				spec_panel.set_spec(_spec_data(_vehicle_now()))
				_place_spec()
			get_viewport().set_input_as_handled()
			return
	elif view == View.VILLAGE:
		# 마을: 건물에 마우스 올리면 빛남 + 이름표, 누르면 그 건물 화면. 길·빈 곳은 눌러도 아무 일 없음
		if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			var id := village.building_at(mouse.position)
			if id != "":
				if not hint_seen:   # 처음 말풍선은 마을에서 건물을 한 번 누르면 다시 안 뜸
					hint_seen = true
					ScreenMode.save_value(HINT_SECTION, HINT_KEY, true)
				open_building(id)
				get_viewport().set_input_as_handled()
			return
		if motion != null:
			village.set_hover(village.building_at(motion.position))
			return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_H and view == View.DRIVE and is_full():   # v11 U53 H = 왼쪽 위 판 접기·펼치기
		get_viewport().set_input_as_handled()
		town.toggle_fold()
		return
	if key != null and key.pressed and not key.echo and picker.visible and _vehicle_key(key) >= 0 			and not _overlays().any(func(w): return w.visible and w != radio and w != picker.list and w != spec_panel):   # v11 U63 숫자 1~9·←/→ = 탈것 (창이 떠 있으면 안 함)
		get_viewport().set_input_as_handled()
		_pick_vehicle(_vehicle_key(key))
		return
	if key != null and key.pressed and not key.echo and key.keycode == KEY_ESCAPE and is_full():   # Esc = 겹친 창부터 닫고, 없으면 한 단계 뒤로
		get_viewport().set_input_as_handled()
		if logo_dialog.visible and logo_dialog.first:   # U55 새 게임 로고는 골라야 닫힘
			return
		for w: Control in _overlays():   # 위에 뜬 창부터 (자식 순서 거꾸로)
			if w.visible:
				w.visible = false
				return
		match view:
			View.SHOP: show_view(_shop_from)
			View.VILLAGE: show_view(View.DRIVE)
			_: screen.enter_small()
		return
	if not OS.is_debug_build():
		return
	if key == null or not key.pressed or key.echo:
		return
	if DEBUG_KEYS.has(key.keycode):   # v11 U106 키마다 센다 (저장은 다음 _save)
		var keys: Dictionary = debug_log.get_or_add("keys", {})
		var name := OS.get_keycode_string(key.keycode)
		keys[name] = int(keys.get(name, 0)) + 1
	match key.keycode:
		KEY_F1: _cheat_money()
		KEY_F2: _toggle_fast_time()
		KEY_F3: _cheat_reset()
		KEY_F4: _cheat_star_up()
		KEY_F5: _cheat_break()
		KEY_F6: _cheat_spare()
		KEY_F7: _open_persona()
		KEY_F8: cheat_long()
		KEY_F9: cheat_long_end()
		KEY_F10: next_font()   # v11 U113 글꼴 후보 (출시 때 뺌)
		KEY_F11: next_hour()   # v11 U108 낮밤 시각 넘기기 (출시 때 뺌)
		_: return
	get_viewport().set_input_as_handled()


## 창 안 마우스 자리 → 화면 좌표 (작은 창 끌기: 창이 따라 움직여도 화면 좌표라 안 흔들림)
func _screen_pos(p: Vector2) -> Vector2i:
	return get_window().position + Vector2i(p)


## v11 U63 키 → 탈것 번호: 1~9 (키패드도) = 그 줄, ←/→ = 앞·뒤 (끝에서 처음으로). 없는 번호·다른 키 = −1
func _vehicle_key(key: InputEventKey) -> int:
	var n := picker.count()
	if n == 0:
		return -1
	var i := -1
	if key.keycode >= KEY_1 and key.keycode <= KEY_9:
		i = key.keycode - KEY_1
	elif key.keycode >= KEY_KP_1 and key.keycode <= KEY_KP_9:
		i = key.keycode - KEY_KP_1
	elif key.keycode == KEY_LEFT or key.keycode == KEY_RIGHT:
		i = posmod(_vehicle_now() + (1 if key.keycode == KEY_RIGHT else -1), n)
	return i if i < n else -1


## 큰 화면 그 가게로 ("car_center" / "tuning" / "wrap" / "depot" / "office"). 마지막에 본 탭으로. 작은 창이면 큰 화면으로
## U63 가게도 운전 화면에서 보던 탈것으로 (튜닝숍에 고르다 만 부품이 있는 트럭이면 그 트럭: 운전 화면도 그 트럭)
func open_building(id: String) -> void:
	_shop_from = View.VILLAGE
	panel.talk_args = _garage_talk()
	_pick_vehicle(panel.truck if id == "tuning" and _pending_at(panel.truck) else town.view_truck)
	panel.show_building(id)
	view = View.SHOP
	phone.visible = false
	if is_full():
		_layout()
	else:
		screen.enter_full()


## U37 트럭 i의 프로토타입 등급 (Setting.max_grade) 부품 수
func proto_parts(i: int) -> int:
	var top := Setting.max_grade(balance)
	var t = state.truck(i)
	return Setting.part_ids(balance).filter(func(id): return int(t.part(id)["grade"]) >= top).size()


## U34 정비소 사장 설명 묶음의 숫자 줄 (json 값, 말할 때 다시 셈): 4 = 퍼지기 시작하는 단계·퍼지면 내려가는 단계,
##   6 = 내 트럭 지금 강화 비용 (첫 강화면 "첫", 아니면 "다음" / 돈이 모자라면 "돈이 모이면 다시 와", 충분하면 "지금 바로 해 볼래?")
func _garage_talk() -> Dictionary:
	return {
		"SHOP_INTRO_GARAGE_4": func(): return tr("SHOP_INTRO_GARAGE_4") % [panel.engine.first_spare_star(balance), balance.broken_drop_to],
		"SHOP_INTRO_GARAGE_6": func():
			var star := mini(state.truck(0).star, balance.max_star - 1)
			var cost := Economy.enhance_cost(balance, star, state)
			return tr("SHOP_INTRO_GARAGE_6" + ("_NEXT" if star > 0 else "") + ("_READY" if state.money >= cost else "")) % Fmt.money(cost),
	}


## v11 U39 운전 화면 "다음 강화" 줄 → 정비소 [강화] 탭, 보는 트럭으로 (클릭 한 번). 메뉴 판이 튀어나오는 들어가는 연출은 그대로,
## 들어갈 때마다 나오는 잡담 한 줄만 넘김. 처음이면 사장 설명 묶음(U34)부터 ([건너뛰기]가 보이는 동안 = 설명 묶음)
func _go_enhance() -> void:
	var i := town.view_truck
	open_building("car_center")
	_shop_from = View.DRIVE   # U42 [뒤로] 한 번이면 운전 화면
	panel.pick_truck(i)
	panel.show_tab("enhance")
	panel.open_now()   # U42 잡담 한 줄은 대화창에 둔 채 메뉴 판이 바로 (처음 사장 설명 묶음이면 그대로)


## U34 [사장에게 다시 듣기] → 설명 묶음 처음부터
func _replay_garage() -> void:
	panel.talk_args = _garage_talk()
	panel.show_building("car_center", true)


## v11 U82 정비소 [강화] [?] → 판에서 뺀 숫자 창 (확률 창을 글 줄로)
func _open_engine_help() -> void:
	odds.open_lines(tr("GARAGE_DETAIL_TITLE") % state.truck(panel.truck).star, panel.engine.detail_lines())
	_fit(odds)


## U22 튜닝숍 [?] → 그 트럭·부품 확률 창
func _open_odds(part: String) -> void:
	odds.open(balance, state, panel.setting.truck, part)
	_fit(odds)


# ---------------- U21 디버그 "페르소나로 시작" (F7) ----------------

## 시작 저장 목록 (debug_starts_dir의 <유저>_d<날>.json, 유저·날 순서). 요약 = 그 저장 상태의 값 (강화 단계·장 id·시간당 Company.hourly_net·가진 돈).
## 파일 옮김이 없는 Save.from_dict로 읽음 (read_file은 깨진 파일을 옮겨서 res:// 시작 저장을 건드릴 수 있음). 안 읽히는 파일은 뺌
func persona_entries() -> Array:
	var out := []
	var re := RegEx.create_from_string("^(.+)_d([0-9]+)[.]json$")
	for f: String in DirAccess.get_files_at(debug_starts_dir):
		var hit := re.search(f)
		if hit == null:
			continue
		var path := debug_starts_dir.path_join(f)
		var r := Save.from_dict(JSON.parse_string(FileAccess.get_file_as_string(path)), balance)
		if r["status"] != Save.Status.OK:
			continue
		var s: GameState = r["state"]
		out.append({ "persona": hit.get_string(1), "day": int(hit.get_string(2)), "path": path, "star": s.truck(TRUCK).star,
				"chapter": Company.chapter_id(balance, s), "hourly": Company.hourly_net(balance, s), "money": s.money })
	out.sort_custom(func(a, b): return a["persona"] < b["persona"] or (a["persona"] == b["persona"] and a["day"] < b["day"]))
	return out


## 내 저장 백업 (처음 페르소나로 바꿀 때 한 번만 만듦 → 여러 번 바꿔도 진짜 내 저장이 남음)
func mine_path() -> String:
	return save_path.get_basename() + "_mine.json"


## F7: 창 열기 (작은 창이면 큰 화면으로)
func _open_persona() -> void:
	persona.open(persona_entries(), FileAccess.file_exists(mine_path()))
	_fit(persona)
	if not is_full():
		screen.enter_full()


## 날 버튼: 지금 저장 → 백업 (없을 때만) → Save.load_debug_start (저장 시각 = 지금 − 그 밤 꺼 둔 시간) → 다시 읽음 → 꺼 둔 동안 번 돈 창
func _on_persona_picked(path: String) -> void:
	_save()
	if not FileAccess.file_exists(mine_path()) and FileAccess.file_exists(save_path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path), ProjectSettings.globalize_path(mine_path()))
	if Save.load_debug_start(path, save_path, int(Time.get_unix_time_from_system())):
		persona.visible = false
		_reload_save()


## [내 저장으로 돌아가기]: 백업을 저장 자리로 되돌리고 백업은 지움 → 다시 읽음 (페르소나로 논 동안은 꺼 둔 시간으로 침)
func _on_persona_back() -> void:
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(mine_path()), ProjectSettings.globalize_path(save_path)) == OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(mine_path()))
		persona.visible = false
		_reload_save()


## 저장 파일을 처음 켤 때처럼 다시 읽음 (상태·꺼 둔 동안 수익·복귀 창). 화면에 남은 이번 실행 값은 지움 (F3 처음부터와 같은 것들)
func _reload_save() -> void:
	state = GameState.new_game()
	var notice := _load_save()
	tutorial_seen = _tutorial_done()
	earned_total = 0
	parcels_total = 0
	spares_found = 0
	incident_kinds = {}
	ending_pending = 0
	ending.visible = false
	panel.clear_result()
	panel.setting.clear_result()
	popup.visible = false
	_open_return_popup(notice)
	_save()   # 꺼 둔 동안 수익을 넣었으니 바로 저장 (다시 켜도 두 번 안 받게)


## F1: 돈 + 지금 단계 1시간치
func _cheat_money() -> void:
	var amount := int(Trip.hourly_income(balance, state, TRUCK))
	state.money += amount
	_last_cheat = tr("CHEAT_MONEY") % Fmt.money(amount)


## F2: 시간 60배속 켜기/끄기. 켜는 순간부터 "측정"을 새로 시작한다.
func _toggle_fast_time() -> void:
	if Engine.time_scale == 1.0:
		Engine.time_scale = Feel.CHEAT_TIME_SCALE
		_measuring = true
		_measure_seconds = 0.0
		_measure_earned = 0
		_measure_hourly = Trip.hourly_income(balance, state, TRUCK)
	else:
		Engine.time_scale = 1.0
		_measuring = false   # 측정 결과는 화면에 그대로 남겨 둔다


## F3: 저장 초기화 → 처음부터 (돈 0, +0, 스페어 0, 통계 0)
func _cheat_reset() -> void:
	Save.delete_file(save_path)
	state = GameState.new_game()
	_load_debug(false)   # v11 U106 새 판 = 0부터
	tutorial_seen = false
	earned_total = 0
	parcels_total = 0
	spares_found = 0
	panel.clear_result()
	panel.setting.clear_result()
	popup.visible = false
	_save()
	_last_cheat = tr("CHEAT_RESET")


## F4: 강화 단계 +1 (최대 단계까지)
func _cheat_star_up() -> void:
	var t := state.truck(TRUCK)
	t.star = mini(t.star + 1, balance.max_star)
	_last_cheat = "F4 +%d" % t.star


## F5: 강제로 퍼지게 하기 (스페어가 있으면 1개 씀. 통계에는 안 셈)
func _cheat_break() -> void:
	Enhance.force_destroy(state, balance, TRUCK)
	town.truck.smoke_burst(Feel.DESTROY_SMOKE_BURST)
	_last_cheat = tr("CHEAT_BREAK") % [state.truck(TRUCK).star, state.spares]


## F6: 스페어 엔진 +1
func _cheat_spare() -> void:
	state.spares += 1
	_last_cheat = tr("CHEAT_SPARE") % state.spares


## v11 U88 F8: 장거리 맵 바로 가기 (조건 없이). json long_job.jobs 차례로 (의뢰 중이면 다음 맵, 끝이면 처음).
## 그 지역 전화가 울린 것으로 두고 진짜 [받기]와 같은 LongJob.accept (시간·배수·저장 그대로, 바꾸면 쌓인 배수 몫은 새로) → 이번 바퀴를 끝내 바로 그 맵.
## v11 U94 (C50): 운행 시간은 그 맵 후보 중 가장 짧은 것
func cheat_long() -> void:
	var ids: Array = balance.long_jobs.map(func(j): return j["id"])
	var k := (ids.find(LongJob.job_id(state)) + 1) % ids.size()
	var id: String = ids[k]
	state.long_ring = balance.long_ring_seconds
	state.long_offer = id
	state.long_offer_hours = Array(balance.long_jobs[k]["hours"]).min()
	LongJob.accept(state, balance)
	_end_lap()
	_last_cheat = tr("CHEAT_LONG") % Fmt.job_name(id)


## v11 U113 디버그 F10: 다음 글꼴 조합 (Feel.FONT_SETS, 끝에서 처음으로) + 이름을 화면 위 가운데 FONT_NAME_SECONDS초 (출시 때 뺌)
func next_font() -> void:
	var name := Fonts.apply(get_tree(), Fonts.now + 1)
	_debug_tag(tr("DEBUG_FONT") % [Fonts.now + 1, Feel.FONT_SETS.size(), name])


## v11 U108 지금 낮밤 시각 (0~24시): 고정값 또는 컴퓨터 현지 시각 + F11로 앞당긴 시
func day_hour() -> float:
	if hour_override >= 0.0:
		return hour_override
	return fposmod(float(now_local() % 86400) / 3600.0 + clock_shift, 24.0)


## v11 U108 디버그 F11: 낮밤 시각을 Feel.DAY_DEBUG_STEP시 앞당김 (하루가 지나면 0) + 시각·이름을 위 가운데 잠깐 (출시 때 뺌)
func next_hour() -> void:
	clock_shift = fposmod(clock_shift + Feel.DAY_DEBUG_STEP, 24.0)
	var h := day_hour()
	_debug_tag(tr("DEBUG_CLOCK") % ["%02d:%02d" % [floori(h), floori(fmod(h, 1.0) * 60.0)], tr(SideView.day_look(h)[2])])


## 디버그 글 (글꼴 이름·시각)을 화면 위 가운데 FONT_NAME_SECONDS초
func _debug_tag(text: String) -> void:
	if _font_tag == null:
		_font_tag = Label.new()
		_font_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_font_tag.add_theme_constant_override("outline_size", 4)
		_font_tag.add_theme_color_override("font_outline_color", Color.BLACK)
		add_child(_font_tag)
	_font_tag.text = text
	_font_tag.reset_size()
	_font_tag.position = Vector2(roundf((get_viewport_rect().size.x - _font_tag.size.x) / 2.0), 8.0)
	_font_tag.visible = true
	move_child(_font_tag, -1)   # 열린 창들 위에
	if _font_tag.has_meta(&"tween"):
		(_font_tag.get_meta(&"tween") as Tween).kill()
	var tw := create_tween()
	tw.tween_interval(Feel.FONT_NAME_SECONDS)
	tw.tween_callback(func(): _font_tag.visible = false)
	_font_tag.set_meta(&"tween", tw)


## v11 U88 F9: 장거리 끝 (돌아오기). 의뢰 시간을 다 흘려 진짜 끝 (LongJob.tick → 배수 몫 받음·완료 알림).
## 내 트럭 +10 전이면 계산 쪽 의뢰 시계가 안 가서 (LongJob.tick) 실패로 끝냄 (LongJob.fail, 배수 몫 못 받음). 이번 바퀴를 끝내 바로 주 노선
func cheat_long_end() -> void:
	if not LongJob.active(state):
		_last_cheat = tr("CHEAT_LONG_NONE")
		return
	var done := LongJob.unlocked(balance, state)
	if done:
		LongJob.tick(state, balance, LongJob.left_seconds(state, balance), rng)
	else:
		LongJob.fail(state, balance, "quit")
	_end_lap()
	_last_cheat = tr("CHEAT_LONG_END" if done else "CHEAT_LONG_FAIL")


## U88 디버그: 내 트럭 이번 바퀴를 끝냄 (남은 배송은 진짜 규칙대로 받음) → 다음 바퀴 노선 (장거리·주 노선) + 그 바퀴 싣기도 넘겨 바로 달림.
## 내 트럭 시계만 앞으로 감 (다른 트럭은 그대로)
func _end_lap() -> void:
	Trip.advance(state, balance, TRUCK, Trip.lap_seconds_left(balance, state, TRUCK) + 0.001, rng)
	for k in Feel.CHEAT_LOAD_STEPS:
		if Trip.phase(balance, state, TRUCK) != "load":
			break
		Trip.advance(state, balance, TRUCK, Feel.CHEAT_LOAD_STEP, rng)
	if town.side:
		town.side.cut()   # 바퀴를 건너뛰어 옆 화면이 같은 바퀴로 읽음 → 그 노선 그림을 바로 (지도 [여기로 가기]와 같음)


func _update_debug_label() -> void:
	var text := tr("DEBUG_KEYS") % [
		Fmt.num(Feel.CHEAT_TIME_SCALE), tr("DEBUG_ON") if Engine.time_scale != 1.0 else tr("DEBUG_OFF")]
	var on_h := float(state.stats.get("seconds_on", 0.0)) / 3600.0   # v11 U106 F1 = 1시간치라 켜 둔 시간에 더함
	text += "\n" + tr("DEBUG_F1_LINE") % [debug_count(KEY_F1), "%.1f" % on_h, "%.1f" % (on_h + debug_count(KEY_F1))]
	var r1: Dictionary = debug_log.get("rank1", {})
	for k: String in r1:
		var x: Dictionary = r1[k]
		var h := float(x.get("seconds_on", 0.0)) / 3600.0
		text += " · " + tr("DEBUG_RANK1") % [tr("DEBUG_CHAPTER_" + k), "%.1f" % (h + int(x.get("f1", 0))), int(x.get("f1", 0))]
	if _last_cheat != "":
		text += "   ▶ " + _last_cheat
	if _measure_seconds > 0.0:
		var expected := _measure_hourly * _measure_seconds / 3600.0
		var ratio := _measure_earned / expected * 100.0 if expected > 0.0 else 0.0
		text += "   " + tr("DEBUG_MEASURE") % [
			Fmt.duration(_measure_seconds), Fmt.money(_measure_earned), Fmt.money(int(expected)), ratio]
	var bottom := _debug_label.position.y + _debug_label.get_combined_minimum_size().y   # v11 U106 두 줄이 되어도 아래 끝 그대로 (위로 늘어남)
	_debug_label.text = text
	_debug_label.reset_size()
	_debug_label.position.y = bottom - _debug_label.get_combined_minimum_size().y


## balance.json이 틀렸을 때: 어디가 틀렸는지 보여주고 게임을 시작하지 않는다.
func _show_fatal(errors: PackedStringArray) -> void:
	for e in errors:
		push_error(e)
	var bg := ColorRect.new()
	bg.color = Feel.COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_color_override("font_color", Feel.COLOR_ERROR)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = tr("FATAL_BALANCE") + "\n" + "\n".join(errors)
	add_child(label)
	set_process(false)



## v11 U114 튜닝숍 부품 등급 칸 버튼 → Gear 뒤 (ok = 바뀜): 첫 합성 할 일 확인, 저장, 판 다시. 합성 알림 fused는 다음 _show_events가
func _after_gear(ok: bool) -> void:
	if not ok:
		return
	Quest.check(state, balance)
	_save()
	panel.refresh(balance, state)


## v11 U114 이번 프레임 확정 지급 (한 줄 알림) + 합성 (튜닝숍이 열려 있으면 연출·대화창, 아니면 알림 한 줄: 자동 합성)
func _show_gear(gift: Array, fused: Array) -> void:
	if not gift.is_empty():
		var g: Dictionary = gift[0]
		town.notify(func(): return tr("NOTICE_GEAR_GIFT") % [gift.size(), panel.setting.grade_name(g["grade"]), panel.setting.part_name(g["part"])])
	if fused.is_empty():
		return
	if view == View.SHOP and panel.building == "tuning":
		panel.setting.show_fused(balance, fused)
	else:
		var text := panel.setting.fused_text(balance, fused)
		town.notify(func(): return text)
