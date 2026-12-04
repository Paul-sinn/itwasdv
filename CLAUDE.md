# 택배 방치형 (가제)

스팀용 데스크톱 방치형 게임. 바탕화면 오른쪽 아래 작은 세로 창에서 택배 트럭이 알아서 배송하고 (누르면 가로 큰 화면),
번 돈으로 엔진을 강화한다 (성공 / 실패(유지) / 퍼짐 → 스페어 엔진을 쓰고 +15).
게임 안 결제 없음. 한 번 사면 끝나는 유료 게임.

## 기술
- Godot 4 (GDScript). 타깃은 Windows 10/11.
- 그림은 아직 없음. 색 사각형 같은 임시 그림으로 진행.

## 규칙
1. 게임 숫자(확률, 가격, 수익)는 `data/balance.json`에만 둔다. 코드에 직접 쓰지 않는다.
   - 예외: 연출용 숫자(이동 시간, 흔들림 세기 등)는 `scripts/ui/feel.gd`에 상수로 모은다.
   - 기획 숫자 시트와의 관계: json에 들어간 숫자는 json이 기준. 시트에서 옮길 때마다 `docs/numbers-source.md`에 한 줄
2. 강화 판정(성공/실패/퍼짐 굴리기)은 `scripts/core/enhance.gd` 한 파일에만 둔다.
   화면 코드에서 확률 계산 금지. (나중에 서버로 옮길 수 있게)
3. `scripts/core/`는 화면(노드) 없이 돌아가는 순수 계산 코드로 유지한다. 테스트할 수 있게.
4. 지시서에 없는 기능은 만들지 않는다. 떠오른 아이디어는 `docs/IDEAS.md`에 한 줄 적고 넘어간다.
5. 한 단계가 끝나면 멈추고 알려준다: 뭘 만들었나 / 어떻게 실행하나 / 뭘 확인하면 되나.
6. 설명은 쉬운 한국어로. 전문용어는 풀어서 말한다.
7. Godot 설정 이름과 함수는 기억에 의존하지 말고, 설치된 버전의 문서로 확인하고 쓴다.
8. 단계마다 git 커밋.

## 폴더
```
data/balance.json        게임 숫자 전부 (게임과 시뮬이 같이 읽음)
docs/GAME_PLAN.md        기획서 (무엇을 왜 만드나, MVP 범위, 메이플 용어 변환표). 지시서는 여기서 나옴
docs/numbers-source.md   시트 숫자를 balance.json으로 옮긴 기록 (옮긴 숫자는 json이 기준)
docs/PROTOTYPE_V0~V2.md  끝난 시제품 지시서 (v2 튜닝 8칸은 v3에서 지움. v4 세팅 돌리기로 새로)
docs/PROTOTYPE_V3~V5.md  끝난 지시서: v3 경제 뼈대 (한 바퀴 계산, 고정 비용, 스페어, 저장 3, 번역), v4 세팅 돌리기 (적재함·ECU, 줄·고르기·천장), v5 기사 레벨·퀘스트·창고·야간팀·요약
docs/PROTOTYPE_V6A.md    끝난 지시서: 건물 클릭 + 건물 화면 (튜닝숍·물류센터·카센터). v6b(명장·보험·급송·대형·VIP)는 아직
docs/PROTOTYPE_V6_BAL.md 끝난 지시서: 사용자 답 반영 (시트 확률표, 옵션 수치, 오버부스트·소수점 규칙, 말풍선)
docs/PROTOTYPE_V5B.md    끝난 지시서: 기사 능력치 5개
docs/PROTOTYPE_V6B.md    끝난 지시서: 대형·VIP, 급송 전화, 주간 목표·쿠폰, 명장·보험
docs/PROTOTYPE_V7_BAL.md 끝난 지시서: 이벤트 다시 짜기(명장·보험사·마술사·부품상), 시내 노선, 허락받은 숫자
docs/PROTOTYPE_V7B.md    끝난 지시서: 장거리 노선 + 터보, 기업 계약
docs/PROTOTYPE_V8A.md    끝난 지시서: 물류센터 업그레이드, 랩핑 4개, 통계·도감, 업적 20개
docs/PROTOTYPE_V8B.md    끝난 지시서: 설정 (화면만)
docs/PROTOTYPE_V7A.md    끝난 지시서: 대리점 창업, 보조 트럭 + 직원, 세금, 타이어·휠, 순위표. v7b(장거리·터보·기업 계약)는 아직
docs/SHEET_SNAPSHOT.md   숫자 시트 스냅샷 (아직 json에 없는 숫자의 기준)
locale/strings.csv       화면 글자 (keys, ko, en). 고치면 --import 뒤 .translation 두 개도 같이 커밋
docs/IDEAS.md            나중에 할 것 / 이미 정한 것
tools/tune_sim.py        경제 시뮬레이터 (판정용. --table = 단계별 표)
scripts/core/            계산 코드 (balance, trip 한 바퀴·스페어 드랍, economy 가격, enhance, setting 세팅 돌리기, driver 기사 레벨, ability 능력치, master 명장 방문일, visitor 특별 NPC·보험, rush 급송 전화, weekly 주간 목표, company 대리점·보조 트럭·세금·순위, contract 기업 계약, upgrade 물류센터 업그레이드, wrap 랩핑, stats 통계·도감, achievement 업적, depot 창고·야간팀, quest 다음 할 일, truck_state, game_state, save)
scripts/ui/              화면 코드 (main, town 운전 화면, village 마을, truck, shop 가게 틀 (왼쪽 배경·NPC·대화창 + 오른쪽 메뉴 판), engine_tab 정비소 [강화]·[상점], phone_dialog 전화번호부,
                         settings_panel 설정, screen_mode 작은 창 ↔ 큰 화면, desktop_window 창 자리·크기 계산, tray_icon 알림 영역)
docs/UI_PLAN.md          화면·연출·그림 기준 (기획서 6장보다 우선). docs/UI_RESTRUCTURE_PLAN.md = 화면 구조 바꾸는 순서 (v10a~d)
scenes/                  Godot 씬
tests/                   테스트·확인 스크립트 (error_watch.gd = 실행 중 스크립트 오류가 나면 확인을 실패로 끝냄)
                         (soak_logs/ = 오래 켜두기 기록)
```

