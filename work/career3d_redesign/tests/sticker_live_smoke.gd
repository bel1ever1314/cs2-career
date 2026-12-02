extends Node
func _ready() -> void:
	if not "--sticker-smoke" in OS.get_cmdline_user_args():get_tree().quit(2);return
	add_child(load("res://bedroom.tscn").instantiate())
	while not CareerBridge.connected:await get_tree().process_frame
	Computer.present("bedroom")
	Computer.skin_editor.open("inv.qa")
