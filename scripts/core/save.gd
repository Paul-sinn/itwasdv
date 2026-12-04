## 저장 파일 읽고 쓰기 (기본 user://save.json). 화면 없이 돌아가는 코드.
##
## 파일 모양 (JSON, 손으로 고쳐도 됨):
##   saved_at_utc  저장한 시각. 세계 표준시(UTC) "YYYY-MM-DDTHH:MM:SS"
##                 → 꺼둔 동안 수익 확인할 때 이걸 3시간 전 / 20시간 전 / 미래로 고친다
##   money         글자("123456789"). JSON 숫자는 2^53(약 9007조)을 넘으면 끝자리가 틀려져서 글자로 쓴다.
##                 읽을 때는 숫자(손으로 고친 파일)도 받는다
##   spares, spare_drop_carry
##   trucks [ { star, lap_clock, lap_delivered, boost_lap, lap_cargo(형식 6), success_count, fail_count, destroy_count,
##              settings { 부품 id: { grade, lines, counters, pending: null 또는 { grade, lines } } } } ]
##   (형식 5) driver_level, driver_xp, ability_points, reputation, warehouse_level, night_level, quest_index,
##            parcels_total, setting_rolls, spares_bought, parts_rolled { 부품 id: true }, milestones_done [ 단계 ]
##   (형식 7) abilities { 능력치 id: 찍은 포인트 }
##   (형식 8) weekly_week, weekly_parcels, weekly_done, rush_enabled, rush_next, rush_ring, rush_left (coupons는 형식 11에서 지움: 읽을 때 버림)
##   (형식 9) master_unlocked, master_bonus (active_bonus는 저장 안 함: Visitor.tick이 채움)
##            (형식 9~13의 master_day, master_next_day, master_week, master_bonus_week, master_next_bonus, master_notice_week,
##             master_visit_week는 형식 14에서 지움: 읽을 때 버림)
##   (형식 10) company_stage, today_day, today_sales, today_staff, today_tax, rank_first_done
##   (형식 11) premium_spares, use_premium, visitor_day (insurer_event·insured_day는 v11 C54 형식 36부터 안 읽음: 옛 보험 "오늘 가입됨"은 버림)
##   (형식 36) repair_day (v11 C54 보험사 수리 스위치를 켠 날)
##            (visitor_today는 저장 안 함: Visitor.tick이 채움. 형식 11~13의 visitor_next는 형식 14에서 지움: 읽을 때 버림)
##   (형식 12) trucks[].route, trucks[].lap_route (""/"long"), long_laps, long_unlocked, contracts [ 시간당 금액 ], contract_carry, today_contract
##   (형식 13) depot_upgrades { 업그레이드 id: 레벨 }, wraps [ 랩핑 id ], trucks[].wrap, stats { 통계 칸: 숫자 },
##            junk_seen { "옵션/등급": 본 횟수 }, junk_triples [ "옵션/등급" ], achievements_done [ 업적 id ]
##   (형식 14) 주간 방문 visit_week, visit_who, visit_weekday, visit_status, visit_cooldown { 명장·마술사 id: 주 번호 }, visit_cards [ NPC id ],
##            agency_week (창업한 주. 대리점인데 없으면 다음 Master.tick이 그 주로)
##            quest_id (지금 차례 퀘스트 id. 목록에 있으면 quest_index 대신 이것으로 차례를 찾음 → 퀘스트 순서가 바뀌어도 안 밀림.
##                      ""·모르는 id·없는 칸이면 quest_index. Quest.check가 적은 뒤 번호를 직접 바꿨으면 ""로 씀)
##   (형식 15) trucks[].route = "auto" / "city" / "long" (v9c 노선 자동 고르기). 형식 14까지의 노선 스위치는 안 살리고 "auto" (출시 전)
##            (이번 바퀴 돌발 상황 TruckState.lap_delay는 저장 안 함: 불러오면 그 바퀴는 없이. v11 C51 묶음 이어짐 bundle_run도 저장 안 함)
##   (형식 16) fuel_due (쌓인 기름값, 외상 포함), fuel_debt (그중 외상), fuel_laps (지난 주유 뒤 내 트럭이 끝낸 바퀴) (v11 C4 주유소)
##            숫자가 아니면 깨진 저장. 0 이상으로 자르고, fuel_debt는 fuel_due까지, fuel_laps는 fuel_every_laps − 1까지. 형식 15까지는 0
##   (형식 17) rush_route (이번 급송 지름길 배수, 0 = 안 함), load_ready_at (짐 싣기 다시 할 수 있는 켜 둔 초), load_laps·load_bonus (적재량 버프),
##            scratch_day (복권 긁은 방문 날) (v11 C7 미니게임). 숫자가 아니면 깨진 저장. 쿨타임은 지금 켜 둔 초 + 쿨타임까지, 버프 바퀴는 0~laps,
##            보너스는 0~단계표 최대 (바퀴 0이면 0), 지름길 배수는 0 또는 1~단계표 최대, 날짜 번호는 정수면 그대로. 형식 16까지는 처음 값
##   (형식 18) start_day (처음 켠 날), first_day·first_sales·first_rival (처음 시내 1위가 된 날·그때 내 매출·넘어선 라이벌 매출) (v11 C8 1장 엔딩).
##            숫자가 아니면 깨진 저장. 날짜 번호는 정수면 그대로, 매출은 0 이상. 형식 17까지는 처음 값 (−1·0: 다음 Master.tick이 켠 날을 시작으로)
##   (형식 19) v11 C9 장: agency_week → chapter_week (지금 장을 시작한 주. 형식 18까지는 agency_week를 읽음), company_stage는 json 장 수까지,
##            first_* 세 칸 → chapter_firsts { "장": { day, sales, rival } } (장마다 처음 1위 순간). 형식 18까지 1위였던 저장(rank_first_done)은
##            first_* 값을 2장(주택가) 1위로 (옛 대리점 = 2장, 출시 전이라 옛 "시내 1위"를 주택가 1위로 읽음 → [도시 진출]을 누를 수 있음).
##            장 번호가 2 ~ 장 수가 아니면 버리고, 묶음·숫자가 아니면 깨진 저장, 매출은 0 이상
##   (형식 20) v11 C11 세팅 줄 = { "option": 옵션 id, "grade": 줄 등급 } (지금 줄·고르는 중 줄 모두). 형식 19까지의 글자 줄은 부품 등급 줄로 읽음.
##            줄 등급은 0 ~ 부품 등급으로 자르고, 그 부품에 없는 옵션·모양이 틀린 줄은 버림
##   (형식 22) v11 C15 장거리 의뢰: long_next (다음 전화까지 켜 둔 초, −1 = 안 굴림), long_ring (울리는 남은 초), long_left (의뢰 남은 초),
##            long_bonus (쌓인 배수 몫), long_jobs (끝낸 의뢰 수). 숫자가 아니면 깨진 저장. −1~every_hours 최대, 0~ring_minutes, 0~hours,
##            0 이상으로 자름. 의뢰가 안 열린 저장(대리점 전·내 트럭 +10 아래)은 울림·의뢰·몫 0. 형식 21까지는 처음 값.
##            trucks[].route (옛 노선 스위치)는 안 씀: 쓰지 않고 읽을 때 버림 ("auto"). 이번 바퀴 lap_route "long"은 내 트럭이 장거리를 갈 수 있을 때만
##            (보조 트럭·못 가는 내 트럭은 ""). v11 C59 진행 중 의뢰는 그대로 저장·읽음 (끔·튕김 = 멈춤, 켤 때 LongJob.resume 이 이어 감/실패)
##   (형식 23) v11 C18 택배 보관함: boxes [ 종류 ] (들어온 순서), box_tickets·box_calls (0 이상), box_book·box_lost_book [ id ], box_lost (id 또는 ""),
##            box_auto, box_first (0~2). 모양이 틀리면 깨진 저장. 모르는 종류·id는 버리고, 상자는 한도까지 (앞에서부터), 겹친 id는 하나로.
##            형식 22까지는 처음 값 (첫 상자 0 = 다음 배송 때 첫 상자가 옴)
##   (형식 24) v11 C17 장거리 의뢰 지역: long_offer (울리는 의뢰 id), long_job (진행 중 의뢰 id), long_mult (그 배수). 글자·숫자가 아니면 깨진 저장.
##            모르는 id는 "" (울리는 중이면 목록 첫 의뢰로 받게 됨), 배수는 1 이상. 형식 23까지 진행 중이던 의뢰는 옛 long_job.income_mult로 (id "")
##   (형식 25) v11 C19 지도: view_map (보는 동네 id, "" = 돈 버는 동네), map_opened (true/false). 틀린 모양이면 깨진 저장, 안 연 동네·모르는 id는 ""
##   (형식 34) v11 C50 장거리 의뢰 셔플 백: long_bag [ 맵 id ] (이번 사이클 남은 맵), long_last (마지막 맵), long_offer_hours (울리는 의뢰 운행 시간),
##            long_hours (진행 중 운행 시간). 모양이 틀리면 깨진 저장, 모르는 id는 버림, 울리는 시간이 그 맵 후보가 아니면 첫 후보. 형식 33까지는 빈 백·"".
##            진행 중 의뢰는 그대로 읽음 (v11 C50~C58 은 여기서 실패시켰음. v11 C59 부터 켤 때 Trip.apply_offline 이 1시간 안이면 이어 감)
##   (형식 33) v11 C49 trucks[].boost_legs (이번 바퀴 구간마다 오버부스트 [0/1, …], Balance.MAX_BOOST_LEGS개까지). 0·1 목록이 아니면 깨진 저장.
##            형식 32까지는 boost_lap이 true면 모든 구간 걸림 (그 바퀴는 예전처럼 끝까지), 아니면 없음
##   (형식 32) v11 C38 trucks[].top_star (엔진이 닿은 최고 단계, 구간 덤용). 숫자가 아니면 깨진 저장, 지금 단계보다 낮거나 없으면(형식 31까지) 지금 단계, max_star 위는 자름
##   (형식 31) v11 C35 rank_best (지금 장에서 가장 높이 오른 순위, −1 = 모름). 숫자가 아니면 깨진 저장, 0·음수·라이벌 수 + 1보다 크면 −1, 형식 30까지는 −1
##             (→ 다음 Company.check_rank_up이 지금 순위로 적음: 옛 저장이 지나온 순위 보상을 한꺼번에 받지 않게)
##   (형식 30) v11 C31 logo (내 회사 로고 0~14). 숫자가 아니면 깨진 저장, 범위 밖은 0~14로 자름, 형식 29까지는 0
##   (형식 29) v11 C25 trucks[].view_map (그 트럭의 보이는 동네 id, "" = 돈 버는 동네, 트럭 0은 view_map을 씀). 글자가 아니면 깨진 저장, 안 연 동네·모르는 id는 ""
##   (형식 28) v11 C24 tickets_used (돌리기 무료권으로 돌린 수, 0 이상 정수). 숫자가 아니면 깨진 저장, 형식 27까지는 0
##   (형식 27) v11 C22 택배 도감: box_book = { 물건 id: 모은 수 } (형식 26까지는 [id] 목록 = 1개씩). 모르는 id는 버리고 수는 0~맥스(steps 끝)로 자름
##   (형식 26) v11 C20 할 일 기록: boxes_opened·minigames (0 이상 정수), small_seconds (0 이상 초). 숫자가 아니면 깨진 저장, 형식 25까지는 0
## 모르는 키는 버리고 범위 밖 값은 자른다. 음수 돈·스페어, 빠진 칸, 틀린 모양은 깨진 저장.
## 세팅: 모르는 부품·그 부품에 없는 옵션 id는 버리고, 등급·카운터는 범위로 자르고, 줄은 그 등급 줄 수까지 (앞에서부터).
## 형식 5 칸: 숫자가 아니면 깨진 저장, 숫자는 범위로 자름 (레벨 1~만렙, 경험치 0~다음 레벨 필요량−1, 창고·야간팀 1~표 끝,
##            퀘스트 번호 0~목록 길이, 개수·평판 0 이상). 모르는 부품·보너스 단계가 아닌 값은 버림.
## 형식 7 능력치: 숫자가 아니면 깨진 저장. 모르는 id는 버리고 0~최대로 자르고, 합이 ability_points를 넘으면 전부 0 (포인트는 돌려받음).
## 형식 8 칸: 숫자·참거짓이 아니면 깨진 저장. 주간 진행 0 이상, 급송 남은 건수 0~rush.parcels, 벨 남은 초 0~ring_seconds,
##   다음 벨까지 −1(안 굴림)~max_minutes분으로 자름. 주 번호는 정수면 그대로 (시계 조작 허용).
## 형식 9 칸: 참거짓·글자가 아니면 깨진 저장. 모르는 보너스 id는 "".
## 형식 10 칸: 숫자·참거짓이 아니면 깨진 저장. 회사 단계 0~json 장 수 − 1 (v11 C9), 오늘 집계 0 이상으로 자름. 날짜 번호·창업 주(형식 14)는 정수면 그대로.
##   트럭은 1 + company.helper_prices 길이(3대)까지 (넘으면 뒤를 버림).
## 형식 11 칸: 숫자·참거짓·글자가 아니면 깨진 저장. 고급 스페어 0 이상, 모르는 보험사 이벤트는 "". 날짜 번호는 정수면 그대로 (시계 조작 허용).
## 형식 12 칸: 글자·숫자·참거짓이 아니면 깨진 저장. 이번 바퀴 노선은 "long" 말고는 "" (기본), 장거리를 못 가는 트럭(대리점 전·+10 아래)은
##   이번 바퀴 ""·스위치 "long" → "auto" (형식 15: 스위치는 "auto"/"city"/"long", 모르는 값은 "auto").
##   장거리 바퀴 수 0 이상으로 자름. 계약은 contracts.reputation 수까지 (뒤를 버림), 금액은 0 이상 정수로, 이월은 0~1 미만, 오늘 계약 몫 0 이상.
## 형식 13 칸: { } 묶음·[ ] 목록·숫자·글자가 아니면 깨진 저장. 업그레이드는 모르는 id를 버리고 0~최고 레벨로 자름 (json 묶음이 없으면 최고 0 → 버림).
##   랩핑·업적·도감 칸은 모르는 id·겹친 것을 버리고, 통계·본 횟수는 0 이상으로 자름. 입힌 랩핑이 가진 랩핑이 아니면 "".
##   stats가 없는 옛 저장(형식 12까지)은 최고 강화 단계를 받은 첫 달성 보너스 단계에서 채움 (나머지 통계는 원래 칸에서 읽음: Stats.get_all)
## 형식 14 칸: 숫자·글자·{ } 묶음·[ ] 목록이 아니면 깨진 저장. 요일은 −1~6으로 자르고, 모르는 상태는 "", 모르는 NPC는 버림
##   (이번 주 NPC가 모르는 id면 주를 다시 굴리게 비움). 주 번호는 정수면 그대로 (시계 조작 허용).
##   형식 13까지는 처음 값 → 다음 Visitor.tick에서 새 주를 굴림 (처음이라 명장). 명장 요일·특별 NPC 방문 날짜는 버림 (바꿔 주지 않음)
## 형식 3~9 파일은 그대로 읽는다 (없는 칸은 처음 값: 세팅 없음, 오버부스트 안 걸린 바퀴, 레벨 1, 창고·야간팀 Lv1, 퀘스트 처음부터,
##   lap_cargo 0 = 지금 바퀴 건수를 다음 진행 때 굴림, 능력치 없음, 쿠폰 0, 주간 진행 0·주 모름, 급송 켜짐·벨 시계 새로,
##   명장 안 열림 → 이미 +10을 넘었으면 다음 Master.tick에서 열림, 개인 기사·오늘 집계 0·날짜 모름·1위 알림 안 보냄,
##   고급 스페어 0, 노선 기본·장거리 0바퀴·장거리 알림 안 보냄, 기업 계약 없음,
##   물류센터 업그레이드 Lv0, 랩핑·업적·도감 없음, 주간 방문 처음). 형식 10까지의 coupons(보험 쿠폰)는 버림 (출시 전이라 바꿔 주지 않음).
##
## 백업: 쓸 때마다 지금 파일을 path.bak1(가장 최근) → bak2 → bak3 으로 돌린다.
## 본 파일이 깨졌으면 path.broken 으로 옮기고 bak1 → bak2 → bak3 중 읽히는 첫 파일로 살린다.
## 형식 1·2 파일(v2까지)은 변환하지 않고 같은 폴더 save.v2.json 으로 옮겨 남긴 뒤 새 게임.
extends RefCounted

