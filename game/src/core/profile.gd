extends Node
## Autoload "Profile": the player's persistent state. Saved atomically as JSON in user://.
## Only this node writes the save file; everything else reads/changes via methods.

signal changed

const PATH := "user://profile.json"
const VERSION := 1

var data := {}
var persist := true          # tests set false so they never touch the real save

func _ready() -> void:
	load_profile()

func _defaults() -> Dictionary:
	return {
		"version": VERSION,
		"unlocked": 1,
		"stars": {},            # "level" -> 0..3
		"best_time": {},        # "level" -> seconds
		"style": ArtStyle.DEFAULT,
		"skin": "classic",
		"owned_styles": [ArtStyle.DEFAULT],
		"owned_skins": ["classic"],
		"streak": 0,
		"best_streak": 0,
		"last_daily": -1,       # day index of the last completed daily
		"daily_best": {},       # "day" -> seconds
		"ads_removed": false,
		"settings": {"sound": true, "music": true, "haptics": true, "notifications": true, "lang": "", "text_scale": 0},
		"notif_asked": false,
		"first_day": -1,
		"sessions": 0,
		"levels_since_interstitial": 0,
		"consent_done": false,
		"coins": 0,
		"coins_earned": 0,      # lifetime (analytics / balancing)
		"missions": {"day": -1, "list": [], "bonus_claimed": false},
		"gift": {"day": -1, "idx": -1},   # last claimed calendar-gift day + its slot (0..6)
		"freezes": 0,                     # streak freezes held
		"ach": {},                        # achievement id -> tiers claimed
		"chests": -1,                     # milestone chests opened (-1 = set from progress on load)
		"ghosts": {},                     # "L12"/"D20450" -> base64 inputs of the best run (LRU, GHOST_KEEP)
	}

func load_profile() -> void:
	data = _defaults()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		var parsed = JSON.parse_string(f.get_as_text()) if f != null else null
		if parsed is Dictionary:
			for k in parsed:
				data[k] = parsed[k]
	data.version = VERSION
	if int(data.first_day) < 0:
		data.first_day = today()
	data.sessions = int(data.sessions) + 1
	if int(data.get("chests", -1)) < 0:          # older saves: no retroactive chest flood
		data.chests = levels_cleared() / CHEST_EVERY
	save()

func save() -> void:
	if not persist:
		changed.emit()
		return
	var tmp := PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "", false))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(PATH))
	changed.emit()

static func today() -> int:
	## Local calendar day index (days since 1970-01-01 in local time).
	var now: float = Time.get_unix_time_from_system() + float(Time.get_time_zone_from_system().bias) * 60.0
	return int(floor(now / 86400.0))

# ------------------------------------------------------------- progress
func stars_of(level: int) -> int:
	return int(data.stars.get(str(level), 0))

func total_stars() -> int:
	var t := 0
	for k in data.stars:
		t += int(data.stars[k])
	return t

func record_level(level: int, stars: int, seconds: float) -> Dictionary:
	## Returns what changed: {"new_best": bool, "new_stars": int, "unlocks": Array}
	var key := str(level)
	var before := stars_of(level)
	var res := {"new_best": false, "new_stars": maxi(stars - before, 0), "unlocks": []}
	if stars > before:
		data.stars[key] = stars
	var best := float(data.best_time.get(key, 0.0))
	if seconds < 9000.0 and (best <= 0.0 or seconds < best):     # assisted runs never set records
		data.best_time[key] = snappedf(seconds, 0.01)
		res.new_best = best > 0.0
		res.best_set = true
	data.unlocked = maxi(int(data.unlocked), level + 1)
	res.unlocks = _check_unlocks()
	save()
	return res

