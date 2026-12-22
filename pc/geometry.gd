extends Node3D

const FACE = preload("res://assets/Body.ttf")
var meshes = {}
var batches = {}
var solid = StandardMaterial3D.new()
var luminous = StandardMaterial3D.new()
var glass = StandardMaterial3D.new()
var paint = StandardMaterial3D.new()
var chrome = StandardMaterial3D.new()
var surfaces = [solid,luminous,glass,paint,chrome]

func _init():
	solid.vertex_color_use_as_albedo = true
	solid.roughness = 0.73
	paint.vertex_color_use_as_albedo=true
	paint.metallic=0.24
	paint.roughness=0.23
	chrome.vertex_color_use_as_albedo=true
	chrome.metallic=0.69
	chrome.roughness=0.27
	luminous.vertex_color_use_as_albedo = true
	luminous.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.vertex_color_use_as_albedo = true
	glass.roughness = 0.21
	glass.metallic = 0.38
	meshes.box = BoxMesh.new()
	var ball = SphereMesh.new()
	ball.radial_segments = 24
	ball.rings = 12
	meshes.ball = ball
	var cyl = CylinderMesh.new()
	cyl.height = 1
	cyl.radial_segments = 20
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
		if k.substr(1).begins_with("crown"):inst.visibility_range_end=270
		if k.substr(1).begins_with("sprig"):inst.visibility_range_end=88
		inst.material_override = surfaces[int(k[0])]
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

# Smooth horizontal profiles. Each row specifies height, half-width, half-depth
# and the centre offsets in Z and X. Exponents below 1 form rounded rectangles.
func shell(rows,c,power=1.0,style=0,count=24):
	var key="section"+str(rows.hash())+"_"+str(power)+"_"+str(count)
	if not meshes.has(key):
		var points=PackedVector3Array()
		var indices=PackedInt32Array()
		var norms=PackedVector3Array()
		for row in rows:
			for i in count:
				var a=i*TAU/count
				var x=sign(sin(a))*pow(abs(sin(a)),power)*row[1]
				var z=sign(cos(a))*pow(abs(cos(a)),power)*row[2]
				points.append(Vector3(x+(row[4] if row.size()>4 else 0.0),row[0],z+(row[3] if row.size()>3 else 0.0)))
		for j in rows.size():
			for i in count:
				var n=j*count+i
				var k=j*count+(i+1)%count
				var tangent=points[k]-points[j*count+(i+count-1)%count]
				var rise=points[n+count if j+1<rows.size() else n]-points[n-count if j else n]
				norms.append(tangent.cross(rise).normalized())
				if j>0:indices.append_array([n,k,n-count,k,k-count,n-count])
		var buffers=[]
		buffers.resize(Mesh.ARRAY_MAX)
		buffers[Mesh.ARRAY_VERTEX]=points
		buffers[Mesh.ARRAY_NORMAL]=norms
		buffers[Mesh.ARRAY_INDEX]=indices
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buffers)
		meshes[key]=mesh
	batch(key,c,Transform3D.IDENTITY,style)

func rod(a,b,d,c,style=0,kind="cyl"):
	var v=b-a
	var m=Basis(Quaternion(Vector3.UP,v.normalized())).scaled_local(Vector3(d,v.length(),d))
	batch(kind,c,Transform3D(m,(a+b)*0.5),style)

func soft(x,y,z,w,h,d,r,c,style=0):
	var key="soft"+str([w,h,d,r])
	if not meshes.has(key):
		var a=[]
		a.resize(14)
		a.append_array([w,h,d,r])
		meshes[key]=rounded(a)
	batch(key,c,Transform3D(Basis.IDENTITY,Vector3(x,y,z)),style)

# Contact darkening stays visible in the low graphics preset too.
var contact_material
func contact(parent,w,d,y=0.036,z=0.0):
	if not contact_material:
		contact_material=ShaderMaterial.new()
		contact_material.shader=preload("res://contact.gdshader")
	var cast=MeshInstance3D.new()
	cast.mesh=PlaneMesh.new()
	cast.mesh.size=Vector2(w,d)
	cast.position=Vector3(0,y,z)
	cast.material_override=contact_material
	cast.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(cast)

func configure_street(grit):
	var panes=ShaderMaterial.new()
	panes.shader=preload("res://windows.gdshader")
	surfaces.append(panes)
	var pavement=ShaderMaterial.new()
	pavement.shader=preload("res://street.gdshader")
	pavement.set_shader_parameter("sidewalk",true)
	pavement.set_shader_parameter("grit",grit)
	surfaces.append(pavement)
	for variant in 3:
		meshes["crown"+str(variant)]=canopy(variant)
		meshes["sprig"+str(variant)]=leaves(variant)

# One indexed mesh per crown variant is shared by all the street trees.
func canopy(variant):
	var rand=RandomNumberGenerator.new()
	rand.seed=811+variant
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 82:
		var dir=Vector3(rand.randf_range(-1,1),rand.randf_range(-1,1),rand.randf_range(-1,1)).normalized()
		var center=dir*rand.randf_range(0.19,0.42)
		var r=rand.randf_range(0.067,0.166)
		var col=0.68+center.y*0.48+rand.randf_range(-0.13,0.16)
		var verts=[]
		for j in 6:
			var angle=j*TAU/6
			verts.append(center+Vector3(cos(angle),rand.randf_range(-0.31,0.31),sin(angle))*r*rand.randf_range(0.73,1.18))
		for side in [-1,1]:
			var tip=center+Vector3.UP*r*side
			for j in 6:
				var a=verts[j]
				var b=verts[(j+1)%6]
				var n=(tip-center+dir*0.12+(a+b)*0.5-center).normalized()
				st.set_normal(n)
				st.set_color(Color(col,col,col))
				for v in ([a,b,tip] if side>0 else [b,a,tip]):st.add_vertex(v)
	st.index()
	return st.commit()

func leaves(variant):
	var rand=RandomNumberGenerator.new()
	rand.seed=124+variant
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 520:
		var d=Vector3(rand.randf_range(-1,1),rand.randf_range(-1,1),rand.randf_range(-1,1)).normalized()
		var v=d*rand.randf_range(0.355,0.529)
		var axis=d.cross(Vector3.UP).normalized().rotated(d,rand.randf()*TAU)
		var up=axis.cross(d)
		var shade=rand.randf_range(0.78,1.31)+v.y*0.39
		st.set_normal(d)
		st.set_color(Color(shade,shade,shade*0.81))
		var r=rand.randf_range(0.013,0.036)
		for vert in [v-axis*r,v+d*r+up*r*1.66,v+axis*r,v-axis*r,v+axis*r,v-d*r-up*r*2.17]:
			st.add_vertex(vert)
	return st.commit()

func linden(x,z,h,tint):
	var trunk="514039"
	var base=Vector3(x,0.19,z)
	rod(base,base+Vector3.UP*h*0.62,0.227,trunk)
	for i in 4:
		var a=1.57*i+x
		rod(base+Vector3.UP*h*(0.33+i*0.045),base+Vector3(cos(a)*0.17,0.66,sin(a)*0.17)*h,0.096,trunk)
	part(x,h*0.783,z,h*0.688,h*0.77,h*0.688,tint,"crown"+str(posmod(roundi(x+z),3)),0,x+z)
	part(x,h*0.783,z,h*0.688,h*0.77,h*0.688,tint,"sprig"+str(posmod(roundi(x+z),3)),0,x+z)
	part(x,0.223,z,1.33,0.038,1.33,"554c40")
