class_name TygaZenPlayersClient
extends RefCounted

const MODULE := "players"
const PREFIX := "/api/v1/players"
const NOT_CONFIGURED := "players-not-configured"
const NOT_CONFIGURED_DETAIL := "set TygaZenGameCenterConfig.care_proxy_url to your backend (Players reads /api/v1/players/* " \
	+ "through the same proxy as Care and Founders), or pass a game key from editor / server tooling only. A key must " \
	+ "never ship in a player build."
const EXACTLY_ONE := "device-or-realtime-required"
const EXACTLY_ONE_DETAIL := "pass exactly one of device or realtime"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func verified(_l0: String, _l1 := "") -> TygaZenPlayerWho:
	if _l0.is_empty():
		return TygaZenPlayerWho.refused("personaKey-required")
	if not configured(_l1):
		return TygaZenPlayerWho.refused(NOT_CONFIGURED, NOT_CONFIGURED_DETAIL)
	return await _read("/" + TygaZenExtensionTransport.esc(_l0) + "/verified", _l1)

func resolve(_l0: Variant = null, _l1: Variant = null, _l2 := "") -> TygaZenPlayerWho:
	var _l3 := "" if _l0 == null else str(_l0)
	var _l4 := "" if _l1 == null else str(_l1)
	if _l3.is_empty() == _l4.is_empty():
		return TygaZenPlayerWho.refused(EXACTLY_ONE, EXACTLY_ONE_DETAIL)
	if not configured(_l2):
		return TygaZenPlayerWho.refused(NOT_CONFIGURED, NOT_CONFIGURED_DETAIL)
	var _l5 := ("device=" + TygaZenExtensionTransport.esc(_l3)) if not _l3.is_empty() \
		else ("realtime=" + TygaZenExtensionTransport.esc(_l4))
	return await _read("/resolve?" + _l5, _l2)

func configured(_l0 := "") -> bool:
	if client == null or client.config == null:
		return false
	if TygaZenClipsRuntime.tooling_allowed() and not _l0.strip_edges().is_empty():
		return true
	return not client.config.care_proxy_url.strip_edges().is_empty() \
		or not TygaZenClipsRuntime.tooling_game_key().is_empty()

func _read(_l0: String, _l1: String) -> TygaZenPlayerWho:
	var _l2: Dictionary = await TygaZenExtensionTransport.fetch(client, MODULE, client.config.care_proxy_url, PREFIX, _l0,
		"", HTTPClient.METHOD_GET, _l1)
	return TygaZenPlayerWho.from_envelope(_l2)
