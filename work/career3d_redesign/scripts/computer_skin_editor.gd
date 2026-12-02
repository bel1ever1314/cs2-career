extends RefCounted
const UI = preload("res://scripts/computer_ui.gd")
const Layout = preload("res://scripts/sticker_layout.gd")
const CustomLayout = preload("res://scripts/handwritten_layout.gd")
const Preview = preload("res://scripts/weapon_preview.gd")
var host: Node
var item_id := ""
var base: Dictionary = {}
var finishes: Array = []
var tools_info: Dictionary = {}
var tools_item: Dictionary = {}
var appearance: Dictionary = {}
var stickers: Array = []
var active := -1
var undo: Array = []
var redo: Array = []
var kits: Dictionary = {}
var textures: Dictionary = {}
var search_rows: Array = []
var search_page := 1
var search_pages := 1
var search_text := ""
var link_text := ""
var skin_link := ""
var proposal: Dictionary = {}
var notice := ""
var pending := ""
var dirty := false
var controls: Dictionary = {}
var art_path := ""
var read_failed := false
var catalog_loaded := false
var tab := "native"
var collection: Dictionary = {}
var placements: Array = []
var selected_custom := -1
var confirm_reload := false
var preview:Dictionary={}

func attach(value: Node) -> void: host = value
func is_active() -> bool: return is_instance_valid(host) and host.active_page == "skin_editor" and host.screen.visible
func reset() -> void:
	base.clear();finishes.clear();tools_info.clear();tools_item.clear();appearance.clear();stickers.clear()
	active=-1;undo.clear();redo.clear();kits.clear();textures.clear();proposal.clear();search_rows.clear();pending="";dirty=false;notice=""
	read_failed=false;catalog_loaded=false;item_id="";link_text="";skin_link="";search_text="";collection.clear();placements.clear();selected_custom=-1;confirm_reload=false;preview.clear()

func open(id: String, picture: String = "") -> void:
	if item_id != id: reset()
	item_id=id;art_path=picture
	host._navigate("skin_editor")

func fetch(path: String) -> void:
	if not pending.is_empty(): return
	pending=path
	CareerBridge._send(path,{},false)

func render(parent: Node) -> void:
	controls.clear()
	if read_failed:
		UI.label(parent,notice,15)
		button(parent,"重新读取",func():read_failed=false;host._rebuild(),false)
		return
	if item_id.is_empty(): UI.label(parent,"请先从库存选择一件武器。",16);return
	if base.is_empty():
		UI.label(parent,"正在读取库存外观…");fetch("/api/3d/appearance/item?id="+item_id.uri_encode());return
	if not catalog_loaded:
		UI.label(parent,"正在读取涂装目录…");fetch("/api/3d/appearance/catalog?def="+str(base.item.def));return
	if tools_info.is_empty():
		UI.label(parent,"正在读取贴纸工具…");fetch("/api/3d/skin-tools");return
	if tools_info.get("enabled",false) and tools_item.is_empty():
		UI.label(parent,"正在读取贴纸槽位…");fetch("/api/3d/skin-tools/item?id="+item_id.uri_encode());return
	UI.label(parent,str(base.item.get("appearance_name",base.item.get("name","武器外观"))),24)
	UI.label(parent,"外观编辑免费；库存身份、估值与账户余额保持原样。装备后在下一次 CS2 对局应用。",12,UI.MUTED)
	var tabs := HFlowContainer.new();parent.add_child(tabs)
	for entry in [["native","原生贴纸"],["appearance","涂装与参数"],["custom","亲笔贴纸"]]:
		button(tabs,entry[1],func():tab=entry[0];host._rebuild(),false).disabled=tab==entry[0]
	if tab=="appearance":render_appearance(parent)
	elif tab=="custom":render_custom(parent)
	elif not tools_info.get("enabled",false):
		var enable := UI.card(parent)
		UI.label(enable,"贴纸工具尚未开启",18)
		button(enable,"启用本地贴纸编辑",func():CareerBridge.command("/api/3d/settings",{"settings":{"skin_tools_enabled":true}}))
	else:render_stickers(parent)
	controls.notice=UI.label(parent,notice,13,UI.MUTED)
	button(parent,"重新读取此武器",func():confirm_reload=true;host._rebuild(),false)
	if confirm_reload:
		UI.label(parent,"重新读取会丢弃这把武器尚未保存的编辑。",13)
		button(parent,"确认丢弃并重新读取",func():var keep:=item_id;reset();item_id=keep;host._rebuild(),false)
		button(parent,"继续编辑",func():confirm_reload=false;host._rebuild(),false)
	button(parent,"返回我的库存",func():host.market_tab="inventory";host.selected_skin.clear();host._navigate("market"),false)

