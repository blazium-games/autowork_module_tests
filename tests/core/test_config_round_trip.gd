extends AutoworkTest

const CONFIG_PATH := "user://autowork_module_tests_config.json"

func test_config_write_and_load_round_trip():
	var cfg := AutoworkConfig.new()
	cfg.set_options({"prefix": "check_", "suffix": ".gd"})
	var write_err: Error = cfg.write_options(CONFIG_PATH)
	assert_eq(write_err, OK, "write_options writes the config file")

	var loaded := AutoworkConfig.new()
	var load_err: Error = loaded.load_options(CONFIG_PATH)
	assert_eq(load_err, OK, "load_options reads the config file back")
	assert_eq(loaded.get_options().get("prefix", ""), "check_", "prefix survives the round trip")
	assert_eq(loaded.get_options().get("suffix", ""), ".gd", "suffix survives the round trip")

	DirAccess.remove_absolute(CONFIG_PATH)

func test_config_exposes_default_keys():
	var cfg := AutoworkConfig.new()
	var options: Dictionary = cfg.get_options()
	assert_true(options.has("junit_xml_file"), "junit_xml_file default key is present")
	assert_true(options.has("double_strategy"), "double_strategy default key is present")
