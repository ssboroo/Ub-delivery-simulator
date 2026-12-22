extends Node3D

const FACE = preload("res://assets/Body.ttf")
var meshes = {}
var batches = {}
var solid = StandardMaterial3D.new()
var luminous = StandardMaterial3D.new()
var glass = StandardMaterial3D.new()

func _init():
	solid.vertex_color_use_as_albedo = true
	solid.roughness = 0.73
	luminous.vertex_color_use_as_albedo = true
	luminous.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.vertex_color_use_as_albedo = true
	glass.roughness = 0.21
	glass.metallic = 0.38
	meshes.box = BoxMesh.new()
	var ball = SphereMesh.new()
	ball.radial_segments = 20
	ball.rings = 12
	meshes.ball = ball
	var cyl = CylinderMesh.new()
	cyl.height = 1
	cyl.radial_segments = 12
	meshes.cyl = cyl
	var leaf = SphereMesh.new()
	leaf.radial_segments = 7
	leaf.rings = 4
	meshes.leaf = leaf
	var cone = CylinderMesh.new()
	cone.top_radius = 0
	cone.height = 1
	cone.radial_segments = 9
	meshes.cone = cone

func batch(kind, color, tr, style = 0):
	var k = str(style) + kind
	if not batches.has(k):
		batches[k] = []
	batches[k].append([tr, Color(color) if color is String else color])

func part(x,y,z,w,h,d,color,kind="box",style=0,ry=0.0):
	batch(kind,color,Transform3D(Basis(Vector3.UP,ry).scaled_local(Vector3(w,h,d)),Vector3(x,y,z)),style)

func finish(parent):
	for k in batches:
		var inst = MultiMeshInstance3D.new()
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.mesh = meshes[k.substr(1)]
		m.instance_count = batches[k].size()
		for i in m.instance_count:
			m.set_instance_transform(i,batches[k][i][0])
			m.set_instance_color(i,batches[k][i][1])
		inst.multimesh = m
		inst.material_override = [solid,luminous,glass][int(k[0])]
		if k[0]=="1":
			inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(inst)
	batches.clear()

func sign3(parent,txt,at,angle,height,tint=Color.WHITE):
	var label = Label3D.new()
	label.font = FACE
	label.text = txt
	label.font_size = 64
	label.pixel_size = height/64.0
	label.outline_size = 0
	label.modulate = tint
	label.position = at
	label.rotation.y = angle
	label.visibility_range_end = 115
	parent.add_child(label)
	return label

func rounded(a):
	var half = Vector3(a[14],a[15],a[16])/2
	var radius = minf(a[17], minf(half.x,minf(half.y,half.z)) * 0.99)
	var core = half - Vector3.ONE * radius
	var cube = BoxMesh.new()
	cube.size = half*2
	cube.subdivide_width = 5
	cube.subdivide_height = 5
	cube.subdivide_depth = 5
	var data = cube.get_mesh_arrays()
	var pts = data[Mesh.ARRAY_VERTEX]
	var norms = data[Mesh.ARRAY_NORMAL]
	for i in pts.size():
		var p = pts[i]
		for j in 3:
			var v = p[j]/half[j]
			if abs(v)>0.2 and abs(v)<0.95:
				p[j] = sign(v)*(core[j]+(abs(v)-0.33)*1.5*radius)
		var q = p.clamp(-core,core)
		norms[i] = (p-q).normalized()
		pts[i] = q + norms[i]*radius
	data[Mesh.ARRAY_VERTEX] = pts
	data[Mesh.ARRAY_NORMAL] = norms
	data[Mesh.ARRAY_TANGENT] = null
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

