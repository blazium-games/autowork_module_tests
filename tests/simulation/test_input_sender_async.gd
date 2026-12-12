extends AutoworkTest

## AutoworkInputSender timing helpers and simulate() modes. wait(seconds) and
## hold_for(...) return the timer's timeout signal, while wait_frames(...)
## emits wait_done; each test awaits the signal that the method actually returns.

class Counter extends Node:
	var frames := 0

	func _process(_delta: float) -> void:
		frames += 1


func test_wait_seconds_resolves_before_timeout() -> void:
	var sender := AutoworkInputSender.new()
	var completed = await wait_for_signal(sender.wait(0.05), 0.5, "wait(0.05) should resolve")
	assert_true(bool(completed), "wait should resolve within the window")


func test_wait_process_frames_resolves() -> void:
	var counter := Counter.new()
	add_child_autofree(counter)
	await wait_process_frames(3, "three process frames should elapse")
	# The node joins the tree mid-frame, so it can miss the first of the three frames.
	assert_gte(counter.frames, 2, "the node should have processed at least two frames")


func test_hold_for_releases_the_action() -> void:
	var sender := AutoworkInputSender.new()
	var completed = await wait_for_signal(sender.hold_for("ui_accept", 0.05, 1.0), 1.0, "hold_for should resolve")
	assert_true(bool(completed), "hold_for should resolve within the window")
	# The release is applied on a later frame than the timer timeout.
	await wait_process_frames(2, "let the release apply")
	assert_false(Input.is_action_pressed("ui_accept"), "ui_accept should be released after hold_for")


func test_action_down_and_up_toggle_pressed_state() -> void:
	var sender := AutoworkInputSender.new()
	sender.action_down("ui_accept")
	# Input events are applied on a frame, so give the press a frame to land.
	await wait_process_frames(1, "let the press apply")
	assert_true(Input.is_action_pressed("ui_accept"), "action_down should press the action")
	sender.action_up("ui_accept")
	await wait_process_frames(2, "let the release apply")
	assert_false(Input.is_action_pressed("ui_accept"), "action_up should release the action")


func test_simulate_calls_process_the_requested_number_of_times() -> void:
	var counter := Counter.new()
	add_child_autofree(counter)
	simulate(counter, 5, 0.016, false, SIMULATE_PROCESS)
	assert_eq(counter.frames, 5, "simulate should call _process once per requested frame")
