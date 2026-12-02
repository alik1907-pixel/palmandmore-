extends TestCase
## Meta systems: daily pool, profile rules, i18n coverage, cosmetics, config.

func test_daily_pool_integrity() -> void:
	assert_true(Daily.pool_size() >= 30, "pool size %d" % Daily.pool_size())
	var d := 20900
	var a := Daily.level_for(d)
	var b := Daily.level_for(d)
	assert_eq(a.walls.size(), b.walls.size(), "same day → same level")
	assert_eq(a.finish_y, b.finish_y)
	var c := Daily.level_for(d + 1)
	assert_true(a.finish_y != c.finish_y or a.walls.size() != c.walls.size(), "next day differs")
	assert_eq(Daily.number_for(Daily.LAUNCH_DAY), 1)

func test_daily_sample_solvable() -> void:
	for k in [0, 17, 41]:
		var lvl := Daily.level_for(k)
		seed(k)
		var sim := BalloonSim.new(lvl)
		var bot := BalloonPlanner.new(1.0, k)
		while sim.state == "play" and sim.frame < 60 * 60:
			sim.step(bot.decide(sim))
		assert_eq(sim.state, "won", "daily pool entry %d" % k)

func _profile() -> Node:
	var p: Node = load("res://src/core/profile.gd").new()
	p.persist = false
	p.data = p._defaults()
	return p

func test_profile_stars_unlock_and_records() -> void:
	var p := _profile()
	var r: Dictionary = p.record_level(1, 2, 12.5)
	assert_eq(p.stars_of(1), 2)
	assert_eq(int(p.data.unlocked), 2)
	p.record_level(1, 1, 30.0)
	assert_eq(p.stars_of(1), 2, "stars never go down")
	assert_eq(float(p.data.best_time["1"]), 12.5, "slower run keeps best")
	p.record_level(2, 1, 9999.0)
	assert_true(not p.data.best_time.has("2"), "assisted run sets no record")
	for lvl in range(1, 7):
		p.record_level(lvl, 3, 10.0)
	assert_true(p.data.owned_skins.has("stripes"), "6 stars unlock stripes")
	p.free()

func test_profile_streak_rules() -> void:
	var p := _profile()
	var today: int = p.today()
	p.data.last_daily = today - 1
	p.data.streak = 3
	p.record_daily(20.0)
	assert_eq(int(p.data.streak), 4, "consecutive day extends")
	p.record_daily(18.0)
	assert_eq(int(p.data.streak), 4, "same day twice does not double count")
	p.data.last_daily = today - 3
	p.record_daily(20.0)
	assert_eq(int(p.data.streak), 1, "missed days reset")
	p.free()

func test_i18n_complete() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(I18n.PATH))
	var langs: Array = d._langs
	assert_true(langs.size() >= 15, "language count %d" % langs.size())
	assert_true(langs.has("en"), "English present")
	for key in d.strings:
		var row: Dictionary = d.strings[key]
		for lang in langs:
			assert_true(row.has(lang) and String(row[lang]).strip_edges() != "", "%s missing %s" % [key, lang])
			if row.has(lang):
				var txt: String = row[lang]
				assert_eq(txt.count("%d"), String(row.en).count("%d"), "%s/%s %%d count" % [key, lang])
				assert_eq(txt.count("%s"), String(row.en).count("%s"), "%s/%s %%s count" % [key, lang])
	for n in range(1, I18n.FIRST_WORLD_LEVEL):
		assert_true(d.strings.has("level_%d" % n), "level %d name" % n)
	for w in range(1, I18n.WORLD_NAMES + 1):
		assert_true(d.strings.has("world_%d" % w), "world %d name" % w)
	I18n.set_lang("en")
	assert_eq(I18n.level_name(16), "Wind Valley")
	assert_eq(I18n.level_name(50), "Last Breath")
	assert_eq(I18n.level_name(51), "Wind Valley 2", "worlds repeat with a tier number")
	assert_eq(I18n.level_name(16 + 5 * 7 * 2), "Wind Valley 3")
	for st in ArtStyle.IDS:
		assert_true(d.strings.has("theme_" + st), "theme name " + st)

