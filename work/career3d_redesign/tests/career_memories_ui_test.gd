extends Node

var failures: Array[String] = []

func _ready() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func run() -> void:
	if not "--no-service" in OS.get_cmdline_user_args():
		get_tree().quit(2)
		return
	CareerBridge.set_process(false)
	Computer.set_process(false)
	Phone.set_process(false)
	CareerBridge.context = {"calendar": {"revision": 0}, "start": {"creation_required": false}, "skins": {"inventory": []}}
	check(not Computer.PAGES.has("skin_editor"), "Removed weapon editor must have no page")
	check(Computer.PAGES.has("market") and Computer.PAGES.has("workshop"), "Keep market and extension workshop")
	check(Computer.PAGES.has("memories") and Phone.PAGES.has("memories"), "Keep computer and phone keepsakes")
	for window_size in [Vector2i(960, 540), Vector2i(1440, 1000)]:
		get_window().size = window_size
		Computer.memories.data = {"autographs": [], "sketches": [], "photos": [], "memories": []}
		Computer.memories.tab = "sketch"
		Computer.open_app("memories")
		for tick in range(4):
			await get_tree().process_frame
		var board = Computer.content.find_child("Handwriting_sketch", true, false)
		check(board != null, "Drawing canvas opens")
		if board:
			board.strokes.append([[.1, .2], [.7, .8]])
			Computer._rebuild()
			check(Computer.memories.drafts.sketch.size() == 1, "Draft survives a repaint")
		Computer.reset_career_views()
		Phone.reset_career_views()
		check(Computer.memories.drafts.is_empty(), "Switching saves clears the draft")
	print("STANDARD_UI failures=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)
