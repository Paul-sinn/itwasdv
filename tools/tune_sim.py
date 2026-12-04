"""
택배 방치형 - 경제 시뮬레이터 (v5 기사 레벨·퀘스트·창고·야간팀 + v6-bal 규칙 + v5b 능력치·팁 + v6b 대형·VIP·급송·주간 목표·명장
+ v7a 대리점·보조 트럭·직원 몫·세금·타이어·순위 + v7-bal 특별 NPC·보험·시내 노선 + v7b 장거리·터보·기업 계약
+ v8a 물류센터 업그레이드·랩핑·업적 + v9 주간 방문·사이드 스텝·라이벌 성장 + v9b 장거리 새 규칙·방문 무게·라이벌 오르락내리락까지, 판정용)

흉내 내는 것 (v7a 게임에 있는 것만):
  트럭 1대, 엔진 강화(성공 / 실패=유지 / 퍼짐 → 스페어 1개 쓰고 +15), 강화 비용 고정표,
  스페어 엔진(고정가 구매 + 배송마다 낮은 확률 드랍, 꺼둔 동안은 평균값),
  한 바퀴 수입(출력 → 속도 → 한 바퀴 초), 기름값·정비비,
  꺼둔 동안(창고 레벨 시간 × 야간팀 레벨 비율, 3분 미만 무시),
  세팅 돌리기(적재함·ECU: 등급업·천장·옵션 뽑기·메모리얼 고르기, 이동 속도·적재량·기름값 절감·엔진 보호·오버부스트),
  기사 레벨(켜 둔 동안 배송 경험치 + 강화 첫 달성 보너스 + 퀘스트 보상, 만렙 뒤 평판), 퀘스트 22개(보상 돈·경험치),
  창고 확장·야간 배송팀 사기.
  팁(배송마다 기본 확률 + 친절, 팁 = 협상 단가 × tip_rate), 기사 능력치 5개(상하차·친절·협상·노하우·정비 지식, 트럭 0에만).
  v6b: 대형·VIP 배송(몫·배수 평균), 급송 요청 전화(받는 비율), 주간 배송 목표, 명장 방문일(요일·그 주 보너스).
  v7a: 대리점 창업(돈을 모아 삼), 보조 트럭 2대(직원 몫 30%), 세금(대리점 3%), 타이어·휠(정비비 감소, 대리점에 열림),
  창고 Lv4(대리점부터), 시내 경험치(내 트럭 배송만), 순위표(모든 트럭 시간당 매출 vs 라이벌).
  v7-bal: 명장 보너스 3개(퍼짐 감소·성공 상승·2단계), 특별 NPC 3명(보험사·마술사·중고 부품상, 21~28일마다, 첫 방문 1~28일),
  보험사 수리 (v11 C54: 보험사 날 퍼지면 수리비 내고 단계 그대로), 마술사 날 등급업 × 2, 고급 스페어(+17),
  주간 목표 돈 보상(하루치 = 시간당 내 돈 × reward_hours), 시내 노선(창업 뒤 모든 트럭: 단가·도로·한 바퀴 싣는 수·싣는 시간).
  v7b: 장거리 노선(대리점 + 그 트럭 +10, 트럭마다 스위치), 터보(대리점 + +10, 장거리 속도 옵션은 장거리에서만), 장거리 경험치,
  기업 계약(평판 기준마다 체결, 맺을 때 순위 매출 × 비율로 고정, 협상, 세금, 꺼둔 동안 야간팀 %), 퀘스트 3개.
  v8a: 물류센터 업그레이드 3개 × 레벨(v11 C29부터 어느 장에서나 삼, 효과는 모든 트럭. json depot_upgrades가 없으면 꺼짐),
  구매용 랩핑(외형만 = 돈 쓰는 곳), 업적 20개(돈 없음, 보상 랩핑만. 통계·잡옵 도감은 업적 조건으로만 셈).
  v9: 주간 방문(명장·마술사·보험사·부품상 중 한 주에 한 명, 명장·마술사 쿨타임, 고른 요일에 방문, 놓침. v7-bal 21~28일마다를 대신함),
  사이드 스텝(5번째 부품, 대리점에 열림, 상하차 속도: Trip.unload_left, v11 C14부터 능력치와 더하기), 라이벌 성장(창업한 주부터 복리, N주 뒤 멈춤),
  퀘스트·업적 kind abilities·upgrades·junk_book·quest_done. 명함(card_per_day)은 놓친(no_show) 주에만 나와서 가상 유저에게는 없음
  v9b: 장거리 한 곳에 상자 boxes_per_stop개·정차 × stop_time_mult (Trip.stops·_avg_stops: 평균 서는 곳 = ceil(건수 ÷ 5)의 기대값),
  방문 뽑힐 무게 (visitors.weights: 쿨타임이 아닌 NPC 중 무게 비율), 라이벌이 다 자란 뒤 매주 ±rival_wobble (Company._wobble과 같은 정수 식).
  새 유저: --no-helpers (보조 트럭을 안 사고 본차만 키움). --table v9b 표: 속도·터보 빌드 vs 상하차·사이드 스텝 빌드를 시내·장거리에
  v9c: 노선 옵션 4개 (장거리 운임·주택가 운임 = 그 노선 단가 × (1 + 줄 합), 대리점부터 뜸(json "after") / 연속 배송 (v11 C51에서 지움)
  / 휴게소 패스 = 돌발 상황 확률 × (1 − min(합, rest_pass_cap))),
  장거리 돌발 상황 (평균 늦어지는 초 = 확률 × 초의 합을 한 바퀴에 더함, Trip._avg_delay), 노선 자동 고르기 = 아래 "v7b 노선 규칙"과 같음
  (Trip.best_route: 노선 옵션·돌발 상황까지 넣은 시간당 번 돈 비교). --table v9c 표: S3 빌드별 장거리 ÷ 시내, S5 노선 옵션 한 줄의 가치,
  S6 쓸모 있는 줄이 뜰 확률
  v11 C13 큐브 새로: 장거리 운임·휴게소 패스·장거리 속도 지움 (그 --table 표도 지움), 잡옵 = 짝 옵션 같은 등급 값 × junk_share (짝 합에 더함),
  터보 전체 운임 fare_all (단가 × (1 + 노선 운임 + 전체 운임)), 도시 운임 downtown_fare (도시 노선만, 3장부터 뜸), 팁 확률 tip_chance,
  특수 (부품 등급 줄에서만·한 결과 1줄): 잭팟 = 배송마다 확률로 × jackpot_mult, 니트로 = 오버부스트 바퀴 배송 × (1 + 값),
  풀부스트 = 오버부스트 배수 + 값. "needs" 옵션(보관함)은 안 뜸. (v11 C51: 연속·연쇄 배송 지움 → 묶음 배송·연쇄 묶음 = 묶음인 집 몫 × bundle_mult, Bal.bundle_share)
  페르소나(--persona)는 장거리를 안 고름 (장거리는 의뢰로 바뀔 예정)
  v11 C14: 상하차 = 능력치 + 큐브 상하차 합(잡옵 방향제 포함) 더하기, 합 ≥ trip.unload_zero_at(80%)이면 싣기·정차 0초 (Trip.unload_left·
  unload_cut), 부품만의 옵션 가중치 setting.parts.<부품>.weights (사이드 스텝 상하차 20), 꺼 둔 수익 depot.night_rates 0.2~0.5.
  안 켜는 날(켜 둔 0시간)은 어제 끈 때부터 이어서 꺼 둔 것 (창고 시간까지 남은 몫만). 페르소나 v2 A~E (PERSONAS, 판정 = A)

계산식은 docs/PROTOTYPE_V3~V5.md "계산식" + PROTOTYPE_V6_BAL.md "바뀌는 규칙" + PROTOTYPE_V5B.md "정한 것" =
scripts/core/trip.gd, economy.gd, enhance.gd, setting.gd, driver.gd, ability.gd, depot.gd, quest.gd, company.gd 와 같다.
  반올림은 Godot roundi와 같게 (0.5는 0에서 먼 쪽. 파이썬 round()는 짝수 쪽이라 안 씀)
  적재량은 평균값 그대로 (게임 Trip.cargo: 21.6처럼 소수. 정수에 1e-9 안쪽이면 정수로).
    게임은 바퀴마다 소수점을 굴려 21 또는 22건을 싣지만 평균은 같아서, 시뮬은 평균으로 센다 (게임의 시간당 수입·꺼둔 동안과 같음)
  오버부스트: 걸린 바퀴는 바퀴 내내 운전 속도 overboost_mult배 (= 달리는 초 ÷ overboost_mult). 시뮬은 평균 한 바퀴 초로
    (게임의 "시간당 수입"·꺼둔 동안과 같음)
  팁: 게임은 배송마다 굴리지만 시뮬은 평균값 (배송 1건 돈 + 팁 확률 × 팁). 게임 Trip.hourly_income도 같은 평균
  능력치 (ab = { id: 포인트 × per_point }): 상하차 → 정차 × (1 − 값), 협상 → 단가 = round(단가 × (1 + 값)),
    친절 → 팁 확률 + 값, 노하우 → 꺼둔 동안 경험치 floor(배송 × xp_per_parcel × 값), 정비 지식 → 드랍 확률 × (1 + 값)
  대형·VIP (Trip._kind_shares): VIP 몫(+18부터) → 아니면 대형 몫(+15부터). 단가 × 배수 = round(협상 단가 × 배수) 기준으로 돈·팁.
    게임은 배송마다 굴리지만 시뮬은 평균 (게임 시간당 수입·꺼둔 동안과 같음)
  명장 보너스 (v11 C32: 와 있는 날 셋 다, 뽑기 없음): 강화비 할인 = 엔진 강화 비용 × (1 − cost_cut) (Economy.enhance_cost), 성공 × success_mult (성공 + 퍼짐 ≤ 1로 자름), 성공 때 double_step 확률로
    한 단계 더 (+30 상한)
  보험사 수리 (v11 C54, Enhance.try_enhance·Economy.repair_cost): 보험사가 와 있는 날 퍼지면 돈(강화비를 낸 뒤) ≥ 수리비일 때 수리비를 내고 단계 그대로
    (가상 유저는 그날 늘 스위치를 켬 = "돈이 되면 늘 수리"). 수리비 = round(min(기본 비용 × repair_mult, +15부터 다시 올라오는 평균 × repair_cap_share)).
    모자라면 평소 퍼짐. 고급 스페어(켜 둠)는 퍼질 때 먼저 써서 +17. "스페어 1개 필요"는 보통 + 고급 (수리 날도)
  노선 (Trip._route, v7-bal C2): 창업 뒤 모든 트럭이 시내. 단가 = round(unit_price × price_mult × (1 + 협상)), 도로 × road_mult,
    한 바퀴 싣는 수 = 적재량 × stops_mult, 싣는 시간 × stops_mult. 시뮬은 노선마다 Bal 사본(Bal.routed)을 써서 같은 식을 그대로 씀
  장거리 (v11 C15): 노선 스위치가 없어짐 → 트럭은 늘 지금 장 노선 (Player._can_long = False). 장거리는 가끔 오는 의뢰 (long_job.gd):
    v11 C50 의뢰 중 내 트럭 돈은 안 들어오고 (번 돈 × 배수)로 쌓였다 끝나면 한 번에 받음 (그날 끄면 실패 = 전부 잃음). 페르소나만 모델 (PersonaPlayer._long_job)
  물류센터 업그레이드 (upgrade.gd, Trip._unit·_load·cargo): 단가 = round(단가 × 노선 × (1 + 협상) × (1 + 구역)),
    싣는 시간 × (1 − 분류), 기본 적재량 + 적재함 (적재량 %·노선 집 수 배수는 그 위에). Bal.up을 유저의 노선 사본 셋에 (Player._apply_ups)
  기업 계약 (contract.gd): 대리점 + 평판 ≥ 다음 기준이면 체결, 금액 = floor(그 순간 순위 매출 × sales_share[k]), 시간당 = 금액 합 × (1 + 협상).
    켜 둔 동안 × (1 − 세율) 평균 (게임은 정수로 쌓고 오늘 누계로 세금 반올림), 꺼둔 동안 floor(시간당 × 시간 × 야간팀) − round(× 세율).
    순위 매출(Company.hourly_sales)엔 안 넣고 시간당 내 돈(Company.hourly_net = 주간 보상 기준)엔 세금 뗀 값으로 넣음
  직원 몫·세금 (Trip._split): 번 돈(배송 1건 돈·팁마다, 꺼둔 동안은 트럭마다 floor한 합) → 직원 몫 round(× 30%, 보조 트럭만),
    세금 round(× 세율), 나머지가 내 돈. 켜 둔 동안은 평균 (종류 몫 × (뗀 1건 돈 + 팁 확률 × 뗀 팁) = 게임 Trip.hourly_net)
게임 숫자는 전부 data/balance.json (게임과 같은 파일)의 trip / engine / offline / setting / driver / abilities / depot / quests / company /
special / rush / weekly / master / visitors / routes / contracts / depot_upgrades / wraps / achievements.

실행:  python -I -X utf8 tools/tune_sim.py                   가볍게(2.5시간)·열심히(8시간) 둘 다, 세팅 있음
                                                             (+ 세팅 없음 비교 줄, v4 숫자 비교 줄)
       python -I -X utf8 tools/tune_sim.py --hours 2.5      그 시간만
       python -I -X utf8 tools/tune_sim.py --no-setting     세팅 안 돌림 (v3와 비교용)
       python -I -X utf8 tools/tune_sim.py --build speed    능력치 빌드 (money 돈벌이(기본) / speed 스피드 / relax 쉬엄쉬엄 /
                                                             enhance 강화 / none 안 찍음). 아래 "능력치 규칙"
       python -I -X utf8 tools/tune_sim.py --quick          세팅 없음·v4 비교 줄을 안 돌림 (3배 빠름)
       python -I -X utf8 tools/tune_sim.py --rush-accept 0.5   급송 전화를 받는 비율 (기본 0.5)
       python -I -X utf8 tools/tune_sim.py --save 0.5       창업 전 강화 몫 돈 중 창업 자금으로 모으는 비율 (기본 0.5, 0 = 창업 안 함)
       python -I -X utf8 tools/tune_sim.py --table          단계별 출력·한 바퀴·시간당 수입·강화 비용 표 (세팅·능력치 없음)
                                                             + 능력치 하나만 최대일 때 시간당 수입 (+10, +18)
                                                             + v7a: 게임 테스트(test_company) 대조 값, 트럭 3대 +25·전부 최대 매출,
                                                               정비비 감소 한 줄의 가치
                                                             + v7-bal: 옵션 한 줄의 가치(동네·시내), 보험 기대값, 마술사, 급송,
                                                               시내 한 바퀴·상하차 효과·보조 트럭 본전
                                                             + v7b: 장거리 ÷ 시내 시간당 (단가 배수·세팅별), 터보 장거리 속도 한 줄의 가치
       python -I -X utf8 tools/tune_sim.py --no-events      v9 주간 방문을 전부 놓치는 유저 (--no-hold: 방문 날까지 돈을 안 모음, 비교용)
       python -I -X utf8 tools/tune_sim.py --minigames      v11 C7 미니게임을 매번 다 (가장 잘) 하는 유저 (아래 "미니게임 규칙")
       python -I -X utf8 tools/tune_sim.py --persona all --players 300   v11 C14 페르소나 v2 표만 (a~d, e = 처음 2시간·첫 주. PERSONAS, 판정 = A)
       python -I -X utf8 tools/tune_sim.py --first3h        v8a 첫 3시간(켜 둔 시간) "새로운 것"(퀘스트·업그레이드·업적) 표만
                                                             (1분마다 살펴봄, 최대 300명. 판정 시뮬과 같은 유저 규칙)
       (옵션: --players 1000  --seed 7)
       -X utf8: 막대그래프 글자(█) 때문에 cp949 콘솔에서 필요
판정 (v11 C9, 밸런스 틀 보고 6번): 가볍게 유저(하루 2.5시간) 켜 둔 시간 중앙값 창업 8~12 / 주택가 1위 35~45 / 도시 1위 70~80시간,
  도시 1위 하위·상위 10%가 중앙의 −40% ~ +30% 안 ("장 판정" 줄). "30일" 지금 단계는 참고 줄. 최고 도달 단계는 참고만.
  함께 보는 줄 (판정 아님): 열심히 유저 도시 1위 날 ≤ 가볍게 날 × 0.75, 장 안 살 게 없는 구간 (2장 120분·3장 60분 안).
  장 모델 (Company v11 C9·C34): 1장 시골 1위 → 창업 = 2장 주택가 → 그 장 1위 = 바로 [도시 진출] 3장 도시 (세금·노선·라이벌·보조 트럭 수가 장마다).
    v11 C34: 시골도 라이벌 (처음 켠 주부터 자람), 창업은 시골 1위를 한 적 있어야 (Company.found_lock)
v4 숫자 비교: 같은 유저를 꺼둔 동안 V4_OFFLINE(8시간 × 50%) 고정, 창고·야간팀·퀘스트 없이(= v4 게임) 돌린 결과.

플레이어 가정 (시뮬 전용. 게임 숫자 아님):
  - 하루 HOURS시간 켜 둠, 나머지(24 − HOURS)는 꺼 둠 → 다음 날 켤 때 꺼둔 동안 돈·스페어·배송 수를 받는다
    (게임 Trip.apply_offline과 같음: min(꺼둔 시간, 창고 시간) × 야간팀 비율, 스페어는 소수 나머지를 이어 감.
     3분 미만 무시는 하루에 한 번 길게 꺼 두는 이 시뮬에서는 --hours 24 근처가 아니면 영향 없음.
     꺼둔 동안 경험치는 노하우만큼. 만렙 시각은 그날 켜 둔 시간이 끝난 때로 잡음)
  - 켜 둔 동안 돈은 배송 1건마다 들어온다. 배송은 평균 한 바퀴 속도(N ÷ 평균 한 바퀴 초)로 고르게 나온다고 본다
    (게임은 바퀴 안에서 싣는 시간·집마다 시각이 다르고 오버부스트는 바퀴마다 굴림. 1시간 합계 차이는 2% 안쪽 = C1 테스트)
  - 강화 규칙 ("버는 족족 강화"):
      돈이 생기면 CHECK_HOURS(30분) 안에 화면을 보고, 누를 수 있는 동안 계속 강화를 누른다.
      살펴볼 때 순서: 퀘스트 확인 → 퀘스트가 시키는 사기 → 세팅 → 창고·야간팀 → 강화 (끝낸 퀘스트가 생기면 한 번 더)
      퍼질 수 있는 단계(+18~)인데 스페어가 0개면 그때 스페어를 1개 산다 (미리 쌓아 두지 않음). +30이면 그만.
  - 세팅 규칙 (하나):
      번 돈(켜 둔 동안 + 꺼둔 동안)의 SETTING_SHARE(20%)는 세팅 몫으로 따로 모으고, 나머지로 강화·스페어를 산다.
      세팅 몫이 돌리기 비용 이상이면 돌린다. 돌릴 부품 = 열린 부품 중 등급이 가장 낮은 것 (같으면 json 순서: 적재함 먼저).
      고르기: 등급이 올랐으면 새 것 (사람은 등급업을 거의 안 버림). 아니면 새 상태의 값 ≥ 예전 상태의 값이면 새 것.
        값 = 평균 시간당 수입 (이동 속도·적재량·기름값 절감·오버부스트가 다 들어감)
             × (1 + min(엔진 보호 합, 상한))  ← 퍼질 수 있는 단계(+18~)에서만. 엔진 보호 10% = 수입 10%로 친다
      (가진 돈의 몇 %를 그때그때 쓰는 규칙은 강화 비용이 큰 뒤에 켤 때마다 모은 돈을 깎아 먹어서 안 씀)
  - 창고·야간팀 규칙 (하나):
      살펴볼 때 강화보다 먼저, 다음 레벨 가격이 "지금 하루 수입(켜 둔 시간 + 꺼둔 동안, 지금 창고·야간팀 레벨)"의
      DEPOT_DAYS(1)배 이하이고 강화 몫 돈이 가격 이상이면 산다. 창고 → 야간팀 순서로, 살 수 있는 동안 계속.
      창고는 대리점 전 최고 레벨(warehouse_max_level_solo)까지만. 기다릴 시간 계산에도 넣는다(+30이어도 사러 옴)
  - 퀘스트: 게임은 매 프레임 Quest.check(한 번에 하나)라 사실상 바로 끝남 → 시뮬은 살펴볼 때·배송 뒤에 찬 것을 전부 끝낸다.
      보상 돈은 번 돈처럼 세팅 몫·강화 몫으로 나눈다.
      퀘스트가 시키는 사기 (사람은 다음 할 일을 보고 산다): 지금 차례 퀘스트가 사는 퀘스트(spares_bought = 스페어,
      warehouse / night = 창고·야간팀 다음 레벨)이고 강화 몫 돈이 가격 이상이면 강화보다 먼저 그것을 산다.
      기다릴 시간 계산에도 넣는다. 그 밖의 퀘스트(강화 단계·세팅 등급 등)는 일부러 하지 않는다
      (세팅 없음 유저는 first_setting에서 멈춘다)
  - 기사 레벨: 켜 둔 배송마다 xp_per_parcel, 강화 성공으로 star_milestones 이상에 처음 닿으면 보너스, 퀘스트 보상 경험치.
      만렙 시각은 그 구간 안에서 배송 시각으로 나눠 잡는다 (켜 둔 시간도 같이)
  - 능력치 규칙 (v5b, 지시서 "시뮬"): 레벨업으로 포인트를 받으면 바로 찍는다. 빌드마다 순서대로 최대까지
      (BUILDS: 주 능력치 → 협상 → 상하차. 스피드는 주 능력치가 상하차라 남는 9포인트를 친절에). 초기화는 안 함
  - v6b 달력: 1일째 = 월요일. 한 주 = 월~일 (주간 목표 진행 0, 그 주 방문 NPC 새로 굴림)
  - 급송 규칙: 켜 둔 동안 평균값으로 센다. 벨 간격 평균 (min + max) ÷ 2분, 받는 비율 RUSH_ACCEPT, 받으면 다음 rush.parcels건
      단가 × rush.pay_mult (그동안 벨 시계가 안 가서 한 주기 = 평균 간격 + 받은 비율 × 급송 건수 ÷ 시간당 배송). 꺼둔 동안은 없음
  - 주간 목표: 켜 둔·꺼둔 배송을 다 셈, 처음 닿으면 돈(floor(모든 트럭 시간당 내 돈 × reward_hours), 번 돈처럼 세팅 몫·강화 몫으로)
      + 경험치 (몇 주차 무슨 요일에 채웠나 기록)
  - v9 주간 방문 규칙 (Visitor.tick): +10 첫 달성에 열림. 주(월요일)가 바뀌면 그 주 NPC를 굴림 (처음은 명장, 그 뒤 쿨타임이 아닌 NPC 중 visitors.weights 무게 비율, v9b).
      가상 유저는 매일 켜서 전화를 받자마자 MASTER_DAY(토)를 고름 (이미 지났으면 오늘). 그날 켜 둔 동안 효과 (명장 보너스·보험사 수리·마술사).
      돈 모으기(--no-hold면 안 함): 고른 날 전까지 명장 → 강화, 마술사 → 세팅 돌리기를 안 하고 모아 둠 (보험사는 안 모음).
      --no-events = 전화를 안 받음 → 매주 놓침(no_call), 효과 없음 (쿨타임은 그대로 셈). 급송·주간 목표는 그대로
      보험사 날은 퍼지면 돈이 되면 늘 수리 (v11 C54). 고급 스페어는 늘 켜 둠
  - 퍼진 뒤 회복 비용: 퍼진 순간부터 원래 단계로 다시 올라갈 때까지 (내 트럭) 강화·스페어에 쓴 돈을
    "원래 단계에서의 하루 수입(켜 둔 시간 + 꺼둔 동안)"으로 나눈 값. 퍼질 때 쓴 스페어 1개와 세팅 돈, 보조 트럭에 쓴 돈은 안 셈
  - v7a 창업 규칙 (v11 C34): 시골 1위를 한 뒤부터 강화 몫 돈(번 돈 − 세팅 몫)의 SAVE_SHARE(--save)를 창업 자금으로 따로 모은다
      (1위 전에는 창업을 못 해서 안 모음). 자금 + 강화 몫 돈이 agency_price 이상이면 살펴볼 때 창업 (자금부터 씀), 남은 자금은 강화 몫으로
  - v7a 보조 트럭 규칙: 대리점이면 살펴볼 때 강화보다 먼저, 강화 몫 돈이 다음 보조 트럭 값 이상이면 산다 (+0, 세팅 없음)
  - v7a 강화 규칙 (트럭 여러 대): 누를 때마다 단계가 가장 낮은 트럭을 누른다 (같으면 내 트럭 먼저) = 돈을 트럭끼리 나눠 강화.
      스페어는 함께 씀. 명장 보너스·보험은 누르는 트럭 단계로. 판정("30일 지금 단계")은 내 트럭
  - v7a 세팅 규칙 (트럭 여러 대): 열린 (트럭, 부품) 중 등급이 가장 낮은 것 (같으면 트럭 번호 → json 부품 순서). 타이어는 대리점부터
  - v7a 보조 트럭 배송: 켜 둔 동안은 트럭마다 배송 수를 세고(소수 이어 감) 직원 몫·세금 뗀 평균 돈. 스페어 드랍은 평균값을
      spare_drop_carry에 더함 (꺼둔 동안처럼, 다음 꺼둔 동안에 정수로). 경험치 0. 본전 = 산 뒤 켜 둔 동안 번 내 돈이 값에 닿은 켜 둔 시간
  - v7a 순위: 매일 켜 둔 시간이 끝날 때 모든 트럭 시간당 매출(번 돈, 급송 뺌)을 라이벌과 비교. 같거나 넘으면 그 라이벌 위
      (v9b: 라이벌 값 = rivals × 성장 배수 × (1 + 오르락내리락). 주 번호 = SIM_WEEK0 + 0일부터 주. 1위 = 그날 가장 큰 라이벌 이상)
  - v9b 보조 트럭 안 사는 유저 (--no-helpers): 보조 트럭 규칙만 끔 (그 돈으로 본차 강화·세팅)
  - v7b 노선 규칙: 살펴볼 때마다 장거리를 갈 수 있는 트럭은 시내·장거리 중 시간당 번 돈(Trip.route_income)이 큰 쪽으로 바꿈.
      게임은 다음 바퀴부터지만 시뮬은 평균이라 바로 (한 바퀴 차이). 세팅 고르기 값도 갈 수 있는 노선 중 큰 쪽
  - v7b 기업 계약: 살펴볼 때·켜 둔 구간 끝·꺼둔 동안 경험치 뒤에 평판을 봄 (게임은 프레임마다). 계약 돈도 번 돈처럼 세팅 몫·강화 몫으로
  - v7b 장거리 첫 바퀴 퀘스트: 장거리 트럭이 켜 둔 동안 달리면 끝 (게임은 장거리로 바퀴를 출발할 때)
  - v8a 업그레이드 규칙: 개인 기사인 동안 살펴볼 때 창고·야간팀 다음, 강화보다 먼저. 남은 업그레이드 중 본전(값 ÷ 사면 내 트럭
      시간당 느는 돈, 켜 둔 시간)이 가장 짧은 것을, 값 ≤ 하루 수입 × DEPOT_DAYS이고 강화 몫 돈이 값 이상이면 산다 (살 수 있는 동안 계속).
      기다릴 시간 계산에도 넣는다. 산 순간 본전을 기록 (시트 목표 10~30분)
  - v8a 랩핑 규칙: 구매용을 json 순서로, 값 ≤ 하루 내 돈 × WRAP_DAYS(0.5)이고 강화 몫 돈이 값 이상이면 산다 (업그레이드 다음, 강화보다 먼저)
  - v8a 업적: 살펴볼 때·켜 둔 구간 끝에 확인 (게임은 화면이 프레임마다). 최고 단계 = 어느 트럭이든 강화로 닿은 단계,
      명장 방문 = 방문일마다 1 (가상 유저는 매일 켬), 잡옵 도감 = 돌린 결과에 나온 (잡옵, 등급) 칸 (고르기 전)
  - v8a 첫 3시간 표 (--first3h): 같은 유저 규칙인데 FIRST_STEP(1분)마다 살펴보고 배송도 1분 구간으로 셈 (때를 1분까지 맞춤).
      새로운 것 = 퀘스트 완료 + 업그레이드 구매 + 업적 달성. 가볍게 유저는 1일째 2.5시간 + 2일째 앞 30분 (그사이 꺼둔 동안 수입)
  - v11 C7 미니게임 규칙 (--minigames만. 기본 유저는 안 함 = 게임에서 안 해도 손해 없음):
      짐 싣기: 쿨타임(켜 둔 시간)이 끝나자마자 판을 다 채움 → 내 트럭 다음 minigame.load.laps 바퀴 적재량 + 단계표 최대.
        평균으로 켜 둔 동안 내 트럭 배송 × (1 + min(laps × 평균 한 바퀴 초 ÷ 쿨타임, 1) × 최대 보너스).
        버프 바퀴에 집이 늘어 바퀴가 길어지는 것은 안 셈 (조금 후하게 = 판정에 보수적)
      지름길: 받은 급송마다 최단 → 급송 1건 단가 × rush.pay_mult × 단계표 최대 배수 (받는 비율은 --rush-accept 그대로)
      복권: 부품상 방문마다 한 장 (상 확률대로 굴림). 돈 = 그때 모든 트럭 시간당 내 돈 × 분 ÷ 60 (번 돈처럼 세팅 몫·강화 몫으로), 스페어 = 보통 스페어
"""
import argparse
import bisect
import copy
import json
import math
import os
import random
import statistics as st

BALANCE_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data", "balance.json")

# ---------- 시뮬 전용 가정 ----------
PLAYER_TYPES = [("가볍게", 2.5), ("열심히", 8.0)]   # 기획서 16.7 판정 기준 유저
TARGETS = {2.5: 18, 8.0: 20}                         # 기획서 "경제 목표" (30일째 지금 단계 중앙값)
CHECK_HOURS = 0.5         # 켜 둔 동안 몇 시간마다 살펴보나
SETTING_SHARE = 0.2       # 번 돈 중 세팅 몫
DEPOT_DAYS = 1.0          # 창고·야간팀: 가격이 하루 수입의 몇 배 이하면 사나
V4_OFFLINE = (8.0, 0.5)   # v4 숫자 비교용: 꺼둔 동안 시간·비율 (v4 balance.json offline.cap_hours, rate)
HELPER_XP_MULT = None     # v11 C56 덧 숫자 안 비교: 보조 기사 경험치 배수를 이것으로 (None = json driver.helper_xp_mult, v11 C58). --helper-xp-mult
WANDER = None             # v11 C58 덧 2 "헤매는 유저" (--wander 몫): 번 돈의 이 몫을 큐브에 (세팅 몫 20% 대신), 살펴볼 때 강화를 보조 트럭보다 먼저
FUSION_ON = True   # v11 C65 False = json fusion 을 안 읽음 (합성 전과 비교: --no-fusion)
                          # (페르소나 C·E의 cheap 순서), 보조 기사 포인트는 도시 뒤 하루 한 번만·받은 것의 절반까지 찍음 [초안]. None = 효율 유저
