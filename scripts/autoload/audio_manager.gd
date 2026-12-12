extends Node
## Manages pooled 2D/UI sound effects using preloaded CC0 Kenney WAV assets.

const SFX_PATHS: Dictionary = {
	"ui_click": "res://assets/audio/sfx/ui_click.wav",
	"ui_select": "res://assets/audio/sfx/ui_select.wav",
	"ui_open": "res://assets/audio/sfx/ui_open.wav",
	"ui_close": "res://assets/audio/sfx/ui_close.wav",
	"hotbar_switch": "res://assets/audio/sfx/hotbar_switch.wav",
	"dialogue_blip": "res://assets/audio/sfx/dialogue_blip.wav",
	"action_error": "res://assets/audio/sfx/action_error.wav",
	"till_soil": "res://assets/audio/sfx/till_soil.wav",
	"plant_seed": "res://assets/audio/sfx/plant_seed.wav",
	"water_splash": "res://assets/audio/sfx/water_splash.wav",
	"harvest_pop": "res://assets/audio/sfx/harvest_pop.wav",
	"forage_pop": "res://assets/audio/sfx/forage_pop.wav",
	"coin_sell": "res://assets/audio/sfx/coin_sell.wav",
	"quest_complete": "res://assets/audio/sfx/quest_complete.wav",
	"rank_up": "res://assets/audio/sfx/rank_up.wav",
	"shrine_bell": "res://assets/audio/sfx/shrine_bell.wav"
}

const POOL_SIZE := 10
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _next_idx: int = 0
var muted: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key: String in SFX_PATHS:
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_streams[key] = load(path)
	for i: int in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)


func play_sfx(key: String, pitch_jitter: float = 0.05, volume_db: float = -6.0) -> void:
	if muted or not _streams.has(key) or _players.is_empty():
		return
	var p: AudioStreamPlayer = _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = _streams[key]
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.play()
