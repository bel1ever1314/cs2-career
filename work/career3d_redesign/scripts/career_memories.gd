extends RefCounted
const UI = preload("res://scripts/computer_ui.gd")
const Handwriting = preload("res://scripts/handwriting_canvas.gd")
var host:Node
var data:Dictionary={}
var tab:="major"
var requested:=false
var failed:=false
var notice:=""
var drafts:Dictionary={}
var sketch_name:="我的亲笔贴纸"
var backing:="transparent"
var caption:=""
var confirming:=""
var photographer:Node
func attach(value:Node) -> void:host=value
func reset() -> void:
	data.clear();drafts.clear();requested=false;failed=false;notice="";confirming="";caption="";tab="major"
func active() -> bool:return is_instance_valid(host) and host.screen.visible and host.active_page=="memories"
func fetch() -> void:
	if requested:return
	requested=true;CareerBridge._send("/api/3d/memories",{},false)
func render(parent:Node) -> void:
	UI.label(parent,"签名与生涯收藏",23)
	var tabs:=HFlowContainer.new();parent.add_child(tabs)
	for t in [["major","Major 签名"],["sketch","亲笔贴纸"],["album","照片与记忆"]]:
		host._button(tabs,t[1],func():tab=t[0];confirming="";host._rebuild(),false)
	if data.is_empty():
		UI.label(parent,notice if failed else "正在读取收藏…",14,UI.MUTED)
		if failed:host._button(parent,"重试",func():failed=false;requested=false;fetch(),false)
		else:fetch()
		return
	if tab=="major":major(parent)
	elif tab=="sketch":sketch(parent)
	else:album(parent)
	UI.label(parent,notice,13,UI.MUTED)
func board(parent:Node,key:String,strokes:Array,readonly:bool=false) -> Control:
	var canvas=Handwriting.new();canvas.name="Handwriting_"+key.validate_node_name();canvas.strokes=strokes;canvas.readonly=readonly;canvas.backing=backing if key=="sketch" else "paper";parent.add_child(canvas)
	if not readonly:
		var row:=HFlowContainer.new();parent.add_child(row)
		host._button(row,"撤销一笔",canvas.undo_stroke,false);host._button(row,"重做",canvas.redo_stroke,false);host._button(row,"清空重写",canvas.clear_strokes,false)
	return canvas
func major(parent:Node) -> void:
	UI.label(parent,"随队进入 Major 正赛后，亲手签署这一届的纪念贴纸，永久保留当时的队伍和选手身份。仅在生涯内展示。",13,UI.MUTED)
	if data.autographs.is_empty():UI.label(parent,"目前没有待签邀请或收藏。",16)
	for r in data.autographs:
		var box:=UI.card(parent);UI.label(box,str(r.event),19);UI.label(box,"%s · %s · %s"%[r.year,r.team,r.player],13,UI.MUTED)
		if r.get("strokes") is Array:
			board(box,str(r.id),r.strokes,true);UI.label(box,"已永久收藏 · "+str(r.get("signed_date","")),12,UI.MUTED)
		else:
			if not drafts.has(r.id):drafts[r.id]=[]
			board(box,str(r.id),drafts[r.id])
			if confirming==str(r.id):
				UI.label(box,"确认后不再重签，请检查上面的亲笔内容。",13)
				host._button(box,"确认签署并永久收藏",func():send("sign",{"id":r.id,"strokes":drafts[r.id]}))
				host._button(box,"返回修改",func():confirming="";host._rebuild(),false)
			else:host._button(box,"收藏这份签名",func():confirming=str(r.id);host._rebuild(),false)