func render_appearance(parent:Node) -> void:
	var skin_card := UI.card(parent)
	UI.label(skin_card,"涂装 · 磨损 · 模板",19)
	if finishes.is_empty():UI.label(skin_card,"这件物品没有可编辑的武器涂装。",14);return
	var link := line(skin_card,"皮肤 BUFF 商品 / 单件链接",skin_link,func(v:String):skin_link=v)
	link.placeholder_text="https://buff.163.com/goods/…"
	button(skin_card,"读取皮肤链接",func():fetch("/api/3d/appearance/import?id="+item_id.uri_encode()+"&url="+skin_link.uri_encode()),false)
	var options: Array=[]
	for r in finishes: options.append({"id":str(r.paint),"name":str(r.name)+" · #"+str(r.paint)})
	choice(skin_card,"同款武器涂装",options,str(appearance.paint),func(v:String):appearance.paint=int(v);dirty=true)
	var fields := HBoxContainer.new();skin_card.add_child(fields)
	line(fields,"完整浮点磨损",str(appearance.wear),func(v:String):appearance.wear=v;dirty=true)
	line(fields,"模板编号 0–1000",str(appearance.seed),func(v:String):appearance.seed=v;dirty=true)
	UI.primary(button(skin_card,"保存外观参数",save_appearance))
	button(skin_card,"预览当前涂装 · 拖动旋转 / 滚轮缩放",func():preview.clear();fetch("/api/3d/appearance/preview?def="+str(base.item.def)+"&paint="+str(appearance.paint)),false)
	if not preview.is_empty():
		var viewer=Preview.new();viewer.recipe=preview;skin_card.add_child(viewer)
		UI.label(skin_card,str(preview.note),12,UI.MUTED)

