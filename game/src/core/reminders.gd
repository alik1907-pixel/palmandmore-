class_name Reminders
extends RefCounted
## Pure scheduling rule for local reminders (Platform.schedule_reminders uses it).
## Next day at the player's usual hour (kept within 10:00–20:59) plus one gentle
## nudge three days later at 18:00. Never at night, never more than two pending.

static func plan(now: Dictionary, streak: int) -> Array:
	var sec_today := int(now.hour) * 3600 + int(now.minute) * 60 + int(now.second)
	var to_midnight := 86400 - sec_today
	var hour := clampi(int(now.hour), 10, 20)
	var first := to_midnight + hour * 3600 + int(now.minute) * 60
	var key := "notif_streak" if streak > 0 else "notif_daily"
	return [
		{"id": 1, "delay": first, "key": key, "args": [streak] if streak > 0 else []},
		{"id": 2, "delay": to_midnight + 2 * 86400 + 18 * 3600, "key": "notif_comeback", "args": []},
	]