func test_i18n_fallback_and_formatting() -> void:
	I18n.set_lang("xx")
	assert_eq(I18n.lang, "en", "unknown language falls back to English")
	for lang in I18n.langs():
		I18n.set_lang(lang)
		var a: String = I18n.t("share_level") % [3, "12.5", "⭐⭐"]
		var b: String = I18n.t("share_daily") % [7, "20.1", "⭐", 4]
		var c: String = I18n.t("locked_stars") % 25
		assert_true(a.contains("3") and b.contains("7") and c.contains("25"), "format " + lang)
	I18n.set_lang("en")
	assert_eq(I18n.level_name(1), "First Breath")

func test_skins_and_styles_have_rules() -> void:
	for s in Skins.ALL:
		assert_true(not Skins.unlock_rule(s).is_empty(), "rule for " + s)
	for st in ArtStyle.IDS:
		assert_eq(ArtStyle.make(st).id, st)

func test_platform_config() -> void:
	var c := PlatformConfig.load_config()
	assert_true(c.admob_app_id.begins_with("ca-app-pub-"))
	assert_true(c.products.has("remove_ads"))
	assert_true(c.firebase.has("app_id") and c.firebase.has("sender_id"), "firebase block present")

func test_firebase_gating() -> void:
	var c := PlatformConfig.new()
	assert_true(not c.firebase_enabled(), "empty config → Firebase not packaged")
	c.firebase = {"app_id": "1:1:android:1", "api_key": "k", "project_id": "p", "sender_id": "1"}
	assert_true(c.firebase_enabled())
	c.firebase.api_key = ""
	assert_true(not c.firebase_enabled(), "partial config stays disabled")

