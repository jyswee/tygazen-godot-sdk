class_name TygaZenGameCenterConfig
extends Resource

@export var game_center_url := "https://tygazen.com"
@export var public_client_id := ""
@export var title_slug := ""
@export var return_url := ""
var guest_token := ""
@export var deep_link_scheme := ""
@export_range(1.0, 10.0) var claim_poll_seconds := 2.0
@export var face_sizes: Array[int] = [64, 128, 256]

@export_group("Clip telemetry")
@export var clips_proxy_url := ""
@export_range(1, 300) var clips_flush_interval_seconds := 15
@export_range(1, 200) var clips_max_batch := 100
@export var clips_verbose_logging := false
@export var clips_record := false
@export_range(5, 60) var clips_record_seconds := 30
@export_range(360, 1080) var clips_record_height := 720
@export_range(15, 60) var clips_record_fps := 30

@export_group("The persona pool")
@export var roster_proxy_url := ""
@export var avatar_proxy_url := ""

@export_group("Extensions (com.tygazen 0.4.0+)")
@export var graph_proxy_url := ""
@export var safety_proxy_url := ""
@export var progress_proxy_url := ""
@export var news_proxy_url := ""
@export var care_proxy_url := ""
@export var rooms_proxy_url := ""
@export var title_proxy_url := ""
@export var founders_proxy_url := ""
@export var wishlist_proxy_url := ""
@export var reviews_proxy_url := ""
@export var profile_proxy_url := ""
@export var presence_proxy_url := ""
@export var presence_channel_prefix := ""

@export_group("Sign-in handoff")
@export var handoff_url := ""

@export_group("Behaviour")
@export var provision_on_game_center := false

var player_token: Callable = Callable()

func base_url() -> String:
	return game_center_url.strip_edges().trim_suffix("/")
