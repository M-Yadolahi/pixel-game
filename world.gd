extends Node3D
const Hardware = preload("res://hardware.gd")
const NAMES = ["Cooling","Firewall","Network","GPU","CPU","RAM","NPU","Power","Storage","Capacitors","Heat sink","Logic chip"]
const COLORS = ["3bcaff","ff354a","ffcf53","dd61ff","38fff1","7aff4e","aa79ff","ff9337","8abcff"]
const STEP = 48
const LIMIT = 19
const EDGE = (LIMIT+0.5)*STEP-1.6
var blocks = {}
var player = Hardware.new()
var camera = Camera3D.new()
var hud = Control.new()
var pos = Vector2(0,14)
var outside = pos
var inside = false
var room
var elapsed = 0.0
var show_map = false
var focus_cell = Vector2i(99,99)
var neon = preload("res://neon.gd").new()
var pixel_view = true
var zoom = 61.0

func cell(p):
	return Vector2i((p / STEP).round())

func zone(c):
	return 4 + roundi(c.x / 13.0) + 3*roundi(c.y / 13.0)

func kind(c):
	var v = absi(c.x*317+c.y*73)
	return zone(c) if (c.x%13==0 and c.y%13==0) or v%5<2 else 9+v%3

# Permute the addresses without repeats. Keep geometry and collision in sync.
func design(c):
	return posmod((c.y*39+c.x)*997,1521)

func dimensions(v):
	return Vector3(1.43+v%7*0.053,1.55+(floori(v/7.0))%9*0.066,1.37+(floori(v/63.0))%5*0.062)

func center(c):
	var v = design(c)
	return Vector2(c)*STEP+Vector2(sin(v*2.7)*1.6,sin(v*5.7)*2.1)

func door(c):
	return center(c)+Vector2(0,6.1*dimensions(design(c)).z+1.4)

func _ready():
	var env = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c9e6ff")
	env.ambient_light_energy = 0.42
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("101330")
	camera.environment = env
	camera.far = 150
	var ink = MeshInstance3D.new()
	ink.mesh = QuadMesh.new()
	ink.mesh.size = Vector2(2,2)
	ink.extra_cull_margin = 200
	var material = ShaderMaterial.new()
	material.shader = preload("res://ink.gdshader")
	ink.material_override = material
	camera.add_child(ink)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.rotation_degrees.x = -44
	add_child(camera)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-56,-32,0)
	sun.light_energy = 0.76
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 105
	add_child(sun)
	player.robot()
	player.scale = Vector3.ONE*1.25
	add_child(player)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.draw.connect(draw_hud)
	refresh()
	update_view()
	if "--smoke" in OS.get_cmdline_user_args():
		smoke()
	if "--preview" in OS.get_cmdline_user_args():
		preview()

func refresh():
	var here = cell(pos)
	if focus_cell == here:
		return
	focus_cell = here
	for c in blocks.keys():
		if (abs(c.x-here.x)>2 or abs(c.y-here.y)>2):
			blocks[c].queue_free()
			blocks.erase(c)
	for x in range(here.x-2,here.x+3):
		for z in range(here.y-2,here.y+3):
			var c = Vector2i(x,z)
			if abs(x)>LIMIT or abs(z)>LIMIT or blocks.has(c):
				continue
			var block = Hardware.new()
			var model = Hardware.new()
			block.add_child(model)
			var offset = center(c)-Vector2(c)*STEP
			model.position = Vector3(offset.x,0,offset.y)
			model.scale = dimensions(design(c))
			block.accent = COLORS[zone(c)]
			block.road(c,LIMIT,design(c))
			model.exterior(kind(c),block.accent,design(c))
			block.position = Vector3(x*STEP,0,z*STEP)
			add_child(block)
			blocks[c] = block

func allowed(p):
	if inside:
		return room.walkable(p)
	if abs(p.x)>=EDGE or abs(p.y)>=EDGE:
		return false
	var c = cell(p)
	var d = (p-center(c)).abs()
	var size = dimensions(design(c))
	if d.x < 8.2*size.x+0.5 and d.y < 5.55*size.z+0.55:
		return false
	var q = (p-Vector2(c)*STEP).abs()
	return not (abs(q.x-17.5)<2.35 and abs(q.y-14)<2.3)

func near_gate():
	if inside:
		return pos.y>room.depth-3.5 and abs(pos.x)<2.7
	var d = pos-door(cell(pos))
	return abs(d.x)<3.3 and abs(d.y)<3.2

func leave():
	room.queue_free()
	inside = false
	pos = outside
	for block in blocks.values():
		block.show()

func interact():
	if not near_gate():
		return
	if inside:
		leave()
	else:
		outside = pos
		inside = true
		for block in blocks.values():
			block.hide()
		room = Hardware.new()
		var c = cell(pos)
		room.room(kind(c),COLORS[zone(c)],design(c))
		add_child(room)
		pos = Vector2(0,room.depth-2)

func warp(i):
	if inside:
		leave()
	pos = Vector2((i%3-1)*13*STEP,(floori(i/3.0)-1)*13*STEP+14)
	show_map = false
	refresh()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(20,zoom-3)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(80,zoom+3)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_V: pixel_view = not pixel_view
			KEY_B:
				if inside: leave()
				pos = Vector2(0,-EDGE+5)
				show_map = false
				refresh()
			KEY_M: show_map = not show_map
			KEY_ESCAPE:
				if show_map: show_map = false
				elif inside: leave()
			KEY_E:
				if not show_map: interact()
			KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			_:
				if event.keycode>=KEY_1 and event.keycode<=KEY_9:
					warp(event.keycode-KEY_1)

