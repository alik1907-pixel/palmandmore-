extends Node
## Root: owns the themed background and swaps screens (home ↔ game).
## CLI (QA/video/store shots):
##   -- autoplay <level> <skill> <seed> <levels>     bot plays from <level>
##   -- shot <home|skins|themes|settings|daily>       opens a screen for capture
##   -- style <kagit|gece|pastel>                     temporary theme override

const GameScreenScript := preload("res://src/game/game_screen.gd")
const HomeScreenScript := preload("res://src/app/home_screen.gd")

var style: ArtStyle
var bg_mat: ShaderMaterial
var screen: Node = null
var attempts := {}
var cli := {}
var fade: ColorRect
var bg_rect: ColorRect
var view_h := 1280.0          # visible height in layout units (720 wide); > 1280 on tall phones
var safe_top := 0.0           # status bar / camera cutout inset in layout units
var _fade_tw: Tween

func _ready() -> void:
	_parse_cli()
	if cli.has("demo"):
		_demo_profile()
	I18n.detect(String(cli.get("lang", Profile.data.settings.get("lang", ""))))
	apply_text_scale()
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var rect := ColorRect.new()
	bg_rect = rect
	rect.size = Vector2(720, 1280)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_mat = ShaderMaterial.new()
	bg_mat.shader = preload("res://src/art/bg.gdshader")
	rect.material = bg_mat
	layer.add_child(rect)
	apply_style()
	var top := CanvasLayer.new()
	top.layer = 50
	add_child(top)
	fade = ColorRect.new()
	fade.size = Vector2(720, 1280)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.color = Color(0, 0, 0, 0)
	top.add_child(fade)
	get_viewport().size_changed.connect(_layout)
	_layout()
	Music.enabled = Profile.setting("music")
	if cli.has("soak"):
		_soak_monitor()
	if cli.has("autoplay"):
		var a: Array = cli.autoplay
		var auto := {"skill": float(a[1]), "seed": int(a[2]), "count": int(a[3])}
		if cli.has("ghost"):
			_make_ghost(int(a[0]), int(cli.ghost))
			auto.ghost = true
		open_level(int(a[0]), auto)
	elif cli.has("selftest"):
		open_home()
		_selftest()
	elif cli.has("fuzz"):
		open_home()
		_fuzz(float(cli.fuzz[0]), int(cli.fuzz[1]))
	elif cli.has("shot"):
		open_home(String(cli.shot))
	elif is_first_launch():
		open_level(1)              # FTUE: the first touch is gameplay, not a menu
	else:
		open_home()

## Fits background/veil to the real screen (20:9 phones are taller than 1280)
## and measures the notch/status-bar inset the HUDs keep clear of.
func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	view_h = maxf(vs.y, 1280.0)
	bg_rect.size = Vector2(720.0, view_h)
	fade.size = Vector2(720.0, view_h)
	bg_mat.set_shader_parameter("size", Vector2(720.0, view_h))
	safe_top = 0.0
	if OS.has_feature("mobile"):
		var win := DisplayServer.window_get_size()
		var safe := DisplayServer.get_display_safe_area()
		if win.x > 0:
			safe_top = clampf(float(safe.position.y) * 720.0 / float(win.x), 0.0, 140.0)
	if cli.has("safetop"):
		safe_top = float(cli.safetop)
	if screen != null:
		screen.queue_redraw()

## In-memory only: a bot run stored as the "best run" ghost for <level>.
func _make_ghost(level: int, seed_v: int) -> void:
	Profile.persist = false
	seed(seed_v)
	var sim := BalloonSim.new(LevelBuilder.load_level(level))
	var bot := BalloonPlanner.new(1.0, seed_v)
	while sim.state == "play" and sim.frame < 4000:
		sim.step(bot.decide(sim))
	Profile.save_ghost("L%d" % level, sim.inputs)

