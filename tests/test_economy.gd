## economy.gd: 강화 비용, 스페어 가격, 모으는 데 걸리는 시간
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")

var b: Balance = Balance.load_file()


## 지시서 C1 ⑥ → v11 C5: 강화 비용 = engine.cost[단계] (단계별 표), 정수
func test_enhance_cost_formula() -> void:
	for star in b.max_star:
		var cost = Economy.base_enhance_cost(b, star)
		check_eq(typeof(cost), TYPE_INT, "+%d 비용이 정수가 아님" % star)
		check_eq(cost, b.cost[star], "+%d 비용 = 표 값" % star)
	# 표 값 (v11 C5 메이플 안 P2): +0~+9 예전 값(95,000 × 1.5^단계)을 유효숫자 3자리로, 중반 약 1/3, +18 = 1.40억
	check_eq([Economy.base_enhance_cost(b, 0), Economy.base_enhance_cost(b, 1), Economy.base_enhance_cost(b, 5)], [95000, 119000, 409000], "+0·+1·+5 (v11 C28 ㉯, 예전 95,000·142,000·721,000)")
	check_eq([Economy.base_enhance_cost(b, 10), Economy.base_enhance_cost(b, 17)], [3830000, 31200000], "+10·+17 (예전 548만·9,360만)")
	check_eq([Economy.base_enhance_cost(b, 18), Economy.base_enhance_cost(b, 22), Economy.base_enhance_cost(b, 29)], [140000000, 342000000, 1630000000], "+18·+22·+29 (1.40억 × 1.25^단계, 유효숫자 3자리)")
	for star in [0, 10, 17, 18, 29]:
		note("+%d 강화 비용 %d원" % [star, Economy.base_enhance_cost(b, star)])


func test_spare_price() -> void:
	check_eq(Economy.spare_price(b), 5000000, "스페어 (고정 금액)")
	check_eq(typeof(Economy.spare_price(b)), TYPE_INT, "스페어 가격이 정수가 아님")


func test_seconds_to_afford() -> void:
	check_eq(Economy.seconds_to_afford(100, 100, 1000.0), 0.0, "딱 맞으면 0초")
	check_eq(Economy.seconds_to_afford(100, 500, 1000.0), 0.0, "돈이 많으면 0초")
	check_near(Economy.seconds_to_afford(1000, 500, 1000.0), 1800.0, 1e-9, "500원 모자람, 시간당 1000 → 30분")
	check(is_inf(Economy.seconds_to_afford(1000, 0, 0.0)), "수익 0이면 영원히(INF)")
