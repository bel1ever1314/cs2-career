extends SubViewportContainer
## Native orbitable model; layout controls are separate from CS2 surface projection.
var recipe:Dictionary={}
var pivot:Node3D
var camera:Camera3D
var rotating:=false
var yaw:=0.0
var pitch:=-.12
var distance:=2.3
var mesh_count:=0
var textures:Dictionary={}

func _ready() -> void:
	custom_minimum_size=Vector2(280,290);size_flags_horizontal=Control.SIZE_EXPAND_FILL;stretch=true
	var viewport:=SubViewport.new();viewport.size=Vector2i(900,320);viewport.own_world_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE;add_child(viewport)
	var world:=Node3D.new();viewport.add_child(world)
	var env:=WorldEnvironment.new();var environment:=Environment.new();environment.background_mode=Environment.BG_COLOR;environment.background_color=Color("e9e9de");environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;environment.ambient_light_color=Color.WHITE;environment.ambient_light_energy=.75;env.environment=environment;world.add_child(env)
	for transform in [Vector3(-.8,-.5,0),Vector3(.4,2.5,0)]:
		var light:=DirectionalLight3D.new();light.rotation=transform;light.light_energy=1.2;world.add_child(light)
	camera=Camera3D.new();camera.fov=40;camera.near=.01;world.add_child(camera)
	pivot=Node3D.new();world.add_child(pivot)
	var document:=GLTFDocument.new();var state:=GLTFState.new()
	if document.append_from_file(str(recipe.get("model","")),state)!=OK:return
	var model:=document.generate_scene(state)
	if not model:return
	pivot.add_child(model)
	var meshes:Array[MeshInstance3D]=[];collect(model,meshes)
	var bounds:=AABB();var found:=false
	for mesh in meshes:
		var legacy:=str(mesh.name).contains("legacy")
		var hd:=str(mesh.name).contains("hd")
		if (legacy and not recipe.get("legacy",false)) or (hd and recipe.get("legacy",false)):
			mesh.hide();continue
		var box:AABB=mesh.global_transform*mesh.get_aabb()
		bounds=bounds.merge(box) if found else box;found=true;mesh_count+=1
		for i in range(mesh.mesh.get_surface_count()):
			var source:Material=mesh.mesh.surface_get_material(i)
			var base:Dictionary=recipe.get("bases",{}).get(source.resource_name if source else "",{})
			var painted:Dictionary=recipe.paint if recipe.get("paint") is Dictionary else {}
			var paths:Dictionary=painted.get("textures",{})
			var target:=str(paths.get("g_tPattern",paths.get("g_tColor",base.get("textures",{}).get("g_tColor",""))))
			var material:=StandardMaterial3D.new();material.roughness=.55;material.metallic=.18
			if source and str(source.resource_name).begins_with("sticker_"):
				material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;material.albedo_color=Color(0,0,0,0);mesh.set_surface_override_material(i,material);continue
			if not target.is_empty():
				if not textures.has(target):
					var image:=Image.new()
					if image.load(target)==OK:textures[target]=ImageTexture.create_from_image(image)
				material.albedo_texture=textures.get(target)
			mesh.set_surface_override_material(i,material)
	if found:
		var factor:=1.7/maxf(.001,maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z)))
		model.scale*=factor;model.position-=bounds.get_center()*factor
	update_camera()

func collect(node:Node,output:Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:output.append(node)
	for child in node.get_children():collect(child,output)

func update_camera() -> void:
	camera.position=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
	camera.look_at(Vector3.ZERO,Vector3.UP)

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:rotating=event.pressed
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			distance=clampf(distance+(-.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .15),1.2,4.0);update_camera()
		accept_event()
	elif event is InputEventMouseMotion and rotating:
		yaw-=event.relative.x*.008;pitch=clampf(pitch+event.relative.y*.008,-1.3,1.3);update_camera();accept_event()
