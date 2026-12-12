extends AutoworkTest

class Counter extends Node:
	var processed := 0

	func _process(_delta: float) -> void:
		processed += 1

func test_wait_frames_emits_wait_done():
	var sender := AutoworkInputSender.new()
	watch_signals(sender)
	sender.wait_frames(2)
	await wait_process_frames(10, "frames elapsed for wait_frames")
	assert_signal_emitted(sender, "wait_done", "wait_frames emitted wait_done")

func test_wait_seconds_emits_wait_done():
	var sender := AutoworkInputSender.new()
	watch_signals(sender)
	sender.wait(0.05)
	await wait_seconds(0.3, "time elapsed for wait")
	assert_signal_emitted(sender, "wait_done", "wait emitted wait_done")

func test_hold_for_presses_then_releases():
	var sender := AutoworkInputSender.new()
	watch_signals(sender)
	sender.hold_for("ui_accept", 0.05, 1.0)
	await wait_seconds(0.4, "hold completes")
	assert_signal_emitted(sender, "wait_done", "hold_for emitted wait_done")
	assert_false(Input.is_action_pressed("ui_accept"), "ui_accept is released after the hold")

func test_action_down_and_up():
	var sender := AutoworkInputSender.new()
	sender.action_down("ui_accept")
	await wait_process_frames(2, "input flushed")
	assert_true(Input.is_action_pressed("ui_accept"), "action_down presses ui_accept")
	sender.action_up("ui_accept")
	await wait_process_frames(2, "release flushed")
	assert_false(Input.is_action_pressed("ui_accept"), "action_up releases ui_accept")

func test_simulate_calls_process_per_step():
	var c: Counter = autofree(Counter.new())
	simulate(c, 5, 0.016, false, SIMULATE_PROCESS)
	assert_eq(c.processed, 5, "simulate invokes _process once per time step")
