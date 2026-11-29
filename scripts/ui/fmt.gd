## 화면에 보여줄 글자 만들기 (숫자에 쉼표 등). 말은 번역 파일(locale/strings.csv) 키로
extends RefCounted

const Feel = preload("res://scripts/ui/feel.gd")


## 번역 (static 함수라 Object.tr()를 못 써서)
static func _t(key: String) -> String:
	return String(TranslationServer.translate(key))


## 한국어 줄바꿈을 낱말 단위로: 띄어쓰기가 아닌 글자 사이마다 WORD JOINER(U+2060, 폭 0)를 넣음.
## Godot 4.6.3 글자 줄바꿈(ICU)은 한글 글자 사이도 끊어서 "[순/위]"처럼 낱말 중간이 접힘 (keep-all 설정이 없음)
static func keep_words(t: String) -> String:
	var out := PackedStringArray()
	for i in t.length():
		out.append(t[i])
		if i + 1 < t.length() and not t[i] in BREAKABLE and not t[i + 1] in BREAKABLE:
			out.append(WORD_JOINER)
	return "".join(out)


const WORD_JOINER := "\u2060"
const BREAKABLE := [" ", "\n"]   ## 이 글자 앞뒤는 그대로 끊을 수 있음


## 돈 글자 한 곳 (v11 U58 달러, 사용자 결정 2026-11-27 "돈은 원화 말고 달러로"): 계산·저장·json은 원 그대로, 찍을 때 1,000원 = $1.
## 언어와 상관없이 같은 모양. 늘 버림 (가진 돈보다 많아 보이지 않게). 번역 글에는 단위 없이 %s만 (원·₩ 안 붙임)
##   $10 미만: 센트가 0이면 정수 "$5", 아니면 소수 둘째 자리 "$0.50" / $1000 미만: 정수 "$10", "$350"
##   그 위: K·M·B·T 유효 숫자 3자리, 끝 0 뺌 "$3.2K", "$13.5K", "$210K", "$1.34M", "$2.1B" (T가 1000을 넘으면 "$1,234T")
##   음수: "−$10" (빼기 부호 U+2212). 더하기는 번역 글 "+%s" → "+$10"
const MONEY_UNITS := ["K", "M", "B", "T"]

static func money(v: int) -> String:
	if v < 0:
		return "−" + money(-v)
	if v < 10000:
		var cents := v / 10
		return "$%d" % (cents / 100) if cents % 100 == 0 else "$%d.%02d" % [cents / 100, cents % 100]
	var d := v / 1000   # 달러 (버림)
	if d < 1000:
		return "$%d" % d
	var i := 0
	while i < MONEY_UNITS.size() - 1 and d >= int(pow(1000.0, i + 2)):
		i += 1
	var unit := int(pow(1000.0, i + 1))
	var whole := d / unit
	if whole >= 1000:
		return "$" + _commas(whole) + MONEY_UNITS[i]
	var dec := 3 - str(whole).length()   # 유효 숫자 3자리 → 소수 2·1·0자리
	var frac := str(d / (unit / int(pow(10.0, dec))) % int(pow(10.0, dec))).pad_zeros(dec).rstrip("0") if dec > 0 else ""
	return "$%d%s%s" % [whole, "." + frac if frac != "" else "", MONEY_UNITS[i]]


## 건수·경험치처럼 단위를 안 붙이는 수: 12340 → "12,340" (돈은 money: "$12")
static func count(n: int) -> String:
	return _commas(n)


## 1234567 → "1,234,567"
static func _commas(n: int) -> String:
	var digits := str(n)
	var out := ""
	while digits.length() > 3:
		out = "," + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return digits + out


## 소수점 digits 자리까지(기본 둘째), 필요 없는 0은 뗌: 8.0 → "8", 94.5 → "94.5", 99.75 → "99.75"
## 적재량 건수는 한 자리: num(21.6, 1) → "21.6", num(20.0, 1) → "20"
static func num(v: float, digits := 2) -> String:
	var x := snappedf(v, pow(10.0, -digits))
	if is_equal_approx(x, roundf(x)):
		return "%d" % int(roundf(x))
	return String.num(x, digits)


## 0.9975 → "99.75%", 0.05 → "5%", 0.945 → "94.5%"
static func percent(p: float) -> String:
	return "%s%%" % num(p * 100.0)


## 모자란 돈을 모으는 데 걸리는 시간 → "약 N분 뒤 가능" (1시간 넘으면 "약 N시간 M분 뒤 가능")
static func wait_text(seconds: float) -> String:
	if is_inf(seconds):
		return _t("FMT_WAIT_NEVER")
	var minutes := maxi(1, ceili(seconds / 60.0))
	if minutes < 60:
		return _t("FMT_WAIT_MIN") % minutes
	return _t("FMT_WAIT_HOUR_MIN") % [minutes / 60, minutes % 60]