func record_daily(seconds: float) -> Dictionary:
	var d := today()
	var res := {"first_today": int(data.last_daily) != d, "streak": int(data.streak), "unlocks": [], "freeze_used": 0}
	if res.first_today:
		var missed := d - int(data.last_daily) - 1
		if int(data.last_daily) >= 0 and missed > 0 and int(data.streak) > 0 and missed <= int(data.freezes):
			data.freezes = int(data.freezes) - missed       # freezes cover the missed days
			res.freeze_used = missed
			missed = 0
			_log("streak_freeze_used", {"days": res.freeze_used, "streak": int(data.streak)})
		data.streak = int(data.streak) + 1 if missed == 0 and int(data.last_daily) >= 0 else 1
		data.last_daily = d
		data.best_streak = maxi(int(data.best_streak), int(data.streak))
	var key := str(d)
	var best := float(data.daily_best.get(key, 0.0))
	if seconds < 9000.0 and (best <= 0.0 or seconds < best):     # assisted runs never set records
		data.daily_best[key] = snappedf(seconds, 0.01)
		res.best_set = true
	res.streak = int(data.streak)
	res.unlocks = _check_unlocks()
	save()
	return res

func streak_alive() -> int:
	## Streak counts only if the last daily was today or yesterday.
	var d := today()
	if int(data.last_daily) >= d - 1:
		return int(data.streak)
	var missed := d - int(data.last_daily) - 1     # still saveable by the freezes held
	return int(data.streak) if int(data.last_daily) >= 0 and missed <= int(data.freezes) else 0

# ------------------------------------------------------------- cosmetics
func _check_unlocks() -> Array:
	var got: Array = []
	for skin in Skins.ALL:
		var req: Dictionary = Skins.unlock_rule(skin)
		if data.owned_skins.has(skin):
			continue
		if req.get("stars", 999999) <= total_stars() or req.get("streak", 999999) <= int(data.best_streak):
			data.owned_skins.append(skin)
			got.append(skin)
	for st in ArtStyle.IDS:
		if data.owned_styles.has(st):
			continue
		var need: int = ArtStyle.unlock_stars(st)
		if need <= total_stars():
			data.owned_styles.append(st)
			got.append("style:" + st)
	return got

func grant_skin(skin: String) -> void:
	if not data.owned_skins.has(skin):
		data.owned_skins.append(skin)
		save()

func grant_all_styles() -> void:
	for st in ArtStyle.IDS:
		if not data.owned_styles.has(st):
			data.owned_styles.append(st)
	save()

func set_style(st: String) -> void:
	if data.owned_styles.has(st):
		data.style = st
		save()

func set_skin(skin: String) -> void:
	if data.owned_skins.has(skin):
		data.skin = skin
		save()

func setting(key: String) -> bool:
	return bool(data.settings.get(key, true))

func toggle_setting(key: String) -> void:
	data.settings[key] = not setting(key)
	save()

func set_ads_removed() -> void:
	data.ads_removed = true
	save()

# ------------------------------------------------------------- economy
## Coins per finished level: base + per star (replays pay too: no energy limits).
const COINS_LEVEL_BASE := 5
const COINS_PER_STAR := 5
const COINS_DAILY_FIRST := 50
const MISSION_BONUS := 100
## type: [min target, max target, coins per unit]
const MISSION_TYPES := {
	"levels": [3, 8, 12],
	"stars": [6, 15, 6],
	"squeeze": [15, 40, 2],
	"daily": [1, 1, 60],
	"three_star": [2, 5, 20],
	"near_miss": [4, 12, 7],
}

func coins() -> int:
	return int(data.get("coins", 0))

func add_coins(n: int, source: String) -> void:
	if n <= 0:
		return
	data.coins = coins() + n
	data.coins_earned = int(data.get("coins_earned", 0)) + n
	save()
	_log("coins_earn", {"amount": n, "source": source})

func spend_coins(n: int) -> bool:
	if n <= 0 or coins() < n:
		return false
	data.coins = coins() - n
	save()
	return true

func level_coins(stars: int) -> int:
	return COINS_LEVEL_BASE + COINS_PER_STAR * clampi(stars, 0, 3)

func buy_skin(skin: String) -> bool:
	var rule := Skins.unlock_rule(skin)
	if not rule.has("coins") or data.owned_skins.has(skin):
		return false
	if not spend_coins(int(rule.coins)):
		return false
	data.owned_skins.append(skin)
	data.skin = skin
	save()
	return true

