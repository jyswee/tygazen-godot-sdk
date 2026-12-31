class_name TygaZenTitleCopy
extends RefCounted

const WISHLIST_KEYS := ["kicker", "heading", "lead", "memberLead", "hint", "mapLabel", "field", "plantOn", "handlePh",
	"emailPh", "submit", "sending", "sent", "sentTo", "already", "badEmail", "badHandle", "failed", "offline", "resting",
	"linkBad", "note", "dashKicker", "position", "numbered", "grow", "copy", "copied", "shareNote", "next", "allDone",
	"seeAll", "recentre", "you", "founder", "close", "peopleHead", "peopleNone", "peopleMore", "shipped", "unshipped",
	"soon", "metaBranch", "metaDream", "metaShipped",
	"retry", "unreadable", "stale", "peopleLoading", "peopleFailed", "peopleEnd", "peopleShowMore"]
const KINDS := ["dream", "world", "mode", "mechanic", "feature", "content", "branch", "harvester", "root"]
const FOUNDERS_KEYS := ["kicker", "title", "sub", "one", "many", "recruiter", "since", "more", "retry", "offline",
	"unreadable", "empty", "cta", "ctaNote", "closed",
	"loadingMore", "moreFailed", "end"]

static var _slot: RegEx
static var _bold: RegEx

var _defaults: Dictionary
var _served: Dictionary
var _vars: Dictionary
var _words: Callable

static func fill(_l0: String, _l1: Dictionary) -> String:
	if _l0.is_empty() or not _l0.contains("{"):
		return _l0
	if _slot == null:
		_slot = RegEx.create_from_string("\\{(\\w+)\\}")
	var _l2 := ""
	var _l3 := 0
	for _l4 in _slot.search_all(_l0):
		_l2 += _l0.substr(_l3, _l4.get_start() - _l3)
		var _l5 := _l4.get_string(1)
		_l2 += str(_l1[_l5]) if _l1.has(_l5) and _l1[_l5] != null else _l4.get_string()
		_l3 = _l4.get_end()
	return _l2 + _l0.substr(_l3)

static func n(_l0: int) -> String:
	return TygaZenSdkView.n0(_l0)

static func seq(_l0: int) -> String:
	return str(_l0) if _l0 > 0 else "—"

static func plain_bb(_l0: String) -> String:
	return _l0.replace("[", "[lb]")

static func bold(_l0: String, _l1: String) -> String:
	if _l0.is_empty():
		return _l0
	if _bold == null:
		_bold = RegEx.create_from_string("</?b>")
	var _l2 := ""
	var _l3 := 0
	for _l4 in _bold.search_all(_l0):
		_l2 += plain_bb(_l0.substr(_l3, _l4.get_start() - _l3))
		_l2 += ("[color=%s][b]" % _l1) if _l4.get_string() == "<b>" else "[/b][/color]"
		_l3 = _l4.get_end()
	return _l2 + plain_bb(_l0.substr(_l3))

static func served_map(_l0: Variant, _l1: Array, _l2: bool) -> Dictionary:
	var _l3 := {}
	if not (_l0 is Dictionary):
		return _l3
	for _l4 in _l1:
		var _l5: Variant = _l0.get(_l4)
		if _l5 is String and not _l5.strip_edges().is_empty():
			_l3[_l4] = _l5
	if _l2 and _l0.get("kinds") is Dictionary:
		for _l4 in KINDS:
			var _l5: Variant = _l0["kinds"].get(_l4)
			if _l5 is String and not _l5.strip_edges().is_empty():
				_l3["kinds." + _l4] = _l5
	return _l3

