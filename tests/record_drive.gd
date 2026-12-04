## 운전 화면 진짜 창 녹화 (눈으로 확인용. 사용자 규칙: 화면을 바꾸면 "끝" 전에 진짜 창 10초 녹화를 보고 목표와 비교). 확인 목록(check_*.gd)이 아님.
## 진짜 게임 창을 띄워 시골 노선 운전 화면을 진짜 시간으로 달리며 every초마다 창 그림(글자 층까지 들어간 최종 화면)을 PNG로 저장.
## 진짜 저장·설정 파일은 안 건드림 (user://test_rec.json, user://test_rec_settings.cfg 를 쓰고 끝나면 지움. shot_screens.gd와 같은 방식).
## 시작 상태: 새 게임(시골), 1번 집까지 구간 한가운데 → 1배면 약 3초 뒤 첫 배달 정차, 그 뒤 약 6초마다
## 옵션 (-- 뒤에): --out=<폴더> (필수, f_0000.png …), --mode=big(기본: 큰 화면 창 모드 2배 960×540) | small(작은 창 1배. v11 옆 화면이면 가로 480×270),
##   --seconds=10, --every=0.2, --speed=<강화 단계 0~30> (기본 0 = ×1.0, 20 = ×3.0. 배수로는 못 줌)
## U15 --route=town|city|long (기본 town = 시골): 시험 저장을 그 노선이 열린 상태로 (city = 대리점 창업 → 주택가, long = 대리점 + 장거리 스위치 +
##   그 트럭 단계를 장거리 여는 단계(routes.long.unlock_star) 이상으로 → 첫 바퀴부터 고속도로). 옆 화면은 그 노선 조각부터
##   v11 U25: long = 장거리 의뢰를 받은 상태 (전화가 울릴 때까지 켜 둔 시간을 돌리고 LongJob.accept → 이번 바퀴를 끝내 첫 프레임부터 고속도로,
##   왼쪽 위 "장거리 의뢰 … 남음" 줄). 준비 동안 쌓인 알림(전화 옴 등)은 버림 (녹화 첫 장면을 가림)
##   U26 --job=highway|coast|desert|snow (--route=long만): 그 지역 의뢰가 울릴 때까지 거절하고 다시 (LongJob.offer id) → 받음 → 옆 화면이 그 지역 맵.
##   그 지역 의뢰가 200번 안에 안 오면 [주의] 줄
## v11 옆 화면 (Feel.DRIVE_VIEW "side"): --village=1|2|3 = 그 노선 그 마을 첫 조각이 화면 왼쪽 끝에서 시작 (그 뒤는 게임 진행대로 달림. U91 주택가 4곳·도시 5곳, 고속도로는 1개),
##   --gap = 그 마을(없으면 1번) 뒤 사이 구간이 오른쪽 끝에서 들어와 녹화 시간 안에 다 지나가게 — 녹화 동안 진행 대신 일정한 빠르기로 달림
##   (side_view.cruise. 사이 구간 2조각 + 화면 한 장 = 땅 1,800칸 ÷ 녹화 초 → 10초면 약 190칸/초 = 1배의 약 6배, 서지 않음)
##   --leave (v11 U72) = 짐 싣는 중 (물류센터 셔터 앞)에서 시작해 LEAVE_BEFORE초 뒤 떠남 → 싣기 직후 첫 배송 (--speed=20이면 뿌리기)
##   --depot (U10) = 마지막 서는 곳 뒤 복귀 길에서 시작해 녹화 40%쯤에 바퀴가 끝나고 물류센터 앞에서 "짐 싣는 중" (땅을 그 물류센터 셔터가 바퀴 끝에 트럭 옆으로 오게 옮김)
##   --fuel (U13) = --depot처럼 복귀 길에서, 단 이번 바퀴가 주유하는 바퀴 (fuel_laps = fuel_every_laps − 1 → Trip.laps_to_fuel 1)이고 기름값이 쌓여 있어
##     녹화 30%쯤 바퀴 끝에 주유소 주유기 옆 "주유 중" + "-N원" → SIDE_GAS_SECONDS 뒤 물류센터로 → "짐 싣는 중" (10초면 끝 1.5초쯤).
##     시험 저장 돈·쌓인 기름값 = FUEL_PAID (넉넉) / --fuel=debt 는 FUEL_DEBT (모자람 → "-N원" 아래 "외상 N원"). 이번 바퀴 배송은 다 한 것으로 (돈이 안 바뀌게)
## --garage (U13): 정비소 [강화] (내 트럭 --speed 단계)를 연 채 시작 → GARAGE_SHOW초 (엔진 힘 막대 다음 칸 깜빡임) → [강화] 성공 → 새 단계 글자 GARAGE_RESULT초
##   → big: [뒤로] 마을 → [뒤로] 운전 화면 (배수 글자 한 번 튐) / small: [작게] → 작은 창 (배수 글자 튐. 앞부분은 큰 화면 창 960×540이라 프레임 크기가 바뀜).
##   성공은 규칙을 안 바꾸고 씨앗으로: 뜸 동안만 Engine.time_scale 0 (바퀴·손님 굴리기가 m.rng를 안 씀, check_garage와 같은 방법) + 첫 난수가 성공인 씨앗.
##   강화 비용·스페어가 모자라면 시험 저장에 채움. 녹화 중 입력을 막아서 버튼은 pressed 신호로 누름. --speed는 최고 단계 아래
##   --garage=fail (v11 U50): 실패(유지) 씨앗. 계기판(U50) 조이기·긴장·결과가 [강화] 뒤에 그대로 찍힘
##   --master (v11 U54, --garage와 같이): 오늘 명장이 와 있고 보너스 = 강화비 할인 (cost_cut) → 명장 줄·할인된 비용 + 옆에 작게 원래 값
##   --garage=insured·--garage=premium (v11 U70): 보험이 막음 (계기판 방패 "보험이 막았다!") / 고급 스페어로 +17 (금색 "고급 스페어가 받쳤다 +17"). --speed는 퍼질 수 있는 단계
##     v11 U97: insured = 오늘 보험사, 대화 창 GARAGE_NPC초 → [터지면 보험사 수리] 스위치 꺼진 채 → GARAGE_SHOW 절반에 켬 (pressed 신호) → 퍼짐 → 수리 "보험이 막았다! −$N"
##   --garage=repair_short (v11 U97): 보험사 날 스위치를 켰지만 돈 = 강화 비용뿐 → 빨간 "돈이 모자라 수리 못 함" → 평소 퍼짐 (+15)
##   --garage=destroy (U33): 성공 대신 퍼짐 씨앗, 스페어 GARAGE_DESTROY_SPARES개로 시작 → 위 줄 "스페어 1/10" → 퍼져서 줄며 깜빡 (--speed는 퍼질 수 있는 단계)
## --minigame=load|route|scratch (v11 U18): 그 미니게임 창을 진짜 클릭으로 열고 (녹화 MINI_START초) → MINI_SOLVE초에 걸쳐 진짜 끌기·클릭으로 풀어 결과 글자까지 (큰 화면).
##   load = 물류센터 [짐 싣기] 칸을 연 채 시작 → [짐 싣기 시작] → 상자를 하나씩 끌어 짐칸을 다 채움 → "다음 N바퀴 적재량 +M%"
##   route = 급송을 받은 운전 화면에서 시작 → [지름길 찾기] → 가장 짧은 순서로 집을 하나씩 누름 → "급송 보상 ×N"
##   scratch = 오늘 중고 부품상이 와 있게 → 편지봉투 → [복권 긁기] → 가운데 카드 → 상 + 나머지 공개
##   이때만 버튼 입력을 켜 둠 (진짜 클릭을 넣으려고. 키·작은 창 누르기는 그대로 막음) → 녹화 중 마우스를 게임 창 위에 두지 말 것. --garage·--depot·--fuel과 같이 못 씀
## --ending (v11 U19): 대리점 운전 화면에서 녹화 ENDING_AT초에 처음 시내 1위 알림 (Company.check_first와 같은 { "type": "rank_first" } + 그 순간 값) →
##   큰 화면 1장 엔딩 창 → ENDING_CLOSE초에 진짜 클릭 [계속하기]. 시험 상태라 1위 순간 값은 꾸민 값 (내 매출 = 1위 라이벌 × ENDING_SALES_X, 걸린 날 ENDING_DAYS일)
## --guide (v11 U19): 새 게임 큰 운전 화면 → 처음 안내 (첫 배달 트럭 → [마을로 가기] → 마을 정비소 → [강화]). 첫 배달은 GUIDE_PARCEL_WAIT초까지 기다리고
##   안 끝나면 넘김 (줄에 찍음), 그 뒤 진짜 클릭으로 [마을로 가기] → 정비소 건물 → 잡담 넘기기. 이때는 버튼·마을 클릭 입력을 켜 둠 (마우스를 창 위에 두지 말 것)
## --tuning (v11 U22): 튜닝숍 적재함 (레이싱, 줄마다 다른 등급 → 등급 아이콘 A·B·B)을 연 채 시작 → TUNING_ROLL초에 진짜 클릭 [돌리기] → 고르는 화면
##   (지금 쓰는 것·새로 나온 것 박스와 줄마다 등급 아이콘, 세 줄 전부 부품 등급이면 반짝임) → TUNING_ODDS초에 진짜 클릭 [?] → 확률 창 → TUNING_CLOSE초에 [닫기].
##   돌리기 돈은 시험 저장에 채움. 이때만 버튼 입력을 켜 둠 (마우스를 창 위에 두지 말 것)
##   U23: [돌리기]는 특수 옵션 줄이 나오는 씨앗을 골라 굴림 (특수가 아직 안 뜨면 그대로) → 줄 하나씩 공개 (금색·회색, 셋째 줄 전 뜸) + 특수 줄에서 번쩍 →
##   [?] 창 설명 (잡옵 짝·특수·나중에 뜨는 옵션) → TUNING_GRAD초에 꾸민 결과 (프로토 이동 속도 3줄)를 진짜 클릭으로 골라 졸업 축하 + 탭 금 테두리
##   (graduation이 아직 빈 값이면 스티커 기록을 직접 넣음) → TUNING_DRIVE초에 [뒤로] 두 번 → 운전 화면 짐칸 옆 스티커. 14초 권장
## --persona (v11 U21): 큰 운전 화면에서 PERSONA_OPEN초에 진짜 F7 키 → "페르소나로 시작" 창 (data/debug_starts 목록) → PERSONA_PICK초에 진짜 클릭
##   (p1 7일째, 없으면 첫 버튼) → 그 저장으로 바뀌고 꺼 둔 동안 번 돈 창. 시험 저장·백업(test_rec_mine.json)은 끝나면 지움. 이때만 키·버튼 입력을 켜 둠
## --box (v11 U27): 큰 운전 화면, 보관함에 상자를 채움 (배송 1건마다 Box.tick_parcel을 여러 번, 황금·파랑이 하나씩 오거나 BOX_FILL번까지) → BOX_OPEN초에
##   진짜 클릭 보관함 아이콘 → 창 → BOX_PICK초에 가장 좋은 상자 그림 (흔들림 → 뚜껑 → 내용 줄) → BOX_ALL초에 [한 번에 다 열기]. 이때만 버튼 입력을 켜 둠.
##   C18 껍데기면 상자가 안 들어와 [주의] 줄 (빈 보관함 창만)
## --map (v11 U28): 대리점(주택가) 큰 운전 화면 → MAP_OPEN초 진짜 클릭 [지도] → 창 (처음 말풍선) → MAP_LOCK초 도시 자물쇠 (조건 줄) →
##   MAP_PICK초 시골 씰 → MAP_GO초 [여기로 가기] → 운전 화면이 시골 그림 (보기만). 이때만 버튼·지도 입력을 켜 둠
## --helper (v11 U36): 대리점 + 2호차 (큰 운전 화면 트럭 탭 "내 트럭 +N" "2호차 +N"). --map과 같이면 MAP_OPEN 전에 2호차 탭 → 지도는 2호차 동네를 바꿈 → MAP_BACK초 내 트럭 탭
##   --view=1 (v11 U81, --helper와 같이): 2호차를 +0으로, 짐 싣기를 마친 채 시작해 0.3초 뒤 그 트럭을 봄 (주택가 보조 트럭 보기 = U81 덧 4번 장면)
## --proto=N (v11 U37): 내 트럭 부품 앞 N개를 프로토타입 등급으로 (3개 이상이면 운전 화면 빛 꼬리, --tuning이면 그 부품 탭 금 테두리·반짝임. --tuning의 적재함은 그대로)
## --hook (v11 U39·U40): 큰 운전 화면, 내 트럭 --speed 단계, 돈 = 다음 강화 비용의 HOOK_START배 ("다음 강화" 줄 + 막대) → HOOK_READY초에 돈이 다 참
##   (모은 셈, 줄 금색 "강화 가능!" + 깜빡) → HOOK_CLICK초 진짜 클릭 줄 → 정비소 [강화] → HOOK_ENHANCE초 진짜 클릭 [강화] (성공 씨앗, 뜸 동안 진행 멈춤) →
##   HOOK_BACK초 진짜 클릭 [뒤로] 한 번 (U42: 줄로 왔으면 바로 운전 화면) → 트럭 위 "+N → +N+1"·"시간당 +N원 (+N%)" + 치고 나감 (3초).
##   정비소 사장 설명은 본 것으로, 처음 안내는 그대로 (U41: 돈이 차면 말풍선이 다음 강화 줄을 가리킴). HOOK_NOTE초에 알림 한 줄 (U44), HOOK_BOX초에 첫 상자 → 보관함 아이콘이 톡 나타남 (U41). 12초 권장
## --aura (v11 U46): 큰 운전 화면, AURA_STEP초마다 내 트럭 강화 단계를 다음 구간 (+5 → +10 → +15 → +18 → +20 → +25)으로 + 그 구간을 처음 넘은 것처럼
##   번쩍 + "+N 달성" (가게에서 강화로 넘는 진짜 길은 --hook --speed=9). 두 트럭이면 탭 글자 색도 (--helper)
## --pass (v11 U48): 큰 운전 화면, 대리점 (보조 트럭 +최고로 늘림 = 준비), 내 트럭은 가장 낮은 라이벌 바로 아래 → PASS_UP초에 한 단계 올림 = 순위가 오름
##   → 넘은 회사 트럭이 나오고 내가 휙 지나감 + "○○ 추월! N위" → PASS_SURGE초에 길 라이벌 (바로 위 회사, 더 빠름)을 앞에 두고 강화 성공 글 (거리가 좁혀짐)
## --pass=far (v11 U84): --pass와 같은데 PASS_UP초에 내 트럭 +20 (땅 ×3) + 보조 트럭 +최고를 더해 1위, 넘은 회사 매출 ÷ 내 매출 ≤ PASS_FAR_RATIO (훌쩍 넘은 회사가 휙 뒤로)
## --fold (v11 U53): 큰 운전 화면, 내 트럭 --speed 단계 (5 아래면 +5 구간을 넘는 걸 보게 4 권장) → FOLD_CLOSE초 판 [▲] (접힘 0.15초 → 한 줄 알약) →
##   FOLD_UP초 한 단계 오름 (강화 성공과 같은 값 바뀜 → U49 ×배 팝업, 구간을 넘으면 "+N 달성"·오라) → FOLD_OPEN초 [▼] (펼침). 버튼은 pressed 신호로
## --logo (v11 U55): 새 게임 큰 화면 → "우리 회사 로고를 고르세요" 창 (main.logo_ask = 1) → LOGO_PICK_A초·LOGO_PICK_B초에 로고를 바꿔 고름 (미리보기 트럭) →
##   LOGO_GO초 [이걸로 시작] → 운전 화면 우리 트럭 옆면 = 고른 로고 → LOGO_RIVAL초 시골 라이벌 트럭 (다른 로고)이 지나감 →
##   LOGO_HELPER초 보조 트럭 (뒤집은 그림 + 우리 로고, U57 짐칸 가운데 보기용. 시골이라 원래는 없음). 버튼은 pressed 신호로
## --dollar (v11 U58): 대리점(주택가) 큰 운전 화면 (왼쪽 위 판 돈·시간당·다음 강화 $, "+$" 배송) → DOLLAR_GARAGE초 정비소 [강화] (비용·시간당 줄)
##   → DOLLAR_RANK초 사무실 [순위] → DOLLAR_DRIVE초 [뒤로] ×2 운전 화면 → DOLLAR_FOLD초 판 접기 (한 줄 알약). 12초 권장
## --board (v11 U60): 2번 마을 게시판 조각(v2_row_4)이 화면 왼쪽 끝에서 시작 (게시판 포스터 두 장 + 로고. --village 대신)
## --longui (v11 U94): 시골 +10 큰 운전 화면 → LONGUI_STEPS 차례로 장거리 전화 울림 → 전화 창 (운행 시간·배수·받을 총수입·"끄거나 포기하면…") →
##   [받기] → 바퀴를 끝내 바로 장거리 (배송마다 "쌓임 +$N", 왼쪽 위 "… 의뢰 · 쌓인 돈 $N · 남음" + [포기]) → [포기] 창 → [취소] → 의뢰 시간을 다 흘림
##   → 가운데 "장거리 의뢰 완료!" + "+$N". --longui=fail 은 [포기] 창에서 [포기하기] → 실패 알림. 함수·신호로 (녹화 중 입력 막음). 15초 권장
## --bundle (v11 U95): 내 트럭 사이드 스텝 프로토타입 = 연쇄 묶음 1줄 + 묶음 배송 2줄 (C51 빌드) → 묶음 집마다 "+$N ×2", 이어지면 "N연속!"·글자 커짐 (소리는 녹화에 안 들어감).
##   묶음은 진짜 굴림이라 녹화마다 다름 (--speed=20 · 30초 권장: 서는 곳이 많아 이어짐이 잘 나옴)
## --dice=hit|miss (v11 U93): 시골 오버부스트 줄 (ECU 프로토타입 3줄), 이번 바퀴 둘째 구간만 걸림 (hit) / 안 걸림 (miss)으로 두고 (준비: TruckState.boost_legs)
##   그 구간 경계 DICE_BEFORE초 전부터 → 트럭 오른쪽 위 주사위 구름 → 떨어짐 (hit = 6·불꽃 색 + 불꽃·"오버부스트!" / miss = 1~5 그대로 흐려짐). 6초 권장
## --cruise=<땅 칸/초> (v11 U89 덧 4, --gap과 같이): 그 빠르기로 달림 (터널 안 장면은 SIDE_TUNNEL_INSIDE_SECONDS초라 땅 길이로 녹화 시간을 못 맞춤)
## --piece=<그림> (v11 U91 덧): 그 노선 (--route) 첫 그 집 줄 조각 (예 s3_row_1 큰 학교)이 오른쪽 끝에서 들어와 녹화 시간 × 0.95 안에 왼쪽으로 다 지나감 (진행 대신 일정한 빠르기)
## --talk=<가게 id> (v11 U60): 그 가게에 처음 들어간 잡담 (판이 튀어나오는 움직임만 끝까지) → TALK_NEXT초마다 Enter (대사 묶음 다음 줄, 잡담이 끝나면 멈춤)
## --radio (v11 U64): 큰 운전 화면 → RADIO_STEPS 차례로 음표 단추 (라디오 판) → 주택가 방송 → 곡 넘기기 (U64c 손잡이 ◀ ▶) → 도시 방송 → 소리 크기 (◀ ▶) → 끄기 → 켜기 → 자동 → 닫기.
##   소리는 녹화에 안 들어감 (그림만). 14초 권장
## --rural (v11 U61): 새 게임 시골 → RURAL_STEPS 차례로 왼쪽 위 판 "N위" → 사무실 [순위] (시골 순위표) → 물류센터 [창업] 잠김 글 → 운전 화면 힘 최대 →
##   시골 1위 (순위 오름 연출 + 작은 축하 "시골 1위!") → 닫기 → 장거리 의뢰 받음 (함수) → [창업] 두 번 → "의뢰가 실패합니다" → [계속] → 대리점 (주택가). 16초 권장
## --rankup (v11 U62): 주택가 (대리점) 힘을 낮춰 꼴찌 쪽 → RANKUP_STEPS 차례로 사무실 [순위] "넘으면 +$…" → 운전 화면에서 단계를 올려 한 칸씩
##   "N위 달성! 보너스 +$…" (진짜 json 보상) ×3 → 사무실 [순위] (오른 순위는 "넘으면" 없음). 15초 권장
## --vehicle (v11 U63): 대리점 + 보조 트럭 4대 (단계 12·5·18·3·0, 돈 = +5 강화 비용쯤) 큰 운전 화면 → VEHICLE_STEPS 차례로 위쪽 탈것 고르기
##   (펼침 → 줄에 마우스 → 3호차 → → 키 → 1 키 → 정비소 [강화] → 펼침 → 2호차 → ← 키 → [뒤로] → 펼침 + 라디오 판 → 닫기 → en 펼침). 진짜 클릭·키. 15초 권장
## --runners (v11 U90): 도시 (--route=downtown) 인도 러닝하는 사람을 바로 내보내고, 다 지나가면 RUNNER_AGAIN초 뒤 또 (게임은 SIDE_PASS_EVERY 6~16초).
##   --depot과 같이 쓰면 우리 트럭이 물류센터에 서 있는 동안 (사람은 앞으로 감)
## --tunnel_switch (v11 U89): --route=city (주택가 장)에서 보는 동네를 시골로 두고 시작 → TUNNEL_SWITCH_AT초에 보는 동네를 주택가로 (cut 없이 = 노선이 바뀜) →
##   화면 오른쪽 끝 바로 밖 조각부터 주택가 구간 (노선이 바뀌는 이음 = 터널) → 땅 TUNNEL_CRUISE칸/초로 시골 → 터널 → 주택가. 18초 권장.
##   --gap은 그 사이 구간 조각 수만큼 (U89 터널이면 2조각) 지나감: 시골 터널 = --village=2 --gap, 장거리 터널 = --route=long --job=coast --village=1 --gap
## --longmaps (v11 U88): 운전 화면 (오른쪽 위 다음 할 일 줄 새 자리) → LONGMAP_STEPS 진짜 F8 키로 장거리 맵마다 (json 차례: 고속도로 → 해안 → 사막 → 설산) 10초 → F9 끝 (주 노선). 46초 권장
## --scale=N (v11 U57): 큰 화면 창 배수 (기본 BIG_SCALE 2 = 960×540, 3 = 1440×810: 트럭·로고를 크게)
## --minigame·--ending·--guide·--tuning·--persona·--box·--map·--hook·--aura·--pass·--fold·--logo는 서로, 그리고 --garage·--depot·--fuel과 같이 못 씀
## 끝나면 프레임 수·평균 fps·선 프레임 번호 (--fuel 주유 글자, --garage 강화·배수 글자 튄 프레임)를 한 줄씩 찍고 종료 코드 0.
## 옵션이 틀리면 "[멈춤] 옵션"을 찍고 1. 옵션이 맞아도 화면 없는 실행이면 "진짜 창이 필요함"을 찍고 1 (화면 없이는 옵션 검사까지만)
## 녹화 중엔 마우스·키·알림 영역 아이콘을 안 받음 (창을 눌러도 큰 화면이 안 열림). 그래도 화면 모드가 바뀌면 되돌리고 "[주의]" 줄을 찍음 (= 게임 버그)
##
## 실행 (진짜 게임 창이 seconds초쯤 떴다 꺼짐):
##   <GODOT> --path <프로젝트> -s tests/record_drive.gd -- --out=<폴더> [--mode=small] [--seconds=10] [--every=0.2] [--speed=20] [--route=long [--job=coast]] [--village=2] [--gap|--gap=tunnel] [--depot]
##     [--fuel | --fuel=debt] [--garage] [--minigame=load|route|scratch] [--ending] [--guide] [--tuning] [--persona] [--box] [--map]
extends SceneTree

