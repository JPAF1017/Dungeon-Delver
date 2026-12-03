class_name TestRunner
extends Node

const DeckValidationScript: GDScript = preload("res://tests/DeckValidation.gd")
const RoomValidationScript: GDScript = preload("res://tests/RoomValidation.gd")
const HealthValidationScript: GDScript = preload("res://tests/HealthValidation.gd")
const WeaponDegradationValidationScript: GDScript = preload("res://tests/WeaponDegradationValidation.gd")
const PotionLimiterValidationScript: GDScript = preload("res://tests/PotionLimiterValidation.gd")
const CombatResolverValidationScript: GDScript = preload("res://tests/CombatResolverValidation.gd")
const ScoringValidationScript: GDScript = preload("res://tests/ScoringValidation.gd")

var _current_suite: String = ""
var _suite_passed: int = 0
var _suite_failed: int = 0
var _total_passed: int = 0
var _total_failed: int = 0
var _failures: PackedStringArray = []


func _ready() -> void:
	run_all_suites()
	if DisplayServer.get_name() == "headless":
		get_tree().quit(0 if _total_failed == 0 else 1)


func run_all_suites() -> void:
	_total_passed = 0
	_total_failed = 0
	_failures.clear()

	var suites: Array[RefCounted] = [
		DeckValidationScript.new(),
		RoomValidationScript.new(),
		HealthValidationScript.new(),
		WeaponDegradationValidationScript.new(),
		PotionLimiterValidationScript.new(),
		CombatResolverValidationScript.new(),
		ScoringValidationScript.new(),
	]

	for suite: RefCounted in suites:
		suite.call("run", self)
		_finish_suite()

	print("========================================")
	if _total_failed == 0:
		print("[TestRunner] ALL SUITES PASSED (%d assertions)." % _total_passed)
	else:
		print("[TestRunner] FAILED: %d passed, %d failed." % [_total_passed, _total_failed])
		for failure: String in _failures:
			push_error(failure)


func begin_suite(suite_name: String) -> void:
	_current_suite = suite_name
	_suite_passed = 0
	_suite_failed = 0


func check(condition: bool, message: String) -> void:
	if condition:
		_suite_passed += 1
		_total_passed += 1
		return

	_suite_failed += 1
	_total_failed += 1
	_failures.append("[%s] FAIL: %s" % [_current_suite, message])


func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	if actual == expected:
		_suite_passed += 1
		_total_passed += 1
		return

	_suite_failed += 1
	_total_failed += 1
	_failures.append(
		"[%s] FAIL: %s (expected %s, got %s)" % [_current_suite, message, str(expected), str(actual)]
	)


func _finish_suite() -> void:
	if _current_suite.is_empty():
		return

	var verdict: String = "PASS" if _suite_failed == 0 else "FAIL"
	print("[%s] %s (%d passed, %d failed)" % [_current_suite, verdict, _suite_passed, _suite_failed])
	_current_suite = ""