extends Node
var failures:Array[String]=[]
var checks:=0
func _ready() -> void:call_deferred("run")
func check(value:bool,caption:String) -> void:
	checks+=1
	if not value:failures.append(caption)
	print("STICKER_UI ","PASS " if value else "FAIL ",caption)
func frames() -> void:
	for i in range(4):await get_tree().process_frame
func seed_editor() -> void:
	var editor=Computer.skin_editor
	editor.reset();editor.item_id="inv.fixture";editor.tab="native"
	editor.base={"item":{"id":"inv.fixture","name":"AK-47 | 红线","def":7,"paint":282,"wear":.2,"seed":321},"revision":0,"expected_hash":"fixture"}
	editor.appearance={"paint":282,"wear":.2,"seed":321}
	editor.finishes=[{"paint":282,"name":"AK-47 | 红线"}];editor.catalog_loaded=true;editor.tools_info={"enabled":true}
	editor.tools_item={"editable":true,"expected_hash":"fixture","revision":0,"model":{"x_min":-.4,"x_max":.6,"y_min":-.03,"y_max":.22,"schema_count":4,"rotation_min":-180,"rotation_max":180}}
	editor.proposal={"def":1912,"name":"印花 | TYLOO | 2018年伦敦锦标赛","name_en":"Sticker | Tyloo | London 2018"}
	editor.collection={"sketches":[{"id":"sketch","name":"我的签名","strokes":[[[.1,.2],[.7,.8]]],"backing":"gold"}]}

func run() -> void:
	if not "--no-service" in OS.get_cmdline_user_args():get_tree().quit(2);return
	CareerBridge.set_process(false);Computer.set_process(false);Phone.set_process(false)
	CareerBridge.context={"calendar":{"revision":0},"start":{"creation_required":false},"skins":{"inventory":[]}}
	for size in [Vector2i(960,540),Vector2i(1440,1000)]:
		get_window().size=size;seed_editor();Computer.open_app("skin_editor")
		var editor=Computer.skin_editor
		for i in range(6):editor.add_sticker(editor.proposal)
		check(editor.stickers.size()==5,"five slot maximum "+str(size))
		editor.active=1;editor.change("rotation",35.0)
		check(editor.stickers[1].rotation==35.0 and editor.stickers[0].rotation==0.0,"selected slot only")
		editor.link_text="https://buff.163.com/goods/911299"
		Computer._context_changed();check(editor.link_text.ends_with("911299"),"poll keeps input draft")
		await frames()
		check(Computer.content.get_global_rect().end.x<=Computer.panel.get_global_rect().end.x,"native panel fits "+str(size))
		editor.tab="custom";editor.placements=[{"id":"sketch","x":.5,"y":.5,"rotation":20.0,"scale":.3}];editor.selected_custom=0;Computer._rebuild();await frames()
		check(Computer.content.find_child("HandwrittenLayout",true,false)!=null,"custom layout present")
		check(Computer.content.get_global_rect().end.x<=Computer.panel.get_global_rect().end.x,"custom panel fits")
		editor.tab="appearance";Computer._rebuild();await frames()
		check(Computer.content.get_global_rect().end.x<=Computer.panel.get_global_rect().end.x,"appearance panel fits")
		Computer.memories.data={"autographs":[],"sketches":[],"photos":[],"memories":[]};Computer.memories.tab="sketch"
		Computer._navigate("memories");await frames()
		var board=Computer.content.find_child("Handwriting_sketch",true,false)
		check(board!=null,"drawing canvas rendered")
		board.strokes.append([[.1,.2],[.7,.8]]);Computer._rebuild();await frames()
		check(Computer.memories.drafts.sketch.size()==1,"drawing retained on rebuild")
		Computer.reset_career_views();Phone.reset_career_views()
		check(editor.base.is_empty() and editor.item_id.is_empty() and Computer.memories.drafts.is_empty(),"save switch clears edit and signature state")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--preview-fixtures="):
			var recipes=JSON.parse_string(FileAccess.get_file_as_string(arg.trim_prefix("--preview-fixtures=")))
			for recipe in recipes:
				var viewer=preload("res://scripts/weapon_preview.gd").new();viewer.recipe=recipe;add_child(viewer);await frames()
				check(viewer.mesh_count>0,"decoded model loads "+str(recipe.model.get_file()))
				viewer.queue_free();await frames()
	print("STICKER_UI RESULT ",checks," checks ",failures.size()," failures")
	if "--interactive" in OS.get_cmdline_user_args():seed_editor();Computer.open_app("skin_editor");return
	get_tree().quit(0 if failures.is_empty() else 1)
