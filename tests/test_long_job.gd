## v11 C15 장거리 의뢰 (long_job.gd)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const LongJob = preload("res://scripts/core/long_job.gd")

var b: Balance = Balance.load_file()


func _errors_of(change: Callable) -> PackedStringArray:
	var d := real_balance_dict()
	change.call(d)
	return Balance.from_dict(d).errors


## json long_job 숫자 [초안] 읽기
func test_numbers() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.long_every_min_hours, b.long_every_max_hours, b.long_ring_seconds, b.long_hours, b.long_income_mult],
			[6.0, 10.0, 600.0, 4.0, 2.0], "전화 6~10시간마다, 10분 울림, 4시간, 수익 2배 [초안]")


## 틀린 숫자는 시작할 때 막힘
func test_validation() -> void:
	for c: Array in [[func(d): d["long_job"]["every_hours"] = [10, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [6], "long_job.every_hours"],
			[func(d): d["long_job"]["every_hours"] = [0, 6], "long_job.every_hours"],
			[func(d): d["long_job"]["ring_minutes"] = 0, "long_job.ring_minutes"],
			[func(d): d["long_job"]["hours"] = -1, "long_job.hours"],
			[func(d): d["long_job"]["income_mult"] = 0.5, "long_job.income_mult"],
			[func(d): d.erase("long_job"), "\"long_job\" 묶음이 없음"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])
