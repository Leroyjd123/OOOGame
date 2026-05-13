extends Node

const SAVE_PATH := "user://save_data.cfg"
const SECTION := "player"

var _config := ConfigFile.new()

func _ready() -> void:
	_load()

func _load() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK:
		_config = ConfigFile.new()

func _save() -> void:
	# Try ConfigFile first (works in most web deployments via IndexedDB)
	var err := _config.save(SAVE_PATH)
	if err != OK and OS.get_name() == "Web":
		_save_to_localstorage()

func _save_to_localstorage() -> void:
	# JavaScriptBridge fallback for cross-origin iframe contexts
	var data := {}
	for key in _config.get_section_keys(SECTION):
		data[key] = _config.get_value(SECTION, key)
	JavaScriptBridge.eval("localStorage.setItem('oof_save', JSON.stringify(%s))" % JSON.stringify(data))

func _load_from_localstorage() -> void:
	var raw = JavaScriptBridge.eval("localStorage.getItem('oof_save')", true)
	if raw == null:
		return
	var parsed = JSON.parse_string(str(raw))
	if parsed is Dictionary:
		for key in parsed:
			_config.set_value(SECTION, key, parsed[key])

func set_value(key: String, value: Variant) -> void:
	_config.set_value(SECTION, key, value)
	_save()

func get_value(key: String, default: Variant = null) -> Variant:
	return _config.get_value(SECTION, key, default)

func get_high_score(minigame: String) -> int:
	return int(get_value("high_score_" + minigame, 0))

func set_high_score(minigame: String, score: int) -> void:
	var current := get_high_score(minigame)
	if score > current:
		set_value("high_score_" + minigame, score)