func sketch(parent:Node) -> void:
	UI.label(parent,"亲笔画下自己的标记。这类贴纸用于生涯收藏展示；CS2 游戏内贴纸请在库存外观编辑器选择原生贴纸。",13,UI.MUTED)
	var box:=UI.card(parent)
	var field:=LineEdit.new();UI.line_edit(field);field.text=sketch_name;field.max_length=40;field.text_changed.connect(func(v:String):sketch_name=v);box.add_child(field)
	var picker:=OptionButton.new();UI.dark_options(picker)
	var ids:=["transparent","paper","gold","dark"]
	for name in ["透明底板","纸白底板","金色底板","深色底板"]:picker.add_item(name)
	picker.select(ids.find(backing));box.add_child(picker)
	if not drafts.has("sketch"):drafts.sketch=[]
	var canvas=board(box,"sketch",drafts.sketch)
	picker.item_selected.connect(func(i:int):backing=ids[i];canvas.backing=backing;canvas.queue_redraw())
	host._button(box,"收入亲笔贴纸收藏",func():send("sketch",{"name":sketch_name,"backing":backing,"strokes":drafts.sketch}))
	for r in data.sketches:
		var saved:=UI.card(parent);UI.label(saved,str(r.name),17);var view=board(saved,str(r.id),r.strokes,true);view.backing=str(r.backing);UI.label(saved,str(r.date),12,UI.MUTED)
func album(parent:Node) -> void:
	var box:=UI.card(parent);UI.label(box,"记录眼前的职业生活",18)
	var field:=LineEdit.new();UI.line_edit(field);field.placeholder_text="照片说明";field.text=caption;field.max_length=100;field.text_changed.connect(func(v:String):caption=v);box.add_child(field)
	host._button(box,"拍照并收入相册",capture,false)
	for r in data.photos:
		var saved:=UI.card(parent);UI.label(saved,str(r.caption) if not str(r.caption).is_empty() else str(r.date),17)
		var image:=Image.new();var encoded:=str(r.image).trim_prefix("data:image/png;base64,")
		if image.load_png_from_buffer(Marshalls.base64_to_raw(encoded))==OK:
			var view:=TextureRect.new();view.texture=ImageTexture.create_from_image(image);view.custom_minimum_size.y=190;view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;saved.add_child(view)
		UI.label(saved,str(r.date)+" · "+str(r.team),12,UI.MUTED)
	UI.label(parent,"生涯记忆",18)
	var history:Array=data.memories.duplicate();history.reverse()
	for item in history:
		var text:=str(item) if item is String else str(item.get("text",item.get("msg",item.get("title",""))))
		if not text.is_empty():UI.label(parent,text,13,UI.MUTED)
func capture() -> void:
	if CareerBridge.busy:return
	Computer.screen.hide();Phone.screen.hide()
	await host.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image:=host.get_viewport().get_texture().get_image()
	var factor:=minf(1.0,minf(1280.0/image.get_width(),720.0/image.get_height()))
	image.resize(maxi(1,int(image.get_width()*factor)),maxi(1,int(image.get_height()*factor)),Image.INTERPOLATE_LANCZOS)
	var bytes:=image.save_png_to_buffer()
	while bytes.size()>440000 and image.get_width()>320:
		image.resize(image.get_width()*3/4,image.get_height()*3/4,Image.INTERPOLATE_LANCZOS);bytes=image.save_png_to_buffer()
	host.screen.show()
	send("photo",{"caption":caption,"image":"data:image/png;base64,"+Marshalls.raw_to_base64(bytes)})
func send(action:String,body:Dictionary) -> void:
	body["revision"]=int(CareerBridge.context.get("calendar",{}).get("revision",0))
	if not CareerBridge.command("/api/3d/memories/"+action,body):notice=CareerBridge.message;host._rebuild()
func finished(path:String,result:Dictionary) -> bool:
	if path=="/api/3d/memories" and requested:
		requested=false
		if result.get("ok",false):data=result;failed=false
		else:failed=true;notice=str(result.get("msg","读取收藏失败"))
		if active():host._rebuild()
		return true
	if path.begins_with("/api/3d/memories/"):
		notice=str(result.get("reason",result.get("msg","")))
		if result.get("ok",false):data.clear();drafts.clear();confirming="";requested=false
		if active():host._rebuild()
		return true
	return false