func vehicle(parts,idx):
	var root = Node3D.new()
	add_child(root)
	for a in parts:
		var b = Basis(Vector3(a[2],a[3],a[4]),Vector3(a[5],a[6],a[7]),Vector3(a[8],a[9],a[10]))
		var k = a[0]
		if k=="ring":
			k += str(a[14])
			if not meshes.has(k):
				var tor = TorusMesh.new()
				tor.inner_radius = a[14]-a[15]
				tor.outer_radius = a[14]+a[15]
				tor.rings = 28
				tor.ring_segments = 10
				meshes[k] = tor
			b = b * Basis(Vector3.RIGHT,PI/2)
		elif k=="round":
			k += str(a.slice(14))
			if not meshes.has(k):
				meshes[k] = rounded(a)
		var style = 1 if a[1] in ["ff3725","fff4d7"] else 2 if a[1] in ["122646","a8bcc9","233954"] else 0
		batch(k,a[1],Transform3D(b,Vector3(a[11],a[12],a[13])),style)
	if idx<2:
		for s in [-1,1]:
			sign3(root,"UB\nDELIVERY",Vector3(0.387*s,1.405,0.82),s*PI/2,0.115)
		sign3(root,"UB",Vector3(0,1.47,1.197),0,0.255)
		sign3(root,"D E L I V E R Y",Vector3(0,1.275,1.197),0,0.086)
		part(0,0.48,1.12,0.31,0.096,0.025,"fff4e4")
		sign3(root,"0001 УБ",Vector3(0,0.48,1.135),0,0.052,Color("263448"))
	else:
		sign3(root,"UB DELIVERY",Vector3(0,1.19,1.404),0,0.13)
		part(0,0.65,2.14,0.6,0.18,0.025,"fff4e4")
		sign3(root,"0001 УБ",Vector3(0,0.65,2.16),0,0.112,Color("16263c"))
	finish(root)
	return root

func traffic_car(c):
	var car = Node3D.new()
	add_child(car)
	part(0,0.66,0,1.93,0.68,4.3,c)
	part(0,1.15,0.12,1.77,0.62,2.55,"233850","box",2)
	part(0,1.483,0.12,1.8,0.094,2.57,c)
	for s in [-1,1]:
		part(0.91*s,1.17,0,0.06,0.6,0.12,c)
		part(0.63*s,0.76,-2.16,0.48,0.16,0.05,"fff1c9","box",1)
		part(0.63*s,0.76,2.16,0.48,0.16,0.05,"ff4134","box",1)
		for t in [-1,1]:
			for wheel in [[0.67,0.9,"172330"],[0.38,0.94,"b9d0dd"]]:
				var base = Basis(Vector3.BACK,PI/2).scaled_local(Vector3(wheel[0],0.25,wheel[0]))
				batch("cyl",wheel[2],Transform3D(base,Vector3(s*wheel[1],0.34,1.32*t)))
	finish(car)
	return car

