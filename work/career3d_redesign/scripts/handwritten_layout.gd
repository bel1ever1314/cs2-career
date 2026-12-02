extends Control
signal selected(index:int)
signal released
var placements:Array=[]
var sketches:Dictionary={}
var active:=-1
var dragging:=false
var weapon:Texture2D

func _ready() -> void:
	custom_minimum_size=Vector2(280,280);size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("eeeee3"))
	if weapon:
		var dimensions:Vector2=weapon.get_size()*minf(size.x/weapon.get_width(),size.y/weapon.get_height())
		draw_texture_rect(weapon,Rect2((size-dimensions)*.5,dimensions),false)
	for i in range(placements.size()):
		var item:Dictionary=placements[i];var sketch:Dictionary=sketches.get(item.id,{})
		var extent:=Vector2.ONE*minf(size.x,size.y)*float(item.scale)
		draw_set_transform(Vector2(float(item.x)*size.x,float(item.y)*size.y),deg_to_rad(float(item.rotation)))
		var backing:=str(sketch.get("backing","transparent"))
		if backing!="transparent":draw_rect(Rect2(-extent*.5,extent),{"paper":Color("faf8ef"),"gold":Color("dabb63"),"dark":Color("263f34")}.get(backing,Color.WHITE))
		for stroke in sketch.get("strokes",[]):
			var points:=PackedVector2Array()
			for p in stroke:points.append((Vector2(float(p[0]),float(p[1]))-Vector2.ONE*.5)*extent)
			if points.size()>1:draw_polyline(points,Color("f4eedc") if backing=="dark" else Color("1a3027"),2,true)
		if i==active:draw_rect(Rect2(-extent*.5,extent),Color("39956d"),false,2)
		draw_set_transform(Vector2.ZERO)

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if not event.pressed and dragging:dragging=false;released.emit()
		elif event.pressed:
			for i in range(placements.size()-1,-1,-1):
				var row:Dictionary=placements[i]
				if event.position.distance_to(Vector2(row.x*size.x,row.y*size.y))<maxf(20,minf(size.x,size.y)*row.scale*.7):
					active=i;dragging=true;selected.emit(i);queue_redraw();break
		accept_event()
	elif event is InputEventMouseMotion and dragging and active>=0:
		placements[active].x=clampf(event.position.x/size.x,0,1);placements[active].y=clampf(event.position.y/size.y,0,1)
		queue_redraw();accept_event()
