extends Node

var print_to_console: bool = true
var _log: Array[String] = []

func debug(msg: String) -> void:
	_write("DEBUG", msg)

func info(msg: String) -> void:
	_write("INFO", msg)

func warn(msg: String) -> void:
	_write("WARN", msg)

func error(msg: String) -> void:
	_write("ERROR", msg)

func _write(level: String, msg: String) -> void:
	var entry: String = "[%s] %.2fs  %s" % [level, Time.get_ticks_msec() / 1000.0, msg]
	_log.append(entry)
	if print_to_console:
		print(entry)

func get_log() -> Array[String]:
	return _log.duplicate()
