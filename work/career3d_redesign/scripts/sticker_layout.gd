extends Control
## Local layout guide. The server's model limits remain authoritative.
signal selected(index: int)
signal moved(index: int, x: float, y: float)
signal released
var stickers: Array = []
var model: Dictionary = {}
var textures: Dictionary = {}
var names: Dictionary = {}
var active := -1
var dragging := false
var weapon: Texture2D

func _ready() -> void:
	custom_minimum_size = Vector2(280, 270)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func point(item: Dictionary) -> Vector2:
	var x := (float(item.get("x", 0)) - float(model.get("x_min", -.5))) / maxf(.001, float(model.get("x_max", .5)) - float(model.get("x_min", -.5)))
	var y := (float(item.get("y", 0)) - float(model.get("y_min", -.3))) / maxf(.001, float(model.get("y_max", .3)) - float(model.get("y_min", -.3)))
	if not model.has("x_min"): x = .18 + .16 * int(item.get("slot", 0))
	return Vector2(25 + x * (size.x - 50), 25 + y * (size.y - 50))

func _draw() -> void:
	draw_style_box(_background(), Rect2(Vector2.ZERO, size))
	if weapon:
		var factor := minf((size.x-20)/weapon.get_width(), (size.y-20)/weapon.get_height())
		var dimensions := weapon.get_size()*factor
		draw_texture_rect(weapon, Rect2((size-dimensions)*.5,dimensions),false,Color(1,1,1,.55))
	for i in range(stickers.size()):
		var item: Dictionary = stickers[i]
		var at := point(item)
		draw_set_transform(at,deg_to_rad(float(item.get("rotation",0))))
		var texture: Texture2D = textures.get(int(item.get("def",0)))
		if texture: draw_texture_rect(texture,Rect2(-Vector2(34,34),Vector2(68,68)),false,Color(1,1,1,1.0-float(item.get("wear",0))*.7))
		else:
			draw_circle(Vector2.ZERO,28,Color("d3e6d7"))
			draw_string(ThemeDB.fallback_font,Vector2(-19,5),str(item.get("def","")),HORIZONTAL_ALIGNMENT_CENTER,40,13,Color("22342b"))
		if i == active: draw_rect(Rect2(-Vector2(38,38),Vector2(76,76)),Color("2f6b52"),false,2)
		draw_set_transform(Vector2.ZERO)

func _background() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("eeeee3")
	style.set_corner_radius_all(12)
	return style

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed and dragging: released.emit()
		dragging = false
		if event.pressed:
			for i in range(stickers.size()-1,-1,-1):
				if point(stickers[i]).distance_to(event.position) < 42:
					active = i; dragging = model.has("x_min") and model.has("y_min")
					selected.emit(i); queue_redraw(); break
		accept_event()
	elif event is InputEventMouseMotion and dragging and active >= 0:
		var p: Vector2 = (event.position-Vector2(25,25))/Vector2(maxf(1,size.x-50),maxf(1,size.y-50))
		var x := lerpf(float(model.x_min),float(model.x_max),clampf(p.x,0,1))
		var y := lerpf(float(model.y_min),float(model.y_max),clampf(p.y,0,1))
		stickers[active]["x"] = x; stickers[active]["y"] = y
		moved.emit(active,x,y);queue_redraw();accept_event()