HELPER_XPP = None         # v11 C56 덧 숫자 안 비교: 보조 기사 배송 1건 경험치를 이 값 하나로 (None = 게임: 내 트럭과 같은 규칙). --helper-xpp
SIM_DAYS = 90             # 판정은 30일. 그 뒤는 참고 + 후반 퍼짐 회복 비용용
SNAP_DAYS = [1, 3, 7, 14, 30, 60, 90]
JUDGE_DAY = 30            # v11 C9부터 참고 줄 (판정은 아래 장 판정)
# v11 C9 장 줄 (이름, 장, 최소, 최대). v11 C14부터 판정은 페르소나 A (PERSONAS "a", JUDGE_PERSONA = 같은 칸) — 하루 JUDGE_HOURS시간 유저는 참고 줄
# v11 C34 (사용자 2026-11-27 "시골 18h / 주택가 28h / 도시 34h"): A 켜 둔 시간 누적 18 / 46 / 80h. 창업 = 시골 1위 + 창업 값
# v11 C53 (사용자 2026-11-30): 도시 1위 = 시즌 1 엔딩 60~80h (전 76~84h), 주택가 1위 40~49h [초안] (전 43~49h). 게임 숫자는 그대로
# v11 C60 (사용자 2026-12-01): 시즌 1 엔딩 50~80h (보조 기사 C56·라이벌 C58 덧 뒤 효율 유저가 빨라짐 허용). 게임 숫자는 그대로
CHAPTER_JUDGE = [("창업 (1장 끝 = 시골 1위 뒤)", 1, 16.0, 20.0), ("주택가 1위 (2장 끝)", 2, 40.0, 49.0), ("도시 1위 (3장 끝 = 시즌 1 엔딩)", 3, 50.0, 80.0)]
JUDGE_HOURS = 2.5
END_SPREAD = (-0.40, 0.30)       # 마지막 장 끝 10% ~ 90%가 중앙값의 이 비율 안
WAIT_LIMIT_MIN = {2: 120, 3: 60} # 함께 보는 줄: 장 안 "다음 살 것까지" 가장 긴 것 (10분 넘는 것만) 중앙값이 이 분 안
HARD_DAY_RATIO = 0.75            # 함께 보는 줄: 열심히 유저 마지막 장 끝 날 ≤ 가볍게 유저 날 × 이것
CHAPTER_END_DAYS = {}            # 하루 켜 둔 시간 → 마지막 장 끝 날 중앙값 (main이 가볍게·열심히를 비교)
GRADE_DAYS = [30, 90]     # 부품별 등급 분포를 찍는 날
DEPOT_KINDS = [("warehouse", "창고"), ("night", "야간팀")]   # 사는 순서
TABLE_STARS = [0, 10, 18, 30]   # C1 테스트 ①/⑫가 찍는 단계
GRADE_NAMES = ["순정", "스트리트", "스포츠", "레이싱", "프로토타입"]   # 출력용 (게임 글자는 번역 파일)
EFFECTS = ["speed", "cargo", "fuel_cut", "maint_cut", "engine_guard", "overboost"]
ABILITY_STARS = [10, 18]   # 능력치 효과 표 기준 단계 (지시서 v5b "시뮬" ①)
ABILITY_NAMES = {"unload": "상하차", "kind": "친절", "nego": "협상", "knowhow": "노하우", "mech": "정비 지식"}   # 출력용
## 능력치 빌드 (지시서 v5b "예시 빌드"): 이름, 포인트를 찍는 순서 (앞 능력치가 최대가 되면 다음)
BUILDS = {
    "money": ("돈벌이", ["kind", "nego", "unload"]),
    "speed": ("스피드", ["unload", "nego", "kind"]),
    "relax": ("쉬엄쉬엄", ["knowhow", "nego", "unload"]),
    "enhance": ("강화", ["mech", "nego", "unload"]),
    "none": ("능력치 없음", []),
}
DEFAULT_BUILD = "money"
## v7-bal 보험 유저 두 가지 (지시서 "시뮬" 3)
STYLES = {"normal": "보험사 날 퍼지면 돈 되면 수리 (v11 C54)"}
DEFAULT_STYLE = "normal"
VISITOR_IDS = ["master", "magician", "insurer", "dealer"]   # Visitor.IDS (그 주에 올 수 있는 사람 중 visitors.weights 무게 비율)
COOLDOWN_IDS = ["master", "magician"]                       # Visitor.COOLDOWN_IDS (뽑히면 그 주 + 3~4주째까지 안 뽑힘)
SIM_WEEK0 = 2920          # v9b: 1일째의 주 번호 (Master.week_index, 2025-12 무렵). 라이벌 오르락내리락 값이 주 번호로 정해져서
MASTER_DAY = 5            # 가상 유저가 전화를 받으면 고르는 요일 (0 = 월 … 5 = 토. 이미 지났으면 오늘)
RUSH_ACCEPT = 0.5         # 급송 전화를 받는 비율 (지시서 기본 50%)
SAVE_SHARE = 1.0          # v7a 창업 전: 강화 몫 돈 중 창업 자금으로 모으는 비율 (--save. 0 = 창업 안 함). v11 C34: 시골 1위 뒤에만 모음 → 창업이 먼저 (다 모음, 전 0.5)
WEEK_DAYS = [7 * w for w in range(1, SIM_DAYS // 7 + 1)]   # 주차별 매출 출력용
WRAP_DAYS = 0.5           # v8a 구매용 랩핑: 값이 하루 내 돈의 몇 배 이하면 사나 ("살 만한 값". 외형이라 창고·야간팀(1배)보다 낮게)
UP_NAMES = {"zone": "배송 구역", "sort": "분류 속도", "box": "기본 적재함"}   # 출력용
FIRST_HOURS = 3.0         # v8a "첫 3시간"(켜 둔 시간) 표
FIRST_STEP = 1.0 / 60.0   # 첫 3시간 표: 1분마다 살펴봄·배송 (새 유저는 화면을 자주 봄. 판정 시뮬은 CHECK_HOURS)
FIRST_GAP = 20.0          # 첫 3시간: "새로운 것" 사이 빈 구간 목표 (분 이하)


def rival_wobble(lo, hi, week, k):
    """Company._wobble (v9b): 주 week 라이벌 k의 오르락내리락 (부호 있는 비율). 31비트 정수 섞기 두 번 = 게임과 같은 정수 식"""
    x = (week * 31 + k) % 2147483648
    for _ in range(2):
        x = (x * 1103515245 + 12345) % 2147483648
        x ^= x >> 16
    u = x / 2147483648.0
    size = lo + (hi - lo) * math.fmod(u * 2.0, 1.0)
    return -size if u < 0.5 else size


def roundi(x):
    """Godot roundi와 같게 (0.5는 0에서 먼 쪽으로)"""
    if x < 0:
        return -roundi(-x)
    f = math.floor(x)
    return int(f) + (1 if x - f >= 0.5 else 0)


class Bal:
    """balance.json + 게임 계산식 (trip.gd, economy.gd, enhance.gd, setting.gd).
    tot = 세팅 옵션 합 { 옵션 id: 합 } (Setting.total). 세팅 없음 = {}"""

    def __init__(self, path):
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
        self.version = d.get("version", "?")
        trip, eng, off, st_ = d["trip"], d["engine"], d["offline"], d["setting"]
        self.unit_price = int(trip["unit_price"])
        self.base_cargo = int(trip["base_cargo"])
        self.road = float(trip["road_length"])
        self.load = float(trip["load_seconds"])
        self.stop = float(trip["stop_seconds"])
        self.fuel_rate = float(trip["fuel_rate"])
        self.maint_rate = float(trip["maint_rate"])
        self.tip_base = float(trip["tip_base_chance"])
        self.tip_rate = float(trip["tip_rate"])
        self.unload_zero_at = float(trip["unload_zero_at"])   # v11 C14 상하차 줄임 합이 이 이상이면 싣기·정차 0초
        self.power_on_unload = float(trip.get("power_on_unload", 0.0))   # v11 C44 싣기·정차 × (처음 출력 ÷ 출력)^이것 (0 = 옛 규칙)
        # --- v6b: 대형·VIP, 급송, 주간 목표, 명장 ---
        sp = d["special"]
        self.special = {k: (int(sp[k]["unlock_star"]), float(sp[k]["pay_mult"]), float(sp[k]["share"])) for k in ("large", "vip")}
        ru = d["rush"]
        self.rush_min, self.rush_max = float(ru["min_minutes"]), float(ru["max_minutes"])
        bx = d.get("box")   # v11 C18 택배 보관함 (Player._boxes). 종류마다 상자 1개의 기대 내용
        self.box = None
        if bx:
            def ev(items):
                w = sum(float(it["weight"]) for it in items)
                out = {"money": 0.0, "junk": 0.0, "junk_minutes": 0.0, "ticket": 0.0, "spare": 0.0, "master_call": 0.0}
                for it in items:
                    q = float(it["weight"]) / w
                    t = it["type"]
                    mid = lambda key: (float(it[key][0]) + float(it[key][1])) / 2.0
                    if t in ("money", "wrap"):   # 상자 랩핑은 아직 없음 (box.wraps 비었으면 돈)
                        out["money"] += q * mid("minutes") if (t == "money" or not bx["wraps"]) else 0.0
                    elif t == "junk":
                        out["junk"] += q
                        out["junk_minutes"] = mid("minutes")
                    else:
                        out[t] += q * mid("amount")
                return out
            ps = bx.get("per_stop")   # v11 C18b 집마다 드롭률 (json에 있으면 STOP_BOX 모양으로: 장 id → 그 장 노선 id). 없으면 None (per_hour)
            stop = {"p": {ch["route"]: float(ps[ch["id"]]) for ch in d["company"]["chapters"]}, "w": {k: float(v) for k, v in ps["weights"].items()},
                    "off": float(bx["offline_rate"])} if ps else None
            bk = bx.get("book")   # v11 C22 택배 도감 (steps, 앞 단계마다 상자 +, 맥스마다 황금 +). 없으면 None (옛 규칙: 처음만 도감, 나머지 돈)
            self.box = {"first": bx["first"], "cap": int(bx["cap"]), "junk_n": len(bx["junk"]), "stop": stop,
                        "book": (list(bk["steps"]), float(bk["drop_per_step"]), float(bk["gold_per_max"])) if bk else None,
                        "kinds": {k: (float(v["per_hour"]), ev(v["items"])) for k, v in bx["kinds"].items()},
                        "lost": (float(bx["lost"]["per_hour"]), float(bx["lost"]["return_minutes"]), int(bx["lost"]["return_xp"]))}
        fu = d.get("fusion")   # v11 C65 부품 합성 (Player._gear). 없으면 None = 합성 없음
        self.fusion = None if not fu or not FUSION_ON else {
            "parts": {p: (v["stat"], [float(x) for x in v["values"]]) for p, v in fu["parts"].items()},
            "steps": [(int(n), float(m) / 60.0) for n, m in fu["drop_steps"]],   # (떨어진 수 이상, 켜 둔 시간 h) C65 덧
            "grades": {k: [float(x) for x in c] for k, c in fu["grade_chances"].items()},
            "n": int(fu["fuse_n"]), "share": float(fu["wanted_share"]), "sell": [float(x) for x in fu["sell_minutes"]],
            "gift": fu["gift"]}
        lj = d["long_job"]   # v11 C15 장거리 의뢰 (페르소나만 씀: PersonaPlayer._long_job)
        self.long_every = (float(lj["every_hours"][0]), float(lj["every_hours"][1]))
        # v11 C50 맵 (id, 운행 시간 후보 [시간], 배수). 맵은 셔플 백 (LongJob._pick), 시간은 후보 중 고르게
        self.long_jobs = [(j["id"], [int(h) for h in j["hours"]], float(j["mult"])) for j in lj["jobs"]]
        self.rush_parcels, self.rush_mult = int(ru["parcels"]), float(ru["pay_mult"])
        wk = d["weekly"]
        self.weekly_target, self.weekly_xp, self.weekly_hours = int(wk["target_parcels"]), int(wk["xp"]), float(wk["reward_hours"])
        ms = d["master"]
        self.master_unlock = int(ms["unlock_star"])
        self.bonuses = {k: float(v) for k, v in ms["bonuses"].items()}
        # --- v7-bal: 특별 NPC, 노선 ---
        vi = d["visitors"]
        self.cooldown_weeks = (int(vi["cooldown_weeks"][0]), int(vi["cooldown_weeks"][1]))   # v9 주간 방문: 명장·마술사 쿨타임
        self.visitor_weights = {k: float(vi["weights"][k]) for k in VISITOR_IDS}          # v9b 뽑힐 무게
        self.repair_mult = float(vi["insurer"]["repair_mult"])          # v11 C54 보험사 수리비
        self.repair_cap_share = float(vi["insurer"]["repair_cap_share"])
        self.magician_mult = float(vi["magician"]["up_mult"])
        self.dealer_spares = int(vi["dealer"]["premium_spares"])
        self.premium_drop_to = int(vi["dealer"]["premium_drop_to"])
        mg = d["minigame"]   # v11 C7 (--minigames 유저만 씀)
        self.mini_cooldown = float(mg["load"]["cooldown_minutes"]) * 60.0
        self.mini_laps = int(mg["load"]["laps"])
        self.mini_bonus = max([float(t["bonus"]) for t in mg["load"]["tiers"]], default=0.0)
        self.mini_route = max([float(t["mult"]) for t in mg["route"]["tiers"]], default=1.0)
        self.mini_prizes = [(p["kind"], float(p.get("minutes", 0.0)), int(p.get("count", 0)), float(p["chance"]))
                            for p in mg["scratch"]["prizes"]]
        self.routes = {k: {kk: (v if isinstance(v, dict) else float(v)) for kk, v in rt.items()} for k, rt in d["routes"].items()}
        # --- v8a 물류센터 업그레이드 (upgrade.gd: 묶음이 없으면 꺼짐), 랩핑, 업적 ---
        self.upgrades = {k: (float(v["per_level"]), [int(x) for x in v["prices"]]) for k, v in d.get("depot_upgrades", {}).items()}
        self.up = {"zone": 0.0, "sort": 0.0, "box": 0.0}   # 지금 효과 (Upgrade.value). Player가 노선 사본마다 자기 값으로 바꿈
        self.wraps = [dict(w) for w in d.get("wraps", [])]
        self.achievements = [dict(a) for a in d.get("achievements", [])]
        self.route = "raw"
        self.stops_mult = 1.0
        self.boxes_per_stop = 1   # v9b 한 곳에서 내리는 상자 수 (장거리 5)
        self.stop_time_mult = 1.0 # v9b 한 곳 정차 배수 (장거리 2)
        self.route_xp = None      # 노선 xp_per_parcel (장거리. 없으면 동네·시내 규칙)
        self.incidents = []       # v9c 노선 돌발 상황 [(확률, 초)] (장거리. json 그대로인 Bal은 없음)
        self.long_unlock = int(self.routes["long"].get("unlock_star", 0))   # Trip.can_long: 그 트럭 이 단계 (v11 C34b 시골도)
        # --- v7b 기업 계약 ---
        self.contract_rep = [int(x) for x in d["contracts"]["reputation"]]
        self.contract_share = [float(x) for x in d["contracts"]["sales_share"]]
        # --- abilities (기사 능력치 v5b): id → (per_point, max_points), json 순서 ---
        self.abilities = {k: (float(v["per_point"]), int(v["max_points"])) for k, v in d["abilities"].items()}
        self.max_star = int(eng["max_star"])
        self.base_power = int(eng["base_power"])
        self.power_gain = [int(g) for g in eng["power_gain"]]
        self.success = [float(x) for x in eng["success"]]
        self.destroy = [float(x) for x in eng["destroy"]]
        self.drop_to = int(eng["broken_drop_to"])
        self.cost = [int(x) for x in eng["cost"]]   # v11 C5: 단계별 1회 비용 표 (Economy.base_enhance_cost)
        self.spare_price = int(eng["spare_price"])
        self.spare_chance = float(eng["spare_drop_chance"])
        # v11 C38 엔진 구간 보너스 (Tier): [(구간 단계, { 덤 칸: 값 })], json engine.tiers 없으면 [] = 덤 0
        self.tiers = [(int(t["star"]), {k: float(v) for k, v in t.items() if k != "star"}) for t in eng.get("tiers", [])]
        self.ignore_under = float(off["ignore_under_seconds"])
        # --- depot (창고 확장·야간 배송팀). [레벨-1] ---
        dep = d["depot"]
        self.depot_values = {"warehouse": [float(x) for x in dep["warehouse_hours"]],
                             "night": [float(x) for x in dep["night_rates"]]}
        self.depot_prices = {"warehouse": [int(x) for x in dep["warehouse_prices"]],
                             "night": [int(x) for x in dep["night_prices"]]}
        self.depot_buyable = {"warehouse": min(int(dep["warehouse_max_level_solo"]), len(self.depot_values["warehouse"])),
                              "night": len(self.depot_values["night"])}
        self.depot_top = {k: len(v) for k, v in self.depot_values.items()}   # 대리점이면 여기까지 (Depot.buyable_level)
        # --- company (v7a). 단계 0 개인 기사, 1 대리점 ---
        co = d["company"]
        self.stages = list(co["stages"])
        self.tax_rates = [float(x) for x in co["tax_rates"]]
        self.agency_price = int(co["agency_price"])
        self.staff_share = float(co["staff_share"])
        self.helper_prices = [int(x) for x in co["helper_prices"]]
        self.city_xp = int(co["city_xp_per_parcel"])
        # v11 C9 장 (Company.chapter): [k] = k+1장. stage = 회사 단계 번호 (= k), route = 그 장 기본 노선, helpers = 그 장까지 살 수 있는 보조 트럭 수,
        # rivals = 그 장 라이벌 (다 자란 값, 오름차순. 1장 시골도 v11 C34)
        self.chapters = [{"id": c["id"], "stage": self.stages.index(c["stage"]), "route": c["route"], "helpers": int(c.get("helpers", 0)),
                          "rivals": [float(x) for x in c.get("rivals", [])]} for c in co["chapters"]]
        self.rivals = self.chapters[-1]["rivals"]   # 마지막 장 라이벌 (옛 표·곱셈 폭주 점검용)
        self.rival_growth = float(co.get("rival_growth", 0.0))   # v9: 창업한 주부터 매주 × (1 + 이것) (Company.rival_sales)
        self.rival_weeks = int(co.get("rival_growth_weeks", 0))  # v9 C4: 이 주 수만큼 자라고 json 값(다 자란 값)에서 멈춤
        self.rank_reward_hours = float(co.get("rank_reward_hours", 0.0))       # v11 C35 순위 보상 (Company.rank_reward, 없으면 0)
        self.rank_reward_top_hours = float(co.get("rank_reward_top_hours", 0.0))
        self.rival_wobble = [float(x) for x in co.get("rival_wobble", [0.0, 0.0])]   # v9b: 다 자란 뒤 매주 ± 이 사이
        # --- driver (기사 레벨) ---
        drv = d["driver"]
        self.max_level = int(drv["max_level"])
        self.xp_per_parcel = int(drv["xp_per_parcel"])
        self.points_per_level = int(drv["points_per_level"])          # 레벨업마다 능력치 포인트 (Driver.add_xp)
        self.bonus_points = int(drv["bonus_points_every_10"])         # 오른 레벨이 10의 배수면 더
        self.milestones = [int(x) for x in drv["star_milestones"]]
        self.milestone_xp = int(drv["star_milestone_xp"])
        self.helper_xp_mult = float(drv.get("helper_xp_mult", 1.0))   # v11 C58 보조 기사 경험치 = 내 기사 경험치 × 이것 (Driver.add_xp i > 0)
        # xp_need[레벨] = 그 레벨에서 다음 레벨까지 (Driver.xp_need). 만렙은 0
        self.xp_need = [0] + [roundi(float(drv["base_xp"]) * L ** float(drv["exponent"])) for L in range(1, self.max_level)] + [0]
        self.xp_to_max = [0] * (self.max_level + 1)   # [레벨] = 그 레벨 0에서 만렙까지
        for L in range(self.max_level - 1, 0, -1):
            self.xp_to_max[L] = self.xp_to_max[L + 1] + self.xp_need[L]
        self.quests = [dict(q) for q in d["quests"]]
        # --- setting ---
        self.lines_by_grade = [int(x) for x in st_["lines_by_grade"]]
        self.line_keep = float(st_.get("line_keep_chance", 1.0))   # v11 C11 둘째·셋째 줄이 부품 등급으로 나올 확률 (아니면 한 단계 아래)
        self.max_grade = len(self.lines_by_grade) - 1
        self.up_chance = [float(x) for x in st_["up_chance"]]
        self.ceiling = [int(x) for x in st_["ceiling"]]
        self.roll_cost = [int(x) for x in st_["roll_cost"]]
        self.fuel_cut_cap, self.maint_cut_cap = float(st_["fuel_cut_cap"]), float(st_["maint_cut_cap"])
        self.guard_cap = float(st_["engine_guard_cap"])
        self.ob_mult = float(st_["overboost_mult"])
        self.junk_share = float(st_["junk_share"])       # v11 C13 잡옵 = 짝 값 × 이것
        self.jackpot_mult = float(st_["jackpot_mult"])   # v11 C13 잭팟 배송 운임 배수
        self.bundle_mult = float(st_["bundle_mult"])     # v11 C51 묶음 배송 집 돈 배수
        self.options = {}
        for oid, o in st_["options"].items():
            values = [0.0] * len(self.lines_by_grade) if o["kind"] == "junk" else [float(v) for v in o["values"]]
            self.options[oid] = {"kind": o["kind"], "weight": float(o["weight"]), "values": values, "route": o.get("route", ""),
                                 "after": self.stages.index(o.get("after", "solo")),   # v9c 노선 꼬리표, 이 회사 단계부터 뜸
                                 "pair": o.get("pair", ""), "needs": o.get("needs", "")}   # v11 C13 잡옵 짝, 보관함 옵션
        for o in self.options.values():   # Balance: 잡옵 값 = 짝 값 × junk_share
            if o["kind"] == "junk":
                o["values"] = [v * self.junk_share for v in self.options[o["pair"]]["values"]]
        self.parts = list(st_["parts"].keys())   # json 순서
        self.unlock = {p: int(st_["parts"][p].get("unlock_star", 0)) for p in self.parts}
        self.unlock_stage = {p: self.stages.index(st_["parts"][p].get("unlock", "solo")) for p in self.parts}   # 타이어 = 1
        self.part_options = {p: list(st_["parts"][p]["options"]) for p in self.parts}
        self.part_weights = {p: dict(st_["parts"][p].get("weights", {})) for p in self.parts}   # v11 C14 그 부품만의 가중치
        # 옵션 뽑기표 (Setting.option_chances(…, s, specials)): (부품, 등급, 회사 단계, 특수 허용) → (누적 가중치, 옵션 id).
        # 단계 전에는 "after" 옵션이 빠짐 (v9c), "needs" 옵션(보관함)은 늘 빠짐, 특수 허용이 아니면 특수도 빠짐 (v11 C13)
        self.draw_table = {}
        for p in self.parts:
            for g in range(self.max_grade + 1):
                for stage in range(len(self.stages)):
                    for sp in (True, False):
                        cum, ids, s = [], [], 0.0
                        for op in self.part_options[p]:
                            o = self.options[op]
                            if (o["needs"] and not BOX_ON) or (o["kind"] == "special" and not sp):   # v11 C18 보관함 옵션도 뜸
                                continue
                            if stage >= o["after"] and (o["kind"] == "junk" or o["values"][g] != 0.0):
                                s += float(self.part_weights[p].get(op, o["weight"]))
                                cum.append(s)
                                ids.append(op)
                        self.draw_table[(p, g, stage, sp)] = (cum, ids, s)

    def routed(self, rid):
        """노선 rid 숫자로 바꾼 사본 (Trip._route): 단가 × price_mult, 도로 × road_mult, 싣는 시간·한 바퀴 싣는 수 × stops_mult,
        한 곳 상자 수 boxes_per_stop·정차 × stop_time_mult (v9b, json에 없으면 1).
        json에서 읽은 그대로인 Bal에서만 부름 (사본에서 또 부르면 두 번 곱해짐)"""
        assert self.route == "raw", "routed()는 json 그대로인 Bal에서만"
        c = copy.copy(self)
        rt = self.routes[rid]
        c.route = rid
        c.unit_price = self.unit_price * rt.get("price_mult", 1.0)   # 장거리는 칸 없음 (v11 C15: 시간당 = 주 노선)
        c.road = self.road * rt["road_mult"]
        c.load = self.load * rt["stops_mult"]
        c.stops_mult = rt["stops_mult"]
        c.boxes_per_stop = int(rt.get("boxes_per_stop", 1))
        c.stop_time_mult = rt.get("stop_time_mult", 1.0)
        c.route_xp = int(rt["xp_per_parcel"]) if "xp_per_parcel" in rt else None
        c.incidents = [(float(x["chance"]), float(x["seconds"])) for x in rt.get("incidents", {}).values()]
        c.up = dict(self.up)   # 업그레이드 효과는 사본(= 유저)마다 따로
        return c

    # --- Trip ---
    def power(self, star):
        return self.base_power + sum(self.power_gain[:star])

    def speed(self, star, tot):
        """Trip._speed_at: 출력 × (1 + 이동 속도)"""
        return self.power(star) * (1.0 + tot.get("speed", 0.0))

    def cargo(self, tot):
        """평균 한 바퀴 싣는 수 (Trip.cargo, 소수점 그대로) = (기본 적재량 + 기본 적재함 업그레이드) × (1 + 적재량 %) × 노선 stops_mult"""
        c = ((self.base_cargo + self.up["box"] + tot.get("tier_cargo", 0.0) + tot.get("tier_gcargo", 0.0)) * (1.0 + tot.get("cargo", 0.0))
             * self.stops_mult)   # v11 C38 구간 덤 적재, C65 적재함 부품 등급
        return float(round(c)) if abs(c - round(c)) < 1e-9 else c

    def stops(self, tot):
        """평균 서는 곳 (Trip._avg_stops): 실은 건수 floor / ceil(소수점 확률)마다 ceil(건수 ÷ boxes_per_stop)의 기대값.
        한 곳 1개면 평균 적재량 그대로 (v11 C51 연속 배송 지움: 건너뛰는 곳 없음)"""
        c = self.cargo(tot)
        if self.boxes_per_stop == 1:
            return c
        lo = math.floor(c)
        f = c - lo
        return (1.0 - f) * math.ceil(lo / self.boxes_per_stop) + f * math.ceil((lo + 1) / self.boxes_per_stop)

    @staticmethod
    def bundle_share(tot):
        """Trip.bundle_share (v11 C51): 묶음인 집 몫 = q / ((1 − q)(1 − c) + q), q = min(묶음 배송 합, 1), c = min(연쇄 묶음 합, 1). 모든 노선"""
        q = min(tot.get("bundle", 0.0), 1.0)
        if q <= 0.0:
            return 0.0
        c = min(tot.get("bundle_chain", 0.0), 1.0)
        return q / ((1.0 - q) * (1.0 - c) + q)

    def avg_delay(self, tot):
        """Trip._avg_delay (v9c): 돌발 상황마다 확률 × 초의 합 (장거리 사본만. v11 C13 휴게소 패스 지움)"""
        return sum(c * sec for c, sec in self.incidents)

    # --- 능력치 (Trip._ability: 트럭 0만. 시뮬은 트럭 1대). ab = { id: 효과 값 } 또는 None ---
    def ab_values(self, points):
        """Ability.value: { id: 포인트 × per_point }"""
        return {k: p * self.abilities[k][0] for k, p in points.items()}

    def unit(self, ab=None, mult=1.0, tot=None):
        """Trip._unit × 배수: round(round(단가(× 노선 price_mult) × (1 + 노선 운임) × (1 + 협상) × (1 + 배송 구역)) × mult)
        (대형·VIP·급송 배수. 보통 1). 노선 운임(v9c) = tot["<노선>_fare"] (주택가 city_fare, 도시 downtown_fare: v11 C13, 동네·장거리 0)
        + 전체 운임 fare_all (v11 C13)"""
        fare = (tot or {}).get(self.route + "_fare", 0.0) + (tot or {}).get("fare_all", 0.0)
        return roundi(roundi(self.unit_price * (1.0 + fare) * (1.0 + (ab or {}).get("nego", 0.0)) * (1.0 + self.up["zone"])
                             * (1.0 + (tot or {}).get("tier_income", 0.0)) * (1.0 + (tot or {}).get("tier_gfare", 0.0))) * mult)   # v11 C38 구간 덤 수익, C65 ECU 부품 등급 (Trip._unit)

    def unload_cut(self, tot, ab=None):
        """Trip.unload_cut (v11 C14): 능력치 상하차 + 큐브 상하차 속도 합(잡옵 방향제 포함) 0~1"""
        return min(1.0, max(0.0, (ab or {}).get("unload", 0.0) + tot.get("unload_speed", 0.0)))

    def unload_left(self, tot, ab=None):
        """Trip.unload_left (v11 C14): 줄임 합 ≥ unload_zero_at이면 0 (싣기·정차 0초), 아니면 1 − 합"""
        c = self.unload_cut(tot, ab)
        return 0.0 if c >= self.unload_zero_at - 1e-9 else 1.0 - c

    def stop_seconds(self, ab=None, tot=None):
        """Trip._stop: 한 곳 정차 × 노선 stop_time_mult (v9b) × 상하차 남는 몫"""
        return self.stop * self.stop_time_mult * self.unload_left(tot or {}, ab)

    def tip_chance(self, ab=None, tot=None):
        """Trip.tip_chance: 기본 + 친절 + 큐브 팁 확률 (v11 C13)"""
        return min(1.0, self.tip_base + (ab or {}).get("kind", 0.0) + (tot or {}).get("tip_chance", 0.0))

    def tip_pay(self, ab=None, mult=1.0, tot=None):
        return roundi(self.unit(ab, mult, tot) * self.tip_rate * (1.0 + (tot or {}).get("tier_gtip", 0.0)))   # v11 C65 사이드 스텝 부품 등급

    def drop_chance(self, ab=None):
        """Trip.spare_chance: 드랍 × (1 + 정비 지식)"""
        return self.spare_chance * (1.0 + (ab or {}).get("mech", 0.0))

    def kind_shares(self, star):
        """Trip._kind_shares: [(배수, 몫)] 보통·대형·VIP. VIP 몫 먼저, 아니면 대형 (열린 것만)"""
        lu, lm, ls = self.special["large"]
        vu, vm, vs = self.special["vip"]
        vip = vs if star >= vu else 0.0
        large = ls if star >= lu else 0.0
        return [(1.0, (1.0 - vip) * (1.0 - large)), (lm, (1.0 - vip) * large), (vm, vip)]

    def parcel_pay(self, tot, ab=None, mult=1.0):
        """Trip._pay: 단가 × mult인 배송 1건 돈 (보통이면 Trip.parcel_pay). 기름값·정비비 절감은 각자 상한에서 자름 (v7-bal)"""
        f = min(tot.get("fuel_cut", 0.0), self.fuel_cut_cap)
        m = min(tot.get("maint_cut", 0.0), self.maint_cut_cap)
        u = self.unit(ab, mult, tot)
        return (u - roundi(u * self.fuel_rate * (1.0 - f) * (1.0 - tot.get("tier_gfuel", 0.0)))   # v11 C65 타이어 부품 등급
                - roundi(u * self.maint_rate * (1.0 - m)))

    def split(self, gross, helper, stage):
        """Trip._split: 번 돈 → (직원 몫, 세금, 내 돈). 직원 몫은 보조 트럭만, 세금은 직원 몫 뗀 나머지를 안 넘음"""
        staff = roundi(gross * self.staff_share) if helper else 0
        tax = min(roundi(gross * self.tax_rates[stage]), gross - staff)
        return staff, tax, gross - staff - tax

    def money_per_parcel(self, star, tot, ab=None, mult=1.0, cut=None):
        """배송 1건 평균 돈 = 종류(보통·대형·VIP) 몫마다 (그 종류 1건 돈 + 팁 확률 × 그 종류 팁)의 합 (Trip.hourly_income_at).
        mult = 급송 배수 (종류 배수에 곱함). cut = (보조 트럭인가, 회사 단계)면 1건 돈·팁마다 직원 몫·세금을 뗀 내 돈 (Trip.hourly_net)"""
        tc = self.tip_chance(ab, tot)
        net = (lambda x: self.split(x, *cut)[2]) if cut else (lambda x: x)
        # v11 C13 잭팟(배송마다 jp로 × jackpot_mult)·니트로(오버부스트 바퀴 몫 np로 × nm): Trip._hourly와 같은 4칸
        jp = min(tot.get("jackpot", 0.0), 1.0)
        nm = 1.0 + tot.get("nitro_fare", 0.0)
        np_ = min(tot.get("overboost", 0.0) + tot.get("tier_boost", 0.0), 1.0) if nm > 1.0 else 0.0
        extras = [(1.0, (1 - jp) * (1 - np_)), (self.jackpot_mult, jp * (1 - np_)), (nm, (1 - jp) * np_), (self.jackpot_mult * nm, jp * np_)]
        bs = self.bundle_share(tot)   # v11 C51 묶음 배송 (Trip._hourly와 같은 2칸)
        extras = [(x * y, w * v) for x, w in extras for y, v in ((1.0, 1.0 - bs), (self.bundle_mult, bs))]
        return sum(share * w * (net(self.parcel_pay(tot, ab, km * mult * x)) + tc * net(self.tip_pay(ab, km * mult * x, tot)))
                   for km, share in self.kind_shares(star) for x, w in extras if w > 0.0)

    def rush_per_hour(self, star, tot, ab=None, accept=RUSH_ACCEPT, cut=None, route=1.0):
        """급송으로 켜 둔 1시간에 더 버는 돈 (평균). 한 주기 = 평균 벨 간격 + 받은 비율 × 급송 건수 ÷ 시간당 배송
        (급송이 남은 동안 벨 시계가 안 감). 한 주기에 더 버는 돈 = 받은 비율 × 급송 건수 × (급송 1건 − 보통 1건).
        route = 지름길 찾기 배수 (v11 C7, 급송 단가에 rush.pay_mult와 같이 곱함)"""
        if accept <= 0.0:
            return 0.0
        pph = self.parcels_per_hour(star, tot, ab)
        extra = self.money_per_parcel(star, tot, ab, self.rush_mult * route, cut) - self.money_per_parcel(star, tot, ab, cut=cut)
        cycle = (self.rush_min + self.rush_max) / 2.0 / 60.0 + accept * self.rush_parcels / pph
        return accept * self.rush_parcels * extra / cycle

    def lap_seconds(self, star, tot, boosted=False, ab=None):
        """한 바퀴 초 (싣기·정차 둘 다 상하차 반영: Trip._load·_stop, 정차는 평균 서는 곳 = stops). 걸린 바퀴는 달리는 초 ÷ overboost_mult.
        싣기 × (1 − 분류 속도 업그레이드). v11 C44 싣기·정차 × (처음 출력 ÷ 그 단계 출력)^power_on_unload (Trip._power_cut)"""
        drive = self.road / self.speed(star, tot) * (1.0 - tot.get("tier_gdrive", 0.0))   # v11 C65 터보 부품 등급
        if boosted:
            drive /= self.ob_mult + tot.get("full_boost", 0.0)   # v11 C13 풀부스트
        k = (self.base_power / self.power(star)) ** self.power_on_unload if self.power_on_unload else 1.0
        return ((self.load * self.unload_left(tot, ab) * (1.0 - self.up["sort"]) + self.stops(tot) * self.stop_seconds(ab, tot)) * k
                + drive + self.avg_delay(tot))

    def load_share(self, star, tot, ab=None):
        """v11 C7 짐 싣기를 쿨타임마다 다 채우는 유저: 켜 둔 동안 내 트럭 배송이 느는 몫 = min(laps × 평균 한 바퀴 ÷ 쿨타임, 1) × 최대 보너스"""
        if self.mini_cooldown <= 0.0:
            return self.mini_bonus
        return min(self.mini_laps * self.avg_lap_seconds(star, tot, ab) / self.mini_cooldown, 1.0) * self.mini_bonus

    def avg_lap_seconds(self, star, tot, ab=None):
        p = min(tot.get("overboost", 0.0) + tot.get("tier_boost", 0.0), 1.0)   # Trip.overboost_chance (v11 C38 구간 덤 더함)
        return self.lap_seconds(star, tot, False, ab) * (1.0 - p) + self.lap_seconds(star, tot, True, ab) * p

    def lap_income(self, tot, ab=None):
        """한 바퀴 수입 (팁 뺌, 보통 배송. 게임 Trip.lap_income과 같음)"""
        return self.cargo(tot) * self.parcel_pay(tot, ab)

    def hourly(self, star, tot, ab=None, cut=None):
        """시간당 수입 (팁·대형·VIP 평균 포함, 급송 없음 = 게임 Trip.hourly_income). cut이 있으면 뗀 뒤 (Trip.hourly_net)"""
        return self.cargo(tot) * self.money_per_parcel(star, tot, ab, cut=cut) * 3600.0 / self.avg_lap_seconds(star, tot, ab)

    def parcels_per_hour(self, star, tot, ab=None):
        return self.cargo(tot) * 3600.0 / self.avg_lap_seconds(star, tot, ab)

    def tier_fx(self, top):
        """v11 C38 Tier.value: 닿은 최고 단계 top까지 구간 덤 합 → tot에 붙일 칸 (tier_cargo·tier_income·tier_cut·tier_boost, 0이면 안 붙임)"""
        fx = {}
        for star, perks in self.tiers:
            if top >= star:
                for k, key in (("cargo", "tier_cargo"), ("income", "tier_income"), ("enhance_cut", "tier_cut"), ("overboost", "tier_boost")):
                    if perks.get(k, 0.0):
                        fx[key] = fx.get(key, 0.0) + perks[k]
        return fx

    # --- Economy / Enhance ---
    def enhance_cost(self, star):
        """Economy.base_enhance_cost (보너스 없음)"""
        return self.cost[star]

    def cost_now(self, star, bonus=False, cut=0.0):
        """Economy.enhance_cost: round(기본 × 할인들의 곱) (모든 단계). 명장이 와 있는 날 bonus (1 − cost_cut, v11 C30·C32). 할인이 없으면 기본 그대로"""
        c = self.enhance_cost(star)
        m = 1.0 - cut   # v11 C38 그 트럭 구간 덤 강화비 할인 (Economy.enhance_cost와 같은 곱 순서)
        if bonus:
            m *= 1.0 - self.bonuses["cost_cut"]
        return c if m == 1.0 else roundi(c * m)

    def climb_back_cost(self, star):
        """Economy.climb_back_cost (v11 C54): drop_to(+15)부터 star까지 다시 올라오는 평균 돈 (엔진만의 표, 길에서 또 퍼지면 +15부터, 스페어 값 안 셈)"""
        total = 0.0
        for k in range(self.drop_to, min(star, self.max_star)):
            total += (self.cost[k] + self.destroy[k] * total) / self.success[k]
        return total

    def repair_cost(self, star):
        """Economy.repair_cost (v11 C54): round(min(기본 비용 × repair_mult, climb_back_cost × repair_cap_share)). 퍼짐 0·최고 단계면 0"""
        if star < 0 or star >= self.max_star or self.destroy[star] <= 0.0:
            return 0
        return roundi(min(self.cost[star] * self.repair_mult, self.climb_back_cost(star) * self.repair_cap_share))

    def success_chance(self, star, d, bonus=False):
        """Enhance.chances_for 성공: 명장 날 bonus면 × success_mult (성공 + 퍼짐 d가 1을 넘으면 자름)"""
        s = self.success[star]
        return min(s * self.bonuses["success_mult"], 1.0 - d) if bonus else s

    def roll_cost_now(self, grade):
        """Setting.roll_cost (할인 없음)"""
        return self.roll_cost[grade]

    def up_chance_now(self, grade, magician=False):
        """Setting.up_chance: 마술사가 온 날이면 × magician up_mult (최대 1)"""
        p = self.up_chance[grade]
        return min(1.0, p * self.magician_mult) if magician else p

    def needs_spare(self, star):
        return 0 <= star < self.max_star and self.destroy[star] > 0.0

    def destroy_chance(self, star, tot, bonus=False):
        """Enhance.chances_for: 퍼짐 × (1 − min(엔진 보호, 상한)) (v11 C30: 명장 퍼짐 감소 뺌)"""
        return self.destroy[star] * (1.0 - min(tot.get("engine_guard", 0.0), self.guard_cap))

    # --- 꺼둔 동안 (Trip.apply_offline, 트럭 1대). cap·rate = 창고 시간·야간팀 비율 (Depot.cap_hours / rate) ---
    def offline(self, star, tot, hours_away, cap, rate, ab=None):
        """→ (돈, 배송 수). 꺼둔 시간이 3분(ignore_under_seconds) 미만이면 (0, 0)"""
        if hours_away * 3600.0 < self.ignore_under:
            return 0, 0
        hours = min(hours_away, cap)
        money = math.floor(self.hourly(star, tot, ab) * hours * rate)
        parcels = math.floor(self.cargo(tot) * 3600.0 / self.avg_lap_seconds(star, tot, ab) * hours * rate)
        return money, parcels

    def offline_xp(self, parcels, ab=None, xpp=None):
        """꺼둔 동안 경험치 = floor(배송 × 배송 1건 경험치(대리점이면 시내) × 노하우) (Trip.apply_offline, 1e-9는 게임과 같은 실수 찌꺼기 여유)"""
        return math.floor(parcels * (self.xp_per_parcel if xpp is None else xpp) * (ab or {}).get("knowhow", 0.0) + 1e-9)

    def daily_income(self, star, tot, hours_on, cap, rate, ab=None):
        """켜 둔 시간 + 꺼둔 동안 하루 수입 (퍼짐 회복 비용을 며칠치로 바꿀 때, 창고·야간팀 사기 기준)"""
        return self.hourly(star, tot, ab) * hours_on + self.offline(star, tot, 24 - hours_on, cap, rate, ab)[0]

    def lv1_offline(self):
        """창고·야간팀 Lv1 (새 게임)의 (시간, 비율)"""
        return self.depot_values["warehouse"][0], self.depot_values["night"][0]

    # --- Depot ---
    def depot_price(self, kind, level, agency=False):
        """다음 레벨 가격 (Depot.price). 더 못 사면 None. 대리점이면 창고 Lv4까지"""
        if level >= (self.depot_top if agency else self.depot_buyable)[kind]:
            return None
        return self.depot_prices[kind][level - 1]

    # --- Setting ---
    def totals(self, parts):
        """Setting.total: 부품마다 지금 줄의 values[그 줄 등급] 합. parts = { 부품: {"grade", "lines"} }.
        줄 = (옵션, 줄 등급) (v11 C11) 또는 옵션 글자 (부품 등급 줄). v11 C13 잡옵 줄은 짝 옵션 합에도 더함"""
        tot = {}
        for p in parts.values():
            g = p["grade"]
            for line in p["lines"]:
                op, lg = line if isinstance(line, tuple) else (line, g)
                v = self.options[op]["values"][lg]
                tot[op] = tot.get(op, 0.0) + v
                pair = self.options[op]["pair"]
                if pair:
                    tot[pair] = tot.get(pair, 0.0) + v
        return tot


class Truck:
    """트럭 1대 (TruckState): 강화 단계, 세팅, 켜 둔 동안 배송 소수 진행. 보조 트럭이면 산 날·값·켜 둔 동안 번 내 돈·본전 시간"""

    def __init__(self, b, helper=False, bought_on=0.0, bought_day=0.0, price=0):
        self.star = 0
        self.top = 0              # v11 C38 닿은 최고 단계 (TruckState.top_star)
        self.fx = {}              # v11 C38 구간 덤 칸 (Bal.tier_fx)
        self.gx = {}              # v11 C65 부품 등급 깡스탯 칸 tier_g* (회사 전체: Player._regear 가 모든 트럭에 같은 것)
        self.parts = {p: {"grade": 0, "lines": [], "counters": [0] * (b.max_grade + 1)} for p in b.parts}
        self.tot = {}
        self.frac = 0.0
        self.route = ""           # v7b 노선 스위치: "" = 기본 (동네 / 시내), "long" = 장거리
        self.helper = helper
        self.bought_on, self.bought_day, self.price = bought_on, bought_day, price
        self.earned = 0.0
        self.payback = None       # 산 뒤 켜 둔 몇 시간에 값만큼 벌었나
        # v11 C56 보조 트럭 기사 (TruckState driver_*): 레벨·경험치·받은 포인트·찍은 포인트·효과 값 (도시 전엔 None),
        # 도시를 연 때 레벨 (그 전에 샀으면), 만렙이 된 (날, 켜 둔 시간)
        self.level, self.xp, self.ability_points, self.points, self.ab = 1, 0, 0, {}, None
        self.city_level = None
        self.max_at = None


    @property
    def tot(self):
        """큐브 줄 합 (Setting.total) + 구간 덤 칸 tier_* (v11 C38). 넣을 때 tier_* 칸은 지금 fx로 바꿈"""
        return self._tot

    @tot.setter
    def tot(self, v):
        self._tot = {k: x for k, x in v.items() if not k.startswith("tier_")}
        self._tot.update(self.fx)
        self._tot.update(self.gx)

    def retier(self, b):
        """단계가 오른 뒤 (Tier.note): 닿은 최고 단계를 올리고 구간 덤 칸을 다시"""
        if self.star > self.top:
            self.top = self.star
            fx = b.tier_fx(self.top)
            if fx != self.fx:
                self.fx = fx
                self.tot = self._tot


class Player:
    # 내 트럭(트럭 0) 칸을 예전 이름 그대로 (v6b까지 트럭 1대 코드)
    star = property(lambda s: s.trucks[0].star, lambda s, v: setattr(s.trucks[0], "star", v))
    b = property(lambda s: s.bt(s.trucks[0]))   # 내 트럭 노선의 숫자 (노선과 상관없는 숫자도 여기서 읽음)
    tot = property(lambda s: s.trucks[0].tot, lambda s, v: setattr(s.trucks[0], "tot", v))
    parts = property(lambda s: s.trucks[0].parts)
    frac = property(lambda s: s.trucks[0].frac, lambda s, v: setattr(s.trucks[0], "frac", v))

    def __init__(self, b, hours, rng, setting, v4=False, build=DEFAULT_BUILD, style=DEFAULT_STYLE, accept=RUSH_ACCEPT, save=SAVE_SHARE,
                 events=True, hold=True, helpers=True, games=False):
        """v4 = v4 숫자 비교용: 꺼둔 동안 V4_OFFLINE 고정, 창고·야간팀·퀘스트·능력치·v6b(급송·주간·명장)·v7a(창업) 없음.
        helpers=False = 보조 트럭을 안 사는 유저 (v9b --no-helpers)"""
        self.stage = 0            # 회사 단계 = 장 − 1 (v11 C9)
        self.rb = {rid: b.routed(rid) for rid in b.routes}   # 노선별 숫자 (bt(트럭) = 그 트럭 노선: 장 기본 노선 또는 장거리)
        self.b0, self.bc, self.bl = self.rb["town"], self.rb["city"], self.rb["long"]
        self.chapter_day = 0.0    # v11 C9 지금 장을 시작한 때 (처음 켠 때 = 1장 시골 v11 C34·창업·도시 진출, 0일 0시부터 날 수. Company.rival_sales 기준 주)
        self.found_on = None      # 창업한 켜 둔 시간
        self.ch_first = {}        # 장 → (처음 1위가 된 켜 둔 시간, 날 수). 마지막 장 = 시즌 1 엔딩
        self.waits = []           # (켜 둔 시간, 다음 살 것까지 시간, 장): 살펴볼 때마다, 엔딩 전까지 ("살 게 없는 구간")
        self.off_earned = 0.0     # v11 C10 꺼 둔 동안 들어온 내 돈 합 (직원 몫·세금 뗀 뒤)
        self.all_earned = 0.0     # 들어온 돈 합 (켜 둔 + 꺼 둔 + 할 일 보상)
        self.off_share_end = None # 마지막 장 1위 때 꺼 둔 동안 몫
        self.H, self.rng, self.setting, self.v4 = hours, rng, setting, v4
        # v7a: 회사 단계, 창업 자금, 보조 트럭, 순위
        self.trucks = [Truck(b)]
        self.save = 0.0 if v4 else save
        self.fund = 0.0           # 창업 자금
        self.agency_day = None    # 창업한 때 (0일 0시부터 날 수)
        self.agency_daily = None  # 창업 직전 하루 내 돈 (켜 둔 + 꺼둔)
        self.helper_destroys = 0
        self.sales_log = {}       # 날 → 그날 끝 모든 트럭 시간당 매출 (창업 뒤)
        self.rank1_day = None     # 시내 1위가 된 날
        self.rival_log = {}       # 날 → 그날 라이벌 매출 목록 (v9 성장 + v9b 오르락내리락, Company.rival_sales)
        self.helpers_on = helpers # v9b: False면 보조 트럭을 안 삼
        self.games = games and not v4   # v11 C7: 미니게임을 매번 다 함 (--minigames)
        self.scratch_money = 0.0  # 복권으로 받은 돈 합
        self.scratch_spares = 0
        # v7b: 장거리·기업 계약
        self.long_sent = False    # 장거리 트럭이 켜 둔 동안 달린 적 있음 (v11 C15부터 늘 False: 노선 스위치 없음)
        self.lj_done = 0          # v11 C15 끝낸 장거리 의뢰 수 (퀘스트 long_jobs. 페르소나만 늘어남)
        self.contracts = []       # 맺은 계약 금액 (GameState.contracts)
        self.contract_days = []   # 맺은 때 (날)
        self.contract_gross = 0.0 # 계약으로 번 돈 합 (세금 떼기 전)
        self.rep_day = {}         # 날 → 그날 끝 평판
        # v8a: 물류센터 업그레이드·랩핑·업적
        self.ups = {} if v4 else {k: 0 for k in b.upgrades}   # 업그레이드 id → 레벨 (json 묶음이 없으면 {} = 꺼짐)
        self.up_log = []          # (id, 레벨, 켜 둔 시간, 날, 산 순간 본전 = 값 ÷ 내 트럭 시간당 느는 돈 (켜 둔 시간))
        self.wraps_owned = []     # 가진 랩핑 (산 것 + 업적 보상)
        self.wrap_log = {}        # 구매용 랩핑 id → 산 날
        self.ach_done = set()
        self.best_any = 0         # 어느 트럭이든 강화로 닿은 최고 단계 (Stats.best_star)
        self.junk_seen = set()    # 잡옵 도감 칸 (옵션, 등급)
        # v11 C18 택배 보관함 (_boxes, 기대값): 종류별 받은 상자 수, 무료권, 스페어 소수, 잡동사니 가진 수, 상자로 받은 돈, 처음 2시간 상자
        self.box_n = {"brown": 0.0, "blue": 0.0, "gold": 0.0, "lost": 0.0}
        self.box_first = False
        self.tickets = 0.0
        self.box_opened = 0.0     # v11 C20 온 상자 수 (기대값 누적) → 살펴볼 때 연 수 box_seen (_hand)
        self.box_seen = 0
        self.map_opened = False
        self.minigames = 0
        self.small_from = None    # 작은 창으로 바꾼 켜 둔 시간 (할 일 small_minutes 차례가 됐을 때)
        self.tickets_got = self.tickets_used = 0.0
        self.box_spare = 0.0
        self.box_spares = 0.0
        self.box_calls = 0.0
        self.box_junk = 0.0
        self.book = [0] * (b.box["junk_n"] if b.box else 0)   # v11 C22 물건마다 모은 수
        self.book_acc = 0.0       # 물건 기대 수의 소수 나머지 (1이 되면 하나 들어옴)
        self.book_rng = random.Random(hash(rng.getstate()[1][4:8]))   # 어느 물건인지 (다른 굴림이 안 밀리게)
        # v11 C65 부품 합성 (gear.gd): 부품함 [순정, 스트리트, 스포츠, 레이싱, 프로토], 확정 지급 뒤 켜 둔 시계, 따로 굴림
        self.gear = {p: [0] * 5 for p in b.fusion["parts"]} if b.fusion else {}
        self.gx = {}
        self.g_on = False
        self.g_clock = 0.0
        self.g_rng = random.Random(hash(rng.getstate()[1][8:12]))
        self.g_first = {}         # 2·3·4 = 어느 부품이든 처음 그 등급, "all" = 다섯 다 프로토 → (켜 둔 시간, 날, 장)
        self.g_drops = 0
        self.g_money = 0.0
        self.g_drop_at = []       # 드랍마다 켜 둔 시간 (꺼 둔 동안 것은 그날 켜 둔 끝), 첫 3시간 표용
        self.g_fuse_at = []       # 합성마다 켜 둔 시간
        self.fusions = 0
        self.book_all = {}        # 단계 k → (켜 둔 시간, 날): 물건 전부가 그 단계에 닿은 때
        self.box_money = 0.0
        self.box_2h = 0.0
        self.junk_triples = set()
        self.master_visits = 0
        self.events = []          # (켜 둔 시간, "quest"/"upgrade"/"achievement", id) 첫 3시간 표용
        self.rural_rank = math.inf
        self.rank_best = None     # v11 C35 지금 장에서 가장 높이 오른 순위 (None = 모름 → 다음 판정이 지금 순위로, 보상 없음)
        self.rank_reward_got = 0.0   # v11 C35 받은 순위 보상 합
        self.reward_at = []       # v11 C35 순위 보상을 받은 켜 둔 시간
        self.spend_at = []        # v11 C35 돈을 쓴 켜 둔 시간 (강화·스페어·세팅·창고·보조 트럭 등 전부, 실제 '아무것도 안 산 구간'용)
        self.rank_ups = []        # v11 C34 시골 순위가 오른 켜 둔 시간 (라이벌을 앞지름 = 화면의 '새로운 것', 시골 1위까지)
        self.daily_log = {}       # 날 → 그날 켜 둔 시간이 끝날 때 하루 내 돈 (daily_all)
        self.step = None          # 첫 3시간 표: 살펴보는 간격·구간 최대 (시간). None = CHECK_HOURS
        # v6b: 명장·주간 목표·급송 / v7-bal: 특별 NPC·보험
        self.style = style
        self.accept = 0.0 if v4 else accept
        self.master = False       # 명장 열림 (= 주간 방문 열림)
        self.bonus = False        # 명장 보너스 셋 다 켜짐 (명장 방문일 켜 둔 동안만) = Visitor.today == master (v11 C32)
        self.weekday = 0
        self.events_on = events   # False = --no-events (전화를 안 받아 방문을 전부 놓침)
        self.hold = hold          # 고른 날까지 그 NPC에 쓸 돈을 모음 (--no-hold면 안 모음)
        self.visit_week = None    # GameState.visit_week (굴린 주)
        self.visit_who = ""       # 이번 주 NPC ("" = 한 번도 안 굴림 → 다음은 명장)
        self.visit_pick = -1      # 고른 요일 (−1 = 안 고름)
        self.visit_status = ""    # "" 기다림 / "visited" / "no_show" / "no_call"
        self.cooldown = {}        # 명장·마술사 → 이 주까지 막힘
        self.missed = 0           # 놓친 방문 수
        self.visitor = ""         # 오늘 와 있는 NPC (켜 둔 동안, 명장 포함)
        self.visits = {v: 0 for v in VISITOR_IDS}
        self.premium = 0          # 고급 스페어
        self.premium_got = 0
        self.premium_used = 0
        self.magic_rolls = 0      # 마술사 날 돌리기 수
        self.saved = 0            # v11 C54 보험사 수리로 막은 퍼짐 수 (insured_saves)
        self.doubles = 0
        self.weekly_money = 0     # 주간 목표 보상 돈 합
        self.weekly = 0
        self.weekly_done = False
        self.weekly_log = {}      # 주차(1~) → 채운 요일 (1 = 월 … 7 = 일)
        self.rush_money = 0.0
        # v5b 능력치: 받은 포인트, 찍은 포인트, 효과 값 (빌드 순서대로 바로 찍음)
        self.build = [] if v4 else BUILDS[build][1]
        self.ability_points = 0
        self.points = {}
        self.ab = {}
        self.share = (SETTING_SHARE if WANDER is None else WANDER) if setting else 0.0
        self.wander_day = -1      # v11 C58 덧 2 헤매는 유저가 보조 기사 포인트를 찍은 날
        self.money = 0.0          # 강화·스페어 몫
        self.set_money = 0.0      # 세팅 몫
        self.spares = 0
        self.carry = 0.0          # 꺼둔 동안 스페어 소수 나머지 (GameState.spare_drop_carry)
        self.next_drop = self._geom()
        self.best = 0
        self.destroys = 0
        self.presses = 0
        self.rolls = 0
        self.spares_bought = 0
        self.spares_dropped = 0
        self.spent = {"engine": 0, "spare": 0, "setting": 0, "depot": 0, "repair": 0, "upgrade": 0, "wrap": 0}
        # v5: 창고·야간팀, 기사 레벨, 퀘스트
        self.depot = {"warehouse": 1, "night": 1}
        self.level = 1
        self.xp = 0
        self.reputation = 0
        self.milestones_done = set()
        self.quest_index = 0
        self.parcels_total = 0
        self.parts_rolled = set()
        self.t_day = 0.0          # 지금 시각 (0일 0시부터 날 수)
        self.on_hours = 0.0       # 지금까지 켜 둔 시간
        self.max_at = None        # 만렙이 된 (날, 켜 둔 시간)
        self.open_climbs = []     # [원래 단계, 그동안 쓴 돈, 퍼진 날]
        self.climbs = []          # (원래 단계, 쓴 돈 ÷ 원래 단계 하루 수입, 걸린 날)
        self.snaps = {}           # 날 → dict

    def _geom(self):
        """다음 스페어 드랍까지 배송 몇 건 (배송마다 spare_chance 확률 = 기하분포)"""
        p = self.b.drop_chance(self.ab)
        if p <= 0:
            return math.inf
        if p >= 1:
            return 1
        return int(math.log(1.0 - self.rng.random()) / math.log(1.0 - p)) + 1

    def _income(self, amount):
        self.all_earned += amount
        keep = amount * (1.0 - self.share)
        if self._saving():   # 시골 1위 뒤 창업 전: 강화 몫의 일부를 창업 자금으로
            self.fund += keep * self.save
            keep *= 1.0 - self.save
        self.money += keep
        self.set_money += amount * self.share

    def base(self):
        """지금 장의 기본 노선 숫자 (Trip.route_id: chapters[장].route = 동네 / 주택가 "city" / 도시 "downtown")"""
        return self.rb[self.b0.chapters[self.stage]["route"]]

    def bt(self, t):
        """트럭 t의 노선 숫자 (Trip._route): 장거리 스위치면 장거리, 아니면 지금 장 기본 노선"""
        return self.bl if self.stage >= 1 and t.route == "long" else self.base()

    def rival_vals(self, day):
        """Company.rival_sales: 지금 장 라이벌 json 값 ÷ (1 + rival_growth)^max(0, rival_growth_weeks − 그 장 시작 뒤 지난 주) (v9 C4, v11 C9),
        다 자란 뒤(남은 주 0)에는 라이벌마다 × (1 + rival_wobble(주, k)) (v9b). day = 1일째부터 (1일째 = 월요일, 주 = SIM_WEEK0부터)"""
        b = self.b0
        rivals = b.chapters[self.stage]["rivals"]
        if self.chapter_day is None:
            return list(rivals)
        since = max(0, (day - 1) // 7 - int(self.chapter_day + 1e-9) // 7)
        left = max(0, b.rival_weeks - since)
        week = SIM_WEEK0 + (day - 1) // 7
        lo, hi = b.rival_wobble
        return [r * (1.0 + b.rival_growth) ** -left * (1.0 + (rival_wobble(lo, hi, week, k) if left == 0 else 0.0))
                for k, r in enumerate(rivals)]

    def _chapter_check(self):
        """Company.check_first + [도시 진출] (v11 C9): 지금 장 1위(가장 큰 라이벌 이상)면 그 장 처음 1위를 적고, 다음 장이 있으면
        바로 넘어감 (가상 유저는 버튼을 바로 누름). 마지막 장 1위 = 시즌 1 엔딩 (rank1_day). 살펴볼 때·켜 둔 구간 끝마다.
        v11 C34: 1장 시골 1위는 적기만 (다음 장은 창업 _found)"""
        ch = self.stage + 1
        if ch in self.ch_first and (ch >= len(self.b0.chapters) or self.stage == 0):
            return
        if ch not in self.ch_first:
            day = int(self.t_day) + 1
            vals = self.rival_vals(day)
            mine = self.sales()
            rk = 1 + sum(1 for v in vals if v > mine)   # Company.rank: 나보다 큰 라이벌 수 + 1
            if self.stage == 0 and rk < self.rural_rank:   # v11 C34 시골 순위가 오른 때
                self.rural_rank = rk
                self.rank_ups.append(self.on_hours)
            self._rank_reward(rk, vals)
            if mine < max(vals):
                return
            self.ch_first[ch] = (self.on_hours, self.t_day)
            if ch >= len(self.b0.chapters):
                self.rank1_day = day
                self.off_share_end = self.off_earned / max(self.all_earned, 1.0)
                return
        if self.stage >= 1 and self._may_advance():   # v11 C15: 장거리 의뢰 중이면 [도시 진출]을 끝난 뒤로 (1위 순간은 그대로 적음)
            self.stage += 1
            self.chapter_day = self.t_day
            if self.stage == 2:   # v11 C56 도시: 보조 기사 능력치 열림 → 쌓인 포인트를 한꺼번에 (헤매는 유저는 act에서 하루 한 번)
                for t in self.trucks[1:]:
                    t.city_level = t.level
                    if WANDER is None:
                        self._assign_helper(t)
            self.rank_best = None   # v11 C35 새 장

    def _rank_reward(self, rk, vals):
        """Company.check_rank_up (v11 C35): 이 장에서 처음 오른 순위마다 그 순위 라이벌(vals 오름차순 [라이벌 수 − 순위]) × rank_reward_hours (1위 top), 버림.
        모르면(None) 지금 순위로만. 돈은 할 일 보상처럼 _income"""
        if self.rank_best is None:
            self.rank_best = rk
            return
        if rk >= self.rank_best:
            return
        n = len(vals)
        for to in range(self.rank_best - 1, rk - 1, -1):
            m = math.floor(vals[n - to] * (self.b.rank_reward_top_hours if to == 1 else self.b.rank_reward_hours))
            if m > 0:
                self._income(m)
                self.rank_reward_got += m
                self.reward_at.append(self.on_hours)
        self.rank_best = rk

    def _may_advance(self):
        """장을 넘길 수 있나 (LongJob.blocks_advance). 판정 유저는 의뢰가 없어 늘 True"""
        return True

    def _shift_end(self):
        """그날 켜 둔 시간이 끝나 게임을 끔 (PersonaPlayer: 장거리 의뢰 실패)"""

    def _can_long(self, t):
        """v11 C15: 노선 스위치가 없어져 장거리를 고르는 트럭은 없음 (장거리 의뢰는 PersonaPlayer._long_job, 시간당은 주 노선과 같음)"""
        return False

    def _pick_routes(self):
        """v7b 노선 규칙: 장거리를 갈 수 있는 트럭은 시간당 번 돈이 큰 쪽 (Trip.route_income 비교), 못 가면 기본"""
        for t in self.trucks:
            ab = self._ab_of(t)
            t.route = "long" if self._can_long(t) and self.bl.hourly(t.star, t.tot, ab) > self.base().hourly(t.star, t.tot, ab) else ""

    def contract_hourly(self):
        """Contract.hourly: 계약 금액 합 × (1 + 협상). 세금 떼기 전"""
        return sum(self.contracts) * (1.0 + self.ab.get("nego", 0.0))

    def _sign(self):
        """Contract.tick 체결: 대리점 + 평판 ≥ 다음 기준이면 floor(순위 매출 × 비율) (넘은 만큼 다)"""
        reps = self.b0.contract_rep
        while self.stage >= 1 and len(self.contracts) < len(reps) and self.reputation >= reps[len(self.contracts)]:
            self.contracts.append(math.floor(self.sales() * self.b0.contract_share[len(self.contracts)]))
            self.contract_days.append(self.t_day)

    def _xpp(self):
        """내 트럭 배송 1건 경험치: 노선에 경험치가 있으면 그것 (장거리), 아니면 대리점이면 시내"""
        b = self.b
        if b.route_xp is not None:
            return b.route_xp
        return b.city_xp if self.stage >= 1 else b.xp_per_parcel

    def _ab_of(self, t):
        """능력치 (Trip._ability): 트럭 0 = 내 기사, 보조 트럭 = 그 트럭 기사 (v11 C56)"""
        return self.ab if t is self.trucks[0] else t.ab

    def _helper_xpp(self):
        """v11 C56 보조 트럭 배송 1건 경험치 (Trip._xp_per_parcel: 보조 트럭은 늘 주 노선 → 대리점이면 시내) × helper_xp_mult (v11 C58, 게임은 소수를 나머지 칸으로
        이어 가서 평균이 같음). 숫자 안 비교는 HELPER_XPP·HELPER_XP_MULT"""
        if HELPER_XPP is not None:
            return HELPER_XPP
        mult = self.b.helper_xp_mult if HELPER_XP_MULT is None else HELPER_XP_MULT
        return (self.b.city_xp if self.stage >= 1 else self.b.xp_per_parcel) * mult

    def _helper_add_xp(self, t, amount, when=None):
        """v11 C56 Driver.add_xp(i > 0): 내 기사와 같은 레벨·포인트 규칙, 만렙 뒤 경험치는 버림 (평판 없음). when = 만렙이 된 (날, 켜 둔 시간)"""
        b = self.b
        if amount <= 0 or t.level >= b.max_level:
            return
        t.xp += amount
        level0 = t.level
        while t.level < b.max_level and t.xp >= b.xp_need[t.level]:
            t.xp -= b.xp_need[t.level]
            t.level += 1
            t.ability_points += b.points_per_level + (b.bonus_points if t.level % 10 == 0 else 0)
        if t.level >= b.max_level:
            t.xp = 0
            t.max_at = when or (self.t_day, self.on_hours)
        if t.level != level0 and WANDER is None:   # 헤매는 유저는 act에서 하루 한 번
            self._assign_helper(t)

    def _helper_deliver_xp(self, t, n, hours, frac0, rate):
        """켜 둔 동안 보조 트럭 배송 n건 → 그 기사 경험치 (만렙 시각은 _deliver처럼 이번 구간 안에서 나눠 잡음)"""
        xpp = self._helper_xpp()
        when = None
        if t.level < self.b.max_level and xpp > 0 and rate > 0:
            k = math.ceil((self.b.xp_to_max[t.level] - t.xp) / xpp)
            if k <= n:
                h = min(hours, max(0.0, (k - frac0) / rate))
                when = (self.t_day + h / 24.0, self.on_hours + h)
        self._helper_add_xp(t, n * xpp, when)

    def _assign_helper(self, t, frac=1.0):
        """v11 C56 보조 기사 포인트: 도시를 연 뒤 (Ability.unlocked) 내 기사와 같은 빌드 순서로 바로 찍음. 그 전엔 쌓아 둠.
        frac = 받은 포인트의 이 몫까지만 (헤매는 유저 0.5)"""
        if self.stage < 2:
            return
        left = math.floor(t.ability_points * frac) - sum(t.points.values())
        if left <= 0:
            return
        for k in self.build:
            add = min(self.b.abilities[k][1] - t.points.get(k, 0), left)
            if add > 0:
                t.points[k] = t.points.get(k, 0) + add
                left -= add
        t.ab = self.b.ab_values(t.points)

    def sales(self):
        """순위 기준 시간당 매출: 모든 트럭 시간당 번 돈 합 (Company.hourly_sales)"""
        return sum(self.bt(t).hourly(t.star, t.tot, self._ab_of(t)) for t in self.trucks)

    def daily_all(self):
        """지금 하루 내 돈 (모든 트럭 + 기업 계약, 켜 둔 시간 + 꺼둔 동안, 직원 몫·세금 뗀 뒤, 급송 뺌)"""
        cap, rate = self.cap_rate()
        total = 0.0
        for t in self.trucks:
            b = self.bt(t)
            ab = self._ab_of(t)
            off = b.offline(t.star, t.tot, 24 - self.H, cap, rate, ab)[0]
            total += b.hourly(t.star, t.tot, ab, (t.helper, self.stage)) * self.H + b.split(off, t.helper, self.stage)[2]
        return total + self._contract_net(self.contract_hourly() * self.H) + self._contract_offline(24 - self.H)[1]

    def _contract_net(self, gross):
        """계약 번 돈 → 세금 뗀 내 돈 (켜 둔 동안: 평균 비율로)"""
        return gross * (1.0 - self.b.tax_rates[self.stage])

    def _contract_offline(self, hours_away):
        """Contract.offline: (번 돈 floor(시간당 × min(시간, 창고) × 야간팀), 세금 뗀 내 돈). 3분 미만이면 0"""
        if not self.contracts or hours_away * 3600.0 < self.b.ignore_under:
            return 0, 0
        cap, rate = self.cap_rate()
        gross = math.floor(self.contract_hourly() * min(hours_away, cap) * rate)
        return gross, gross - roundi(gross * self.b.tax_rates[self.stage])

    # ---------- v7a 창업·보조 트럭 ----------
    def _found(self):
        """시골 1위를 한 적 있고 창업 자금 + 강화 몫 돈이 가격 이상이면 창업 (Company.found, v11 C34 found_lock). 자금부터 쓰고 남은 자금은 강화 몫으로"""
        b = self.b
        if self._saving() and self.fund + self.money >= b.agency_price and self._may_advance():   # v11 C34b 의뢰 중이면 끝난 뒤 (Company.found가 막음)
            self.agency_daily = self.daily_all()
            self.money += self.fund - b.agency_price
            self.fund = 0.0
            self.stage = 1
            self.agency_day = self.chapter_day = self.t_day
            self.rank_best = None   # v11 C35 새 장
            self.found_on = self.on_hours

    def _saving(self):
        """창업 자금을 모으는 때: 개인 기사 + 시골 1위를 한 적 있음 (v11 C34) + 창업하는 유저 (--save > 0)"""
        return self.stage == 0 and self.save > 0 and 1 in self.ch_first

    def _helper_next(self):
        """다음 보조 트럭 ("helper", 값). 대리점 전이거나 다 샀거나 지금 장에서 더 못 사면 None (Company.helper_price, v11 C9 chapters[장].helpers)"""
        k = len(self.trucks) - 1
        if self.stage < 1 or k >= min(len(self.b.helper_prices), self.b0.chapters[self.stage]["helpers"]):
            return None
        return "helper", self.b.helper_prices[k]

    def _buy_helpers(self):
        if not self.helpers_on:
            return
        while True:
            nxt = self._helper_next()
            if nxt is None or self.money < nxt[1]:
                return
            self.money -= nxt[1]
            self.trucks.append(Truck(self.b, True, self.on_hours, self.t_day, nxt[1]))
            self.trucks[-1].gx = self.gx   # v11 C65 부품 등급은 회사 전체
            self.trucks[-1].tot = self.trucks[-1]._tot

    # ---------- v8a 물류센터 업그레이드·랩핑·업적 ----------
    def _event(self, kind, eid):
        self.events.append((self.on_hours, kind, eid))

    def _apply_ups(self):
        """Upgrade.value를 노선 사본 셋에 (모든 트럭, 대리점 뒤에도: Trip._unit·_load·cargo)"""
        vals = {"zone": 0.0, "sort": 0.0, "box": 0.0}
        for k, lv in self.ups.items():
            vals[k] = self.b0.upgrades[k][0] * lv
        for c in self.rb.values():
            c.up = vals

    def _up_gain(self, k):
        """업그레이드 k 다음 레벨을 사면 내 트럭 시간당 내 돈이 얼마나 느나 (켜 둔 동안, 시골 개인 기사 식: 세금 0, 급송 뺌. 창업 뒤에는 고르는 차례만 정함)"""
        b = self.b0
        keep = b.up
        before = b.hourly(self.star, self.tot, self.ab)
        b.up = dict(keep)
        b.up[k] = b.upgrades[k][0] * (self.ups[k] + 1)
        after = b.hourly(self.star, self.tot, self.ab)
        b.up = keep
        return after - before

    def _up_next(self):
        """규칙에 맞는 다음 업그레이드 (id, 값, 본전 시간): 어느 장에서나 (v11 C29), 남은 것 중 본전(값 ÷ 시간당 느는 돈)이 가장 짧은 것.
        값 ≤ 하루 수입 × DEPOT_DAYS (창고·야간팀과 같은 "살 만한" 기준). 없으면 None"""
        if not self.ups:
            return None
        best = None
        for k, lv in self.ups.items():
            prices = self.b0.upgrades[k][1]
            if lv >= len(prices):
                continue
            gain = self._up_gain(k)
            pay = prices[lv] / gain if gain > 0 else math.inf
            if best is None or pay < best[2]:
                best = (k, prices[lv], pay)
        if best is None or best[1] > self.daily_all() * DEPOT_DAYS:
            return None
        return best

    def _buy_ups(self):
        """Upgrade.buy: 본전이 가장 짧은 것부터, 살 수 있는 동안 계속"""
        while True:
            nxt = self._up_next()
            if nxt is None or self.money < nxt[1]:
                return
            self._buy_up(*nxt)

    def _buy_up(self, k, price, pay):
        self._spend(price, "upgrade", False)
        self.ups[k] += 1
        self._apply_ups()
        self.up_log.append((k, self.ups[k], self.on_hours, self.t_day, pay))
        self._event("upgrade", f"{k}{self.ups[k]}")

    def _hand(self):
        """v11 C20 살펴볼 때 손으로 하는 일: 그사이 온 상자를 다 엶, 지금 차례 할 일이 지도·미니게임·작은 창이면 그것 (할 일을 보고 함)"""
        self.box_seen = math.floor(self.box_opened + 1e-9)
        q = self.b.quests[self.quest_index] if not self.v4 and self.quest_index < len(self.b.quests) else {}
        k = q.get("kind")
        if k == "map_open":
            self.map_opened = True
        elif k == "minigames" and self.minigames < q["target"]:
            self.minigames += 1   # 짐 싣기 한 판 (버프는 안 셈: games 유저만 load_share)
        elif k == "small_minutes" and self.small_from is None:
            self.small_from = self.on_hours

    def _wrap_next(self):
        """다음에 살 구매용 랩핑 (id, 값): json 순서로 안 가진 첫 것, 값 ≤ 하루 내 돈 × WRAP_DAYS. 없으면 None"""
        if self.v4:
            return None
        for w in self.b0.wraps:
            if "price" in w and w["id"] not in self.wraps_owned:
                return (w["id"], int(w["price"])) if w["price"] <= self.daily_all() * WRAP_DAYS else None
        return None

    def _buy_wraps(self):
        """Wrap.buy (외형만, 성능 없음 = 돈 쓰는 곳)"""
        while True:
            nxt = self._wrap_next()
            if nxt is None or self.money < nxt[1]:
                return
            self._spend(nxt[1], "wrap", False)
            self.wraps_owned.append(nxt[0])
            self.wrap_log[nxt[0]] = self.t_day

    def _ach_value(self, a):
        """Achievement._value (업적 kind별 지금 값)"""
        kind = a["kind"]
        if kind == "proto_set":   # v11 C26 한 트럭의 부품이 전부 프로토타입 (최고 등급)
            return 1 if any(all(t.parts[p]["grade"] >= self.b0.max_grade for p in self.b0.parts) for t in self.trucks) else 0
        if kind == "quest_done":   # v9: 그 퀘스트가 지금 차례보다 앞이면 끝낸 것
            at = next((k for k, q in enumerate(self.b0.quests) if q["id"] == a["quest"]), -1)
            return 1 if 0 <= at < self.quest_index else 0
        if kind == "best_star":
            return self.best_any
        if kind == "destroys":
            return self.destroys + self.helper_destroys
        if kind == "insured_saves":
            return self.saved
        if kind == "junk_triples":
            return len(self.junk_triples)
        if kind == "master_visits":
            return self.master_visits
        if kind == "rank_first":
            return 1 if self.ch_first else 0   # 어느 장이든 처음 1위 (GameState.rank_first_done)
        return self._quest_value({"kind": kind})   # parcels·setting_grade·setting_rolls·level·agency·helpers·contracts·abilities·upgrades·junk_book

    def _achievements(self):
        """Achievement.check (게임은 화면이 프레임마다): 새로 찬 것 전부. 보상 랩핑은 가진 랩핑에 (돈은 없음)"""
        if self.v4:
            return
        for a in self.b0.achievements:
            if a["id"] not in self.ach_done and self._ach_value(a) >= a["target"]:
                self.ach_done.add(a["id"])
                self._event("achievement", a["id"])
                for w in self.b0.wraps:
                    if w.get("achievement") == a["id"] and w["id"] not in self.wraps_owned:
                        self.wraps_owned.append(w["id"])

    # ---------- 꺼둔 동안·창고·야간팀 ----------
    def cap_rate(self):
        """꺼둔 동안 (시간, 비율): 창고·야간팀 레벨 (v4 비교는 고정)"""
        if self.v4:
            return V4_OFFLINE
        return self.b.depot_values["warehouse"][self.depot["warehouse"] - 1], self.b.depot_values["night"][self.depot["night"] - 1]

    def daily(self, star=None):
        return self.b.daily_income(self.star if star is None else star, self.tot, self.H, *self.cap_rate(), self.ab)

    def _depot_next(self):
        """규칙에 맞는 다음 업그레이드 (kind, 가격): 창고 → 야간팀 순서, 가격 ≤ 하루 수입 × DEPOT_DAYS. 없으면 None"""
        if self.v4:
            return None
        limit = self.daily_all() * DEPOT_DAYS
        for kind, _ in DEPOT_KINDS:
            price = self.b.depot_price(kind, self.depot[kind], self.stage >= 1)
            if price is not None and price <= limit:
                return kind, price
        return None

    def _quest_buy(self):
        """지금 차례 퀘스트가 사는 퀘스트면 (kind, 가격). 스페어 = ("spare", 가격). 아니면 None"""
        if self.v4 or self.quest_index >= len(self.b.quests):
            return None
        q = self.b.quests[self.quest_index]
        if self._quest_value(q) >= q["target"]:
            return None
        if q["kind"] == "spares_bought":
            return "spare", self.b.spare_price
        if q["kind"] in self.depot:
            price = self.b.depot_price(q["kind"], self.depot[q["kind"]], self.stage >= 1)
            return None if price is None else (q["kind"], price)
        if q["kind"] in ("upgrades", "upgrades_bought"):   # v11 C20 upgrade_3: 가장 싼 다음 레벨 (C29: 어느 장에서나)
            left = [(self.b0.upgrades[k][1][lv], k) for k, lv in self.ups.items() if lv < len(self.b0.upgrades[k][1])]
            return None if not left else ("up:" + min(left)[1], min(left)[0])
        return None

    def _buy_for_quest(self):
        nxt = self._quest_buy()
        if nxt is None or self.money < nxt[1]:
            return
        kind, price = nxt
        if kind == "spare":
            self._spend(price, "spare")
            self.spares += 1
            self.spares_bought += 1
        elif kind.startswith("up:"):
            self._buy_up(kind[3:], price, 0.0)
        else:
            self._spend(price, "depot")
            self.depot[kind] += 1

    def _buy_depot(self):
        while True:
            nxt = self._depot_next()
            if nxt is None or self.money < nxt[1]:
                return
            self._spend(nxt[1], "depot")
            self.depot[nxt[0]] += 1

    # ---------- 기사 레벨·퀘스트 ----------
    def _add_xp(self, amount, when=None):
        """Driver.add_xp. when = 만렙이 된 (날, 켜 둔 시간). 안 주면 지금"""
        if amount <= 0:
            return
        b = self.b
        if self.level >= b.max_level:
            self.reputation += amount
            return
        self.xp += amount
        level0 = self.level
        while self.level < b.max_level and self.xp >= b.xp_need[self.level]:
            self.xp -= b.xp_need[self.level]
            self.level += 1
            self.ability_points += b.points_per_level + (b.bonus_points if self.level % 10 == 0 else 0)
        if self.level != level0:
            self._assign_points()
        if self.level >= b.max_level:
            self.reputation += self.xp
            self.xp = 0
            self.max_at = when or (self.t_day, self.on_hours)

    def _assign_points(self):
        """받은 포인트를 빌드 순서대로 바로 찍는다 (Ability.add를 남은 만큼). 정비 지식이 바뀌면 다음 드랍을 새 확률로 다시 뽑음"""
        left = self.ability_points - sum(self.points.values())
        mech0 = self.points.get("mech", 0)
        for k in self.build:
            room = self.b.abilities[k][1] - self.points.get(k, 0)
            add = min(room, left)
            if add > 0:
                self.points[k] = self.points.get(k, 0) + add
                left -= add
        self.ab = self.b.ab_values(self.points)
        if self.points.get("mech", 0) != mech0:
            self.next_drop = self._geom()   # 기하분포는 기억이 없어서 다시 뽑아도 같음

    def hourly_net_all(self):
        """Company.hourly_net: 모든 트럭 시간당 내 돈 (직원 몫·세금 뗀 뒤, 급송 뺌) + 기업 계약 × (1 − 세율)"""
        return (sum(self.bt(t).hourly(t.star, t.tot, self._ab_of(t), (t.helper, self.stage)) for t in self.trucks)
                + self._contract_net(self.contract_hourly()))

    def _weekly_add(self, n):
        """주간 목표에 배송 n건 (Weekly.add_parcels): 처음 닿으면 돈(Weekly.reward_money) + 경험치, 몇 주차 무슨 요일인지 기록"""
        if self.v4 or n <= 0:
            return
        self.weekly += n
        if not self.weekly_done and self.weekly >= self.b.weekly_target:
            self.weekly_done = True
            reward = math.floor(self.hourly_net_all() * self.b.weekly_hours)
            self.weekly_money += reward
            self._income(reward)
            day = int(self.t_day + 1e-9)            # 0일부터
            self.weekly_log[day // 7 + 1] = day % 7 + 1
            self._add_xp(self.b.weekly_xp)

    def _set_bonus(self, bonus):
        """명장 보너스 셋 다 켜짐/꺼짐 (Visitor.master_bonuses_on)"""
        self.bonus = bonus

    def _pick_day(self, weekday):
        """예고 전화를 받고 고르는 요일: MASTER_DAY(토), 이미 지났으면 오늘 (PersonaPlayer: pick_today면 늘 오늘, v11 C34b D)"""
        return max(MASTER_DAY, weekday)

    def _week_tick(self, week, weekday, d):
        """Visitor.tick (v9 주간 방문, d = 0일부터 날짜): 주가 바뀌었으면 지난 주 방문이 안 끝났으면 놓침 → 새 주 NPC를 굴림 (처음이면 명장,
        아니면 쿨타임이 아닌 NPC 중 무게 비율, v9b). 가상 유저는 전화를 받으면 MASTER_DAY(토)를 고름 (이미 지났으면 오늘). --no-events면 안 고름.
        고른 날이면 방문 (그날 켜 둔 동안 효과)"""
        if not self.master or self.v4:
            return
        if week != self.visit_week:
            if self.visit_who and self.visit_status == "":
                self.visit_status = "no_call" if self.visit_pick < 0 else "no_show"
                self.missed += 1
            who = "master"
            if self.visit_who:
                can = [v for v in VISITOR_IDS if not 0 <= self.cooldown.get(v, -99) - week < self.b.cooldown_weeks[1]]
                r = self.rng.random() * sum(self.b.visitor_weights[v] for v in can)   # Visitor._roll_week: 무게 비율 (v9b)
                who = can[-1]
                for v in can:
                    r -= self.b.visitor_weights[v]
                    if r < 0:
                        who = v
                        break
            self.visit_week, self.visit_who, self.visit_pick, self.visit_status = week, who, -1, ""
            if who in COOLDOWN_IDS:
                self.cooldown[who] = week + self.rng.randint(*self.b.cooldown_weeks)
        if self.visit_status == "" and self.visit_pick < 0 and self.events_on:
            self.visit_pick = self._pick_day(weekday)
        if self.visit_status == "" and self.visit_pick == weekday:
            self._visit_now()

    def _visit_now(self):
        """Visitor._visit: 명장 → 보너스 셋 다 (v11 C32), 보험사 → 그날 퍼지면 수리 (v11 C54, _enhance), 부품상 → 고급 스페어. 효과는 그날 켜 둔 동안"""
        who = self.visit_who
        self.visit_status = "visited"
        self.visitor = who
        self.visits[who] += 1
        if who == "master":
            self.master_visits += 1
            self._set_bonus(True)
        elif who == "dealer":
            self.premium += self.b.dealer_spares
            self.premium_got += self.b.dealer_spares
            if self.games:   # v11 C7 복권 한 장 (Minigame.scratch_cards 한 장 = 상 확률대로)
                r = self.rng.random()
                prize = self.b.mini_prizes[-1]
                for pz in self.b.mini_prizes:
                    if r < pz[3]:
                        prize = pz
                        break
                    r -= pz[3]
                if prize[0] == "money":
                    money = math.floor(self.hourly_net_all() * prize[1] / 60.0)
                    self.scratch_money += money
                    self._income(money)
                else:
                    self.spares += prize[2]
                    self.scratch_spares += prize[2]

    def _holding(self, kind):
        """고른 날 전이라 그 NPC에 쓸 돈을 모으는 중인가: 명장(강화) / 마술사(세팅)"""
        if not self.hold or self.visit_status != "" or self.visit_pick <= self.weekday:
            return False
        w = self.visit_who
        if kind == "setting":
            return w == "magician"
        return w == "master"

    def _star_reached(self, star):
        """Driver.on_star_reached: 그 단계 이상의 보너스 단계 중 처음인 것마다 (어느 트럭이든)"""
        for m in self.b.milestones:
            if star >= m and m not in self.milestones_done:
                self.milestones_done.add(m)
                self._add_xp(self.b.milestone_xp)
        if not self.master and not self.v4 and star >= self.b.master_unlock:   # Master.check_unlock → 다음 tick에 그 주 전화 (명장)
            self.master = True
            d = int(self.t_day + 1e-9)
            self._week_tick(d // 7, self.weekday, d)

    def _quest_value(self, q):
        k = q["kind"]
        if k == "parcels":
            return self.parcels_total
        if k == "star":   # 트럭 중 가장 높은 단계
            return max(t.star for t in self.trucks)
        if k in ("setting_rolls", "rolls"):   # rolls = v11 C20 이름
            return self.rolls
        if k == "tickets_used":   # v11 C24 무료권으로 돌린 수
            return self.tickets_used
        if k == "fusions":   # v11 C65 합성한 수 (--no-fusion 이면 넘김: 안 그러면 할 일 줄이 여기서 멈춤)
            return self.fusions if self.b0.fusion else q["target"]
        if k == "setting_grade":
            return max(p["grade"] for t in self.trucks for p in t.parts.values())
        if k == "part_rolled":
            return 1 if q.get("part") in self.parts_rolled else 0
        if k == "spares_bought":
            return self.spares_bought
        if k in self.depot:
            return self.depot[k]
        if k == "level":
            return self.level
        if k == "agency":
            return 1 if self.stage >= 1 else 0
        if k == "helpers":
            return len(self.trucks) - 1
        if k == "long_jobs":   # v11 C15 끝낸 장거리 의뢰 수
            return self.lj_done
        if k == "contracts":
            return len(self.contracts)
        if k == "abilities":   # v9: 찍은 능력치 포인트 합
            return sum(self.points.values())
        if k in ("upgrades", "upgrades_bought"):    # v9: 물류센터 업그레이드 레벨 합 (= 산 수, v11 C20 이름)
            return sum(self.ups.values())
        if k == "boxes_opened":   # v11 C20 손으로 하는 할 일 (_hand)
            return self.box_seen
        if k == "map_open":
            return 1 if self.map_opened else 0
        if k == "minigames":
            return self.minigames
        if k == "small_minutes":   # 작은 창으로 바꾼 뒤 켜 둔 분 (게임은 프레임마다 Quest.note_small)
            return 0 if self.small_from is None else math.floor((self.on_hours - self.small_from) * 60.0 + 1e-6)
        if k == "junk_book":   # v9: 잡옵 도감 칸 수
            return len(self.junk_seen)
        if k == "chapter":     # v11 C9: 지금 장 (도시 진출 = 3)
            return self.stage + 1
        if k == "rank":        # v11 C9 Quest.value_of: 장 part에서 앞지른 라이벌 수 (지나간 장·1위 한 장은 전부, 아직 안 온 장은 0)
            ci = next(i for i, c in enumerate(self.b0.chapters) if c["id"] == q["part"])
            n = len(self.b0.chapters[ci]["rivals"])
            if self.stage > ci or ci + 1 in self.ch_first:
                return n
            if self.stage < ci:
                return 0
            mine = self.sales()
            return sum(1 for r in self.rival_vals(int(self.t_day) + 1) if r <= mine)
        raise ValueError(f"모르는 퀘스트 종류: {k}")

    def _quests(self):
        """찬 퀘스트를 차례대로 전부 끝낸다 (Quest.check를 프레임마다 부르는 것과 같음). 끝낸 수"""
        if self.v4:
            return 0
        done = 0
        qs = self.b.quests
        while self.quest_index < len(qs) and self._quest_value(qs[self.quest_index]) >= qs[self.quest_index]["target"]:
            q = qs[self.quest_index]
            self.quest_index += 1
            self._event("quest", q["id"])
            if self.b0.fusion and q["id"] == self.b0.fusion["gift"]["quest"]:   # v11 C65 확정 지급 (Quest._complete → Gear.give_gift)
                self._gift()
            self._income(q["money"])
            self._add_xp(q["xp"])
            done += 1
        return done

    def _deliver(self, n, hours=0.0, frac0=0.0, rate=0.0):
        """켜 둔 동안 배송 n건: 돈 + 경험치 + 스페어 드랍. hours·frac0·rate = 이번 구간 (만렙 시각을 나눠 잡을 때)"""
        b = self.b
        self.parcels_total += n
        when = None
        xpp = self._xpp()
        if self.level < b.max_level and xpp > 0 and rate > 0:
            k = math.ceil((b.xp_to_max[self.level] - self.xp) / xpp)   # 만렙이 되는 배송 번호
            if k <= n:
                t = min(hours, max(0.0, (k - frac0) / rate))
                when = (self.t_day + t / 24.0, self.on_hours + t)
        self._add_xp(n * xpp, when)
        self._income(n * self.b.money_per_parcel(self.star, self.tot, self.ab, cut=(False, self.stage)))
        self._weekly_add(n)
        while n >= self.next_drop:
            n -= self.next_drop
            self.spares += 1
            self.spares_dropped += 1
            self.next_drop = self._geom()
        self.next_drop -= n

    def _box_mult(self, kind):
        """Box._mult: 모든 트럭 줄 합 — 갈색 × (1 + 반송 택배), 분실물 × (1 + 분실물), 보물이 있으면 황금 말고 × 2"""
        tot = lambda op: sum(t.tot.get(op, 0.0) for t in self.trucks)
        m = 1.0 + (tot("return_box") if kind == "brown" else tot("lost_find") if kind == "lost" else 0.0)
        if kind != "lost" and BOOK_BONUS:   # v11 C22 Box.book_bonus: 상자 × drop, 황금은 × gold도
            drop, gold = self._book_bonus()
            m *= drop * (gold if kind == "gold" else 1.0)
        return m * (2.0 if kind != "gold" and tot("treasure") >= 1.0 else 1.0)

    def _book_step(self, n):
        return sum(1 for need in self.b0.box["book"][0] if n >= need)

    def _book_bonus(self):
        """Box.book_bonus: (1 + 앞 단계 수 × drop_per_step, 1 + 맥스 수 × gold_per_max)"""
        bk = self.b0.box["book"] if self.b0.box else None
        if bk is None:
            return 1.0, 1.0
        top = len(bk[0])
        st = [self._book_step(n) for n in self.book]
        return 1.0 + sum(min(x, top - 1) for x in st) * bk[1], 1.0 + sum(1 for x in st if x == top) * bk[2]

    def _book_add(self, n_junk, hourly, junk_minutes):
        """v11 C22 Box._book_add: 물건 기대 수 n_junk를 이어서 정수로 → 하나마다 20종 중 고르게, 맥스 전이면 +1, 맥스면 돈 (그 분).
        물건 전부가 단계 k에 처음 닿은 때를 book_all[k]에"""
        bk = self.b0.box["book"]
        self.book_acc += n_junk
        whole = math.floor(self.book_acc + 1e-9)
        self.book_acc -= whole
        top = bk[0][-1]
        for _ in range(whole):
            i = self.book_rng.randrange(len(self.book))
            if self.book[i] >= top:
                self._box_give(hourly * junk_minutes / 60.0, 0.0, 0.0, 0.0)
                continue
            self.book[i] += 1
            low = min(self._book_step(n) for n in self.book)
            for k in range(1, low + 1):
                self.book_all.setdefault(k, (self.on_hours, self.t_day))

    # ---------- v11 C65 부품 합성 (gear.gd) ----------
    def _glevel(self, p):
        row = self.gear[p]
        return next((g for g in range(4, 0, -1) if row[g] > 0), 0)

    def _regear(self):
        """Gear.value 를 모든 트럭 tot 에 (tier_g<칸>). 회사 전체"""
        gx = {}
        for p, (stat, vals) in self.b0.fusion["parts"].items():
            v = vals[self._glevel(p)]
            if v:
                gx["tier_g" + stat] = gx.get("tier_g" + stat, 0.0) + v
        if gx != self.gx:
            self.gx = gx
            for t in self.trucks:
                t.gx = gx
                t.tot = t._tot
        lv = [self._glevel(p) for p in self.gear]
        for g in (2, 3, 4):
            if max(lv) >= g and g not in self.g_first:
                self.g_first[g] = (self.on_hours, self.t_day, self.stage)
        if min(lv) == 4 and "all" not in self.g_first:
            self.g_first["all"] = (self.on_hours, self.t_day, self.stage)

    def _gift(self):
        g = self.b0.fusion["gift"]
        self.g_on = True
        self.gear[g["part"]][int(g["grade"])] += int(g["n"])
        self._gfuse()

    def _gwanted(self):
        """찾는 부품 = 적재함부터 json 차례로 졸업 안 한 첫 부품 (지시서: 유저는 적재함부터 차례로)"""
        return next((p for p in self.gear if self._glevel(p) < 4), "")

    def _gfuse(self):
        """유저는 모이면 바로 합성 (낮은 등급부터). 프로토가 되면 남은 아래 등급 매각"""
        fu = self.b0.fusion
        hourly = None
        for p, row in self.gear.items():
            for g in range(1, 4):
                while row[g] >= fu["n"]:
                    row[g] -= fu["n"]
                    row[g + 1] += 1
                    self.fusions += 1
                    self.g_fuse_at.append(self.on_hours)
                    if g + 1 == 4:
                        hourly = self.hourly_net_all() if hourly is None else hourly
                        m = sum(row[k] * hourly * fu["sell"][k] / 60.0 for k in range(1, 4))
                        row[1] = row[2] = row[3] = 0
                        self.g_money += m
                        self._income(m)
        self._regear()

    def _gear(self, hours):
        """Gear.on_time / apply_offline: hours = 켜 둔 시간 (꺼 둔 동안은 창고 시간까지 × 야간팀 비율). 간격마다 1개"""
        fu = self.b0.fusion
        if not fu or not self.g_on or hours <= 0:
            return
        self.g_clock += hours
        while True:
            mid = self.b0.chapters[self.stage]["id"]
            every = next(h for n, h in reversed(fu["steps"]) if self.g_drops >= n)   # Gear.drop_minutes
            if self.g_clock < every:
                return
            self.g_clock -= every
            self.g_drops += 1
            self.g_drop_at.append(self.on_hours)
            r, acc, grade = self.g_rng.random(), 0.0, 1
            for g in range(1, 4):
                if fu["grades"][mid][g] > 0:
                    grade = g
                    acc += fu["grades"][mid][g]
                    if r < acc:
                        break
            pool = [p for p in self.gear if self._glevel(p) < 4 and self._open(self.trucks[0], p)]
            if not pool:
                if all(self._glevel(p) == 4 for p in self.gear):   # 다 졸업: 매각 돈
                    m = self.hourly_net_all() * fu["sell"][grade] / 60.0
                    self.g_money += m
                    self._income(m)
                continue
            want = self._gwanted()
            if want in pool and (len(pool) == 1 or self.g_rng.random() < fu["share"]):
                p = want
            else:
                rest = [x for x in pool if x != want]
                p = rest[self.g_rng.randrange(len(rest))]
            self.gear[p][grade] += 1
            self._gfuse()

    def _boxes(self, hours, offline=False):
        """v11 C18 택배 보관함 (box.gd 기대값): 배송 hours시간 (켜 둔 1시간 = 1, 꺼 둔 동안 = 창고 시간까지 × 야간팀 비율)에 오는 상자를 바로 엶.
        돈 = 회사 시간당 내 돈 × 분 (_income), 무료권은 세팅 돌리기 1번씩 (_roll_price), 스페어는 소수를 이어서, 잡동사니는 이미 가진 몫만큼 돈,
        분실물은 늘 돌려줌 (돈 + 경험치). 첫 상자 = 배송 first.parcels건에 (무료권 + 돈). 한도·명장 호출권 쓰기는 뺌 (늘 엶, 호출권은 셈만).
        offline = 꺼 둔 hours (창고 시간까지 자른 것): json 모델은 × 야간팀 비율, STOP_BOX는 × off.
        STOP_BOX (v11 C18b): 종류 k 시간당 = 내 트럭 서는 집 / 시간 (Bal.stops × 3600 ÷ 평균 한 바퀴) × 그 노선 확률 × 무게 k ÷ 무게 합"""
        bx = self.b0.box
        if bx is None or not BOX_ON or hours <= 0:
            return
        hourly = self.hourly_net_all()
        sb = STOP_BOX or bx["stop"]   # 모듈 값(비교용)이 json box.per_stop보다 먼저
        if sb is None:
            rate = {k: per for k, (per, _) in bx["kinds"].items()} | {"lost": bx["lost"][0]}
            hours *= self.cap_rate()[1] if offline else 1.0
        else:
            t0 = self.trucks[0]
            bt = self.bt(t0)
            hit = bt.stops(t0.tot) * 3600.0 / bt.avg_lap_seconds(t0.star, t0.tot, self.ab) * sb["p"][bt.route]
            rate = {k: hit * w / sum(sb["w"].values()) for k, w in sb["w"].items()}
            hours *= sb["off"] if offline else 1.0
        if not self.box_first:
            if self.parcels_total < bx["first"]["parcels"]:
                return
            self.box_first = True
            self.box_opened += 1.0
            self._box_give(0.0, float(bx["first"]["tickets"]), 0.0, 1.0)   # v11 C24 처음 여는 상자 = 무료권만
        for k, (_, ev) in bx["kinds"].items():
            n = rate[k] * self._box_mult(k) * hours
            self.box_n[k] += n
            self.box_opened += n
            if bx["book"] is not None and ev["junk"] > 0.0:   # v11 C22 도감: 맥스 전 물건은 돈 아님
                self._book_add(n * ev["junk"], hourly, ev["junk_minutes"])
                minutes = ev["money"]
            else:
                junk_new = (bx["junk_n"] - self.box_junk) / bx["junk_n"] if bx["junk_n"] else 0.0
                self.box_junk += n * ev["junk"] * junk_new
                minutes = ev["money"] + ev["junk"] * (1.0 - junk_new) * ev["junk_minutes"]
            self._box_give(hourly * minutes / 60.0 * n, ev["ticket"] * n, ev["spare"] * n, n)
            self.box_calls += ev["master_call"] * n
        _, ret_min, ret_xp = bx["lost"]
        n = rate["lost"] * self._box_mult("lost") * hours
        self.box_n["lost"] += n
        self._box_give(hourly * ret_min / 60.0 * n, 0.0, 0.0, 0.0)
        self._add_xp(ret_xp * n)

    def _box_give(self, money, tickets, spares, boxes):
        self.box_money += money
        self._income(money)
        self.tickets += tickets
        self.tickets_got += tickets
        self.box_spare += spares
        self.box_spares += spares
        whole = math.floor(self.box_spare + 1e-9)
        self.box_spare -= whole
        self.spares += whole
        if self.on_hours < 2.0:
            self.box_2h += boxes

    def _roll_price(self, grade):
        """세팅 돌리기 1번 값: 큐브 무료권이 있으면 0 (Setting.try_roll: 무료권 먼저, v11 C18)"""
        return 0 if self.tickets >= 1.0 else self.b.roll_cost_now(grade)

    def _earn(self, hours):
        self._boxes(hours)
        self._gear(hours)
        rate = self.b.parcels_per_hour(self.star, self.tot, self.ab)
        if self.games:
            rate *= 1.0 + self.b.load_share(self.star, self.tot, self.ab)
        frac0 = self.frac
        total = frac0 + rate * hours + 1e-9
        n = math.floor(total)
        self.frac = total - n
        self._deliver(n, hours, frac0, rate)
        for t in self.trucks[1:]:   # 보조 트럭: 직원 몫·세금 뗀 평균 돈, 드랍은 평균값, v11 C56 그 기사 능력치·경험치
            b = self.bt(t)
            rate_t = b.parcels_per_hour(t.star, t.tot, t.ab)
            frac0 = t.frac
            total = t.frac + rate_t * hours + 1e-9
            k = math.floor(total)
            t.frac = total - k
            net = k * b.money_per_parcel(t.star, t.tot, t.ab, cut=(True, self.stage))
            self._income(net)
            t.earned += net
            if t.payback is None and t.earned >= t.price:
                t.payback = self.on_hours + hours - t.bought_on
            self.parcels_total += k
            self._weekly_add(k)
            self.carry += k * b.drop_chance(t.ab)
            self._helper_deliver_xp(t, k, hours, frac0, rate_t)
        rush = hours * self.b.rush_per_hour(self.star, self.tot, self.ab, self.accept, (False, self.stage),
                                            self.b.mini_route if self.games else 1.0)   # 급송 (평균, 내 트럭만)
        self.rush_money += rush
        self._income(rush)
        gross = self.contract_hourly() * hours   # 기업 계약 (Contract.tick: 세금 뗌, 직원 몫 없음)
        self.contract_gross += gross
        self._income(self._contract_net(gross))
        if hours > 0 and any(t.route == "long" for t in self.trucks):
            self.long_sent = True
        self.on_hours += hours
        self.t_day += hours / 24.0
        self._sign()
        self._quests()   # 배송 수·레벨 퀘스트 (게임은 advance마다)
        self._achievements()

    def _spend(self, amount, kind, mine=True):
        """mine = 내 트럭에 쓴 돈 (퍼진 뒤 회복 비용에 셈)"""
        self.money -= amount
        self.spent[kind] += amount
        self.spend_at.append(self.on_hours)
        if mine:
            for c in self.open_climbs:
                c[1] += amount

    # ---------- 세팅 ----------
    def _open(self, t, part):
        """Setting.unlocked: 그 트럭 단계 ≥ unlock_star 이고 회사 단계 ≥ unlock_stage"""
        return t.star >= self.b.unlock[part] and self.stage >= self.b.unlock_stage[part]

    def _roll_part(self):
        """돌릴 (트럭, 부품): 열린 것 중 등급이 가장 낮은 것 (같으면 트럭 번호 → json 순서). 없으면 None"""
        best = None
        for t in self.trucks:
            for p in self.b.parts:
                if self._open(t, p) and (best is None or t.parts[p]["grade"] < best[0].parts[best[1]]["grade"]):
                    best = (t, p)
        return best

    def _value(self, t, tot):
        ab = self._ab_of(t)
        v = max(self.base().hourly(t.star, tot, ab), self.bl.hourly(t.star, tot, ab)) if self._can_long(t) else self.bt(t).hourly(t.star, tot, ab)
        if self.b.needs_spare(t.star):
            v *= 1.0 + min(tot.get("engine_guard", 0.0), self.b.guard_cap)
        return v

    def _roll(self, tr, part):
        """Setting.try_roll + choose (값이 같거나 높으면 새 것)"""
        b, rng = self.b, self.rng
        p = tr.parts[part]
        g = p["grade"]
        cost = self._roll_price(g)
        if self.tickets >= 1.0:
            self.tickets -= 1.0
            self.tickets_used += 1.0
        magic = self.visitor == "magician"
        self.magic_rolls += 1 if magic else 0
        self.set_money -= cost
        self.spent["setting"] += cost
        self.spend_at.append(self.on_hours)
        self.rolls += 1
        self.parts_rolled.add(part)
        up = False
        if g < b.max_grade:
            if b.ceiling[g] > 0:   # Setting.try_roll: 0 = 천장 없음 (카운터 안 셈, 확률로만)
                p["counters"][g] += 1
            if b.ceiling[g] > 0 and p["counters"][g] >= b.ceiling[g]:
                up = True
            elif rng.random() < b.up_chance_now(g, magic):
                up = True
            if up:
                p["counters"][g] = 0
        ng = g + 1 if up else g
        lines = []
        for k in range(b.lines_by_grade[ng]):   # v11 C11 Setting.try_roll: 첫째 줄 = 부품 등급, 그 뒤 줄은 line_keep로 부품 등급 아니면 한 단계 아래
            lg = ng if k == 0 or ng == 0 or rng.random() < b.line_keep else ng - 1
            sp = lg == ng and not any(b.options[op]["kind"] == "special" for op, _ in lines)   # v11 C13 특수: 부품 등급 줄, 1줄까지
            cum, ids, total = b.draw_table[(part, lg, self.stage, sp)]
            lines.append((ids[min(len(ids) - 1, bisect.bisect_right(cum, rng.random() * total))], lg))
        ops = [op for op, _ in lines]
        for op, lg in lines:   # 잡옵 도감 (Stats.see_lines: 결과에 나온 순간, 고르기 전. 칸 = 줄 등급, 세 줄 같으면 부품 등급)
            if b.options[op]["kind"] == "junk":
                self.junk_seen.add((op, lg))
                if ops.count(op) >= 3:
                    self.junk_triples.add((op, ng))
        new_parts = dict(tr.parts)
        new_parts[part] = {"grade": ng, "lines": lines, "counters": p["counters"]}
        new_tot = {**b.totals(new_parts), **tr.fx}   # v11 C38 구간 덤은 세팅과 상관없이 붙음 (비교도 같이)
        if up or self._value(tr, new_tot) >= self._value(tr, tr.tot):
            p["grade"], p["lines"] = ng, lines
            tr.tot = new_tot

    def _settings(self):
        if not self.setting or self._holding("setting"):
            return
        while True:
            tp = self._roll_part()
            cost = None if tp is None else self._roll_price(tp[0].parts[tp[1]]["grade"])
            if tp is None or self.set_money < cost:
                return
            ticket = self.tickets >= 1.0
            self._roll(*tp)
            if cost <= 0 and not ticket:
                return   # 공짜 돌리기면 살펴볼 때 1번만 (끝없이 돌지 않게. 무료권은 다 쓸 때까지)

    # ---------- 살펴보기 ----------
    def act(self, day):
        """살펴보기 1번: 퀘스트 → 창업·보조 트럭 → 세팅 → 창고·야간팀 → 강화. 그사이 끝난 퀘스트가 있으면 (보상 돈으로) 한 번 더.
        v11 C58 덧 2 헤매는 유저: 강화를 보조 트럭보다 먼저 (돈이 남을 때만 보조 트럭), 보조 기사 포인트는 하루 첫 살펴보기에 절반까지"""
        if WANDER is not None and self.stage >= 2 and math.floor(self.t_day) != self.wander_day:
            self.wander_day = math.floor(self.t_day)
            for t in self.trucks[1:]:
                self._assign_helper(t, 0.5)
        while True:
            self._sign()
            self._hand()
            self._quests()
            self._buy_for_quest()
            self._found()
            self._chapter_check()
            if WANDER is not None:
                self._enhance(day)
            self._buy_helpers()
            self._settings()
            self._buy_depot()
            self._buy_ups()
            self._buy_wraps()
            self._enhance(day)
            self._pick_routes()
            self._achievements()
            if not self._quests():
                return

    def _enhance_target(self):
        """누를 트럭: 단계가 가장 낮은 트럭 (같으면 번호가 앞 = 내 트럭 먼저). 전부 최고 단계면 None"""
        live = [t for t in self.trucks if t.star < self.b.max_star]
        return min(live, key=lambda t: t.star) if live else None

    def _enhance(self, day):
        """누를 수 있는 동안 계속 강화 (단계가 가장 낮은 트럭부터). 스페어(보통 + 고급)가 없으면 필요할 때 1개만 삼 (수리 날도).
        v11 C54 보험사 날 퍼지면 돈(강화비 낸 뒤) ≥ 수리비면 수리비를 내고 단계 그대로"""
        b = self.b
        if self._holding("enhance"):
            return
        while True:
            t = self._enhance_target()
            if t is None:
                return
            mine = t is self.trucks[0]
            if b.needs_spare(t.star) and self.spares + self.premium == 0:
                if self.money < b.spare_price:
                    return
                self._spend(b.spare_price, "spare", mine)
                self.spares += 1
                self.spares_bought += 1
                continue
            cost = b.cost_now(t.star, self.bonus, t.tot.get("tier_cut", 0.0))
            if self.money < cost:
                return
            self._spend(cost, "engine", mine)
            self.presses += 1
            r = self.rng.random()            # Enhance.decide_chances: 성공 → 퍼짐 → 실패 순서
            d = b.destroy_chance(t.star, t.tot, self.bonus)
            s = b.success_chance(t.star, d, self.bonus)
            if r < s:
                t.star += 1
                if self.bonus and t.star < b.max_star and self.rng.random() < b.bonuses["double_step"]:
                    t.star += 1
                    self.doubles += 1
                t.retier(b)                  # v11 C38 Tier.note
                self.best = max(self.best, self.star)
                first = next((k for k in range(b.max_star) if b.needs_spare(k)), b.max_star)   # Enhance.first_risky_star (+18)
                if self.best_any < first <= t.star:   # v11 C61 첫 퍼짐 보호: 스페어 1개, 한 번
                    self.spares += 1
                self.best_any = max(self.best_any, t.star)
                self._star_reached(t.star)
                self._close_climbs(day)
                self._settings()             # ECU가 열렸을 수 있음
            elif r < s + d:
                fix = b.repair_cost(t.star)
                if self.visitor == "insurer" and 0 < fix <= self.money:   # v11 C54 보험사 수리 (단계 유지, 스페어 안 씀)
                    self._spend(fix, "repair", mine)
                    self.saved += 1
                    continue
                if mine:
                    self.destroys += 1
                    self.open_climbs.append([t.star, 0, day])
                else:
                    self.helper_destroys += 1
                to = b.drop_to               # Enhance.force_destroy: 고급 스페어 먼저 (+17)
                if self.premium > 0:
                    self.premium -= 1
                    self.premium_used += 1
                    to = b.premium_drop_to
                else:
                    self.spares -= 1
                t.star = min(t.star, to)

    def _close_climbs(self, day):
        still = []
        for target, spent, start in self.open_climbs:
            if self.star >= target:
                self.climbs.append((target, spent / self.daily(target), day - start))
            else:
                still.append([target, spent, start])
        self.open_climbs = still

    def _hours_until(self, need, per_parcel, rate):
        """need원을 모으는 데 걸리는 시간 (배송 1건에 per_parcel원씩)"""
        if need <= 0:
            return 0.0
        if per_parcel <= 0 or rate <= 0:
            return math.inf
        return max(0.0, math.ceil(need / per_parcel) - self.frac) / rate

    def next_wait(self):
        """다음에 살펴볼 때까지 (강화·스페어, 세팅 돌리기, 창고·야간팀, 창업, 보조 트럭이 될 때까지) 몇 시간.
        돈 속도 = 내 트럭 배송 1건마다 (내 트럭 1건 내 돈 + 보조 트럭 시간당 내 돈 ÷ 내 트럭 시간당 배송). 급송 뺌.
        v11 C20: 지금 차례가 손으로 하는 할 일(상자 열기·지도·미니게임·작은 창으로 바꾸기)이면 0 (다음 칸에 봄)"""
        q = self.b.quests[self.quest_index] if not self.v4 and self.quest_index < len(self.b.quests) else {}
        if q.get("kind") in ("boxes_opened", "map_open", "minigames") or (q.get("kind") == "small_minutes" and self.small_from is None):
            return 0.0
        b = self.b
        rate = b.parcels_per_hour(self.star, self.tot, self.ab)
        pay = b.money_per_parcel(self.star, self.tot, self.ab, cut=(False, self.stage))
        if rate > 0:
            pay += (sum(self.bt(t).hourly(t.star, t.tot, t.ab, (True, self.stage)) for t in self.trucks[1:])
                    + self._contract_net(self.contract_hourly())) / rate
        save = self.save if self._saving() else 0.0
        keep = pay * (1.0 - self.share)
        pool = keep * (1.0 - save)
        wait = math.inf
        t = None if self._holding("enhance") else self._enhance_target()
        if t is not None:
            if b.needs_spare(t.star) and self.spares + self.premium == 0:
                price = b.spare_price
            else:
                price = b.cost_now(t.star, self.bonus, t.tot.get("tier_cut", 0.0))
            wait = self._hours_until(price - self.money, pool, rate)
        tp = self._roll_part() if self.setting and not self._holding("setting") else None
        if tp is not None:
            wait = min(wait, self._hours_until(self._roll_price(tp[0].parts[tp[1]]["grade"]) - self.set_money,
                                               pay * self.share, rate))
        for nxt in (self._depot_next(), self._quest_buy(), self._helper_next() if self.helpers_on else None, self._up_next(), self._wrap_next()):
            if nxt is not None:
                wait = min(wait, self._hours_until(nxt[1] - self.money, pool, rate))
        if save > 0:
            wait = min(wait, self._hours_until(b.agency_price - self.fund - self.money, keep, rate))   # 자금 + 강화 몫 (둘 다 쌓임)
        return wait

    # --- v11 C10 페르소나 고리 (PersonaPlayer가 바꿈. 기본 = 하루 H시간, 0시부터 살펴봄, CHECK_HOURS 칸) ---
    def day_hours(self, day):
        return self.H

    def finished(self):
        """True면 그날 끝에서 멈춤 (페르소나 표: 시즌 1 엔딩 뒤는 안 봄)"""
        return False

    def first_look(self, H):
        return 0.0

    def look_after(self, h, w, H, chk):
        """방금 h에 살펴봤고 다음 살 것까지 w시간 → 다음에 살펴볼 켜 둔 시간 (H 이상이면 그날 안 봄)"""
        nh = h + w
        if nh != math.inf:
            nh = max(h + chk, math.ceil(nh / chk - 1e-9) * chk)
        if self.step:
            nh = min(nh, h + self.step)
        return nh

    def run(self, days=SIM_DAYS):
        b = self.b
        snap_set = set(SNAP_DAYS)
        chk = self.step or CHECK_HOURS
        for day in range(1, days + 1):
            h = 0.0
            self.t_day = day - 1
            self.weekday = (day - 1) % 7                 # 1일째 = 월요일
            H = self.day_hours(day)
            if self.weekday == 0:                        # 새 주: 주간 목표 0 (Weekly)
                self.weekly = 0
                self.weekly_done = False
            self._week_tick((day - 1) // 7, self.weekday, day - 1)   # Master.tick → Visitor.tick (가상 유저는 매일 켬)
            h0 = min(self.first_look(H), H)
            if h0 > 0:   # 켜 두고 안 보는 시간 (p2a)
                self._earn(h0)
                self._chapter_check()
                h = h0
            while h < H:
                self.act(day - 1 + h / 24)
                w = self.next_wait()
                if self.rank1_day is None:
                    self.waits.append((self.on_hours, w, self.stage + 1))
                nh = self.look_after(h, w, H, chk)
                if nh >= H:
                    self._earn(H - h)
                    self._chapter_check()
                    h, H = H, max(H, self.H)   # v11 C17 받은 의뢰를 끝까지 켜 둠 (PersonaPlayer가 self.H를 늘림)
                    continue
                self._earn(nh - h)
                self._chapter_check()
                h, H = nh, max(H, self.H)
            if H > 0:
                self._shift_end()
            self.daily_log[day] = self.daily_all()
            if self.finished():
                break
            if self.stage >= 1:
                sales = self.sales()
                self.sales_log[day] = sales
                self.rival_log[day] = self.rival_vals(day)
            if day in snap_set:
                self.snaps[day] = {
                    "star": self.star, "best": self.best, "destroys": self.destroys,
                    "money": self.money + self.set_money, "spares": self.spares,
                    "grades": {p: (self.parts[p]["grade"] if self._open(self.trucks[0], p) else -1) for p in b.parts},
                    "stage": self.stage, "stars": [t.star for t in self.trucks], "sales": self.sales(),
                    "spent": dict(self.spent), "hourly": b.hourly(self.star, self.tot, self.ab), "tot": dict(self.tot),
                    "points": dict(self.points),
                    "saved": self.saved, "premium": self.premium, "weekly_money": self.weekly_money,
                    "master": self.master,
                    "level": self.level, "depot": dict(self.depot), "quests": self.quest_index,
                    "routes": [t.route for t in self.trucks], "contracts": len(self.contracts),
                    "truck_tots": [dict(t.tot) for t in self.trucks], "truck_stars": [t.star for t in self.trucks],
                    "contract_hourly": self.contract_hourly(), "net_all": self.hourly_net_all(),
                    "contract_net": self._contract_net(self.contract_hourly()), "reputation": self.reputation,
                    "ach": len(self.ach_done), "ups": sum(self.ups.values()),
                }
            self._set_bonus(False)                       # 꺼둔 동안은 보너스·급송·특별 NPC 효과 없음
            self.visitor = ""
            money, parcels, parcels0 = 0, 0, 0
            # v11 C14 안 켜는 날(H = 0): 어제 끈 때부터 이어서 꺼 둔 것 → 창고 시간까지 남은 몫만 더 (보통 0)
            prev = getattr(self, "away", 0.0)
            self.away = prev + 24.0 if H <= 0 else 24.0 - H
            off_h = self.away if H > 0 else max(0.0, min(self.away, self.cap_rate()[0]) - min(prev, self.cap_rate()[0]))
            for t in self.trucks:   # Trip.apply_offline: 트럭마다 (그 트럭 노선 숫자로) floor한 번 돈 → 직원 몫·세금 뗌
                bt = self.bt(t)
                g, n_t = bt.offline(t.star, t.tot, off_h, *self.cap_rate(), self._ab_of(t))
                money += bt.split(g, t.helper, self.stage)[2]
                parcels += n_t
                self.carry += n_t * b.drop_chance(self._ab_of(t))
                if t is self.trucks[0]:
                    parcels0 = n_t
                else:   # v11 C56 그 트럭 기사 노하우 (만렙 시각은 켜 둔 시간이 끝난 때로)
                    self._helper_add_xp(t, b.offline_xp(n_t, t.ab, self._helper_xpp()))
            cap_h, night = self.cap_rate()
            self._boxes(min(off_h, cap_h), True)   # v11 C18 Box.apply_offline (3분 미만은 0: 하루 단위라 늘 넘음)
            self._gear(min(off_h, cap_h) * night)   # v11 C65 Gear.apply_offline (창고 시간까지 × 야간팀 비율)
            cg, cn = self._contract_offline(off_h)   # 기업 계약 (Contract.offline)
            self.contract_gross += cg
            self._income(money + cn)
            self.off_earned += money + cn
            self.parcels_total += parcels
            self._weekly_add(parcels)
            self._add_xp(b.offline_xp(parcels0, self.ab, self._xpp()))   # 노하우, 내 트럭만 (만렙 시각은 켜 둔 시간이 끝난 때로)
            self._sign()
            whole = math.floor(self.carry)
            self.carry -= whole
            self.spares += whole
            self.spares_dropped += whole
            self.rep_day[day] = self.reputation
        return self


def simulate(b, hours, n, seed, setting, v4=False, build=DEFAULT_BUILD, style=DEFAULT_STYLE, accept=RUSH_ACCEPT, save=SAVE_SHARE,
             events=True, hold=True, helpers=True, games=False):
    master = random.Random(seed)
    return [Player(b, hours, random.Random(master.random()), setting, v4, build, style, accept, save, events, hold, helpers, games).run()
            for _ in range(n)]


def pct(xs, q):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(q * len(xs)))]


def won(v):
    """돈을 1.2만 / 3.4억 / 1.2조 꼴로 (게임 돈 표기와 비슷하게, 표 읽기용)"""
    for unit, name in ((10 ** 12, "조"), (10 ** 8, "억"), (10 ** 4, "만")):
        if abs(v) >= unit:
            x = v / unit
            return f"{x:.1f}{name}" if x < 100 else f"{x:,.0f}{name}"
    return f"{v:,.0f}"


def share_of(spent, kind):
    total = sum(spent.values())
    return spent[kind] / total if total > 0 else 0.0


def setting_share(spent):
    total = sum(spent.values())
    return spent["setting"] / total if total > 0 else 0.0


# ======================= 출력 =======================
def table(b):
    tot = {}
    lv1 = b.lv1_offline()
    print("=" * 100)
    print(f"■ 단계별 표 (balance.json v{b.version}, 세팅 없음)  배송 1건 {b.parcel_pay(tot)}원 = 단가 {b.unit_price} − 기름값 "
          f"{roundi(b.unit_price * b.fuel_rate)} − 정비비 {roundi(b.unit_price * b.maint_rate)}, 한 바퀴 {b.cargo(tot):g}건")
    print("=" * 100)
    print("  단계 | 출력 |  한 바퀴 초 | 한 바퀴 수입 |    시간당 수입 | 하루(2.5h) | 하루(8h) |      강화 비용 | 비용÷시간당")
    for s in range(b.max_star + 1):
        mark = "◀" if s in TABLE_STARS else " "
        cost = b.enhance_cost(s) if s < b.max_star else None
        cost_txt = f"{cost:>14,}" if cost is not None else f"{'-':>14}"
        hrs_txt = f"{cost / b.hourly(s, tot):8.1f}시간" if cost is not None else f"{'-':>12}"
        print(f"  {mark}+{s:<2} | {b.power(s):>4} | {b.lap_seconds(s, tot):>11.4f} | {b.lap_income(tot):>11,.0f} | "
              f"{b.hourly(s, tot):>14.4f} | {won(b.daily_income(s, tot, 2.5, *lv1)):>10} | {won(b.daily_income(s, tot, 8.0, *lv1)):>8} | "
              f"{cost_txt} | {hrs_txt}")
    print("  ◀ = C1 테스트(test_trip.gd test_lap_numbers_match_formula)가 찍는 단계. 시간당 수입이 같아야 함")
    print(f"  스페어 {b.spare_price:,}원 고정, 배송마다 {b.spare_chance * 100:g}% 드랍. "
          f"꺼둔 동안 (하루 열은 창고·야간팀 Lv1) 최대 {lv1[0]:g}시간 × {lv1[1] * 100:g}%, {b.ignore_under:g}초 미만 무시")
    print("  창고 확장: " + " → ".join(f"{h:g}시간" for h in b.depot_values["warehouse"])
          + "  가격 " + " / ".join(won(x) for x in b.depot_prices["warehouse"][:b.depot_buyable["warehouse"] - 1])
          + f" (Lv{b.depot_buyable['warehouse']}까지, 대리점 전)")
    print("  야간 배송팀: " + " → ".join(f"{r * 100:g}%" for r in b.depot_values["night"])
          + "  가격 " + " / ".join(won(x) for x in b.depot_prices["night"][:b.depot_buyable["night"] - 1]))
    print(f"  세팅 돌리기 1번: " + " / ".join(f"{GRADE_NAMES[g]} {won(c)}" for g, c in enumerate(b.roll_cost)))
    print(f"  팁: 배송마다 {b.tip_base * 100:g}% (+ 친절), 팁 = 단가 × {b.tip_rate:g} (기름값·정비비 안 뗌). "
          f"시간당 수입에는 평균 {b.tip_chance() * b.tip_pay():g}원/건이 들어감. 한 바퀴 수입 칸은 팁·대형·VIP 뺌 (보통 배송)")
    (lu, lm, ls), (vu, vm, vs) = b.special["large"], b.special["vip"]
    print(f"  대형 +{lu}부터 ×{lm:g} 몫 {ls * 100:g}%, VIP +{vu}부터 ×{vm:g} 몫 {vs * 100:g}% → 배송 1건 평균 배수 "
          + ", ".join(f"+{s} ×{sum(m * sh for m, sh in b.kind_shares(s)):.4g}" for s in (14, lu, vu)) + " (시간당 수입 칸에 들어감)")
    print(f"  급송: 벨 {b.rush_min:g}~{b.rush_max:g}분, 받으면 다음 {b.rush_parcels}건 ×{b.rush_mult:g} (시간당 칸에는 안 들어감). "
          f"주간 목표 {b.weekly_target:,}건 → 돈(시간당 내 돈 × {b.weekly_hours:g}) + 경험치 {b.weekly_xp:,}. "
          f"명장·특별 NPC +{b.master_unlock}부터, 보험사 수리비 = min(기본 비용 × {b.repair_mult:g}, 다시 올라오는 평균 × {b.repair_cap_share:g})")
    print()
    print("■ 능력치 하나만 최대일 때 시간당 수입 (세팅 없음, 창고·야간팀 Lv1. 수입이 아닌 노하우·정비 지식은 효과만)")
    print("  능력치 (최대) |   효과   | " + " | ".join(f"+{s} 시간당 (차이)" for s in ABILITY_STARS))
    for k, (per, mx) in b.abilities.items():
        ab = b.ab_values({k: mx})
        cells = []
        for s in ABILITY_STARS:
            h0, h1 = b.hourly(s, tot), b.hourly(s, tot, ab)
            cells.append(f"{won(h1):>8} ({(h1 / h0 - 1) * 100:+5.1f}%)")
        print(f"  {ABILITY_NAMES.get(k, k):<6} {mx:>2}포인트 | {per * mx * 100:6.1f}% | " + " | ".join(cells))
    print()


def report(b, label, hours, players, seed, compare=None, v4=None, build=DEFAULT_BUILD, style=DEFAULT_STYLE, accept=RUSH_ACCEPT,
           save=SAVE_SHARE, events=True, hold=True, helpers=True, games=False):
    n = len(players)
    lv1 = b.lv1_offline()
    target = TARGETS.get(hours)
    setting = players[0].setting
    print("=" * 100)
    print(f"■ {label}: 하루 {hours:g}시간 켜 둠, {24 - hours:g}시간 꺼 둠 (창고·야간팀 Lv1 {lv1[0]:g}시간 × {lv1[1] * 100:g}%에서 시작, "
          f"하루 수입의 {DEPOT_DAYS:g}배 이하면 삼), "
          f"{n:,}명, seed {seed}, " + (f"세팅 있음 (번 돈의 {(SETTING_SHARE if WANDER is None else WANDER) * 100:g}%)" if setting else "세팅 없음")
          + (", 헤매는 유저 (--wander: 강화를 보조 트럭보다 먼저, 보조 기사 포인트 하루 한 번·절반)" if WANDER is not None else "")
          + f", 능력치 빌드 {BUILDS[build][0]}({build}), 명장 {STYLES[style]}({style}), 급송 받는 비율 {accept * 100:g}%"
          + f", 창업 자금 {save * 100:g}%"
          + (", 주간 방문 전부 놓침(--no-events)" if not events else ("" if hold else ", 방문 날까지 안 모음(--no-hold)"))
          + ("" if helpers else ", 보조 트럭 안 삼(--no-helpers)")
          + (", 미니게임 매번 다 함(--minigames)" if games else "")
          + (f"  — 목표 30일 +{target}" if target else ""))
    print("=" * 100)
    report_chapters(b, players, hours)
    report_helper_drivers(b, players)
    print("    날짜 | 지금 단계 중앙값 [하위 10% ~ 상위 10%] | 최고 도달(참고) | 퍼짐 평균 | 시간당 수입 중앙값 | 쓴 돈 중 세팅 | 스페어 "
          "| 기사 Lv | 퀘스트")
    for d in SNAP_DAYS:
        cur = [p.snaps[d]["star"] for p in players]
        best = [p.snaps[d]["best"] for p in players]
        mark = " ← 30일 (참고. 판정은 위 장 판정)" if d == JUDGE_DAY else ""
        if d == JUDGE_DAY and target:
            gap = st.median(cur) - target   # 넘쳐도 "맞음"이 아님 (목표는 그 단계. v5b부터 빠름도 표시)
            mark += f" (목표 +{target}: {'맞음' if gap == 0 else (f'빠름 +{gap:g}' if gap > 0 else f'모자람 {gap:g}')})"
        print(f"    {d:>3}일 |        +{st.median(cur):<4g} [+{pct(cur, 0.1):<2} ~ +{pct(cur, 0.9):<2}]"
              f"            |     +{st.median(best):<4g}      |  {st.mean(p.snaps[d]['destroys'] for p in players):6.2f}   | "
              f"{won(st.median(p.snaps[d]['hourly'] for p in players)):>17} | "
              f"{st.median(setting_share(p.snaps[d]['spent']) for p in players) * 100:11.1f}% | "
              f"{st.median(p.snaps[d]['spares'] for p in players):>5g} | "
              f"{st.median(p.snaps[d]['level'] for p in players):>7g} | {st.median(p.snaps[d]['quests'] for p in players):>4g}/{len(b.quests)}{mark}")
    if compare is not None:
        cur_c = [p.snaps[JUDGE_DAY]["star"] for p in compare]
        cur = [p.snaps[JUDGE_DAY]["star"] for p in players]
        hr_c = st.median(p.snaps[JUDGE_DAY]["hourly"] for p in compare)
        hr = st.median(p.snaps[JUDGE_DAY]["hourly"] for p in players)
        print(f"  ▶ 세팅 없음과 비교 (같은 seed, {JUDGE_DAY}일째): 지금 단계 중앙값 세팅 있음 +{st.median(cur):g} / 없음 +{st.median(cur_c):g}, "
              f"하위 10% +{pct(cur, 0.1)} / +{pct(cur_c, 0.1)}, 시간당 수입 중앙값 {won(hr)} / {won(hr_c)} ({(hr / hr_c - 1) * 100:+.1f}%)")
    if v4 is not None:
        cur_4 = [p.snaps[JUDGE_DAY]["star"] for p in v4]
        cur = [p.snaps[JUDGE_DAY]["star"] for p in players]
        print(f"  ▶ v4 숫자와 비교 (꺼둔 동안 {V4_OFFLINE[0]:g}시간 × {V4_OFFLINE[1] * 100:g}% 고정, 창고·야간팀·퀘스트 없음, 같은 seed, "
              f"{JUDGE_DAY}일째): 지금 단계 중앙값 v5 +{st.median(cur):g} / v4 +{st.median(cur_4):g}"
              + (f" (목표 +{target})" if target else "")
              + f", 하위 10% +{pct(cur, 0.1)} / +{pct(cur_4, 0.1)}, 상위 10% +{pct(cur, 0.9)} / +{pct(cur_4, 0.9)}")

    judge = [p.snaps[JUDGE_DAY]["star"] for p in players]
    print(f"\n  ▶ {JUDGE_DAY}일째 지금 단계 분포")
    for s in range(min(judge), max(judge) + 1):
        k = sum(1 for x in judge if x == s)
        if k:
            print(f"    +{s:<2} {k / n * 100:5.1f}% {'█' * round(k / n * 100)}")

    if setting:
        print(f"\n  ▶ 부품별 등급 분포 (잠김 = 그 부품이 아직 안 열림)")
        print("    날짜 | 부품      |   잠김 |   " + " | ".join(f"{g:>6}" for g in GRADE_NAMES))
        for d in GRADE_DAYS:
            for part in b.parts:
                grades = [p.snaps[d]["grades"][part] for p in players]
                cells = [sum(1 for g in grades if g == k) / n * 100 for k in range(-1, b.max_grade + 1)]
                print(f"    {d:>3}일 | {part:<9} | {cells[0]:5.1f}% | " + " | ".join(f"{c:7.1f}%" for c in cells[1:]))
        print("    세팅 효과 합 평균 (30일 / 90일): " + ", ".join(
            f"{e} {st.mean(p.snaps[30]['tot'].get(e, 0.0) for p in players) * 100:.1f}% / "
            f"{st.mean(p.snaps[90]['tot'].get(e, 0.0) for p in players) * 100:.1f}%" for e in EFFECTS))
        print(f"    {SIM_DAYS}일 동안 돌리기 {st.median(p.rolls for p in players):,.0f}번 (중앙값)")
        for d in GRADE_DAYS:   # v9c S6: 내 트럭 부품 중 레이싱 이상
            k = [sum(1 for g in p.snaps[d]["grades"].values() if g >= 3) for p in players]
            print(f"    {d}일째 레이싱 이상 부품 수 (내 트럭): 평균 {st.mean(k):.2f}개, 중앙값 {st.median(k):g}, "
                  + ", ".join(f"{c}개 {sum(1 for x in k if x == c) / n * 100:.0f}%" for c in range(max(k) + 1)))

    # --- v5: 기사 레벨·물류센터·퀘스트 ---
    reached = [p.max_at for p in players if p.max_at is not None]
    lv = [p.snaps[JUDGE_DAY]["level"] for p in players]
    print(f"\n  ▶ 기사 레벨 (만렙 {b.max_level})")
    if reached:
        days = [r[0] for r in reached]
        on = [r[1] for r in reached]
        print(f"    만렙까지: {SIM_DAYS}일 안에 {len(reached) / n * 100:.1f}% 도달 (못 감 {(n - len(reached)) / n * 100:.1f}%). "
              f"도달한 사람 중앙값 {st.median(days):.1f}일 [{pct(days, 0.1):.1f} ~ {pct(days, 0.9):.1f}], "
              f"켜 둔 시간 {st.median(on):.1f}시간 [{pct(on, 0.1):.1f} ~ {pct(on, 0.9):.1f}]")
    else:
        print(f"    만렙까지: {SIM_DAYS}일 안에 아무도 못 감 (100%)")
    print(f"    {JUDGE_DAY}일째 기사 레벨 중앙값 {st.median(lv):g} [하위 10% {pct(lv, 0.1)} ~ 상위 10% {pct(lv, 0.9)}]")
    if BUILDS[build][1]:
        pts = {}
        for p in players:
            for k, v in p.snaps[JUDGE_DAY]["points"].items():
                pts.setdefault(k, []).append(v)
        print(f"    {JUDGE_DAY}일째 찍은 능력치 중앙값: " + ", ".join(
            f"{ABILITY_NAMES.get(k, k)} {st.median(v + [0] * (n - len(v))):g}" for k, v in pts.items()))
    print(f"\n  ▶ 물류센터 {JUDGE_DAY}일째 레벨 분포 (규칙: 가격 ≤ 하루 수입 × {DEPOT_DAYS:g}이면 창고 → 야간팀 순서로 삼)")
    for kind, name in DEPOT_KINDS:
        levels = [p.snaps[JUDGE_DAY]["depot"][kind] for p in players]
        top = len(b.depot_values[kind])
        unit = (lambda v: f"{v:g}시간") if kind == "warehouse" else (lambda v: f"{v * 100:g}%")
        print(f"    {name:<5} " + " | ".join(f"Lv{k}({unit(b.depot_values[kind][k - 1])}) {sum(1 for x in levels if x == k) / n * 100:5.1f}%"
                                         for k in range(1, top + 1)))
    print(f"    쓴 돈 중 창고·야간팀 ({JUDGE_DAY}일째 중앙값) {st.median(share_of(p.snaps[JUDGE_DAY]['spent'], 'depot') for p in players) * 100:.1f}%")
    qs = [p.snaps[JUDGE_DAY]["quests"] for p in players]
    stuck = {}
    for x in qs:
        if x < len(b.quests):
            stuck[b.quests[x]["id"]] = stuck.get(b.quests[x]["id"], 0) + 1
    top_stuck = sorted(stuck.items(), key=lambda kv: -kv[1])[:3]
    print(f"\n  ▶ 퀘스트 ({JUDGE_DAY}일째): 끝낸 수 중앙값 {st.median(qs):g}/{len(b.quests)}, 다 끝냄 {sum(1 for x in qs if x >= len(b.quests)) / n * 100:.1f}%"
          + (", 지금 차례 많은 것: " + ", ".join(f"{k} {v / n * 100:.0f}%" for k, v in top_stuck) if top_stuck else ""))

    # --- v6b: 주간 목표·쿠폰·명장·보험·급송 ---
    print(f"\n  ▶ 주간 배송 목표 {b.weekly_target:,}건 (1일째 = 월요일): 주차별 채운 비율 · 채운 요일 중앙값 (1 = 월 … 7 = 일). "
          f"보상 돈 합 중앙값 {JUDGE_DAY}일 {won(st.median(p.snaps[JUDGE_DAY]['weekly_money'] for p in players))} / "
          f"{SIM_DAYS}일 {won(st.median(p.weekly_money for p in players))}")
    cells = []
    for w in range(1, SIM_DAYS // 7 + 1):
        days = [p.weekly_log[w] for p in players if w in p.weekly_log]
        cells.append(f"{w}주 {len(days) / n * 100:3.0f}%" + (f"·{st.median(days):g}일" if days else ""))
    for i in range(0, len(cells), 7):
        print("    " + " | ".join(cells[i:i + 7]))
    j = [p.snaps[JUDGE_DAY] for p in players]
    print(f"  ▶ 명장·특별 NPC·보험사 수리 ({JUDGE_DAY}일째 / {SIM_DAYS}일째 평균): 열림 {sum(1 for x in j if x['master']) / n * 100:.0f}%, "
          f"수리로 막은 퍼짐 {st.mean(x['saved'] for x in j):.2f} / {st.mean(p.saved for p in players):.2f}번, "
          f"2단계 {st.mean(p.doubles for p in players):.2f}번, 쓴 돈 중 수리비 {st.mean(share_of(p.spent, 'repair') for p in players) * 100:.2f}% (평균)")
    print(f"    {SIM_DAYS}일 방문 평균 (주간 방문: 전화 받으면 토요일, 그날까지 명장·마술사 몫을 모음): "
          + ", ".join(f"{v} {st.mean(p.visits[v] for p in players):.2f}번" for v in VISITOR_IDS)
          + f", 놓침 {st.mean(p.missed for p in players):.2f}번"
          + f" / 고급 스페어 받음 {st.mean(p.premium_got for p in players):.2f}·씀 {st.mean(p.premium_used for p in players):.2f}개, "
          f"마술사 날 돌리기 {st.mean(p.magic_rolls for p in players):.1f}번")
    print(f"  ▶ 급송: {SIM_DAYS}일 동안 급송으로 더 번 돈 중앙값 {won(st.median(p.rush_money for p in players))}")
    if games:
        print(f"  ▶ 미니게임: 짐 싣기 버프 = 켜 둔 동안 내 트럭 배송 +{b.load_share(0, {}) * 100:.1f}% (+0) / "
              f"+{b.load_share(18, {}) * 100:.1f}% (+18, 세팅 없음), 지름길 = 급송 단가 ×{b.rush_mult * b.mini_route:g}, "
              f"{SIM_DAYS}일 복권 돈 중앙값 {won(st.median(p.scratch_money for p in players))}·스페어 평균 "
              f"{st.mean(p.scratch_spares for p in players):.2f}개")
    report_reputation(b, players)
    if save > 0:
        report_v7a(b, players, save)
        report_v7b(b, players)
    report_v8a(b, players)

    print(f"\n  ▶ {SIM_DAYS}일 동안: 강화 {st.median(p.presses for p in players):,.0f}번 (중앙값), "
          f"스페어 산 것 평균 {st.mean(p.spares_bought for p in players):.2f}개 / 드랍 평균 {st.mean(p.spares_dropped for p in players):.2f}개, "
          f"쓴 돈 중 스페어 {st.median(p.spent['spare'] / max(1, sum(p.spent.values())) for p in players) * 100:.1f}% (중앙값)")

    print(f"\n  ▶ 퍼진 뒤 원래 단계로 돌아가는 데 든 돈 ({SIM_DAYS}일 안에 퍼진 것. 원래 단계 하루 수입의 며칠치)")
    print("    퍼진 단계 | 퍼짐 횟수 | 돌아감 | 든 돈 중앙값 [하위 10% ~ 상위 10%] | 평균    | 걸린 날 중앙값")
    climbs = [c for p in players for c in p.climbs]
    opened = {}
    for p in players:
        for c in p.open_climbs:
            opened[c[0]] = opened.get(c[0], 0) + 1
    for s in range(b.max_star):
        done = [c for c in climbs if c[0] == s]
        left = opened.get(s, 0)
        if not done and not left:
            continue
        if done:
            days = [c[1] for c in done]
            print(f"    +{s:<2}       | {len(done) + left:>8,} | {len(done) / (len(done) + left) * 100:5.1f}% | "
                  f"{st.median(days):8.2f}일 [{pct(days, 0.1):6.2f} ~ {pct(days, 0.9):6.2f}]   | {st.mean(days):6.2f}일 | "
                  f"{st.median(c[2] for c in done):6.2f}일")
        else:
            print(f"    +{s:<2}       | {left:>8,} |   0.0% | {'아직 아무도 못 돌아감':^34} |")
    print()


def report_v8a(b, players):
    """v8a: 물류센터 업그레이드 (산 때·산 순간 본전), 랩핑 (산 날, 하루 내 돈 대비 값), 업적 수"""
    n = len(players)
    if b.upgrades:
        print(f"\n  ▶ v8a 물류센터 업그레이드 (규칙: 개인 기사일 때 본전이 가장 짧은 것부터, 값 ≤ 하루 수입 × {DEPOT_DAYS:g}). "
              f"본전 = 값 ÷ 산 순간 내 트럭 시간당 느는 돈 (켜 둔 시간. 시트 목표 10~30분)")
        print("    업그레이드 Lv | 효과      |      값 | 산 사람 | 산 때 켜 둔 시간 중앙값 (날) | 본전 중앙값 [10% ~ 90%] | 10~30분 안")
        for k, (per, prices) in b.upgrades.items():
            for lv in range(1, len(prices) + 1):
                rows = [r for p in players for r in p.up_log if r[0] == k and r[1] == lv]
                eff = f"+{per * lv:g}건" if k == "box" else f"{'−' if k == 'sort' else '+'}{per * lv * 100:g}%"
                head = f"    {UP_NAMES[k]:<6} Lv{lv} | {eff:<9} | {won(prices[lv - 1]):>7} | {len(rows) / n * 100:5.1f}%"
                if not rows:
                    print(head + " |")
                    continue
                on = [r[2] for r in rows]
                pay = [r[4] * 60 for r in rows]
                ok = sum(1 for x in pay if 10 <= x <= 30) / len(pay)
                print(head + f" | {st.median(on):7.2f}시간 ({st.median(r[3] for r in rows) + 1:5.1f}일째)     | "
                      f"{st.median(pay):7.0f}분 [{pct(pay, 0.1):5.0f} ~ {pct(pay, 0.9):5.0f}] | {ok * 100:5.1f}%")
        first = [p.up_log[0][2] * 60 for p in players if p.up_log]
        total = sum(len(v[1]) for v in b.upgrades.values())
        full = [p for p in players if len(p.up_log) == total]
        if first:
            print(f"    첫 구매: 켜 둔 {st.median(first):.0f}분 (중앙값) [{pct(first, 0.1):.0f} ~ {pct(first, 0.9):.0f}], "
                  f"30분 안 {sum(1 for x in first if x <= 30) / len(first) * 100:.1f}%")
        print(f"    {total}개 다 삼 {len(full) / n * 100:.1f}%"
              + (f", 다 산 날 중앙값 {st.median(p.up_log[-1][3] for p in full) + 1:.1f}일째 [{pct([p.up_log[-1][3] + 1 for p in full], 0.1):.1f} ~ "
                 f"{pct([p.up_log[-1][3] + 1 for p in full], 0.9):.1f}] (켜 둔 {st.median(p.up_log[-1][2] for p in full):.1f}시간)" if full else ""))
        founders = [p for p in players if p.agency_day is not None]
        if founders:
            print(f"    창업한 사람 {len(founders) / n * 100:.1f}% (창업 날 중앙값 {st.median(p.agency_day for p in founders) + 1:.1f}일째) 중 "
                  f"창업 전에 다 삼 {sum(1 for p in founders if len(p.up_log) == total) / len(founders) * 100:.1f}%, "
                  f"창업 때 산 개수 중앙값 {st.median(len(p.up_log) for p in founders):g}/{total}")
        print(f"    쓴 돈 중 업그레이드 ({JUDGE_DAY}일째 중앙값) {st.median(share_of(p.snaps[JUDGE_DAY]['spent'], 'upgrade') for p in players) * 100:.1f}%, "
              f"{JUDGE_DAY}일째 산 레벨 합 중앙값 {st.median(p.snaps[JUDGE_DAY]['ups'] for p in players):g}/{total}")
    log_days = [d for d in (1, 3, 5, 7, 14, 30, 60) if d <= SIM_DAYS]
    daily = {d: st.median(p.daily_log[d] for p in players) for d in log_days}
    founders = [p for p in players if p.agency_day is not None]
    pre = st.median(p.agency_daily for p in founders) if founders else None
    print(f"\n  ▶ v8a 랩핑 (규칙: 값 ≤ 하루 내 돈 × {WRAP_DAYS:g}이면 json 순서로 삼). 하루 내 돈 = 그날 켜 둔 시간 끝 (켜 둔 + 꺼둔, 모든 트럭·계약, 뗀 뒤)")
    print("    하루 내 돈 중앙값: " + " | ".join(f"{d}일째 {won(v)}" for d, v in daily.items())
          + (f" | 창업 직전 {won(pre)}" if pre is not None else ""))
    for w in b.wraps:
        if "price" not in w:
            continue
        got = [p.wrap_log[w["id"]] + 1 for p in players if w["id"] in p.wrap_log]
        print(f"    {w['id']:<7} {won(w['price']):>6}: 산 사람 {len(got) / n * 100:5.1f}%"
              + (f", 산 날 중앙값 {st.median(got):.1f}일째 [{pct(got, 0.1):.1f} ~ {pct(got, 0.9):.1f}]" if got else "")
              + ", 값 ÷ 하루 내 돈 = " + " / ".join(f"{d}일째 {w['price'] / v * 100:.0f}%" for d, v in daily.items() if v > 0)
              + (f" / 창업 직전 {w['price'] / pre * 100:.0f}%" if pre else ""))
    if b.achievements:
        reach = {a["id"]: sum(1 for p in players if a["id"] in p.ach_done) / n for a in b.achievements}
        print(f"  ▶ v8a 업적 {len(b.achievements)}개: 달성 수 중앙값 {JUDGE_DAY}일 {st.median(p.snaps[JUDGE_DAY]['ach'] for p in players):g} / "
              f"{SIM_DAYS}일 {st.median(len(p.ach_done) for p in players):g}. {SIM_DAYS}일 안 달성 비율: "
              + ", ".join(f"{k} {v * 100:.0f}%" for k, v in reach.items()))


def report_first3h(b, label, hours, n, seed, kw):
    """v8a ③: 켜 둔 첫 FIRST_HOURS시간에 "새로운 것"(퀘스트 완료 + 업그레이드 구매 + 업적 달성)이 몇 번, 언제.
    같은 유저 규칙인데 FIRST_STEP(1분)마다 살펴봄·배송 (새 유저는 화면을 자주 봄). 가볍게 유저는 1일째 + 2일째 앞부분"""
    master = random.Random(seed)
    days = math.ceil(FIRST_HOURS / hours - 1e-9)
    lim = FIRST_HOURS * 60.0
    players = []
    for _ in range(n):
        p = Player(b, hours, random.Random(master.random()), True, **kw)
        p.step = FIRST_STEP
        p.run(days)
        players.append(p)
    kinds = [("quest", "퀘스트"), ("upgrade", "업그레이드"), ("achievement", "업적")]
    evs = [[(t * 60.0, k, e) for t, k, e in p.events if t * 60.0 <= lim + 1e-6] for p in players]
    counts = [len(e) for e in evs]
    gaps = []
    for e in evs:
        times = sorted(x[0] for x in e)
        gaps.append(max(b2 - a2 for a2, b2 in zip([0.0] + times, times + [lim])))
    print("=" * 100)
    print(f"■ {label} 첫 {FIRST_HOURS:g}시간 (켜 둔 시간): 새로운 것 = 퀘스트 완료 + 업그레이드 구매 + 업적 달성. {n}명, seed {seed}, "
          f"{FIRST_STEP * 60:g}분마다 살펴봄" + (f" (1일째 {hours:g}시간 + 2일째 앞부분)" if days > 1 else ""))
    print("=" * 100)
    print(f"    합 중앙값 {st.median(counts):g}번 [하위 10% {pct(counts, 0.1)} ~ 상위 10% {pct(counts, 0.9)}] ("
          + " / ".join(f"{name} {st.median(sum(1 for x in e if x[1] == k) for e in evs):g}" for k, name in kinds)
          + f"), 10번 이상 {sum(1 for c in counts if c >= 10) / n * 100:.1f}%")
    print(f"    가장 긴 빈 구간 중앙값 {st.median(gaps):.0f}분 [{pct(gaps, 0.1):.0f} ~ {pct(gaps, 0.9):.0f}], "
          f"{FIRST_GAP:g}분 이하 {sum(1 for g in gaps if g <= FIRST_GAP) / n * 100:.1f}%")
    print("    구간(분)  | " + " | ".join(f"{name} 평균" for _, name in kinds) + " | 하나라도 있는 사람")
    for a in range(0, int(lim), 15):
        cell = [[x for x in e if a < x[0] <= a + 15 or (a == 0 and x[0] == 0)] for e in evs]
        print(f"    {a:>3}~{a + 15:<3}   | " + " | ".join(f"{st.mean(sum(1 for x in c if x[1] == k) for c in cell):9.2f}" for k, _ in kinds)
              + f" | {sum(1 for c in cell if c) / n * 100:5.1f}%")
    ex = sorted(evs[0])
    print("    예 (첫 유저): " + ", ".join(f"{x[0]:.0f}분 {dict(kinds)[x[1]]} {x[2]}" for x in ex))
    print()


def report_chapters(b, players, hours):
    """v11 C9 장 판정: 창업·장마다 처음 1위가 된 켜 둔 시간 (못 간 사람은 무한으로 중앙값에 넣음), 마지막 장 끝 흩어짐, 장 안 살 게 없는 구간"""
    n = len(players)
    judged = False   # v11 C14: 판정은 페르소나 A (main 맨 끝 "■ 판정")
    fmt = lambda x: "못 감" if x == math.inf else f"{x:.1f}시간"
    print(f"  ▶ 장 {'판정' if judged else '(참고: 판정은 페르소나 A, 맨 끝 줄)'} — 켜 둔 시간 중앙값 [하위 10% ~ 상위 10%] "
          f"(못 간 사람은 '못 감'으로 넣음, {SIM_DAYS}일까지) | 닿은 비율 | 그 날 중앙값")
    last = None
    for name, ch, lo, hi in CHAPTER_JUDGE:
        if ch > len(b.chapters):
            continue
        at = [((p.found_on, p.agency_day) if p.found_on is not None else None) if ch == 1 else p.ch_first.get(ch) for p in players]
        hrs = [math.inf if x is None else x[0] for x in at]
        days = [math.inf if x is None else int(x[1]) + 1 for x in at]
        med, p10, p90 = pct(hrs, 0.5), pct(hrs, 0.1), pct(hrs, 0.9)
        ok = lo <= med <= hi
        print(f"    {name}: {fmt(med)} [{fmt(p10)} ~ {fmt(p90)}] | {sum(1 for x in at if x) / n * 100:.0f}% | "
              + ("못 감" if pct(days, 0.5) == math.inf else f"{pct(days, 0.5):g}일째")
              + (f" | 목표 {lo:g}~{hi:g}시간 {'✔' if ok else '✘'}" if judged else ""))
        last = (med, p10, p90, pct(days, 0.5))
    if last is None:
        return
    CHAPTER_END_DAYS[hours] = last[3]
    if last[0] < math.inf:
        a, z = last[1] / last[0] - 1.0, last[2] / last[0] - 1.0
        ok = END_SPREAD[0] <= a and z <= END_SPREAD[1]
        print(f"    마지막 장 끝 흩어짐: 하위 10% {a * 100:+.0f}% / 상위 10% {z * 100:+.0f}% (목표 {END_SPREAD[0] * 100:+.0f}% ~ "
              f"{END_SPREAD[1] * 100:+.0f}% 안){(' ✔' if ok else ' ✘') if judged else ''}")
    cells = []
    for ch, limit in WAIT_LIMIT_MIN.items():
        longest = [max([w for h, w, c in p.waits if c == ch and 10.0 / 60.0 < w < math.inf] or [0.0]) * 60.0
                   for p in players if any(c == ch for _, _, c in p.waits)]
        if longest:
            cells.append(f"{ch}장 {st.median(longest):.0f}분 (목표 {limit}분 안 {'✔' if st.median(longest) <= limit else '✘'})")
    if cells:
        print("    함께 보는 줄 — 살 게 없는 구간 (살펴볼 때 다음 살 것까지, 10분 넘는 것 중 가장 긴 것 중앙값): " + ", ".join(cells))


def report_helper_drivers(b, players):
    """v11 C56 보조 트럭 기사: 호차마다 산 날 / 도시를 열 때 레벨 / 만렙이 된 날 / 산 뒤 걸린 날·켜 둔 시간 (중앙값, 못 간 사람은 '못 감'으로 넣음)"""
    n = len(players)
    slots = max((len(p.trucks) for p in players), default=1)
    if slots < 2:
        return
    fd = lambda x: "못 감" if x == math.inf else f"{x:g}일째"
    fdd = lambda x: "못 감" if x == math.inf else f"{x:.1f}일"
    fh = lambda x: "못 감" if x == math.inf else f"{x:.1f}시간"
    xpp = (f"1건 {HELPER_XPP:g}" if HELPER_XPP is not None else f"× {b.helper_xp_mult if HELPER_XP_MULT is None else HELPER_XP_MULT:g}"
           + (" (json)" if HELPER_XP_MULT is None else " (비교)"))
    print(f"  ▶ 보조 트럭 기사 (v11 C56, 배송 경험치 {xpp}, 만렙 {b.max_level} = 경험치 {b.xp_to_max[1]:,}) — 중앙값 (산 사람 중), 못 간 사람은 '못 감'으로 넣음")
    for j in range(1, slots):
        ts = [(p, p.trucks[j]) for p in players if len(p.trucks) > j]
        bought = [int(t.bought_day) + 1 for _, t in ts]
        pre = [t.city_level for _, t in ts if t.city_level is not None]
        maxd = [math.inf if t.max_at is None else int(t.max_at[0]) + 1 for _, t in ts]
        after = [math.inf if t.max_at is None else t.max_at[0] - t.bought_day for _, t in ts]
        after_h = [math.inf if t.max_at is None else t.max_at[1] - t.bought_on for _, t in ts]
        print(f"    {j + 1}호차: 산 사람 {len(ts) / n * 100:.0f}% | 산 날 {fd(pct(bought, 0.5))} [{fd(pct(bought, 0.1))} ~ {fd(pct(bought, 0.9))}] | "
              f"도시 열 때 Lv {(f'{st.median(pre):g}' if pre else '-')} (도시 전에 산 {len(pre) / max(len(ts), 1) * 100:.0f}%) | "
              f"만렙 날 {fd(pct(maxd, 0.5))} | 산 뒤 {fdd(pct(after, 0.5))} [{fdd(pct(after, 0.1))} ~ {fdd(pct(after, 0.9))}] · 켜 둔 {fh(pct(after_h, 0.5))} | "
              f"만렙 닿은 {sum(1 for _, t in ts if t.max_at is not None) / max(len(ts), 1) * 100:.0f}%")


def report_v7a(b, players, save):
    """v7a: 창업한 날, 보조 트럭 산 날·본전, 트럭별 단계, 주차별 시간당 매출·순위, 1위가 된 날"""
    n = len(players)
    founded = [p for p in players if p.agency_day is not None]
    print(f"\n  ▶ 대리점 창업 ({won(b.agency_price)}, 창업 전 강화 몫의 {save * 100:g}%를 모음): {SIM_DAYS}일 안에 {len(founded) / n * 100:.0f}%"
          + (f", 창업한 날 중앙값 {st.median(p.agency_day + 1 for p in founded):.1f}일째 "
             f"[{pct([p.agency_day + 1 for p in founded], 0.1):.1f} ~ {pct([p.agency_day + 1 for p in founded], 0.9):.1f}], "
             f"그날 하루 내 돈 중앙값 {won(st.median(p.agency_daily for p in founded))} → 가격 = "
             f"{st.median(b.agency_price / p.agency_daily for p in founded):.1f}일치, 창업한 날 끝 시간당 매출 "
             f"{won(st.median(p.sales_log[int(p.agency_day) + 1] for p in founded))}" if founded else ""))
    base = b.routed("city").hourly(0, {}, None, (True, 1))   # 보조 트럭은 대리점 = 시내
    for k, price in enumerate(b.helper_prices):
        trs = [p.trucks[k + 1] for p in founded if len(p.trucks) > k + 1]
        if not trs:
            print(f"    {k + 2}호차 {won(price)}: 아무도 안 삼")
            continue
        pays = [tr.payback for tr in trs if tr.payback is not None]
        after = [tr.bought_day - p.agency_day for p in founded if len(p.trucks) > k + 1 for tr in [p.trucks[k + 1]]]
        print(f"    {k + 2}호차 {won(price)}: 창업한 사람 중 {len(trs) / max(1, len(founded)) * 100:.0f}%가 삼, "
              f"산 날 중앙값 {st.median(tr.bought_day + 1 for tr in trs):.1f}일째 (창업 뒤 {st.median(after):.1f}일 "
              f"[{pct(after, 0.1):.1f} ~ {pct(after, 0.9):.1f}], 목표 2호차 약 7일·3호차 약 21일), 본전(산 뒤 켜 둔 시간) 중앙값 "
              + (f"{st.median(pays):.1f}시간 [{pct(pays, 0.1):.1f} ~ {pct(pays, 0.9):.1f}]" if pays else "아직")
              + f" (+0 세팅 없음 시간당 내 돈 {won(base)} → 값 ÷ 그것 = {price / base:.1f}시간)")
    for d in (30, 60, 90):
        rows = [p.snaps[d] for p in players if p.snaps[d]["stage"] >= 1]
        if rows:
            cols = max(len(r["stars"]) for r in rows)
            print(f"    {d}일째 (창업한 {len(rows) / n * 100:.0f}%) 단계 중앙값: "
                  + ", ".join(f"{'내 트럭' if k == 0 else f'{k + 1}호차'} +{st.median(r['stars'][k] for r in rows if len(r['stars']) > k):g}"
                              for k in range(cols))
                  + f", 시간당 매출 {won(st.median(r['sales'] for r in rows))}")
    print(f"  ▶ 순위 (지금 장 라이벌. 마지막 장 {len(b.rivals)}곳 {won(b.rivals[0])} ~ {won(b.rivals[-1])} = 다 자란 값, 그 장 시작한 주부터 매주 × {1 + b.rival_growth:g}, "
          f"{b.rival_weeks}주 뒤 멈춤, 그 뒤 매주 ±{b.rival_wobble[0] * 100:g}~{b.rival_wobble[1] * 100:g}%): "
          f"주차 끝 시간당 매출 중앙값 (창업한 사람) · 순위 중앙값 · 라이벌 1위 매출 중앙값")
    cells = []
    for d in WEEK_DAYS:
        s = [(p.sales_log[d], p.rival_log[d]) for p in players if d in p.sales_log]
        if s:
            cells.append(f"{d // 7}주 {won(st.median(x for x, _ in s))}·{st.median(1 + sum(1 for r in rv if r > x) for x, rv in s):g}위"
                         f"·{won(st.median(max(rv) for _, rv in s))}")
    for i in range(0, len(cells), 7):
        print("    " + " | ".join(cells[i:i + 7]))
    r1 = [math.inf if p.rank1_day is None else p.rank1_day for p in players]   # 못 간 사람은 "아직" (중앙값에 넣음)
    day = lambda x: "못 감" if x == math.inf else f"{x:g}일째 ({x / 7:.1f}주)"
    print(f"    마지막 장 1위 (시즌 1 엔딩): {SIM_DAYS}일 안에 {sum(1 for x in r1 if x < math.inf) / n * 100:.0f}%, 처음 된 날 (못 간 사람 포함) "
          f"중앙값 {day(pct(r1, 0.5))} [하위 10% {day(pct(r1, 0.9))} ~ 상위 10% {day(pct(r1, 0.1))}]")
    peaks = [max(p.sales_log.values()) if p.sales_log else 0.0 for p in players]
    print(f"    {SIM_DAYS}일 안 가장 높았던 시간당 매출 (창업 안 한 사람은 0): 하위 20% {won(pct(peaks, 0.2))}, 중앙값 {won(pct(peaks, 0.5))}"
          f" → 라이벌 1위를 하위 20% 값 이하로 두면 {SIM_DAYS}일 안 1위가 80% 이상")
    print(f"    {SIM_DAYS}일 동안 보조 트럭 퍼짐 평균 {st.mean(p.helper_destroys for p in players):.2f}번")


REP_WEEKS = [1, 3, 6]   # v7b ③: 만렙 뒤 몇 주에 계약 평판 기준에 닿게 할까 (지시서)


def report_reputation(b, players):
    """v7b ③: 만렙 뒤 평판 (노하우가 없으면 켜 둔 배송·퀘스트·주간 목표·강화 첫 달성 경험치만). 지금 기준에 닿는 주, 만렙 뒤 N주 평판"""
    n = len(players)
    reached = [p for p in players if p.max_at is not None]
    if not reached:
        print("\n  ▶ 평판: 만렙 간 사람 없음")
        return
    end = lambda p: math.floor(p.max_at[0] + 1e-9) + 1   # 만렙이 된 날 (1일째부터)
    print(f"\n  ▶ 평판 (만렙 뒤 경험치, {SIM_DAYS}일 안 만렙 {len(reached) / n * 100:.0f}%): 만렙 날 중앙값 {st.median(end(p) for p in reached):g}일째")
    cells = []
    for w in REP_WEEKS:
        vals = [p.rep_day[end(p) + 7 * w] for p in reached if end(p) + 7 * w in p.rep_day]
        cells.append(f"{w}주 뒤 " + (f"{won(st.median(vals))} [{won(pct(vals, 0.1))} ~ {won(pct(vals, 0.9))}] ({len(vals) / n * 100:.0f}% 셈)"
                                    if vals else "90일 넘음"))
    print("    만렙 뒤 평판 중앙값: " + " | ".join(cells))
    cells = []
    for k, r in enumerate(b.contract_rep):
        weeks = []
        for p in reached:
            hit = next((d for d in sorted(p.rep_day) if d >= end(p) and p.rep_day[d] >= r), None)
            weeks.append(math.inf if hit is None else (hit - end(p)) / 7)
        wk = lambda x: "못 감" if x == math.inf else f"{x:.1f}주"
        cells.append(f"{k + 1}번째 {won(r)}: 중앙값 {wk(pct(weeks, 0.5))} [{wk(pct(weeks, 0.1))} ~ {wk(pct(weeks, 0.9))}], "
                     f"90일 안 {sum(1 for x in weeks if x < math.inf) / n * 100:.0f}%")
    print("    지금 기준에 닿는 때 (만렙 뒤): " + " | ".join(cells))


def report_v7b(b, players):
    """v7b: 트럭별 장거리 비율, 기업 계약 (맺은 수·날·금액·내 돈 중 몫 = 주간 보상 중 몫), 장거리 첫 퀘스트"""
    n = len(players)
    print(f"\n  ▶ v7b 장거리 (창업한 사람 중, 트럭별 장거리를 고른 비율. 규칙: 시간당 번 돈이 큰 노선)")
    for d in (30, 60, 90):
        rows = [p.snaps[d] for p in players if p.snaps[d]["stage"] >= 1]
        if rows:
            cols = max(len(r["routes"]) for r in rows)
            print(f"    {d}일째: " + ", ".join(
                f"{'내 트럭' if k == 0 else f'{k + 1}호차'} {sum(1 for r in rows if len(r['routes']) > k and r['routes'][k] == 'long') / max(1, sum(1 for r in rows if len(r['routes']) > k)) * 100:.0f}%"
                for k in range(cols)))
    print(f"    (v11 C15: 노선 스위치가 없어져 늘 0%. 장거리 의뢰는 --persona 표)")
    # v9b S3: 실제로 고른 노선별 트럭의 세팅 (모든 트럭). 속도·터보가 장거리에, 상하차가 시내에 몰리면 갈림
    for d in (60, 90):
        rows = [(r["routes"][k], r["truck_tots"][k], r["truck_stars"][k]) for p in players for r in [p.snaps[d]] if r["stage"] >= 1
                for k in range(len(r["routes"]))]
        cells = []
        for route, name in (("long", "장거리"), ("", "시내")):
            g = [(tot, star) for rt, tot, star in rows if rt == route]
            if g:
                cells.append(f"{name} {len(g)}대 단계 중앙값 +{st.median(x[1] for x in g):g}, 평균 이동 속도 "
                             f"{st.mean(x[0].get('speed', 0.0) for x in g) * 100:.0f}% · 장거리 속도 {st.mean(x[0].get('long_speed', 0.0) for x in g) * 100:.0f}% · "
                             f"상하차 {st.mean(x[0].get('unload_speed', 0.0) for x in g) * 100:.0f}% · 장거리 운임 "
                             f"{st.mean(x[0].get('long_fare', 0.0) for x in g) * 100:.0f}% · 휴게소 패스 {st.mean(x[0].get('rest_pass', 0.0) for x in g) * 100:.0f}% · "
                             f"주택가 운임 {st.mean(x[0].get('city_fare', 0.0) for x in g) * 100:.0f}% · 묶음 배송 {st.mean(x[0].get('bundle', 0.0) for x in g) * 100:.1f}%")
        print(f"    {d}일째 노선별 트럭 (S3 실제 갈림): " + " / ".join(cells))
    print(f"  ▶ v7b 기업 계약 (평판 {' / '.join(won(r) for r in b.contract_rep)}, 순위 매출 × "
          + " / ".join(f"{s * 100:g}%" for s in b.contract_share) + ")")
    for k in range(len(b.contract_rep)):
        days = [p.contract_days[k] + 1 for p in players if len(p.contract_days) > k]
        print(f"    {k + 1}번째: {SIM_DAYS}일 안 {len(days) / n * 100:.0f}%" + (f", 맺은 날 중앙값 {st.median(days):.1f}일째 "
              f"[{pct(days, 0.1):.1f} ~ {pct(days, 0.9):.1f}], 금액 중앙값 시간당 "
              f"{won(st.median(p.contracts[k] for p in players if len(p.contracts) > k))}" if days else ""))
    for d in (30, 60, 90):
        rows = [p.snaps[d] for p in players if p.snaps[d]["contracts"] > 0]
        if rows:
            print(f"    {d}일째 계약 있는 사람 {len(rows) / n * 100:.0f}%: 계약 시간당 {won(st.median(r['contract_hourly'] for r in rows))}, "
                  f"시간당 내 돈 중 계약 몫 (= 주간 보상 중 계약 몫) 중앙값 {st.median(r['contract_net'] / r['net_all'] for r in rows) * 100:.1f}%")
    print(f"    {SIM_DAYS}일 동안 계약 번 돈 중앙값 (계약 있는 사람) {won(st.median([p.contract_gross for p in players if p.contracts] or [0]))}")


def table_v7a(b):
    """v7a: 게임 테스트 대조 값, 곱셈 폭주 점검, 정비비 감소 한 줄의 가치 (대리점 = 시내 숫자, v7-bal C2)"""
    import itertools
    b = b.routed("city")
    print("■ v7a 게임 테스트 대조 (tests/test_company.gd 노트와 같아야 함)")
    for k, s in enumerate([5, 12, 18]):
        print(f"  대리점 트럭 {k} +{s}: 시간당 번 돈 {b.hourly(s, {}):.0f}, 내 돈 {b.hourly(s, {}, None, (k > 0, 1)):.0f}")
    gs = [math.floor(b.hourly(s, {}) * 3.0 * b.depot_values["night"][0]) for s in (10, 15, 18)]
    parts = [b.split(g, k > 0, 1) for k, g in enumerate(gs)]
    print(f"  대리점 3대 [+10, +15, +18] 꺼둔 3시간 (야간팀 Lv1): 번 돈 {sum(gs)}, 직원 몫 {sum(x[0] for x in parts)}, "
          f"세금 {sum(x[1] for x in parts)}, 내 돈 {sum(x[2] for x in parts)}")
    print(f"  +0 1건 돈: 세팅 없음 {b.parcel_pay({})}, 정비비 감소 3% {b.parcel_pay({'maint_cut': 0.03})}, 18% {b.parcel_pay({'maint_cut': 0.18})}, "
          f"기름값 절감 180% + 정비비 감소 54% {b.parcel_pay({'fuel_cut': 1.8, 'maint_cut': 0.54})}")
    # ⑤ 곱셈 폭주: 트럭 3대 +25 / 전부 최대 (+30, 부품마다 3줄 프로토타입 중 시간당이 가장 큰 조합, 내 트럭 능력치 돈벌이 59포인트)
    top = b.max_grade

    def best_tot(star, parts=None, ab=None):
        best = (0.0, {})
        choices = {pt: [list(c) for c in itertools.combinations_with_replacement(
            [o for o in b.part_options[pt] if b.options[o]["kind"] != "junk"], b.lines_by_grade[top])] for pt in (parts or b.parts)}
        for combo in itertools.product(*choices.values()):
            tot = b.totals({pt: {"grade": top, "lines": lines} for pt, lines in zip(choices, combo)})
            h = b.hourly(star, tot, ab)
            if h > best[0]:
                best = (h, tot)
        return best[1]
    pts, left = {}, 59
    for k in BUILDS["money"][1]:
        pts[k] = min(b.abilities[k][1], left)
        left -= pts[k]
    ab = b.ab_values(pts)
    print("\n■ v7a 곱셈 폭주 점검 (시간당 매출 = 번 돈 / 내 돈. 급송 뺌. 라이벌 1위 " + won(b.rivals[-1]) + ")")
    print("  경우 | 트럭마다 시간당 번 돈 | 3대 매출 | 3대 내 돈 | +25 1대 세팅 없음의 몇 배")
    one25 = b.hourly(25, {})
    for label, star, with_set, with_ab in [("3대 +25 세팅 없음", 25, False, False), ("3대 +25 세팅 최대", 25, True, False),
                                           ("3대 +30 세팅 최대 + 능력치 59", 30, True, True)]:
        tot = best_tot(star) if with_set else {}
        hs = [b.hourly(star, tot, ab if (with_ab and k == 0) else None) for k in range(3)]
        nets = [b.hourly(star, tot, ab if (with_ab and k == 0) else None, (k > 0, 1)) for k in range(3)]
        print(f"  {label} | " + " / ".join(won(h) for h in hs) + f" | {won(sum(hs))} | {won(sum(nets))} | ×{sum(hs) / one25:.1f}"
              + (f"  (세팅: " + ", ".join(f"{o} {v * 100:g}%" for o, v in sorted(tot.items())) + ")" if with_set else ""))
    # v9 ⑤ 사이드 스텝 "전부 최대" (보고만): 시내 트럭 1대 +30, 부품마다 3줄 프로토타입 최선, 내 트럭 능력치 59, 물류센터 업그레이드 다 삼
    up_max = {k: v[0] * len(v[1]) for k, v in b.upgrades.items()}
    keep, b.up = b.up, {"zone": 0.0, "sort": 0.0, "box": 0.0} | up_max
    no_step = [pt for pt in b.parts if "unload_speed" not in b.part_options[pt]]
    t_all, t_no = best_tot(30, None, ab), best_tot(30, no_step, ab)
    h_all, h_no = b.hourly(30, t_all, ab), b.hourly(30, t_no, ab)
    print(f"\n■ v9 사이드 스텝 전부 최대 (시내 +30, 부품마다 3줄 프로토타입 최선, 능력치 59, 업그레이드 다 삼, 내 트럭 1대 시간당 번 돈)")
    print(f"  사이드 스텝 없음 {won(h_no)} → 있음 {won(h_all)} (×{h_all / h_no:.2f}). 상하차 남는 몫 {b.unload_left(t_no, ab):.2f} → {b.unload_left(t_all, ab):.2f}, "
          f"한 바퀴 {b.avg_lap_seconds(30, t_no, ab):.1f} → {b.avg_lap_seconds(30, t_all, ab):.1f}초. 고른 줄: "
          + ", ".join(f"{o} {v * 100:g}%" for o, v in sorted(t_all.items())))
    b.up = keep
    # ⑥ 정비비 감소 한 줄의 가치 (이동 속도 한 줄 대비)
    print("\n■ v7a 옵션 한 줄의 가치: 시간당 수입 증가 % (다른 세팅 없음. 목표: 이동 속도 한 줄의 절반~비슷)")
    for star in (18, 25):
        h0 = b.hourly(star, {})
        cells = []
        for g in range(b.max_grade + 1):
            inc = {o: b.hourly(star, {o: b.options[o]["values"][g]}) / h0 - 1 for o in ("speed", "fuel_cut", "maint_cut")}
            cells.append(f"{GRADE_NAMES[g]} 속도 {inc['speed'] * 100:.1f}% · 기름 {inc['fuel_cut'] * 100:.1f}% · 정비 {inc['maint_cut'] * 100:.1f}%"
                         f" (정비÷속도 {inc['maint_cut'] / inc['speed']:.2f})")
        print(f"  +{star}: " + "\n        ".join(cells))
    print()


def climb_costs(b, drop_to):
    """E[k] = k → k+1 한 단계 오르는 기대 돈: (비용 + 퍼짐 × (스페어 값 + drop_to부터 k까지 다시 오르는 기대 돈)) ÷ 성공 (명장·엔진 보호 없음)"""
    E = []
    for k in range(b.max_star):
        d = b.destroy[k]
        back = sum(E[drop_to:k]) if d > 0 else 0.0
        E.append((b.enhance_cost(k) + d * (b.spare_price + back)) / b.success[k])
    return E


def table_v7bal(b):
    """v7-bal: 옵션 한 줄의 가치(동네·시내), 보험 기대값, 마술사, 급송, 시내 한 바퀴·상하차 효과"""
    bt, bc = b.routed("town"), b.routed("city")
    sp = b.options["speed"]["values"]
    print("■ v7-bal 옵션 한 줄의 가치 = 시간당 수입 증가 ÷ 같은 등급 이동 속도 한 줄의 증가 (세팅 없음에서 한 줄만. 등급 순정/스트리트/스포츠/레이싱/프로토타입)")
    print("  목표: 공용(기름값 절감) 0.5~1, 전용(적재량·정비비 감소·오버부스트) 약 1.3. 정비비 감소(타이어)는 대리점(시내)부터라 시내 칸이 기준")
    for name, bb in (("동네", bt), ("시내", bc)):
        for star in (10, 18, 25):
            h0 = bb.hourly(star, {})
            cells = []
            for o in ("fuel_cut", "cargo", "maint_cut", "overboost"):
                rs = []
                for g in range(b.max_grade + 1):
                    up = bb.hourly(star, {"speed": sp[g]}) / h0 - 1
                    rs.append((bb.hourly(star, {o: b.options[o]["values"][g]}) / h0 - 1) / up)
                cells.append(o + " " + "/".join(f"{r:.2f}" for r in rs))
            print(f"  {name} +{star:<2} " + " | ".join(cells))
    print(f"\n■ v11 C54 보험사 수리비 = min(기본 비용 × {b.repair_mult:g}, +{b.drop_to}부터 다시 올라오는 평균 × {b.repair_cap_share:g}) (Economy.repair_cost)")
    print("  단계 | 강화 비용 | 다시 올라오는 평균 | 수리비 | 수리비 ÷ 강화 비용 | 수리비 ÷ 다시 올라오는 평균")
    for k in range(18, b.max_star):
        c, back, fix = b.enhance_cost(k), b.climb_back_cost(k), b.repair_cost(k)
        print(f"  +{k} | {won(c):>7} | {won(back):>9} | {won(fix):>8} | {fix / c:4.2f}배 | {fix / back:4.2f}")
    print(f"\n■ v7-bal 마술사 날 (등급업 × {b.magician_mult:g}): 다음 등급까지 기대 돌리기 수·돈 (천장 포함)")
    for g in range(b.max_grade):
        p1, C, cost = b.up_chance[g], b.ceiling[g], b.roll_cost[g]
        p2 = b.up_chance_now(g, True)
        e1 = sum((1 - p1) ** k for k in range(C)) if C else 1 / p1   # 천장 없음 = 확률로만 (기대 1/p)
        e2 = sum((1 - p2) ** k for k in range(C)) if C else 1 / p2
        print(f"  {GRADE_NAMES[g]} → {GRADE_NAMES[g + 1]}: 평소 {e1:.1f}번 {won(e1 * cost)} / 마술사 날만 돌리면 {e2:.1f}번 {won(e2 * cost)} "
              f"({(1 - e2 / e1) * 100:.0f}% 덜 듦)")
    print(f"\n■ v7-bal 급송 ({b.rush_parcels}건 ×{b.rush_mult:g}): 켜 둔 시간당 수입에 더하는 몫 (받는 비율 100% / 50%)")
    for name, bb in (("동네", bt), ("시내", bc)):
        print(f"  {name}: " + ", ".join(f"+{s} {bb.rush_per_hour(s, {}, None, 1.0) / bb.hourly(s, {}) * 100:.1f}% / "
                                       f"{bb.rush_per_hour(s, {}, None, 0.5) / bb.hourly(s, {}) * 100:.1f}%" for s in (10, 18, 25)))
    rt = b.routes["city"]
    print(f"\n■ v7-bal 시내 (단가 ×{rt['price_mult']:g}, 도로 ×{rt['road_mult']:g}, 집 수·싣는 시간 ×{rt['stops_mult']:g}): 트럭 1대 세팅 없음. "
          f"상하차 최대 = 능력치 {b.abilities['unload'][1]}포인트")
    print("  단계 | 한 바퀴 동네 → 시내 | 시간당 수입 동네 → 시내 (배) | 상하차 최대 효과 동네 / 시내 (시내 ÷ 동네, 목표 2배 이상)")
    um = {"unload": b.abilities["unload"][0] * b.abilities["unload"][1]}
    for s in (0, 5, 10, 15, 18, 20, 22, 25, 28, 30):
        et = bt.hourly(s, {}, um) / bt.hourly(s, {}) - 1
        ec = bc.hourly(s, {}, um) / bc.hourly(s, {}) - 1
        print(f"  +{s:<2} | {bt.avg_lap_seconds(s, {}):6.1f} → {bc.avg_lap_seconds(s, {}):6.1f}초 | {won(bt.hourly(s, {})):>6} → {won(bc.hourly(s, {})):>6} "
              f"(×{bc.hourly(s, {}) / bt.hourly(s, {}):.2f}) | {et * 100:5.1f}% / {ec * 100:5.1f}% ({ec / et:.2f}배)")
    base = bc.hourly(0, {}, None, (True, 1))
    print(f"  보조 트럭 +0 시간당 내 돈 (시내, 직원 몫·세금 뗀 뒤) {won(base)} → 값 ÷ 그것 = "
          + ", ".join(f"{k + 2}호차 {price / base:.1f}시간" for k, price in enumerate(b.helper_prices)) + " (값 ÷ +0 시간당. v9 목표는 켜 둔 본전 12·24시간: 산 뒤 강화되며 벌어서 판정 시뮬 표가 기준)")
    print()


def main():
    ap = argparse.ArgumentParser(description="경제 시뮬레이터 (v5 기사 레벨·퀘스트·창고·야간팀 + v6-bal 규칙 + v5b 능력치·팁까지)")
    ap.add_argument("--players", type=int, default=1000)
    ap.add_argument("--hours", type=float, default=None, help="하루 켜 두는 시간 (안 주면 가볍게 2.5 + 열심히 8)")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--table", action="store_true", help="단계별 출력·한 바퀴·시간당 수입·강화 비용 표만")
    ap.add_argument("--no-setting", action="store_true", help="세팅 안 돌림 (v3와 비교용. 비교 줄 없음)")
    ap.add_argument("--style", choices=list(STYLES), default=DEFAULT_STYLE,
                    help="명장 유저: " + ", ".join(f"{k}={v}" for k, v in STYLES.items()) + f" (기본 {DEFAULT_STYLE})")
    ap.add_argument("--rush-accept", type=float, default=RUSH_ACCEPT, help=f"급송 전화를 받는 비율 0~1 (기본 {RUSH_ACCEPT})")
    ap.add_argument("--save", type=float, default=SAVE_SHARE,
                    help=f"시골 1위 뒤 창업 전 강화 몫 돈 중 창업 자금으로 모으는 비율 0~1 (기본 {SAVE_SHARE}, 0 = 창업 안 함, v11 C34)")
    ap.add_argument("--quick", action="store_true", help="세팅 없음·v4 비교 줄을 안 돌림")
    ap.add_argument("--build", choices=list(BUILDS), default=DEFAULT_BUILD,
                    help="능력치 빌드: " + ", ".join(f"{k}={v[0]}" for k, v in BUILDS.items()) + f" (기본 {DEFAULT_BUILD})")
    ap.add_argument("--no-events", action="store_true", help="v9 주간 방문을 전부 놓치는 유저 (전화를 안 받음. 급송·주간 목표는 그대로)")
    ap.add_argument("--no-hold", action="store_true", help="v9 방문 날까지 돈을 모으지 않음 (비교용)")
    ap.add_argument("--no-helpers", action="store_true", help="v9b 보조 트럭을 안 사고 본차만 키우는 유저")
    ap.add_argument("--minigames", action="store_true", help="v11 C7 미니게임(짐 싣기·지름길·복권)을 매번 다 하는 유저")
    ap.add_argument("--first3h", action="store_true", help="v8a 첫 3시간(켜 둔 시간) 새로운 것 표만 (1분마다 살펴봄, 최대 300명)")
    ap.add_argument("--persona", default=None, help="v11 C14 페르소나 표만 (쉼표로: a,b,c,d,e 또는 all). 하나씩 돌림 (D는 100명까지)")
    ap.add_argument("--quests20", default=None, help="v11 C20 처음 할 일 표만: 페르소나(쉼표로, 예 a,e)가 각 할 일을 끝내는 켜 둔 분")
    ap.add_argument("--after-end", action="store_true", help="페르소나를 시즌 1 엔딩 뒤에도 90일까지 (0초 닿는 때)")
    ap.add_argument("--no-fusion", action="store_true", help="v11 C65 부품 합성 없음 (합성 전과 비교)")
    ap.add_argument("--box", choices=["on", "off"], default="on", help="v11 C18 택배 보관함 (off = 보관함·보관함 옵션 없음 비교)")
    ap.add_argument("--long-job", choices=["stay", "always", "on", "off", "smart", "pause"], default="stay",
                    help="v11 C15·C17 페르소나 장거리 의뢰: stay 받는 확률대로 받고 받은 날은 끝날 때까지 켜 둠 (C17 가정, 기본) / "
                         "always 늘 받고 끝날 때까지 켜 둠 (v11 C50 늘 받는 유저) / "
                         "on 받는 확률대로, 그날 끄면 실패 / off 없음 (비교) / smart 남은 켜 둔 시간이 모자라면 안 받음 / "
                         "pause 끄면 실패 대신 다음에 이어서 (제안 비교)")
    ap.add_argument("--helper-xp-mult", type=float, default=None, help="v11 C56 덧 숫자 안: 보조 기사 경험치 배수를 이것으로 (안 주면 json driver.helper_xp_mult)")
    ap.add_argument("--wander", type=float, default=None, help="v11 C58 덧 2 헤매는 유저: 번 돈의 이 몫을 큐브에, 강화를 보조 트럭보다 먼저, 보조 기사 포인트 늦게·절반 (예 0.5)")
    ap.add_argument("--helper-xpp", type=float, default=None, help="v11 C56 덧 숫자 안: 보조 기사 배송 1건 경험치를 이 값 하나로")
    a = ap.parse_args()
    global HELPER_XP_MULT, HELPER_XPP, WANDER
    HELPER_XP_MULT, HELPER_XPP, WANDER = a.helper_xp_mult, a.helper_xpp, a.wander
    if a.hours is not None and not 0 < a.hours <= 24:
        ap.error("--hours 는 0보다 크고 24 이하")
    if not 0.0 <= a.rush_accept <= 1.0:
        ap.error("--rush-accept 는 0~1")
    if not 0.0 <= a.save <= 1.0:
        ap.error("--save 는 0 이상 1 이하")
    global LONG_MODE, BOX_ON, FUSION_ON
    LONG_MODE = a.long_job
    FUSION_ON = not a.no_fusion
    BOX_ON = a.box == "on"   # Bal 전에 (뽑기표가 보관함 옵션을 넣을지 봄)
    b = Bal(BALANCE_PATH)
    if a.table:
        table(b)
        table_v7a(b)
        table_v7bal(b)
        return
    names = {h: name for name, h in PLAYER_TYPES}
    if a.quests20:
        for key in a.quests20.split(","):
            report_quests20(b, key, a.players, a.seed)
        return
    if a.persona:
        report_personas(b, list(PERSONAS) if a.persona == "all" else a.persona.split(","), a.players, a.seed, a.after_end)
        return
    types = PLAYER_TYPES if a.hours is None else [(names.get(a.hours, "직접 정한 시간"), a.hours)]
    for label, hours in types:
        kw = {"build": a.build, "style": a.style, "accept": a.rush_accept, "save": a.save, "events": not a.no_events, "hold": not a.no_hold,
              "helpers": not a.no_helpers, "games": a.minigames}
        if a.first3h:
            report_first3h(b, label, hours, min(a.players, 300), a.seed, kw)
            continue
        if a.no_setting or a.quick:
            report(b, label, hours, simulate(b, hours, a.players, a.seed, not a.no_setting, **kw), a.seed, **kw)
        else:
            report(b, label, hours, simulate(b, hours, a.players, a.seed, True, **kw), a.seed,
                   compare=simulate(b, hours, a.players, a.seed, False, **kw),
                   v4=simulate(b, hours, a.players, a.seed, True, v4=True), **kw)
    light, hard = CHAPTER_END_DAYS.get(PLAYER_TYPES[0][1]), CHAPTER_END_DAYS.get(PLAYER_TYPES[1][1])
    if light is not None and hard is not None:   # 함께 보는 줄 (밸런스 틀 보고 6번)
        ok = hard <= light * HARD_DAY_RATIO
        print(f"■ 함께 보는 줄 — 마지막 장 끝 날 중앙값: 열심히 {hard:g}일째 vs 가볍게 {light:g}일째 × {HARD_DAY_RATIO:g} = "
              f"{light * HARD_DAY_RATIO:g}일 → {'맞음' if ok else '못 맞춤'}")
    if a.hours is None and not a.first3h:   # v11 C14 판정 = 페르소나 A (켜 둔 시간 중앙값, 지시서 C14 "판정")
        print("\n■ 판정 = 페르소나 A (켜 둔 시간 중앙값: " + " / ".join(f"{name.split(' (')[0]} {lo:g}~{hi:g}" for name, _, lo, hi in CHAPTER_JUDGE)
              + "시간. 도시 1위 = 시즌 1 엔딩. 나머지 페르소나는 --persona all)")
        report_persona(b, "a", a.players, a.seed)


# ---------------- v11 C14 페르소나 v2 (지시서 v11 C14 "페르소나 v2" [조율자 안]. C10 P1~P4를 바꿈) ----------------
# week = 요일(월~일)별 켜 둔 시간 (cool이면 × 식는 열기: 1주차 1.0, 2~3주차 0.8, 그 뒤 0.65), hours(day) = 날마다 직접 (D·E),
# skip = 안 켜는 날 뽑기 (주마다): "a" 평일마다 30% + 30%로 주말 하루, "b" 주 1일, "c" 주말 하루,
# step = 살펴보는 간격(시간), end = 끄기 1분 전에 한 번 더, evening = 끄기 이만큼 전에 한 번 더 (C의 저녁 20분),
# games = 미니게임을 하는 날의 몫, knows = 상하차 80% 규칙을 아는 때 ("start" / ("found", 창업 뒤 켜 둔 시간) / ("stage", 회사 단계)),
#   알면 사이드 스텝 상하차 2줄을 다른 부품보다 먼저 노리고 (트럭마다, 내 트럭부터), 새 능력치 포인트는 상하차 → 협상 → 친절,
# cheap = 볼 때마다 싼 것부터 (강화를 보조 트럭·창고·업그레이드보다 먼저), cube_evening = 큐브는 저녁에만 하루 이 번까지,
# guided = 큐브는 할 일이 시킬 때만, payback = +18부터 강화를 멈추고 보조 트럭 값을 모음, hold = 방문 NPC 날까지 돈을 모음 (기본 True),
# days = 이 날까지만 (E 첫 주). 큐브 고르기는 모두 "화면의 시간당 수익이 같거나 높으면 새 것" (판정 유저 규칙)
# pick_today = 주간 예고 전화를 받으면 늘 오늘을 고름 (방문 날까지 안 모음. v11 C34b D만. 없으면 MASTER_DAY(토), 지났으면 오늘)
# long_accept = 장거리 의뢰 전화를 받는 확률 (v11 C15 지시서 A 60% · B 70% · C 30% · D 100% · E 50%). 받은 뒤 그날 끄면 실패
# LONG_MODE: "always" (v11 C50 늘 받고 끝까지 켜 둠) / "on" (기본) / "off" (의뢰 없음 = C14 비교) / "smart" (오늘 남은 켜 둔 시간이 의뢰 시간 이상일 때만 받음) /
#   "pause" (제안 비교: 끄면 실패 대신 다음에 켜면 이어서). --long-job
LONG_MODE = "stay"   # v11 C17 받은 날은 끝까지 켜 둠 (CLI --long-job 기본과 같게)
# v11 C18b 집마다 드롭률 비교 (_reports/c18b_tools가 채움). None = json 그대로 (box.per_stop이 있으면 그것, 없으면 per_hour).
# { "p": { 노선 id: 서는 집마다 상자 확률 }, "w": { brown·blue·gold·lost: 무게 }, "off": 꺼 둔 동안 = 켜 둔 확률 × 이것 (야간팀 비율 대신) }
STOP_BOX = None
BOOK_BONUS = True   # v11 C22 도감 보너스 (False = 도감은 모으되 상자·황금 배수 없음, 비교용)
BOX_ON = True   # v11 C18 택배 보관함 (--box off = 보관함 없음 비교: 보관함 옵션도 안 뜸)
COOL = [(7, 1.0), (21, 0.8), (10 ** 9, 0.65)]
PERSONAS = {
    "a": {"name": "A 퇴근 후 직장인 (판정 기준)", "week": [2, 2, 2, 2, 2, 4.5, 4.5], "cool": True, "skip": "a",
          "step": 40 / 60, "end": True, "games": 1 / 3, "knows": ("found", 15.0), "long_accept": 0.6},
    "b": {"name": "B 대학생", "week": [1.5, 3.5, 1.5, 3.5, 1.5, 5, 5], "cool": True, "skip": "b",
          "step": 25 / 60, "games": 0.5, "knows": ("found", 0.0), "long_accept": 0.7},
    "c": {"name": "C 종일 켜 두는 재택", "week": [9, 9, 9, 9, 9, 3, 3], "cool": True, "skip": "c",
          "step": 1.5, "evening": 20 / 60, "end": True, "games": 0.0, "knows": ("stage", 2), "cheap": True, "cube_evening": 5, "hold": False,
          "long_accept": 0.3},
    "d": {"name": "D 효율 게이머", "hours": lambda day: 8.0 if day <= 7 else 5.0,
          "step": 7.5 / 60, "games": 1.0, "knows": ("start",), "payback": True, "long_accept": 1.0, "pick_today": True},   # v11 C34b 명장 날 = 오늘
    "e": {"name": "E 찍먹", "hours": lambda day: {1: 1.5, 2: 0.0, 3: 1.0}.get(day, 1.0 if (day - 4) % 7 in (0, 2, 4) else 0.0),
          "step": 10 / 60, "games": 0.0, "knows": None, "guided": True, "cheap": True, "hold": False, "days": 7,   # 안내 = 할 일(첫 강화 등) 먼저
          "long_accept": 0.5},
}
JUDGE_PERSONA = {name: j[2:] for name, j in zip(("창업", "주택가 1위", "도시 1위"), CHAPTER_JUDGE)}   # A 판정 (켜 둔 시간 중앙값)
FIRST_MARKS = ["첫 강화 성공 (+1)", "첫 세팅 돌리기", "첫 퍼짐", "+5", "+10", "창업 (= 주택가 진입)"]
GUIDED_KINDS = ("setting_rolls", "setting_grade", "part_rolled", "rolls", "junk_book", "tickets_used")   # v11 C20 rolls·junk_book (잡옵 도감)도 큐브로, C24 무료권
UL = "unload_speed"


def n_unload(t):
    return sum(1 for line in t.parts["side_step"]["lines"] if (line[0] if isinstance(line, tuple) else line) == UL)


class PersonaPlayer(Player):
    """Player + 페르소나 하루 (켜 둔 시간·안 켜는 날·살펴보는 때·아는 정도·돈 쓰는 법·미니게임 날). 나머지는 판정 유저 그대로"""
    persona = None
    after_end = False   # True면 시즌 1 엔딩 뒤에도 SIM_DAYS까지 (0초 닿는 때를 잼)
    fine = 0.0          # > 0이면 켜 둔 구간을 이 시간 이하로 나눠 셈 (v11 C20 --quests20)

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.marks = {}       # 처음 일어난 일 → (켜 둔 분, 날)
        self.skip_days = set()
        self.knows = False
        self.zero_at = None   # 내 트럭 싣기·정차 0초가 된 (켜 둔 시간, 날)
        self.end_engine = None
        self.cube_today = 0
        self.h_now = 0.0
        self.hold = self._cfg("hold", True) and self.hold
        self.lj_rng = random.Random(hash(self.rng.getstate()[1][:4]))   # 의뢰 굴리기는 따로 (다른 굴림이 안 밀리게: off와 같은 유저)
        self.lj_next = None   # 다음 전화까지 켜 둔 시간 (None = 안 굴림)
        self.lj_left = 0.0    # 의뢰 남은 켜 둔 시간
        self.lj_bonus = 0.0   # 쌓인 배수 몫 (번 돈)
        self.lj_calls = self.lj_acc = self.lj_failed = 0
        self.lj_call_at = []   # v11 C34b 의뢰 전화가 온 켜 둔 시간 (시골 "새로운 것" 간격용)
        self.lj_paid = self.lj_lost = 0.0
        self.lj_mult = 1.0    # v11 C17 받은 의뢰 배수
        self.lj_extra = 0.0   # "stay": 의뢰를 끝내려고 더 켜 둔 시간 합
        self.lj_by = {}       # 의뢰 id → [받음, 완료]
        self.lj_job = ""
        self.lj_bag = []      # v11 C50 셔플 백 (이번 사이클 남은 맵)
        self.lj_last = ""     # 마지막 맵
        self.day_on = 0.0     # 오늘 지난 켜 둔 시간
        self.one_wallet = self._cfg("cube_evening") is not None or self._cfg("guided", False)
        if self.one_wallet:   # 큐브를 가끔만 돌리는 유저: 세팅 몫을 따로 안 떼고 한 지갑 (안 그러면 쓰지 않는 세팅 몫이 쌓여 놂)
            self.share = 0.0
        self._learn()

    def _cfg(self, key, default=None):
        return PERSONAS[self.persona].get(key, default)

    def day_hours(self, day):
        wd = (day - 1) % 7
        if wd == 0:   # 새 주: 안 켜는 날 뽑기
            kind, r = self._cfg("skip"), self.rng
            if kind == "a":
                self.skip_days = {d for d in range(5) if r.random() < 0.3} | ({r.choice([5, 6])} if r.random() < 0.3 else set())
            elif kind == "b":
                self.skip_days = {r.randrange(7)}
            elif kind == "c":
                self.skip_days = {r.choice([5, 6])}
        fn = self._cfg("hours")
        if fn is not None:
            H = fn(day)
        else:
            H = 0.0 if wd in self.skip_days else float(self._cfg("week")[wd])
            if self._cfg("cool"):
                H *= next(f for last, f in COOL if day <= last)
        self.H = H
        self.day_on = 0.0
        self.games = self.rng.random() < self._cfg("games", 0.0)
        self.cube_today = 0
        return H

    def finished(self):
        return (self.rank1_day is not None and not self.after_end) or self.t_day + 1 >= self._cfg("days", SIM_DAYS)

    def look_after(self, h, w, H, chk):
        step = self._cfg("step")
        # 정해진 칸마다 보는데, 다음 살 것까지(w) 사이 칸은 볼 게 없어 건너뜀 (결과 같음, 빠름)
        nh = math.inf if w == math.inf else h + step * max(1, math.ceil(w / step - 1e-9))
        ev = self._cfg("evening")
        if ev and h < H - ev - 1e-9:
            nh = min(nh, H - ev)
        if self._cfg("end") and h < H - 1.0 / 60.0 - 1e-9:
            nh = min(nh, H - 1.0 / 60.0)
        return nh

    def _learn(self):
        """상하차 80% 규칙을 알게 되는 때: 그 뒤 새 능력치 포인트는 상하차 → 협상 → 친절"""
        k = self._cfg("knows")
        if self.knows or k is None:
            return
        if (k[0] == "start" or (k[0] == "found" and self.found_on is not None and self.on_hours >= self.found_on + k[1] - 1e-9)
                or (k[0] == "stage" and self.stage >= k[1])):
            self.knows = True
            self.build = BUILDS["speed"][1]
            self._assign_points()

    def act(self, day):
        self.h_now = (day - math.floor(day)) * 24.0
        self._learn()
        if self._cfg("cheap"):   # 싼 것부터: 강화(한 번 값이 쌈)를 보조 트럭·창고·업그레이드보다 먼저
            while True:
                self._sign()
                self._hand()
                self._quests()
                self._buy_for_quest()
                self._found()
                self._chapter_check()
                self._enhance(day)
                self._buy_helpers()
                self._settings()
                self._buy_depot()
                self._buy_ups()
                self._buy_wraps()
                self._pick_routes()
                self._achievements()
                if not self._quests():
                    break
        else:
            super().act(day)
        self._watch()

    def _earn(self, hours):
        if self.fine and hours > self.fine + 1e-9:   # v11 C20 할 일 표: 배송·작은 창 할 일이 끝나는 때를 1분까지
            n = math.ceil(hours / self.fine - 1e-9)
            for _ in range(n):
                self._earn(hours / n)
            return
        super()._earn(hours)
        self._long_job(hours)
        self.day_on += hours
        self._learn()
        self._watch()

    def _long_job(self, hours):
        """v11 C50 장거리 의뢰 (long_job.gd 평균): 내 트럭 unlock_star부터 켜 둔 every_hours 사이 고르게 전화 (맵 = 셔플 백, 운행 시간 = 그 맵 후보 중 고르게)
        → long_accept 확률로 받음 (LONG_MODE "always" = 늘, "smart" = 오늘 남은 켜 둔 시간이 운행 시간 이상일 때만) → 운행 시간 동안 내 트럭 내 돈은
        안 들어오고 (super()._earn이 더한 것을 되돌림) 그 × 배수를 쌓아 끝나면 한 번에 받음 (_shift_end: 그날 끄면 실패 = 쌓인 돈 전부 버림).
        뺀 것 (짧아서): 울리는 10분, 급송 중 시계 멈춤, 바퀴 끝까지 기다림, 의뢰 중 내 트럭 급송 몫"""
        b0, t0 = self.b0, self.trucks[0]
        left = hours
        while left > 1e-12:
            if self.lj_left > 0.0:
                used = min(left, self.lj_left)
                mine = self.bt(t0).hourly(t0.star, t0.tot, self.ab, (False, self.stage)) * used   # 내 트럭 내 돈 (세금 뗀 뒤)
                self._income(-mine)   # 의뢰 동안 내 트럭 돈은 안 들어옴 (super()._earn이 이미 더함 → 되돌림)
                self.lj_bonus += mine * self.lj_mult
                self.lj_left -= used
                left -= used
                if self.lj_left <= 1e-12:
                    self.lj_left = 0.0
                    self._income(self.lj_bonus)
                    self.lj_paid += self.lj_bonus
                    self.lj_bonus = 0.0
                    self.lj_done += 1
                    self.lj_by[self.lj_job][1] += 1
                    self.lj_next = None
                continue
            if LONG_MODE == "off" or t0.star < b0.long_unlock:   # v11 C34b 시골 +10부터
                return
            if self.lj_next is None:
                self.lj_next = self.lj_rng.uniform(*b0.long_every)
            used = min(left, self.lj_next)
            self.lj_next -= used
            left -= used
            if self.lj_next > 1e-12:
                continue
            self.lj_calls += 1
            self.lj_call_at.append(self.on_hours - left)   # _earn이 on_hours를 이미 더함 → 이 구간 끝에서 남은 만큼 앞
            self.lj_next = None
            room = self.H - (self.day_on + hours - left)
            ids = [j[0] for j in b0.long_jobs]   # LongJob._pick: 셔플 백, 새 사이클 첫 맵 ≠ 앞 사이클 마지막 맵
            if not self.lj_bag:
                self.lj_bag = list(ids)
            pool = [x for x in self.lj_bag if x != self.lj_last] if len(self.lj_bag) == len(ids) > 1 else self.lj_bag
            jid = self.lj_rng.choice(pool)
            self.lj_bag.remove(jid)
            self.lj_last = jid
            jm = b0.long_jobs[ids.index(jid)][2]
            jh = self.lj_rng.choice(b0.long_jobs[ids.index(jid)][1])
            p_acc = 1.0 if LONG_MODE == "always" else self._cfg("long_accept", 0.0)
            if self.lj_rng.random() < p_acc and (LONG_MODE != "smart" or room >= jh - 1e-9):
                self.lj_acc += 1
                self.lj_left, self.lj_mult, self.lj_job = jh, jm, jid
                self.lj_by.setdefault(jid, [0, 0])[0] += 1
                self.lj_bonus = 0.0
                if LONG_MODE in ("stay", "always") and room < jh:   # 받은 날은 끝날 때까지 켜 둠
                    self.lj_extra += jh - room
                    self.H += jh - room

    def _shift_end(self):
        if self.lj_left > 0.0 and LONG_MODE != "pause":   # 의뢰 중에 끔 → 실패 (LongJob.fail "quit"). "pause" = 제안 비교: 다음에 켜면 이어서
            self.lj_failed += 1
            self.lj_lost += self.lj_bonus
            self.lj_left = 0.0
            self.lj_bonus = 0.0

    def _may_advance(self):
        return self.lj_left <= 0.0

    def _watch(self):
        m, d = self.on_hours * 60.0, self.t_day
        for name, ok in (("첫 강화 성공 (+1)", self.best >= 1), ("첫 세팅 돌리기", self.rolls >= 1), ("첫 퍼짐", self.destroys >= 1),
                         ("+5", self.best >= 5), ("+10", self.best >= 10), ("창업 (= 주택가 진입)", self.stage >= 1)):
            if ok and name not in self.marks:
                self.marks[name] = (m, d)
        t = self.trucks[0]
        if self.zero_at is None and self.bt(t).unload_left(t.tot, self._ab_of(t)) <= 0.0:
            self.zero_at = (self.on_hours, self.t_day)
        if self.end_engine is None and self.ch_first.get(3):
            self.end_engine = self.engine_share()

    def engine_share(self):
        """모든 트럭 단계를 +0으로 돌리면 잃는 시간당 내 돈 몫 (큐브·능력치는 그대로)"""
        tot = self.hourly_net_all()
        lost = sum(self.bt(x).hourly(x.star, x.tot, self._ab_of(x), (x.helper, self.stage))
                   - self.bt(x).hourly(0, x.tot, self._ab_of(x), (x.helper, self.stage)) for x in self.trucks)
        return lost / tot if tot > 0 else 0.0

    def _roll_part(self):
        if self.knows:   # 사이드 스텝 상하차를 먼저 노림 (트럭마다, 내 트럭부터, 2줄까지)
            for t in self.trucks:
                if self._open(t, "side_step") and n_unload(t) < min(2, self.b.lines_by_grade[t.parts["side_step"]["grade"]]):
                    return t, "side_step"
        return super()._roll_part()

    def _settings(self):
        if self.one_wallet:   # 돌리는 돈은 강화 몫 지갑에서
            self.set_money, self.money = self.set_money + self.money, 0.0
            try:
                self._settings_rule()
            finally:
                self.money, self.set_money = self.money + self.set_money, 0.0
        else:
            self._settings_rule()

    def _settings_rule(self):
        cap = self._cfg("cube_evening")
        if cap is not None and (self.h_now < self.H - self._cfg("evening") - 1e-9 or self.cube_today >= cap):
            return
        if self._cfg("guided"):   # 할 일이 시킬 때만, 그 할 일이 끝날 때까지
            while self.quest_index < len(self.b.quests) and self.b.quests[self.quest_index]["kind"] in GUIDED_KINDS:
                q = self.b.quests[self.quest_index]
                tp = super()._roll_part()
                if self._quest_value(q) >= q["target"] or tp is None or self.set_money < self._roll_price(tp[0].parts[tp[1]]["grade"]):
                    return
                self._roll(*tp)
                self._quests()
            return
        if cap is None:
            super()._settings()
            return
        while self.cube_today < cap:
            tp = self._roll_part()
            if tp is None or self.set_money < self._roll_price(tp[0].parts[tp[1]]["grade"]):
                return
            self._roll(*tp)
            self.cube_today += 1

    def _pick_day(self, weekday):
        return weekday if self._cfg("pick_today") else super()._pick_day(weekday)

    def _enhance(self, day):
        t = self._enhance_target()
        nxt = self._helper_next() if self._cfg("payback") and t is not None and t.star >= 18 else None
        if nxt is not None and self._helper_payback(nxt[1]) <= self._press_payback(t):
            return   # 보조 트럭 값을 모음 (본전 짧은 것부터. v11 C44 전에는 +18부터 늘 모음 → 엔진이 센 C44 규칙에서 손해)
        super()._enhance(day)

    def _helper_payback(self, price):
        """v11 C44 D: 보조 트럭 본전 시간 = (값 + +0 → +18 기대 강화비) ÷ +18 세팅 없는 보조 트럭 시간당 내 돈"""
        b = self.base()
        climb = sum(b.cost[s] / b.success[s] for s in range(18))   # +18 아래는 퍼짐 0
        return (price + climb) / b.hourly(18, b.tier_fx(18), None, (True, self.stage))

    def _press_payback(self, t):
        """v11 C44 D: 트럭 t 강화 한 단계 본전 시간 = 기대 비용 (1번 값 ÷ 성공) ÷ 성공하면 느는 시간당 내 돈 (퍼짐 손해는 뺌)"""
        b = self.bt(t)
        if t.star >= b.max_star:
            return math.inf
        cut, ab = (t.helper, self.stage), self._ab_of(t)
        up = {**{k: v for k, v in t.tot.items() if not k.startswith("tier_")}, **b.tier_fx(max(t.top, t.star + 1))}
        gain = b.hourly(t.star + 1, up, ab, cut) - b.hourly(t.star, t.tot, ab, cut)
        return b.cost_now(t.star, cut=t.tot.get("tier_cut", 0.0)) / b.success[t.star] / gain if gain > 0 else math.inf


def run_persona(b, key, n, seed, after_end=False):
    PersonaPlayer.persona, PersonaPlayer.after_end = key, after_end
    master = random.Random(seed)
    days = PERSONAS[key].get("days", SIM_DAYS)
    return [PersonaPlayer(b, 0.0, random.Random(master.random()), True).run(days) for _ in range(n)]


def persona_rows(ps):
    """유저 묶음 → 표 칸 (켜 둔 시간·날 중앙값 [10~90%], 장마다 머문 시간, 0초, 엔진 몫, 살 게 없는 구간)"""
    n = len(ps)
    out = {}
    for name, ch in (("창업", 1), ("주택가 1위", 2), ("도시 1위", 3)):
        at = [((p.found_on, p.agency_day) if p.found_on is not None else None) if ch == 1 else p.ch_first.get(ch) for p in ps]
        hrs = [math.inf if x is None else x[0] for x in at]
        dys = [math.inf if x is None else int(x[1]) + 1 for x in at]
        out[name] = (pct(hrs, 0.5), pct(hrs, 0.1), pct(hrs, 0.9), pct(dys, 0.5), sum(1 for x in at if x) / n)

    def dwell(p):
        a = (p.found_on, p.agency_day) if p.found_on is not None else None
        s2, s3 = p.ch_first.get(2), p.ch_first.get(3)
        h = [a[0] if a else math.inf, s2[0] - a[0] if a and s2 else math.inf, s3[0] - s2[0] if s2 and s3 else math.inf]
        d = [a[1] if a else math.inf, s2[1] - a[1] if a and s2 else math.inf, s3[1] - s2[1] if s2 and s3 else math.inf]
        return h, d
    dw = [dwell(p) for p in ps]
    out["dwell"] = [(pct([x[0][k] for x in dw], 0.5), pct([x[0][k] for x in dw], 0.1), pct([x[0][k] for x in dw], 0.9),
                     pct([x[1][k] for x in dw], 0.5), pct([x[1][k] for x in dw], 0.1)) for k in range(3)]
    z = [p.zero_at for p in ps]
    out["zero"] = (pct([x[0] if x else math.inf for x in z], 0.5), pct([int(x[1]) + 1 if x else math.inf for x in z], 0.5),
                   sum(1 for x in z if x) / n, sum(1 for p in ps if p.zero_at and p.ch_first.get(3) and p.zero_at[0] < p.ch_first[3][0]) / n)
    eng = [p.end_engine for p in ps if p.end_engine is not None]
    out["engine"] = st.median(eng) if eng else math.nan
    gap = lambda p, ch: max([w for h, w, c in p.waits if c == ch and 10.0 / 60.0 < w < math.inf] or [0.0]) * 60.0
    out["wait"] = (st.median(gap(p, 1) for p in ps), st.median(gap(p, 2) for p in ps), st.median(gap(p, 3) for p in ps))
    r1 = [p.ch_first[1][0] if 1 in p.ch_first else math.inf for p in ps]   # v11 C34 시골 1위
    w1 = [p.found_on - p.ch_first[1][0] for p in ps if p.found_on is not None and 1 in p.ch_first]
    out["rural1"] = (pct(r1, 0.5), pct(r1, 0.1), pct(r1, 0.9), st.median(w1) * 60.0 if w1 else math.nan, pct(w1, 0.9) * 60.0 if w1 else math.nan)

    def rural_gap(p, more):   # 시골 안 (창업까지) 새로운 것 사이 가장 긴 간격 (분): 할 일·업그레이드·업적 (첫 3시간 표와 같음) (+ 순위 오름 (+ 장거리 전화))
        end = p.found_on if p.found_on is not None else p.on_hours
        extra = (list(p.rank_ups) if more >= 1 else []) + (list(getattr(p, "lj_call_at", [])) if more >= 2 else [])
        ts = sorted([t for t, k, e in p.events if t <= end] + [t for t in extra if t <= end])
        return max(b2 - a2 for a2, b2 in zip([0.0] + ts, ts + [end])) * 60.0
    out["rural_gap"] = [(pct(g, 0.5), pct(g, 0.1), pct(g, 0.9)) for g in ([rural_gap(p, k) for p in ps] for k in range(3))]
    offs = [p.off_share_end if p.off_share_end is not None else p.off_earned / max(p.all_earned, 1.0) for p in ps]
    out["off"] = st.median(offs)
    out["on"] = st.median(p.on_hours / max(p.t_day, 1e-9) for p in ps)   # 하루 평균 켜 둔 시간 (안 켜는 날 포함)
    def bought_gap(p, k):   # v11 C35 장 k(0~2) 안 실제로 아무것도 안 산 가장 긴 구간 (분): 그 장 시작 ~ 끝 사이 돈 쓴 때들의 간격
        a = [0.0, p.found_on, (p.ch_first.get(2) or (None,))[0]][k]
        z = [p.found_on, (p.ch_first.get(2) or (None,))[0], (p.ch_first.get(3) or (None,))[0]][k]
        if a is None or z is None:
            return math.nan
        ts = [t for t in p.spend_at if a <= t <= z]
        return max(b2 - a2 for a2, b2 in zip([a] + ts, ts + [z])) * 60.0
    out["bought_gap"] = [st.median([g for g in (bought_gap(p, k) for p in ps) if g == g] or [math.nan]) for k in range(3)]
    out["long"] = long_row(ps)
    out["box"] = box_row(ps)
    return out


def box_row(ps):
    """v11 C18 보관함 (끝날 때까지): 하루에 받은 갈색·파랑·황금·분실물 (1인 평균 ÷ 날), 상자 돈 ÷ 번 돈, 무료권 받음·씀, 상자 스페어, 호출권, 처음 2시간 상자"""
    n = len(ps)
    days = [max(p.t_day, 1e-9) for p in ps]
    per_day = {k: sum(p.box_n[k] / d for p, d in zip(ps, days)) / n for k in ("brown", "blue", "gold", "lost")}
    book = {k: [p.book_all.get(k) for p in ps] for k in (1, 2, 3, 4)}   # v11 C22 물건 전부 단계 k (날)
    return (per_day, st.median(p.box_money / max(p.all_earned, 1.0) for p in ps), sum(p.tickets_got for p in ps) / n,
            sum(p.tickets_used for p in ps) / n, sum(p.box_spares for p in ps) / n, sum(p.box_calls for p in ps) / n,
            st.median(p.box_2h for p in ps), st.median(p.t_day for p in ps),
            book, st.median(p._book_bonus()[0] for p in ps), st.median(p._book_bonus()[1] for p in ps), st.median(sum(p.book) for p in ps))


def long_row(ps):
    """v11 C15 장거리 의뢰 (끝날 때까지 = 도시 1위 또는 마지막 날): 1인 평균 전화·받음·완료·실패, 실패 몫 (받은 것 중), 받은 배수 몫 ÷ 번 돈, 잃은 몫 ÷ 번 돈"""
    n = len(ps)
    acc = sum(p.lj_acc for p in ps)
    by = {}
    for p in ps:
        for k, (a, d) in p.lj_by.items():
            by.setdefault(k, [0, 0])
            by[k][0] += a / n
            by[k][1] += d / n
    return (sum(p.lj_calls for p in ps) / n, acc / n, sum(p.lj_done for p in ps) / n, sum(p.lj_failed for p in ps) / n,
            sum(p.lj_failed for p in ps) / max(acc, 1), st.median(p.lj_paid / max(p.all_earned, 1.0) for p in ps),
            st.median(p.lj_lost / max(p.all_earned, 1.0) for p in ps), sum(p.lj_extra for p in ps) / n, by)


def report_persona(b, key, n, seed, after_end=False):
    cfg = PERSONAS[key]
    ps = run_persona(b, key, n, seed, after_end)
    print(f"\n■ {cfg['name']} ({key}) {n}명 seed {seed}, {cfg.get('days', SIM_DAYS)}일까지{', 엔딩 뒤에도' if after_end else ' (도시 1위에서 멈춤)'}")
    if key == "e":
        print("  처음 일어나는 일 (켜 둔 분 중앙값 [10%~90%] · 며칠째, 일어난 비율):")
        for name in FIRST_MARKS:
            got = [p.marks[name] for p in ps if name in p.marks]
            print(f"    {name}: " + (f"{st.median(x[0] for x in got):.0f}분 [{pct([x[0] for x in got], 0.1):.0f} ~ {pct([x[0] for x in got], 0.9):.0f}] · "
                                    f"{st.median(int(x[1]) + 1 for x in got):g}일째, {len(got) / n * 100:.0f}%" if got else "첫 주 안에 없음"))
        two = [sum(1 for v in p.marks.values() if v[0] <= 120.0) for p in ps]
        print(f"    처음 2시간 안에 일어난 일 수 중앙값 {st.median(two):g}개 / {len(FIRST_MARKS)}")
        print(f"    1주 뒤: 켜 둔 {st.median(p.on_hours for p in ps):.1f}시간, 내 트럭 +{st.median(p.star for p in ps):g} "
              f"[{pct([p.star for p in ps], 0.1):g} ~ {pct([p.star for p in ps], 0.9):g}], 창업 {sum(1 for p in ps if p.stage >= 1) / n * 100:.0f}%, "
              f"돌리기 {st.median(p.rolls for p in ps):g}번, 시간당 내 돈 {won(st.median(p.hourly_net_all() for p in ps))}")
        print_long(cfg, long_row(ps))
        print_box(box_row(ps))
        return None
    r = persona_rows(ps)
    fh = lambda x: "못 감" if x == math.inf else f"{x:.1f}h"
    fd = lambda x: "못 감" if x == math.inf else f"{x:g}일째"
    for name in ("창업", "주택가 1위", "도시 1위"):
        m, lo, hi, d, reach = r[name]
        judge = JUDGE_PERSONA.get(name) if key == "a" else None
        print(f"  {name}: {fh(m)} [{fh(lo)} ~ {fh(hi)}] · {fd(d)}, 닿은 {reach * 100:.0f}%"
              + (f" | 목표 {judge[0]:g}~{judge[1]:g}h {'✔' if judge[0] <= m <= judge[1] else '✘'}" if judge else ""))
    cells = [f"{nm} {fh(h)} [{fh(lo)} ~ {fh(hi)}] · {d:.1f}일 (하위 10% {d10:.1f}일)" for nm, (h, lo, hi, d, d10) in zip(("시골", "주택가", "도시"), r["dwell"])]
    print("  장마다 머문 시간 (켜 둔 · 날): " + " | ".join(cells))
    zh, zd, zr, zb = r["zero"]
    print(f"  0초 (합 {b.unload_zero_at * 100:g}%): 켜 둔 {fh(zh)} · {fd(zd)}, {'90일' if after_end else '엔딩까지'} 안에 닿은 {zr * 100:.0f}% "
          f"(엔딩 전에 닿은 {zb * 100:.0f}%) | 엔진 몫 (엔딩 때, 모든 트럭 +0이면 잃는 몫) {r['engine'] * 100:.0f}%")
    m1, lo1, hi1, w50, w90 = r["rural1"]
    print(f"  시골 1위 (v11 C34): {fh(m1)} [{fh(lo1)} ~ {fh(hi1)}] | 1위 → 창업 기다린 켜 둔 시간 중앙값 {w50:.0f}분 (상위 10% {w90:.0f}분)")
    (g0, g0lo, g0hi), (g1, g1lo, g1hi), (g2, g2lo, g2hi) = r["rural_gap"]
    print(f"  시골 안 새로운 것 사이 가장 긴 간격 (할 일·업그레이드·업적): 중앙값 {g0:.0f}분 [{g0lo:.0f} ~ {g0hi:.0f}] | "
          f"순위 오름까지 넣으면 {g1:.0f}분 [{g1lo:.0f} ~ {g1hi:.0f}] | 장거리 의뢰 전화까지 {g2:.0f}분 [{g2lo:.0f} ~ {g2hi:.0f}]")
    print(f"  실제로 아무것도 안 산 가장 긴 구간 중앙값 (v11 C35): 1장 {r['bought_gap'][0]:.0f}분 · 2장 {r['bought_gap'][1]:.0f}분 · 3장 {r['bought_gap'][2]:.0f}분")
    print(f"  가장 긴 살 게 없는 구간 중앙값: 1장 {r['wait'][0]:.0f}분 · 2장 {r['wait'][1]:.0f}분 · 3장 {r['wait'][2]:.0f}분 | 꺼 둔 동안 번 돈 몫 {r['off'] * 100:.0f}% | "
          f"하루 평균 켜 둔 {r['on']:.2f}시간")
    if b.rank_reward_hours > 0 or b.rank_reward_top_hours > 0:   # v11 C35
        got = [p.rank_reward_got / max(p.all_earned, 1.0) for p in ps]
        print(f"  순위 보상 (v11 C35, {b.rank_reward_hours:g}시간 · 1위 {b.rank_reward_top_hours:g}시간): 받은 돈 = 번 돈의 {st.median(got) * 100:.1f}% (중앙값), "
              f"1인 평균 {st.mean(len(p.reward_at) for p in ps):.1f}번")
    print_long(cfg, r["long"])
    print_box(r["box"])
    return r


def print_box(row):
    pd, share, got, used, spares, calls, first2h, days, book, drop, gold, things = row
    print(f"  보관함 ({'on' if BOX_ON else 'off'}): 하루 갈색 {pd['brown']:.1f} · 파랑 {pd['blue']:.2f} · 황금 {pd['gold']:.2f} · 분실물 {pd['lost']:.2f} | "
          f"상자 돈 = 번 돈의 {share * 100:.1f}% | 1인 무료권 {got:.0f}장 (씀 {used:.0f}) · 스페어 {spares:.1f}개 · 명장 호출권 {calls:.2f}장 "
          f"({days:.0f}일 동안: 스페어 {days / max(spares, 1e-9):.0f}일에 1개 · 호출권 {days / 7 / max(calls, 1e-9):.1f}주에 1장) | 처음 켜 둔 2시간에 연 상자 {first2h:.1f}개")
    if things:   # v11 C22 도감
        cell = []
        for k, need in zip((1, 2, 3, 4), (1, 5, 10, 30)):
            got_k = [x for x in book[k] if x is not None]
            cell.append(f"전부 {need}개 " + (f"{st.median(int(x[1]) + 1 for x in got_k):g}일째 (닿은 {len(got_k) / len(book[k]) * 100:.0f}%)" if got_k else "못 감"))
        print(f"  도감 ({'보너스 on' if BOOK_BONUS else '보너스 off'}): 끝날 때 1인 물건 {things:.0f}개, 보너스 상자 ×{drop:.3f} · 황금 ×{gold:.2f} | " + " · ".join(cell))


def print_long(cfg, row):
    calls, acc, done, failed, fail_share, paid, lost, extra, by = row
    print(f"  장거리 의뢰 ({LONG_MODE}, 받는 확률 {cfg.get('long_accept', 0.0) * 100:.0f}%): 1인 평균 전화 {calls:.1f} · 받음 {acc:.1f} · 완료 {done:.1f} · "
          f"실패 {failed:.1f} (받은 것 중 {fail_share * 100:.0f}%) | 받은 총수입 (v11 C50: 평소 몫 + 덤) = 번 돈의 {paid * 100:.1f}%, 실패로 잃은 몫 {lost * 100:.1f}% (중앙값)"
          f" | 끝내려고 더 켜 둔 {extra:.1f}시간 | 지역별 받음/완료 " + ", ".join(f"{k or '하나'} {a:.1f}/{d:.1f}" for k, (a, d) in sorted(by.items())))


def report_personas(b, keys, n, seed, after_end=False):
    for k in keys:
        report_persona(b, k, 100 if k == "d" and n > 100 else n, seed, after_end)   # D는 오래 걸려 100명

# ---------------- v11 C20 처음 할 일 표 ----------------
Q20_FIRST = 20       # 앞 할 일 수 (지시서 C20 새 순서 19개 + 그 다음 하나)
Q20_GAP = 15.0       # 이보다 긴 빈 구간 (분)이면 표시
Q20_DAYS = 7


def report_quests20(b, key, n, seed):
    """v11 C20: 페르소나가 앞 할 일을 끝내는 켜 둔 분 (배송은 1분 구간으로 세어 끝나는 때를 맞춤). 손으로 하는 일(상자 열기·지도·미니게임·작은 창)은
    살펴볼 때 함 (_hand). 두 가지: 페르소나가 살펴보는 간격 그대로 / 처음엔 1분마다 봄 (새 유저는 화면을 자주 봄, --first3h와 같음)"""
    ids = [q["id"] for q in b.quests[:Q20_FIRST]]
    cols = []
    for step in (None, FIRST_STEP):
        k2 = key if step is None else key + "_q20"
        PERSONAS[k2] = {**PERSONAS[key], "step": step or PERSONAS[key]["step"]}
        P = type("P", (PersonaPlayer,), {"persona": k2, "fine": 1.0 / 60.0})
        master = random.Random(seed)
        ps = [P(b, 0.0, random.Random(master.random()), True).run(Q20_DAYS) for _ in range(n)]
        if k2 != key:
            del PERSONAS[k2]
        cols.append([{e: t * 60.0 for t, k, e in p.events if k == "quest"} for p in ps])
    cfg = PERSONAS[key]
    print("=" * 100)
    print(f"■ v11 C20 처음 할 일 — {cfg['name']}: 끝내는 켜 둔 분 중앙값 [하위 10% ~ 상위 10%], {n}명, seed {seed}, {Q20_DAYS}일까지 "
          f"(살펴보는 간격 {cfg['step'] * 60:g}분 그대로 | 처음엔 {FIRST_STEP * 60:g}분마다 봄). 앞 할 일과의 간격 > {Q20_GAP:g}분이면 ◀")
    print("=" * 100)
    print("    할 일              | 그대로: 분 [10% ~ 90%]  간격 | 1분마다: 분 [10% ~ 90%]  간격 | 못 끝냄 (그대로)")
    prev = [[0.0] * n, [0.0] * n]
    for qid in ids:
        cells = []
        for c, at in enumerate(cols):
            ts = [x.get(qid, math.inf) for x in at]
            gaps = [t - p0 for t, p0 in zip(ts, prev[c])]
            med, gap = pct(ts, 0.5), pct(gaps, 0.5)
            f = lambda v: "못 함" if v == math.inf else f"{v:.0f}"
            cells.append(f"{f(med):>5} [{f(pct(ts, 0.1)):>4} ~ {f(pct(ts, 0.9)):>4}] {f(gap):>4}{' ◀' if gap > Q20_GAP else '  '}")
            prev[c] = ts
        miss = sum(1 for x in cols[0] if qid not in x) / n * 100
        print(f"    {qid:<18} | " + " | ".join(cells) + f" | {miss:4.0f}%")
    print()


if __name__ == "__main__":
    main()