const Gear = preload("res://scripts/core/gear.gd")   # v11 C65 옛 저장 드랍 시계
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Visitor = preload("res://scripts/core/visitor.gd")

const DEFAULT_PATH := "user://save.json"
const FORMAT_VERSION := 39  ## 1: v0·v1 / 2: 튜닝(v2) / 3: 한 바퀴 경제·트럭 여러 대(v3) / 4: 세팅 돌리기(v4) / 5: 기사 레벨·퀘스트·창고(v5)
                            ## 6: 트럭 lap_cargo (지금 바퀴에 실은 건수, v6-bal) / 7: 기사 능력치 abilities (v5b)
                            ## 8: 쿠폰·주간 배송 목표·급송 전화 (v6b C1) / 9: 명장 방문일 (v6b C2) / 10: 회사·오늘 집계 (v7a)
                            ## 11: 고급 스페어·특별 NPC·보험, 쿠폰 지움 (v7-bal) / 12: 노선 스위치·장거리 (v7b)
                            ## 13: 물류센터 업그레이드 (v8a) / 14: 주간 방문, 명장 요일·특별 NPC 날짜 지움 (v9)
                            ## 15: 노선 스위치 "auto"/"city"/"long" (v9c, 옛 스위치는 "auto") / 16: 주유소 기름값·외상·바퀴 (v11 C4)
                            ## 17: 미니게임 쿨타임·버프·지름길·복권 (v11 C7) / 18: 1장 엔딩 시작 날·1위 순간 (v11 C8)
                            ## 19: 장 시작 주·장마다 1위 순간 (v11 C9) / 20: 세팅 줄마다 등급 { option, grade } (v11 C11)
                            ## 21: 트럭 졸업 스티커 stickers, 지운 옵션(장거리 운임·휴게소 패스·장거리 속도) 줄 = 그 부품 첫 잡옵 (v11 C13)
                            ## 22: 장거리 의뢰 long_next·long_ring·long_left·long_bonus·long_jobs, 노선 스위치 trucks[].route 지움 (v11 C15)
                            ## 23: 택배 보관함 boxes·box_tickets·box_calls·box_book·box_lost·box_lost_book·box_auto·box_first (v11 C18)
                            ## 24: 장거리 의뢰 지역 long_offer·long_job·long_mult (v11 C17)
                            ## 25: 지도 view_map·map_opened (v11 C19)
                            ## 26: 할 일 기록 boxes_opened·minigames·small_seconds (v11 C20)
                            ## 27: 택배 도감 box_book = { id: 수 } (v11 C22)
                            ## 28: 할 일 기록 tickets_used (v11 C24)
                            ## 29: 트럭마다 보이는 동네 trucks[].view_map (v11 C25)
                            ## 30: 내 회사 로고 logo (v11 C31) / 31: 순위 보상 rank_best (v11 C35)
                            ## 32: 트럭 top_star (엔진 구간 보너스, v11 C38) / 33: 트럭 boost_legs (오버부스트 구간마다, v11 C49)
                            ## 34: 장거리 의뢰 셔플 백 long_bag·long_last·long_offer_hours·long_hours (v11 C50)
                            ## 36: 옛 보험 insurer_event·insured_day 지움, 보험사 수리 스위치 repair_day (v11 C54)
                            ## 37: 보조 트럭 기사 trucks[1~].driver = { level, xp, points, abilities } (v11 C56, 없으면 Lv1)
                            ## 39: 부품 합성 gear_bag·gear_wanted·gear_clock·gear_drops·gear_auto·gear_gift·fusions (v11 C65, 없으면 전부 순정·빈 부품함)
                            ## 38: 보조 기사 경험치 소수 나머지 trucks[1~].driver.carry (v11 C58 helper_xp_mult, 없으면 0)
                            ## 35: 세팅 옵션 연속 배송 chain → 묶음 배송 bundle, 연쇄 배송 chain_again → 연쇄 묶음 bundle_chain (v11 C51, 옛 이름 줄은 RENAMED_OPTIONS로 바꿔 읽음)
