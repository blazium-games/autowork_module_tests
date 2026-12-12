extends RefCounted

# Target script used by the mocking suites. Doubles are generated from this file
# with double_script(), so every method here must stay side-effect free.

func process_data(a: int) -> int:
	return a * 2

func get_name() -> String:
	return "Original"

func call_me_maybe(_a, _b) -> void:
	pass