## 명령
**Godot 4.6.3 사용.** 함수·설정 이름은 반드시 4.6.3 기준으로 찾는다 (다른 4.x 버전 문서·기억 말고).
버전을 바꾸려면 사용자와 먼저 정하고 여기를 고친다.

winget으로 설치됨. 실행 파일 폴더:
`C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\`
- `Godot_v4.6.3-stable_win64.exe`: 보통 실행용 (아래 `<GODOT>`)
- `Godot_v4.6.3-stable_win64_console.exe`: 출력이 터미널에 찍히는 실행용 (아래 `<GODOT_CONSOLE>`)
- 렌더러: Compatibility (OpenGL). 2D만 쓰고, 하루 종일 켜두는 게임이라 가벼운 쪽

**PowerShell에서는 경로 앞에 `&`를 꼭 붙인다.** (안 붙이면 "Unexpected token" 오류)
**`--path` 뒤에는 프로젝트 폴더 전체 경로를 쓴다.** `--path .`은 터미널이 지금 있는 폴더라서,
바깥 폴더(`itwasdeliverd`)에서 실행하면 "File not found" 오류가 난다.
**`.ps1` 파일은 `powershell -ExecutionPolicy Bypass -File "<경로>"`로 실행한다.** 이 PC는 기본 설정이
스크립트 파일 실행을 막아서 `& "<경로>.ps1"`로는 "스크립트를 실행할 수 없으므로" 오류가 난다.
(Bypass는 그 한 번만 허용. PC 설정은 안 바뀜)

PowerShell (사용자 터미널): 어느 폴더에서든 그대로 복사해서 붙여 넣기

**화면 없이 도는 확인** (창이 안 뜸. 언제 돌려도 됨)
```powershell
# 테스트 (전부 통과면 마지막 줄 "테스트 N개 중 N개 통과")
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/run_tests.gd

# 동네 1시간 수익 (+0/+10/+20/+30, "+돈" 수 = 배송 수. 게임 1시간을 몇 초 만에)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" --fixed-fps 60 -s tests/check_town_hour.gd

# 차고 (작은 창 누르기 → 큰 운전 화면 → 마을 튜닝숍, +0~+30, 스페어 사기·필요 안내, 퍼짐 → 스페어 쓰고 +15, [설정], [작게])
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_garage.gd

# 건물 클릭 (마을 건물 4개 + 사무실, 마우스 올리기·이름표, 처음 말풍선, 건물 화면 오가기, 정비소 [상점]에서 스페어 사기)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_buildings.gd

# v8a (물류센터 업그레이드 줄, 튜닝숍 [랩핑] 칸·트럭 랩핑 그림, 물류센터 [기록] 칸: 통계·도감·업적, 업적 알림)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v8a.gd

# v9 (주간 예고 전화 → 요일 창, 방문한 날 봉투·NPC 창 4명, 놓침 안내, 전화번호부 창·전화번호부, 사이드 스텝·트럭 발판, 랩핑 5개, 순위표 라이벌 성장)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v9.gd

# v8b ([설정] 두 묶음, 언어·숫자 표기·알림, 틀린 설정값, [기본값으로])
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v8b.gd

# v7b (사무실 노선 스위치, 띠의 장거리 트럭·"장거리 배송 중", 터보 칸, 장부 계약 줄, 계약 체결 알림)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v7b.gd

# v7-bal (편지봉투·NPC 대화 창, 보험사 [예] → 보험료 줄, 제휴 할인·복구 보험·고급 스페어, 마술사, 전화 아이콘, 시내 도시 배경·40곳)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v7bal.gd

# v7a (창업 줄, 트럭 탭, 타이어·휠, 띠의 보조 트럭, 사무실 건물·화면, 순위표, 장부, "약 N분 뒤")
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v7a.gd

# v6b (대형·VIP·급송 "+금액", 급송 전화 [받기], [설정] 급송 끄기, 주간 목표, 명장 방문(v9부터 주간 전화로 고른 날)·[명장] 칸, [보험], "N번 시도 가능")
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v6b.gd