const OLDEST_READABLE := 3  ## 이보다 옛 형식은 변환하지 않고 옮겨 둔다

enum Status { OK, NONE, BROKEN }   ## 읽음 / 저장 파일 없음(새 게임) / 깨짐(새 게임)

const BACKUPS := 3
const OLD_FILE_NAME := "save.v2.json"   ## 형식 1·2 파일을 옮겨 두는 이름 (본 파일과 같은 폴더)

const TRUCK_COUNTS := ["success_count", "fail_count", "destroy_count"]
## 형식 5에 더한 정수 칸 (GameState 변수 이름 그대로). 범위는 _progress_from에서
const PROGRESS_INTS := ["driver_level", "driver_xp", "ability_points", "reputation", "warehouse_level", "night_level",
		"quest_index", "parcels_total", "setting_rolls", "spares_bought"]
## 형식 9에 더한 명장 칸 중 남은 것 (GameState 변수 이름 그대로). 읽기는 _v9_from
const MASTER_FIELDS := ["master_unlocked", "master_bonus"]
## 형식 10에 더한 회사 칸 (GameState 변수 이름 그대로). 읽기는 _v10_from
const COMPANY_FIELDS := ["company_stage", "today_day", "today_sales", "today_staff", "today_tax", "rank_first_done", "chapter_week"]
## 형식 11에 더한 칸 중 남은 것 (GameState 변수 이름 그대로). 읽기는 _v11_from
const VISITOR_FIELDS := ["premium_spares", "use_premium", "visitor_day", "repair_day"]
## 형식 16 주유소 칸 (GameState 변수 이름 그대로, 정수). 읽기는 _v16_from
const FUEL_FIELDS := ["fuel_due", "fuel_debt", "fuel_laps"]
## 형식 17 미니게임 칸 (GameState 변수 이름 그대로, 숫자). 읽기는 _v17_from
const MINIGAME_FIELDS := ["rush_route", "load_ready_at", "load_laps", "load_bonus", "scratch_day"]
## 형식 18 엔딩 칸 (GameState 변수 이름 그대로, 숫자). 읽기는 _v18_from. 장마다 1위 순간(chapter_firsts, 형식 19)은 따로
const ENDING_FIELDS := ["start_day"]
const FIRST_KEYS := ["day", "sales", "rival"]   ## chapter_firsts 한 장의 칸
## 형식 22 장거리 의뢰 칸 (GameState 변수 이름 그대로, 숫자). 읽기는 _v22_from
const LONG_JOB_FIELDS := ["long_next", "long_ring", "long_left", "long_bonus", "long_jobs"]
## 형식 24 의뢰 지역 칸 (v11 C17). 읽기는 _v22_from 끝에서
const LONG_PICK_FIELDS := ["long_offer", "long_job", "long_mult"]
const LONG_BAG_FIELDS := ["long_bag", "long_last", "long_offer_hours", "long_hours"]   ## v11 C50 (형식 34)
## 형식 23 택배 보관함 칸 (GameState 변수 이름 그대로). 읽기는 _v23_from
const BOX_FIELDS := ["boxes", "box_tickets", "box_calls", "box_book", "box_lost", "box_lost_book", "box_auto", "box_first"]
## 형식 25 지도 칸 (v11 C19). 읽기는 _v25_from
const MAP_FIELDS := ["view_map", "map_opened"]
## 형식 26 할 일 기록 칸 (v11 C20, 숫자). 읽기는 _v25_from 끝에서
const QUEST_LOG_FIELDS := ["boxes_opened", "minigames", "small_seconds", "tickets_used"]
## 형식 30 칸 (v11 C31). 읽기는 _v25_from 끝에서
const LOGO_FIELDS := ["logo"]
## 형식 31 칸 (v11 C35). 읽기는 _v31_from
const RANK_FIELDS := ["rank_best"]
## 형식 39 칸 (v11 C65 부품 합성). 읽기는 _v39_from
const GEAR_FIELDS := ["gear_bag", "gear_wanted", "gear_clock", "gear_drops", "gear_auto", "gear_gift", "fusions"]
## 형식 14 주간 방문 칸 (GameState 변수 이름 그대로). 읽기는 _v14_from
const WEEKLY_VISIT_FIELDS := ["visit_week", "visit_who", "visit_weekday", "visit_status", "visit_cooldown", "visit_cards"]
## 형식 12에 더한 트럭 칸 (TruckState 변수 이름 그대로, 글자. 이번 바퀴 lap_route는 ""/"long". 옛 스위치 route는 형식 22부터 안 씀: 글자인지만 봄)
const TRUCK_ROUTES := ["route", "lap_route"]
## v11 C13에서 지운 세팅 옵션: 옛 저장의 그 줄은 같은 줄 등급의 그 부품 첫 잡옵(json 순서)으로 읽음
const REMOVED_OPTIONS := ["long_fare", "rest_pass", "long_speed"]
## v11 C51 이름이 바뀐 세팅 옵션: 옛 저장(형식 34까지·디버그 시작 저장)의 그 줄은 같은 줄 등급의 새 옵션으로 읽음
const RENAMED_OPTIONS := { "chain": "bundle", "chain_again": "bundle_chain" }
const STICKER_KINDS := ["speed3", "own3", "special_speed2", "build", "junk3"]   ## Setting.graduation kind ("" 말고)
const MAX_WHOLE := 1 << 53   # JSON 숫자가 정확한 정수로 왕복하는 한계
const MAX_MONEY := 999_999_999_999_999_999   ## 돈 글자 18자리까지. 넘으면 이 값으로 자름 (to_int가 넘치면 음수로 돌아감)


## 상태 → 저장할 묶음
static func to_dict(s: GameState, saved_at_unix: int) -> Dictionary:
	var trucks := []
	for t: TruckState in s.trucks:
		trucks.append({
			"star": t.star,
			"top_star": t.top_star,
			"lap_clock": t.lap_clock,
			"lap_delivered": t.lap_delivered,
			"boost_lap": t.boost_lap,
			"boost_legs": Array(t.boost_legs),
			"lap_cargo": t.lap_cargo,
			"lap_route": t.lap_route,
			"wrap": t.wrap,
			"view_map": t.view_map,
			"success_count": t.success_count,
			"fail_count": t.fail_count,
			"destroy_count": t.destroy_count,
			"settings": t.settings.duplicate(true),
			"stickers": t.stickers.duplicate(true),
		})
		if trucks.size() > 1:   # v11 C56 보조 트럭 기사 (트럭 0 = 내 기사는 맨 바깥 칸)
			trucks[-1]["driver"] = { "level": t.driver_level, "xp": t.driver_xp, "points": t.ability_points, "abilities": t.abilities.duplicate(),
					"carry": t.driver_xp_carry }
	var d := {
		"version": FORMAT_VERSION,
		"saved_at_utc": Time.get_datetime_string_from_unix_time(saved_at_unix),
		"money": str(s.money),
		"spares": s.spares,
		"spare_drop_carry": s.spare_drop_carry,
		"trucks": trucks,
		"parts_rolled": s.parts_rolled.duplicate(),
		"milestones_done": s.milestones_done.duplicate(),
		"abilities": s.abilities.duplicate(),
		"weekly_week": s.weekly_week,
		"weekly_parcels": s.weekly_parcels,
		"weekly_done": s.weekly_done,
		"rush_enabled": s.rush_enabled,
		"rush_next": s.rush_next,
		"rush_ring": s.rush_ring,
		"rush_left": s.rush_left,
		"long_laps": s.long_laps,
		"long_unlocked": s.long_unlocked,
		"contracts": s.contracts.duplicate(),
		"contract_carry": s.contract_carry,
		"today_contract": s.today_contract,
		"depot_upgrades": s.depot_upgrades.duplicate(),
		"wraps": s.wraps.duplicate(),
		"stats": s.stats.duplicate(),
		"junk_seen": s.junk_seen.duplicate(),
		"junk_triples": s.junk_triples.duplicate(),
		"achievements_done": s.achievements_done.duplicate(),
		"chapter_firsts": _firsts_to_dict(s),
	}
	for key in MASTER_FIELDS + COMPANY_FIELDS + VISITOR_FIELDS + WEEKLY_VISIT_FIELDS + FUEL_FIELDS + MINIGAME_FIELDS + ENDING_FIELDS + LONG_JOB_FIELDS + BOX_FIELDS + LONG_PICK_FIELDS + LONG_BAG_FIELDS + MAP_FIELDS + QUEST_LOG_FIELDS + LOGO_FIELDS + RANK_FIELDS + GEAR_FIELDS:
		var v = s.get(key)
		d[key] = v.duplicate() if v is Dictionary or v is Array else v
	for key in PROGRESS_INTS:
		d[key] = s.get(key)
	d["quest_id"] = s.quest_id if s.quest_id_at == s.quest_index else ""   # 번호를 직접 바꿨으면 번호만
	return d