## Nothing played yet → straight into level 1.
func is_first_launch() -> bool:
	return int(Profile.data.get("unlocked", 1)) <= 1 and (Profile.data.get("stars", {}) as Dictionary).is_empty()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:      # Android back button
		if screen != null and screen.has_method("go_back"):
			var handled = screen.go_back()
			if handled == false:
				quit_clean()
		else:
			quit_clean()

## Frees audio-playing nodes and gives the audio server a moment before quitting
## (avoids dangling playbacks at exit).
func quit_clean() -> void:
	Analytics.flush()
	if screen != null:
		screen.queue_free()
		screen = null
	Music.queue_free()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()

func _parse_cli() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		match a[i]:
			"autoplay":
				cli.autoplay = [a[i + 1], a[i + 2], a[i + 3], a[i + 4]]
				i += 4
			"shot":
				cli.shot = a[i + 1]
				i += 1
			"style":
				cli.style = a[i + 1]
				i += 1
			"demo":
				cli.demo = true
			"selftest":
				cli.selftest = true
			"fuzz":
				cli.fuzz = [a[i + 1], a[i + 2]]
				i += 2
			"soak":
				cli.soak = true
			"ghost":                        # QA/video: race a bot-made "best run" (seed)
				cli.ghost = int(a[i + 1])
				i += 1
			"safetop":                      # QA: simulate a notch inset
				cli.safetop = a[i + 1]
				i += 1
			"textscale":
				cli.textscale = a[i + 1]
				i += 1
			"unlock":
				cli.unlock = int(a[i + 1])
				i += 1
			"coins":
				cli.coins = int(a[i + 1])
				i += 1
			"lang":
				cli.lang = a[i + 1]
				i += 1
		i += 1

func apply_text_scale() -> void:
	var idx := clampi(int(Profile.data.settings.get("text_scale", 0)), 0, UI.SCALES.size() - 1)
	if cli.has("textscale"):
		idx = clampi(int(cli.textscale), 0, UI.SCALES.size() - 1)
	UI.scale = UI.SCALES[idx]

func apply_style() -> void:
	style = ArtStyle.make(String(cli.get("style", Profile.data.style)))
	style.apply_background(bg_mat)

func set_scroll(y: float) -> void:
	bg_mat.set_shader_parameter("scroll", y)

func _swap(next: Node) -> void:
	if screen != null:
		screen.queue_free()
	screen = next
	add_child(next)
	# soft cut: the new screen fades in from a dark veil
	if fade != null and not cli.has("autoplay") and not cli.has("shot"):
		if _fade_tw != null:
			_fade_tw.kill()
		fade.color = Color(0, 0, 0, 0.6)
		_fade_tw = create_tween()
		_fade_tw.tween_property(fade, "color:a", 0.0, 0.22)

func open_home(panel := "") -> void:
	var h = HomeScreenScript.new()
	h.main = self
	h.open_panel = "" if panel == "home" else panel
	if panel.begins_with("skins") and panel.length() > 5:     # "skins2" → shop page 2 (store shots)
		h.open_panel = "skins"
		h.skins_page = int(panel.substr(5)) - 1
	Music.set_mood(0.0, 0.0, false)
	_swap(h)

func open_level(n: int, auto := {}) -> void:
	n = clampi(n, 1, LevelBuilder.level_count())     # never open a missing level
	var g = GameScreenScript.new()
	g.main = self
	g.mode = "level"
	g.level_num = n
	g.level = LevelBuilder.load_level(n)
	g.auto = auto
	attempts[n] = int(attempts.get(n, 0)) + 1
	g.attempt = attempts[n]
	_swap(g)

func open_daily(auto := {}) -> void:
	var g = GameScreenScript.new()
	g.main = self
	g.mode = "daily"
	g.level_num = Daily.number_for(Profile.today())
	g.level = Daily.level_for(Profile.today())
	g.auto = auto
	_swap(g)

func next_level_after(n: int) -> int:
	return mini(n + 1, LevelBuilder.level_count())

