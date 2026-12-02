class_name LevelGen
extends RefCounted
## Campaign level generator for levels 16+. Builds a level spec (LevelBuilder
## format) from the same modules the hand-made levels teach, scaled by difficulty
## d (0..1). Offline only: tools/gen_levels.gd validates every candidate with the
## expert planner and a mixed-skill bot population before it is shipped.

## allow: which of the newer modules may appear (bank introduces them one by one)
static func generate(seed_v: int, d: float, allow: Array = ["mover", "updraft", "jaws", "downdraft"]) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var rows: Array = [{"type": "gate", "x": 360, "gap": int(lerpf(160.0, 130.0, d)), "space": 250}]
	var x := 360.0
	var modules := 3 + int(round(d * 2.0)) + rng.randi_range(0, 1)
	for i in modules:
		var w := {
			"shift": 1.0,
			"rhythm": lerpf(1.0, 0.4, d),
			"throat": lerpf(0.5, 0.8, d),
			"spiked_throat": lerpf(0.0, 0.8, d),
			"bar": lerpf(0.0, 0.7, d),
			"crosswind": lerpf(0.0, 0.6, d),
			"mover": lerpf(0.5, 0.9, d) if allow.has("mover") else 0.0,
			"updraft": lerpf(0.5, 0.8, d) if allow.has("updraft") else 0.0,
			"jaws": lerpf(0.4, 0.8, d) if allow.has("jaws") else 0.0,
			"downdraft": lerpf(0.4, 0.7, d) if allow.has("downdraft") else 0.0,
		}
		var kind := _pick(rng, w)
		match kind:
			"shift":
				var nx := _shift_target(rng, x)
				rows.append({"type": "wind", "dir": signf(nx - x), "space": rng.randi_range(270, 320),
					"strength": int(lerpf(240.0, 310.0, d))})
				rows.append({"type": "gate", "x": int(nx), "gap": int(lerpf(150.0, 112.0, d) + rng.randi_range(-6, 6)),
					"space": 150, "spiked": rng.randf() < lerpf(0.2, 0.8, d)})
				x = nx
			"rhythm":
				for k in rng.randi_range(2, 3):
					var nx2 := clampf(x + rng.randf_range(-40.0, 40.0), 300.0, 420.0)
					rows.append({"type": "gate", "x": int(nx2), "gap": int(lerpf(125.0, 98.0, d)), "space": rng.randi_range(340, 380)})
					x = nx2
			"throat":
				rows.append({"type": "gate", "x": int(x), "gap": int(lerpf(130.0, 108.0, d)), "space": 400,
					"throat": int(lerpf(110.0, 190.0, d))})
			"spiked_throat":
				rows.append({"type": "gate", "x": int(x), "gap": 150, "space": 400,
					"throat": int(lerpf(80.0, 110.0, d)), "throat_spiked": true})
			"bar":
				# Tavan pattern: drift sideways under a spike ceiling, exit on the open side
				var right := rng.randf() < 0.5
				rows.append({"type": "gate", "x": 360, "gap": 160, "space": 400})
				rows.append({"type": "wind", "dir": 1 if right else -1, "space": 320, "strength": int(lerpf(300.0, 260.0, d))})
				if right:
					rows.append({"type": "bar", "x0": 40, "x1": int(lerpf(400.0, 450.0, d)), "space": 0})
					rows.append({"type": "gate", "x": 590, "gap": int(lerpf(160.0, 140.0, d)), "space": 170, "spiked": d > 0.5})
					x = 590.0
				else:
					rows.append({"type": "bar", "x0": int(lerpf(320.0, 270.0, d)), "x1": 680, "space": 0})
					rows.append({"type": "gate", "x": 130, "gap": int(lerpf(160.0, 140.0, d)), "space": 170, "spiked": d > 0.5})
					x = 130.0
			"mover":
				# a spike bar sweeps the shaft: wait for the opening, then rise through it
				rows.append({"type": "gate", "x": 360, "gap": int(lerpf(160.0, 140.0, d)), "space": 380})
				# the bar slides into slots in the walls, so the centre fully opens at each end of its sweep
				var blen := int(lerpf(160.0, 220.0, d))
				rows.append({"type": "mover", "len": blen, "x0": 40 - blen / 2, "x1": 680 + blen / 2,
					"period": int(lerpf(200.0, 140.0, d)), "phase": snappedf(rng.randf() * TAU, 0.01), "space": 250})
				rows.append({"type": "gate", "x": 360, "gap": int(lerpf(150.0, 130.0, d)), "space": 250})
				x = 360.0
			"updraft":
				# chimney narrower than a resting balloon; an updraft carries a deflated one through
				var gap := int(lerpf(104.0, 90.0, d))
				var throat := int(lerpf(120.0, 180.0, d))
				rows.append({"type": "gate", "x": int(x), "gap": gap, "space": 400, "throat": throat})
				rows.append({"type": "wind", "up": int(lerpf(820.0, 760.0, d)), "space": 110, "overlap": throat + 190})
			"jaws":
				# two spike bars close from both walls and reopen: wait, then rise through
				rows.append({"type": "gate", "x": 360, "gap": int(lerpf(160.0, 140.0, d)), "space": 380})
				rows.append_array(_jaws(int(lerpf(240.0, 200.0, d)), snappedf(rng.randf() * TAU, 0.01), 250))
				rows.append({"type": "gate", "x": 360, "gap": int(lerpf(150.0, 130.0, d)), "space": 250})
				x = 360.0
			"downdraft":
				# air pushes down: inflate to climb through it, but not into the red
				rows.append({"type": "wind", "up": -int(lerpf(380.0, 520.0, d)), "space": int(lerpf(240.0, 300.0, d))})
				rows.append({"type": "gate", "x": int(x), "gap": int(lerpf(150.0, 128.0, d)), "space": 150})
			"crosswind":
				# Ters Rüzgâr pattern: two opposing winds before an offset gate
				var nx3 := _shift_target(rng, x)
				var dir := signf(nx3 - x)
				rows.append({"type": "wind", "dir": -dir, "space": 260, "strength": 300})
				rows.append({"type": "wind", "dir": dir, "space": 260, "strength": 300})
				rows.append({"type": "gate", "x": int(nx3), "gap": int(lerpf(140.0, 118.0, d)), "space": 150, "spiked": true})
				x = nx3
		if kind == "bar":      # bring the shaft back toward the centre after an edge exit
			var back := 360.0
			rows.append({"type": "wind", "dir": signf(back - x), "space": 300, "strength": 280})
			rows.append({"type": "gate", "x": int(back), "gap": int(lerpf(150.0, 125.0, d)), "space": 150})
			x = back
	return {"name": "", "rows": rows, "seed": seed_v, "difficulty": snappedf(d, 0.01)}

