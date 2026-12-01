class_name LevelBuilder
extends RefCounted
## Turns a hand-authored level spec (data/levels/NN.json) into collision geometry.
## The shaft runs upward (world y decreases). Each row has `space` = vertical
## distance from the cursor; the cursor then moves to the row's top.
##
## Row types:
##   gate  {x, gap, space, spiked?:bool, throat?:px, throat_spiked?:bool}
##   wind  {dir:-1|1, strength?:px/s², space}      zone covers the space it advances
##   bar   {x0, x1, space}                         horizontal spike bar
##   strip {side:"L"|"R", length, space}           spike strip on a side wall, going up
##   wind  {up: px/s², space, overlap?}            updraft zone (lifts even a deflated balloon);
##                                                 overlap extends it down over earlier rows
##   mover {len, x0?, x1?, period (frames), phase?, space}   spike bar sliding left↔right
## Coins are placed automatically (path coins above gates + risky coins near
## hazards), deterministic from the geometry; collecting is optional.

const SIDE_L := 40.0
const SIDE_R := 680.0
const START_Y := 1100.0
const FUNNEL_DROP := 150.0
const FUNNEL_SAFE := 130.0      # unspiked rim beside the gap
const DEFAULT_WIND := 260.0
const THROAT_COLLAR := 40.0     # unspiked mouth of a spiked throat

const BANK_PATH := "res://data/levels/bank.json"
static var _file_count := -1
static var _bank: Array = []
static var _bank_loaded := false

## Levels 1..N come from data/levels/NN.json (hand-made + selected). After them the
## endless campaign continues with the pre-validated bank (data/levels/bank.json);
## once the bank is used up it repeats mirrored (left↔right), which is still solvable
## because the physics is symmetric.
static func spec_for(n: int) -> Dictionary:
	if n < 1:
		return {}
	if n <= _files():
		var f := FileAccess.open("res://data/levels/%02d.json" % n, FileAccess.READ)
		if f == null:
			return {}
		return JSON.parse_string(f.get_as_text())
	var bank := _bank_levels()
	if bank.is_empty():
		return {}
	var b := n - _files() - 1
	var i := b % bank.size()
	var cycle := b / bank.size()
	if cycle >= 2:
		return {}
	var spec: Dictionary = (bank[i] as Dictionary).duplicate(true)
	return mirror(spec) if cycle == 1 else spec

static func load_level(n: int) -> Dictionary:
	var spec := spec_for(n)
	if spec.is_empty():
		return {}
	var lvl := build(spec)
	lvl["number"] = n
	lvl["par"] = float(spec.get("par", 20.0))
	return lvl

static func level_count() -> int:
	return _files() + 2 * _bank_levels().size()

static func campaign_file_count() -> int:
	return _files()

static func _files() -> int:
	if _file_count < 0:
		_file_count = 0
		while FileAccess.file_exists("res://data/levels/%02d.json" % (_file_count + 1)):
			_file_count += 1
	return _file_count

static func _bank_levels() -> Array:
	if not _bank_loaded:
		_bank_loaded = true
		if FileAccess.file_exists(BANK_PATH):
			var d = JSON.parse_string(FileAccess.get_file_as_string(BANK_PATH))
			if d is Array:
				_bank = d
	return _bank

## Left↔right mirror of a spec (x → 720 − x, winds and side strips flipped).
static func mirror(spec: Dictionary) -> Dictionary:
	var out := spec.duplicate(true)
	var w := SIDE_L + SIDE_R
	out["start_x"] = w - float(spec.get("start_x", 360.0))
	for row in out.rows:
		match String(row.type):
			"gate":
				row.x = w - float(row.x)
			"wind":
				if row.has("dir"):
					row.dir = -float(row.dir)
			"bar":
				var x0 := float(row.x0)
				row.x0 = w - float(row.x1)
				row.x1 = w - x0
			"strip":
				row.side = "R" if String(row.side) == "L" else "L"
			"mover":
				var mx0 := float(row.get("x0", SIDE_L))
				row.x0 = w - float(row.get("x1", SIDE_R))
				row.x1 = w - mx0
				row.phase = float(row.get("phase", 0.0)) + PI    # mirrored motion
	out["mirrored"] = true
	out.erase("intro")            # the element was already introduced in the first pass
	out["hint"] = ""
	return out