## Store-screenshot state: mid-game progress, kept in memory only (never saved).
func _demo_profile() -> void:
	var d: Dictionary = Profile.data
	d.unlocked = int(cli.get("unlock", 10))
	for i in range(1, int(d.unlocked)):
		d.stars[str(i)] = 3 if i % 3 != 0 else 2
	d.streak = 5
	d.best_streak = 5
	d.last_daily = Profile.today() - 1
	d.owned_skins = ["classic", "stripes", "dots", "melon", "stars", "ghost"]
	d.skin = "stripes"
	d.owned_styles = ["kagit", "gece"]
	d.coins = int(cli.get("coins", 740))

# ------------------------------------------------------------------ QA
## Taps the centre of a button the current screen drew last frame (by id), so the
## walk survives layout changes. Missing ids are reported as failed steps.
func _tap_id(id: String, hold_s := 0.08) -> void:
	await get_tree().process_frame
	for b in screen.get("buttons"):
		if b.id == id:
			await _tap((b.rect as Rect2).get_center() + _screen_offset(), hold_s)
			return
	print("SELFTEST missing button: ", id)

func _screen_offset() -> Vector2:
	return (screen as Node2D).position if screen is Node2D else Vector2.ZERO

func _tap(p: Vector2, hold_s := 0.08) -> void:
	var d := InputEventScreenTouch.new()
	d.position = p
	d.pressed = true
	get_viewport().push_input(d, true)
	await get_tree().create_timer(hold_s).timeout
	var u := InputEventScreenTouch.new()
	u.position = p
	u.pressed = false
	get_viewport().push_input(u, true)
	await get_tree().create_timer(0.25).timeout

## End-to-end UI walk with synthetic touches. Prints SELFTEST lines; any
## SCRIPT ERROR in the log fails it. Never saves the real profile.
func _selftest() -> void:
	Profile.persist = false
	var steps: Array[String] = []
	await get_tree().create_timer(0.5).timeout
	print("SELFTEST start screen=", screen.get_script().resource_path)
	if screen.get("open_panel") == "gift":           # daily calendar greets first
		await _tap_id("claim_gift")
		steps.append("gift_claimed:%s" % (not Profile.gift_available()))
		notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		await get_tree().create_timer(0.2).timeout
	await _tap_id("play")                          # PLAY → level 1
	print("SELFTEST after play screen=", screen.get_script().resource_path)
	steps.append("open_level:%s" % (screen.get("mode") == "level"))
	await _tap(Vector2(360, 900), 1.6)             # hold to inflate
	await get_tree().create_timer(1.0).timeout
	await _tap_id("home")                          # home button
	steps.append("back_home:%s" % (screen.get("open_panel") != null))
	for id in ["skins", "themes", "missions", "settings", "gift"]:
		await _tap_id(id)                          # panels
		steps.append("panel:%s" % screen.get("open_panel"))
		print("SELFTEST ", steps[-1])
		notification(NOTIFICATION_WM_GO_BACK_REQUEST)   # back closes the panel
		await get_tree().create_timer(0.2).timeout
	await _tap_id("missions")                      # missions → achievements → back → back
	await _tap_id("achievements")
	steps.append("achievements:%s" % (screen.get("open_panel") == "achievements"))
	notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().create_timer(0.2).timeout
	steps.append("ach_back:%s" % (screen.get("open_panel") == "missions"))
	notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().create_timer(0.2).timeout
	await _tap_id("skins")                         # shop paging + two-tap purchase guard
	await _tap_id("skins_next")
	steps.append("skins_page:%s" % (screen.get("skins_page") == 1))
	notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().create_timer(0.2).timeout
	await _tap_id("settings")                      # settings → language panel
	await _tap_id("lang")
	steps.append("lang_panel:%s" % (screen.get("open_panel") == "lang"))
	await _tap_id("setlang:en")                    # English
	steps.append("lang_en:%s" % (I18n.lang == "en"))
	await _tap_id("lang")
	await _tap_id("setlang:ja")                    # 日本語
	steps.append("lang_ja:%s" % (I18n.lang == "ja"))
	await _tap_id("lang")
	await _tap_id("setlang:")                      # follow system
	steps.append("lang_auto:%s" % (String(Profile.data.settings.lang) == ""))
	notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().create_timer(0.2).timeout
	var page0: int = screen.get("grid_page")
	await _tap_id("page_next")                     # level grid: next page
	steps.append("page_next:%s" % (screen.get("grid_page") == page0 + 1))
	await _tap_id("page_prev")                     # previous page
	steps.append("page_prev:%s" % (screen.get("grid_page") == page0))
	await _tap_id("daily")                         # daily card
	steps.append("open_daily:%s" % (screen.get("mode") == "daily"))
	await _tap(Vector2(360, 900), 1.0)
	notification(NOTIFICATION_WM_GO_BACK_REQUEST)  # back from game → home
	await get_tree().create_timer(0.3).timeout
	steps.append("daily_back_home:%s" % (screen.get("open_panel") != null))
	print("SELFTEST ", " ".join(steps))
	print("SELFTEST_DONE")
	quit_clean()

