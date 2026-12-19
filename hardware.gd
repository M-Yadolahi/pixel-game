extends Node3D
# Each block batches repeated parts into a few instanced draws.
const BLACK = "141329"
const CASE = "30345a"
const STEEL = "7682ab"
const SILVER = "b1bde1"
const GOLD = "ed9238"
const PCB = "073349"
const CYAN = "44fffa"
var height_limit = 0.0
var depth = 14.0
var width = 17.0
var obstacles = []
var batches = {}
var accent = CYAN

func part(p, size, color, kind=0, angle=0.0, lit=false):
	var key = kind + (4 if lit else 0)
	if not batches.has(key):
		batches[key] = []
	var orientation = Basis(Vector3.UP,angle) * Basis.from_scale(size)
	height_limit = maxf(height_limit,(p.z+size.z*0.5)*scale.z+(p.y+size.y*0.5)*scale.y+0.9)
	batches[key].append([Transform3D(orientation,p),Color(color)])

func box(x,y,z,w,h,d,c,lit=false,angle=0.0):
	part(Vector3(x,y,z),Vector3(w,h,d),c,0,angle,lit)

func disk(x,y,z,r,h,c,lit=false):
	part(Vector3(x,y,z),Vector3(r*2,h,r*2),c,1,0,lit)

func finish():
	for k in batches:
		var mesh
		if k % 4 == 0:
			mesh = BoxMesh.new()
		else:
			mesh = CylinderMesh.new()
			mesh.height = 1
			mesh.radial_segments = 24
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		if k >= 4:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.material = mat
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = batches[k].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[k][i][0])
			mm.set_instance_color(i,batches[k][i][1])
		var node = MultiMeshInstance3D.new()
		node.multimesh = mm
		add_child(node)
	batches.clear()

func road(c,limit,v):
	box(0,-0.23,0,48,0.42,48,PCB)
	box(0,-0.02,0,31,0.04,23,"10223f")
	for s in [-1,1]:
		for i in 4:
			var col = accent if i==1 else GOLD if i==0 else "367692"
			box(s*(20+i*0.52),0.025,0,0.14,0.04,48,col,i==1)
			box(0,0.032,s*(19+i*0.52),48,0.04,0.14,col,i==1)
		for j in 12:
			box(s*23.2,0.03,j*4-22,0.2,0.04,2,"477996")
			box(j*4-22,0.03,s*22.2,2,0.04,0.2,"477996")
		for t in [-1,1]:
			disk(s*20.52,0.07,t*19.52,0.83,0.08,GOLD)
			disk(s*20.52,0.12,t*19.52,0.56,0.06,BLACK)
			disk(s*20.52,0.17,t*19.52,0.31,0.05,accent,true)
			for i in 3:
				var lane = 12.5+i*0.64
				box(s*10,0.04,t*lane,11,0.07,0.14,GOLD)
				box(s*3.5,0.04,t*(lane+1),2.86,0.07,0.14,GOLD,false,s*t*PI/4)
				disk(s*2.5,0.11,t*(lane+2),0.24,0.1,GOLD)
			for i in 6:
				box(s*(7+i),0.14,t*16,0.58,0.23,1.3,STEEL)
				box(s*(7+i),0.28,t*16,0.64,0.18,0.74,accent if i==v%6 else BLACK,i==v%6)
			cluster(s*17.5,t*14,posmod(v+2*s+t,5))
		if c.x==s*limit: rim(s,0)
		if c.y==s*limit: rim(0,s)
	for i in 12:
		var col = accent if (v>>i)&1 else "426084"
		box((i-5.5)*1.25,0.062,0,0.83,0.09,12,col)
	box(0,0.06,19.5,2.4,0.04,2.4,accent,true,PI/4)
	box(0,0.09,19.5,1.95,0.04,1.95,BLACK,false,PI/4)
	box(0,0.12,19.5,1,0.04,1,CYAN,true,PI/4)
	finish()