# Local +Z faces the road. Each customer has a separate coat, hair and parcel.
func customer(idx):
	var person = Node3D.new()
	add_child(person)
	var jacket = ["198779","cc4741","3d647f","e79432","708345","64428b","a2503e","38679f"][idx]
	var skin = ["dfa070","edb083","d19a69","e2a171"][idx%4]
	var hair = "767881" if idx in [2,4] else "212031"
	var pants = "26354d"
	for s in [-1,1]:
		part(s*0.138,0.12,0.042,0.225,0.22,0.35,"202436","ball")
		part(s*0.138,0.49,0,0.212,0.77,0.23,pants,"cyl")
		part(s*0.274,1.23,0,0.24,0.28,0.29,jacket,"ball")
		part(s*0.315,1.015,0,0.174,0.46,0.17,jacket,"cyl")
		part(s*0.33,0.95,0.148,0.142,0.16,0.39,jacket,"ball")
		part(s*0.327,0.99,0.36,0.144,0.158,0.17,skin,"ball")
	part(0,1.04,0,0.636,0.91,0.434,jacket,"ball")
	part(0,0.858,0,0.59,0.332,0.399,jacket,"cyl")
	part(0,1.408,0,0.205,0.25,0.205,skin,"cyl")
	part(0,1.36,-0.015,0.548,0.128,0.448,"ffdc8a" if idx%2 else "193457","ball")
	part(0,1.643,0,0.507,0.541,0.445,skin,"ball")
	part(0,1.743,-0.068,0.557,0.482,0.451,hair,"ball")
	part(0,1.846,0.05,0.511,0.26,0.361,hair,"ball")
	if idx in [1,2,4,5]:
		part(0,1.487,-0.17,0.555,0.61,0.31,hair,"ball")
		part(0,1.925,-0.145,0.27,0.27,0.26,hair,"ball")
	if idx in [0,3,6]:
		part(0,1.9,-0.04,0.584,0.26,0.485,jacket,"ball")
		part(0,1.842,0.153,0.545,0.064,0.37,jacket,"ball")
	for s in [-1,1]:
		part(s*0.242,1.632,0,0.077,0.124,0.103,skin,"ball")
		part(s*0.096,1.647,0.21,0.044,0.057,0.02,"24212a","ball")
		part(s*0.098,1.707,0.201,0.094,0.019,0.018,hair,"ball")
		if idx in [4,7]:
			for dy in [-0.055,0.055]:
				part(s*0.105,1.65+dy,0.232,0.16,0.014,0.022,pants)
				part(s*(0.105+dy*1.35),1.65,0.232,0.013,0.114,0.022,pants)
			part(0,1.67,0.238,0.084,0.016,0.016,pants)
	part(0,1.596,0.218,0.047,0.052,0.039,skin,"ball")
	part(0,1.528,0.198,0.089,0.019,0.018,"9b493f","ball")
	finish(person)
	var parcel=Node3D.new()
	parcel.name="Package"
	person.add_child(parcel)
	part(0,1.021,0.371,0.566,0.294,0.365,"ce9056")
	part(0,1.162,0.371,0.585,0.04,0.377,"ebb374")
	part(0,1.043,0.371,0.132,0.288,0.389,"ffdc9b")
	finish(parcel)
	return person

func delivery_van():
	var van=Node3D.new()
	add_child(van)
	var dark="19283b"
	var orange="ff691d"
	var white="f6f1e7"
	part(0,0.58,0,2.14,0.38,5.42,dark)
	part(0,0.99,-1.64,2.10,0.85,2.13,orange)
	part(0,1.68,-1.39,2,0.86,1.45,"1e374b","box",2)
	part(0,2.17,-1.39,2.1,0.16,1.59,orange)
	part(0,1.39,-2.38,2.06,0.17,0.68,orange)
	part(0,1.79,0.99,2.19,2.33,3.6,white)
	part(0,1.11,0.99,2.21,0.72,3.62,orange)
	part(0,2.97,0.99,2.25,0.11,3.7,dark)
	part(0,1.59,2.818,0.042,2.56,0.049,dark)
	part(0,0.56,2.84,2.23,0.19,0.22,dark)
	part(0,0.8,2.84,0.63,0.183,0.04,white)
	part(0,0.88,-2.71,0.96,0.37,0.05,dark)
	sign3(van,"8830 УБ",Vector3(0,0.8,2.868),0,0.12,Color(dark))
	sign3(van,"UB",Vector3(-0.474,2.24,2.81),0,0.5,Color(dark))
	sign3(van,"EXPRESS",Vector3(0.49,2.23,2.81),0,0.158,Color(dark))
	for s in [-1,1]:
		part(s*0.98,1.66,-2.06,0.095,1,0.1,orange)
		part(s*1.17,1.67,-1.88,0.34,0.21,0.17,dark)
		part(s*1.07,1.26,2.81,0.134,0.63,0.077,"fa3828","box",1)
		part(s*0.79,1.07,-2.73,0.41,0.28,0.06,"ffecc4","box",1)
		part(s*0.3,1.5,2.84,0.35,0.076,0.095,dark)
		sign3(van,"UB DELIVERY",Vector3(1.11*s,2.18,0.97),s*PI/2,0.392,Color(dark))
		for z in [-1.85,1.85]:
			for spec in [[0.89,1.01,"111d2b"],[0.53,1.04,"b7d7da"],[0.25,1.061,dark]]:
				var basis_=Basis(Vector3.FORWARD,PI/2).scaled_local(Vector3(spec[0],0.34,spec[0]))
				batch("cyl",spec[2],Transform3D(basis_,Vector3(s*spec[1],0.455,z)))
	finish(van)
	return van
