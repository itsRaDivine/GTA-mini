extends Node
## Tiny "black box": remembers the last startup stage in user://diag.txt so that
## if the game crashes, the next launch can say where it stopped.

const PATH := "user://diag.txt"

var previous := ""
var safe := false
var autostart := false

func _enter_tree() -> void:
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			previous = f.get_as_text().strip_edges()
	stage("launch")

func stage(name: String) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(name)
		f.close()

func crashed_last_time() -> bool:
	return previous != "" and previous != "ok" and previous != "boot_menu" and previous != "launch"