func held(a,b):
	return float(Input.is_key_pressed(a) or Input.is_key_pressed(b))

func _physics_process(dt):
	if show_map:
		hud.queue_redraw()
		return
	var dir = Vector2(held(KEY_D,KEY_RIGHT)-held(KEY_A,KEY_LEFT),held(KEY_S,KEY_DOWN)-held(KEY_W,KEY_UP)).normalized()
	neon.face(dir)
	var move = dir*dt*(18 if Input.is_key_pressed(KEY_SHIFT) else 6)
	if allowed(pos+Vector2(move.x,0)): pos.x += move.x
	if allowed(pos+Vector2(0,move.y)): pos.y += move.y
	if dir.length()>0:
		player.rotation.y = atan2(dir.x,dir.y)
		elapsed += move.length()*1.7
	if not inside:
		refresh()
	update_view()

func update_view():
	player.position = Vector3(pos.x,0.12+abs(sin(elapsed))*0.16,pos.y)
	camera.size = zoom if not inside else minf(zoom,45)
	var target = pos-Vector2(0,minf(zoom*0.172,11)) if not inside else pos*clampf(1.0-camera.size/78.0,0.44,0.8)
	camera.position = Vector3(target.x,0,target.y)+camera.global_transform.basis.z*50
	# Cut away foreground hardware that would cover the explorer.
	if not inside:
		for c in blocks:
			var d = center(c)-pos
			blocks[c].get_child(0).visible = not (abs(d.x)<8.3*dimensions(design(c)).x+0.5 and d.y>0 and d.y<blocks[c].get_child(0).height_limit)
	hud.queue_redraw()

func label(x,y,msg,col=Color.WHITE,size=12):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func draw_hud():
	var w = hud.size.x
	var h = hud.size.y
	var c = cell(outside if inside else pos)
	var id = zone(c)
	if pixel_view:
		neon.paint(self)
	var bg = Color("090d25ef")
	hud.draw_rect(Rect2(9,9,171,43),Color("54568c"))
	hud.draw_rect(Rect2(10,10,169,41),bg)
	hud.draw_rect(Rect2(10,10,3,41),Color(COLORS[id]))
	label(21,27,NAMES[id].to_upper()+"   /   "+("INTERIOR" if inside else "DISTRICT"),Color(COLORS[id]))
	label(21,43,"%s   ·   %02d / %02d" % [NAMES[kind(c)],c.x+20,c.y+20],Color("c4d2df"),10)
	hud.draw_rect(Rect2(w-112,9,103,26),Color("54568c"))
	hud.draw_rect(Rect2(w-111,10,101,24),bg)
	label(w-101,26,"M   BOARD MAP",Color.WHITE,11)
	hud.draw_rect(Rect2(w/2-255,h-31,510,25),Color("495187"))
	hud.draw_rect(Rect2(w/2-254,h-30,508,23),bg)
	label(w/2-243,h-15,"WASD  Move     SHIFT  Run     E  Door     Wheel  Zoom     1–9  Travel     V  Style     F11  Full",Color("acfff7"),11)
	if near_gate():
		hud.draw_rect(Rect2(w/2-48,h-61,96,24),bg)
		label(w/2-33,h-45,"E   "+("EXIT" if inside else "ENTER"),Color("42fff6"))
	if show_map:
		hud.draw_rect(Rect2(0,0,w,h),Color("030918ee"))
		var start = Vector2(w/2-210,h/2-119)
		label(start.x,start.y-15,"PIN CITY    /    SELECT DISTRICT WITH 1–9",Color.WHITE,14)
		for i in 9:
			var p = start+Vector2(i%3*140,floori(i/3.0)*80)
			hud.draw_rect(Rect2(p,Vector2(135,75)),Color("152538"))
			hud.draw_rect(Rect2(p,Vector2(135,3)),Color(COLORS[i]))
			label(p.x+9,p.y+26,str(i+1)+"   "+NAMES[i],Color(COLORS[i]),14)
			if i==id: label(p.x+9,p.y+57,"●  YOU ARE HERE",Color.WHITE,11)
		label(start.x,start.y+258,"M   Close map    /    B   Visit the board edge")

func smoke():
	for i in 9:
		warp(i)
		assert(zone(cell(pos))==i)
		assert(allowed(pos))
		pos = door(cell(pos))
		assert(not allowed(pos-Vector2(0,4)))
		interact()
		assert(inside and near_gate() and allowed(pos))
		interact()
		assert(not inside)
	var seen = {}
	for x in range(-19,20):
		for z in range(-19,20):
			var c = Vector2i(x,z)
			assert(not seen.has(design(c)))
			seen[design(c)] = true
			pos = door(c)
			for j in 12:
				var street = Vector2(c)*STEP+Vector2(0,20)
				assert(allowed(pos.lerp(street,j/11.0)))
			assert(allowed(pos) and near_gate())
	for axis in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		assert(allowed(axis*(EDGE-1)) and not allowed(axis*EDGE))
	print("PASS: nine districts, room transitions and 1521 approaches")
	get_tree().quit()

func preview():
	for i in 7:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://preview%d.png"%i)
		match i:
			0:
				pos = door(Vector2i.ZERO)
				interact()
			1:
				warp(3)
			2:
				pos = Vector2(0,-EDGE+6)
				refresh()
			3:
				zoom = 77
				warp(5)
			4:
				zoom = 20
			5:
				zoom = 61
				pixel_view = false
				warp(4)
		update_view()
	get_tree().quit()
