extends AutoworkTest

## Doubles, stubs, and spies against data/mock_target.gd.
## double_resource(path) builds a mock script, stub(obj, method) configures
## return values, and spy(thing) wraps the real implementation while recording
## calls. spy() and create_double() hand back a script, so the helper below
## instantiates it when needed.

const TARGET := "res://data/mock_target.gd"


func _as_instance(value):
	if value is Script:
		return value.new()
	return value


func test_unstubbed_double_method_returns_null() -> void:
	var doubled = double_resource(TARGET).new()
	assert_null(doubled.process_data(3), "an unstubbed double should return null")


func test_stub_to_return_overrides_result() -> void:
	var doubled = double_resource(TARGET).new()
	stub(doubled, "process_data").to_return(99)
	assert_eq(doubled.process_data(3), 99, "stubbed return value should be used")


func test_stub_to_return_supports_strings() -> void:
	var doubled = double_resource(TARGET).new()
	stub(doubled, "get_name").to_return("Stubbed")
	assert_eq(doubled.get_name(), "Stubbed", "string return values should be stubbed")


func test_when_passed_selects_return_by_argument() -> void:
	var doubled = double_resource(TARGET).new()
	stub(doubled, "process_data").when_passed([5]).to_return(10)
	assert_eq(doubled.process_data(5), 10, "the matching argument should return the stub value")


func test_to_do_nothing_returns_null_and_records_call() -> void:
	var doubled = double_resource(TARGET).new()
	stub(doubled, "call_me_maybe").to_do_nothing()
	assert_null(doubled.call_me_maybe(1, 2), "to_do_nothing should return null")
	assert_called(doubled, "call_me_maybe", [1, 2], "the call should be recorded")


func test_spy_calls_real_implementation() -> void:
	var real = load(TARGET).new()
	var spied = _as_instance(spy(real))
	assert_eq(spied.process_data(4), 8, "a spy should run the real implementation")
	assert_called(spied, "process_data", [4], "the spy should record the call")


func test_spy_records_call_counts() -> void:
	var real = load(TARGET).new()
	var spied = _as_instance(spy(real))
	spied.get_name()
	spied.get_name()
	assert_called_count(spied, "get_name", 2, null, "two calls should be counted")
	assert_called_count(spied, "process_data", 0, null, "uncalled methods should have zero calls")


func test_create_double_from_instance_is_usable() -> void:
	var real = load(TARGET).new()
	var doubled = _as_instance(create_double(real))
	assert_not_null(doubled, "create_double should return a double for an instance")
	stub(doubled, "get_name").to_return("Via instance")
	assert_eq(doubled.get_name(), "Via instance", "instance doubles should accept stubs")