func rim(x,z):
	var a = PI/2 if x else 0.0
	var h = 1.1 if z>0 else 3.8
	box(x*23.4,h*0.5,z*23.4,48,h,1.2,BLACK,false,a)
	for i in 2:
		box(x*23.4,h+i*0.15,z*23.4,48,0.15,1.25-i*0.87,GOLD if i==0 else "ff536d",true,a)
	for j in 12:
		var u = j*4-22
		var p = x*23.4+abs(z)*u
		var q = z*23.4+abs(x)*u
		box(p,h*0.5,q,0.84,h+0.9,1.65,STEEL,false,a)
		box(p,h+0.56,q,0.66,0.32,1.29,"ff5067",true,a)
		box(p+abs(z)*2,h*0.6,q+abs(x)*2,2.45,0.29,1.28,"ffb43c",true,a)

func cluster(x,z,index):
	box(x,0.12,z,3.8,0.28,3.7,BLACK)
	match index:
		0:
			for i in 12:
				var a = i*PI/6
				box(x+sin(a)*1.17,0.94,z+cos(a)*1.17,0.49,1.43,1,GOLD,false,a)
		1:
			for i in 3:
				disk(x,0.65+i*0.68,z,1.38,0.62,STEEL if i==2 else CASE)
				disk(x,0.91+i*0.68,z,1.4,0.12,accent,true)
		2:
			for i in 5:
				box(x+i*0.65-1.3,0.95,z,0.36,1.8,3.2,STEEL)
		3:
			for i in 4:
				box(x,0.64,z+i*0.84-1.25,3,0.79,0.51,SILVER)
				box(x,0.68,z+i*0.84-1.25,2,0.9,0.46,"ad355b")
		4:
			for s in [-1,1]:
				for t in [-1,1]:
					disk(x+s*0.83,0.94,z+t*0.83,0.62,1.7,CASE)
					disk(x+s*0.83,1.82,z+t*0.83,0.5,0.2,accent,true)

func gate(z):
	box(0,1.65,z,3.8,3.3,1,STEEL)
	box(0,1.52,z+0.52,3.3,3.04,0.2,BLACK)
	for s in [-1,1]:
		box(s*0.68,1.38,z+0.65,1.26,2.7,0.12,"126079")
		box(s*1.41,1.44,z+0.73,0.12,2.85,0.12,CYAN,true)
		box(s*0.24,1.4,z+0.73,0.09,0.69,0.12,CYAN,true)
	box(0,2.85,z+0.73,2.95,0.12,0.12,CYAN,true)
	box(0,3.37,z,0.85,0.65,0.85,CYAN,true,PI/4)
	for i in 3:
		box(0,0.08+i*0.09,z+1.55-i*0.35,3.8,0.16,0.38,STEEL)

func fan(x,z,y,r):
	disk(x,y,z,r,0.4,STEEL)
	disk(x,y+0.23,z,r*0.95,0.12,accent,true)
	disk(x,y+0.33,z,r*0.9,0.11,BLACK)
	for i in 10:
		var a = TAU*i/10
		box(x+sin(a)*r*0.52,y+0.46,z+cos(a)*r*0.52,r*0.22,0.18,r*0.66,CASE,false,a+0.45)
	disk(x,y+0.6,z,r*0.24,0.25,SILVER)