func buy_style(st: String) -> bool:
	var price := ArtStyle.coin_price(st)
	if price <= 0 or data.owned_styles.has(st) or not spend_coins(price):
		return false
	data.owned_styles.append(st)
	data.style = st
	save()
	return true

## Today's three missions, generated deterministically from the date so they are
## stable across restarts and identical for everyone on the same day.
func missions_today() -> Array:
	var d := today()
	var m: Dictionary = data.get("missions", {})
	if int(m.get("day", -1)) != d:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7700 + d
		var types: Array = MISSION_TYPES.keys()
		var picked: Array = []
		while picked.size() < 3:
			var ty: String = types[rng.randi() % types.size()]
			if not picked.has(ty):
				picked.append(ty)
		var list: Array = []
		for ty in picked:
			var spec: Array = MISSION_TYPES[ty]
			var target := rng.randi_range(spec[0], spec[1])
			list.append({"type": ty, "target": target, "progress": 0, "claimed": false,
				"reward": clampi(target * int(spec[2]), 40, 120)})
		data.missions = {"day": d, "list": list, "bonus_claimed": false}
		save()
	return data.missions.list

## Progress is saved with the next save() (end of level) to avoid disk writes per event.
func mission_add(type: String, amount := 1) -> void:
	for mi in missions_today():
		if mi.type == type and not mi.claimed:
			mi.progress = mini(int(mi.progress) + amount, int(mi.target))

func mission_done(mi: Dictionary) -> bool:
	return int(mi.progress) >= int(mi.target)

func claim_mission(i: int) -> int:
	var list := missions_today()
	if i < 0 or i >= list.size():
		return 0
	var mi: Dictionary = list[i]
	if mi.claimed or not mission_done(mi):
		return 0
	mi.claimed = true
	add_coins(int(mi.reward), "mission")
	return int(mi.reward)

func bonus_available() -> bool:
	if bool(data.missions.get("bonus_claimed", false)):
		return false
	for mi in missions_today():
		if not mi.claimed:
			return false
	return true

func claim_bonus() -> int:
	if not bonus_available():
		return 0
	data.missions.bonus_claimed = true
	add_coins(MISSION_BONUS, "mission_bonus")
	return MISSION_BONUS

func claimable_count() -> int:
	var n := 0
	for mi in missions_today():
		if not mi.claimed and mission_done(mi):
			n += 1
	return n + (1 if bonus_available() else 0)

# ------------------------------------------------------------- calendar gift + streak freeze
## One gift per calendar day, 7 slots that cycle. Missing a day never resets the
## cycle (no loss-aversion pressure); slot 7 also grants a streak freeze.
const GIFT_COINS := [20, 30, 40, 60, 80, 100, 150]
const FREEZE_MAX := 2
const FREEZE_PRICE := 400

func gift_available() -> bool:
	return int(data.gift.get("day", -1)) != today() and int(data.unlocked) >= 3     # not during the first minutes

func gift_slot() -> int:
	## Slot shown as "today" (the next one to claim, or the one claimed today).
	var idx := int(data.gift.get("idx", -1))
	if not gift_available():
		return maxi(idx, 0)
	return (idx + 1) % GIFT_COINS.size()

func claim_gift() -> Dictionary:
	if not gift_available():
		return {}
	var slot := gift_slot()
	var res := {"coins": int(GIFT_COINS[slot]), "freeze": false, "slot": slot}
	data.gift = {"day": today(), "idx": slot}
	if slot == GIFT_COINS.size() - 1 and int(data.freezes) < FREEZE_MAX:
		data.freezes = int(data.freezes) + 1
		res.freeze = true
	add_coins(res.coins, "gift")        # saves
	_log("gift_claim", {"slot": slot + 1, "coins": res.coins})
	return res

func buy_freeze() -> bool:
	if int(data.freezes) >= FREEZE_MAX or not spend_coins(FREEZE_PRICE):
		return false
	data.freezes = int(data.freezes) + 1
	save()
	_log("shop_buy", {"item": "streak_freeze", "price": FREEZE_PRICE})
	return true