func render_stickers(parent: Node) -> void:
	var box := UI.card(parent)
	UI.label(box,"原生贴纸 · 最多五张",20)
	UI.label(box,"可以粘贴 BUFF / Steam 贴纸商品链接，或直接搜索。读取链接只生成预览；点击添加，再保存到当前武器。",12,UI.MUTED)
	line(box,"贴纸商品链接",link_text,func(v:String):link_text=v)
	button(box,"识别贴纸链接",func():fetch("/api/3d/stickers/import?url="+link_text.uri_encode()),false)
	if not proposal.is_empty():
		var selected_box := UI.card(box)
		UI.label(selected_box,"已识别："+str(proposal.name),18)
		UI.label(selected_box,str(proposal.name_en)+" · kit "+str(proposal.def),12,UI.MUTED)
		add_picture(selected_box,int(proposal.def))
		button(selected_box,"添加这张贴纸",add_sticker.bind(proposal),false).disabled=not tools_item.get("editable",false) or stickers.size()>=5
	var search_row := HBoxContainer.new();box.add_child(search_row)
	var input := line(search_row,"按选手 / 战队 / 年份搜索",search_text,func(v:String):search_text=v)
	input.text_submitted.connect(func(_v:String):search(1))
	button(search_row,"搜索",search.bind(1),false)
	if not search_rows.is_empty():
		var picker := OptionButton.new();picker.name="StickerSearchResults";UI.dark_options(picker);picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for r in search_rows:picker.add_item(str(r.name)+" · #"+str(r.def))
		box.add_child(picker)
		button(box,"预览所选贴纸",func():select_kit(search_rows[picker.selected]),false)
		var nav := HBoxContainer.new();box.add_child(nav)
		button(nav,"上一页",search.bind(search_page-1),false).disabled=search_page<=1
		UI.label(nav,"%d / %d"%[search_page,search_pages],13)
		button(nav,"下一页",search.bind(search_page+1),false).disabled=search_page>=search_pages
	var canvas=Layout.new();canvas.name="NativeStickerLayout";canvas.stickers=stickers;canvas.model=tools_item.get("model",{});canvas.active=active;canvas.textures=textures
	if not art_path.is_empty():
		var image:=Image.new()
		if image.load(art_path)==OK:canvas.weapon=ImageTexture.create_from_image(image)
	canvas.selected.connect(func(index:int):remember();active=index;call_deferred_redraw())
	canvas.moved.connect(func(_index:int,_x:float,_y:float):dirty=true)
	canvas.released.connect(func():host.call_deferred("_rebuild"))
	box.add_child(canvas)
	UI.label(box,"布局示意图：拖动调整模型允许的偏移范围。它不代表 CS2 枪模上的精确投影；最终效果以游戏为准。",12,UI.MUTED)
	var slots:=HFlowContainer.new();box.add_child(slots)
	for i in range(stickers.size()):
		var entry:Dictionary=stickers[i]
		var entry_name:=str(kits.get(int(entry.def),{}).get("name","贴纸 #"+str(entry.def)))
		button(slots,"槽 %d · %s"%[int(entry.slot)+1,entry_name],func():active=i;host._rebuild(),false)
	if active>=0 and active<stickers.size():
		var entry:Dictionary=stickers[active]
		var limits:Dictionary=tools_item.get("model",{})
		var controls_row:=HFlowContainer.new();box.add_child(controls_row)
		spin(controls_row,"磨损",float(entry.get("wear",0)),0,1,.01,func(v:float):change("wear",v))
		spin(controls_row,"旋转",float(entry.get("rotation",0)),float(limits.get("rotation_min",-180)),float(limits.get("rotation_max",180)),1,func(v:float):change("rotation",v))
		spin(controls_row,"模型锚点",float(entry.get("schema",0)),0,maxi(0,int(limits.get("schema_count",1))-1),1,func(v:float):change("schema",int(v)))
		for axis in ["x","y"]:
			if limits.has(axis+"_min"): spin(controls_row,axis+" 偏移",float(entry.get(axis,0)),float(limits[axis+"_min"]),float(limits[axis+"_max"]),.001,func(v:float):change(axis,v))
		button(box,"移除当前贴纸",func():remember();stickers.remove_at(active);active=mini(active,stickers.size()-1);dirty=true;host._rebuild(),false)
	var actions:=HFlowContainer.new();box.add_child(actions)
	button(actions,"撤销",func():if not undo.is_empty():redo.append(stickers.duplicate(true));stickers=undo.pop_back();active=-1;dirty=true;host._rebuild(),false).disabled=undo.is_empty()
	button(actions,"重做",func():if not redo.is_empty():undo.append(stickers.duplicate(true));stickers=redo.pop_back();active=-1;dirty=true;host._rebuild(),false).disabled=redo.is_empty()
	UI.primary(button(actions,"保存贴纸到这把武器",save_stickers))
	button(actions,"亲笔贴纸与 Major 收藏",func():host._navigate("memories"),false)