# 기사 능력치 (물류센터 [능력치] 칸: [+], 두 번 누르는 [초기화], 팁, 포인트 점)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_ability.gd

# 기사·물류센터 (레벨, 다음 할 일, 알림, 창고 확장·야간 배송팀, 돌아왔을 때 요약)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_driver.gd

# 세팅 돌리기 (차고 [세팅] 칸: 잠금, 돌리기 → 예전 것 / 새 것 고르기, 천장, 확률 표시, 껐다 켜도 고르는 화면)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_setting.gd

# 번역·돈 표기 (ko·en 키, 코드에 한글 화면 글자 없음, 1.2만 / 12K)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_i18n.gd

# 번역 파일 다시 만들기 (locale/strings.csv를 고친 뒤 한 번)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" --import

# 저장·꺼둔 동안 수익·백업 복구·옛 형식 안내 (진짜 저장 파일은 안 건드림)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_save.gd

# v10a 창 틀 (큰 화면 정수배 표, 작은 창 자리·끌기 판정, 작은 창 ↔ 큰 화면 200번, 운전 → 마을 → 건물 흐름, 글자 층, 띠가 안 남음)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v10a.gd
# v10b 운전 화면 (가짜 3D 길 투영, 흐름 3배 고정, 배수 글자, 속도 단계, 배달 모습, 맵 3개, 돌발·연속 배송 그림, 트럭 그림 파일)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v10b.gd

# v9c (새 옵션 4개 이름·꼬리표, 확률 목록, 사무실 [자동 / 주택가 / 장거리] + 추천, 순위표 트럭 수, 돌발 상황 알림, 연속 배송 "+돈")
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/check_v9c.gd
```

**진짜 창이 뜨는 확인** (화면이 깜빡이거나 덮임. 사용자에게 먼저 묻고 한 번에 몰아서. 마우스·키보드는 안 건드림)
```powershell
# 작은 창 ↔ 큰 화면 진짜 창 (자리·크기·항상 위·끌기·화면 밖·메뉴, 창 모드 100번 + 전체화면 100번 + 방식 바꾸기 20번. 1~2분 깜빡임. 돌리는 동안 마우스를 게임 창 위에 두지 말 것. **아직 한 번도 안 돌림**)
powershell -ExecutionPolicy Bypass -File "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv\tests\check_window.ps1"

# 위 확인 + 오래 켜두기 (작은 창으로 120분, 1분마다 메모리·GDI, 10분마다 큰 화면 3초)
powershell -ExecutionPolicy Bypass -File "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv\tests\check_window.ps1" -soakMinutes 120

# 화면 사진 찍기 (창이 몇 초 떴다 꺼짐. 작은 창 1·2배, 큰 운전 화면 2·3·4배·넓은 모니터, 마을, 가게, 설정)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe" --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" -s tests/shot_screens.gd -- "--out=<사진 폴더>"
```

**실행**
```powershell
# 게임 (작은 창 = 주 모니터 오른쪽 아래, 작업표시줄 위. 짧게 누르면 큰 화면, 끌면 옮김, 오른쪽 클릭 메뉴. 디버그 실행이라 치트 키가 켜져 있음)
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64.exe" --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv"

# 편집기 열기
& "C:\Users\PAUL SHIN\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64.exe" --path "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv" --editor