## 저장 묶음 → 상태. 결과: { status, state, saved_at, error, recovered, old_kept } (read_file과 같은 모양)
static func from_dict(d, b: Balance) -> Dictionary:
	if typeof(d) != TYPE_DICTIONARY:
		return _broken("맨 바깥이 { } 묶음이 아님")

	var when = d.get("saved_at_utc")
	if typeof(when) != TYPE_STRING:
		return _broken("saved_at_utc 가 없음")
	var saved_at := _parse_utc(when)
	if saved_at < 0:
		return _broken("saved_at_utc 모양이 틀림: %s (예: 2026-11-10T09:30:00)" % when)

	var s := GameState.new()
	var money = _money(d.get("money"))
	if money == null:
		return _broken("money 가 0 이상 정수(글자)가 아님: %s" % [d.get("money")])
	s.money = money
	var spares = _whole(d.get("spares"), 0, MAX_WHOLE)
	if spares == null:
		return _broken("spares 가 0 이상 정수가 아님: %s" % [d.get("spares")])
	s.spares = spares
	var carry = d.get("spare_drop_carry")
	if not _is_finite_number(carry):
		return _broken("spare_drop_carry 가 숫자가 아님: %s" % [carry])
	s.spare_drop_carry = clampf(float(carry), 0.0, 0.999999)

	var trucks = d.get("trucks")
	if typeof(trucks) != TYPE_ARRAY or trucks.is_empty():
		return _broken("trucks 가 트럭 1대 이상의 [ ] 목록이 아님: %s" % [trucks])
	for k in trucks.size():
		var td = trucks[k]
		if typeof(td) != TYPE_DICTIONARY:
			return _broken("trucks[%d] 가 { } 묶음이 아님" % k)
		var t := TruckState.new()
		for key in ["star", "lap_clock", "lap_delivered"] + TRUCK_COUNTS:
			if not _is_finite_number(td.get(key)):
				return _broken("trucks[%d].%s 가 숫자가 아님: %s" % [k, key, td.get(key)])
		t.star = clampi(floori(td["star"]), 0, b.max_star)
		if not _is_finite_number(td.get("top_star", 0)):   # 형식 32 (v11 C38)
			return _broken("trucks[%d].top_star 가 숫자가 아님: %s" % [k, td.get("top_star")])
		t.top_star = clampi(floori(td.get("top_star", 0)), t.star, b.max_star)
		t.lap_clock = maxf(0.0, td["lap_clock"])
		t.lap_delivered = clampi(floori(td["lap_delivered"]), 0, 1 << 30)
		for key in TRUCK_COUNTS:
			t.set(key, clampi(floori(td[key]), 0, MAX_WHOLE))
		var boost = td.get("boost_lap", false)   # 형식 3에는 없음
		if typeof(boost) != TYPE_BOOL:
			return _broken("trucks[%d].boost_lap 이 true/false가 아님: %s" % [k, boost])
		t.boost_lap = boost
		var legs = td.get("boost_legs", null)   # 형식 33 (v11 C49)
		if legs == null:
			if boost:
				t.boost_legs.resize(Balance.MAX_BOOST_LEGS)
				t.boost_legs.fill(1)
		elif typeof(legs) != TYPE_ARRAY or legs.size() > Balance.MAX_BOOST_LEGS or not legs.all(func(x): return _is_finite_number(x) and (x == 0 or x == 1)):
			return _broken("trucks[%d].boost_legs 가 0·1 목록 (%d개까지)이 아님: %s" % [k, Balance.MAX_BOOST_LEGS, legs])
		else:
			t.boost_legs = PackedByteArray(legs.map(func(x): return int(x)))
		var lap_cargo = td.get("lap_cargo", 0)   # 형식 5까지는 없음 → 다음 진행 때 굴림
		if not _is_finite_number(lap_cargo):
			return _broken("trucks[%d].lap_cargo 가 숫자가 아님: %s" % [k, lap_cargo])
		t.lap_cargo = clampi(floori(lap_cargo), 0, 1 << 30)
		for key in TRUCK_ROUTES:   # 형식 11까지는 없음 → 기본
			var route = td.get(key, "")
			if typeof(route) != TYPE_STRING:
				return _broken("trucks[%d].%s 가 글자가 아님: %s" % [k, key, route])
		t.lap_route = "long" if td.get("lap_route") == "long" else ""   # 옛 스위치 route는 글자인지만 보고 버림 (v11 C15, TruckState.route 지움)
		var wrap = td.get("wrap", "")   # 형식 12까지는 없음 → 랩핑 없음. 가진 랩핑인지는 _v13_from에서
		if typeof(wrap) != TYPE_STRING:
			return _broken("trucks[%d].wrap 이 글자가 아님: %s" % [k, wrap])
		t.wrap = wrap
		var vm = td.get("view_map", "")   # 형식 28까지는 없음 → 돈 버는 동네. 연 동네인지는 _v25_from에서 (회사 단계를 읽은 뒤)
		if typeof(vm) != TYPE_STRING:
			return _broken("trucks[%d].view_map 이 글자가 아님: %s" % [k, vm])
		t.view_map = vm
		var settings = _settings_from(td.get("settings", {}), b)   # 형식 3에는 없음
		if settings == null:
			return _broken("trucks[%d].settings 모양이 틀림" % k)
		t.settings = settings
		var stickers = _stickers_from(td.get("stickers", []), b)   # 형식 20까지는 없음 → 스티커 없음
		if stickers == null:
			return _broken("trucks[%d].stickers 모양이 틀림" % k)
		t.stickers = stickers
		if k > 0:
			var why_d := _helper_driver_from(td.get("driver", {}), b, t)   # 형식 36까지는 없음 → Lv1
			if why_d != "":
				return _broken("trucks[%d].%s" % [k, why_d])
		s.trucks.append(t)

	var why := _progress_from(d, b, s)
	if why == "":
		why = _abilities_from(d.get("abilities", {}), b, s)   # 형식 6까지는 없음 → 능력치 없음
	if why == "":
		why = _v8_from(d, b, s)   # 형식 7까지는 없음 → 처음 값
	if why == "":
		why = _v9_from(d, b, s)   # 형식 8까지는 없음 → 처음 값
	if why == "":
		why = _v10_from(d, b, s)   # 형식 9까지는 없음 → 처음 값
	if why == "":
		why = _v11_from(d, s)   # 형식 10까지는 없음 → 처음 값
	if why == "":
		why = _v12_from(d, b, s)   # 형식 11까지는 없음 → 처음 값
	if why == "":
		why = _v13_from(d, b, s)   # 형식 12까지는 없음 → 처음 값
	if why == "":
		why = _v14_from(d, s)   # 형식 13까지는 없음 → 처음 값 (다음 tick에서 새 주)
	if why == "":
		why = _v16_from(d, b, s)   # 형식 15까지는 없음 → 0
	if why == "":
		why = _v17_from(d, b, s)   # 형식 16까지는 없음 → 처음 값 (stats를 읽은 뒤라 켜 둔 초를 앎)
	if why == "":
		why = _v18_from(d, b, s)   # 형식 17까지는 없음 → 처음 값. 형식 19 장마다 1위 순간도
	if why == "":
		why = _v22_from(d, b, s)   # 형식 21까지는 없음 → 처음 값 (회사 단계·트럭 단계를 읽은 뒤)
	if why == "":
		why = _v23_from(d, b, s)   # 형식 22까지는 없음 → 처음 값
	if why == "":
		why = _v25_from(d, s)   # 형식 24까지는 없음 → 처음 값 (회사 단계를 읽은 뒤)
	if why == "":
		why = _v31_from(d, b, s)   # 형식 30까지는 없음 → −1 (v11 C35)
	if why == "":
		why = _v39_from(d, b, s)   # 형식 38까지는 없음 → 전부 순정·빈 부품함 (v11 C65)
	if why != "":
		return _broken(why)
	return _result(Status.OK, s, saved_at)


## 파일에 쓴다. 임시 파일에 다 쓴 다음, 지금 파일을 백업으로 돌리고 바꿔 끼운다 (쓰다가 꺼져도 안 깨지게).
static func write_file(path: String, s: GameState, saved_at_unix: int) -> Error:
	return _write_text(path, JSON.stringify(to_dict(s, saved_at_unix), "  ", false, true))


## v11 C10 디버그 "페르소나로 시작": 시작 저장 파일(data/debug_starts/*.json = 보통 저장 + "debug_off_seconds" 그 밤 꺼 둔 초
## + "debug_summary" 고르는 화면용 요약)을 dst 저장으로 바꿔 끼운다. 저장 시각 = 지금 − 꺼 둔 초 → 불러오면 그만큼 꺼 둔 동안 수익부터.
## 지금 저장은 write_file처럼 백업(bak1~3)으로 돌린다. now_unix = 세계 표준시 유닉스 초 (−1 = 시스템 시계. 테스트는 값을 넘김).
## 파일이 없거나 { } 묶음이 아니거나 꺼 둔 초가 0 이상 숫자가 아니면 아무것도 안 하고 false. 저장 내용 검사는 다음 read_file이 함
static func load_debug_start(path: String, dst: String = DEFAULT_PATH, now_unix: int = -1) -> bool:
	if now_unix < 0:
		now_unix = int(Time.get_unix_time_from_system())   # 디버그 전용: 화면이 시각을 안 넘겨도 되게 (지시서 약속 모양)
	if not FileAccess.file_exists(path):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY or not _is_finite_number(d.get("debug_off_seconds")) or d["debug_off_seconds"] < 0:
		return false
	d["saved_at_utc"] = Time.get_datetime_string_from_unix_time(now_unix - int(d["debug_off_seconds"]))
	d.erase("debug_off_seconds")
	d.erase("debug_summary")
	return _write_text(dst, JSON.stringify(d, "  ", false, true)) == OK


