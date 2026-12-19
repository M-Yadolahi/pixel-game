extends RefCounted
# Project board coordinates to a fixed pixel grid. The original 3D world owns movement.
var atlas: Texture2D
var g
var canvas
var origin: Vector2
var scale_factor: float
var tick: float
var layers = []
var back = false
var left = false
var moving = false

func _init():
	if ResourceLoader.exists("res://neon.png"):
		atlas = load("res://neon.png")
	else:
		atlas = ImageTexture.create_from_image(Image.load_from_file("res://neon.png"))

func face(direction):
	moving = direction.length_squared()>0
	if moving:
		back = direction.y<0
		if direction.x: left = direction.x<0

func paint(game):
	g = game
	canvas = g.hud
	tick = Time.get_ticks_msec()*0.001
	scale_factor = (45.0 if g.inside else 61.0)/g.camera.size
	var center = g.pos-Vector2(0,9.3/scale_factor)
	if g.inside:
		scale_factor = clampf(59.0/g.camera.size,1.23,1.8)
		center = g.pos*(0.2 if scale_factor<1.4 else 0.46)
	origin = (canvas.size/2-center*Vector2(10,7)*scale_factor).round()
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color("080b22"))
	canvas.draw_set_transform(origin,0,Vector2.ONE*scale_factor)
	if g.inside:
		interior()
	else:
		for c in g.blocks:
			var p = Vector2(c)*Vector2(480,336)
			var screen = p*scale_factor+origin
			if Rect2(screen-Vector2(245,245)*scale_factor,Vector2(490,475)*scale_factor).intersects(Rect2(Vector2.ZERO,canvas.size)):
				street(c,p)
	var hero = (g.pos*Vector2(10,7)).round()
	if not g.inside:
		sparks()
	var frame = 2+int(g.elapsed*1.35)%6 if moving else (0 if fmod(tick,3.8)<0.12 else 1)
	layers.append([hero.y,hero,Rect2(frame*48,2304+int(back)*48,48,48),Vector2(24,43),Vector2.ONE,1.0,true])
	layers.sort_custom(func(a,b):return a[0]<b[0])
	for item in layers:
		var factor = item[4]*scale_factor
		var point = (origin+item[1]*scale_factor).round()
		if item[6] and left: factor.x *= -1
		canvas.draw_set_transform(point,0,factor)
		canvas.draw_texture_rect_region(atlas,Rect2(-item[3],item[2].size),item[2],Color(1,1,1,item[5]))
	layers.clear()
	canvas.draw_set_transform(Vector2.ZERO,0)
	g = null
	canvas = null

func sparks():
	for i in 42:
		var x = fposmod(i*173.6+sin(tick+i)*4-origin.x/scale_factor,880.0)
		var y = fposmod(i*61.7-tick*(3+i%6)-origin.y/scale_factor,520.0)
		var pt = Vector2(x,y)+origin/scale_factor
		var strength = pow(maxf(0,sin(tick*1.6+i)),3)
		var color = Color("6cfff8") if i%2 else Color("ff78bc")
		color.a = 0.62*strength
		canvas.draw_rect(Rect2(pt.round(),Vector2(1,3)),color)
		canvas.draw_rect(Rect2(pt.round()-Vector2(1,-1),Vector2(3,1)),color)

func prop(p,style,color_index,k):
	var diff = p-g.pos*Vector2(10,7)
	var opacity = 0.44 if abs(diff.x)<27*k and diff.y>0 and diff.y<62*k else 1.0
	layers.append([p.y,p,Rect2(color_index*128,2400+style*96,128,96),Vector2(64,80),Vector2.ONE*k,opacity,false])