## Short teaching level for a newly introduced element (hint drives the wordless tutorial).
static func intro(kind: String) -> Dictionary:
	var rows: Array = [{"type": "gate", "x": 360, "gap": 160, "space": 250}]
	match kind:
		"mover":
			rows.append({"type": "gate", "x": 360, "gap": 155, "space": 380})
			rows.append({"type": "mover", "len": 140, "x0": -30, "x1": 750, "period": 280, "phase": 0.0, "space": 250})
			rows.append({"type": "gate", "x": 360, "gap": 155, "space": 250})
			rows.append({"type": "gate", "x": 360, "gap": 150, "space": 350})
		"jaws":
			rows.append({"type": "gate", "x": 360, "gap": 155, "space": 380})
			rows.append_array(_jaws(260, 0.0, 250))
			rows.append({"type": "gate", "x": 360, "gap": 150, "space": 350})
		"downdraft":
			rows.append({"type": "wind", "up": -360, "space": 240})
			rows.append({"type": "gate", "x": 360, "gap": 150, "space": 150})
			rows.append({"type": "gate", "x": 360, "gap": 150, "space": 350})
		"updraft":
			rows.append({"type": "gate", "x": 360, "gap": 108, "space": 400, "throat": 100})
			rows.append({"type": "wind", "up": 820, "space": 110, "overlap": 290})
			rows.append({"type": "gate", "x": 360, "gap": 150, "space": 300})
			rows.append({"type": "gate", "x": 360, "gap": 100, "space": 400, "throat": 140})
			rows.append({"type": "wind", "up": 800, "space": 110, "overlap": 330})
	return {"name": "", "rows": rows, "hint": kind, "difficulty": 0.3, "intro": kind}

## Two sliding bars that meet in the middle (left closes while right closes).
static func _jaws(period: int, phase: float, space: int) -> Array:
	var l := 330
	return [
		{"type": "mover", "len": l, "x0": 40 - l, "x1": 364, "period": period, "phase": phase, "space": space},
		{"type": "mover", "len": l, "x0": 356, "x1": 680 + l, "period": period, "phase": phase + PI, "space": 0},
	]

static func _shift_target(rng: RandomNumberGenerator, x: float) -> float:
	var nx := x
	while absf(nx - x) < 110.0:
		nx = rng.randf_range(200.0, 520.0)
	return nx

static func _pick(rng: RandomNumberGenerator, weights: Dictionary) -> String:
	var total := 0.0
	for k in weights:
		total += float(weights[k])
	var r := rng.randf() * total
	for k in weights:
		r -= float(weights[k])
		if r <= 0.0:
			return k
	return weights.keys()[0]