func render_custom(parent:Node) -> void:
	UI.label(parent,"亲笔贴纸布局",20)
	UI.label(parent,"把自己的手写收藏放到这把武器的生涯展示图上，可拖动、旋转、缩放；此布局保存在生涯内。",13,UI.MUTED)
	if collection.is_empty():
		button(parent,"读取亲笔贴纸收藏",func():fetch("/api/3d/memories"),false)
		return
	var rows:Array=collection.get("sketches",[])
	var sketches:Dictionary={}
	for row in rows:sketches[row.id]=row
	if not rows.is_empty():
		var picker:=OptionButton.new();UI.dark_options(picker);parent.add_child(picker)
		for row in rows:picker.add_item(str(row.name))
		button(parent,"添加所选亲笔贴纸",func():placements.append({"id":rows[picker.selected].id,"x":.5,"y":.5,"scale":.35,"rotation":0.0});selected_custom=placements.size()-1;dirty=true;host._rebuild(),false).disabled=placements.size()>=5
	else:UI.label(parent,"还没有亲笔贴纸，先到收藏页画一张。",14)
	var canvas=CustomLayout.new();canvas.name="HandwrittenLayout";canvas.placements=placements;canvas.sketches=sketches;canvas.active=selected_custom
	if not art_path.is_empty():
		var picture:=Image.new()
		if picture.load(art_path)==OK:canvas.weapon=ImageTexture.create_from_image(picture)
	canvas.selected.connect(func(index:int):selected_custom=index)
	canvas.released.connect(func():dirty=true;host.call_deferred("_rebuild"))
	parent.add_child(canvas)
	var slots:=HFlowContainer.new();parent.add_child(slots)
	for i in range(placements.size()):button(slots,"%d · %s"%[i+1,sketches.get(placements[i].id,{}).get("name","亲笔贴纸")],func():selected_custom=i;host._rebuild(),false)
	if selected_custom>=0 and selected_custom<placements.size():
		var row:Dictionary=placements[selected_custom]
		var fields:=HFlowContainer.new();parent.add_child(fields)
		for property in [["x","水平位置",0,1,.01],["y","垂直位置",0,1,.01],["rotation","旋转",-360,360,1],["scale","大小",.05,.6,.01]]:
			spin(fields,property[1],float(row[property[0]]),property[2],property[3],property[4],func(value:float):row[property[0]]=value;dirty=true;canvas.queue_redraw())
		button(parent,"移除选中亲笔贴纸",func():placements.remove_at(selected_custom);selected_custom=-1;dirty=true;host._rebuild(),false)
	UI.primary(button(parent,"保存亲笔贴纸布局",func():CareerBridge.command("/api/3d/memories/attach",{"id":item_id,"expected_hash":base.expected_hash,"revision":int(base.revision),"placements":placements})))
	button(parent,"前往亲笔贴纸收藏",func():host.memories.tab="sketch";host._navigate("memories"),false)

func remember() -> void:
	undo.append(stickers.duplicate(true));if undo.size()>50:undo.pop_front()
	redo.clear()
func change(key:String,value:Variant) -> void:
	remember();stickers[active][key]=value;dirty=true
	var canvas=host.content.find_child("NativeStickerLayout",true,false)
	if canvas:canvas.queue_redraw()
func call_deferred_redraw() -> void:
	# Do not destroy a canvas while a pointer drag is in progress.
	dirty=true
func add_sticker(value:Dictionary) -> void:
	if stickers.size()>=5 or not tools_item.get("editable",false):return
	remember();var slot:=0
	var used:Array=[]
	for s in stickers:used.append(int(s.slot))
	while slot in used:slot+=1
	var limits:Dictionary=tools_item.get("model",{})
	var entry:Dictionary={"def":int(value.def),"slot":slot,"wear":0.0,"rotation":0.0,"schema":0}
	for axis in ["x","y"]:
		if limits.has(axis+"_min"):entry[axis]=clampf(0,float(limits[axis+"_min"]),float(limits[axis+"_max"]))
	stickers.append(entry);active=stickers.size()-1;kits[int(value.def)]=value;dirty=true;host._rebuild()
func select_kit(value:Dictionary) -> void:
	proposal=value;kits[int(value.def)]=value;host._rebuild();fetch("/api/3d/stickers/image?def="+str(value.def))
func search(page:int) -> void:fetch("/api/3d/stickers/search?q="+search_text.uri_encode()+"&page="+str(page))
func save_appearance() -> void:
	if not str(appearance.wear).is_valid_float() or not str(appearance.seed).is_valid_int():notice="磨损须为数字，模板须为整数。";host._rebuild();return
	CareerBridge.command("/api/3d/appearance/save",{"id":item_id,"expected_hash":base.expected_hash,"paint":int(appearance.paint),"wear":float(appearance.wear),"seed":int(appearance.seed),"revision":int(base.revision)})
func save_stickers() -> void:
	CareerBridge.command("/api/3d/skin-tools/stickers",{"schema_version":1,"id":item_id,"expected_hash":tools_item.expected_hash,"revision":int(tools_item.revision),"stickers":stickers})
