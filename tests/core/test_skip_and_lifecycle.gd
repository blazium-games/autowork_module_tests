extends AutoworkTest

var _before_each_ran := false

func _before_each():
	_before_each_ran = true

func test_before_each_runs_before_every_test():
	assert_true(_before_each_ran, "_before_each ran before this test")

func test_skip_if_false_does_not_skip():
	assert_false(skip_if(false, "should not skip"), "skip_if(false) returns false")
	assert_false(is_skipped(), "test is not marked skipped")

func test_mark_and_clear_skipped():
	mark_skipped()
	assert_true(is_skipped(), "mark_skipped marks the current test")
	clear_skipped()
	assert_false(is_skipped(), "clear_skipped resets the skipped flag")

func test_engine_version_skip_checks():
	# Any running engine is at least 0.0.0 and older than 999.0.0, so these hold
	# regardless of the version under test.
	assert_false(skip_if_engine_version_lt("0.0.0"), "running engine is not older than 0.0.0")
	assert_true(skip_if_engine_version_lt("999.0.0"), "running engine is older than 999.0.0")
	assert_true(skip_if_engine_version_ne("0.0.0"), "running engine is not version 0.0.0")
	# The checks above mark this test skipped; clear it so the run reports a pass.
	clear_skipped()

func test_pending_is_counted_not_failed():
	pending("placeholder that documents an intentional pending case")
