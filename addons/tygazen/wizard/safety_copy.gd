class_name TygaZenSafetyCopy
extends RefCounted

const REASONS := [
	["harassment", "Harassment or bullying"],
	["hate", "Hate speech"],
	["sexual", "Sexual content"],
	["spam", "Spam or scam"],
	["cheating", "Cheating"],
	["impersonation", "Pretending to be someone else"],
	["other", "Something else"],
	["child_safety", "A child is at risk"],
	["illegal", "Illegal content"],
]

const REPORT_CLAN := "Report clan"
const CANCEL := "Cancel"
const OFFLINE := "You are offline"
const RETRY := "Retry"
const URGENT_HELP := "Goes straight to our safety team."
const NEXT := "Next"
const BACK := "Back"
const NOTE_PLACEHOLDER := "Anything we should know (optional)"
const SEND := "Send report"
const THANKS := "Thanks. We review every report within 24 hours."
const DONE := "Done"
const LIST_TITLE := "Blocked players"
const LIST_EMPTY := "You have not blocked anyone."
const LIST_UNREADABLE := "Your blocked players could not be read right now."
const SOMEONE := "A Tygazen"
const UNBLOCK_SHORT := "Unblock"
const CLOSE := "Close"
const NOTE_MAX := 500
const FAILED_DEFAULT := "Something went wrong. Try again."
const FAILED := {
	"transport": "Could not reach Tygazen. Check your connection and try again.",
	"block_limit": "You have blocked as many players as you can (500). Unblock someone first.",
	"member_banned": "Your account cannot send reports right now.",
	"unknown_member": "That player could not be found.",
	"unknown_clan": "That clan could not be found.",
	"cannot_report_self": "You cannot report yourself.",
	"cannot_block_self": "You cannot block yourself.",
	"guest_unverified": "Confirm your email first: open the link we sent you.",
	"gamecenter_unavailable": "Tygazen is busy right now. Try again in a minute.",
}

static func urgent(_l0: String) -> bool:
	return _l0 == "child_safety" or _l0 == "illegal"

static func reason_label(_l0: String) -> String:
	for _l1 in REASONS:
		if _l1[0] == _l0:
			return _l1[1]
	return ""

static func reason_keys() -> Array[String]:
	var _l0: Array[String] = []
	for _l1 in REASONS:
		_l0.append(_l1[0])
	return _l0

static func target_name(_l0: TygaZenSafetyTarget) -> String:
	if _l0 == null:
		return "this player"
	if _l0.is_clan():
		var _l1 := ("" if _l0.tag.is_empty() else "[" + _l0.tag + "]") \
			+ ("" if _l0.name.is_empty() else ("" if _l0.tag.is_empty() else " ") + _l0.name)
		return "this clan" if _l1.is_empty() else _l1
	return "this player" if _l0.handle.is_empty() else _l0.handle

static func report(_l0: String) -> String:
	return "Report " + _l0

static func block(_l0: String) -> String:
	return "Block " + _l0

static func unblock(_l0: String) -> String:
	return "Unblock " + _l0

static func block_confirm(_l0: String) -> String:
	return "Block " + _l0

static func why(_l0: String) -> String:
	return "Why are you reporting " + _l0 + "?"

static func also_block(_l0: String) -> String:
	return "Also block " + _l0

static func block_ask(_l0: String) -> String:
	return "Block " + _l0 + "? You will not see their challenges, invites or chat in any Tygazen game. They are not told."

static func blocked_done(_l0: String) -> String:
	return _l0 + " is blocked."

static func unblocked_done(_l0: String) -> String:
	return _l0 + " is unblocked."

static func no_widow(_l0: String) -> String:
	if _l0.is_empty():
		return _l0
	var _l1 := _l0.rfind(" ")
	return _l0.substr(0, _l1) + " " + _l0.substr(_l1 + 1) if _l1 > 0 else _l0

static func count_line(_l0: int) -> String:
	return "%d blocked %s" % [_l0, "player" if _l0 == 1 else "players"]

static func failure_line(_l0: Variant) -> String:
	if _l0 == null or str(_l0).is_empty():
		return FAILED_DEFAULT
	var _l1 := str(_l0)
	var _l2 := _l1.find(": ")
	var _l3 := _l1.substr(_l2 + 2).strip_edges() if _l2 >= 0 else _l1.strip_edges()
	if FAILED.has(_l3):
		return FAILED[_l3]
	if _l1.begins_with("http 0") or _l1 == "transport":
		return FAILED["transport"]
	return FAILED_DEFAULT