# 시뮬 (-X utf8: 결과를 파일로 돌리면 막대그래프 글자(█) 때문에 cp949 오류가 나서)
python -I -X utf8 "C:\Users\PAUL SHIN\OneDrive\바탕 화면\itwasdeliverd\itwasdv\tools\tune_sim.py"
```

그 밖에:
- 저장 파일: `C:\Users\PAUL SHIN\AppData\Roaming\Godot\app_userdata\택배 방치형\save.json`
  (`saved_at_utc`는 세계 표준시. 손으로 3시간 전으로 바꾸면 꺼둔 동안 수익 확인 가능)
- 설정 파일: 같은 폴더 `settings.cfg` (`[screen] full_style = "windowed"`(기본) 또는 `"fullscreen"`, `[small] scale` 1·2, `[small] position` = 옮긴 작은 창 자리, `[small] width` = 가로로 늘린 작은 창 캔버스 폭, v11 U112).
  확인 스크립트는 main을 만들기 전에 `ScreenMode.settings_path`를 시험용으로 바꾼다
- 설치된 버전 문서 뽑기 (규칙 7): `<GODOT_CONSOLE> --headless --doctool <빈 폴더>`
  → `<빈 폴더>/doc/classes/클래스이름.xml` 에서 함수·설정 이름 확인
- Git Bash에서는 `&` 없이 경로를 따옴표로 감싸서 실행
- 창에서 알아둘 것 (Godot 4.6.3 + Windows. v10a부터 투명 창·클릭 통과는 안 씀):
  - 그림(도형)은 `SubViewport`(180×270 / 480×270)에 그려 정수배로 붙이고, 글자·버튼은 전부 바깥 원래 해상도 층에 (`check_v10a` ⑦). 창의 content scale은 안 씀 (글자까지 커져서)
  - 작은 창 끌기는 직접 계산 (`DisplayServer.window_start_drag`는 떼는 순간을 못 받아 누르기 판정이 안 됨). 판정은 `DesktopWindow.press_kind`
  - 큰 화면 전체 화면은 `Window.MODE_FULLSCREEN`을 안 쓴다 (맨 위 2줄로 바탕화면이 보임) → 테두리 없는 보통 창을 모니터보다 위아래 1픽셀씩 크게 (`DesktopWindow.full_window_rect()`)
  - 전체 화면 → 창 모드로 바로 가면 안쪽이 4픽셀씩 줄어든다 → 작은 창 처리를 거쳐 간다
  - PowerShell 5.1: `Start-Process -PassThru`로 띄우고 `HasExited`로만 기다리면 `ExitCode`가 빈다 → 띄우자마자 `$null = $p.Handle`
  - 새 알림 영역 아이콘은 Windows 11이 ^ 숨김 칸에 넣는다 (앱에서 못 바꿈)
- Godot 좌표와 Windows 좌표는 원점이 다르다 (주 모니터 왼쪽 위가 Windows 0,0)
- `_console.exe`는 진짜 게임을 자식 프로세스로 띄운다 → 그 PID로 GDI를 재면 0. 게임이 찍은 PID로 잰다
- 프로젝트 안의 `.csv`는 Godot가 번역 파일로 가져간다 → 기록 파일은 `.gdignore`가 있는 폴더(`tests/soak_logs`)에

## 현재 작업

**시즌 구조 (사용자 결정 2026-11-30):** 도시 1위는 게임의 끝이 아니라 **시즌 1 엔딩**이다. 출시 뒤 반응을 보고 바로 다음 맵·스테이지 (더 어려운 시즌) 를 붙인다.
- 시즌 1 엔딩까지 **50~80시간**이면 된다 (2026-12-01: 보조 트럭 기사 능력치 뒤 잘하는 유저 약 51시간을 받아들임. 헤매는 유저가 막히지 않는 것이 먼저).
- 시즌 1 에서 라이벌·스펙업을 빡세게 조이지 않는다. 지금 조이면 다음 시즌에 스펙업 요소를 더 넣거나 바꿔야 한다. 도시 라이벌은 지금 숫자 그대로.
**2026-11-17 v10c (마을 + 가게 틀) 끝:** 가지 `prototype-v10c`. 테스트 248개 + 화면 없는 확인 20개 전부 통과, QA 통과 86 / 실패 1(지시서 문구, 닫음) (`_reports/qa_v10c.md`). 지시서 `docs/PROTOTYPE_V10C.md`. **`itwasdv` 폴더는 그대로.**
- 넣은 것: 가게 틀 `shop.gd`(왼쪽 240 배경·NPC·대화창, 오른쪽 240 메뉴 판), 정비소 [강화]·[상점](`engine_tab.gd`), 튜닝숍(부품 5개 탭), 랩핑샵, 물류센터 [퀘스트]·[주간 목표]·[업그레이드]·[기사], 사무실 [트럭·직원]·[순위]·[장부], 전화번호부는 전화 아이콘 창(`phone_dialog.gd`), 명장 → 정비소·마술사 → 튜닝숍, 마을 건물 지그재그 두 줄. `garage_panel.gd`는 지움. Esc = 한 단계 뒤로
- 그림: `art/style`에 가게 배경 5·NPC 5·마을 건물 5·하늘 띠 3 (파일이 없으면 도형). 원본·안 쓰는 그림은 `art/inbox` (`.gdignore`로 Godot가 안 읽음). 그림 페인: herdr `codex`(원본), `pixel`(PixelLab MCP 변환)
- 그 뒤 같은 가지에 (2026-11-17 밤): U6 배달할 곳이 멀리서 다가옴 + 시골 길가 이어지는 조각(`docs/PROTOTYPE_V10B.md` 추가 2), Esc는 겹친 창부터, U7 마을 배경 그림·가게에서 왼쪽 위 줄 숨김, **v10d**(`docs/PROTOTYPE_V10D.md`): 작은 창 30fps·최소화 10fps(`Engine.max_fps`, 가려짐은 Godot가 못 알려 줌), 움직임 줄이기, 설정 창 묶음 3개, `check_window.ps1`에 fps·CPU. 화면 없는 확인은 `check_v10c.gd`·`check_v10d.gd` 포함 21개 + `run_tests` 전부 통과
- 진짜 창: v10c U6 전 상태로 한 번 통과 (메모리 +10.6MB, 기준 10). **U6·U7·v10d는 진짜 창으로 아직 안 봄** (fps·CPU 포함). 오래 켜두기 안 함
- 플레이: 바깥 폴더 `play_v10.bat` (이 폴더를 실행, 저장은 `%APPDATA%\itwasdv-merge`)

**2026-11-17 v10b (가짜 3D 운전 화면, 사용자 답 7) 끝:** 가지 `prototype-v10b`. 테스트 248개 + 화면 없는 확인 19개 전부 통과, QA 통과 62 / 실패 0 (`_reports/qa_v10b.md`). 지시서 `docs/PROTOTYPE_V10B.md`. **`itwasdv` 폴더는 그대로.**
- 넣은 것: `scripts/ui/road.gd`(가짜 3D 길, 순수 함수), 맵 3개(시골·주택가·고속도로, 도형·색), 진짜 속도 배수 글자(`Trip.speed_mult`), 화면 흐름 3배 고정, 속도 단계 0~3, 배달 모습 4단계(`Trip.phase`·`unload_left`), 돌발 2종·연속 배송 그림, 순위 글자에서 지역 이름 뺌. 숫자는 전부 `feel.gd` [초안]
- 트럭 그림: `art/style/truck_back_base.png`가 있으면 그 그림, 없으면 도형 (**지금은 파일이 없어 도형**. PNG만 읽고, 새로 넣으면 `--import` 한 번)
- 2026-11-17 저녁 (답 8): 길 커브(`ROAD_CURVE_*`), 지평선 100, 하늘 띠 520×100(커브만큼 ±20 밀림), 시골 길가 그림(`art/style`, 먼 것은 정수로 나눠 축소), 목표 그림(`art/style/target_rural*.png`, 게임에서 안 읽음 — **내보내기에서 빼야 함**)에 맞춘 길 폭·트럭 자리. **그림만 바뀐 뒤에는 `--import` 먼저.** 진짜 창 확인(`check_window.ps1`) 전부 통과 (최대화 되살리기 버그 고침)
- 안 한 것: 플레이 테스트, 로고 층, 작은 창 프레임 제한(코드에 없음, v10d·출시 전 필수), 배달할 집이 멀리서 다가오게(v10c 다음), 오래 켜두기. 다음은 v10c(마을 + 가게). 정할 것은 바깥 `QUESTIONS.md` Q36

**2026-11-17 v9c + v10a (사용자 답 6: 노선 옵션 4개·돌발 상황·노선 자동 / 화면 구조 1단계 = 창 틀) 끝:** 가지 `prototype-v10a`. 테스트 + 화면 없는 확인 18개 전부 통과, QA는 `_reports/qa_v10a.md`. 지시서 `docs/PROTOTYPE_V9C.md`, `docs/PROTOTYPE_V10A.md`. **`itwasdv` 폴더는 그대로.**
- v10a에서 넣은 것 (화면만): **띠 모드를 지움.** 작은 세로 창(180×270 캔버스 1배·2배, 오른쪽 아래, 끌어 옮김, 자리 저장) ↔ 가로 큰 화면(480×270 캔버스 정수배, 남는 곳 검정): 운전 화면 → [마을로 가기] → 마을(`village.gd`) → 지금 건물 화면 그대로. 그림은 전부 도형. **진짜 창으로 아직 한 번도 안 봄** (`check_window.ps1`은 쓰기만 함)
- v9c에서 넣은 것: 노선 옵션 4개(`long_fare`·`city_fare`·`chain`·`rest_pass`), 장거리 돌발 상황(`routes.long.incidents`, 시간만 늦어짐), 노선 스위치 자동(기본)/주택가/장거리 (`Trip.route_mode`·`best_route`·`route_income`), 순위표 라이벌 트럭 수, 저장 형식 15, json 0.25
- 넣은 숫자 (시뮬): 돌발 상황 각각 30%·120초/80초, 주택가 운임 1~7%, 장거리 운임 3~17%, 연속 배송 3.5~22%, 휴게소 패스 15~60%, 라이벌 1위 6,150만. 시뮬: 30일 +18 / +20, 시내 1위 가볍게 82%·9.3주 / 열심히 95%·6.1주, 2호차 7일·3호차 14일
- **다음: v10b 가짜 3D 운전 화면** (`docs/UI_RESTRUCTURE_PLAN.md`). **사용자 답 기다림 (바깥 `QUESTIONS.md` Q35):** 주택가 운임이 시트의 1/4, 장거리 트럭 7~13%, 돌발 상황 51%, 화면 이름 "시내 N위"·"동네" 등
지난 단계 — **2026-11-14 v9b (사용자 답 5: 장거리 새 규칙·방문 무게 3·명함 시간 기준·라이벌 오르락내리락·팀장 대사) 끝:** 가지 `prototype-v9b`. 테스트 243개 + 화면 없는 확인 17개 전부 통과, QA 통과 64 / 실패 3 (코드 실패 없음: 시뮬 목표 2개 못 맞춤 + 보고 글 1건 바로잡음, `_reports/qa_v9b.md`). 지시서 `docs/PROTOTYPE_V9B.md`. **`itwasdv` 폴더는 그대로.**
- 넣은 것: 장거리 = 건수는 시내와 같고 서는 곳 1/5·한 곳 상자 5개·정차 2배 (`Trip.stops`, 이벤트 `house` = 서는 곳 번호, 화면 `main.merge_stops`), 방문 뽑기 무게 3·3·1·1, 명함 = 켜 둔 시간 (`Visitor.on_time`, 24시간 4%), 라이벌 다 자란 뒤 매주 ±1~2% (`Company._wobble`, 저장 없음), "배송 N건" 퀘스트 11개 팀장 의뢰 대사
- 넣은 숫자 (json 0.24): 장거리 단가 ×3.6, 보조 트럭 3.5억·6억, 라이벌 3,470만~6,200만. 시뮬: 30일 +18 / +20, 시내 1위 가볍게 82%·9.6주 / 열심히 95%·6.9주, 2호차 7일·3호차 14일, 트럭 안 사는 유저 90일 안 1위 0%
- **화면·연출·그림 기준은 `docs/UI_PLAN.md`** (기획서 6장보다 우선). 띠 모드를 없애고 작은 세로 창 + 가로 큰 화면으로 바꾸는 계획은 `docs/UI_RESTRUCTURE_PLAN.md` (**계획만, 아직 안 만듦**)
- **사용자 답 기다림 (바깥 `QUESTIONS.md`):** Q33 화면 구조 바꾸기 전에 정할 것 13개, Q34 시뮬 결과 (트럭 안 사는 빌드, 3호차 3주, 9.6주, +25 뒤 장거리 쏠림)
지난 단계 — **2026-11-14 v9 (사용자 답 4: 주간 방문·사이드 스텝·라이벌 성장·숫자 다시) 끝:** 가지 `prototype-v9`. 화면 없는 확인 17개 전부 통과, QA는 `_reports/qa_v9.md`. 지시서 `docs/PROTOTYPE_V9.md`.
- v9에서 넣은 것: 주간 방문(`visitor.gd`가 전부 맡음: 한 주에 한 명, 예고 전화 → 오늘~일요일 중 고름, 명장·마술사 쿨타임 3~4주, 놓침 no_call/no_show, 명함 → 전화번호부·다시 부르기. 명장 요일 고르기·`day_picker`는 지움), 5번째 부품 사이드 스텝(상하차 속도, 능력치와 곱함), 라이벌이 창업 뒤 3주 자라다 멈춤(`Company.rival_sales`), 랩핑 5개(`rookie` = 튜토리얼 완료), 퀘스트 41개·업적 26개, 저장 형식 14(지금 퀘스트 id도 저장), json 0.23
- 넣은 숫자 (시뮬): 강화비 95,000, 보조 트럭 8,000만·1.9억, 업그레이드 효과 원래 세기(+10%/−30%/+5건) + 값 다시, 주간 보상 6시간치, 터보 4~26%, 라이벌 3,490만~6,240만·2.75%·3주
- 시뮬 (json 0.23): 30일 판정 가볍게 +18 / 열심히 +20. 창업 유저 90일 안 시내 1위 가볍게 80.4%·중앙 9.9주, 열심히 6.3주. 이벤트를 다 놓쳐도 같음. 첫 3시간 가장 긴 빈 구간 18·19분
- **사용자 답 기다림 (바깥 `QUESTIONS.md` Q31 조율자가 정한 것, Q32 시뮬 결과):** 쿨타임 뜻(명장 평균 7주에 한 번), 라이벌 성장 3주 뒤 멈춤, 배송 N건 퀘스트 11개 등
지난 단계 — **2026-11-14 v8a·v8b (물류센터 업그레이드·랩핑·통계·도감·업적, 설정) 끝:** 가지 `prototype-v8b`. 화면 없는 확인 16개 전부 통과, QA 통과 70 / 실패 0. 같은 날 v7-bal(69 / 0), v7b(63 / 0)도 끝. **기획서 16.9 "만드는 순서"의 코딩은 여기까지. 남은 것은 사용자 몫: 플레이 테스트, 진짜 창 확인, QUESTIONS Q26~Q30 답, 스팀 연동(앱 ID)·소리(음원)·그림.**
- v8a에서 넣은 것: 물류센터 업그레이드 3개 × Lv5 (`upgrade.gd`, 개인 기사일 때만 삼, 효과는 유지: 단가 +1%·싣기 −3%·적재 +0.4건씩), 랩핑 4개(`wrap.gd`, 튜닝숍 [랩핑] 칸, 구매 2 + 업적 보상 2), 통계 12개·잡옵 도감 25칸(`stats.gd`), 업적 20개(`achievement.gd`), 물류센터 [기록] 칸. 저장 형식 13, json 0.19
- v8b에서 넣은 것 (화면만): `scripts/ui/prefs.gd`, [설정] 세 묶음 (게임: 언어·숫자 표기·알림·급송 / 띠: 항상 위·투명도·크기·자리·모니터 / 큰 화면), [기본값으로]. **띠 설정은 진짜 창으로 아직 한 번도 안 봄** (`_reports/ui_v8b_u2.md` "눈으로 볼 것")
- 시뮬 (지금 json): 30일 판정 가볍게 +19 (목표 +18, 주간 보상 24시간 때문 → Q27-1), 열심히 +21 (목표 +20, 경계). 창업 유저 90일 안 시내 1위 80.2%
지난 단계 — **2026-11-14 v7b (장거리 노선 + 터보, 기업 계약) 끝:** 가지 `prototype-v7b`. 화면 없는 확인 14개 전부 통과, QA 통과 63 / 실패 0. 같은 날 v7-bal(QA 69 / 0)도 끝. **다음은 v8 (랩핑, 통계·도감, 업적, 설정, 물류센터 업그레이드. 스팀 연동은 계정이 필요해 사용자 몫).**
- v7b에서 넣은 것: 장거리 노선(대리점 + 그 트럭 +10, 트럭마다 [시내 / 장거리] 스위치, 다음 바퀴부터, 도로 ×5·단가 ×7·경험치 30), 터보(네 번째 세팅 부품, 장거리 속도는 장거리에서만), 기업 계약 3개(`contract.gd`: 평판 20만·170만·360만에 자동 체결, 맺을 때 매출의 5 / 7 / 10%, 순위 매출엔 안 넣음), 퀘스트 28개, 사무실 노선 스위치, 띠의 장거리 트럭(나갔다 돌아옴)·"장거리 배송 중" 줄, 장부 계약 줄. 저장 형식 12, json 0.17
- 넣은 숫자 (시뮬): 장거리 단가 ×7, 계약 평판 기준, 라이벌 2,300만~4,000만
- **사용자 답 기다림 (바깥 `QUESTIONS.md` Q26·Q27·Q28):** 주간 보상 시간, 보조 트럭 값, 오버부스트, 장거리 단가 ×7, 터보 장거리 속도 수치 등
지난 단계 — **2026-11-14 v7-bal (사용자 답 Q17~Q25 + 이벤트 확정) 끝:** 가지 `prototype-v7-bal`. 화면 없는 확인 13개 전부 통과, QA 통과 69 / 실패 0. **다음은 v7b(장거리 노선 + 터보, 기업 계약), 지시서 `docs/PROTOTYPE_V7B.md`.**
- v7-bal에서 넣은 것: 명장 보너스 3개(보험 없음), 특별 NPC 3명(`visitor.gd`: 보험사·마술사·중고 부품상, 21~28일마다 하루, 하루 한 명), 보험 = 보험사 날 [예] + 보험료(강화 비용 × 퍼짐 확률 × 10), 제휴 할인·복구 보험, 고급 스페어(+17) + [고급 스페어 쓰기], 쿠폰 없앰, 급송 5분·50건(전화 아이콘), 주간 6만 건 → 돈 + 경험치, 편지봉투 + NPC 대화 창, 상하차가 싣는 시간도, 상한 따로, 노선 틀(`routes`) + 시내(단가 ×1.2, 도로 ×0.4, 집 ×2 = 40곳, 도시 배경·회사 건물). 저장 형식 11, json 0.15
- 넣은 숫자: 강화 비용 65,000, 스페어 드랍 0.000006, 기름값 절감 7~45%, 적재량 3.5~21%, 정비비 감소 18~60%, 창업 3억, 보조 트럭 500만·800만, 라이벌 2,300만~3,600만
- **사용자 답 기다림 (바깥 `QUESTIONS.md` Q26 조율자가 정한 것, Q27 시뮬 결과):** 주간 보상 시간(24시간이면 가볍게 30일 +19), 보조 트럭 값, 시내 상하차 +25 뒤, 라이벌 80% vs 10~12주, 오버부스트, 정비비 비율
- 시뮬 30일 (창업 안 모음): 가볍게 +19 (목표 +18), 열심히 +20
지난 단계 — **2026-11-13 v7a (대리점 창업·보조 트럭·세금·타이어·순위표) 끝:** 가지 `prototype-v7a`. 화면 없는 확인 12개 전부 통과, QA 통과 58 / 실패 0. 같은 날 v6-bal(QA 42 / 0), v5b(55 / 1), v6b(74 / 1: 둘 다 지시서 약속 누락, 고쳐 닫음)도 끝. **다음은 v7b(장거리 노선 + 터보, 기업 계약)인데 규칙이 없어 사용자 답(QUESTIONS Q24)을 기다림. 그 전에 사용자 플레이 테스트와 밸런스 제안 허락이 먼저.**
- v7a에서 넣은 것: 대리점 창업(물류센터에서 5억, 두 번 눌러 확인), 보조 트럭 2대(500만 / 2,000만, 직원 몫 30%), 세금 3%, 타이어·휠(정비비 감소), 창고 Lv4, 대리점 사무실 건물·화면([트럭] [순위표] [장부]), 튜닝숍 트럭 탭, 띠의 보조 트럭, 구석 줄 "시내 N위", 1위 알림, 퀘스트 25개. 저장 형식 10. 시내는 이름과 경험치(15)만
- v6b에서 넣은 것: 대형·VIP, 급송 전화, 주간 배송 목표·쿠폰, 명장 방문일·보험·보너스 7개, "N번 시도 가능". 현지 시각은 화면이 `now_local`로 넘김 (확인 스크립트는 `main.now_local_override`)
- v5b에서 넣은 것: 능력치 5개(내 트럭만), 팁, 물류센터 [능력치] [창고·할 일] 두 칸
- 시뮬 30일 (지금 json, 창업 자금 50% 모음): 가볍게 +18, 열심히 +19~+20. 창업을 안 모으면 +20 / +21 (빠름) → 제안은 QUESTIONS Q21·Q25
- **폴더 주의:** 사용자가 `itwasdv` 폴더(`prototype-v6`)에서 플레이 테스트 중이라, 새 작업은 `itwasdv-merge` 폴더에서 합친다. 아래 "명령"의 경로 `...\itwasdv`를 `...\itwasdv-merge`로 바꾸면 새 버전이 돈다 (`override.cfg` 때문에 저장 폴더가 따로라 `itwasdv`의 진짜 저장은 안 건드림: `app_userdataitwasdv-merge`)
- 숫자 시트 = `docs/SHEET_SNAPSHOT.md` (Claude Docs 커넥터 대신. 바뀌면 사용자가 새 스냅샷을 줌)
- v6-bal에서 넣은 것: 시트 강화 확률표(실패는 늘 단계 유지), 기름값 20%, 돌리기 비용(스포츠 160만·레이싱 600만), 옵션 수치·이동 속도 가중치 10, 오버부스트 = 걸린 바퀴 내내 운전 속도 2배, 소수점 적재량은 바퀴마다 확률로, 레벨 곡선 1.33, 퀘스트 보상, 창고·야간팀 가격, 처음 켰을 때 말풍선. 저장 형식 6
- **허락 기다리는 제안** (바깥 폴더 `QUESTIONS.md` Q17·Q19·Q21·Q25, `_reports/v6bal_proposal.diff`, `_reports/v5b_proposal.diff`): 스페어 드랍 0.000006, 기름값 절감·적재량 수치 낮추기, 강화 비용 기본값 65,000, 주간 목표 60,000, 노하우·상하차 수치, 보험 추가 요금 배수 (Q21, `_reports/v6b_proposal.diff`), 창업 3억·3호차 800만·라이벌 600만~1,550만·정비비 감소 수치 (Q25, `_reports/v7a_proposal.diff`). json에 안 넣음
- 진행 기록은 바깥 폴더 `PROGRESS.md`, 담당 보고는 `_reports/`
- 남은 손 확인 (사용자): 플레이 테스트(v3~v6a, v6-bal, v5b, v6b, v7a 지시서 맨 아래), 띠 24시간 켜두기, 진짜 창 확인(`check_switch.ps1`, `check_desktop.ps1`, `shot_screens.gd`: 건물 빛남·이름표, 말풍선, 세팅 칸, 오버부스트 불꽃), 영어 화면, 알림 영역 아이콘 클릭
- 지금 코드가 기획서와 다른 곳: 장거리 노선·터보·기업 계약 없음(v7b) / 시내가 이름뿐(Q23) / 랩핑·통계·업적·설정·물류센터 업그레이드 없음(v8)

지난 기록:
- v0 끝 (플레이 테스트 "아니오" 1개, 결과는 `docs/IDEAS.md`)
- v1 (작은 화면 + 큰 화면): 창 담당 / 동네 담당 두 에이전트가 병렬로 만들고 `prototype-v1`에 합침. 화면 없는 확인 전부 통과.
  진짜 창 확인 2026-11-10: `check_switch.ps1` 전부 통과 (Windows 20/20, Godot 10750/10750, 220번 오가도 메모리 +2.2MB·GDI 0),
  `check_desktop.ps1` 44/44. 그때 전체 화면 맨 위 2줄 빈틈을 찾아 고침
- 오래 켜두기: 사용자가 2026-11-10에 2시간 넘게 켜 두고 화면 어두워짐·작업표시줄 깨짐 없음을 확인
  (v0 기록 1시간 44분: GDI·USER·핸들 그대로, 작업 메모리만 98~472MB 오르내림. 원인 모름 → 평소 쓸 때 지켜보기)
- v8a·v8b (2026-11-14): 계산 `v8a-core` C1~C4, 화면 `v8a-ui` U1~U2 + `v8b-ui` U1~U3. `core` 페인이 QA
- v7b (2026-11-14): 계산 `v7b-core` C1~C4, 화면 `v7b-ui` U1~U3. `core` 페인이 QA
- v7-bal (2026-11-14): 계산 `v7bal-core` C1~C4, 화면 `v7bal-ui` U1~U4. `core` 페인이 QA
- v7a (2026-11-13): 계산 `v7a-core` C1~C3, 화면 `v7a-ui` U1~U3. `core` 페인이 QA
- v6b (2026-11-13 오후): 계산 `v6b-core` C1~C3, 화면 `v6b-ui` U1~U2. `core` 페인이 QA
- v5b 기사 능력치 (2026-11-13 오후): 계산 `v5b-core` C1~C2, 화면 `v5b-ui` U1. `core` 페인이 QA
- v6-bal 답 반영 (2026-11-13 오후): 계산 `bal-core` B1~B2, 화면 `bal-ui` U1. `core` 페인이 QA
- v6a 건물 클릭 (2026-11-13): 화면만. `ui` 페인이 만들고 `core` 페인이 QA
- v5 기사 레벨·퀘스트·창고 (2026-11-13): 담당은 herdr 페인 `core`·`ui`, 보고는 `_reports/`. QA·밸런스도 페인이 역할을 바꿔 맡음
- v4 세팅 돌리기 (2026-11-13): 계산 `v4-core` C1~C2, 화면 `v4-ui` U1. 도중에 담당을 herdr 페인(`core`, `ui`)으로 바꿈
- v3 경제 뼈대 (2026-11-13): 계산 담당(`v3-core`) C1~C3, 화면 담당(`v3-ui`) U1~U2. 조율자는 코드를 안 고치고 분배·리뷰만
- v2 튜닝(큐브) 1~3단계 끝 (2026-11-12): 계산 담당(가지 `v2-core`) / 화면 담당(가지 `v2-ui`)이 병렬로 만들고 `prototype-v2`에 합침