func test_text_scale_fit() -> void:
	var long := "Политика конфиденциальности и ещё очень длинный текст"
	for sc in UI.SCALES:
		UI.scale = sc
		var size := UI.fit(long, UI.scaled(30), 480.0)
		assert_true(UI.f().get_string_size(long, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= 480.0 or size <= 12, "fits at %.2f" % sc)
	UI.scale = 1.3
	assert_eq(UI.scaled(30), 39)
	UI.scale = 1.0

func test_reserved_firebase_event_names_unused() -> void:
	var src := FileAccess.get_file_as_string("res://src/services/analytics.gd") + FileAccess.get_file_as_string("res://src/game/game_screen.gd") + FileAccess.get_file_as_string("res://src/app/home_screen.gd") + FileAccess.get_file_as_string("res://src/services/platform.gd")
	for reserved in ["\"session_start\"", "\"first_open\"", "\"screen_view\"", "\"app_update\"", "\"user_engagement\"", "\"error\""]:
		assert_true(not src.contains("log_event(" + reserved), "reserved Firebase event " + reserved)

func test_missions_deterministic_and_claim_flow() -> void:
	var p := _profile()
	var a: Array = p.missions_today().duplicate(true)
	assert_eq(a.size(), 3)
	var types := {}
	for mi in a:
		types[mi.type] = true
		assert_true(int(mi.reward) >= 40 and int(mi.reward) <= 120, "reward range")
	assert_eq(types.size(), 3, "three different mission types")
	var p2 := _profile()
	assert_eq(JSON.stringify(p2.missions_today()), JSON.stringify(a), "same day → same missions")
	p.data.missions.day = p.today() - 1                       # simulate yesterday's set
	p.data.missions.list = [{"type": "levels", "target": 3, "progress": 3, "claimed": false, "reward": 40}]
	assert_eq(p.missions_today().size(), 3, "new day regenerates")
	var m0: Dictionary = p.missions_today()[0]
	assert_eq(p.claim_mission(0), 0, "cannot claim unfinished")
	p.mission_add(m0.type, 9999)
	assert_eq(int(p.missions_today()[0].progress), int(m0.target), "progress clamps at target")
	var before: int = p.coins()
	var got: int = p.claim_mission(0)
	assert_eq(got, int(m0.reward))
	assert_eq(p.coins(), before + got)
	assert_eq(p.claim_mission(0), 0, "cannot claim twice")
	assert_true(not p.bonus_available(), "bonus needs all three")
	for i in [1, 2]:
		p.mission_add(p.missions_today()[i].type, 9999)
		p.claim_mission(i)
	assert_true(p.bonus_available())
	assert_eq(p.claim_bonus(), p.MISSION_BONUS)
	assert_eq(p.claim_bonus(), 0, "bonus once")
	p.free(); p2.free()

func test_coin_shop() -> void:
	var p := _profile()
	assert_true(not p.buy_skin("disco"), "cannot buy without coins")
	assert_eq(p.coins(), 0, "failed purchase spends nothing")
	p.add_coins(1300, "test")
	assert_true(p.buy_skin("disco"))
	assert_eq(p.coins(), 100)
	assert_eq(String(p.data.skin), "disco", "bought skin equipped")
	assert_true(not p.buy_skin("disco"), "cannot buy twice")
	assert_true(not p.buy_skin("ghost"), "ad-only skin not for coins")
	p.add_coins(2000, "test")
	assert_true(p.buy_style("gece"))
	assert_true(p.data.owned_styles.has("gece"))
	assert_eq(p.level_coins(3), 20)
	assert_eq(p.level_coins(0), 5)
	for s in Skins.SHOP:
		assert_true(Skins.ALL.has(s), "shop skin listed: " + s)
	p.free()

func test_streak_freeze_rules() -> void:
	var p := _profile()
	var today: int = p.today()
	p.data.freezes = 1
	p.data.last_daily = today - 2            # missed yesterday
	p.data.streak = 5
	assert_eq(p.streak_alive(), 5, "a held freeze keeps the streak shown")
	var r: Dictionary = p.record_daily(20.0)
	assert_eq(int(r.freeze_used), 1)
	assert_eq(int(p.data.streak), 6, "freeze bridges the missed day")
	assert_eq(int(p.data.freezes), 0)
	p.data.last_daily = today - 3            # missed two days, no freeze left
	p.data.freezes = 1
	assert_eq(p.streak_alive(), 0, "one freeze cannot bridge two days")
	r = p.record_daily(20.0)
	assert_eq(int(r.freeze_used), 0)
	assert_eq(int(p.data.streak), 1)
	assert_eq(int(p.data.freezes), 1, "freeze not wasted on a lost streak")
	p.free()

func test_calendar_gift_cycle() -> void:
	var p := _profile()
	assert_true(not p.gift_available(), "no gift during the first levels")
	p.data.unlocked = 5
	assert_true(p.gift_available())
	assert_eq(p.gift_slot(), 0)
	var g: Dictionary = p.claim_gift()
	assert_eq(int(g.coins), int(p.GIFT_COINS[0]))
	assert_eq(int(p.data.coins), int(p.GIFT_COINS[0]))
	assert_true(not p.gift_available(), "one gift per day")
	assert_true(p.claim_gift().is_empty())
	assert_eq(p.gift_slot(), 0, "today's slot stays shown after claiming")
	# a later day (even after a gap) continues the cycle instead of resetting
	p.data.gift.day = p.today() - 5
	assert_eq(p.gift_slot(), 1)
	p.data.gift = {"day": p.today() - 1, "idx": 5}
	g = p.claim_gift()
	assert_eq(int(g.slot), 6)
	assert_true(bool(g.freeze), "day 7 grants a streak freeze")
	assert_eq(int(p.data.freezes), 1)
	p.data.gift = {"day": p.today() - 1, "idx": 6}
	assert_eq(p.gift_slot(), 0, "cycle wraps")
	# freeze shop: capped and paid in coins
	p.data.coins = 1000
	assert_true(p.buy_freeze())
	assert_eq(int(p.data.freezes), 2)
	assert_true(not p.buy_freeze(), "capped at FREEZE_MAX")
	assert_eq(int(p.data.coins), 1000 - p.FREEZE_PRICE)
	p.free()

func test_reminder_plan_daytime_only() -> void:
	for h in [0, 3, 9, 10, 14, 20, 23]:
		var plan := Reminders.plan({"hour": h, "minute": 30, "second": 0}, 0)
		assert_eq(plan.size(), 2)
		for r in plan:
			var at_sec: int = (h * 3600 + 30 * 60 + int(r.delay)) % 86400
			var at_h: int = at_sec / 3600
			assert_true(at_h >= 10 and at_h <= 20, "hour %d → reminder at %d:00" % [h, at_h])
		var first_day: int = (h * 3600 + 1800 + int(plan[0].delay)) / 86400
		assert_eq(first_day, 1, "first reminder lands tomorrow (from %d:30)" % h)
	var streak := Reminders.plan({"hour": 12, "minute": 0, "second": 0}, 5)
	assert_eq(String(streak[0].key), "notif_streak")
	assert_eq(streak[0].args, [5])
	assert_true(I18n.t("notif_streak").contains("%d"), "streak text takes the count")

func test_ghost_storage_lru_and_roundtrip() -> void:
	var p := _profile()
	var inputs := PackedByteArray([1, 1, 0, 1, 0, 0, 1])
	p.save_ghost("L3", inputs)
	assert_eq(p.ghost("L3"), inputs, "roundtrip")
	assert_eq(p.ghost("L4").size(), 0, "missing ghost is empty")
	for i in p.GHOST_KEEP + 5:
		p.save_ghost("L%d" % (100 + i), inputs)
	assert_eq(p.data.ghosts.size(), p.GHOST_KEEP, "capped")
	assert_true(not p.data.ghosts.has("L3"), "oldest dropped first")
	var r: Dictionary = p.record_level(7, 3, 12.0)
	assert_true(bool(r.get("best_set", false)), "first clear sets a best")
	r = p.record_level(7, 3, 15.0)
	assert_true(not bool(r.get("best_set", false)), "slower run keeps the old ghost")
	p.free()

func test_ghost_replays_best_run_exactly() -> void:
	# the ghost is a second sim fed the stored inputs: it must retrace the run
	var lvl := LevelBuilder.load_level(4)
	var sim := BalloonSim.new(lvl)
	var bot := BalloonPlanner.new(1.0, 9)
	while sim.state == "play" and sim.frame < 3000:
		sim.step(bot.decide(sim))
	var stored := Marshalls.base64_to_raw(Marshalls.raw_to_base64(sim.inputs))
	var g := BalloonSim.new(LevelBuilder.load_level(4))
	for b in stored:
		g.step(b == 1)
	assert_eq(g.state, sim.state)
	assert_eq(g.state_hash(), sim.state_hash())

func test_milestone_chest_and_next_goal() -> void:
	var p := _profile()
	p.data.chests = 0
	for lvl in range(1, 5):
		p.record_level(lvl, 3, 10.0)
		assert_eq(p.open_chest(), 0, "no chest before 5 levels")
	p.record_level(5, 3, 10.0)
	assert_eq(p.chest_progress(), 0)
	var c: int = p.open_chest()
	assert_eq(c, 60, "first chest")
	assert_eq(p.open_chest(), 0, "opened once")
	p.record_level(5, 3, 9.0)
	assert_eq(p.open_chest(), 0, "replaying an old level does not count")
	# older saves get a baseline instead of a flood of chests
	p.data.unlocked = 41
	p.data.chests = -1
	if int(p.data.get("chests", -1)) < 0:
		p.data.chests = p.levels_cleared() / p.CHEST_EVERY
	assert_eq(p.open_chest(), 0)
	assert_eq(p.next_goal_skin(), "mint", "cheapest unowned coin balloon")
	p.data.owned_skins.append("mint")
	assert_true(p.next_goal_skin() != "mint")
	p.free()

func test_achievements_tiers_and_rewards() -> void:
	var p := _profile()
	p.data.chests = 0
	assert_eq(p.ach_claimable_count(), 0, "fresh profile has nothing to claim")
	for lvl in range(1, 11):
		p.record_level(lvl, 3, 10.0)
	assert_true(p.ach_claimable("levels"), "10 levels → first tier")
	assert_true(p.ach_claimable("three"), "10 three-star levels")
	var c0: int = p.data.coins
	assert_eq(p.claim_ach("levels"), 50)
	assert_eq(int(p.data.coins), c0 + 50)
	assert_eq(p.claim_ach("levels"), 0, "next tier (50) not reached")
	assert_eq(p.ach_target("levels"), 50)
	p.data.best_streak = 200
	var total := 0
	while p.ach_claimable("streak"):
		total += p.claim_ach("streak")
	assert_true(p.ach_complete("streak"), "all streak tiers")
	assert_eq(total, 50 + 100 + 200 + 300)
	for id in p.ACH:
		assert_true(I18n.t("ach_" + id).contains("%d"), "text for " + id)
	p.free()
