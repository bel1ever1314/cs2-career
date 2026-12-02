extends Control
var strokes: Array = []
var redo: Array = []
var backing := "paper"
var readonly := false
var writing := false
func _ready() -> void:
	custom_minimum_size=Vector2(240,180)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mouse_filter=Control.MOUSE_FILTER_IGNORE if readonly else Control.MOUSE_FILTER_STOP
func _draw() -> void:
	var bg:Color={"paper":Color("fffdf6"),"transparent":Color("e2e9df"),"gold":Color("dfc27a"),"dark":Color("22342b")}.get(backing,Color("fffdf6"))
	draw_rect(Rect2(Vector2.ZERO,size),bg)
	draw_rect(Rect2(Vector2.ZERO,size),Color("b3c4b0"),false,1)
	var ink:=Color("f8f4e9") if backing=="dark" else Color("22342b")
	for stroke in strokes:
		var points:=PackedVector2Array()
		for p in stroke: points.append(Vector2(float(p[0])*size.x,float(p[1])*size.y))
		if points.size()>1:draw_polyline(points,ink,2.5,true)
func point(p:Vector2) -> Array:return [clampf(p.x/maxf(1,size.x),0,1),clampf(p.y/maxf(1,size.y),0,1)]
func _gui_input(event:InputEvent) -> void:
	if readonly:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed and strokes.size()<120:
			writing=true;strokes.append([point(event.position)]);redo.clear()
		else:
			if writing and strokes.back().size()<2:strokes.pop_back()
			writing=false
		queue_redraw();accept_event()
	elif event is InputEventMouseMotion and writing:
		if strokes.back().size()<1500:strokes.back().append(point(event.position))
		queue_redraw();accept_event()
func undo_stroke() -> void:
	if not strokes.is_empty():redo.append(strokes.pop_back());queue_redraw()
func redo_stroke() -> void:
	if not redo.is_empty():strokes.append(redo.pop_back());queue_redraw()
func clear_strokes() -> void:strokes.clear();redo.clear();queue_redraw()