const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Fmt = preload("res://scripts/ui/fmt.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const Master = preload("res://scripts/core/master.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Visitor = preload("res://scripts/core/visitor.gd")
const Walk = preload("res://tests/ui_walk.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Company = preload("res://scripts/core/company.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Gear = preload("res://scripts/core/gear.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Power = preload("res://scripts/ui/power.gd")
const SideView = preload("res://scripts/ui/side_view.gd")   ## v11 U108 day_look
const TEST_SAVE := "user://test_rec.json"
const TEST_SETTINGS := "user://test_rec_settings.cfg"
const BIG_SCALE := 2      ## 큰 화면 창 모드 배수 (960×540)
const SETTLE := 0.5       ## 창이 자리 잡을 때까지 기다리는 초 (녹화 전)
const FUEL_PAID := [100000, 30000]   ## --fuel 시험 저장 [돈, 쌓인 기름값] → "-3만원" (check_v11 ④와 같은 값)
const FUEL_DEBT := [10000, 30000]    ## --fuel=debt → "-1만원" / "외상 2만원"
const GARAGE_SHOW := 2.0      ## --garage [강화]를 누르기 전 보여 주는 초
const GARAGE_RESULT := 1.5    ## 성공 뒤 새 단계 글자를 보여 주는 초
const GARAGE_VILLAGE := 0.5   ## big: [뒤로] 마을에 머무는 초 (그다음 [뒤로] 운전 화면)
const GARAGE_DESTROY_SPARES := 10   ## --garage=destroy: 시작 스페어 수
const GARAGE_HELP := 2.5      ## v11 U99 --garage=help: [?] 창을 띄워 두는 초
const GARAGE_NPC := 2.0       ## v11 U97 --garage=insured: 처음 보험사 대화 창을 띄워 두는 초
const MINI_START := 0.5       ## --minigame: 녹화 시작 뒤 여는 버튼을 누르는 초
const MINI_PAUSE := 0.4       ## 창이 뜨고 풀기 시작할 때까지 (복권: 편지봉투 → [복권 긁기] 사이도)
const MINI_SOLVE := 2.5       ## 푸는 데 쓰는 초 (사용자 지시 2~3초)
const ENDING_AT := 1.0        ## --ending: 1위 알림을 넣는 초
const ENDING_CLOSE := 6.0     ## [계속하기]를 누르는 초
const ENDING_SALES_X := 1.04  ## 꾸민 1위 순간 내 매출 = 1위 라이벌 × 이것
const ENDING_DAYS := 63       ## 꾸민 걸린 날
const GUIDE_PARCEL_WAIT := 3.5   ## --guide: 첫 배달을 기다리는 가장 긴 초
const GUIDE_STEP := 1.3          ## 안내 한 단계를 보여 주는 초 (그다음 진짜 클릭)
## --spec (v11 U66): 대리점 + 2호차, 내 트럭 +12 (능력치 상하차 10, 사이드 스텝 상하차·방향제, ECU 이동 속도·오버부스트, 적재함 전체 운임) 큰 운전 화면 →
##   SPEC_STEPS 차례로 트럭에 마우스 (테두리) → 트럭 누르기 (스펙 판) → 탈것 고르기로 2호차 → 내 트럭 → 상하차 80% 넘김 ("싣기·정차 0초!") → 판 밖 누르기 →
##   다시 열고 Esc → 튜닝숍 사이드 스텝 (잡옵 줄 "(상하차 +3%)"). 진짜 클릭·키. 16초 권장
const SPEC_STEPS := [[1.0, "hover"], [2.0, "truck"], [5.0, "pick", 1], [7.5, "pick", 0], [9.0, "zero"], [11.0, "outside"], [12.0, "truck"], [13.2, "esc"], [13.8, "tune"]]   ## --spec
## --spec=unload (v11 U80): 같은 준비로 SPEC80_STEPS: 트럭 누르기 (상하차 속도 +25%) → 상하차 줄에 마우스 (말풍선 "80% 이상부터 상하차 0초") → 마우스 치움 →
##   상하차 줄 셋으로 80% 넘김 (넘은 그대로 +100%, 금색) → 다시 말풍선 → 치움 → 대리점 전 (사이드 스텝 닫힘 = 값만, 말풍선 없음) → 그 줄에 마우스. 10초 권장
const SPEC80_STEPS := [[0.8, "truck"], [2.0, "tip"], [3.8, "away"], [4.3, "zero"], [5.3, "tip"], [7.0, "away"], [7.5, "solo"], [8.3, "tip"]]
const SPEC_LINES := [["side_step", [["unload_speed", 2], ["junk_scent", 2]]], ["ecu", [["speed", 3], ["overboost", 1]]], ["cargo_box", [["fare_all", 2]]]]   ## --spec 내 트럭 세팅 줄 (부품, [옵션, 등급])
## --tuning68 (v11 U68): 튜닝숍 적재함 레이싱 (--tuning과 같은 준비) → TUNING68_STEPS: [돌리기] (줄 뒤집기·높은 등급 빛 샘) → 예전 것 →
##   천장 바로 앞에서 [돌리기] (등급업 큰 연출: 멈춤 → 터짐 → 새 등급 → 트럭 끼우기 컷) → 예전 것 → 천장 74/80쯤 (달아오름) → [돌리기] 뒤 첫 줄에서 왼쪽 그림 누르기 (건너뛰기). 12초 권장
const TUNING68_STEPS := [[0.8, "roll"], [2.8, "old"], [3.3, "ceiling"], [3.4, "roll"], [6.6, "old"], [7.0, "hot"], [9.0, "roll_skip"]]
## --return69 (v11 U69): 3시간 전에 저장한 시험 저장 (노하우 20 = 꺼 둔 동안 경험치로 레벨 오름)으로 켬 → 큰 화면 복귀 팝업 금액이 차오름 (동전), 그동안 바뀐 것 줄. 5초 권장
## --cheer (v11 U71): 정비소 [강화]를 연 채 CHEER_STEPS: +3에서 세 번 이어 성공 (계기판 아래 "2연속 성공!"·"3연속 성공!") → 누적 수익을 $1M 넘김 ("누적 수익 $1M 돌파!" 알림). 12초 권장
const CHEER_STEPS := [[1.0, "press"], [3.6, "press"], [6.2, "press"], [9.0, "money"]]
## --hour=H (v11 U108): 낮밤 시각 H시 (0~24, main.hour_override). 안 주면 12 = 한낮 (녹화가 컴퓨터 시각에 따라 바뀌지 않게)
##   --night = --hour=0 (U110 차체 아래 빛 + U108 밤 색조·창문·가로등·전조등)
## --toss (v11 U107 ①): 내 트럭 사이드 스텝 프로토타입 상하차 속도 3줄 (상하차 0초, check_polish23 ①과 같은 준비) → 집 앞에서 안 서고 문 앞으로 상자를 던짐
## --garage=bulk (v11 U107 ⑤): 정비소 [강화] (--speed 단계, 퍼질 수 있는 단계 아래)에서 GARAGE_SHOW초에 [+17까지 한 번에] → 결과 한 줄 → [뒤로]
## --longui=close (v11 U107 ③): LONGUI_CLOSE_STEPS: 전화 울림 (흔들림·막대) → 아이콘 → 가운데 창 → [×] → 아이콘 다시 → 창 → Esc와 같은 닫기 →
##   처음 울림이 끝남 ("!"만) → 아이콘 → 창 → [받기]. 함수·신호로 (녹화 중 입력 막음). 12초 권장
## --fxoff (v11 U77): [설정] 트럭 이펙트 끔으로 녹화 (구간 겹·금빛 꼬리 없음. 같은 --speed로 켬/끔 한 쌍을 찍어 견줌)
## --thin-road (v11 U79): 얇은 길 시험판 (시골·주택가만, 옆 화면이 실행 인자를 직접 읽음. 다른 옵션과 같이 씀)
## --passers=near (v11 U79): 같은 차례인데 트럭에서 PASSER_NEAR칸 떨어진 곳에서 시작 (지나가는 차가 트럭과 겹치는 순간을 찍음)
## --stop_rival (v11 U86, --depot과 같이): 우리 트럭이 물류센터에서 짐 싣는 중 (서 있음) STOP_RIVAL_AFTER초 뒤 라이벌 트럭을 내보냄 → 우리가 서 있어도 라이벌은 앞으로 지나감
## --passers (v11 U78): PASSER_STEPS 초마다 지나가는 차를 차례로 (자전거 → 경운기 → 라이벌 트럭). 지나가는 차 뽑기는 그대로 두고 그 순간만 바꿔 넣음. 13초 권장
const PASSER_STEPS := [[0.5, "bicycle"], [5.0, "cultivator"], [9.5, "rival_truck"]]
const STOP_RIVAL_AFTER := 0.5   ## --stop_rival: 짐 싣기가 시작되고 이 초 뒤
const PASSER_NEAR := 30.0   ## --passers=near (v11 U79): 트럭에서 이만큼 떨어진 곳에서 시작
const GUIDE_TALK := 0.8          ## 정비소 대화 한 줄을 보여 주는 초 (U34 처음엔 사장 설명 6줄 + 용건)
const TUNING_ROLL := 1.0         ## --tuning: [돌리기]를 누르는 초
const TALK_NEXT := 2.0           ## --talk: 다음 대사 (Enter) 초
const LEAVE_BEFORE := 1.5        ## --leave: 짐 싣기가 끝나기 이 초 전부터
const LONGUI_QUIT_STEPS := [[0.3, "ring"], [1.0, "open"], [4.5, "accept"], [6.5, "quitwarn"], [10.0, "cancel"], [10.5, "resumed"]]   ## --longui=quit (v11 U100)
const LONGUI_CLOSE_STEPS := [[0.3, "ring"], [2.0, "icon"], [4.0, "close"], [5.5, "icon"], [7.0, "close"], [8.0, "ringend"], [9.5, "icon"], [11.0, "accept"]]   ## --longui=close (v11 U107 ③)
const LONGUI_STEPS := [[0.3, "ring"], [1.0, "open"], [4.5, "accept"], [8.5, "giveup"], [10.5, "answer"], [12.0, "done"]]   ## --longui
const DICE_BEFORE := 2.0         ## --dice: 구간 경계 이 게임 초 전부터
const RURAL_STEPS := [[0.3, "weak"], [1.5, "office"], [4.0, "depot"], [6.0, "drive"], [6.5, "max"], [9.5, "close"], [10.0, "long"], [10.5, "weak"], [11.0, "found"], [13.0, "yes"], [14.5, "drive"]]   ## --rural
const RUNNER_AGAIN := 0.5        ## --runners: 다 지나간 뒤 다음 사람까지 초
## --helperdriver (v11 U98): 사무실 [트럭·직원] (대리점·2호차 기사 Lv.7, 도시 전 = 잠김) → "city" 도시 진출 + 3호차 → 2호차 [기사 Lv.N] → 작은 창 → [+]·[초기화] 두 번 → [×]
##   → 3호차 창 → Esc → 2호차 기사 경험치 (조용한 레벨업 알림). 누르기는 진짜 입력 (_tap_held), 준비만 함수로
const HDRIVER_STEPS := [[2.0, "city"], [3.5, "open", 0], [5.0, "add", "nego"], [5.6, "add", "nego"], [6.2, "add", "unload"], [7.0, "reset"], [7.5, "reset"],
		[8.5, "close"], [9.0, "open", 1], [10.5, "esc"], [11.0, "xp"]]
## --helperhint (v11 U102): 대리점, 돈 = 다음 보조 트럭 값 60% (판 맨 아래 "2호차까지 $M 남음") → HHINT_STEPS: "ready" 돈 = 값 (알림·순위 옆 점) →
##   "village" 마을 (사무실 건물 점) → "drive" 운전 화면
const HHINT_STEPS := [[3.0, "ready"], [6.5, "village"], [9.5, "drive"]]
## --tagrank (v11 U104): 도시 + 2호차 +12·3호차 +7 → TAGRANK_STEPS: "pass" 보조 트럭 하나 내보냄 (이름표) → "rank" 왼쪽 위 "N위" 진짜 누름 (팝업 열기·닫기).
##   --mode=small이면 "rank"는 건너뜀 (작은 창엔 순위 글 없음)
const TAGRANK_STEPS := [[0.8, "pass"], [4.5, "pass"], [8.0, "rank"], [11.5, "rank"]]
## --autoroll (v11 U103): 튜닝숍 적재함 스트리트 (지금 줄 = 그 등급 가장 좋은 줄, 천장 AUTO_PITY_LEFT번 전) → AUTOROLL_STEPS:
##   "on" [자동 돌리기] 진짜 누름 (천장까지 돌다 등급업에서 멈춤) → "old" 예전 것 고르기 (진짜 누름) → "money" 돈 = 세 번 값 → "on" (세 번 돌고 돈이 모자라 멈춤)
## --fusion (v11 U114): 새 판 시골 큰 화면, 확정 지급 받은 뒤 적재함 스트리트 2개 + 드랍 시계가 FUSION_DROP_AT초에 참 → 부품이 떨어짐 (다음 배달 집에서 아이콘이
##   트럭으로, 큰 화면 글) → 왼쪽 위 판 부품 아이콘 → FUSION_STEPS: "shop" 튜닝숍 적재함 탭 (스트리트 3/3, [합성] 켜짐) → "fuse" [합성] (pressed) → 연출 +
##   "스포츠 적재함! …" → "drive" 운전 화면. 줄마다 다음 바퀴 평균 적재량 (Trip.cargo) 을 찍음
const FUSION_DROP_AT := 0.5
const FUSION_STEPS := [[5.0, "shop"], [7.5, "fuse"], [11.5, "drive"]]
const AUTOROLL_STEPS := [[1.0, "on"], [6.5, "old"], [7.0, "money"], [7.5, "on"]]
const AUTO_PITY_LEFT := 8
const AUTO_LINES := [["cargo", 1], ["cargo", 1]]   ## --autoroll 스트리트 지금 줄 (적재량 둘)
const HDRIVER_LEVELS := 6        ## --helperdriver: 2호차 기사를 Lv.1에서 이만큼 올려 시작 (포인트가 생기게)
const TUNNEL_SWITCH_AT := 1.0   ## --tunnel_switch: 보는 동네를 주택가로 바꾸는 초
const TUNNEL_CRUISE := 80.0     ## --tunnel_switch: 땅 칸/초 (흐름 3배쯤)
const LONGMAP_STEPS := [[2.0, KEY_F8], [12.0, KEY_F8], [22.0, KEY_F8], [32.0, KEY_F8], [42.0, KEY_F9]]   ## --longmaps: [초, 디버그 키]
const RANKUP_STEPS := [[0.3, "weak"], [1.0, "office"], [3.5, "drive"], [4.0, "up"], [7.0, "up"], [10.0, "up"], [12.5, "office"]]   ## --rankup ("up" = 한 칸 오를 때까지 힘 +1, 작은 창 연출은 check_rank ②)
const VEHICLE_STEPS := [[1.0, "open"], [1.8, "hover", 2], [2.6, "row", 2], [3.6, "key", KEY_RIGHT], [4.4, "key", KEY_1], [5.2, "garage"], [6.2, "open"],
	[7.0, "row", 1], [8.0, "key", KEY_LEFT], [9.0, "back"], [9.6, "open"], [10.2, "radio"], [11.4, "radio"], [11.6, "open"], [12.2, "en"], [12.8, "open"], [14.4, "open"]]   ## --vehicle: [초, 할 일, 값] ("open" = 버튼 누르기: 펼침·닫힘)
const RADIO_STEPS := [[1.0, "open"], [2.5, "press", 2], [4.0, "turn", 1], [4.5, "hover", "channel"], [5.3, "hover", ""], [5.5, "press", 3], [6.5, "hover", "volume"],
	[7.0, "volume", 1], [7.8, "hover", ""], [8.5, "power"], [10.0, "power"], [11.5, "press", 0], [13.0, "close"]]   ## --radio: [초, 할 일, 값] (U64c hover = 손잡이 양옆 ◀ ▶)
const TUNING_ODDS := 4.0         ## [?]를 누르는 초
const TUNING_CLOSE := 7.0        ## 확률 창 [닫기]를 누르는 초
const TUNING_GRAD := 8.0         ## U23 꾸민 졸업 결과 새 박스를 누르는 초
const TUNING_DRIVE := 10.5       ## U23 [뒤로] 두 번 → 운전 화면 (짐칸 스티커)
const TUNING_GRAD_LINES := [{ "option": "speed", "grade": 4 }, { "option": "speed", "grade": 4 }, { "option": "speed", "grade": 4 }]   ## 꾸민 졸업 줄 (다 프로토 = 반짝이)
const TUNING_LINES := [["speed", 3], ["fuel_cut", 2], ["junk_radio", 2]]   ## 시작 줄 [옵션, 줄 등급] (적재함 레이싱 = 3)
const PERSONA_OPEN := 1.0        ## --persona: F7을 누르는 초
const BOX_OPEN := 0.8            ## --box: 보관함 아이콘을 누르는 초
const BOX_PICK := 1.8            ## --box: 상자 그림을 누르는 초
const BOX_ALL := 5.0             ## --box: [한 번에 다 열기]를 누르는 초
const BOX_BOOK := 6.6            ## --box: U31 [도감] 탭을 누르는 초
const BOX_FILL := 20000          ## --box: 준비로 Box.tick_parcel을 부르는 최대 수
const BOX_FILL_TARGET := 36      ## --box: 이만큼 차면 (황금·파랑 하나씩 있으면) 그만 (U30 인벤토리 칸이 넉넉히 보이게)
const BOX_FILL_CHANCES := [0.5, 0.12, 0.08, 0.02]   ## --box: 준비 배송 1건마다 갈색·파랑·황금·분실물 확률 (녹화용으로 빨리 채움)
const MAP_OPEN := 0.8            ## --map: [지도]를 누르는 초
const MAP_LOCK := 2.0            ## --map: 도시 자물쇠를 누르는 초
const MAP_PICK := 3.5            ## --map: 시골 씰을 누르는 초
const MAP_GO := 4.8              ## --map: [여기로 가기]를 누르는 초
const MAP_BACK := 7.0            ## --map --helper: 내 트럭 탭을 누르는 초
const HOOK_START := 0.7          ## --hook: 처음 돈 = 다음 강화 비용 × 이것
const HOOK_READY := 1.5          ## --hook: 돈이 다 차는 초
const HOOK_CLICK := 4.0          ## --hook: "다음 강화" 줄을 누르는 초
const HOOK_ENHANCE := 5.2        ## --hook: [강화]를 누르는 초
const HOOK_BACK := 7.0           ## --hook: [뒤로] (U42 한 번이면 운전 화면. 아니면 0.4초 뒤 한 번 더)
const HOOK_NOTE := 8.2           ## --hook: 오른쪽 위 알림 한 줄 (v11 U44 어두운 판·글 14 보기. 보관함 아이콘이 톡 나올 때도 떠 있음)
const HOOK_BOX := 9.5            ## --hook: 첫 상자가 들어옴 (U41 보관함 아이콘 톡)
const AURA_STEP := 2.0           ## --aura: 다음 구간으로 바꾸는 간격 (진짜 초, 0.5초부터)
const PASS_UP := 1.0             ## --pass: 내 트럭 단계를 올려 순위가 오르는 초
const PASS_FAR_RATIO := 0.35     ## --pass=far: 넘은 회사 매출 ÷ 내 매출을 이 아래로
const PASS_SURGE := 30.0         ## --pass: 길 라이벌을 앞에 두고 강화 성공 (트럭 위 글 + 거리 좁혀짐). v11 U84 7 → 30: 조금 넘은 회사는 천천히 지나감 (머무는 시간 상한 SIDE_PASS_STAY)
const FOLD_CLOSE := 2.0          ## --fold: 판 [▲]를 누르는 초
const FOLD_UP := 4.0             ## --fold: 접힌 채 한 단계 오르는 초
const FOLD_OPEN := 7.5           ## --fold: 판 [▼]를 누르는 초
const LOGO_PICK_A := 1.0         ## --logo: 첫 로고를 누르는 초
const LOGO_PICK_B := 2.2         ## --logo: 다른 로고로 바꾸는 초
const LOGO_GO := 3.5             ## --logo: [이걸로 시작]
const LOGO_RIVAL := 4.5          ## --logo: 시골 라이벌 트럭을 내보내는 초
const LOGO_HELPER := 7.0         ## --logo: 보조 트럭을 내보내는 초 (U57)
const DOLLAR_GARAGE := 3.0       ## --dollar: 정비소 [강화]를 여는 초 (U58)
const DOLLAR_RANK := 6.0         ## --dollar: 사무실 [순위]
const DOLLAR_DRIVE := 9.0        ## --dollar: [뒤로] ×2 운전 화면
const DOLLAR_FOLD := 10.5        ## --dollar: 왼쪽 위 판 접기
const LOGO_CHOICES := [12, 5]    ## --logo: 차례로 누를 로고 (펭귄 → 별똥별)
const HOLD_FRAMES := 6           ## --map: 사람 클릭처럼 마우스를 옮긴 뒤 누르고 이만큼 프레임 뒤에 뗌 (U32: 누름·뗌이 한 프레임이면 못 잡는 버그가 있었음)
const Box = preload("res://scripts/core/box.gd")
const PERSONA_PICK := 5.0        ## 날 버튼을 누르는 초
const PERSONA_FILE := "p1_d7.json"   ## 누를 시작 저장 (없으면 첫 버튼)

var out_dir := ""
var mode := "big"
var seconds := 10.0
var big_scale := BIG_SCALE   ## --scale=N (U57)
var every := 0.2
var speed := 0
var village := 0   ## v11: 1~3 (0 = 그대로)
var board := false ## v11 U60: 게시판 조각부터
var cruise_px := 0.0   ## v11 U89 덧 4 --cruise=<땅 칸/초>: --gap 녹화 땅 빠르기를 정함 (0 = 사이 구간이 녹화 시간 × 0.95에 다 지나가게)
var piece_img := ""  ## v11 U91 덧 --piece=<그림>: 그 집 줄 조각이 오른쪽 끝에서 들어와 녹화 시간 안에 왼쪽으로 다 지나감
var route := "town"  ## U15: town / city / long
var job := ""        ## U26 --route=long 의뢰 지역 ("" = 처음 울린 것)
var gap := false   ## v11: 사이 구간을 녹화 시간 안에
var gap_tunnel := false   ## v11 U89 덧 --gap=tunnel: 그 마을 뒤 첫 터널 이음 (도시·주택가처럼 마을이 하나라 --village로 못 고를 때)
var tunnel_switch := false   ## v11 U89: 시골 → 터널 → 주택가
var runners := false         ## v11 U90: 도시 러닝하는 사람
var depot := false   ## U10: 녹화 시간 안에 바퀴 끝 물류센터 짐 싣기
var leave := false   ## v11 U72: 짐 싣기 끝 LEAVE_BEFORE초 전부터 (떠나서 싣기 직후 첫 배송)
var fuel := ""       ## U13: "" / "paid" / "debt" (켜면 depot도 켬)
var garage := false  ## U13: 정비소 [강화] 성공 → 운전 화면 배수 글자
var garage_destroy := false   ## U33 --garage=destroy: 퍼짐
var garage_fail := false      ## v11 U50 --garage=fail: 실패(유지) 씨앗 (계기판 바늘이 떨어짐)
var garage_insured := false   ## v11 U70·U97 --garage=insured: 오늘 보험사 + 녹화 중 수리 스위치를 켬 + 퍼질 씨앗 → 수리 (방패)
var garage_help := false      ## v11 U99 --garage=help: [강화] 전에 정비소 [?] 창 GARAGE_HELP초
var garage_short := false     ## v11 U97 --garage=repair_short: 오늘 보험사 + 스위치 켬 + 돈 = 강화 비용뿐 → 빨간 줄 → 평소 퍼짐
var garage_premium := false   ## v11 U70 --garage=premium: 고급 스페어 1개 (쓰기 켬)·보통 스페어 0 + 퍼짐 씨앗 → +17
var minigame := ""   ## U18: "" / "load" / "route" / "scratch"
var ending := false  ## U19: 1장 엔딩 창이 뜨는 장면
var guide := false   ## U19: 새 게임 처음 안내
var tuning := false  ## U22: 튜닝숍 돌리기 → 고르는 화면 → [?] 확률 창
var talk := ""       ## U60: 가게 잡담 (가게 id)
var radio := false   ## U64: 라디오 판
var vehicle := false ## U63: 탈것 고르기
var spec := false    ## U66: 트럭 스펙 판
var spec80 := false  ## U80: --spec=unload
var passers := false ## U78: 지나가는 차 차례로
var stop_rival := false   ## v11 U86: --stop_rival
var passers_near := false   ## U79: --passers=near
var fx_off := false  ## U77: [설정] 트럭 이펙트 끔 (시험 설정 파일에서만)
var toss := false    ## v11 U107 ① --toss: 상하차 0초 (던지기)
var garage_bulk := false   ## v11 U107 ⑤ --garage=bulk: [+17까지 한 번에]
var hour := 12.0     ## v11 U108 --hour (--night = 0)
var tuning68 := false  ## U68: 튜닝 연출
var return69 := false  ## U69: 복귀 팝업
var cheer := false     ## U71: 작은 축하
var rural := false   ## U61: 시골 순위·1위·창업 경고
var longui := ""     ## v11 U94: "" / "ok" / "fail" (장거리 전화 창 → 의뢰 줄·[포기] → 완료 또는 실패)
var dice := ""       ## v11 U93: "" / "hit" / "miss" (오버부스트 주사위)
var bundle := false  ## v11 U95: 묶음 배송 빌드
var rankup := false  ## U62: 순위 오름 연출
var longmaps := false  ## U88: 디버그 F8 장거리 맵마다
var persona := false ## U21: F7 페르소나로 시작 창
var box := false     ## U27: 택배 보관함 창·여는 연출
var map := false     ## U28: 지도 창 → 시골 다시 가 보기
var helper := false  ## U36: 2호차
var helper_hint := false     ## v11 U102 --helperhint
var tag_rank := false        ## v11 U104 --tagrank
var auto_roll := false       ## v11 U103 --autoroll
var fusion := false          ## v11 U114 --fusion
var wide := 0                ## v11 U112 --wide=<캔버스 폭>: 작은 창 가로를 그 폭으로 늘린 채 켬 (설정 [small] width를 시험 설정에 써 둠, 480 ~ 모니터 폭)
var fast_from := -1.0        ## 다듬기 26 --fast=<시작 초>,<끝 초>: 그 사이 F2처럼 게임 시간 Feel.CHEAT_TIME_SCALE배 (문워크 재현)
var fast_to := -1.0
var widen := 0               ## 다듬기 26 --widen=<캔버스 폭>: 달리다 다음 터널 입구가 화면 안 (왼쪽 200칸 ~ 오른쪽 끝 60칸 앞)에 오면 작은 창을 그 폭으로 늘림 (장거리 중 창을 늘린 버그 재현)
var fresh := false           ## v11 U109 --fresh: 새 판 그대로 (첫 바퀴 시계 0 = 물류센터에서 첫 싣기부터, 처음 안내도 그대로)
var helper_driver := false   ## v11 U98 --helperdriver: 보조 트럭 기사 작은 창
var view_helper := false   ## v11 U81 --view=1: 2호차 (+0, 짐 싣기를 마치고 달리는 중)를 봄 (위쪽 탈것 고르기와 같은 _pick_vehicle)
var proto := 0       ## U37: 프로토타입 부품 수
var aura := false    ## v11 U46: 구간마다 트럭 겉모습
var pass_show := false   ## v11 U48: 라이벌 트럭 추월
var pass_far := false    ## v11 U84: --pass=far
var fold := false        ## v11 U53: 왼쪽 위 판 접기·펼치기
var dollar := false      ## v11 U58: 달러 글자 (운전 화면 → 정비소 → 순위표)
var master := false      ## v11 U54: --garage를 명장 강화비 할인 날로
var logo := false        ## v11 U55: 새 게임 로고 고르기
var hook := false    ## U39·U40: 다음 강화 줄 → 정비소 → 성공 → 운전 화면 트럭 위 글자
var want: ScreenMode.Mode = ScreenMode.Mode.FULL   ## 녹화 중 있어야 할 화면 모드 (--garage small은 [작게] 때 바꿈)
var _t0 := 0         ## 녹화 시작 (ticks usec)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--mode="):
			mode = a.trim_prefix("--mode=")
		elif a.begins_with("--scale="):
			big_scale = a.trim_prefix("--scale=").to_int()
		elif a.begins_with("--seconds="):
			seconds = a.trim_prefix("--seconds=").to_float()
		elif a.begins_with("--every="):
			every = a.trim_prefix("--every=").to_float()
		elif a.begins_with("--speed="):
			speed = a.trim_prefix("--speed=").to_int()
		elif a.begins_with("--village="):
			village = a.trim_prefix("--village=").to_int()
		elif a == "--board":
			board = true
		elif a.begins_with("--cruise="):
			cruise_px = a.trim_prefix("--cruise=").to_float()
		elif a.begins_with("--piece="):
			piece_img = a.trim_prefix("--piece=")
		elif a == "--runners":
			runners = true
		elif a == "--tunnel_switch":
			tunnel_switch = true
		elif a == "--gap" or a == "--gap=tunnel":
			gap = true
			gap_tunnel = a == "--gap=tunnel"
		elif a == "--depot":
			depot = true
		elif a == "--leave":
			leave = true
		elif a == "--fuel" or a == "--fuel=debt":
			fuel = "debt" if a == "--fuel=debt" else "paid"
			depot = true
		elif a.begins_with("--route="):
			route = a.trim_prefix("--route=")
		elif a.begins_with("--job="):
			job = a.trim_prefix("--job=")
		elif a == "--garage":
			garage = true
		elif a == "--garage=destroy":
			garage = true
			garage_destroy = true
		elif a == "--garage=help":   # v11 U99
			garage = true
			garage_help = true
		elif a == "--garage=fail":
			garage = true
			garage_fail = true
		elif a == "--garage=insured" or a == "--garage=premium" or a == "--garage=repair_short":
			garage = true
			garage_destroy = true
			garage_insured = a == "--garage=insured"
			garage_short = a == "--garage=repair_short"
			garage_premium = a == "--garage=premium"
		elif a.begins_with("--minigame="):
			minigame = a.trim_prefix("--minigame=")
		elif a == "--ending":
			ending = true
		elif a == "--guide":
			guide = true
		elif a == "--tuning":
			tuning = true
		elif a == "--radio":
			radio = true
		elif a == "--rural":
			rural = true
		elif a == "--longui" or a == "--longui=fail" or a == "--longui=quit" or a == "--longui=close":   # v11 U100 quit = 끌 때 경고 창 + 다시 켰을 때 알림, U107 close
			longui = a.trim_prefix("--longui=") if a.contains("=") else "ok"
		elif a.begins_with("--dice="):
			dice = a.trim_prefix("--dice=")
		elif a == "--bundle":
			bundle = true
		elif a == "--rankup":
			rankup = true
		elif a == "--longmaps":
			longmaps = true
		elif a == "--vehicle":
			vehicle = true
		elif a == "--spec":
			spec = true
		elif a == "--spec=unload":   # v11 U80
			spec = true
			spec80 = true
		elif a == "--passers":
			passers = true
		elif a == "--stop_rival":
			stop_rival = true
		elif a == "--passers=near":   # v11 U79 트럭 바로 옆에서 시작 (겹치는 순간을 한 차례 안에)
			passers = true
			passers_near = true
		elif a == "--fxoff":
			fx_off = true
		elif a == "--night":
			hour = 0.0
		elif a.begins_with("--hour="):   # v11 U108
			hour = float(a.trim_prefix("--hour="))
		elif a == "--toss":
			toss = true
		elif a == "--garage=bulk":   # v11 U107 ⑤
			garage = true
			garage_bulk = true
		elif a == Feel.SIDE_THIN_ARG:   # v11 U79 얇은 길 시험판 (옆 화면이 인자를 직접 읽음)
			pass
		elif a == "--tuning68":
			tuning68 = true
		elif a == "--return69":
			return69 = true
		elif a == "--cheer":
			cheer = true
		elif a.begins_with("--talk="):
			talk = a.trim_prefix("--talk=")
		elif a == "--persona":
			persona = true
		elif a == "--box":
			box = true
		elif a == "--map":
			map = true
		elif a == "--helper":
			helper = true
		elif a == "--helperdriver":   # v11 U98
			helper_driver = true
		elif a == "--helperhint":   # v11 U102
			helper_hint = true
		elif a == "--tagrank":   # v11 U104
			tag_rank = true
		elif a == "--fusion":   # v11 U114
			fusion = true
		elif a == "--autoroll":   # v11 U103
			auto_roll = true
		elif a.begins_with("--wide="):   # v11 U112
			wide = a.trim_prefix("--wide=").to_int()
		elif a.begins_with("--fast="):   # 다듬기 26
			var p := a.trim_prefix("--fast=").split(",")
			fast_from = float(p[0])
			fast_to = float(p[1])
		elif a.begins_with("--widen="):   # 다듬기 26
			widen = a.trim_prefix("--widen=").to_int()
		elif a == "--fresh":   # v11 U109
			fresh = true
		elif a == "--view=1":   # v11 U81 (--helper와 같이)
			view_helper = true
		elif a.begins_with("--proto="):
			proto = int(a.trim_prefix("--proto="))
		elif a == "--hook":
			hook = true
		elif a == "--aura":
			aura = true
		elif a == "--pass" or a == "--pass=far":
			pass_show = true
			pass_far = a == "--pass=far"
		elif a == "--fold":
			fold = true
		elif a == "--dollar":
			dollar = true
		elif a == "--master":
			master = true
		elif a == "--logo":
			logo = true
		else:   # 모르는 옵션 (오타) → 아래에서 멈춤
			print("[멈춤] 모르는 옵션: %s" % a)
			out_dir = ""
	if out_dir == "" or not mode in ["big", "small"] or big_scale < 1 or seconds <= 0.0 or every <= 0.0 or speed < 0 or not Feel.SIDE_ROUTE_VILLAGES.has(route) or village < 0 or not _job_ok() \
			or village > Feel.SIDE_ROUTE_VILLAGES.get(route, {}).get("villages", []).size() or (depot and (gap or garage)) \
			or not minigame in ["", "load", "route", "scratch"] or (minigame != "" and (garage or depot)) \
			or int(minigame != "") + int(ending) + int(guide) + int(tuning) + int(persona) + int(box) + int(map) + int(hook) + int(aura) + int(pass_show) + int(fold) + int(logo) + int(dollar) > 1 or (master and not garage) or (logo and (garage or depot)) or ((ending or guide or tuning or persona or box or map or hook or aura or pass_show or fold or dollar) and (garage or depot)):
		print("[멈춤] 옵션: --out=<폴더> (필수) --mode=big|small --seconds=<초 > 0> --every=<초 > 0> --speed=<강화 단계 ≥ 0> --route=town|city|downtown|long --job=highway|coast|desert|snow (--route=long만) --village=1~그 노선 마을 수 (시골 3, 주택가 city 4, 도시 downtown 5, 고속도로 1) --gap --depot --fuel[=debt] --garage --minigame=load|route|scratch --ending --guide --tuning --persona --box --map (--depot·--fuel은 --gap·--garage와, --minigame·--ending·--guide·--tuning·--persona·--box·--map은 서로·--garage·--depot·--fuel과 같이 못 씀)")
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		print("[멈춤] 진짜 창이 필요함 (--headless로는 녹화 못 함. 옵션은 맞음)")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	Save.delete_file(TEST_SAVE)
	if return69:   # v11 U69 3시간 전 저장 (노하우 20: 꺼 둔 동안 경험치)
		var old := GameState.new_game()
		old.money = 1000
		old.ability_points = 20
		old.abilities["knowhow"] = 20
		Save.write_file(TEST_SAVE, old, floori(Time.get_unix_time_from_system()) - 3 * 3600)
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)   # 진짜 설정 파일을 안 건드리게
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	if wide > 0:   # v11 U112 늘린 작은 창으로 켬 (사용자가 늘려 둔 것과 같은 길)
		ScreenMode.save_value(ScreenMode.SMALL_SECTION, ScreenMode.WIDTH_KEY, wide)
	var m: Node = load("res://scenes/main.tscn").instantiate()
	m.save_path = TEST_SAVE
	m.logo_ask = 1 if logo else 0   # U55 녹화 저장은 시험 저장이라 --logo일 때만 고르는 창
	root.add_child(m)
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	if ending and route == "town":   # U19 엔딩은 대리점 (순위가 있는 단계) → 시내 노선
		route = "city"
	if (map or helper or spec) and route == "town":   # U28 지도는 대리점 (주택가가 열려 시골로 다시 가 볼 수 있게), U36 2호차도 대리점
		route = "city"
	if route != "town":   # U15: 첫 프레임(첫 바퀴)부터 그 노선 (대리점이면 주택가, 장거리 스위치면 장거리 바퀴)
		s.company_stage = GameState.AGENCY
	if route == "downtown":   # v11 U87 덧: 도시 (json 장 2 노선)
		s.company_stage = 2
	if route == "long":
		var lock: int = b.routes["long"].get("unlock_star", 0)
		if speed < lock:
			print("[참고] 고속도로는 +%d부터라 강화 단계를 +%d → +%d로" % [lock, speed, lock])
			speed = lock
		t.star = speed
	if fuel != "":   # 첫 프레임부터 주유하는 바퀴 → 옆 화면이 이번 바퀴 끝 물류센터 바로 앞 조각을 주유소로 깜
		var c: Array = FUEL_DEBT if fuel == "debt" else FUEL_PAID
		s.money = c[0]
		s.fuel_due = c[1]
		s.fuel_debt = 0
		s.fuel_laps = b.fuel_every_laps - 1
	await process_frame
	t.star = speed
	if route == "long":   # U25: 의뢰를 받은 상태로 (알림은 안 띄움: 녹화 첫 장면을 가림)
		var step: float = b.long_ring_seconds / 4.0
		for call in 200:   # U26 --job: 그 지역 의뢰가 울릴 때까지 거절하고 다시 (무게 1/10이어도 200번이면 거의 늘 옴)
			var waited := 0.0
			while not LongJob.ringing(s) and waited <= b.long_every_max_hours * 3600.0 + step:
				LongJob.tick(s, b, step, m.rng)
				waited += step
			if not LongJob.ringing(s) or job == "" or LongJob.offer(s, b).get("id", job) == job:
				break
			LongJob.decline(s)
		if LongJob.accept(s, b):
			t.lap_clock = Trip.lap_seconds(b, s, 0)   # 이번 바퀴를 끝냄 → 다음 바퀴(첫 프레임)부터 장거리
			Trip.advance(s, b, 0, 0.001, m.rng)
		s.take_events()   # 계산 쪽이 state에 넣은 알림 (전화 옴·장거리 열림·준비 바퀴 배송) 버림
	if garage and speed >= b.max_star:
		print("[멈춤] --garage는 --speed가 최고 단계 +%d 아래여야 함 (강화할 게 없음)" % b.max_star)
		_finish(m, 1)
		return
	if garage_destroy and not Enhance.needs_spare(b, speed):
		print("[멈춤] --garage=destroy는 --speed가 퍼질 수 있는 단계여야 함")
		_finish(m, 1)
		return
	# 1번 집까지 구간 한가운데에서 시작 (곧 배달 정차가 들어옴)
	var start := _first(m, "drive", 0.0)
	if not fresh:   # v11 U109 --fresh는 새 판 그대로 (첫 싣기부터)
		t.lap_clock = (start + _first(m, "stop", start)) / 2.0
	var side = m.town.side
	var where := ""
	if (village > 0 or gap) and side == null:
		print("[주의] 옆 화면이 아니라 (DRIVE_VIEW \"back\") --village·--gap은 무시")
	elif village > 0 or gap:
		var v := maxi(village, 1) - 1
		var row: Array = side._layer("row")
		var w: float = side._piece_w(row)
		side.cut()   # v11 U89 지금 노선 (장거리 의뢰 지역 등)으로 조각을 다시 깔고 그 노선 마을·사이 구간 (터널) 자리를 셈
		await process_frame
		await process_frame
		if gap:   # 사이 구간 첫 조각이 화면 오른쪽 끝 → 마지막 조각이 왼쪽 끝을 빠져나갈 때까지 = 녹화 시간 × 0.95
			var g0: float = side.travel_at(v, true)
			if gap_tunnel:   # v11 U89 덧 그 뒤 첫 터널 첫 조각
				var k := floori(g0 * row[1] / w)
				var k1 := k + 200
				while k < k1 and not (side.section(k)[1] and side.section(k)[7]):
					k += 1
				g0 = (k * w + 0.5) / row[1]
			side.travel = g0 - side.view_w / row[1]   # v11 U112 넓은 작은 창이면 그 폭
			var sec: Array = side.section(floori(g0 * row[1] / w))   # v11 U89 터널이면 그 조각 수
			side.cruise = (w * sec[6] + side.view_w) / row[1] / (seconds * 0.95) if cruise_px <= 0.0 else cruise_px / row[1]
			where = ", %d번 마을 뒤 %s (%d조각, 진행 대신 땅 %.0f칸/초로)" % [v + 1, "터널" if sec[7] else "사이 구간", sec[6], side.cruise]
		else:
			side.travel = side.travel_at(v)
			where = ", %d번 마을 처음부터" % (v + 1)
		side.plan = []
	if board and side != null:   # check_v11 회사 로고 확인과 같은 자리
		var k := 0
		while side._row_piece(k, false)[0] != "v2_row_4" and k < 200:
			k += 1
		side.travel = (k * Feel.BIG_CANVAS.x + 0.5) / side._layer("row")[1]
		side.plan = []
		where += ", 2번 마을 게시판 조각 %d부터" % k
	if piece_img != "" and side != null:   # v11 U91 덧 (--gap처럼 진행 대신 일정한 빠르기)
		var row: Array = side._layer("row")
		var w: float = side._piece_w(row)
		side.cut()   # 지금 노선으로 조각을 다시 깜 (--gap과 같음)
		await process_frame
		await process_frame
		var k := 0
		while side._row_piece(k, false)[0] != piece_img and k < 400:
			k += 1
		side.travel = (k * w + 0.5 - Feel.BIG_CANVAS.x) / row[1]
		side.cruise = (w + Feel.BIG_CANVAS.x) / row[1] / (seconds * 0.95)
		side.plan = []
		where += ", %s 조각 %d이 오른쪽에서 들어옴 (땅 %.0f칸/초로)" % [piece_img, k, side.cruise]
	if longui != "":   # U94 시골 +10 (장거리 열림), 전화 시계는 녹화 때 울림
		t.star = maxi(t.star, b.routes["long"].get("unlock_star", 0))
		where += ", 장거리 전화 창 → %s" % ("[×]·닫기로 닫아도 아이콘에 남음 → 처음 울림 끝 → 다시 열어 [받기]" if longui == "close"
				else "의뢰 줄·[포기] → %s" % ("[포기하기] 실패" if longui == "fail" else "[취소] → 완료"))
	if toss:   # U107 ① 상하차 0초 (check_polish23 ①과 같은 준비)
		var tst: Dictionary = t.part("side_step")
		tst["grade"] = Setting.max_grade(b)
		tst["lines"] = [{ "option": "unload_speed", "grade": tst["grade"] }, { "option": "unload_speed", "grade": tst["grade"] }, { "option": "unload_speed", "grade": tst["grade"] }]
		where += ", 상하차 0초 %s (던지기)" % Trip.unload_zero(b, s, 0)
	if bundle:   # U95 묶음 배송 빌드 (프로토타입 연쇄 묶음 1 + 묶음 배송 2)
		var stp: Dictionary = t.part("side_step")
		stp["grade"] = Setting.max_grade(b)
		stp["lines"] = ["bundle_chain", "bundle", "bundle"]
		where += ", 묶음 배송 빌드 (묶음 %s, 이어짐 %s)" % [Fmt.percent(Trip.bundle_chance(b, s, 0)), Fmt.percent(Trip.bundle_again_chance(b, s, 0))]
	if dice != "":   # U93 오버부스트 줄 + 둘째 구간 경계 DICE_BEFORE초 전 (게임 시계), 그 구간만 hit면 걸림
		var ecu: Dictionary = t.part("ecu")
		ecu["grade"] = 4
		ecu["lines"] = ["overboost", "overboost", "overboost"]
		t.boost_legs = PackedByteArray([0, 1 if dice == "hit" else 0, 0])
		var c := 0.0
		t.lap_clock = c
		while Trip.boost_leg(b, s, 0) < 1 and c < Trip.lap_seconds(b, s, 0):
			c += 0.02
			t.lap_clock = c
		t.lap_clock = maxf(0.0, c - DICE_BEFORE)
		t.leg_now = 0
		t.boost_lap = false
		m._leg_seen.erase(0)   # 옮긴 자리를 새 바퀴로 보고 굴리지 않게
		if side:
			side.plan = []
		where += ", 오버부스트 둘째 구간 경계 %.1f초 전 (%s)" % [DICE_BEFORE, "걸림" if dice == "hit" else "안 걸림"]
	if leave and side != null:   # v11 U72 짐 싣는 중 (켜면 가장 가까운 조각이 물류센터) → LEAVE_BEFORE초 뒤 떠남 → 싣기 직후 첫 배송
		var c := 0.0
		t.lap_clock = c
		while Trip.phase(b, s, 0) == "load" and c < Trip.lap_seconds(b, s, 0):
			c += 0.01
			t.lap_clock = c
		t.lap_clock = maxf(0.0, c - LEAVE_BEFORE)
		side.plan = []
		where += ", 짐 싣기 끝 %.1f초 전부터 (떠나서 첫 배송)" % LEAVE_BEFORE
	if depot and side == null:
		print("[주의] 옆 화면이 아니라 (DRIVE_VIEW \"back\") --depot은 무시")
	elif depot:   # 바퀴 끝 = 창이 자리 잡은 뒤 녹화 40%쯤, 마지막 서는 곳보다 뒤 (남은 정차 없음 → 옮긴 땅 그대로 물류센터에 닿음)
		var lap: float = Trip.lap_seconds(b, s, 0)
		var c := lap - 0.01
		t.lap_clock = c
		while c > 0.0 and Trip.phase(b, s, 0) == "drive":
			c -= 0.01
			t.lap_clock = c
		t.lap_clock = maxf(c + 0.02, lap - SETTLE - seconds * (0.3 if fuel != "" else 0.4))
		if fuel != "":   # 이번 바퀴 배송은 다 한 것으로 → 바퀴 끝 주유 이벤트만 (돈·쌓인 기름값이 위 값 그대로. main이 아직 바퀴를 안 열었으면 여기서 짐 수를 정함)
			t.lap_cargo = Trip.lap_cargo(b, s, 0)
			t.lap_delivered = t.lap_cargo
			if seconds * 0.7 < Feel.SIDE_GAS_SECONDS + Feel.SIDE_GAS_MOVE + 0.5:
				print("[주의] --seconds %s초는 짧아서 주유 뒤 \"짐 싣는 중\"이 안 찍힐 수 있음 (10초 권장)" % seconds)
		await process_frame   # main이 그 자리까지 계획 (바퀴 끝 물류센터는 떠날 때 화면 밖 앞에 정해 둠)
		side.travel = side._depot_t - (side._depot_g - side._g) * side.leg_len   # 그 셔터가 바퀴 끝에 트럭 옆
		side.plan = side._plan_from(side._g, side.travel, Feel.ROAD_FLOW_CAP / minf(side.mult, Feel.ROAD_FLOW_CAP), 1.0)
		where += ", 바퀴 끝 %.1f초 전부터 (%s)" % [lap - t.lap_clock,
				"물류센터 짐 싣기" if fuel == "" else "주유: 돈 %s, 쌓인 기름값 %s" % [Fmt.money(s.money), Fmt.money(s.fuel_due)]]
	var scene := garage or minigame != "" or ending or guide or tuning or persona or box or map or hook or aura or pass_show or fold or logo or dollar or talk != "" or radio or vehicle or rural or rankup or longmaps or tunnel_switch or runners or spec or tuning68 or return69 or cheer or longui != ""   # 큰 화면에서만 보이는 장면
	if mode == "big" or scene:
		m.screen.set_big_scale(big_scale)
		m.screen.enter_full()
	if minigame != "":
		where += await _minigame_setup(m)
	if ending:
		where += ", %.1f초에 처음 시내 1위 → 1장 엔딩 창, %.1f초에 [계속하기] (1위 순간 값은 꾸민 값)" % [ENDING_AT, ENDING_CLOSE]
	if vehicle:   # U63 보조 트럭 4대 (준비: 이 장의 보조 트럭 수 한도를 메모리에서만 4로 = 도시 장과 같음), 단계가 다 다르게, 돈은 +5 강화쯤
		s.money = maxi(s.money, 1000000000000)
		b.chapters[s.company_stage]["helpers"] = maxi(b.chapters[s.company_stage]["helpers"], 4)
		while s.trucks.size() < 5 and Company.buy_helper(b, s):
			pass
		for k in s.trucks.size():
			s.truck(k).star = [12, 5, 18, 3, 0][k]
		s.money = Economy.enhance_cost(b, 5, s) + 1000
		where += ", 트럭 %d대 (단계 %s, 돈 %s)" % [s.trucks.size(), s.trucks.map(func(x): return x.star), Fmt.money(s.money)]
	if spec:   # U66 2호차 + 내 트럭 세팅 줄·능력치 (check_spec 준비와 같음)
		s.money = maxi(s.money, 1000000000000)
		Company.buy_helper(b, s)
		s.money = 0
		t.star = 12
		s.truck(1).star = 5
		s.abilities["unload"] = 10
		for x: Array in SPEC_LINES:
			var p: Dictionary = t.part(x[0])
			p["grade"] = 4
			p["lines"] = x[1].map(func(l): return { "option": l[0], "grade": l[1] })
		where += ", 2호차, 내 트럭 +12 세팅 줄 %s" % [SPEC_LINES]
	if helper:   # U36 2호차 (탭에 단계가 보이게 내 트럭과 다른 단계)
		s.money = maxi(s.money, 1000000000000)
		Company.buy_helper(b, s)
		s.truck(1).star = maxi(0, speed - 3)
		where += ", 2호차"
		if view_helper:   # v11 U81 주택가에서 보조 트럭 (+0)을 보는 장면 (사용자가 본 멈칫·문워크)
			s.truck(1).star = 0
			while Trip.phase(b, s, 1) == "load" and s.truck(1).lap_clock < Trip.lap_seconds(b, s, 1):
				s.truck(1).lap_clock += 0.1
			create_timer(0.3, true, false, true).timeout.connect(func(): m._pick_vehicle(1))   # 띠 트럭 수가 늘어난 다음 프레임 뒤에
			where += " (2호차 +0을 봄)"
	if tuning or tuning68:
		where += _tuning_setup(m)
	if helper_hint:   # v11 U102 대리점, 돈 = 다음 보조 트럭 값의 60%
		s.company_stage = GameState.AGENCY
		s.money = int(Company.helper_price(b, s) * 0.6)
		where += ", 대리점 돈 %s (2호차 값 %s의 60%%) → %.1f초 살 수 있게" % [Fmt.money(s.money), Fmt.money(Company.helper_price(b, s)), HHINT_STEPS[0][0]]
	if auto_roll:   # v11 U103 튜닝숍 적재함 스트리트, 천장 AUTO_PITY_LEFT번 전
		var ap: Dictionary = s.truck(0).part("cargo_box")
		ap["grade"] = 1
		ap["lines"] = AUTO_LINES.map(func(l): return { "option": l[0], "grade": l[1] })
		ap["pending"] = null
		ap["counters"][1] = Setting.ceiling(b, 1) - AUTO_PITY_LEFT
		s.money = Setting.roll_cost(b, 1, s) * 100
		_open_tab(m, "tuning", "cargo_box")
		where += ", 튜닝숍 적재함 스트리트 천장 %d번 전 → %s (녹화 중 마우스를 창 위에 두지 말 것)" % [AUTO_PITY_LEFT, AUTOROLL_STEPS]
	if fusion:   # v11 U114
		s.gear_gift = true
		s.gear_bag["cargo_box"] = [0, 2, 0, 0, 0]
		s.gear_clock = Gear.drop_minutes(b, s.gear_drops) * 60.0 - FUSION_DROP_AT
		where += ", 적재함 스트리트 2개, %.1f초에 부품 드랍 → 다음 배달 집에서 아이콘 → %s" % [FUSION_DROP_AT, FUSION_STEPS]
	if tag_rank:   # v11 U104 도시 + 2호차 +12 · 3호차 +7
		s.money = maxi(s.money, 1000000000000)
		s.company_stage = GameState.AGENCY
		Company.buy_helper(b, s)
		s.company_stage = GameState.CITY
		Company.buy_helper(b, s)
		s.truck(1).star = 12
		s.truck(2).star = 7
		s.money = 123456789
		where += ", 도시 + 2호차 +12·3호차 +7 → 보조 트럭 %s → 순위 글 누름 %s" % [TAGRANK_STEPS.filter(func(x): return x[1] == "pass").map(func(x): return x[0]),
				TAGRANK_STEPS.filter(func(x): return x[1] == "rank").map(func(x): return x[0])]
	if helper_driver:   # v11 U98 대리점 + 2호차 (기사 Lv.1 + HDRIVER_LEVELS), 아직 도시 전 → 사무실 [트럭·직원]을 연 채 시작
		s.money = maxi(s.money, 1000000000000)
		s.company_stage = GameState.AGENCY
		Company.buy_helper(b, s)
		var xp := 0
		for lv in range(1, 1 + HDRIVER_LEVELS):
			xp += Driver.xp_need(b, lv)
		Driver.add_xp(s, b, ceili(xp / maxf(b.helper_xp_mult, 0.000001)), 1)   # v11 C58 보조 기사는 × helper_xp_mult만 받음
		s.money = 123456789
		_open_tab(m, "office", "trucks")
		where += ", 사무실 [트럭·직원] 2호차 기사 Lv.%d (도시 전 잠김) → %.1f초 도시 진출" % [s.truck(1).driver_level, HDRIVER_STEPS[0][0]]
	if talk != "":
		m.open_building(talk)
		if m.panel._open_tween != null and m.panel._open_tween.is_valid():
			m.panel._open_tween.custom_step(1.0)
		where += ", %s 잡담 (%.1f초마다 다음 줄)" % [talk, TALK_NEXT]
	if proto > 0:   # U37 내 트럭 부품 앞 N개 = 프로토타입 (--tuning 적재함은 그대로)
		var ids: Array = Setting.part_ids(b)
		for k in mini(proto, ids.size()):
			if not (tuning and ids[k] == "cargo_box"):
				t.part(ids[k])["grade"] = Setting.max_grade(b)
		where += ", 프로토타입 부품 %d개 (메인 proto_parts %d)" % [proto, m.proto_parts(0)]
	if persona:
		where += ", %.1f초에 F7 → 페르소나로 시작 창, %.1f초에 %s 버튼 → 꺼 둔 동안 창 (녹화 중 마우스를 창 위에 두지 말 것)" % [PERSONA_OPEN, PERSONA_PICK, PERSONA_FILE]
	if box:
		where += _box_setup(m)
	if map:
		where += ", 대리점 → %.1f초 [지도], %.1f초 도시 자물쇠, %.1f초 시골, %.1f초 [여기로 가기] (녹화 중 마우스를 창 위에 두지 말 것)" % [MAP_OPEN, MAP_LOCK, MAP_PICK, MAP_GO]
	if hook:   # U39·U40 (정비소 사장 설명은 본 것으로, 첫 배달도 한 것으로. 처음 안내는 그대로)
		ScreenMode.save_value(m.panel.INTRO_SECTION, m.panel.GARAGE_INTRO_KEY, true)
		s.parcels_total = maxi(s.parcels_total, 1)
		s.money = roundi((Economy.enhance_cost(b, t.star, s)) * HOOK_START)
		where += ", %.1f초 돈 다 참 → %.1f초 다음 강화 줄 → %.1f초 [강화] (성공) → %.1f초 [뒤로] ×2 → 트럭 위 글자 (녹화 중 마우스를 창 위에 두지 말 것)" % [
				HOOK_READY, HOOK_CLICK, HOOK_ENHANCE, HOOK_BACK]
	if fold:
		s.money = roundi((Economy.enhance_cost(b, t.star, s)) * HOOK_START)   # "다음 강화" 줄 + 막대가 보이게
		where += ", %.1f초 판 접기 → %.1f초 한 단계 오름 (×배 팝업) → %.1f초 판 펼치기" % [FOLD_CLOSE, FOLD_UP, FOLD_OPEN]
	if logo:
		where += ", 로고 고르는 창 → %.1f초·%.1f초 로고 %s → %.1f초 [이걸로 시작] → %.1f초 시골 라이벌 트럭" % [LOGO_PICK_A, LOGO_PICK_B, LOGO_CHOICES, LOGO_GO, LOGO_RIVAL]
	if dollar:   # 대리점 (사무실 [순위]), 돈 = 다음 강화 비용의 HOOK_START배 ("다음 강화 $…" 줄 + 막대)
		s.money += Company.agency_price(b)
		s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }   # v11 C34 준비: 시골 1위 (창업 조건)
		Company.found(b, s)
		s.spares = maxi(s.spares, 1)   # +15 위면 "스페어 필요" 대신 비용이 보이게
		s.money = roundi((Economy.enhance_cost(b, t.star, s)) * HOOK_START)
		where += ", 대리점 운전 화면 → %.1f초 정비소 [강화] → %.1f초 사무실 [순위] → %.1f초 운전 화면 → %.1f초 판 접기" % [DOLLAR_GARAGE, DOLLAR_RANK, DOLLAR_DRIVE, DOLLAR_FOLD]
	if aura or pass_show or garage or fold or logo or dollar or depot or longui != "" or dice != "" or bundle or helper_hint or tag_rank or auto_roll or fusion:   # v11 U92·U93·U94 --depot·--fuel·--longui·--dice도 (바퀴 끝·장거리에서 시작해 첫 배달 안내 말풍선이 "주유 중"·주사위를 가림). 녹화 저장은 새 게임이라 처음 안내가 남아 첫 배달 안내 테(노란 네모)가 트럭을 둘러쌈 (조율자 rec48 f_0002~). 진짜 대리점 단계에선 첫 배달 안내가 끝나 있음. 이 녹화 설정 파일은 매번 지움
		Prefs.set_value("ui/guide", false)
	Prefs.set_value("ui/truck_fx", not fx_off)   # v11 U77 (시험 설정 파일)
	m.hour_override = hour   # v11 U108
	if hour != 12.0:
		where += ", %s시 (%s)" % [hour, tr(SideView.day_look(hour)[2])]
	if pass_show:   # U48 준비는 녹화 시작 때 (_pass_show: 게임 시계가 한 번 돈 뒤라야 라이벌 값이 그대로)
		where += ", 대리점 + 보조 트럭 +최고, 내 트럭 꼴찌 → %.1f초 한 단계 (순위 오름) → %.1f초 강화 성공 글 (녹화 중 마우스를 창 위에 두지 말 것)" % [PASS_UP, PASS_SURGE]
	if guide:
		where += ", 새 게임 처음 안내 (첫 배달 → [마을로 가기] → 정비소 → [강화], 녹화 중 마우스를 창 위에 두지 말 것)"
	if garage:   # 정비소 [강화]를 연 채로 녹화 시작 (잡담은 넘기고 판이 튀어나오는 움직임은 끝까지 = ui_walk.skip_talk와 같게)
		s.money = maxi(s.money, Economy.enhance_cost(b, t.star, s))
		if Enhance.needs_spare(b, t.star):
			s.spares = maxi(s.spares, GARAGE_DESTROY_SPARES if garage_destroy else 1)
		if garage_insured or garage_short:   # v11 U97 오늘 보험사가 와 있음 (check_insure와 같음). 스위치는 기본 꺼짐
			var now: int = m.now_local()
			s.master_unlocked = true
			s.visit_week = Master.week_index(now)
			s.visit_who = "insurer"
			s.visit_weekday = Master.weekday(now)
			s.visit_status = ""
			Visitor.tick(s, b, now, m.rng)
			var cost := Economy.enhance_cost(b, t.star, s)
			if garage_short:   # 켰지만 돈 = 강화 비용뿐 → 빨간 줄
				Enhance.set_repair_on(s, true)
				s.money = cost
				where += ", 오늘 보험사 · 수리 스위치 켬 · 돈 모자람 (빨강) → 평소 퍼짐"
			else:
				s.money = maxi(s.money, cost + Enhance.repair_cost(s, b, 0))   # 수리비까지
				where += ", 오늘 보험사 · 수리 스위치 꺼짐 → %.1f초에 켬 → 퍼짐 → 수리 −%s" % [GARAGE_SHOW / 2.0, Fmt.money(Enhance.repair_cost(s, b, 0))]
		if garage_bulk:   # U107 ⑤ +17까지 넉넉히
			s.money = maxi(s.money, 10 ** 12)
			where += ", [+%d까지 한 번에]" % (Enhance.first_risky_star(b) - 1)
		if garage_premium:
			s.spares = 0
			s.premium_spares = 1
			s.use_premium = true
			where += ", 고급 스페어 1개 (쓰기 켬)·보통 스페어 0"
		m.open_building("car_center")
		while m.panel.intro:
			m.panel.skip_talk()
		if m.panel._open_tween != null and m.panel._open_tween.is_valid():
			m.panel._open_tween.custom_step(1.0)
		m.panel.show_tab("enhance")
		if seconds < GARAGE_SHOW + Feel.GAUGE_TIGHTEN + Feel.GAUGE_TENSION[-1][1] + Feel.GAUGE_HOLD["destroy"] + GARAGE_RESULT + GARAGE_VILLAGE + 1.0:
			print("[주의] --seconds %s초는 짧아서 운전 화면 배수 글자 튐이 안 찍힐 수 있음 (10초 권장)" % seconds)
		where += ", 정비소 [강화] 성공 → %s" % ("[뒤로] 운전 화면" if mode == "big" else "[작게] 작은 창")
	# 녹화 중엔 마우스·키·알림 영역 아이콘을 안 받음. 작은 창은 오른쪽 아래에 늘 위라, 그 밑 터미널 등을 누르면
	# 게임 규칙대로 "작은 창 짧게 누름 = 큰 화면"이 됨 (2026-11-19 첫 rec_small: 프레임 10부터 큰 화면)
	m.set_process_unhandled_input(guide or persona or vehicle or spec or longmaps or helper_driver or tag_rank or auto_roll)   # U98 --helperdriver는 Esc에, 작은 창 누르기·끌기·오른쪽 클릭 메뉴·Esc·치트 키 (--guide는 마을 건물 클릭·잡담 넘기기에, U63 --vehicle은 숫자·화살표 키에, U88 --longmaps는 F8·F9에 씀)
	root.gui_disable_input = minigame == "" and not ending and not guide and not tuning and not persona and not box and not map and not hook and not vehicle and not spec and not tuning68 and not longmaps and not helper_driver and not tag_rank and not auto_roll   # 버튼·아이콘 (진짜 클릭·키를 넣는 녹화는 켜 둠. 이 값은 키도 막음)
	if m.screen.tray != null:              # 알림 영역 아이콘 클릭·메뉴 (큰 화면·설정)
		m.screen.tray.queue_free()
		m.screen.tray = null
	want = ScreenMode.Mode.FULL if mode == "big" or scene else ScreenMode.Mode.SMALL
	var switched: Array[int] = []   # 그래도 화면 모드가 바뀐 프레임 (입력을 막았으니 게임이 스스로 바꾼 것 → 게임 버그. 되돌리고 계속)
	await create_timer(SETTLE, true, false, true).timeout
	if garage and not master:   # U107 준비 때 단계를 건너뛰며 쌓인 업적·첫 달성 알림은 버림 (첫 +18 스페어 알림 등 녹화 중 알림이 바로 보이게)
		m.town._notice_queue.clear()
		m.town._notice_make.clear()
	if master:   # U54·U56 이번 주 손님 = 명장, 오늘 = 고른 요일 → 방문 (보너스 셋 다, check_master_bonus와 같은 준비). 정비소를 연 뒤 녹화 바로 앞:
		# 준비 중 쌓인 알림(업적 등)은 버림 → 방문 알림이 녹화 처음 몇 초 안에 (rec56: 줄이 바쁘면 0.8초씩이라 찍힘이 들쭉날쭉)
		m.town._notice_queue.clear()
		m.town._notice_make.clear()
		var now_t: int = m.now_local()
		s.master_unlocked = true
		s.visit_week = Master.week_index(now_t)
		s.visit_who = "master"
		s.visit_weekday = Master.weekday(now_t)
		s.visit_status = ""
		Master.tick(s, b, now_t, m.rng)   # 방문 처리 → 알림 (게임 규칙 그대로, 덮어쓰지 않음: 조율자 rec54)
		for k in 3:
			await process_frame
		where += ", 명장 날 (보너스 %s)" % [Visitor.master_bonuses_on(s, b)]
	print("녹화: %s (창 %s), %s%s, 강화 +%d (×%.1f), %s초, %s초마다 → %s" % [mode, root.size, { "town": "시골", "city": "시내", "downtown": "도시", "long": "고속도로" }[route], where, t.star,
			Trip.speed_mult(b, s, 0), seconds, every, out_dir])
	if Trip.route_id(s, 0, b) != route:
		print("[주의] 노선이 %s가 아니라 %s (시험 저장 노선 맞추기 실패)" % [route, Trip.route_id(s, 0)])
	elif job != "" and LongJob.job_id(s) != job:
		print("[주의] 의뢰 지역이 %s가 아니라 '%s' (--job 맞추기 실패)" % [job, LongJob.job_id(s)])
	var stops: Array[int] = []
	var shots := 0
	var drawn0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	_t0 = t0
	var end := t0 + int(seconds * 1000000.0)
	if garage:
		_garage_show(m)   # 녹화와 같이 진짜 시간으로 진행 (기다리지 않음)
	if minigame != "":
		_minigame_show(m)
	if ending:
		_ending_show(m)
	if guide:
		_guide_show(m)
	if tuning:
		_tuning_show(m)
	if talk != "":
		_talk_show(m)
	if radio:
		_radio_show(m)
	if vehicle:
		_vehicle_show(m)
	if spec:
		_spec_show(m)
	if passers:
		_passers_show(m)
	if stop_rival:
		_stop_rival_show(m)
	if tuning68:
		_tuning68_show(m)
	if cheer:
		_cheer_show(m)
	if rural:
		_rural_show(m)
	if longui != "":
		_longui_show(m)
	if rankup:
		_rankup_show(m)
	if longmaps:
		_longmaps_show(m)
	if tunnel_switch:
		_tunnel_switch_show(m)
	if runners:
		_runners_show(m)
	if widen > 0:
		_widen_show(m)
	if fast_from >= 0.0:
		_fast_show(m)
	if helper_driver:
		_helper_driver_show(m)
	if helper_hint:
		_helper_hint_show(m)
	if tag_rank:
		_tag_rank_show(m)
	if auto_roll:
		_auto_roll_show(m)
	if fusion:
		_fusion_show(m)
	if persona:
		_persona_show(m)
	if box:
		_box_show(m)
	if map:
		_map_show(m)
	if hook:
		_hook_show(m)
	if aura:
		_aura_show(m)
	if pass_show:
		_pass_show(m)
	if fold:
		_fold_show(m)
	if dollar:
		_dollar_show(m)
	if logo:
		_logo_show(m)
	while true:
		var next := t0 + int(shots * every * 1000000.0)
		if next >= end:
			break
		while Time.get_ticks_usec() < next:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("f_%04d.png" % shots))
		if Trip.phase(b, s, 0) == "stop":
			stops.append(shots)
		if m.screen.mode != want:
			switched.append(shots)
			if want == ScreenMode.Mode.SMALL:
				m.screen.enter_small()
			else:
				m.screen.enter_full()
		shots += 1
	var spent := (Time.get_ticks_usec() - t0) / 1000000.0
	var frames := Engine.get_frames_drawn() - drawn0
	print("프레임 %d장 (%s초마다, 창 %s)" % [shots, every, root.size])
	print("평균 fps %.1f (화면 프레임 %d / %.2f초)" % [frames / spent, frames, spent])
	print("선 프레임: %s" % [stops])
	if fuel != "":
		print("주유 글자: %s (남은 쌓인 기름값 %s)" % [m.town.fuel_shown, Fmt.money(s.fuel_due)])
	if not switched.is_empty():
		print("[주의] 입력을 막았는데 화면 모드가 바뀜 (되돌림): 프레임 %s → 게임 버그로 보고" % [switched])
	_finish(m, 0)


