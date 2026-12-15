# TygaZen SDK for Godot

TygaZen for Godot 4.6 games: the sign-up wizard, the player's face and 3D avatar, clip telemetry and the persona
pool. One addon, one autoload, GDScript.

## Before you start: access from TYGA.GAMES

The SDK is free to download, but it does nothing for a game the game center doesn't know. **Contact
[tyga.games](https://tyga.games) to register your title.** You get:

- **a title slug** (`title_slug`), which every call carries;
- your game's **sign-in return addresses** registered (`return_url`);
- **a game key (`vgk_…`) for YOUR SERVER**, never for the game build. Your backend holds it and forwards the calls
  that need it (clips, the persona pool, faces by handle, progress and clans, news, the sign-in code exchange).

The sign-up wizard, the player's own face and the wishlist run without a key. **A key in the build is refused:** the release gate
fails any export that contains one.

## Install

1. Copy `addons/tygazen/` into your project and enable **TygaZen** under Project → Plugins. That registers the
   `TygaZen` autoload and the release gate.
   If nothing has opened the project in the editor yet (a `godot --headless --import` first, a CI checkout), open it in
   the editor once, or add `TygaZen="*res://addons/tygazen/tygazen.gd"` under `[autoload]` in `project.godot`.
2. Create a `TygaZenGameCenterConfig` with your `title_slug`.

```gdscript
func _ready() -> void:
	var cfg := TygaZenGameCenterConfig.new()
	cfg.title_slug = "mygame"                           # from TYGA.GAMES
	TygaZen.Init(cfg)                                   # once, at boot; a TygaZenTheme is optional
	TygaZen.Signup.Show(func(player) -> void: pass)     # the wizard; player is null when dismissed
	$Face.texture = TygaZen.Avatar.Mine() if TygaZen.Avatar.Mine() else TygaZen.Avatar.Placeholder()
	TygaZen.sign_in_code.connect(func(player, code: String) -> void:
		my_backend.exchange_sign_in_code(code))         # your server redeems it with its key
```

## At a glance

| Group | What it does |
|---|---|
| `TygaZen.Signup` | the sign-up wizard (`Show`, `Edit`, `PasteCode`) and its parts for your own screens |
| `TygaZen.Session` | the signed-in player (`Current()`, `SignOut()`), the sign-in return leg |
| `TygaZen.Avatar` | faces (`Mine()`, `Get(handle)`, `Placeholder()`), the avatar editor (`OpenEditor`), the 3D body (`Body`) |
| `TygaZen.Events` | `faceChanged`, `signedIn`, `signedOut`, `signInCode` (also as signals on the autoload) |
| `TygaZen.Clips` | clip-moment telemetry through your server |
| `TygaZen.Roster` | the persona pool through your server |
| `TygaZen.Wishlist` | your pre-launch list: `Signup(email, opts)`, `Count()`, `Tree(node)`, `Me(id)`; no key needed |
| `TygaZen.Graph`, `Progress`, `News`, `Care`, `Rooms`, `Presence` | friends, boards and clans (draw a row with `Progress.ShownName(row)`), news, care, rooms and presence, through your server |

`TygaZenTheme` styles the wizard to your game: colours, fonts, corner radii, art slots, your own words for every
string (`words`), and click and refuse sounds.

Questions and access: [tyga.games](https://tyga.games).