## Analytics is an autoload; tests run Profile without the tree, so look it up safely.
func _log(event: String, params: Dictionary) -> void:
	if is_inside_tree() and has_node("/root/Analytics"):
		get_node("/root/Analytics").log_event(event, params)

# ------------------------------------------------------------- ghosts (race your best run)
const GHOST_KEEP := 40          # most recent best runs kept (~2 KB each)

func save_ghost(key: String, inputs: PackedByteArray) -> void:
	var g: Dictionary = data.ghosts
	g.erase(key)                 # re-insert → most recent last
	g[key] = Marshalls.raw_to_base64(inputs)
	while g.size() > GHOST_KEEP:
		g.erase(g.keys()[0])
	save()

func ghost(key: String) -> PackedByteArray:
	var b64 := String(data.ghosts.get(key, ""))
	return Marshalls.base64_to_raw(b64) if b64 != "" else PackedByteArray()

# ------------------------------------------------------------- milestone chest + next goal
## Every CHEST_EVERY new levels cleared opens a chest (coins grow, capped).
const CHEST_EVERY := 5

func levels_cleared() -> int:
	return maxi(int(data.unlocked) - 1, 0)

func chest_progress() -> int:
	return levels_cleared() % CHEST_EVERY

func open_chest() -> int:
	var due := levels_cleared() / CHEST_EVERY
	if due <= int(data.chests):
		return 0
	data.chests = int(data.chests) + 1
	var coins := 50 + 10 * mini(int(data.chests), 10)
	add_coins(coins, "chest")            # saves
	return coins

## Cheapest coin balloon not owned yet ("" when all owned): the next thing to save up for.
func next_goal_skin() -> String:
	var best := ""
	for k in Skins.SHOP:
		if not data.owned_skins.has(k) and (best == "" or int(Skins.SHOP[k].price) < int(Skins.SHOP[best].price)):
			best = k
	return best

# ------------------------------------------------------------- achievements (long-term goals)
## Tiered goals derived from existing progress (no extra tracking needed);
## each tier pays coins once, claimed from the missions panel.
const ACH := {
	"levels": [10, 50, 100, 250, 500, 1000],
	"stars": [30, 150, 450, 1200],
	"three": [10, 50, 200, 500],
	"streak": [3, 7, 30, 100],
	"coins": [1000, 10000, 50000],
	"skins": [5, 12, 22],
	"chests": [5, 20, 60],
}
const ACH_REWARD := [50, 100, 200, 300, 500, 1000]

func ach_value(id: String) -> int:
	match id:
		"levels": return levels_cleared()
		"stars": return total_stars()
		"three":
			var n := 0
			for k in data.stars:
				if int(data.stars[k]) >= 3:
					n += 1
			return n
		"streak": return int(data.best_streak)
		"coins": return int(data.get("coins_earned", 0))
		"skins": return (data.owned_skins as Array).size()
		"chests": return maxi(int(data.get("chests", 0)), 0)
	return 0

func ach_tier(id: String) -> int:
	return int((data.get("ach", {}) as Dictionary).get(id, 0))

func ach_target(id: String) -> int:
	var tiers: Array = ACH[id]
	return int(tiers[mini(ach_tier(id), tiers.size() - 1)])

func ach_complete(id: String) -> bool:
	return ach_tier(id) >= (ACH[id] as Array).size()

func ach_claimable(id: String) -> bool:
	return not ach_complete(id) and ach_value(id) >= ach_target(id)

func claim_ach(id: String) -> int:
	if not ach_claimable(id):
		return 0
	var reward := int(ACH_REWARD[mini(ach_tier(id), ACH_REWARD.size() - 1)])
	if not data.has("ach"):
		data.ach = {}
	data.ach[id] = ach_tier(id) + 1
	add_coins(reward, "achievement")     # saves
	_log("achievement", {"id": id, "tier": ach_tier(id)})
	return reward

func ach_claimable_count() -> int:
	var n := 0
	for id in ACH:
		if ach_claimable(id):
			n += 1
	return n
