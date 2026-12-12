extends AutoworkTest

const TARGET := "res://data/mock_target.gd"

func test_stub_replaces_return_value():
	var inst = double_script(TARGET).new()
	stub(inst, "process_data").to_return(99)
	assert_eq(inst.process_data(3), 99, "stubbed return value replaces the implementation")

func test_stub_to_return_string():
	var inst = double_script(TARGET).new()
	stub(inst, "get_name").to_return("StubbedName")
	assert_eq(inst.get_name(), "StubbedName", "stubbed string return is used")

func test_call_real_delegates_to_original():
	var inst = double_script(TARGET, true).new()
	assert_eq(inst.get_name(), "Original", "call_real delegates to the original implementation")
	assert_eq(inst.process_data(4), 8, "call_real keeps original arithmetic")

func test_unstubbed_double_without_call_real_returns_null():
	var inst = double_script(TARGET).new()
	assert_null(inst.get_name(), "a double without call_real and without a stub returns null")

func test_when_passed_selects_by_argument():
	var inst = double_script(TARGET, true).new()
	stub(inst, "process_data").when_passed([5]).to_return(10)
	assert_eq(inst.process_data(5), 10, "matching arguments use the stubbed value")
	assert_eq(inst.process_data(2), 4, "non-matching arguments fall through to the real method")

func test_to_do_nothing_suppresses_real_call():
	var inst = double_script(TARGET, true).new()
	stub(inst, "process_data").to_do_nothing()
	assert_null(inst.process_data(4), "to_do_nothing returns null without calling the original")

func test_create_double_returns_instance():
	var d = create_double(TARGET)
	assert_not_null(d, "create_double returns a doubled script instance")

func test_spy_records_calls_on_double():
	var inst = double_script(TARGET).new()
	inst.call_me_maybe(1, "x")
	assert_called(inst, "call_me_maybe", [1, "x"], "call_me_maybe recorded its arguments")
	assert_called_count(inst, "call_me_maybe", 1, [1, "x"], "call_me_maybe recorded exactly one call")
	assert_not_called(inst, "get_name", [], "unused method was not recorded")
	assert_eq(get_call_count(inst, "call_me_maybe", [1, "x"]), 1, "get_call_count reports one matching call")