static func wishlist_defaults(_l0: String) -> Dictionary:
	var _l1 := _l0.to_lower()
	return {
		"kicker": "Wishlist now", "heading": "Join the wishlist",
		"lead": "Be first in. Confirm once, no account needed.",
		"memberLead": "You are signed in: one tap and we mail your confirm link to your own address.",
		"hint": "Click a node to vote · drag to pan · scroll to zoom",
		"mapLabel": "{title} wishlist map",
		"field": "the whole map", "plantOn": "Voting on:",
		"handlePh": _l0 + " name (optional)", "emailPh": "you@example.com", "submit": "Wishlist",
		"sending": "Sending your confirmation…",
		"sent": "Check your inbox and click the confirm link to add your vote.",
		"sentTo": "Check {masked} and click the confirm link to add your vote.",
		"already": "You're already on the list.",
		"badEmail": "That email does not look right. Check it and try again.",
		"badHandle": _l0 + " names use letters, digits, spaces and dashes (24 at most).",
		"failed": "Something went wrong. Try again shortly.",
		"offline": "Network hiccup. Try again shortly.",
		"resting": "The map is resting. The wishlist still works: drop your email.",
		"linkBad": "That confirmation link is invalid or expired. Try wishlisting again.",
		"note": "Double opt-in. One email to confirm, then only news that matters. We never show your email.",
		"dashKicker": "You're on the list",
		"position": "Queue position #{seq}", "numbered": _l0 + " #{seq}",
		"grow": "Grow your branch. Every " + _l1 + " you recruit joins under you.",
		"copy": "Copy", "copied": "Copied",
		"shareNote": "Share your link to help hit the next milestone.",
		"next": "Next:", "allDone": "All milestones unlocked!",
		"seeAll": "See all", "recentre": "Recentre", "you": "You", "founder": "Founder", "close": "Close",
		"peopleHead": _l0 + "s · {n}", "peopleNone": "No one here yet. Be the first.",
		"peopleMore": "Showing the newest {shown} of {total}",
		"shipped": "In the game", "unshipped": "Not built yet · vote", "soon": "SOON",
		"metaBranch": "Its parts are open on the map now. <b>Pick one</b> to vote on it.",
		"metaDream": "Vote here to <b>bring this wish into the game</b>.",
		"metaShipped": "Vote here to back this part of the game.",
		"retry": "Retry", "unreadable": "The wishlist could not be read right now.",
		"stale": "Showing the last count read. It may be out of date.",
		"peopleLoading": "Loading more", "peopleFailed": "More could not be loaded.", "peopleEnd": "That's everyone so far.",
		"peopleShowMore": "Show more",
		"kinds.dream": "Dream wish", "kinds.world": "World", "kinds.mode": "Game mode", "kinds.mechanic": "Mechanic",
		"kinds.feature": "Feature", "kinds.content": "Content", "kinds.branch": "Category", "kinds.harvester": _l0,
		"kinds.root": "The whole map",
	}

static func founders_defaults(_l0: String, _l1: String) -> Dictionary:
	var _l2 := "this game" if _l0.is_empty() else _l0
	var _l3 := _l1.to_lower()
	return {
		"kicker": "Early supporters · on Tygazen",
		"title": _l2.to_upper() + " " + _l1.to_upper() + "S",
		"sub": "Everyone who wishlisted " + _l2 + " before launch, first " + _l3 + "s first. " + _l1 + " status belongs to your Tygazen, so it follows you to every game on the network.",
		"one": _l1, "many": _l1 + "s", "recruiter": "Recruiter", "since": "Since", "more": "Show more", "retry": "Retry",
		"offline": "You are offline. The " + _l3 + "s come back when you do.",
		"unreadable": "The " + _l3 + "s wall could not be read right now.",
		"empty": "No " + _l3 + "s yet. Wishlist before launch to be one.",
		"cta": "Join the wishlist",
		"ctaNote": "Confirm your wishlist before launch and you are a " + _l1 + " of " + _l2 + ". Bring 3 or more people with your link and you are a Recruiter.",
		"closed": _l2 + " has launched: the " + _l3 + "s are final.",
		"loadingMore": "Loading more", "moreFailed": "More could not be loaded.", "end": "That's everyone so far.",
	}

static func wishlist(_l0: String, _l1: String, _l2: Variant, _l3: Callable = Callable()) -> TygaZenTitleCopy:
	return TygaZenTitleCopy.new(wishlist_defaults(_l1), served_map(_l2, WISHLIST_KEYS, true), _l0, _l1, _l3)

static func founders(_l0: String, _l1: String, _l2: Variant, _l3: Callable = Callable()) -> TygaZenTitleCopy:
	return TygaZenTitleCopy.new(founders_defaults(_l0, _l1), served_map(_l2, FOUNDERS_KEYS, false), _l0, _l1, _l3)

func _init(_l0: Dictionary = {}, _l1: Dictionary = {}, _l2 := "", _l3 := "", _l4: Callable = Callable()) -> void:
	_defaults = _l0
	_served = _l1
	_words = _l4
	_vars = {"noun": _l3, "title": _l2}

func has_served() -> bool:
	return not _served.is_empty()

func _raw(_l0: String) -> Array:
	var _l1: Variant = _defaults.get(_l0)
	if _words.is_valid() and _l1 != null:
		var _l2: Variant = _words.call(_l1)
		if _l2 != null and not str(_l2).is_empty() and str(_l2) != str(_l1):
			return [str(_l2), false]
	if _served.has(_l0):
		return [fill(str(_served[_l0]), _vars), true]
	return [_l1, false]

func line(_l0: String, _l1: Variant = null, _l2 := false, _l3: Dictionary = {}) -> String:
	if _l1 != null and str(_l1) != "":
		return fill(str(_l1), _l3) if not _l3.is_empty() else str(_l1)
	var _l4 := _raw(_l0)
	if _l4[0] == null:
		return ""
	var _l5: String = _l4[0]
	if not _l3.is_empty():
		_l5 = fill(_l5, _l3)
	return _l5.to_upper() if _l2 else _l5

func markup(_l0: String, _l1: String) -> String:
	var _l2 := _raw(_l0)
	return bold(str(_l2[0]) if _l2[0] != null else "", _l1)
