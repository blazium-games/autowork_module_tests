extends AutoworkTest

class Emitter extends Node:
	signal fired(value)
	signal never_emitted

	@export var exported_level: int = 1

	var level: int = 0

	func on_fired(value) -> void:
		level = value

	func get_level() -> int:
		return level

	func set_level(value: int) -> void:
		level = value

func test_signal_assertions():
	var e: Emitter = autofree(Emitter.new())
	watch_signals(e)
	e.fired.emit(7)
	assert_has_signal(e, "fired", "fired is declared on Emitter")
	assert_signal_emitted(e, "fired", "fired was emitted")
	assert_signal_emit_count(e, "fired", 1, "fired emitted once")
	assert_signal_emitted_with_parameters(e, "fired", [7], -1, "fired carried value 7")
	assert_signal_not_emitted(e, "never_emitted", "never_emitted was not emitted")
	assert_eq(get_signal_emit_count(e, "fired"), 1, "get_signal_emit_count reports one emission")
	assert_eq(get_signal_parameters(e, "fired"), [7], "get_signal_parameters returns the last payload")

func test_connection_assertions():
	var a: Emitter = autofree(Emitter.new())
	var b: Emitter = autofree(Emitter.new())
	a.fired.connect(b.on_fired)
	assert_connected(a, b, "fired", "on_fired", "a.fired is connected to b.on_fired")
	assert_not_connected(b, a, "fired", "", "b.fired has no connections to a")

func test_property_assertions():
	var e: Emitter = autofree(Emitter.new())
	assert_property(e, "level", 0, 5, "level defaults to 0 and accepts 5")
	assert_set_property(e, "level", 3, 3, "setting level to 3 reads back 3")
	assert_exports(e, "exported_level", TYPE_INT, "exported_level is an exported int")

func test_accessor_assertions():
	var e: Emitter = autofree(Emitter.new())
	assert_accessors(e, "level", 0, 9, "level accessors round-trip 9")

func test_identity_assertions():
	var a := Emitter.new()
	var same_ref := a
	var other := Emitter.new()
	assert_same(a, same_ref, "identical references are the same object")
	assert_not_same(a, other, "distinct objects are not the same")
	assert_not_freed(a, "a is still alive")
	other.free()
	assert_freed(other, "other was freed")
	a.free()

func test_orphan_baseline_detects_no_leak():
	note_orphan_baseline()
	var n := Node.new()
	n.free()
	assert_no_new_orphans("no orphan nodes leaked after freeing")