func exterior(type, color, variant):
	accent = color
	var paint = ["424774","684990","ab355e","286383","364397","9a472e","22505a"][variant%7]
	# Asymmetric cooling stacks, ducts and sensor wings change the roof line.
	for side in [-1,1]:
		var module = (floori(variant/11.0)+type+side*2)%6
		var x = side*6.53
		match module:
			0, -1:
				for j in 3:
					var z = 2.8-j*2.7
					disk(x,3.8,z,1.08,4.7,CASE)
					disk(x,6.17,z,1.1,0.2,accent,true)
					disk(x,6.4,z,0.93,0.29,STEEL)
					disk(x,6.57,z,0.58,0.14,BLACK)
			1, -2:
				box(x,4.46,0,1.6,1.3,8.55,paint)
				for j in 9:
					box(x,5.25,j-4,2.1,0.5,0.46,STEEL)
			2,3:
				for j in 2:
					box(x+j*side*0.52,4.44,0,0.42,0.58,8.65,GOLD)
					for z in [-3.9,0,3.9]:
						box(x+j*side*0.52,4.48,z,0.55,0.77,0.49,STEEL)
			4:
				box(x,4.9,1,1.82,3.42,5.2,paint)
				for j in 4:
					box(x,5.86-j*0.51,3.65,1.55,0.21,0.19,accent,true)
				box(x,6.66,1,1.34,0.19,4.8,SILVER)
			5:
				for j in 6:
					box(x,4.4+j*0.19,3-j*1.25,1.95,1+j*0.48,0.86,paint)
	var style = floori(variant/7.0)%5
	for s in [-1,1]:
		var steps = 2+posmod(variant*s,4)
		var mast = 2.4+posmod(variant+s,5)*0.45
		var x = s*5.96
		box(x,4.6,-4,1.05,1,1.3,paint)
		box(x,4.6+mast/2,-4,0.18,mast,0.18,STEEL)
		box(x,4.6+mast,-4,0.32,0.38,0.32,"ff497d",true)
		for j in steps:
			box(x,5+j*0.32,-4,0.54,0.1,0.48,GOLD)
		box(s*4.4,2,5.17,4.1,2.77,0.36,paint)
		box(s*4.4,2,5.4,3.54,2.24,0.15,BLACK)
		match (style+(1 if s>0 else 0))%5:
			0:
				for i in 6:
					box(s*(3.14+i*0.51),2,5.52,0.27,1.8,0.13,accent if i%2 else STEEL,i%2==1)
			1:
				for i in 4:
					box(s*4.4,1.2+i*0.52,5.52,3.2,0.19,0.23,STEEL)
			2:
				for i in 3:
					box(s*(3.35+i),2,5.56,0.76,1.75,0.32,GOLD)
					box(s*(3.35+i),2,5.77,0.4,1.45,0.18,paint)
			3:
				box(s*4.4,2,5.53,3.15,1.85,0.16,"255179")
				for i in 11:
					box(s*(3+i*0.28),2,5.65,0.12,0.26+abs(sin(variant+i))*1.28,0.09,accent,true)
			4:
				for j in 3:
					for k in 2:
						box(s*(3.4+j),1.5+k,5.51,0.84,0.7,0.21,accent if (j+k)%2 else paint,k==1)
		for j in 5:
			box(s*(2.5+j*0.86),4.3,4.85,0.54,0.19,0.48,accent if (variant>>j)&1 else GOLD,true)
		box(s*6.4,2.1,5.24,0.35,3.6,0.42,SILVER)
		box(s*2.08,1.8,5.41,0.31,3.6,0.65,paint)
	box(0,3.72,5.55,5.1,0.28,1.68,paint)
	box(0,3.72,6.42,4.7,0.1,0.07,accent,true)
	box(0,4.06,5.91,0.72,0.47,0.72,CYAN,true,PI/4)
	box(0,0.22,0,14,0.4,11,STEEL)
	box(0,2.1,0,13,3.6,10,BLACK)
	box(0,3.68,0,13.2,0.17,10.15,accent,true)
	box(0,4,0,13.3,0.48,10.2,CASE)
	for s in [-1,1]:
		for i in 7:
			var x = s*(2.45+i*0.6)
			box(x,1.93,5.04,0.31,2,0.1,STEEL)
			box(x,0.75,5.12,0.24,0.2,0.14,GOLD,true)
			var z = i*1.4-4.2
			box(s*7,2.4,z,1.2,0.4,0.64,SILVER)
			box(s*7.42,1.25,z,0.36,2.4,0.64,STEEL)
			box(s*7.8,0.18,z,1.15,0.3,0.72,SILVER)
	gate(5)
	match type:
		0:
			fan(0,0,4.5,4.5)
			for s in [-1,1]:
				for i in 10:
					box(s*5.45,5,i-4.5,1.9,1.5,0.4,STEEL)
		7:
			for x in [-3.1,3.1]:
				for i in 18:
					var a = TAU*i/18
					box(x+sin(a)*2,5.4,cos(a)*2,0.58,2.24,1.72,GOLD,false,a)
				disk(x,5,0,1.05,1.55,BLACK)
				disk(x,5.86,0,0.75,0.15,accent,true)
		1:
			for i in 5:
				box(i*2.5-5,6,0,2.1,4,7,BLACK)
				box(i*2.5-5,8,0,1.9,0.3,6.8,accent,true)
				box(i*2.5-5,6,3.5,0.42,3,0.2,accent,true)
		2:
			for s in [-1,1]:
				box(s*3,6,0,5,4,6,SILVER)
				box(s*3,6,3.1,4.5,3.4,0.2,BLACK)
				for i in 8:
					box(s*3+i*0.48-1.68,5,3.3,0.23,0.9,0.2,GOLD)
				box(s*3,7.3,3.28,3.6,0.24,0.1,accent,true)
		3:
			for s in [-1,1]:
				fan(s*3.18,0,4.5,3.14)
		4, 6:
			box(0,4.46,0,10,0.45,9,GOLD)
			box(0,4.8,0,9.5,0.35,8.5,SILVER if type==4 else BLACK)
			for i in 4:
				box(0,5+i*0.09,0,5-i,0.1,5-i,accent if i%2==0 else CASE,i%2==0,PI/4)
			if type==4:
				for s in [-1,1]:
					for t in [-1,1]:
						disk(s*4,5.06,t*3.4,0.4,0.22,CASE)
						box(s*4,5.2,t*3.4,0.57,0.08,0.1,STEEL,false,PI/4)
					for i in 12:
						box(s*5.43,4.45,i*0.67-3.68,0.8,0.36,0.32,GOLD)
			if type==6:
				for x in [-2,0,2]:
					for z in [-2,0,2]:
						box(x,6.6,z,0.7,0.7,0.7,accent,true,PI/4)
						box(x,5.8,z,0.07,1.6,0.07,accent,true)
		5:
			for z in [-3,0,3]:
				box(0,6.2,z,12,4,0.47,"08734b")
				box(0,8.2,z,12,0.2,0.55,accent,true)
				for i in 8:
					box(i*1.45-5,6.4,z+0.3,1.2,2.3,0.35,BLACK)
		8:
			disk(-1,4.5,0,4.5,0.5,SILVER)
			for i in 5:
				disk(-1,4.8+i*0.06,0,3.8-i*0.73,0.08,STEEL if i%2==0 else SILVER)
			box(2,5.36,1,6,0.28,0.8,CASE,false,-0.39)
		9:
			for x in [-3.3,3.3]:
				var h = 3+variant%4
				disk(x,4+h/2.0,0,2.9,h,BLACK)
				disk(x,3+h,0,2.94,0.38,accent,true)
				disk(x,4+h,0,2.8,0.25,SILVER)
				for a in [PI/4,-PI/4]:
					box(x,4.15+h,0,5,0.08,0.15,CASE,false,a)
		10:
			for i in 12:
				box(i-5.5,5.36,0,0.55,2.3,9,STEEL)
		11:
			for i in 11:
				box(i*0.83-4,4.29,0,0.22,0.12,1+((variant>>i)&1)*2,STEEL)
			disk(-5,4.28,3.5,0.55,0.1,SILVER)
	finish()