const W_SET := Vector2(648, 70)
const W_ARROW_NEXT := Vector2(693, 845)

# ---------------------------------------------------------------- QA modes
class FuzzErrors extends Logger:
	var count := 0
	var samples: Array[String] = []
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		count += 1
		if samples.size() < 5:
			var bt := ""
			for b in script_backtraces:
				if b != null and not b.is_empty():
					bt += " | " + b.format().replace("\n", " ")
			samples.append("%s (%s:%d)%s" % [rationale if rationale != "" else code, file, line, bt])
	func _log_message(message: String, error: bool) -> void:
		pass

## Monkey test: random taps, long holds, button presses and back presses on every
## screen for <seconds>. Never saves. Prints FUZZ_DONE with the error count.
func _fuzz(seconds: float, seed_v: int) -> void:
	Profile.persist = false
	var errs := FuzzErrors.new()
	OS.add_logger(errs)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var t_end := Time.get_ticks_msec() + int(seconds * 1000.0)
	var actions := 0
	var screens := {}
	await get_tree().create_timer(0.3).timeout
	while Time.get_ticks_msec() < t_end:
		if screen == null:
			await get_tree().create_timer(0.05).timeout
			continue
		screens[screen.get_script().resource_path.get_file()] = true
		var roll := rng.randf()
		var btns = screen.get("buttons")
		if roll < 0.45 and btns is Array and not (btns as Array).is_empty():
			var b: Dictionary = btns[rng.randi_range(0, btns.size() - 1)]
			if String(b.id) in ["policy"]:          # would leave the app
				continue
			await _tap((b.rect as Rect2).get_center() + _screen_offset(), rng.randf_range(0.03, 0.12))
		elif roll < 0.8:
			await _tap(Vector2(rng.randf_range(0, 720), rng.randf_range(0, view_h)), rng.randf_range(0.02, 1.5))
		elif roll < 0.9:
			if screen.get("open_panel") == "":       # back on the bare home screen exits the app
				continue
			notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			await get_tree().create_timer(0.1).timeout
		else:
			await get_tree().create_timer(rng.randf_range(0.1, 1.2)).timeout
		actions += 1
	print("FUZZ_DONE actions=%d errors=%d screens=%s" % [actions, errs.count, ",".join(screens.keys())])
	for smp in errs.samples:
		print("FUZZ_ERROR ", smp)
	quit_clean()

## Long-session soak: prints memory/object counts every 20 s while autoplay runs.
func _soak_monitor() -> void:
	var t0 := Time.get_ticks_msec()
	while true:
		await get_tree().create_timer(20.0).timeout
		print("SOAK t=%ds level=%s mem_static=%.1fMB objects=%d nodes=%d orphans=%d" % [
			(Time.get_ticks_msec() - t0) / 1000, screen.get("level_num") if screen != null else -1,
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))])