## 글자를 path에 안전하게: 임시 파일에 다 쓴 다음, 지금 파일을 백업으로 돌리고 바꿔 끼운다 (write_file·load_debug_start)
static func _write_text(path: String, text: String) -> Error:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	var written := f.store_string(text)
	f.close()
	if not written:
		DirAccess.remove_absolute(tmp)   # 덜 쓴 파일로 본 파일·백업을 밀어내지 않음
		return ERR_FILE_CANT_WRITE
	# 본 파일이 없으면(깨져서 .broken으로 옮긴 뒤 등) 백업을 그대로 둔다
	if FileAccess.file_exists(path):
		for k in range(BACKUPS, 1, -1):
			if FileAccess.file_exists(_bak(path, k - 1)):
				_move(_bak(path, k - 1), _bak(path, k))
		_move(path, _bak(path, 1))
	return DirAccess.rename_absolute(tmp, path)


## 파일에서 읽는다. 결과: { status, state, saved_at, error, recovered, old_kept }
##   recovered = 본 파일이 깨져서 백업에서 살림 (status OK, error에 본 파일이 깨진 이유)
##   old_kept  = 옛 형식 파일을 옮겨 둔 경로 (status NONE). 없으면 ""
## 백업까지 전부 안 읽히면 BROKEN (새 게임).
static func read_file(path: String, b: Balance) -> Dictionary:
	# 바꿔 끼우는 순간 꺼졌으면 .tmp 만 남아 있을 수 있음
	if not FileAccess.file_exists(path) and FileAccess.file_exists(path + ".tmp"):
		DirAccess.rename_absolute(path + ".tmp", path)
	if not FileAccess.file_exists(path):
		return _result(Status.NONE)
	var main := _read_one(path, b)
	if main["status"] == Status.OK:
		return main
	if main.has("old"):
		var keep := path.get_base_dir().path_join(OLD_FILE_NAME)
		_move(path, keep)
		var r := _result(Status.NONE)
		r["old_kept"] = keep
		return r
	_move(path, path + ".broken")
	for k in range(1, BACKUPS + 1):
		var r := _read_one(_bak(path, k), b)
		if r["status"] == Status.OK:
			r["recovered"] = true
			r["error"] = main["error"]
			return r
	return main


## 본 파일·임시 파일·백업을 지운다 (치트 F3). .broken과 옛 형식 파일은 남긴다.
static func delete_file(path: String) -> void:
	var paths := [path, path + ".tmp"]
	for k in range(1, BACKUPS + 1):
		paths.append(_bak(path, k))
	for p in paths:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


## 파일 하나를 읽어 상태로. 옛 형식(version 1·2)이면 status NONE + "old" 칸
static func _read_one(p: String, b: Balance) -> Dictionary:
	if not FileAccess.file_exists(p):
		return _broken("파일이 없음: %s" % p)
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return _broken("파일을 열 수 없음 (오류 %d)" % FileAccess.get_open_error())
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return _broken("JSON 형식이 깨짐 (%d번째 줄: %s)" % [json.get_error_line() + 1, json.get_error_message()])
	var d = json.data
	if typeof(d) == TYPE_DICTIONARY and _is_number(d.get("version")) and float(d["version"]) < OLDEST_READABLE:
		var r := _result(Status.NONE)
		r["old"] = true
		return r
	return from_dict(d, b)


static func _bak(path: String, k: int) -> String:
	return "%s.bak%d" % [path, k]


## from에서 to로 옮긴다 (to에 파일이 있으면 지우고)
static func _move(from: String, to: String) -> void:
	if FileAccess.file_exists(to):
		DirAccess.remove_absolute(to)
	DirAccess.rename_absolute(from, to)


static func _result(status: Status, state: GameState = null, saved_at: int = 0, error: String = "") -> Dictionary:
	return { "status": status, "state": state, "saved_at": saved_at, "error": error, "recovered": false, "old_kept": "" }


static func _broken(why: String) -> Dictionary:
	return _result(Status.BROKEN, null, 0, why)


