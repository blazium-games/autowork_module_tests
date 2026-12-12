extends AutoworkTest

## AutoworkConfig: options written with write_options must load back unchanged.
## write_options and load_options return void; success is checked by reading
## the file and the loaded values.

const CONFIG_PATH := "user://autowork_module_tests_config.json"


func _remove_config() -> void:
	if FileAccess.file_exists(CONFIG_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CONFIG_PATH))


func test_options_round_trip_through_json() -> void:
	_remove_config()
	var config := AutoworkConfig.new()
	config.set_options({
		"dirs": ["res://tests"],
		"prefix": "test_",
		"suffix": ".gd",
		"include_subdirs": true,
		"inner_class": "Inner",
		"unit_test_name": "test_one",
		"hide_orphans": true,
	})
	config.write_options(CONFIG_PATH)
	assert_file_exists(CONFIG_PATH, "write_options should create the config file")

	var loaded := AutoworkConfig.new()
	loaded.load_options(CONFIG_PATH)
	var options: Dictionary = loaded.get_options()
	assert_eq(str(options.get("prefix", "")), "test_", "prefix should round-trip")
	assert_eq(str(options.get("suffix", "")), ".gd", "suffix should round-trip")
	assert_eq(str(options.get("inner_class", "")), "Inner", "inner_class should round-trip")
	assert_eq(str(options.get("unit_test_name", "")), "test_one", "unit_test_name should round-trip")
	assert_true(bool(options.get("include_subdirs", false)), "include_subdirs should round-trip as true")
	assert_true(bool(options.get("hide_orphans", false)), "hide_orphans should round-trip as true")
	_remove_config()


func test_default_options_have_expected_keys() -> void:
	var config := AutoworkConfig.new()
	var options: Dictionary = config.get_options()
	for key in ["dirs", "prefix", "suffix", "include_subdirs", "hide_orphans"]:
		assert_true(options.has(key), "default options should include " + key)