func walkable(p):
	if abs(p.x)>width-1 or abs(p.y)>depth-1:
		return false
	for rect in obstacles:
		if rect.has_point(p):
			return false
	return true

func room(type,color,variant):
	accent = color
	width = 15.0+variant%5
	depth = 13.0+floori(variant/5.0)%4
	box(0,-0.23,0,width*2,0.42,depth*2,CASE)
	box(0,2.4,-depth,width*2,4.8,0.5,BLACK)
	for s in [-1,1]:
		box(s*width,2,0,0.5,4,depth*2,BLACK)
		box(s*(width+2)/2,0.5,depth,width-2,1,0.5,STEEL)
		for j in 7:
			var z = (j-3)*(depth-2)/3
			box(s*(width-0.3),2,z,0.8,3,1.4,STEEL)
			box(s*(width-0.8),2,z,0.24,2.4,0.7,accent,true)
			box(s*width/2,0,z,width,0.04,0.12,GOLD)
		for j in 4:
			box(s*(4.4+j*0.4),0.01,0,0.13,0.05,depth*2,accent if j==1 else GOLD,true)
		box(s*2,0.7,depth-0.3,0.32,1.4,0.5,CYAN,true)
		box(s*7,2.5,-depth+0.4,9,3.8,0.25,CASE)
		for j in 19:
			box(s*7+j*0.45-4,2.5,-depth+0.6,0.28,0.3+abs(sin(variant+j))*2.8,0.1,accent,true)
	box(0,0.04,depth-0.6,4,0.1,0.3,CYAN,true)
	# Each of the 11 address bits selects a different position in one equipment bay.
	for i in 11:
		var side = -1 if i<5 else 1
		var lane = i%5
		var offset = (variant>>i)&1
		var x = side*(8.1+offset*3.4) if i<10 else offset*6-3
		var z = (lane-2)*5 if i<10 else -9
		cluster(x,z,(i+type+variant)%5)
		obstacles.append(Rect2(x-2.37,z-2.36,4.74,4.72))
	var core = get_script().new()
	add_child(core)
	core.accent = color
	core.position = Vector3(sin(variant)*1.3,0,cos(variant)*1.6)
	obstacles.append(Rect2(core.position.x-4.1,core.position.z-3.6,8.2,7.2))
	core.engine(type,variant)
	finish()