static func build(spec: Dictionary) -> Dictionary:
	var walls: Array = []
	var spikes: Array = []
	var winds: Array = []
	var gates: Array = []
	var bars: Array = []
	var movers: Array = []
	var coin_wish: Array = []
	var start := Vector2(float(spec.get("start_x", 360.0)), START_Y)
	var y := START_Y - 180.0
	for row in spec.rows:
		var space := float(row.get("space", 400.0))
		match String(row.type):
			"gate":
				y -= space
				var gx := float(row.x)
				var half := float(row.gap) * 0.5
				var spiked := bool(row.get("spiked", false))
				for side in [-1.0, 1.0]:
					var wall_x := SIDE_L if side < 0.0 else SIDE_R
					var inner := Vector2(gx + side * half, y)
					# keep slopes >= ~33° so a rising balloon always slides toward the gap
					var drop := maxf(FUNNEL_DROP, absf(wall_x - inner.x) * 0.65)
					var outer := Vector2(wall_x, y + drop)
					var span := absf(outer.x - inner.x)
					var split_t := clampf(1.0 - FUNNEL_SAFE / maxf(span, 1.0), 0.0, 1.0)
					var mid := outer.lerp(inner, split_t)
					if spiked and split_t > 0.02:
						spikes.append([outer, mid])
						walls.append([mid, inner])
					else:
						walls.append([outer, inner])
				var throat := float(row.get("throat", 0.0))
				if throat > 0.0:
					if bool(row.get("throat_spiked", false)):
						# safe collar at the mouth so entering is fair, spikes above it
						var collar := minf(THROAT_COLLAR, throat)
						for sx in [gx - half, gx + half]:
							walls.append([Vector2(sx, y), Vector2(sx, y - collar)])
							if throat > collar:
								spikes.append([Vector2(sx, y - collar), Vector2(sx, y - throat)])
					else:
						walls.append([Vector2(gx - half, y), Vector2(gx - half, y - throat)])
						walls.append([Vector2(gx + half, y), Vector2(gx + half, y - throat)])
				gates.append({"x": gx, "y": y, "gap": float(row.gap), "throat": throat, "spiked": spiked})
				coin_wish.append(Vector2(gx, y - throat - 70.0))   # path coin just past the gap
				if spiked:
					# risky coin hugging the spiked part of the funnel (alternating sides)
					var side_r := -1.0 if gates.size() % 2 == 0 else 1.0
					var wx := SIDE_L if side_r < 0.0 else SIDE_R
					var inner_r := Vector2(gx + side_r * half, y)
					var outer_r := Vector2(wx, y + maxf(FUNNEL_DROP, absf(wx - inner_r.x) * 0.65))
					var t_r := clampf(1.0 - FUNNEL_SAFE / maxf(absf(outer_r.x - inner_r.x), 1.0), 0.0, 1.0)
					var mid_r := outer_r.lerp(inner_r, t_r)
					var dir_r := (inner_r - outer_r).normalized()
					var below := Vector2(-dir_r.y, dir_r.x)
					if below.y < 0.0:
						below = -below
					coin_wish.append(mid_r + below * 58.0)
				y -= throat
			"wind":
				var top := y - space
				var strength := float(row.get("strength", DEFAULT_WIND)) * float(row.get("dir", 0.0))
				var up := float(row.get("up", 0.0))
				var overlap := float(row.get("overlap", 0.0))   # extend the zone down over earlier rows
				var rect := Rect2(SIDE_L, top, SIDE_R - SIDE_L, y - top + overlap)
				winds.append({"rect": rect, "accel": strength, "up": up})
				if up > 0.0:
					coin_wish.append(rect.get_center())
				else:
					coin_wish.append(Vector2(360.0 + signf(strength) * 190.0, rect.get_center().y))
				y = top
			"mover":
				y -= space
				movers.append({"y": y, "len": float(row.len), "x0": float(row.get("x0", SIDE_L)),
					"x1": float(row.get("x1", SIDE_R)), "period": float(row.period), "phase": float(row.get("phase", 0.0))})
				coin_wish.append(Vector2(360.0, y + 6.0))       # on the mover's track: timing risk
			"bar":
				y -= space
				spikes.append([Vector2(float(row.x0), y), Vector2(float(row.x1), y)])
				bars.append({"x0": float(row.x0), "x1": float(row.x1), "y": y})
				var open_x := float(row.x1) + 70.0 if float(row.x0) <= SIDE_L + 1.0 else float(row.x0) - 70.0
				coin_wish.append(Vector2(open_x, y + 64.0))
			"strip":
				y -= space
				var sx := SIDE_L + 2.0 if String(row.side) == "L" else SIDE_R - 2.0
				spikes.append([Vector2(sx, y), Vector2(sx, y - float(row.length))])
	var finish_y := y - 260.0
	walls.append([Vector2(SIDE_L, START_Y + 200.0), Vector2(SIDE_L, finish_y - 600.0)])
	walls.append([Vector2(SIDE_R, START_Y + 200.0), Vector2(SIDE_R, finish_y - 600.0)])
	walls.append([Vector2(SIDE_L, START_Y + 120.0), Vector2(SIDE_R, START_Y + 120.0)])
	var coins := _place_coins(coin_wish, walls, spikes, finish_y) if bool(spec.get("coins", true)) else []
	return {
		"name": spec.get("name", ""), "hint": spec.get("hint", ""), "intro": spec.get("intro", ""), "start": start,
		"overpop": bool(spec.get("overpop", true)),
		"finish_y": finish_y, "walls": walls, "spikes": spikes, "winds": winds,
		"gates": gates, "bars": bars, "movers": movers, "coins": coins,
	}

## Keeps only coins inside the shaft that are not buried in geometry.
static func _place_coins(wish: Array, walls: Array, spikes: Array, finish_y: float) -> Array:
	var out: Array = []
	for c in wish:
		var p: Vector2 = c
		if p.x < SIDE_L + 40.0 or p.x > SIDE_R - 40.0 or p.y < finish_y + 40.0:
			continue
		var ok := true
		for w in walls:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, w[0], w[1])) < 34.0:
				ok = false
				break
		if ok:
			for sp in spikes:
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, sp[0], sp[1])) < 30.0:
					ok = false
					break
		if ok:
			for q in out:
				if p.distance_to(q) < 60.0:
					ok = false
					break
		if ok:
			out.append(p)
	return out