## 게임을 지우고 시험 저장·설정 파일을 지운 뒤 종료
func _finish(m: Node, code: int) -> void:
	Engine.time_scale = 1.0
	root.remove_child(m)
	m.free()
	Save.delete_file(TEST_SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE.get_basename() + "_mine.json"))   # --persona 내 저장 백업
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	quit(code)


## --garage: 녹화 시작부터 GARAGE_SHOW초 [강화] 화면 → 성공 → GARAGE_RESULT초 → big [뒤로]·[뒤로] / small [작게]. 녹화 루프와 같이 돎
func _garage_show(m: Node) -> void:
	var t = m.state.truck(0)
	if garage_insured:   # v11 U97 보험사 대화 창 GARAGE_NPC초 → 닫음 → 꺼진 스위치 (흐린 줄) → 절반에 켬 (보험 색 줄)
		await process_frame   # 녹화 준비가 길었던 첫 프레임 시간이 다음 프레임에 한꺼번에 들어와 타이머가 바로 끝나지 않게
		await process_frame
		m.npc_dialog.open(m.balance, m._visitor_info())
		await create_timer(GARAGE_NPC, true, false, true).timeout
		print("보험사 대화 창 '%s' / '%s' (%.1f초쯤)" % [m.npc_dialog._line.text, m.npc_dialog._effect.text, _now_s()])
		m.npc_dialog.visible = false
		await create_timer(GARAGE_SHOW / 2.0, true, false, true).timeout
		m.panel.engine.repair_button.button_pressed = true   # 눌린 것과 같이 toggled 신호 → main → Enhance.set_repair_on
		print("수리 스위치 켬 %s (%.1f초쯤), 줄 '%s'" % [Enhance.repair_on(m.state), _now_s(), m.panel.engine._repair_note.text])
		await create_timer(GARAGE_SHOW / 2.0, true, false, true).timeout
	else:
		await create_timer(GARAGE_SHOW, true, false, true).timeout
	if garage_help:   # v11 U99 정비소 [?] (판에서 뺀 줄, 5줄 이하)
		m.panel.engine.help_button.pressed.emit()
		await process_frame
		print("[?] 창 (%.1f초쯤, 프레임 %d쯤): '%s' / %s" % [_now_s(), floori(_now_s() / every), m.odds.title.text, m.odds.notes.text.split("
")])
		await create_timer(GARAGE_HELP, true, false, true).timeout
		m.odds.visible = false
	Engine.time_scale = 0.0   # 뜸 동안 진행 멈춤 → m.rng를 강화만 씀 (다른 굴리기는 delta 0이면 안 굴림)
	await process_frame       # 이번 프레임 delta는 이미 1배로 정해져서 한 프레임 넘김
	var star0: int = t.star
	if garage_bulk:   # U107 ⑤ 한 번에 (Enhance.bulk_safe, 연출 없이 결과 한 줄)
		m.panel.engine.bulk_button.pressed.emit()
		await process_frame
		Engine.time_scale = 1.0
		print("한 번에 +%d → +%d (%.1f초쯤, 프레임 %d쯤), 결과 '%s'" % [star0, t.star, _now_s(), floori(_now_s() / every), m.panel._result.text])
		await create_timer(GARAGE_RESULT, true, false, true).timeout
		if mode == "big":
			m.back_button.pressed.emit()
		return
	if not _seed_result(m, Enhance.Result.DESTROY if garage_destroy else (Enhance.Result.FAIL if garage_fail else Enhance.Result.SUCCESS)):
		print("[주의] +%d에서 원하는 결과가 나오는 씨앗을 못 찾음 (그대로 굴림)" % star0)
	m.panel.engine._enhance_button.pressed.emit()
	while m.enhancing:
		await process_frame
	Engine.time_scale = 1.0
	print("강화 +%d → +%d (%.1f초쯤, 프레임 %d쯤), 위 줄 '%s'" % [star0, t.star, _now_s(), floori(_now_s() / every), m.panel.engine._spares.text])
	await create_timer(GARAGE_RESULT, true, false, true).timeout
	var pops0: int = m.town.speed_pops
	if mode == "big":
		m.back_button.pressed.emit()   # 가게 → 마을
		await create_timer(GARAGE_VILLAGE, true, false, true).timeout
		m.back_button.pressed.emit()   # 마을 → 운전 화면 (처음 뜰 때 배수 글자 튐)
	else:
		want = ScreenMode.Mode.SMALL
		m.small_button.pressed.emit()   # 가게 → 작은 창 (배수 글자 튐)
	await process_frame
	await process_frame
	print("배수 글자 튐 %d번 (%.1f초쯤, 프레임 %d쯤)" % [m.town.speed_pops - pops0, _now_s(), floori(_now_s() / every)])


## --minigame 녹화 전 상태: load = 물류센터 [짐 싣기] 칸을 연 채 (잡담은 넘김, --garage와 같은 길), route = 급송을 받음 (운전 화면 [지름길 찾기]),
## scratch = 오늘 중고 부품상이 와 있음 (check_minigame과 같은 길: 이번 주 부품상, 오늘 요일을 고름 → 다음 tick에서 방문). 녹화 줄에 붙일 글을 돌려줌
func _minigame_setup(m: Node) -> String:
	var b = m.balance
	var s = m.state
	match minigame:
		"load":
			m.open_building("depot")
			while m.panel.intro:
				m.panel.skip_talk()
			if m.panel._open_tween != null and m.panel._open_tween.is_valid():
				m.panel._open_tween.custom_step(1.0)
			m.panel.show_tab("load")
		"route":
			s.rush_enabled = true
			s.rush_left = 0
			s.rush_ring = b.rush_ring_seconds
			Rush.accept(s, b)
		"scratch":
			s.master_unlocked = true
			await process_frame
			await process_frame   # 새 주면 방문 굴리기가 먼저 (그 뒤 덮어씀)
			var now: int = m.now_local()
			s.visit_week = Master.week_index(now)
			s.visit_who = "dealer"
			s.visit_weekday = -1
			s.visit_status = ""
			Visitor.pick_day(s, Visitor.pick_days(s, now)[0], now)
			for i in 3:
				await process_frame
			if Visitor.today(s) != "dealer":
				print("[주의] 오늘 중고 부품상이 안 옴 (%s)" % Visitor.today(s))
	if seconds < MINI_START + MINI_PAUSE * 2.0 + MINI_SOLVE + 1.0:
		print("[주의] --seconds %s초는 짧아서 결과 글자가 안 찍힐 수 있음 (10초 권장)" % seconds)
	return ", 미니게임 %s (%.1f초에 열고 %.1f초 동안 풂, 녹화 중 마우스를 창 위에 두지 말 것)" % [minigame, MINI_START, MINI_SOLVE]


## --minigame: 녹화 MINI_START초에 진짜 클릭으로 창을 열고 → MINI_SOLVE초에 걸쳐 진짜 끌기·클릭으로 풂 → 결과 글자 (녹화 끝까지 그대로). 녹화 루프와 같이 돎
func _minigame_show(m: Node) -> void:
	var g = m.minigame
	await _wait(MINI_START)
	match minigame:
		"load": _tap(m.panel.driver.load_button.get_global_rect().get_center())
		"route": _tap(m.route_button.get_global_rect().get_center())
		"scratch":
			_tap(m.town.letter_button.get_global_rect().get_center())
			await _wait(MINI_PAUSE)
			_tap(m.npc_dialog.scratch_button.get_global_rect().get_center())
	await _wait(MINI_PAUSE)
	if not g.visible or g.mode != minigame:
		print("[주의] 미니게임 창이 안 열림 (%s, %.1f초쯤)" % [minigame, _now_s()])
		return
	print("미니게임 창 열림 (%.1f초쯤, 프레임 %d쯤)" % [_now_s(), floori(_now_s() / every)])
	match minigame:
		"load":
			var sol: Dictionary = Walk.solve_load(g.puzzle)
			for i: int in sol:
				await _drag(g.piece_grab_point(i), g.cell_point(sol[i] + g.puzzle["pieces"][i][0]), MINI_SOLVE / sol.size())
		"route":
			var best: Array = Walk.best_route(g.puzzle)
			for i: int in best:
				await _wait(MINI_SOLVE / best.size())
				_tap(g.route_point(i))
		"scratch":
			await _wait(MINI_SOLVE / 2.0)
			_tap(g.card_buttons[1].get_global_rect().get_center())
	await process_frame
	print("미니게임 결과 \"%s\" (%.1f초쯤, 프레임 %d쯤)%s" % [g._result.text, _now_s(), floori(_now_s() / every), "" if g.done else " [주의] 안 끝남"])


## --ending: ENDING_AT초에 처음 1위 (계산 쪽이 1위 순간에 하는 것과 같게: 그 순간 값 + 알림. 값은 꾸밈) → 엔딩 창 → ENDING_CLOSE초에 진짜 클릭 [계속하기]
func _ending_show(m: Node) -> void:
	var b = m.balance
	var s = m.state
	await _wait(ENDING_AT)
	var top := 0.0
	for r in Company.rival_sales(b, s):
		top = maxf(top, r)
	s.rank_first_done = true
	s.chapter_firsts[Company.chapter(s)] = { "day": s.today_day, "sales": top * ENDING_SALES_X, "rival": top }   # v11 C9 장마다 1위 순간
	s.start_day = s.today_day - ENDING_DAYS
	s.add_event({ "type": "rank_first" })
	for i in 3:
		await process_frame
	print("엔딩 창 %s (%.1f초쯤, 프레임 %d쯤): %s" % ["뜸" if m.ending.visible else "[주의] 안 뜸", _now_s(), floori(_now_s() / every), Company.ending(s, b)])
	await _wait(ENDING_CLOSE - _now_s())
	_tap(m.ending.close_button.get_global_rect().get_center())
	await process_frame
	print("[계속하기] (%.1f초쯤, 프레임 %d쯤) → 창 %s" % [_now_s(), floori(_now_s() / every), "닫힘" if not m.ending.visible else "[주의] 그대로"])


## --guide: 첫 배달을 GUIDE_PARCEL_WAIT초까지 기다림 → GUIDE_STEP초마다 진짜 클릭 [마을로 가기] → 정비소 건물 → 잡담 넘기기 (클릭) → [강화]를 가리킨 채 끝까지
func _guide_show(m: Node) -> void:
	var s = m.state
	print("안내 %s (%.1f초쯤)" % [m.guide.step, _now_s()])
	while s.parcels_total < 1 and _now_s() < GUIDE_PARCEL_WAIT:
		await process_frame
	if s.parcels_total < 1:
		s.parcels_total = 1
		print("[참고] 첫 배달이 %.1f초 안에 안 끝나 넘김" % GUIDE_PARCEL_WAIT)
	await process_frame
	print("안내 %s (%.1f초쯤, 프레임 %d쯤)" % [m.guide.step, _now_s(), floori(_now_s() / every)])
	await _wait(GUIDE_STEP)
	_tap(m.to_village_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	print("마을 → 안내 %s (%.1f초쯤, 프레임 %d쯤)" % [m.guide.step, _now_s(), floori(_now_s() / every)])
	await _wait(GUIDE_STEP)
	_tap(m.village.building_rects()["car_center"].get_center())
	for i in 10:   # 잡담 넘기기 (클릭 한 번에 한 줄. U34 처음엔 사장 설명 6줄)
		await _wait(GUIDE_TALK)
		if not m.panel.intro:
			break
		print("  정비소 대화 %d (%.1f초쯤, 프레임 %d쯤): '%s'" % [i + 1, _now_s(), floori(_now_s() / every), m.panel._talk.text])
		_tap(m.canvas_rect.get_center())
	await process_frame
	print("정비소 → 안내 %s %s (%.1f초쯤, 프레임 %d쯤)" % [m.guide.step, m.guide.target, _now_s(), floori(_now_s() / every)])


## v11 U48 준비 (확인·녹화만): 대리점 + 보조 트럭을 +최고로 늘려, 내 트럭 단계만 올리면 가장 낮은 라이벌을 넘게 함.
## 넘는 내 트럭 단계를 돌려줌 (그 아래 단계면 꼴찌). 못 맞추면 −1
static func rank_prep(b, s) -> int:
	s.company_stage = 1   # GameState.AGENCY
	if s.chapter_week < 0 and s.weekly_week >= 0:
		s.chapter_week = s.weekly_week   # 창업한 주 (Company.found와 같게. 모르면 Master.tick이 채워 라이벌 값이 바뀜)
	while s.trucks.size() > 1:
		s.trucks.pop_back()
	var low: float = Company.rival_sales(b, s)[0]
	for extra in 40:
		s.truck(0).star = b.max_star
		if Company.hourly_sales(b, s) > low:
			break
		var tk = s.truck(0).get_script().new()
		tk.star = b.max_star
		s.trucks.append(tk)
	s.truck(0).star = 0   # 내 트럭 +0이면 low 아래가 되게 마지막 보조 트럭 단계를 내림
	var last = s.truck(s.trucks.size() - 1)
	while s.trucks.size() > 1 and last.star > 0 and Company.hourly_sales(b, s) > low:
		last.star -= 1
	for st in b.max_star + 1:
		s.truck(0).star = st
		if Company.hourly_sales(b, s) > low:
			return st if st > 0 else -1
	return -1


## --pass: PASS_UP초 순위 오름 → 넘은 회사 트럭 추월, PASS_SURGE초 길 라이벌을 앞에 두고 강화 성공 글
func _pass_show(m: Node) -> void:
	var s = m.state
	var side = m.town.side
	var th := rank_prep(m.balance, s)
	s.truck(0).star = maxi(0, th - 1)
	await process_frame
	await process_frame
	print("시작 (%.1f초쯤): 트럭 %d대, 내 트럭 +%d, %d위, 길 라이벌 %s" % [_now_s(), s.trucks.size(), s.truck(0).star, Company.rank(m.balance, s), side.road_rival if side else {}])
	await _until(PASS_UP)
	if side:
		side.passer = {}   # 길을 비워 넘은 회사 트럭이 바로 나오게 (녹화만)
	if pass_far:
		s.truck(0).star = 20
		var top: float = Company.rival_sales(m.balance, s)[-1]
		for k in 80:
			if top / Company.hourly_sales(m.balance, s) <= PASS_FAR_RATIO:
				break
			var tk = s.truck(0).get_script().new()
			tk.star = m.balance.max_star
			s.trucks.append(tk)
	else:
		s.truck(0).star += 1
	await process_frame
	await process_frame
	print("순위 오름 (%.1f초쯤, 프레임 %d쯤): %d위, 넘은 회사 %s" % [_now_s(), floori(_now_s() / every), Company.rank(m.balance, s), side.overtake if side else {}])
	var n0: int = m.town.passes_shown.size()
	while m.town.passes_shown.size() == n0 and _now_s() < PASS_SURGE - 0.2:
		if m.ending.visible:   # --pass=far: 1위 축하 창이 길 가운데를 가림 → [계속하기]
			m.ending.close_pressed.emit()
		await process_frame
	print("추월 (%.1f초쯤, 프레임 %d쯤): %s 치고 나감 %.2f, 넘은 회사 트럭 화면 빠르기 %.1f칸/초 (땅 %.1f)" % [_now_s(), floori(_now_s() / every), m.town.passes_shown.slice(n0),
			side.kick_left if side else -1.0, side.passer.get("v", 0.0) if side else 0.0, side.ground_px() if side else 0.0])
	await _until(PASS_SURGE)
	if side:
		side.spawn_passer("rival_truck")
		side.passer["x"] = float(Feel.BIG_CANVAS.x) * 0.62   # 길 라이벌을 내 앞에 (녹화만)
		var before: float = side.passer_speed("rival_truck")
		m.town.pend_hook(0, s.truck(0).star - 1, s.truck(0).star)
		m.town._show_hook()
		print("강화 성공 글 (%.1f초쯤, 프레임 %d쯤): 길 라이벌 %s 빠르기 %.1f → %.1f 칸/초" % [_now_s(), floori(_now_s() / every), side.road_rival.get("name", ""), before, side.passer_speed("rival_truck")])


## --logo: 고르는 창에서 로고를 두 번 바꿔 고름 → [이걸로 시작] → 운전 화면 → 시골 라이벌 트럭
func _logo_show(m: Node) -> void:
	var d = m.logo_dialog
	print("고르는 창 (%.1f초쯤): 보임 %s, 지금 %d" % [_now_s(), d.visible, d.choice])
	for i in LOGO_CHOICES.size():
		await _until([LOGO_PICK_A, LOGO_PICK_B][i])
		d.buttons[LOGO_CHOICES[i]].pressed.emit()
		print("로고 %d번 (%.1f초쯤, 프레임 %d쯤): 미리보기 %s" % [LOGO_CHOICES[i], _now_s(), floori(_now_s() / every), d.preview_shown.get("logo", "")])
	await _until(LOGO_GO)
	d.ok_button.pressed.emit()
	await process_frame
	print("[이걸로 시작] (%.1f초쯤, 프레임 %d쯤): GameState.logo %d, 창 %s" % [_now_s(), floori(_now_s() / every), m.state.logo, d.visible])
	await _until(LOGO_RIVAL)
	var side = m.town.side
	if side:
		side.passer = {}
		side.spawn_passer("rival_truck")
		side.passer["x"] = 230.0   # 화면 가운데에서 (배수가 같으면 아주 천천히 지나감)
		print("시골 라이벌 트럭 (%.1f초쯤): 로고 %d번" % [_now_s(), side.logo_n(Feel.SIDE_RIVAL)])
	await _until(LOGO_HELPER)
	if side:
		side.passer = {}
		side.spawn_passer(Feel.SIDE_TRUCK, true)   # 보조 트럭 (반대 차선 왼쪽으로, 뒤집은 그림 + 우리 로고)
		side.passer["x"] = 300.0
		print("보조 트럭 (%.1f초쯤, 프레임 %d쯤): 로고 %d번 (뒤집음)" % [_now_s(), floori(_now_s() / every), m.state.logo])


## --dollar: 운전 화면 → 정비소 [강화] → 사무실 [순위] → 운전 화면 → 판 접기 (U58 달러 글자)
func _dollar_show(m: Node) -> void:
	var town = m.town
	print("운전 화면 (%.1f초쯤): '%s' '%s' '%s'" % [_now_s(), town._money_label.text, town._hourly_label.text, town.next_line.label.text])
	await _until(DOLLAR_GARAGE)
	_open_tab(m, "car_center", "enhance")
	await process_frame
	print("정비소 (%.1f초쯤, 프레임 %d쯤): '%s' '%s'" % [_now_s(), floori(_now_s() / every), m.panel.engine._cost.text, m.panel.engine._income.text])
	await _until(DOLLAR_RANK)
	_open_tab(m, "office", "rank")
	await process_frame
	print("순위 (%.1f초쯤, 프레임 %d쯤): %s" % [_now_s(), floori(_now_s() / every), m.panel.office.rank_rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text)])
	await _until(DOLLAR_DRIVE)
	m.back_button.pressed.emit()   # 가게 → 마을
	await process_frame
	m.back_button.pressed.emit()   # 마을 → 운전 화면
	await _until(DOLLAR_FOLD)
	town.fold_button.pressed.emit()
	await _until(DOLLAR_FOLD + 0.4)
	print("접힘 (%.1f초쯤, 프레임 %d쯤): '%s %s %s'" % [_now_s(), floori(_now_s() / every), town._star_label.text, town._money_label.text, town._fold_mult.text])


## 가게 building의 tab을 잡담 넘기고 판 움직임 끝까지 (--garage 준비와 같게)
func _open_tab(m: Node, building: String, tab: String) -> void:
	m.open_building(building)
	while m.panel.intro:
		m.panel.skip_talk()
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	m.panel.show_tab(tab)


## --fold: 판 접기 → 접힌 채 한 단계 오름 → 판 펼치기
func _fold_show(m: Node) -> void:
	var town = m.town
	var t = m.state.truck(0)
	print("펼친 판 (%.1f초쯤): %s" % [_now_s(), town.hud_plate.size])
	await _until(FOLD_CLOSE)
	town.fold_button.pressed.emit()
	await _until(FOLD_CLOSE + 0.4)
	print("접힘 (%.1f초쯤, 프레임 %d쯤): 판 %s '%s %s %s'" % [_now_s(), floori(_now_s() / every), town.hud_plate.size, town._star_label.text, town._money_label.text, town._fold_mult.text])
	await _until(FOLD_UP)
	var before: int = t.star
	t.star = mini(t.star + 1, m.balance.max_star)
	if Power.tier(t.star) > Power.tier(before):
		town.pend_tier(0, t.star)
		town._show_tier()
	await process_frame
	await process_frame
	print("한 단계 (%.1f초쯤, 프레임 %d쯤): +%d → +%d, 팝업 '%s' '%s', 알약 '%s'" % [_now_s(), floori(_now_s() / every), before, t.star, town.mult_pop.text, town.hourly_pop.text, town._fold_mult.text])
	await _until(FOLD_OPEN)
	town.fold_button.pressed.emit()
	await _until(FOLD_OPEN + 0.4)
	print("펼침 (%.1f초쯤, 프레임 %d쯤): 판 %s" % [_now_s(), floori(_now_s() / every), town.hud_plate.size])


## --aura: AURA_STEP초마다 다음 구간 + 처음 넘은 것처럼 번쩍·"+N 달성"
func _aura_show(m: Node) -> void:
	var t = m.state.truck(0)
	var at := 0.5
	for k in Feel.STAR_TIERS.size():
		await _until(at)
		t.star = mini(int(Feel.STAR_TIERS[k][0]), m.balance.max_star)
		await process_frame
		m.town.pend_tier(0, t.star)
		m.town._show_tier()
		await process_frame
		var fx: Array = m.town.side.fx_shown.filter(func(f): return f[0] == "aura") if m.town.side else []
		print("+%d (%.1f초쯤, 프레임 %d쯤): '%s', 겹 %s" % [t.star, _now_s(), floori(_now_s() / every), m.town.tier_label.text, fx[0][2] if not fx.is_empty() else []])
		at += AURA_STEP


## --hook: 돈이 참 → 다음 강화 줄 진짜 클릭 → 정비소 [강화] 진짜 클릭 (성공 씨앗) → [뒤로] 두 번 진짜 클릭 → 운전 화면 트럭 위 글자
func _hook_show(m: Node) -> void:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	var nl = m.town.next_line
	print("다음 강화 줄 (%.1f초쯤): '%s' 막대 %.2f" % [_now_s(), nl.label.text, nl.bar.value])
	await _until(HOOK_READY)
	s.money = maxi(s.money, Economy.enhance_cost(b, t.star, s))
	await process_frame
	await process_frame
	print("돈 다 참 (%.1f초쯤, 프레임 %d쯤): '%s' 깜빡 %s, 안내 '%s' %s" % [_now_s(), floori(_now_s() / every), nl.label.text, nl.pulsing(), m.guide.step, m.guide.label.text if m.guide.visible else "(없음)"])
	await _until(HOOK_CLICK)
	await _tap_held(nl.get_global_rect().get_center())
	await process_frame
	print("줄 클릭 (%.1f초쯤, 프레임 %d쯤): 화면 %s 가게 %s 탭 %s 잡담 %s" % [_now_s(), floori(_now_s() / every), m.view, m.panel.building, m.panel.current_tab(), m.panel.intro])
	await _until(HOOK_ENHANCE)
	Engine.time_scale = 0.0   # 뜸 동안 진행 멈춤 (--garage와 같음)
	await process_frame
	var star0: int = t.star
	if not _seed_result(m, Enhance.Result.SUCCESS):
		print("[주의] +%d에서 성공 씨앗을 못 찾음 (그대로 굴림)" % star0)
	await _tap_held(m.panel.engine._enhance_button.get_global_rect().get_center())
	while m.enhancing:
		await process_frame
	Engine.time_scale = 1.0
	print("[강화] 클릭 +%d → +%d (%.1f초쯤, 프레임 %d쯤)" % [star0, t.star, _now_s(), floori(_now_s() / every)])
	await _until(HOOK_BACK)
	await _tap_held(m.back_button.get_global_rect().get_center())
	await process_frame
	if m.view != m.View.DRIVE:
		print("[주의] [뒤로] 한 번에 운전 화면이 아님 (화면 %s) → 한 번 더" % m.view)
		await _wait(0.4)
		await _tap_held(m.back_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	print("[뒤로] → 운전 화면 (%.1f초쯤, 프레임 %d쯤): 트럭 위 %s, 치고 나감 %s, 다음 강화 줄 '%s'" % [_now_s(), floori(_now_s() / every),
			m.town.hooks_shown, m.town.side.kick_left if m.town.side else -1.0, nl.label.text])
	await _until(HOOK_NOTE)
	m.town.notify(tr("NOTICE_MILESTONE") % [t.star, 100])
	await process_frame
	print("알림 (%.1f초쯤, 프레임 %d쯤): '%s' 보임 %s 자리 %s" % [_now_s(), floori(_now_s() / every), m.town._notice.text, m.town._notice.visible, m.town._notice.get_global_rect()])
	await _until(HOOK_BOX)
	s.boxes.append("brown")
	await process_frame
	await process_frame
	print("첫 상자 (%.1f초쯤, 프레임 %d쯤): 보관함 아이콘 %s 톡 %s" % [_now_s(), floori(_now_s() / every), m.town.box_button.is_visible_in_tree(), m.unlock_pops])


## 힘을 새 게임처럼 / 최대로 (--rural·--rankup 준비: check_rank _weak·_max와 같음)
func _power(m: Node, full: bool) -> void:
	var b = m.balance
	var s = m.state
	for id in ["unload", "kind", "nego"]:
		s.abilities[id] = Ability.max_points(b, id) if full else 0
	for i in s.trucks.size():
		s.truck(i).star = b.max_star if full else 0
		for part: String in Setting.part_ids(b):
			var pt: Dictionary = s.truck(i).part(part)
			pt["grade"] = Setting.max_grade(b) if full else 0
			pt["lines"] = []
			if full:
				for k in Setting.line_count(b, Setting.max_grade(b)):
					pt["lines"].append({ "cargo_box": "cargo", "side_step": "unload_speed" }.get(part, "speed"))


## 힘 한 칸 (내 트럭 단계 → 부품 등급 (줄은 속도·적재) → 능력치). 더 못 올리면 false
func _power_step(m: Node) -> bool:
	var b = m.balance
	var s = m.state
	var t = s.truck(0)
	if t.star < b.max_star:
		t.star += 1
		return true
	for part: String in Setting.part_ids(b):
		var pt: Dictionary = t.part(part)
		if int(pt["grade"]) < Setting.max_grade(b):
			pt["grade"] = int(pt["grade"]) + 1
			pt["lines"] = []
			for k in Setting.line_count(b, pt["grade"]):
				pt["lines"].append({ "cargo_box": "cargo", "side_step": "unload_speed" }.get(part, "speed"))
			return true
	for id in ["unload", "kind", "nego"]:
		if s.abilities[id] < Ability.max_points(b, id):
			s.abilities[id] += 1
			return true
	return false


## 가게로 바로 (잡담은 넘김, 메뉴 판 튀어나옴은 끝까지)
func _shop_now(m: Node, id: String, tab: String) -> void:
	m.open_building(id)
	for k in 12:
		if not m.panel.intro:
			break
		m.panel.skip_talk()
		await process_frame
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	m.panel.show_tab(tab)


## --fusion: 드랍 → FUSION_STEPS (v11 U114). 버튼은 pressed 신호
func _fusion_show(m: Node) -> void:
	var st = m.panel.setting
	var b = m.balance
	var s = m.state
	var c0: float = Trip.cargo(b, s, 0)
	var dropped := false
	var popped := false
	for step: Array in FUSION_STEPS:
		while _now_s() < step[0]:
			if not dropped and not m.town.parts_dropped.is_empty():
				dropped = true
				print("드랍 (%.1f초쯤, 프레임 %d쯤): %s, 부품함 %s" % [_now_s(), floori(_now_s() / every), m.town.parts_dropped, s.gear_bag["cargo_box"]])
			if not popped and m.town.side != null and not m.town.side.part_pops.is_empty():
				popped = true
				print("아이콘 튐 (%.1f초쯤, 프레임 %d쯤): 판 부품 아이콘 %s" % [_now_s(), floori(_now_s() / every), m.town.gear_dot.visible])
			await process_frame
		match step[1]:
			"shop": _open_tab(m, "tuning", "cargo_box")
			"fuse": st.fuse_button.pressed.emit()
			"drive":
				m.back_button.pressed.emit()
				await _wait(0.4)
				m.back_button.pressed.emit()
		for k in 4:
			await process_frame
		print("%s (%.1f초쯤, 프레임 %d쯤): 부품함 %s, 칸 '%s' / '%s', [합성] 켜짐 %s, 한마디 '%s', 적재량 %.2f → %.2f" % [step[1], _now_s(), floori(_now_s() / every),
				s.gear_bag["cargo_box"], st.gear_title.text, st.gear_bag.text, not st.fuse_button.disabled, st.result_text(), c0, Trip.cargo(b, s, 0)])
	if not dropped or not popped:
		print("[주의] 드랍 %s 아이콘 %s (녹화 안에 배달이 없었나)" % [dropped, popped])


## --autoroll: AUTOROLL_STEPS (v11 U103). 스위치·예전 것 박스는 진짜 누름
func _auto_roll_show(m: Node) -> void:
	var st = m.panel.setting
	var s = m.state
	for step: Array in AUTOROLL_STEPS:
		await _until(step[0])
		match step[1]:
			"on": await _tap_held(st.auto_button.get_global_rect().get_center())
			"old": await _tap_held(st.old_box.get_global_rect().get_center())
			"money": s.money = Setting.roll_cost(m.balance, s.truck(0).part("cargo_box")["grade"], s) * 3 + 5
		for k in 4:
			await process_frame
		print("%s (%.1f초쯤, 프레임 %d쯤): 스위치 %s '%s', 천장 '%s', 멈춤 %s, 글 '%s'" % [step[1], _now_s(), floori(_now_s() / every), st.auto_button.button_pressed,
				st.auto_button.text, st._up.text, m.auto_stops, st.result_text()])


## --tagrank: TAGRANK_STEPS (v11 U104). 보조 트럭은 spawn_passer (진짜 내보내기와 같음), 순위 글은 진짜 누름
func _tag_rank_show(m: Node) -> void:
	var t = m.town
	for st: Array in TAGRANK_STEPS:
		await _until(st[0])
		match st[1]:
			"pass":
				t.side.passer = {}
				t.side.spawn_passer(Feel.SIDE_TRUCK, true)
			"rank":
				if t.view != "drive":
					continue
				await _tap_held(t.rank_rect().get_center())
		for k in 6:
			await process_frame
		print("%s (%.1f초쯤, 프레임 %d쯤): 이름표 '%s' %s, 팝업 %s %s" % [st[1], _now_s(), floori(_now_s() / every), t.helper_tag.text, t.helper_tag.visible,
				m.rank_popup.visible, m.rank_popup.rows.filter(func(l): return l.is_visible_in_tree()).map(func(l): return l.text)])


## --helperhint: HHINT_STEPS (v11 U102, 함수로)
func _helper_hint_show(m: Node) -> void:
	var s = m.state
	for st: Array in HHINT_STEPS:
		await _until(st[0])
		match st[1]:
			"ready": s.money = Company.helper_price(m.balance, s)
			"village": m.to_village_button.pressed.emit()
			"drive": m.back_button.pressed.emit()
		await process_frame
		await process_frame
		print("%s (%.1f초쯤, 프레임 %d쯤): 줄 '%s' %s, 점 %s, 마을 점 %s, 알림 %s" % [st[1], _now_s(), floori(_now_s() / every), m.town.helper_label.text, m.town.helper_label.visible,
				m.town.office_dot.visible, m.village.office_dot.visible if m.village.office_dot != null else false, m.town.notices_shown.slice(-1)])


## --helperdriver: HDRIVER_STEPS (v11 U98)
func _helper_driver_show(m: Node) -> void:
	var s = m.state
	var b = m.balance
	var o = m.panel.office
	var d = m.helper_dialog
	for st: Array in HDRIVER_STEPS:
		await _until(st[0])
		match st[1]:
			"city":   # 준비: 도시 진출 (보조 기사 능력치가 열림) + 3호차
				s.company_stage = GameState.CITY
				s.money = maxi(s.money, 1000000000000)
				Company.buy_helper(b, s)
				s.money = 123456789
			"open": await _tap_held(o.driver_buttons[st[2]].get_global_rect().get_center())
			"add": await _tap_held(d.add_buttons[st[2]].get_global_rect().get_center())
			"reset": await _tap_held(d.reset_button.get_global_rect().get_center())
			"close": await _tap_held(d.close_button.get_global_rect().get_center())
			"esc":
				for pressed in [true, false]:
					var e := InputEventKey.new()
					e.keycode = KEY_ESCAPE
					e.pressed = pressed
					root.push_input(e)
			"xp": Driver.add_xp(s, b, ceili((Driver.xp_need(b, s.truck(1).driver_level) - int(s.truck(1).driver_xp)) / maxf(b.helper_xp_mult, 0.000001)), 1)
		await process_frame
		print("%s (%.1f초쯤, 프레임 %d쯤): 버튼 %s, 창 %s '%s' %s, 떠 있는 창 %s" % [st[1], _now_s(), floori(_now_s() / every), o.driver_buttons.map(func(x): return [x.text, x.disabled]),
				d.visible, d.title.text, d._points.text, m._overlays().filter(func(w): return w.visible).map(func(w): return w.get_class() + ":" + String(w.get_script().resource_path.get_file() if w.get_script() else ""))])


## --longui: LONGUI_STEPS (U94, 함수·신호로)
func _longui_show(m: Node) -> void:
	var s = m.state
	var b = m.balance
	for st: Array in { "quit": LONGUI_QUIT_STEPS, "close": LONGUI_CLOSE_STEPS }.get(longui, LONGUI_STEPS):
		await _until(st[0])
		match st[1]:
			"quitwarn": m._ask_fail("quit")   # v11 U100 창 닫기와 같은 경고 (누르지 않음)
			"cancel": m._on_ask_no()
			"resumed": s.add_event({ "type": "long_resumed", "id": LongJob.job_id(s), "away": 120.0 })   # 다시 켰을 때와 같은 알림
			"ring":
				Walk.ring_long(m)
			"icon": m.town.rush_button.pressed.emit()   # U107 ③ 전화 아이콘 (울리는 동안 = 의뢰 창)
			"close": m.ask.close_pressed.emit()   # [×] (Esc도 같은 닫기)
			"ringend": LongJob.tick(s, b, b.long_ring_seconds + 5.0, m.rng)   # 처음 울림이 끝남 (의뢰는 다음 전화까지 남음)
			"open":
				m._open_long_call()
			"accept":
				m._on_ask_yes()
				m._end_lap()   # 이번 바퀴를 끝내 바로 장거리 (F8과 같은 길)
			"giveup":
				m.town.give_up_pressed.emit()
			"answer":
				if longui == "fail":
					m._on_ask_yes()
				else:
					m._on_ask_no()
			"done":
				if LongJob.active(s):
					LongJob.tick(s, b, LongJob.left_seconds(s, b) + 1.0, m.rng)
		await process_frame
		await process_frame
		print("장거리 %s (%.1f초쯤, 프레임 %d쯤): 창 %s '%s' 의뢰 %s 줄 '%s' [포기] %s 쌓인 돈 %s 큰 글 '%s' '%s' 노선 %s" % [st[1], _now_s(), floori(_now_s() / every),
				m.ask.visible, m.ask._text.text.replace("\n", " / "), LongJob.active(s), m.town._long_label.text if m.town._long_label.visible else "", m.town.give_up_button.visible,
				Fmt.money(LongJob.bonus_so_far(s)), m.town.tier_label.text if m.town.tier_label.visible else "", m.town.tier_sub.text, Trip.route_id(s, 0, b)])
		if longui == "close":   # U107 ③ 전화 아이콘 [보임, 흔들림, 막대, "!"], 울리는 중
			var ic = m.town.rush_button
			print("    아이콘 %s 울림 %s" % [[ic.visible, ic.wiggle, ic.bar, ic.alert], LongJob.ringing(s)])


## --rural: RURAL_STEPS (함수·신호로, 녹화 중엔 입력을 안 받음)
func _rural_show(m: Node) -> void:
	var s = m.state
	var b = m.balance
	for st: Array in RURAL_STEPS:
		await _until(st[0])
		match st[1]:
			"weak":
				_power(m, false)
				s.truck(0).star = 8   # 시골 중간쯤 순위
			"office": await _shop_now(m, "office", "rank")
			"depot":
				s.money = Company.agency_price(b) + 1000
				await _shop_now(m, "depot", "upgrade")
			"drive": m.show_view(m.View.DRIVE)
			"max":
				_power(m, true)
			"close":
				if m.ending.visible:
					m.ending.close_pressed.emit()
			"long":
				LongJob.tick(s, b, 0.0, m.rng)
				Walk.ring_long(m)
				LongJob.accept(s, b)
			"found":
				await _shop_now(m, "depot", "upgrade")
				m.panel.driver.found_pressed.emit()
			"yes": m._on_ask_yes()
		await process_frame
		await process_frame
		print("시골 %s (%.1f초쯤, 프레임 %d쯤): 화면 %s 장 %d 순위 %d 왼쪽 위 '%s' 창업 '%s' 축하 %s '%s' 묻는 창 %s 의뢰 %s" % [st[1], _now_s(), floori(_now_s() / every), m.view,
				Company.chapter(s), Company.rank(b, s), m.town._rank_label.text, m.panel.driver._agency.text, m.ending.visible, m.ending._title.text, m.ask.visible, LongJob.active(s)])


## --rankup: RANKUP_STEPS
func _rankup_show(m: Node) -> void:
	var s = m.state
	var b = m.balance
	for st: Array in RANKUP_STEPS:
		await _until(st[0])
		match st[1]:
			"weak":
				_power(m, false)
				await process_frame
				s.rank_best = Company.rank(b, s)
			"office": await _shop_now(m, "office", "rank")
			"drive": m.show_view(m.View.DRIVE)
			"up":   # 한 칸 오를 때까지 힘 +1 (내 트럭 단계 → 부품 등급 → 능력치. 계산만 미리 봄. 보상·알림은 다음 배송 판정에서 계산 쪽이)
				var r: int = Company.rank(b, s)
				for k in 400:
					if Company.rank(b, s) < r or not _power_step(m):
						break
				Trip.advance(s, b, 0, 0.0, m.rng)
		await process_frame
		await process_frame
		print("순위 %s (%.1f초쯤, 프레임 %d쯤): 화면 %s 순위 %d 큰 글 '%s' 아래 '%s' 돈 %s" % [st[1], _now_s(), floori(_now_s() / every), m.view, Company.rank(b, s),
				m.town.tier_label.text, m.town.tier_sub.text, Fmt.money(s.money)])


## --runners: 사람이 없으면 RUNNER_AGAIN초 뒤 (게임 규칙의 기다림만 줄임: 한두 명·누구·빠르기는 게임 그대로)
func _runners_show(m: Node) -> void:
	var side = m.town.side
	if side == null or not Feel.SIDE_RUNNER_ROUTES.has(side.route_now):
		print("[멈춤] --runners는 옆 화면 + 도시 노선 (--route=downtown)에서만 (지금 %s)" % (side.route_now if side else "없음"))
		return
	var had := 0
	while _now_s() < seconds:
		if not is_instance_valid(side):
			return
		if side.runners.is_empty() and (side._runner_wait < 0.0 or side._runner_wait > RUNNER_AGAIN):
			side._runner_wait = RUNNER_AGAIN
		if side.runners.size() > 0 and had == 0:
			print("사람 (%.1f초쯤, 프레임 %d쯤): %s 화면 빠르기 %.1f칸/초 (자기 %.1f, 땅 %.1f)" % [_now_s(), floori(_now_s() / every),
					side.runners.map(func(r): return r["name"]), side.runner_speed(), side.runner_own(), side.ground_px()])
		had = side.runners.size()
		await process_frame


## --fast: fast_from초 ~ fast_to초에 게임 시간 CHEAT_TIME_SCALE배 (main._toggle_fast_time과 같은 배수)
func _fast_show(m: Node) -> void:
	while _now_s() < fast_from:
		await process_frame
	Engine.time_scale = Feel.CHEAT_TIME_SCALE
	print("빠르게 %.0f배 (%.1f초쯤, 프레임 %d쯤)" % [Feel.CHEAT_TIME_SCALE, _now_s(), floori(_now_s() / every)])
	while _now_s() < fast_to:
		await process_frame
	Engine.time_scale = 1.0
	print("보통 빠르기 (%.1f초쯤, 프레임 %d쯤)" % [_now_s(), floori(_now_s() / every)])


## --widen: 다음 터널 입구가 화면 안에 오면 작은 창을 그 폭으로 (진짜 창 크기도 바뀜)
func _widen_show(m: Node) -> void:
	var side = m.town.side
	while _now_s() < seconds and is_instance_valid(side):
		var row: Array = side._layer("row")
		var x: float = side.travel * row[1]
		var w: float = side._piece_w(row)
		var tn: Array = side._tunnel_near(x, w) if not side._in_tunnel else []
		if not tn.is_empty() and tn[0] * w > x + 200.0 and tn[0] * w < x + side.view_w - 60.0:
			print("창 늘림 (%.1f초쯤, 프레임 %d쯤): 터널 입구 화면 x %.0f, 폭 %d → %d" % [_now_s(), floori(_now_s() / every), tn[0] * w - x, side.view_w, widen])
			m.screen.set_small_width(widen)
			return
		await process_frame


## --tunnel_switch: 보는 동네 시골 (cut) → TUNNEL_SWITCH_AT초에 주택가 (cut 없이: 옆 화면 _switch_route가 화면 밖 첫 조각부터 주택가, 그 이음 = 터널)
func _tunnel_switch_show(m: Node) -> void:
	var s = m.state
	var side = m.town.side
	if side == null or not Company.set_view_map(s, "rural"):
		print("[멈춤] --tunnel_switch는 옆 화면 + --route=city (주택가 장)에서만")
		return
	side.cut()
	await process_frame
	await process_frame
	var row: Array = side._layer("row")
	var w: float = side._piece_w(row)
	side.cruise = TUNNEL_CRUISE / row[1]
	await _until(TUNNEL_SWITCH_AT)
	var k := ceili((floorf(side.travel * row[1]) + Feel.BIG_CANVAS.x) / w)
	side.travel = (k * w - Feel.BIG_CANVAS.x) / row[1]   # 다음 조각이 딱 화면 오른쪽 끝 밖
	side.depots.clear()   # 바퀴 끝 물류센터 뒤까지 미루지 않게 (녹화 도우미 cruise라 다시 안 놓음)
	side.gases.clear()
	side._depot_g = -1.0
	Company.set_view_map(s, "suburb")
	await process_frame
	await process_frame
	print("노선 바뀜 (%.1f초쯤, 프레임 %d쯤): 구간 %s, 조각 %d = %s" % [_now_s(), floori(_now_s() / every), side.segs, k, side.section(k)])
	var was := false
	while _now_s() < seconds:
		await process_frame
		if not is_instance_valid(side):   # 녹화가 끝나 게임을 닫음
			return
		var inside: bool = side.in_tunnel()
		if inside != was:
			print("터널 %s (%.1f초쯤, 프레임 %d쯤): 어두움 %.2f" % ["들어감" if inside else "나옴", _now_s(), floori(_now_s() / every), side.dim_alpha()])
			was = inside


## --longmaps: LONGMAP_STEPS (진짜 키 = main 디버그 F8·F9 그대로)
func _longmaps_show(m: Node) -> void:
	for st: Array in LONGMAP_STEPS:
		await _until(st[0])
		Walk.key(self, st[1])
		await process_frame
		await process_frame
		print("장거리 키 %s (%.1f초쯤, 프레임 %d쯤): 의뢰 '%s' 노선 %s 옆 화면 %s · %s" % [OS.get_keycode_string(st[1]), _now_s(), floori(_now_s() / every),
				LongJob.job_id(m.state), Trip.route_id(m.state, 0, m.balance), m.town.side.route_now, m._last_cheat])


## --vehicle: VEHICLE_STEPS (탈것 고르기는 진짜 클릭·키, 가게·[뒤로]·라디오·언어는 함수)
## --cheer: CHEER_STEPS (강화 단추는 신호로 누름 = --garage와 같은 길)
func _cheer_show(m: Node) -> void:
	var s = m.state
	m.open_building("car_center")
	while m.panel.intro:
		m.panel.skip_talk()
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	m.panel.show_tab("enhance")
	s.stats["money_earned"] = 999000000   # $999K
	for st: Array in CHEER_STEPS:
		await _until(st[0])
		match st[1]:
			"press":
				s.truck(0).star = 3
				s.money = maxi(s.money, 1000000000)
				await process_frame
				_seed_result(m, Enhance.Result.SUCCESS)
				m.panel.engine._enhance_button.pressed.emit()
			"money":
				s.stats["money_earned"] = 1000500000   # $1.0005M
		await process_frame
		print("축하 %s (%.1f초쯤, 프레임 %d쯤): 연속 %s, 축하 글 %s" % [st[1], _now_s(), floori(_now_s() / every), m.streaks, m.cheers_shown])


## --tuning68: TUNING68_STEPS (진짜 클릭)
func _tuning68_show(m: Node) -> void:
	var st = m.panel.setting
	var b = m.balance
	var cp: Dictionary = m.state.truck(0).part("cargo_box")
	for s: Array in TUNING68_STEPS:
		await _until(s[0])
		st = m.panel.setting   # 탭을 다시 만드는 때가 있어서 차례마다 새로
		match s[1]:
			"roll", "roll_skip":
				_tap(st.roll_button.get_global_rect().get_center())
				if s[1] == "roll_skip":
					var w := 0
					while w < 300 and is_instance_valid(m) and not (is_instance_valid(m.panel.setting) and m.panel.setting.is_revealing() and m.panel.setting.flips_shown.size() >= 1):
						await process_frame
						w += 1
					st = m.panel.setting
					_tap(m.canvas_rect.position + m.canvas_rect.size * Vector2(0.25, 0.4))   # 왼쪽 그림 아무 데나
			"old":
				if st.old_box.is_visible_in_tree():
					_tap(st.old_box.get_global_rect().get_center())
			"ceiling":
				cp["counters"][cp["grade"]] = Setting.ceiling(b, cp["grade"]) - 1
			"hot":
				cp["counters"][cp["grade"]] = ceili(Setting.ceiling(b, cp["grade"]) * 0.93)
				m.state.money = maxi(m.state.money, Setting.roll_cost(b, cp["grade"], m.state) * 3)   # 준비(--tuning)는 두 번 치만 줌
		await process_frame
		st = m.panel.setting
		print("튜닝 %s (%.1f초쯤, 프레임 %d쯤): 부품 등급 %d, 천장 '%s', 등급업 연출 %d번, 뒤집기 %s, 건너뜀 %d" % [s[1], _now_s(), floori(_now_s() / every), cp["grade"], st._up.text,
				st.gradeups_shown.size(), st.flips_shown.map(func(x): return x[1]), st.skips])


## --stop_rival: 짐 싣기 (우리가 섬) STOP_RIVAL_AFTER초 뒤 라이벌 트럭 → 섰는 동안 화면 빠르기 (> 0 = 앞으로)
func _stop_rival_show(m: Node) -> void:
	var side = m.town.side
	while side.phase != "load":
		await process_frame
	var at := _now_s() + STOP_RIVAL_AFTER
	await _until(at)
	side.passer = {}
	side.spawn_passer("rival_truck")
	print("라이벌 트럭 (%.1f초쯤, 프레임 %d쯤): 우리 %s (땅 %.1f칸/초), 라이벌 화면 빠르기 %.1f칸/초, 자리 %.0f" % [_now_s(), floori(_now_s() / every), side.phase, side.ground_px(), side.passer["v"], side.passer["x"]])
	await _until(at + 4.0)
	print("4초 뒤 (%.1f초쯤): 우리 %s, 라이벌 %s" % [_now_s(), side.phase, "자리 %.0f, 화면 빠르기 %.1f" % [side.passer["x"], side.passer["v"]] if not side.passer.is_empty() else "화면 밖으로 지나감"])


## --passers: PASSER_STEPS 초에 그 차를 화면 끝에서 (지나가는 차 빠르기·그림은 게임 그대로)
func _passers_show(m: Node) -> void:
	var side = m.town.side
	for s: Array in PASSER_STEPS:
		await _until(s[0])
		side.passer = {}
		side.spawn_passer(s[1])
		if passers_near:   # 트럭에서 PASSER_NEAR칸 떨어진 곳에서 (트럭 쪽으로 오는 방향)
			var tr: Rect2 = side.truck_rect()
			side.passer["x"] = tr.end.x + PASSER_NEAR if side.passer["v"] < 0.0 else tr.position.x - side._passer_size(s[1]).x - PASSER_NEAR
		print("지나가는 차 %s (%.1f초쯤, 프레임 %d쯤): 화면 빠르기 %.1f 칸/초" % [s[1], _now_s(), floori(_now_s() / every), side.passer["v"]])


## --spec: SPEC_STEPS (진짜 마우스·키)
func _spec_show(m: Node) -> void:
	var p = m.picker
	var t = m.state.truck(0)
	for s: Array in (SPEC80_STEPS if spec80 else SPEC_STEPS):
		await _until(s[0])
		match s[1]:
			"tip", "away":   # v11 U80 상하차 속도 줄 이름 위 / 판 아래 바깥
				var mm := InputEventMouseMotion.new()
				var row: Array = m.spec_panel.rows.filter(func(r): return r["name"].text == tr("SPEC_UNLOAD"))
				mm.position = row[0]["name"].get_global_rect().get_center() if s[1] == "tip" and not row.is_empty() else m.spec_panel.get_global_rect().end + Vector2(0, 60)
				mm.global_position = mm.position
				root.push_input(mm)
			"solo": m.state.company_stage = GameState.SOLO
			"hover":
				var mm := InputEventMouseMotion.new()
				mm.position = m._truck_window_rect().get_center()
				mm.global_position = mm.position
				root.push_input(mm)
			"truck": await _tap_held(m._truck_window_rect().get_center())
			"pick":
				await _tap_held(p.button.get_global_rect().get_center())
				await process_frame
				await _tap_held(p.rows[s[2]].get_global_rect().get_center())
			"zero": t.part("side_step")["lines"] = [{ "option": "unload_speed", "grade": 4 }, { "option": "unload_speed", "grade": 4 }, { "option": "unload_speed", "grade": 4 }]
			"outside": await _tap_held(m.canvas_rect.position + Vector2(40, m.canvas_rect.size.y - 40))
			"esc":
				for pressed in [true, false]:
					var e := InputEventKey.new()
					e.keycode = KEY_ESCAPE
					e.pressed = pressed
					root.push_input(e)
			"tune":
				t.part("side_step")["lines"] = SPEC_LINES[0][1].map(func(l): return { "option": l[0], "grade": l[1] })
				m.open_building("tuning")
				while m.panel.intro:
					m.panel.skip_talk()
				if m.panel._open_tween != null and m.panel._open_tween.is_valid():
					m.panel._open_tween.custom_step(1.0)
				m.panel.show_tab("side_step")
		await process_frame
		print("스펙 %s (%.1f초쯤, 프레임 %d쯤): 판 %s %s 말풍선 '%s'" % [s[1], _now_s(), floori(_now_s() / every), m.spec_panel.visible, m.spec_panel.title.text if m.spec_panel.title != null else "",
				m.spec_panel.tip_shown])


func _vehicle_show(m: Node) -> void:
	var p = m.picker
	for s: Array in VEHICLE_STEPS:
		await _until(s[0])
		match s[1]:
			"open": await _tap_held(p.button.get_global_rect().get_center())
			"hover":
				var mm := InputEventMouseMotion.new()
				mm.position = p.rows[s[2]].get_global_rect().get_center()
				mm.global_position = mm.position
				root.push_input(mm)
			"row": await _tap_held(p.rows[s[2]].get_global_rect().get_center())
			"key":
				for pressed in [true, false]:
					var e := InputEventKey.new()
					e.keycode = s[2]
					e.pressed = pressed
					root.push_input(e)
			"garage":   # 정비소 [강화] (처음이면 사장 설명 묶음을 넘겨 메뉴 판까지: 잡담 중엔 탈것 고르기가 숨음)
				m._go_enhance()
				for k in 12:
					if not m.panel.intro:
						break
					m.panel.skip_talk()
					await process_frame
				if m.panel._open_tween != null and m.panel._open_tween.is_valid():
					m.panel._open_tween.custom_step(1.0)
			"back": m.show_view(m._shop_from)
			"radio": m.music_button.pressed.emit()
			"en": TranslationServer.set_locale("en")
		await process_frame
		await process_frame
		print("탈것 %s (%.1f초쯤, 프레임 %d쯤): 화면 %s 버튼 '%s' 목록 %s 보는 트럭 %d 가게 트럭 %d 라디오 %s" % [s[1], _now_s(), floori(_now_s() / every), m.view,
				p.button.text, p.list.visible, m.town.view_truck, m.panel.truck, m.radio.visible])


## --radio: RADIO_STEPS (버튼은 신호·함수로: 녹화 중엔 입력을 안 받음)
func _radio_show(m: Node) -> void:
	var r = m.radio
	for s: Array in RADIO_STEPS:
		await _until(s[0])
		match s[1]:
			"open", "close": m.music_button.pressed.emit()
			"press": r.press(s[2])
			"turn": r.turn("channel", s[2])
			"volume": r.turn("volume", s[2])
			"power": r.toggle_power()
			"hover":   # U64c 마우스를 손잡이 오른쪽 반에 올린 모습
				r.hover_knob = s[2]
				r._hover_next = true
		await process_frame
		print("라디오 %s (%.1f초쯤, 프레임 %d쯤): 판 %s '%s' 곡 '%s' 크기 %s" % [s[1], _now_s(), floori(_now_s() / every), r.visible, r.dial_label.text, m.bgm.track, Prefs.get_value("audio/bgm_volume")])


## --talk: TALK_NEXT초마다 Enter = 다음 대사 (잡담이 끝나면 멈춤)
func _talk_show(m: Node) -> void:
	var k := 1
	while m.view == m.View.SHOP and m.panel.intro:
		print("잡담 (%.1f초쯤, 프레임 %d쯤): '%s'" % [_now_s(), floori(_now_s() / every), m.panel._talk.text])
		await _until(TALK_NEXT * k)
		m.panel.skip_talk()
		k += 1


## --tuning 녹화 전 상태: 튜닝숍 적재함 레이싱, 줄 TUNING_LINES (줄마다 등급), 돌리기 돈. 잡담은 넘기고 판이 튀어나오는 움직임은 끝까지 (--garage와 같은 길)
func _tuning_setup(m: Node) -> String:
	var b = m.balance
	var s = m.state
	var p: Dictionary = s.truck(0).part("cargo_box")
	p["grade"] = 3
	p["lines"] = TUNING_LINES.map(func(l): return { "option": l[0], "grade": l[1] })
	p["pending"] = null
	s.money = maxi(s.money, Setting.roll_cost(b, 3, s) * 2)
	m.open_building("tuning")
	while m.panel.intro:
		m.panel.skip_talk()
	if m.panel._open_tween != null and m.panel._open_tween.is_valid():
		m.panel._open_tween.custom_step(1.0)
	m.panel.show_tab("cargo_box")
	if seconds < TUNING_DRIVE + 2.0:
		print("[주의] --seconds %s초는 짧아서 운전 화면 스티커까지 안 찍힐 수 있음 (14초 권장)" % seconds)
	return ", 튜닝숍 적재함 레이싱 (%.1f초 [돌리기] → 줄 하나씩 → 고르는 화면, %.1f초 [?] 확률 창, %.1f초 [닫기], %.1f초 꾸민 졸업 결과 고르기, %.1f초 운전 화면 스티커, 녹화 중 마우스를 창 위에 두지 말 것)" % [
			TUNING_ROLL, TUNING_ODDS, TUNING_CLOSE, TUNING_GRAD, TUNING_DRIVE]


## --tuning: TUNING_ROLL초 진짜 클릭 [돌리기] → 뜸 → 고르는 화면 (아이콘 글자 찍음) → TUNING_ODDS초 [?] → TUNING_CLOSE초 [닫기]. 녹화 루프와 같이 돎
func _tuning_show(m: Node) -> void:
	var st = m.panel.setting
	await _wait(TUNING_ROLL)
	Engine.time_scale = 0.0   # 뜸 동안 진행 멈춤 → m.rng를 돌리기만 씀 (--garage와 같은 길)
	await process_frame
	if not _seed_special(m):
		print("[주의] 특수 옵션 줄이 나오는 씨앗을 못 찾음 (특수가 아직 안 뜸?) → 그대로 굴림")
	_tap(st.roll_button.get_global_rect().get_center())
	await process_frame
	while m.rolling:
		await process_frame
	Engine.time_scale = 1.0
	await process_frame
	var pend = m.state.truck(0).part("cargo_box")["pending"]
	print("돌림 (%.1f초쯤, 프레임 %d쯤): 고르는 화면 %s, 지금 %s %s / 새 것 %s %s, 줄 공개 ms %s, 특수 번쩍 %d번, 반짝임 %d번" % [_now_s(), floori(_now_s() / every),
			"뜸" if st._choose.visible else "[주의] 안 뜸", st.icons[st._old_grade].text, _icon_texts(st, st._old_lines), st.icons[st._new_grade].text,
			_icon_texts(st, st._new_lines), st.revealed.map(func(x): return x - st.revealed[0]) if not st.revealed.is_empty() else [], m.specials_flashed, st.sparkles_shown])
	print("    새 줄: %s" % [_line_texts(st._new_lines)])
	if pend == null:
		print("[주의] 돌린 결과가 없음 (돈·잠김?)")
	await _wait(TUNING_ODDS - _now_s())
	_tap(st.odds_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	print("확률 창 %s (%.1f초쯤, 프레임 %d쯤): %s / %s" % ["뜸" if m.odds.visible else "[주의] 안 뜸", _now_s(), floori(_now_s() / every), m.odds.title.text,
			m.odds.notes.text.replace("
", " / ")])
	await _wait(TUNING_CLOSE - _now_s())
	_tap(m.odds.close_button.get_global_rect().get_center())
	await process_frame
	print("[닫기] (%.1f초쯤, 프레임 %d쯤) → 창 %s" % [_now_s(), floori(_now_s() / every), "닫힘" if not m.odds.visible else "[주의] 그대로"])
	# U23 졸업: 꾸민 결과 (프로토 이동 속도 3줄) → 진짜 클릭으로 새 것 고르기 → 축하 + 탭 금 테두리
	await _wait(TUNING_GRAD - 0.6 - _now_s())
	var t = m.state.truck(0)
	var p: Dictionary = t.part("cargo_box")
	p["grade"] = 4
	p["pending"] = _fake_pending(m.balance, t, "cargo_box", 4, TUNING_GRAD_LINES.duplicate(true))
	await _wait(TUNING_GRAD - _now_s())
	_tap(st.new_box.get_global_rect().get_center())
	await process_frame
	await process_frame
	if t.stickers.is_empty():   # graduation이 아직 껍데기 (C13 ① 전) → 그리기만 보이게 기록을 직접
		t.stickers = [{ "part": "cargo_box", "kind": "speed3", "perfect": true }, { "part": "cargo_box", "kind": "junk3", "perfect": false }]
		print("[주의] 졸업 기록이 안 생김 (Setting.graduation 껍데기?) → 스티커 기록을 직접 넣음")
	print("졸업 (%.1f초쯤, 프레임 %d쯤): 한마디 '%s', 축하 %s, 탭 테두리 %s, 스티커 %s" % [_now_s(), floori(_now_s() / every), st.result_text(), m.graduations_shown,
			st._grad_frame(st.part_buttons["cargo_box"]).visible, t.stickers])
	await _wait(TUNING_DRIVE - _now_s())
	m.back_button.pressed.emit()   # 가게 → 마을
	await _wait(0.4)
	m.back_button.pressed.emit()   # 마을 → 운전 화면
	await process_frame
	await process_frame
	var side = m.town.side
	print("운전 화면 (%.1f초쯤, 프레임 %d쯤): 짐칸 스티커 %s" % [_now_s(), floori(_now_s() / every), side.stickers_shown if side != null else "[주의] 옆 화면 아님"])


## U23 다음 세팅 돌리기(try_reroll)에 특수 옵션 줄이 나오는 씨앗을 m.rng에 (상태를 저장 묶음으로 복사해 미리 굴려 봄. 진짜 상태는 안 바뀜)
func _seed_special(m: Node) -> bool:
	var b = m.balance
	var copy = Save.from_dict(Save.to_dict(m.state, 0), b).get("state")
	if copy == null:
		return false
	var p0: Dictionary = m.state.truck(0).part("cargo_box")
	var probe := RandomNumberGenerator.new()
	for k in 20000:
		var p: Dictionary = copy.truck(0).part("cargo_box")
		p["grade"] = p0["grade"]
		p["lines"] = p0["lines"].duplicate(true)
		p["counters"] = p0["counters"].duplicate()
		p["pending"] = null
		copy.money = m.state.money
		probe.seed = k
		if not Setting.try_reroll(copy, b, 0, "cargo_box", probe)["ok"]:
			return false
		if p["pending"]["lines"].any(func(l): return Setting.is_special(b, Setting.line_option(l))):
			m.rng.seed = k
			return true
	return false


## 줄 상자 box의 보이는 줄 글자
func _line_texts(box: Node) -> Array:
	return box.get_children().filter(func(l): return l.visible).map(func(l): return l.text)


## 줄 상자 box의 보이는 줄마다 등급 아이콘 글자
func _icon_texts(st, box: Node) -> Array:
	return box.get_children().filter(func(l): return l.visible).map(func(l): return st.icons[l].text)


## --persona: PERSONA_OPEN초 진짜 F7 키 → 창 → PERSONA_PICK초 진짜 클릭 (PERSONA_FILE, 없으면 첫 버튼) → 꺼 둔 동안 창. 녹화 루프와 같이 돎
func _persona_show(m: Node) -> void:
	await _wait(PERSONA_OPEN)
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_F7
		e.pressed = pressed
		root.push_input(e)
	await process_frame
	await process_frame
	var p = m.persona
	print("F7 (%.1f초쯤, 프레임 %d쯤): 창 %s, 버튼 %d개" % [_now_s(), floori(_now_s() / every), "뜸" if p.visible else "[주의] 안 뜸", p.day_buttons.size()])
	if p.day_buttons.is_empty():
		print("[주의] 시작 저장이 없음 (data/debug_starts)")
		return
	var k := 0
	for i in p._entries.size():
		if String(p._entries[i]["path"]).get_file() == PERSONA_FILE:
			k = i
	await _wait(PERSONA_PICK - _now_s())
	var btn: Button = p.day_buttons[k]
	p._scroll.ensure_control_visible(btn)
	await process_frame
	var label: String = btn.text
	_tap(btn.get_global_rect().get_center())
	await process_frame
	await process_frame
	print("%s '%s' (%.1f초쯤, 프레임 %d쯤) → 꺼 둔 동안 창 %s '%s'" % [String(p._entries[k]["path"]).get_file(), label, _now_s(), floori(_now_s() / every),
			"뜸" if m.popup.visible else "[주의] 안 뜸", m.popup._main_label.text])


## --box 녹화 전 상태: 보관함에 상자 (BOX_FILL_TARGET개 + 황금·파랑이 하나씩 올 때까지 또는 BOX_FILL번 배송). 준비 알림은 버림 (녹화 첫 장면을 가림).
## U30: 첫 상자 문턱 (배송 box_first.parcels건)을 먼저 넘김 — 안 그러면 Box.tick_parcel이 첫 상자만 기다려 늘 0개 (U27 녹화가 0개였던 까닭)
func _box_setup(m: Node) -> String:
	var s = m.state
	s.parcels_total = maxi(s.parcels_total, int(m.balance.box_first["parcels"]))
	for i in BOX_FILL:
		Box.tick_parcel(s, m.balance, 0, m.rng, BOX_FILL_CHANCES)
		var n := Box.count(s)
		if n.get("gold", 0) > 0 and n.get("blue", 0) > 0 and n.values().reduce(func(a, c): return a + c, 0) >= BOX_FILL_TARGET:
			break
	s.take_events()
	var n := Box.count(s)
	if n.values().reduce(func(a, c): return a + c, 0) == 0:
		print("[주의] 상자가 안 들어옴 (Box 껍데기?) → 빈 보관함 창만")
	return ", 보관함 %s → %.1f초 아이콘, %.1f초 상자, %.1f초 [한 번에 다 열기] (녹화 중 마우스를 창 위에 두지 말 것)" % [n, BOX_OPEN, BOX_PICK, BOX_ALL]


## --box: BOX_OPEN초 진짜 클릭 보관함 아이콘 → BOX_PICK초 가장 좋은 상자 그림 → BOX_ALL초 [한 번에 다 열기]. 녹화 루프와 같이 돎
func _box_show(m: Node) -> void:
	await _wait(BOX_OPEN)
	_tap(m.town.box_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	var t = m.box_dialog.tab
	print("보관함 아이콘 (%.1f초쯤, 프레임 %d쯤): 창 %s '%s'" % [_now_s(), floori(_now_s() / every), "뜸" if m.box_dialog.visible else "[주의] 안 뜸", t.head.text])
	var at := -1   # U30 가장 좋은 상자 칸 (황금 > 파랑 > 갈색)
	for i in t.cells.size():
		var k := Feel.BOX_KINDS.find(String(t.cells[i]["kind"]))
		if k >= 0 and (at < 0 or k > Feel.BOX_KINDS.find(String(t.cells[at]["kind"]))):
			at = i
	if at < 0:
		return
	await _wait(BOX_PICK - _now_s())
	var kind := String(t.cells[at]["kind"])
	_tap(t.grid.cell_global({ "where": "box", "index": at }))
	await process_frame
	print("%s 상자 칸 %d (%.1f초쯤, 프레임 %d쯤) → 연출 %s, 칸 %d개" % [kind, at, _now_s(), floori(_now_s() / every), t.stage.phase, t.cells.size()])
	await _wait(BOX_ALL - _now_s())
	_tap(t.open_all_button.get_global_rect().get_center())
	await process_frame
	print("[한 번에 다 열기] (%.1f초쯤, 프레임 %d쯤): %s" % [_now_s(), floori(_now_s() / every), t.item_lines.map(func(l): return l.text).slice(0, 3)])
	await _wait(BOX_BOOK - _now_s())
	_tap(t.book_tab_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	print("[도감] (%.1f초쯤, 프레임 %d쯤): %s · 칸 %d개 · '%s'" % [_now_s(), floori(_now_s() / every), t.page, t.book.entries.size(), t.book_bonus.text])


## U26 --job은 --route=long일 때 Feel.SIDE_LONG_JOBS id만, 지역 노선 키(coast 등)는 --route로 못 줌
func _job_ok() -> bool:
	if route != "long" and Feel.SIDE_LONG_JOBS.values().has(route):
		return false
	return job == "" or (route == "long" and Feel.SIDE_LONG_JOBS.has(job))


## --map: MAP_OPEN초 [지도] → MAP_LOCK초 도시 자물쇠 → MAP_PICK초 시골 → MAP_GO초 [여기로 가기]. 녹화 루프와 같이 돎
func _map_show(m: Node) -> void:
	if helper:   # U36 2호차 (U63 위쪽 탈것 고르기) → 지도는 2호차 동네
		await _wait(MAP_OPEN / 2.0)
		await _pick_held(m, 1)
		print("2호차 고르기 (%.1f초쯤): 보는 트럭 %d, 버튼 '%s'" % [_now_s(), m.town.view_truck, m.picker.button.text])
	await _wait(MAP_OPEN - _now_s())
	_tap(m.map_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	var d = m.map_dialog
	print("[지도] (%.1f초쯤, 프레임 %d쯤): 창 %s, 말풍선 %s" % [_now_s(), floori(_now_s() / every), "뜸" if d.visible else "[주의] 안 뜸", d.hint.visible])
	for step: Array in [[MAP_LOCK, "downtown"], [MAP_PICK, "rural"]]:
		await _wait(step[0] - _now_s())
		await _tap_held(d.seal_global(step[1]))
		print("%s 씰 (%.1f초쯤): '%s'" % [step[1], _now_s(), d.info.text])
	await _wait(MAP_GO - _now_s())
	await _tap_held(d.go_button.get_global_rect().get_center())
	await process_frame
	print("[여기로 가기] (%.1f초쯤, 프레임 %d쯤): 창 %s, 운전 맵 '%s'" % [_now_s(), floori(_now_s() / every), d.visible, m.town.picture.route])
	if helper:   # U36 내 트럭 (U63 탈것 고르기) → 내 트럭 동네 그림
		await _wait(MAP_BACK - _now_s())
		await _pick_held(m, 0)
		await process_frame
		await process_frame
		print("내 트럭 고르기 (%.1f초쯤, 프레임 %d쯤): 운전 맵 '%s'" % [_now_s(), floori(_now_s() / every), m.town.picture.route])


## v11 U63 위쪽 탈것 고르기로 탈것 i (사람 클릭: 버튼 → 펼친 목록 줄 i)
func _pick_held(m: Node, i: int) -> void:
	await _tap_held(m.picker.button.get_global_rect().get_center())
	await process_frame
	await process_frame
	await _tap_held(m.picker.rows[i].get_global_rect().get_center())


## 진짜 클릭 (누름 + 뗌, 창 좌표)
func _tap(at: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		root.push_input(e)


## 사람 클릭: at으로 마우스를 옮김 → 누름 → HOLD_FRAMES 프레임 뒤 뗌 (누름·뗌 사이에 화면이 몇 번 그려짐)
func _tap_held(at: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = at
	mm.global_position = at
	root.push_input(mm)
	await process_frame
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		root.push_input(e)
		if pressed:
			for i in HOLD_FRAMES:
				await process_frame


## 진짜 끌기: from에서 누름 → secs의 80% 동안 프레임마다 움직임 → to에서 뗌 → 나머지 20% 쉼
func _drag(from: Vector2, to: Vector2, secs: float) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = from
	down.global_position = from
	root.push_input(down)
	var t0 := Time.get_ticks_usec()
	var move := secs * 0.8
	while true:
		await process_frame
		var f := minf((Time.get_ticks_usec() - t0) / 1000000.0 / move, 1.0)
		var mv := InputEventMouseMotion.new()
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		mv.position = from.lerp(to, f)
		mv.global_position = mv.position
		root.push_input(mv)
		if f >= 1.0:
			break
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = to
	up.global_position = to
	root.push_input(up)
	await _wait(secs * 0.2)


## 진짜 초 기다림 (Engine.time_scale과 상관없이)
func _wait(secs: float) -> void:
	await create_timer(secs, true, false, true).timeout


## 다음 강화 굴리기(try_enhance의 첫 난수)가 성공이 나오는 씨앗을 m.rng에 (굴리는 확률 = Enhance.chances_for의 성공 몫 그대로)
func _seed_result(m: Node, want_result: Enhance.Result) -> bool:
	var c := Enhance.chances_for(m.balance, m.state, 0)   # v11 C54 수리는 굴린 뒤 (퍼짐 → 수리로 막음)라 굴리는 확률 그대로
	var probe := RandomNumberGenerator.new()
	for k in 100000:
		probe.seed = k
		if Enhance.decide_chances(c, Enhance.random01(probe)) == want_result:
			m.rng.seed = k
			return true
	return false


## 녹화 시작 뒤 secs초까지 기다림 (진짜 시계로. U39: 녹화 첫 타이머가 일찍 끝나 0.1초에 돈이 참)
func _until(secs: float) -> void:
	while _now_s() < secs:
		await process_frame


## 녹화 시작 뒤 지난 진짜 초
func _now_s() -> float:
	return (Time.get_ticks_usec() - _t0) / 1000000.0


## lap_clock을 from부터 0.01초씩 (계산만) 훑어 Trip.phase가 want인 첫 때 (못 찾으면 from)
func _first(m: Node, want: String, from: float) -> float:
	var t = m.state.truck(0)
	var keep: float = t.lap_clock
	var c := from
	var out := from
	while c < Trip.lap_seconds(m.balance, m.state, 0):
		t.lap_clock = c
		if Trip.phase(m.balance, m.state, 0) == want:
			out = c
			break
		c += 0.01
	t.lap_clock = keep
	return out


## U23 꾸민 고르는 중 결과: 졸업 판정(pending["graduation"], 진짜 돌리기는 try_roll이 넣음)도 Setting.graduation으로 채움 (잠깐 그 줄을 지금 줄로 놓고 판정 → 되돌림)
func _fake_pending(b, t, part: String, grade: int, lines: Array) -> Dictionary:
	var p: Dictionary = t.part(part)
	var keep := [p["grade"], p["lines"]]
	p["grade"] = grade
	p["lines"] = lines
	var g: Dictionary = Setting.graduation(b, t, part)
	p["grade"] = keep[0]
	p["lines"] = keep[1]
	return { "grade": grade, "lines": lines, "graduation": g }