func engine(type,variant):
	box(0,0.55,0,7,1.1,6,BLACK)
	box(0,1.1,0,6.6,0.2,5.6,accent,true)
	box(0,1.25,0,6.2,0.2,5.2,PCB)
	if type in [0,3,7]:
		fan(0,0,1.5,2.5)
	else:
		for i in 5:
			for j in 4:
				box(i*1.1-2.2,1.5,j*1.1-1.65,0.93,0.28,0.93,BLACK)
				box(i*1.1-2.2,1.66,j*1.1-1.65,0.5,0.05,0.5,accent if (i+j+variant)%3==0 else STEEL,true)
		box(0,3.3,0,1.6,1.6,1.6,accent,true,PI/4)
	finish()

func robot():
	box(0,1.31,0,1.58,0.31,1.18,"ff2556",true)
	box(0.66,1.12,-0.83,0.48,0.22,1.47,"ff3151",true,-0.56)
	for s in [-1,1]:
		box(s*0.65,2.2,-0.14,0.23,0.77,0.53,"ffac36")
		box(s*0.78,1.82,0,0.27,0.63,0.65,CASE)
	box(0,0.93,0,1,0.94,0.72,"f89427")
	box(0,1.74,0,1.34,0.97,1,SILVER)
	box(0,1.73,0.45,1.19,0.64,0.24,BLACK)
	for s in [-1,1]:
		box(s*0.26,1.73,0.59,0.16,0.32,0.07,CYAN,true)
		box(s*0.65,0.92,0,0.26,0.64,0.56,SILVER)
		box(s*0.3,0.29,0,0.4,0.49,0.64,BLACK)
	box(0,2.32,0,0.13,0.4,0.13,BLACK)
	box(0,2.58,0,0.29,0.28,0.29,CYAN,true)
	finish()
