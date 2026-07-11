## Minimal, dependency-free test base class. A test file extends this and adds
## methods named `test_*`; the runner discovers and runs each on a fresh instance.
## (We use this instead of the GUT addon so the project has zero external test
## dependencies — see docs/DECISIONS.md.)
class_name TestCase
extends RefCounted

var _failures: Array[String] = []
var _assertions: int = 0


func get_failures() -> Array[String]:
	return _failures


func get_assertion_count() -> int:
	return _assertions


func fail(msg: String) -> void:
	_failures.append(msg)


func assert_true(cond: bool, msg: String = "") -> void:
	_assertions += 1
	if not cond:
		fail("assert_true failed: %s" % msg)


func assert_false(cond: bool, msg: String = "") -> void:
	assert_true(not cond, msg)


func assert_eq(a: Variant, b: Variant, msg: String = "") -> void:
	_assertions += 1
	if a != b:
		fail("assert_eq failed: %s != %s   %s" % [str(a), str(b), msg])


func assert_ne(a: Variant, b: Variant, msg: String = "") -> void:
	_assertions += 1
	if a == b:
		fail("assert_ne failed: %s == %s   %s" % [str(a), str(b), msg])


func assert_gt(a: Variant, b: Variant, msg: String = "") -> void:
	_assertions += 1
	if not (a > b):
		fail("assert_gt failed: %s not > %s   %s" % [str(a), str(b), msg])