func street(c,p):
	var v = g.design(c)
	var kind = g.kind(c)
	var palette = [0,1,3,2,1,0,2,3,0,0,2,1][kind]
	canvas.draw_texture_rect_region(atlas,Rect2(p-Vector2(240,168),Vector2(480,336)),Rect2(544+palette*496,2320,480,336))
	var accent = [Color("46fff0"),Color("ff548c"),Color("ae86ff"),Color("ffcb69")][palette]
	for s in [-1,1]:
		var flow = fmod(tick*56+v,136)
		canvas.draw_rect(Rect2(p+Vector2(s*(102+flow),139*s-1),Vector2(6,2)),Color("efffff"))
		for t in [-1,1]:
			var q = p+Vector2(s*175,t*98+10)
			var shape = posmod(v+s+2*t,3)
			prop(q,shape,palette,0.52 if shape==0 else 1.0)
		if c.x==s*g.LIMIT: fence(p+Vector2(s*233,0),true)
		if c.y==s*g.LIMIT: fence(p+Vector2(0,s*161),false)
	var size3 = g.dimensions(v)
	var size = Vector2(size3.x*0.85,size3.y*0.71)
	var base = (g.center(c)*Vector2(10,7)+Vector2(0,size3.z*38)).round()
	var diff = base-g.pos*Vector2(10,7)
	var alpha = 0.31 if diff.y>0 and diff.y<154*size.y+14 and abs(diff.x)<98*size.x else 1.0
	var frame = int(tick*15+v)%8
	if abs(diff.x)<35 and diff.y<0 and diff.y> -43:
		frame = clampi(11-int((-diff.y-12)/8),8,11)
	layers.append([base.y,base,Rect2(frame*224,kind*192,224,192),Vector2(112,164),size,alpha,false])
	# Lamps mark either side of the entrance.
	for side in [-1,1]:
		var lamp = base+Vector2(side*(68+v%14),26)
		prop(lamp,2,palette,0.75)
		if (v+side)%3==0: prop(lamp+Vector2(20*side,3),1,palette,0.76)
		for j in 3:
			var pulse = (int(tick*4)+j)%3
			canvas.draw_rect(Rect2(base+Vector2(side*29,19+j*6),Vector2(3,3)),accent if pulse else Color.WHITE)

func fence(p,vertical):
	var axis = Vector2.DOWN if vertical else Vector2.RIGHT
	var n = Vector2.RIGHT if vertical else Vector2.DOWN
	var length = 336 if vertical else 480
	canvas.draw_rect(Rect2(p-axis*length/2.0-n*7,axis*length+n*14),Color("343964"))
	canvas.draw_rect(Rect2(p-axis*length/2.0,axis*length+n*2),Color("ff4888"))
	for j in range(0,length,24):
		var q = p+axis*(j-length/2.0)
		canvas.draw_rect(Rect2(q-n*7,axis*6+n*14),Color("080b22"))
		canvas.draw_rect(Rect2(q-n*5+axis,axis*4+n*9),Color("ffad75"))

func interior():
	var r = g.room
	var bounds = Vector2(r.width*10,r.depth*7)
	var col = Color(g.COLORS[g.zone(g.cell(g.outside))])
	canvas.draw_rect(Rect2(-bounds-Vector2(9,24),bounds*2+Vector2(18,34)),Color("434775"))
	canvas.draw_rect(Rect2(-bounds-Vector2(6,21),bounds*2+Vector2(12,28)),Color("111535"))
	canvas.draw_texture_rect_region(atlas,Rect2(-bounds,bounds*2),Rect2(544,2320,480,336))
	for side in [-1,1]:
		canvas.draw_rect(Rect2(Vector2(side*bounds.x-2,-bounds.y),Vector2(4,bounds.y*2)),col)
		canvas.draw_rect(Rect2(Vector2(side*bounds.x/2-52,-bounds.y-16),Vector2(104,3)),col)
		for j in 13:
			var h = 2+int(5+5*sin(j+tick*5))
			canvas.draw_rect(Rect2(Vector2(side*bounds.x/2-49+j*8,-bounds.y-2-h),Vector2(5,h)),col)
	for i in 11:
		var q = r.obstacles[i].get_center()*Vector2(10,7)
		var style = (i+g.kind(g.cell(g.outside)))%3
		prop(q+Vector2(0,11),style,i%4,0.47 if style==0 else 0.9)
	var core = r.obstacles[11].get_center()*Vector2(10,7)
	canvas.draw_texture_rect_region(atlas,Rect2(core-Vector2(45,23),Vector2(90,46)),Rect2(738,2586,92,50))
	prop(core+Vector2(0,10),0,g.design(g.cell(g.outside))%4,0.78)
	canvas.draw_rect(Rect2(Vector2(-25,bounds.y-5),Vector2(50,5)),Color("50fff7"))
