extends AutoworkTest

## Signal, connection, property, and orphan assertions. autofree() returns
## void in this API, so objects are created first and then registered.

class Emitter extends Node:
	signal fired(value)
	signal never_emitted
	@export var exported_level: int = 1
	var level: int = 0

	func on_fired(_value) -> void:
		pass

	func get_level() -> int:
		return level

	func set_level(value: int) -> void:
		level = value


func test_signal_emission_assertions() -> void:
	var emitter := Emitter.new()
	autofree(emitter)
	watch_signals(emitter)
	emitter.fired.emit(7)
	assert_signal_emitted(emitter, "fired", "fired should be emitted")
	assert_signal_emit_count(emitter, "fired", 1, "fired should be emitted exactly once")
	assert_signal_emitted_with_parameters(emitter, "fired", [7], 0, "the first emission should carry 7")
	assert_signal_not_emitted(emitter, "never_emitted", "never_emitted should not be emitted")


func test_connection_assertions() -> void:
	var source := Emitter.new()
	var target := Emitter.new()
	autofree(source)
	autofree(target)
	source.fired.connect(target.on_fired)
	assert_connected(source, target, "fired", "on_fired")
	assert_not_connected(target, source, "fired")


func test_property_assertions() -> void:
	var emitter := Emitter.new()
	autofree(emitter)
	assert_property(emitter, "level", 0, 5)
	assert_exports(emitter, "exported_level", TYPE_INT)


func test_accessor_assertions() -> void:
	# assert_property leaves the value set, so accessors get a fresh object whose
	# default is still in place.
	var emitter := Emitter.new()
	autofree(emitter)
	assert_accessors(emitter, "level", 0, 9)


func test_identity_assertions() -> void:
	var emitter := Emitter.new()
	autofree(emitter)
	assert_not_null(emitter, "the emitter should exist")
	assert_not_freed(emitter)


func test_orphan_baseline_detects_no_new_orphans() -> void:
	note_orphan_baseline()
	var node := Node.new()
	node.free()
	assert_no_new_orphans()
