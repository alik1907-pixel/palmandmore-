extends SceneTree
## Runs tests/test_*.gd. Exit code 0 = all green. Prints one line per test.
## Optional user arg: substring filter on "file::test" (e.g. -- test_sim).
class ErrorCounter extends Logger:
	var count := 0
	var last := ""
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		count += 1
		last = "%s (%s:%d)" % [rationale if rationale != "" else code, file, line]
	func _log_message(message: String, error: bool) -> void:
		pass

func _init() -> void:
	var errs := ErrorCounter.new()
	OS.add_logger(errs)          # a script error inside a test must fail it, not silently pass
	var args := OS.get_cmdline_user_args()
	var only := String(args[0]) if args.size() > 0 else ""
	var total := 0
	var failed := 0
	var d := DirAccess.open("res://tests")
	var files := d.get_files()
	files.sort()
	for f in files:
		if not (f.begins_with("test_") and f.ends_with(".gd")) or f == "test_case.gd":
			continue
		var script: GDScript = load("res://tests/" + f)
		for m in script.get_script_method_list():
			var name: String = m.name
			if not name.begins_with("test_") or (only != "" and not ("%s::%s" % [f, name]).contains(only)):
				continue
			var inst = script.new()
			var t0 := Time.get_ticks_msec()
			var e0 := errs.count
			inst.call(name)
			total += 1
			if errs.count > e0:
				inst.failures.append("engine/script error: " + errs.last)
			var ok: bool = inst.failures.is_empty()
			if not ok:
				failed += 1
			print("%s %s::%s (%d ms)" % ["PASS" if ok else "FAIL", f, name, Time.get_ticks_msec() - t0])
			for msg in inst.failures:
				print("      ", msg)
	print("TESTS: %d passed, %d failed" % [total - failed, failed])
	quit(1 if failed > 0 else 0)
