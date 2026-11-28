class_name TygaZenCountries

const LIST: Array[Array] = [
	["", "Prefer not to say"], ["AR", "Argentina"], ["AU", "Australia"], ["AT", "Austria"], ["BE", "Belgium"],
	["BR", "Brazil"], ["CA", "Canada"], ["CL", "Chile"], ["CN", "China"], ["CO", "Colombia"], ["CZ", "Czechia"],
	["DK", "Denmark"], ["EG", "Egypt"], ["FI", "Finland"], ["FR", "France"], ["DE", "Germany"], ["GR", "Greece"],
	["HK", "Hong Kong"], ["HU", "Hungary"], ["IN", "India"], ["ID", "Indonesia"], ["IE", "Ireland"], ["IL", "Israel"],
	["IT", "Italy"], ["JP", "Japan"], ["KE", "Kenya"], ["MY", "Malaysia"], ["MX", "Mexico"], ["MA", "Morocco"],
	["NL", "Netherlands"], ["NZ", "New Zealand"], ["NG", "Nigeria"], ["NO", "Norway"], ["PK", "Pakistan"],
	["PE", "Peru"], ["PH", "Philippines"], ["PL", "Poland"], ["PT", "Portugal"], ["RO", "Romania"],
	["SA", "Saudi Arabia"], ["SG", "Singapore"], ["ZA", "South Africa"], ["KR", "South Korea"], ["ES", "Spain"],
	["SE", "Sweden"], ["CH", "Switzerland"], ["TW", "Taiwan"], ["TH", "Thailand"], ["TR", "Türkiye"],
	["UA", "Ukraine"], ["AE", "United Arab Emirates"], ["GB", "United Kingdom"], ["US", "United States"],
	["VN", "Vietnam"],
]

const FLAG_DIR := "res://addons/tygazen/wizard/flags/"

static func name_of(_l0: String) -> String:
	for _l1 in LIST:
		if _l1[0] == _l0:
			return _l1[1]
	return ""

static func flag(_l0: String) -> Texture2D:
	if _l0.is_empty():
		return null
	var _l1 := FLAG_DIR + _l0.to_lower() + ".png"
	if not ResourceLoader.exists(_l1):
		return null
	return load(_l1)