## 자리 비운 시간: 10800초 → "3시간", 11700초 → "3시간 15분", 900초 → "15분"
static func away(seconds: float) -> String:
	var minutes := int(floorf(absf(seconds) / 60.0))
	if minutes < 1:
		return _t("FMT_AWAY_UNDER_MIN")
	if minutes < 60:
		return _t("FMT_MIN") % minutes
	if minutes % 60 == 0:
		return _t("FMT_HOUR") % (minutes / 60)
	return _t("FMT_HOUR_MIN") % [minutes / 60, minutes % 60]


## 3725초 → "1:02:05", 65초 → "1:05"
static func duration(seconds: float) -> String:
	var total := int(floorf(maxf(seconds, 0.0)))
	var h := total / 3600
	var m := (total % 3600) / 60
	var s := total % 60
	if h > 0:
		return "%d:%02d:%02d" % [h, m, s]
	return "%d:%02d" % [m, s]


## v11 U26 장거리 의뢰 id (LongJob.offer·job_id) → 지역 이름 = 옆 화면 그 지역 마을 이름 (Feel.SIDE_LONG_JOBS → SIDE_VILLAGES 표지판 글. 모르는 id는 고속도로)
static func job_name(id: String) -> String:
	var r: String = Feel.SIDE_LONG_JOBS.get(id, "long")
	return _t(Feel.SIDE_VILLAGES[Feel.SIDE_ROUTE_VILLAGES[r]["villages"][0]][0])


## 다음 할 일 이름·설명 (번역 키 QUEST_<ID 대문자>, QUEST_<ID 대문자>_DESC. id는 balance.json quests)
static func quest_name(id: String) -> String:
	return _t("QUEST_" + id.to_upper())


static func quest_desc(id: String) -> String:
	return _t("QUEST_" + id.to_upper() + "_DESC")


## 명장 보너스 이름과 효과 (번역 키 MASTER_BONUS_<ID>, 수치는 balance의 master_bonuses).
## 배수(_mult)는 "1.5", 나머지(할인·감소·확률)는 "20%"
static func master_bonus(bonuses: Dictionary, id: String) -> String:
	var v: float = bonuses.get(id, 0.0)
	return _t("MASTER_BONUS_" + id.to_upper()) % (num(v) if id.ends_with("_mult") else percent(v))


## v11 U56 명장 보너스 줄들 (ids = Visitor.master_bonuses_on: 명장 날 셋 다, json 순서) → "· 강화 비용 20% 할인\n· 성공 확률 ×1.2\n· 10% 확률로 한 단계 더"
## inline이면 한 줄 "강화 비용 20% 할인 · 성공 확률 ×1.2 · 10% 확률로 한 단계 더" (정비소 판: 네 줄이면 960×540에서 비용 줄이 스크롤 아래로 밀림, rec56)
static func master_lines(bonuses: Dictionary, ids: Array, inline := false) -> String:
	var lines := PackedStringArray()
	for id: String in ids:
		lines.append(master_bonus(bonuses, id) if inline else "· " + master_bonus(bonuses, id))
	return (" · " if inline else "\n").join(lines)


## 요일 이름 (0 = 월 … 6 = 일). short면 한 글자 ("월" / "Mon")
static func day_name(day: int, short := false) -> String:
	return _t(("DAY_SHORT_%d" if short else "DAY_%d") % day)


## v11 U67 엔진 구간 덤 글 (Tier.perks / 닿은 구간 합 { 칸: 값 }): "적재 +1건 · 수익 +5%" (값이 0인 칸은 뺌, 칸 차례 = 아래 차례)
static func tier_perks(perks: Dictionary) -> String:
	var out := PackedStringArray()
	for key: String in ["cargo", "income", "enhance_cut", "overboost", "long_job"]:
		var v: float = float(perks.get(key, 0.0))
		if v == 0.0:
			continue
		match key:
			"cargo": out.append(TranslationServer.translate("TIER_PERK_CARGO") % roundi(v))
			"income": out.append(TranslationServer.translate("TIER_PERK_INCOME") % percent(v))
			"enhance_cut": out.append(TranslationServer.translate("TIER_PERK_ENHANCE_CUT") % percent(v))
			"overboost": out.append(TranslationServer.translate("TIER_PERK_OVERBOOST") % percent(v))
			"long_job": out.append(TranslationServer.translate("TIER_PERK_LONG_JOB"))
	return " · ".join(out)