func finished(path:String,result:Dictionary) -> bool:
	if path=="/api/3d/memories/sketch" and result.get("ok",false):collection.clear()
	if path==pending and not pending.is_empty():
		pending=""
		if not result.get("ok",false):
			notice=str(result.get("msg","读取失败"))
			read_failed=base.is_empty() or not catalog_loaded or tools_info.is_empty() or (path.begins_with("/api/3d/skin-tools/item") and tools_item.is_empty())
			if is_active():host._rebuild()
			return true
		if path.begins_with("/api/3d/appearance/item"):
			base=result;appearance={"paint":base.item.paint,"wear":base.item.wear,"seed":base.item.seed}
			placements=base.item.get("pixel_stickers",[]).duplicate(true)
		elif path.begins_with("/api/3d/appearance/catalog"):finishes=result.get("finishes",[]);catalog_loaded=true
		elif path=="/api/3d/memories":collection=result
		elif path.begins_with("/api/3d/appearance/preview"):preview=result.preview
		elif path=="/api/3d/skin-tools":tools_info=result
		elif path.begins_with("/api/3d/skin-tools/item"):
			tools_item=result;stickers=result.item.get("stickers",[]).duplicate(true)
			if not tools_item.get("model") is Dictionary:tools_item.model={}
			for r in result.get("sticker_catalog",[]):kits[int(r.def)]=r
		elif path.begins_with("/api/3d/appearance/import"):
			var p:Dictionary=result.proposal;appearance.paint=p.paint
			if p.get("wear")!=null:appearance.wear=p.wear
			if p.get("seed")!=null:appearance.seed=p.seed
			notice=str(p.note);dirty=true
		elif path.begins_with("/api/3d/stickers/import"):
			proposal=result.sticker;kits[int(proposal.def)]=proposal;notice=str(result.note)
			fetch("/api/3d/stickers/image?def="+str(proposal.def))
		elif path.begins_with("/api/3d/stickers/search"):
			search_rows=result.rows;search_page=int(result.page);search_pages=int(result.pages);notice="找到 %d 张贴纸"%int(result.total)
		elif path.begins_with("/api/3d/stickers/image"):
			var image:=Image.new()
			if image.load(str(result.image_path))==OK:textures[int(path.get_slice("=",1))]=ImageTexture.create_from_image(image)
		if is_active():host._rebuild()
		return true
	if path in ["/api/3d/appearance/save","/api/3d/skin-tools/stickers","/api/3d/memories/attach"] or (path=="/api/3d/settings" and is_active()):
		notice=str(result.get("reason",result.get("msg","")))
		if result.get("ok",false):base.clear();tools_info.clear();tools_item.clear();dirty=false;undo.clear();redo.clear()
		if is_active():host._rebuild()
		return true
	return false

func button(parent:Node,text:String,callback:Callable,write:bool=true) -> Button:return host._button(parent,text,callback,write)
func line(parent:Node,label:String,value:String,callback:Callable) -> LineEdit:
	var box:=VBoxContainer.new();box.size_flags_horizontal=Control.SIZE_EXPAND_FILL;parent.add_child(box);UI.label(box,label,12,UI.MUTED)
	var input:=LineEdit.new();UI.line_edit(input);input.text=value;input.size_flags_horizontal=Control.SIZE_EXPAND_FILL;box.add_child(input);input.text_changed.connect(callback);return input
func choice(parent:Node,label:String,options:Array,value:String,callback:Callable) -> void:
	UI.label(parent,label,12,UI.MUTED);var control:=OptionButton.new();UI.dark_options(control);control.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for option in options:
		control.add_item(str(option.name));control.set_item_metadata(control.item_count-1,option.id)
		if str(option.id)==value:control.select(control.item_count-1)
	control.item_selected.connect(func(i:int):callback.call(str(control.get_item_metadata(i))));parent.add_child(control)
func spin(parent:Node,label:String,value:float,lo:float,hi:float,step:float,callback:Callable) -> void:
	var box:=VBoxContainer.new();parent.add_child(box);UI.label(box,label,12,UI.MUTED)
	var input:=SpinBox.new();input.min_value=lo;input.max_value=hi;input.step=step;input.value=value;input.custom_minimum_size.x=130;UI.line_edit(input.get_line_edit());box.add_child(input);input.value_changed.connect(callback)
func add_picture(parent:Node,ident:int) -> void:
	if not textures.has(ident):return
	var image:=TextureRect.new();image.texture=textures[ident];image.custom_minimum_size=Vector2(120,120);image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;parent.add_child(image)