## "YYYY-MM-DDTHH:MM:SS" → 유닉스 시각(초). 틀린 모양이면 -1.
## (Godot 함수에 틀린 글자를 바로 넣으면 빨간 오류를 찍어서, 모양부터 본다)
static func _parse_utc(text: String) -> int:
	var re := RegEx.create_from_string("^(\\d{4})-(\\d{2})-(\\d{2})T(\\d{2}):(\\d{2}):(\\d{2})$")
	var m := re.search(text)
	if m == null:
		return -1
	var year := int(m.get_string(1))
	var month := int(m.get_string(2))
	var day := int(m.get_string(3))
	if month < 1 or month > 12 or int(m.get_string(4)) > 23 \
			or int(m.get_string(5)) > 59 or int(m.get_string(6)) > 59:
		return -1
	var leap := (year % 4 == 0 and year % 100 != 0) or year % 400 == 0
	var days_in_month := [31, 29 if leap else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if day < 1 or day > days_in_month[month - 1]:
		return -1
	return Time.get_unix_time_from_datetime_string(text)


static func _is_number(v) -> bool:
	return typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT


static func _is_finite_number(v) -> bool:
	return _is_number(v) and is_finite(float(v))


## 형식 5 칸(레벨·창고·퀘스트 진행) → 상태 s. 없는 칸은 처음 값(형식 3·4), 숫자는 범위로 자름. 틀린 모양이면 그 이유 (없으면 "")
static func _progress_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in PROGRESS_INTS:
		var v = d.get(key, s.get(key))
		if not _is_finite_number(v):
			return "%s 가 숫자가 아님: %s" % [key, v]
		s.set(key, clampi(floori(v), 0, MAX_WHOLE))
	s.driver_level = clampi(s.driver_level, 1, Driver.max_level(b))
	s.driver_xp = clampi(s.driver_xp, 0, maxi(0, Driver.xp_need(b, s.driver_level) - 1))
	s.warehouse_level = clampi(s.warehouse_level, 1, Depot.top_level(b, "warehouse"))
	s.night_level = clampi(s.night_level, 1, Depot.top_level(b, "night"))
	s.quest_index = mini(s.quest_index, Quest.count(b))
	var qid = d.get("quest_id", "")   # 형식 14 (v9 C3). 있으면 순서가 바뀌어도 그 퀘스트부터
	if typeof(qid) != TYPE_STRING:
		return "quest_id 가 글자가 아님: %s" % [qid]
	if Quest.index_of(b, qid) >= 0:
		s.quest_index = Quest.index_of(b, qid)
	Quest.note_id(s, b)
	var rolled = d.get("parts_rolled", {})
	if typeof(rolled) != TYPE_DICTIONARY:
		return "parts_rolled 가 { } 묶음이 아님"
	for part in rolled:
		if b.setting_parts.has(part) and typeof(rolled[part]) == TYPE_BOOL and rolled[part]:
			s.parts_rolled[part] = true
	var done = d.get("milestones_done", [])
	if typeof(done) != TYPE_ARRAY:
		return "milestones_done 이 [ ] 목록이 아님"
	for m in done:
		if _is_finite_number(m) and m == floorf(m) and b.driver_star_milestones.has(int(m)) and not s.milestones_done.has(int(m)):
			s.milestones_done.append(int(m))
	return ""


## 형식 8 칸 (주간 목표·급송) → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 ""). coupons는 버림 (형식 11)
static func _v8_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in ["weekly_week", "weekly_parcels", "rush_left", "rush_next", "rush_ring"]:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	for key in ["weekly_done", "rush_enabled"]:
		if typeof(d.get(key, false)) != TYPE_BOOL:
			return "%s 가 true/false가 아님: %s" % [key, d.get(key)]
	s.weekly_week = floori(d.get("weekly_week", s.weekly_week))
	s.weekly_parcels = clampi(floori(d.get("weekly_parcels", 0)), 0, MAX_WHOLE)
	s.weekly_done = d.get("weekly_done", false)
	s.rush_enabled = d.get("rush_enabled", true)
	s.rush_next = clampf(float(d.get("rush_next", -1.0)), -1.0, b.rush_max_minutes * 60.0)
	s.rush_ring = clampf(float(d.get("rush_ring", 0.0)), 0.0, b.rush_ring_seconds)
	s.rush_left = clampi(floori(d.get("rush_left", 0)), 0, b.rush_parcels)
	return ""


## 형식 9 명장 칸 (남은 것) → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 "")
static func _v9_from(d: Dictionary, b: Balance, s: GameState) -> String:
	var open = d.get("master_unlocked", false)
	if typeof(open) != TYPE_BOOL:
		return "master_unlocked 모양이 틀림: %s" % [open]
	s.master_unlocked = open
	var bonus = d.get("master_bonus", "")
	if typeof(bonus) != TYPE_STRING:
		return "master_bonus 모양이 틀림: %s" % [bonus]
	# v11 C32: 하나만 뽑힌 옛 방문(퍼짐 감소·모르는 id 포함)도 셋 다 (효과는 명장이 와 있나만 봄) → 칸은 새 방문과 같은 첫 id
	s.master_bonus = b.master_bonus_ids[0] if bonus != "" else ""
	return ""


## 형식 10 회사 칸 → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 ""). 트럭이 너무 많으면 뒤를 버림
static func _v10_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in COMPANY_FIELDS:
		var v = d.get(key, d.get("agency_week", s.chapter_week) if key == "chapter_week" else s.get(key))   # 형식 18까지는 agency_week
		if key == "rank_first_done":
			if typeof(v) != TYPE_BOOL:
				return "%s 가 true/false가 아님: %s" % [key, v]
			s.rank_first_done = v
			continue
		if not _is_finite_number(v):
			return "%s 가 숫자가 아님: %s" % [key, v]
		s.set(key, floori(v) if key == "today_day" or key == "chapter_week" else clampi(floori(v), 0, MAX_WHOLE))
	s.company_stage = mini(s.company_stage, b.chapters.size() - 1)
	s.trucks = s.trucks.slice(0, 1 + b.helper_prices.size())
	return ""


## 형식 16 주유소 칸 → s. 없는 칸은 0. 틀린 모양이면 그 이유 (없으면 "")
static func _v16_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in FUEL_FIELDS:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	s.fuel_due = clampi(floori(d.get("fuel_due", 0)), 0, MAX_WHOLE)
	s.fuel_debt = clampi(floori(d.get("fuel_debt", 0)), 0, s.fuel_due)
	s.fuel_laps = clampi(floori(d.get("fuel_laps", 0)), 0, b.fuel_every_laps - 1)
	return ""


## 형식 18 엔딩 칸 + 형식 19 장마다 1위 순간 → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 "").
## chapter_firsts가 없는 옛 저장(형식 18까지)이 1위였으면(rank_first_done, _v10_from이 먼저 읽음) first_* 칸을 2장 1위로
static func _v18_from(d: Dictionary, b: Balance, s: GameState) -> String:
	if not _is_finite_number(d.get("start_day", -1)):
		return "start_day 가 숫자가 아님: %s" % [d.get("start_day")]
	s.start_day = floori(d.get("start_day", -1))
	var firsts = d.get("chapter_firsts")
	if firsts == null:
		if s.rank_first_done:
			firsts = { str(GameState.AGENCY + 1): { "day": d.get("first_day", -1), "sales": d.get("first_sales", 0.0), "rival": d.get("first_rival", 0.0) } }
		else:
			firsts = {}
	if typeof(firsts) != TYPE_DICTIONARY:
		return "chapter_firsts 모양이 틀림: %s" % [firsts]
	for key in firsts:
		var v = firsts[key]
		if typeof(v) != TYPE_DICTIONARY or not FIRST_KEYS.all(func(k): return _is_finite_number(v.get(k))):
			return "chapter_firsts.%s 모양이 틀림: %s" % [key, v]
		var k := int(key) if String(key).is_valid_int() else -1
		if k >= GameState.SOLO + 1 and k <= b.chapters.size():   # 모르는 장은 버림 (v11 C34: 1장 시골 1위 = 창업 조건이라 남김)
			s.chapter_firsts[k] = { "day": floori(v["day"]), "sales": maxf(0.0, float(v["sales"])), "rival": maxf(0.0, float(v["rival"])) }
	return ""


## 장마다 1위 순간 → 저장 묶음 (JSON 키는 글자: "1" 시골 v11 C34, "2", "3")
static func _firsts_to_dict(s: GameState) -> Dictionary:
	var out := {}
	for k in s.chapter_firsts:
		out[str(k)] = s.chapter_firsts[k].duplicate()
	return out


## 형식 17 미니게임 칸 → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 "")
static func _v17_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in MINIGAME_FIELDS:
		if not _is_finite_number(d.get(key, s.get(key))):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	var on := float(s.stats.get("seconds_on", 0.0))
	s.load_ready_at = clampf(float(d.get("load_ready_at", 0.0)), 0.0, on + b.mini_load_cooldown)
	s.load_laps = clampi(floori(d.get("load_laps", 0)), 0, b.mini_load_laps)
	var top_bonus := 0.0
	for tier: Array in b.mini_load_tiers:
		top_bonus = maxf(top_bonus, tier[1])
	s.load_bonus = clampf(float(d.get("load_bonus", 0.0)), 0.0, top_bonus) if s.load_laps > 0 else 0.0
	var top_mult := 1.0
	for tier: Array in b.mini_route_tiers:
		top_mult = maxf(top_mult, tier[1])
	var route := float(d.get("rush_route", 0.0))
	s.rush_route = 0.0 if route <= 0.0 else clampf(route, 1.0, top_mult)
	s.scratch_day = floori(d.get("scratch_day", -1))
	return ""


## 형식 11 칸 (고급 스페어·방문 날) + 형식 36 수리 스위치 날 → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 "")
static func _v11_from(d: Dictionary, s: GameState) -> String:
	for key in VISITOR_FIELDS:
		var v = d.get(key, s.get(key))
		var want := typeof(s.get(key))
		var ok := (want == TYPE_BOOL and typeof(v) == TYPE_BOOL) or (want == TYPE_INT and _is_finite_number(v))
		if not ok:
			return "%s 모양이 틀림: %s" % [key, v]
		if want == TYPE_INT:
			v = clampi(floori(v), 0, MAX_WHOLE) if key == "premium_spares" else floori(v)
		s.set(key, v)
	return ""


## 형식 12 칸 (장거리) → s. 회사 단계·트럭 단계를 다 읽은 뒤에 (보조 트럭·장거리를 못 가는 내 트럭은 이번 바퀴를 기본으로, v11 C15). 틀린 모양이면 그 이유
static func _v12_from(d: Dictionary, b: Balance, s: GameState) -> String:
	var laps = d.get("long_laps", 0)
	if not _is_finite_number(laps):
		return "long_laps 가 숫자가 아님: %s" % [laps]
	s.long_laps = clampi(floori(laps), 0, MAX_WHOLE)
	var shown = d.get("long_unlocked", false)
	if typeof(shown) != TYPE_BOOL:
		return "long_unlocked 가 true/false가 아님: %s" % [shown]
	s.long_unlocked = shown
	var cons = d.get("contracts", [])
	if typeof(cons) != TYPE_ARRAY:
		return "contracts 가 [ ] 목록이 아님: %s" % [cons]
	for k in mini(cons.size(), b.contract_reputation.size()):
		if not _is_finite_number(cons[k]):
			return "contracts[%d] 가 숫자가 아님: %s" % [k, cons[k]]
		s.contracts.append(clampi(floori(cons[k]), 0, MAX_WHOLE))
	for key in ["contract_carry", "today_contract"]:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	s.contract_carry = clampf(float(d.get("contract_carry", 0.0)), 0.0, 0.999999)
	s.today_contract = clampi(floori(d.get("today_contract", 0)), 0, MAX_WHOLE)
	for i in s.trucks.size():
		if i > 0 or not Trip.can_long(b, s, 0):
			s.truck(i).lap_route = ""
	return ""


## 형식 25 칸 (지도, v11 C19)·형식 26 칸 (할 일 기록, v11 C20) → s. 회사 단계를 읽은 뒤에. 틀린 모양이면 그 이유 (없으면 "")
static func _v25_from(d: Dictionary, s: GameState) -> String:
	if typeof(d.get("view_map", "")) != TYPE_STRING:
		return "view_map 가 글자가 아님: %s" % [d.get("view_map")]
	if typeof(d.get("map_opened", false)) != TYPE_BOOL:
		return "map_opened 가 true/false가 아님: %s" % [d.get("map_opened")]
	Company.set_view_map(s, d.get("view_map", ""))   # 안 연 동네·모르는 id면 그대로 ""
	for i in s.trucks.size():   # 형식 29 (v11 C25): 트럭 0은 위 view_map, 보조 트럭은 안 연 동네·모르는 id면 ""
		var id: String = s.truck(i).view_map
		s.truck(i).view_map = ""
		if i > 0:
			Company.set_truck_view_map(s, i, id)
	s.map_opened = d.get("map_opened", false)
	for key in QUEST_LOG_FIELDS:   # 형식 26 (v11 C20)
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	s.boxes_opened = clampi(floori(d.get("boxes_opened", 0)), 0, MAX_WHOLE)
	s.minigames = clampi(floori(d.get("minigames", 0)), 0, MAX_WHOLE)
	s.small_seconds = clampf(float(d.get("small_seconds", 0.0)), 0.0, float(MAX_WHOLE))
	s.tickets_used = clampi(floori(d.get("tickets_used", 0)), 0, MAX_WHOLE)   # 형식 28 (v11 C24)
	if not _is_finite_number(d.get("logo", 0)):   # 형식 30 (v11 C31)
		return "logo 가 숫자가 아님: %s" % [d.get("logo")]
	s.logo = clampi(floori(d.get("logo", 0)), 0, GameState.LOGO_COUNT - 1)
	return ""


## 형식 31 칸 (v11 C35 rank_best) → s (회사 단계를 읽은 뒤). 숫자가 아니면 그 이유, 1 ~ 지금 장 라이벌 수 + 1 밖이면 −1 (모름), 없으면 −1
static func _v31_from(d: Dictionary, b: Balance, s: GameState) -> String:
	if not _is_finite_number(d.get("rank_best", -1)):
		return "rank_best 가 숫자가 아님: %s" % [d.get("rank_best")]
	var best := floori(d.get("rank_best", -1))
	s.rank_best = best if best >= 1 and best <= b.chapters[s.company_stage]["rivals"].size() + 1 else -1
	return ""


## 형식 39 칸 (v11 C65 부품 합성) → s. 틀린 모양이면 그 이유. 모르는 부품 줄은 버림, 개수는 0 이상 정수로, 찾는 부품이 모르는 id면 ""
static func _v39_from(d: Dictionary, b: Balance, s: GameState) -> String:
	var bag = d.get("gear_bag", {})
	if typeof(bag) != TYPE_DICTIONARY:
		return "gear_bag 가 { } 묶음이 아님: %s" % [bag]
	for part in bag:
		var row = bag[part]
		if typeof(row) != TYPE_ARRAY or row.size() != Balance.SETTING_GRADES or not row.all(func(x): return _is_finite_number(x)):
			return "gear_bag.%s 가 숫자 %d개 목록이 아님: %s" % [part, Balance.SETTING_GRADES, row]
		if b.fusion_parts.has(part):
			s.gear_bag[part] = row.map(func(x): return clampi(floori(x), 0, MAX_WHOLE))
			s.gear_bag[part][0] = 0
	if typeof(d.get("gear_wanted", "")) != TYPE_STRING:
		return "gear_wanted 가 글자가 아님: %s" % [d.get("gear_wanted")]
	s.gear_wanted = d.get("gear_wanted", "") if b.fusion_parts.has(d.get("gear_wanted", "")) else ""
	for key in ["gear_clock", "gear_drops", "fusions"]:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	s.gear_clock = maxf(float(d.get("gear_clock", 0.0)), 0.0)
	s.fusions = clampi(floori(d.get("fusions", 0)), 0, MAX_WHOLE)
	s.gear_drops = clampi(floori(d.get("gear_drops", 0)), 0, MAX_WHOLE)
	for key in ["gear_auto", "gear_gift"]:
		if typeof(d.get(key, false)) != TYPE_BOOL:
			return "%s 가 true/false가 아님: %s" % [key, d.get(key)]
	s.gear_auto = d.get("gear_auto", false)
	s.gear_gift = d.get("gear_gift", false)
	if not d.has("gear_gift") and Gear.past_gift(b, s):   # 형식 38까지: 지급 할 일을 지났으면 빈 부품함으로 드랍 시계만 켬
		s.gear_gift = true
	return ""


## 형식 23 칸 (택배 보관함, v11 C18) → s. 틀린 모양이면 그 이유 (없으면 "")
static func _v23_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in ["boxes", "box_lost_book"]:
		if typeof(d.get(key, [])) != TYPE_ARRAY:
			return "%s 가 [ ] 목록이 아님: %s" % [key, d.get(key)]
	var book = d.get("box_book", {})   # 형식 27 { id: 수 }, 형식 26까지 [id]
	if typeof(book) == TYPE_ARRAY:
		var old := {}
		for id in book:
			old[id] = 1
		book = old
	if typeof(book) != TYPE_DICTIONARY:
		return "box_book 이 { } 묶음이 아님: %s" % [book]
	var top: int = b.box_book_rule["steps"][b.box_book_rule["steps"].size() - 1]
	for id in book:
		if not _is_finite_number(book[id]):
			return "box_book.%s 가 숫자가 아님: %s" % [id, book[id]]
		if b.box_junk.has(id) and book[id] >= 1:
			s.box_book[id] = clampi(floori(book[id]), 1, top)
	for key in ["box_tickets", "box_calls", "box_first"]:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	if typeof(d.get("box_lost", "")) != TYPE_STRING:
		return "box_lost 가 글자가 아님: %s" % [d.get("box_lost")]
	if typeof(d.get("box_auto", false)) != TYPE_BOOL:
		return "box_auto 가 true/false가 아님: %s" % [d.get("box_auto")]
	for k in d.get("boxes", []):
		if Balance.BOX_KINDS.has(k) and s.boxes.size() < b.box_cap:
			s.boxes.append(k)
	for id in d.get("box_lost_book", []):
		if b.box_lost["items"].has(id) and not s.box_lost_book.has(id):
			s.box_lost_book.append(id)
	s.box_tickets = clampi(floori(d.get("box_tickets", 0)), 0, MAX_WHOLE)
	s.box_calls = clampi(floori(d.get("box_calls", 0)), 0, MAX_WHOLE)
	s.box_first = clampi(floori(d.get("box_first", 0)), 0, 2)
	s.box_lost = d.get("box_lost", "") if b.box_lost["items"].has(d.get("box_lost", "")) else ""
	s.box_auto = d.get("box_auto", false)
	return ""


## 형식 22 칸 (장거리 의뢰, v11 C15) → s. 회사 단계·트럭 단계를 다 읽은 뒤에. 틀린 모양이면 그 이유 (없으면 "")
static func _v22_from(d: Dictionary, b: Balance, s: GameState) -> String:
	for key in LONG_JOB_FIELDS:
		if not _is_finite_number(d.get(key, s.get(key))):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	var nxt := float(d.get("long_next", -1.0))
	s.long_next = -1.0 if nxt < 0.0 else minf(nxt, b.long_every_max_hours * 3600.0)
	s.long_jobs = clampi(floori(d.get("long_jobs", 0)), 0, MAX_WHOLE)
	if Trip.can_long(b, s, 0):   # = LongJob.unlocked (save → long_job → trip 고리를 안 만들려고 Trip으로)
		s.long_ring = clampf(float(d.get("long_ring", 0.0)), 0.0, b.long_ring_seconds)
		var top := 0
		for j: Dictionary in b.long_jobs:
			top = maxi(top, Array(j["hours"]).max())
		s.long_left = clampf(float(d.get("long_left", 0.0)), 0.0, top * 3600.0)
		s.long_bonus = clampi(floori(d.get("long_bonus", 0)), 0, MAX_WHOLE) if s.long_left > 0.0 else 0
	for key in ["long_offer", "long_job"]:   # 형식 24 (v11 C17)
		if typeof(d.get(key, "")) != TYPE_STRING:
			return "%s 가 글자가 아님: %s" % [key, d.get(key)]
	if not _is_finite_number(d.get("long_mult", 1.0)):
		return "long_mult 가 숫자가 아님: %s" % [d.get("long_mult")]
	var ids: Array = b.long_jobs.map(func(j): return j["id"])
	s.long_offer = d.get("long_offer", "") if Trip.can_long(b, s, 0) and ids.has(d.get("long_offer", "")) else ""   # v11 C61 남은 의뢰는 울림이 끝나도 그대로
	s.long_job = d.get("long_job", "") if s.long_left > 0.0 and ids.has(d.get("long_job", "")) else ""
	s.long_mult = maxf(1.0, float(d.get("long_mult", 1.0))) if s.long_left > 0.0 else 1.0
	var bag = d.get("long_bag", [])   # 형식 34 (v11 C50)
	if typeof(bag) != TYPE_ARRAY or not bag.all(func(x): return typeof(x) == TYPE_STRING):
		return "long_bag 가 글자 목록이 아님: %s" % [bag]
	s.long_bag = []
	for id: String in bag:
		if ids.has(id) and not s.long_bag.has(id):
			s.long_bag.append(id)
	if typeof(d.get("long_last", "")) != TYPE_STRING:
		return "long_last 가 글자가 아님: %s" % [d.get("long_last")]
	s.long_last = d.get("long_last", "") if ids.has(d.get("long_last", "")) else ""
	for key in ["long_offer_hours", "long_hours"]:
		if not _is_finite_number(d.get(key, 0)):
			return "%s 가 숫자가 아님: %s" % [key, d.get(key)]
	if s.long_offer != "":
		var hours: Array = Array(b.long_jobs[ids.find(s.long_offer)]["hours"])
		var oh := floori(d.get("long_offer_hours", 0))
		s.long_offer_hours = oh if hours.has(oh) else hours[0]
	return ""   # v11 C59 진행 중 의뢰는 그대로 읽음 (이어 갈지·실패할지는 켤 때 Trip.apply_offline → LongJob.resume 이 꺼져 있던 시간으로 정함)


## 형식 13 칸 (물류센터 업그레이드) → s. 틀린 모양이면 그 이유 (없으면 "")
static func _v13_from(d: Dictionary, b: Balance, s: GameState) -> String:
	var ups = d.get("depot_upgrades", {})
	if typeof(ups) != TYPE_DICTIONARY:
		return "depot_upgrades 가 { } 묶음이 아님: %s" % [ups]
	for id in ups:
		if not Upgrade.IDS.has(id):
			continue
		if not _is_finite_number(ups[id]):
			return "depot_upgrades.%s 가 숫자가 아님: %s" % [id, ups[id]]
		var lv := clampi(floori(ups[id]), 0, Upgrade.max_level(b, id))
		if lv > 0:
			s.depot_upgrades[id] = lv
	var known := { "wraps": b.wraps.map(func(w): return w["id"]), "achievements_done": b.achievements.map(func(a): return a["id"]),
			"junk_triples": [] }
	for op in b.setting_options:
		if b.setting_options[op]["kind"] == "junk":
			for g in Balance.SETTING_GRADES:
				known["junk_triples"].append(Stats.cell(op, g))
	for key in known:   # 글자 목록: 아는 것만, 겹치지 않게
		var list = d.get(key, [])
		if typeof(list) != TYPE_ARRAY:
			return "%s 가 [ ] 목록이 아님: %s" % [key, list]
		for v in list:
			if typeof(v) == TYPE_STRING and known[key].has(v) and not s.get(key).has(v):
				s.get(key).append(v)
	for t: TruckState in s.trucks:
		if not s.wraps.has(t.wrap):
			t.wrap = ""
	var seen = d.get("junk_seen", {})
	if typeof(seen) != TYPE_DICTIONARY:
		return "junk_seen 이 { } 묶음이 아님: %s" % [seen]
	for cell in seen:
		if not known["junk_triples"].has(cell):
			continue
		if not _is_finite_number(seen[cell]):
			return "junk_seen.%s 가 숫자가 아님: %s" % [cell, seen[cell]]
		if seen[cell] >= 1:
			s.junk_seen[cell] = clampi(floori(seen[cell]), 1, MAX_WHOLE)
	if not d.has("stats"):   # 옛 저장: 최고 단계는 받은 첫 달성 보너스 단계에서 (지금 트럭 단계는 Stats.best_star가 같이 봄)
		s.stats["best_star"] = s.milestones_done.max() if not s.milestones_done.is_empty() else 0
		return ""
	var st = d["stats"]
	if typeof(st) != TYPE_DICTIONARY:
		return "stats 가 { } 묶음이 아님: %s" % [st]
	for key in Stats.COUNTERS:
		if not st.has(key):
			continue
		if not _is_finite_number(st[key]):
			return "stats.%s 가 숫자가 아님: %s" % [key, st[key]]
		s.stats[key] = maxf(0.0, st[key]) if key == "seconds_on" else clampi(floori(st[key]), 0, MAX_WHOLE)
	s.stats["best_star"] = mini(s.stats.get("best_star", 0), b.max_star)
	return ""


## 형식 14 주간 방문 칸 → s. 없는 칸은 GameState 처음 값. 틀린 모양이면 그 이유 (없으면 "")
static func _v14_from(d: Dictionary, s: GameState) -> String:
	for key in ["visit_week", "visit_weekday"]:
		var n = d.get(key, -1)
		if not _is_finite_number(n):
			return "%s 가 숫자가 아님: %s" % [key, n]
		s.set(key, floori(n))
	s.visit_weekday = clampi(s.visit_weekday, -1, 6)
	for key in ["visit_who", "visit_status"]:
		if typeof(d.get(key, "")) != TYPE_STRING:
			return "%s 가 글자가 아님: %s" % [key, d.get(key)]
	s.visit_who = d.get("visit_who", "")
	s.visit_status = d.get("visit_status", "")
	if not Visitor.STATUSES.has(s.visit_status):
		s.visit_status = ""
	if not Visitor.IDS.has(s.visit_who):   # 모르는 NPC → 처음처럼 (다음 tick에서 새 주를 굴림)
		s.visit_who = ""
		s.visit_week = -1
		s.visit_weekday = -1
		s.visit_status = ""
	var cool = d.get("visit_cooldown", {})
	if typeof(cool) != TYPE_DICTIONARY:
		return "visit_cooldown 이 { } 묶음이 아님: %s" % [cool]
	for id in cool:
		if not Visitor.COOLDOWN_IDS.has(id):
			continue
		if not _is_finite_number(cool[id]):
			return "visit_cooldown.%s 가 숫자가 아님: %s" % [id, cool[id]]
		s.visit_cooldown[id] = floori(cool[id])
	var got = d.get("visit_cards", [])
	if typeof(got) != TYPE_ARRAY:
		return "visit_cards 가 [ ] 목록이 아님: %s" % [got]
	for id in got:
		if typeof(id) == TYPE_STRING and Visitor.IDS.has(id) and not s.visit_cards.has(id):
			s.visit_cards.append(id)
	return ""


## v11 C56 형식 37 보조 트럭 기사 { level, xp, points, abilities } (+ 형식 38 carry) → t (없는 칸은 Lv1 처음 값). 레벨·경험치는 내 기사처럼 범위로 자름.
## 틀린 모양이면 그 이유 (없으면 "")
static func _helper_driver_from(v, b: Balance, t: TruckState) -> String:
	if typeof(v) != TYPE_DICTIONARY:
		return "driver 가 { } 묶음이 아님"
	for key in ["level", "xp", "points", "carry"]:
		if not _is_finite_number(v.get(key, 0)):
			return "driver.%s 가 숫자가 아님: %s" % [key, v.get(key)]
	t.driver_level = clampi(floori(v.get("level", 1)), 1, Driver.max_level(b))
	t.driver_xp = clampi(floori(v.get("xp", 0)), 0, maxi(0, Driver.xp_need(b, t.driver_level) - 1))
	t.ability_points = clampi(floori(v.get("points", 0)), 0, MAX_WHOLE)
	t.driver_xp_carry = clampf(float(v.get("carry", 0)), 0.0, 0.999999)
	var why := _abilities_from(v.get("abilities", {}), b, t)
	return "driver." + why if why != "" else ""


## 형식 7 능력치 → 기사 w (GameState 또는 v11 C56 보조 트럭 TruckState) 의 abilities (ability_points를 먼저 읽은 뒤에). 틀린 모양이면 그 이유 (없으면 "")
## 모르는 id는 버리고, 0~최대로 자르고(소수는 버림), 찍은 합이 받은 포인트를 넘으면 전부 0
static func _abilities_from(v, b: Balance, w) -> String:
	if typeof(v) != TYPE_DICTIONARY:
		return "abilities 가 { } 묶음이 아님"
	for id in v:
		if not b.abilities.has(id):
			continue
		if not _is_finite_number(v[id]):
			return "abilities.%s 가 숫자가 아님: %s" % [id, v[id]]
		var p := clampi(floori(v[id]), 0, Ability.max_points(b, id))
		if p > 0:
			w.abilities[id] = p
	var used := 0
	for id in w.abilities:
		used += w.abilities[id]
	if used > w.ability_points:
		w.abilities.clear()
	return ""


## 저장된 세팅 → 깨끗한 세팅 (TruckState.settings 모양). 모양이 틀리면 null
static func _settings_from(v, b: Balance):
	if typeof(v) != TYPE_DICTIONARY:
		return null
	var out := {}
	for part in v:
		if not b.setting_parts.has(part):
			continue   # 모르는 부품은 버림
		var pd = v[part]
		var now = _grade_lines_from(pd, b, part)
		if now == null:
			return null
		var saved = pd.get("counters", [])
		if typeof(saved) != TYPE_ARRAY:
			return null
		var counters := []
		for g in Balance.SETTING_GRADES:
			var x = saved[g] if g < saved.size() else 0
			if not _is_finite_number(x):
				return null
			counters.append(clampi(floori(x), 0, maxi(0, Setting.ceiling(b, g) - 1)))
		var pending = pd.get("pending")
		if pending != null:
			pending = _grade_lines_from(pending, b, part)
			if pending == null:
				return null
			pending["graduation"] = Setting.graduation_of(b, pending["grade"], pending["lines"])   # 고르면 스티커 (try_roll과 같게)
		out[part] = { "grade": now["grade"], "lines": now["lines"], "counters": counters, "pending": pending }
	return out


## { grade, lines } → 등급은 0~최고로 자르고, 그 부품에 없는 옵션은 버리고, 줄은 그 등급 줄 수까지 (앞에서부터). 틀리면 null.
## 줄은 { option, grade } (형식 20, 줄 등급은 0~부품 등급으로 자름) 또는 옛 글자 (부품 등급 줄)
static func _grade_lines_from(v, b: Balance, part: String):
	if typeof(v) != TYPE_DICTIONARY or not _is_finite_number(v.get("grade")) or typeof(v.get("lines")) != TYPE_ARRAY:
		return null
	var grade := clampi(floori(v["grade"]), 0, Setting.max_grade(b))
	var allowed: PackedStringArray = b.setting_parts[part]["options"]
	var junk := ""   # 지운 옵션 줄을 바꿀 잡옵
	for op in allowed:
		if junk == "" and b.setting_options[op]["kind"] == "junk":
			junk = op
	var lines := []
	for line in v["lines"]:
		var op = line if typeof(line) == TYPE_STRING else (line.get("option") if typeof(line) == TYPE_DICTIONARY else null)
		if op is String and REMOVED_OPTIONS.has(op) and junk != "":
			op = junk
		if op is String and RENAMED_OPTIONS.has(op):
			op = RENAMED_OPTIONS[op]
		if typeof(line) == TYPE_STRING and allowed.has(op):
			lines.append({ "option": op, "grade": grade })
		elif typeof(line) == TYPE_DICTIONARY and op is String and allowed.has(op) and _is_finite_number(line.get("grade")):
			lines.append({ "option": op, "grade": clampi(floori(line["grade"]), 0, grade) })
	return { "grade": grade, "lines": lines.slice(0, Setting.line_count(b, grade)) }


## v11 C13 저장된 스티커 → [{ part, kind, perfect }]. 모르는 부품·kind나 모양이 틀린 칸은 버리고, 같은 부품·kind는 하나로 (perfect는 하나라도 true면).
## [ ] 목록이 아니면 null
static func _stickers_from(v, b: Balance):
	if typeof(v) != TYPE_ARRAY:
		return null
	var out := []
	for k in v:
		if typeof(k) != TYPE_DICTIONARY or not b.setting_parts.has(k.get("part")) or not STICKER_KINDS.has(k.get("kind")) or typeof(k.get("perfect")) != TYPE_BOOL:
			continue
		var same = out.filter(func(x): return x["part"] == k["part"] and x["kind"] == k["kind"])
		if same.is_empty():
			out.append({ "part": k["part"], "kind": k["kind"], "perfect": k["perfect"] })
		elif k["perfect"]:
			same[0]["perfect"] = true
	return out


## 돈: 글자("123", 쓸 때 모양)나 숫자(손으로 고친 파일). 0 이상 정수가 아니면 null. MAX_MONEY 넘으면 자름
static func _money(v):
	if typeof(v) == TYPE_STRING:
		var text: String = v
		if not text.is_valid_int() or text.begins_with("-") or text.begins_with("+"):
			return null
		var digits := text.lstrip("0")
		return MAX_MONEY if digits.length() > 18 else digits.to_int()
	if not _is_finite_number(v) or float(v) < 0.0 or float(v) != floorf(float(v)):
		return null
	return MAX_MONEY if float(v) >= float(MAX_MONEY) else int(v)


## lo~hi 사이 정수면 int, 아니면 null
static func _whole(v, lo: int, hi: int):
	if not _is_number(v):
		return null
	var x := float(v)
	if not is_finite(x) or x != floorf(x) or x < lo or x > hi:
		return null
	return int(x)
