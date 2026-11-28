## fmt.gd: 화면에 보여줄 숫자 글자. 말이 드는 것은 언어를 정해 놓고 본다 (번역 파일)
extends "res://tests/test_base.gd"

const Fmt = preload("res://scripts/ui/fmt.gd")


## 돈 표기 (v11 U58 달러, 사용자 결정 2026-11-27): 값은 원, 찍을 때 1,000원 = $1, 언어와 상관없이 같은 모양.
## $10 미만은 센트가 0이면 정수·아니면 소수 둘째 자리, $1000 미만 정수, 그 위 K·M·B·T 유효 숫자 3자리 (끝 0 뺌), 늘 버림, 음수 "−$"
const MONEY_CASES := [
	[0, "$0"], [500, "$0.50"], [999, "$0.99"], [1000, "$1"], [1990, "$1.99"], [9999, "$9.99"], [10000, "$10"], [12000, "$12"],
	[19999, "$19"], [350000, "$350"], [999999, "$999"], [1000000, "$1K"], [3200000, "$3.2K"], [13500000, "$13.5K"],
	[99999999, "$99.9K"], [123456789, "$123K"], [210000000, "$210K"], [340000000, "$340K"], [1340000000, "$1.34M"],
	[1200000000000, "$1.2B"], [2100000000000, "$2.1B"], [12345000000000000, "$12.3T"], [9000000000000000000, "$9,000T"],
	[-10000, "−$10"], [-12000, "−$12"], [-1500, "−$1.50"],
]


func test_money_ko() -> void:
	TranslationServer.set_locale("ko")
	for c in MONEY_CASES:
		check_eq(Fmt.money(c[0]), c[1], "ko %d" % c[0])


## en·ja (OS가 ko·en이 아니어도)도 ko와 같은 달러 글자
func test_money_en() -> void:
	TranslationServer.set_locale("ko")
	var ko: Array = MONEY_CASES.map(func(c): return Fmt.money(c[0]))
	for locale in ["en", "ja"]:
		TranslationServer.set_locale(locale)
		for c in MONEY_CASES:
			check_eq(Fmt.money(c[0]), c[1], "%s %d" % [locale, c[0]])
		check_eq(MONEY_CASES.map(func(c): return Fmt.money(c[0])), ko, "%s = ko" % locale)
	TranslationServer.set_locale("ko")


func test_num() -> void:
	check_eq(Fmt.num(8.0), "8", "8.0")
	check_eq(Fmt.num(94.5), "94.5", "94.5")
	check_eq(Fmt.num(0.5), "0.5", "0.5")


func test_percent() -> void:
	check_eq(Fmt.percent(0.9975), "99.75%", "0.9975")
	check_eq(Fmt.percent(0.945), "94.5%", "0.945")
	check_eq(Fmt.percent(0.8925), "89.25%", "0.8925")
	check_eq(Fmt.percent(0.1075), "10.75%", "0.1075 (1 - 0.8925)")
	check_eq(Fmt.percent(0.05), "5%", "0.05")
	check_eq(Fmt.percent(0.2), "20%", "0.2")
	check_eq(Fmt.percent(0.0), "0%", "0")
	check_eq(Fmt.percent(1.0), "100%", "1")


func test_wait_text() -> void:
	TranslationServer.set_locale("ko")
	check_eq(Fmt.wait_text(1.0), "약 1분 뒤 가능", "1초 → 1분")
	check_eq(Fmt.wait_text(61.0), "약 2분 뒤 가능", "61초 → 2분 (올림)")
	check_eq(Fmt.wait_text(3600.0), "약 1시간 0분 뒤 가능", "1시간")
	check_eq(Fmt.wait_text(5400.0), "약 1시간 30분 뒤 가능", "1시간 30분")
	check_eq(Fmt.wait_text(INF), "버는 돈이 없어서 모을 수 없음", "INF")


func test_away() -> void:
	TranslationServer.set_locale("ko")
	check_eq(Fmt.away(30.0), "1분 미만", "30초")
	check_eq(Fmt.away(900.0), "15분", "900초")
	check_eq(Fmt.away(10800.0), "3시간", "3시간")
	check_eq(Fmt.away(11700.0), "3시간 15분", "3시간 15분")
	check_eq(Fmt.away(-18000.0), "5시간", "음수(시계 거꾸로)도 길이만")


func test_duration() -> void:
	check_eq(Fmt.duration(65.0), "1:05", "65초")
	check_eq(Fmt.duration(3725.0), "1:02:05", "3725초")
