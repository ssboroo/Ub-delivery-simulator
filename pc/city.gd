extends "res://models.gd"

var rng = RandomNumberGenerator.new()
var sun = DirectionalLight3D.new()
var env = Environment.new()
var sky_mat = ShaderMaterial.new()
var traffic = []
var asphalt = ShaderMaterial.new()
var signals = [[],[]]
var light_phase = -1
var time = 0.0
var clearings=[]
var outer=preload("res://outskirts.gd").new()

const SHOPS = ["ЦАЙНЫ ГАЗАР","ХАЛУУН БУУЗ","НОМ","ЗООГИЙН ГАЗАР","ӨГЛӨӨ КОФЕ","ХҮНС","ЭМИЙН САН","ТАЛХ • СҮҮ","ХОТЫН РАДИО","ТҮЦ"]

func choose(list):
	return list[rng.randi_range(0,list.size()-1)]

func build(book):
	rng.seed = 72893
	var light = WorldEnvironment.new()
	add_child(light)
	light.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky_mat.shader=preload("res://horizon.gdshader")
	env.sky.sky_material=sky_mat
	env.sky.radiance_size=Sky.RADIANCE_SIZE_128
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=0.94
	env.tonemap_white=4.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.fog_density = 0.0024
	env.fog_sky_affect = 0.04
	add_child(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 92
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 0.75
	var ground = MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(4600,4600)
	ground.material_override = asphalt
	asphalt.shader=preload("res://street.gdshader")
	var noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.47
	var grain=noise.get_image(384,384)
	grain.generate_mipmaps()
	var rough_map=ImageTexture.create_from_image(grain)
	asphalt.set_shader_parameter("grit",rough_map)
	configure_street(rough_map)
	outer.configure_street(rough_map)
	add_child(ground)
	add_child(outer)
	outer.create(book)
	for site in book.stores+book.homes:
		if max(abs(site.p.x),abs(site.p.y))<400:
			clearings.append(site.p-book.normal(site.p)*6.5)

	for x in range(-350,351,100):
		for z in range(-350,351,100):
			block(x,z)
			finish(self)
	for i in 56:
		var vertical = i%2==0
		var s = 1 if i%4<2 else -1
		var lane = (floori(i/4.0)%7-3)*100 + (-1 if vertical else 1)*s*2.7
		var model = traffic_car(choose(["edeee9","345b91","ea5238","b9c7ca","f4ac26","2a374e"]))
		model.rotation.y = (PI if s==1 else 0.0) if vertical else -s*PI/2
		traffic.append([model,vertical,s,lane,rng.randf_range(-290,290),rng.randf_range(7,11)])
	set_sky(0)

func set_sky(idx):
	var sky_color=Color(["2563aa","185f9d","485e6c","56457c","061025"][idx])
	var horizon=Color(["ffdeab","c9dfef","909fa8","ff9864","203255"][idx])
	var darkness=[0.08,0.0,0.25,0.57,1.0][idx]
	sky_mat.set_shader_parameter("zenith",sky_color)
	sky_mat.set_shader_parameter("horizon",horizon)
	sky_mat.set_shader_parameter("darkness",darkness)
	sky_mat.set_shader_parameter("coverage",0.31 if idx==2 else 0.61)
	asphalt.set_shader_parameter("rain",1.0 if idx==2 else 0.0)
	asphalt.set_shader_parameter("darkness",darkness)
	for geo in [self,outer]:
		geo.surfaces[5].set_shader_parameter("darkness",darkness)
		geo.surfaces[6].set_shader_parameter("rain",1.0 if idx==2 else 0.0)
	env.fog_light_color = horizon.darkened(0.14)
	env.fog_density = [0.0016,0.0017,0.006,0.0036,0.004][idx]
	env.ambient_light_color = Color(["c5d8fa","c5dbff","bdd1df","d2bde9","97b5f7"][idx])
	env.ambient_light_energy = [0.52,0.52,0.66,0.53,0.36][idx]
	sun.rotation_degrees = Vector3([-32,-53,-57,-16,-46][idx],-46,0)
	sun.light_color = Color(["ffdda2","fff2da","cedce9","ffae70","abbffe"][idx])
	sun.light_energy = [0.58,0.72,0.27,0.79,0.19][idx]



func reserved(x,z):
	for site in clearings:
		if Vector2(x,z).distance_squared_to(site)<58:return true
	return false

func tree(x,z):
	if reserved(x,z):return
	var h = rng.randf_range(4.0,7.0)
	var hue=choose(["708946","93a34f","c79337","537c49","496e40"])
	linden(x,z,h,hue)

func block(x,z):
	part(x,0.075,z,81.6,0.15,81.6,"a8aeb7")
	part(x,0.15,z,80.8,0.12,80.8,"aca9a0","box",6)
	if x==-50 and z==50:
		plaza()
	elif (x==250 and z==250) or (x==150 and z==150):
		part(x,0.25,z,74,0.1,74,"80ac56")
		for i in 42:
			tree(x+rng.randf_range(-33,33),z+rng.randf_range(-33,33))
		part(x,0.32,z,24,0.1,20,"5eabce","cyl",2)
	elif z==-250 and x<0:
		part(x,0.23,z,74,0.1,74,"c4a87b")
		for i in range(-30,31,20):
			for j in range(-30,31,20):
				part(x+i,1.5,z+j,10,2.6,10,"fff5dc","cyl")
				part(x+i,3.85,z+j,10.8,2.4,10.8,"f7eddd","cone")
				part(x+i,2.52,z+j,10.1,0.27,10.1,"467ab9","cyl")
				part(x+i,1.42,z+j+5,1.8,2.3,0.2,"b15122")
				part(x+i+1,4.95,z+j,0.28,2.0,0.28,"555459")
	else:
		for dx in [-18,18]:
			for dz in [-18,18]:
				if x==-50 and z==-50 and dz>0:
					if dx<0: tower()
				else:
					building(x+dx,z+dz,sign(dx),sign(dz))
	for s in [-1,1]:
		for n in [-29,-12,12,29]:
			tree(x+n,z+s*37)
			if x!=-50 or z!=50: tree(x+s*37,z+n)
		for n in [-22,22]:
			if reserved(x+s*39,z+n):continue
			part(x+s*39,3.75,z+n,0.145,7.5,0.145,"354051")
			part(x+s*40.6,7.48,z+n,3.32,0.14,0.18,"354051")
			part(x+s*42,7.34,z+n,1.45,0.18,0.55,"fff1b4","box",1)
		for along in [-5,5]:
			if reserved(x+s*37,z+along):continue
			for j in 4:
				part(x+s*(36.6+j*0.135),0.728,z+along,0.113,0.075,2.359,"8a5435")
			for j in 3:
				part(x+s*36.6,0.879+j*0.138,z+along,0.072,0.102,2.359,"805136")
			for off in [-0.92,0.92]:
				part(x+s*36.758,0.479,z+along+off,0.359,0.513,0.091,"2d353e")
			part(x+s*36.9,0.742,z+along+1.773,0.573,1.016,0.573,"313e45","cyl")
			part(x+s*36.9,1.264,z+along+1.773,0.592,0.054,0.592,"8c999c","cyl",4)
		for t in [-1,1]:
			var at = Vector3(x+s*39,4.6,z+t*39)
			part(at.x,2.3,at.z,0.18,4.6,0.18,"263445")
			part(at.x,4.45,at.z,0.58,1.47,0.58,"122035")
			var sig = MeshInstance3D.new()
			sig.mesh = meshes.box
			sig.scale = Vector3(0.64,0.32,0.64)
			sig.position = at
			sig.visibility_range_end = 125
			add_child(sig)
			signals[0 if s==t else 1].append(sig)

func building(x,z,s,t):
	var high = rng.randf()<0.24
	var h = 7+3.3*rng.randi_range(0,11 if high else 4)
	var tint = choose(["e9cfb2","d98d65","efeada","e7b58b","b8c5d3"])
	var pane = choose(["357fa3","466988","5087a2","28587a"])
	part(x,h/2,z,30,h,30,pane if high else tint,"box",5 if high else 0)
	part(x,h,z,30.8,0.7,30.8,"f4ead6")
	part(x+3,h+1,z,14,2,10,"686f80")
	part(x,2,z,30.12,3.86,30.12,"20354d")
	part(x,4,z,30.7,0.37,30.7,"fff2dd")
	var y = 5.6
	while y<h-0.6:
		part(x,y,z,30.19,0.19 if high else 1.91,30.19,"97c0cd" if high else pane,"box",5)
		y+=3.3
	for k in range(-14,15,4):
		part(x+k,h/2,z,0.23 if high else 1.3,h,30.27,"aac9d4" if high else tint)
		part(x,h/2,z+k,30.27,h,0.23 if high else 1.3,"aac9d4" if high else tint)
	if not high:
		for floor_index in floori((h-3.0)/3.3):
			var y0=5.25+floor_index*3.3
			for j in [-9,7]:
				part(x+j,y0-0.52,z+t*15.63,4.28,0.22,1.38,"e9e4d9")
				part(x+j,y0,z+t*16.24,4.21,0.83,0.11,"465562")
				part(x+j,y0+0.44,z+t*16.24,4.26,0.068,0.17,"d2d0c7")
				part(x+s*15.63,y0-0.52,z+j,1.38,0.22,4.28,"e9e4d9")
				part(x+s*16.24,y0,z+j,0.11,0.83,4.21,"465562")
				part(x+s*16.24,y0+0.44,z+j,0.17,0.068,4.26,"d2d0c7")
	for j in [-11,11]:
		part(x+j,h+0.72,z,2.8,1.35,2.32,"87929b")
		part(x+j,h+1.42,z,2.14,0.17,2.14,"4a5561","cyl")
	var shop = choose(["c14b29","117c75","195597","293447"])
	part(x+s*15.36,3,z,0.5,1.41,12,shop)
	part(x,3,z+t*15.36,12,1.41,0.5,shop)
	sign3(self,choose(SHOPS),Vector3(x+s*15.65,3,z),s*PI/2,0.82)
	sign3(self,choose(SHOPS),Vector3(x,3,z+t*15.65),0 if t>0 else PI,0.82)
	for i in 4:
		part(x-10+i*6,1.39,z+15.17*t,4.6,1.88,0.1,"ffd48e","box",5)
		part(x+15.17*s,1.39,z-10+i*6,0.1,1.88,4.6,"ffe6ab","box",5)

func tower():
	for i in 32:
		var w = 23.0-20.7*pow(i/32.0,2)
		part(-66+w/2,0.75+1.5*i,-24,w,1.5,14,"267aab","box",5)
		part(-66+w/2,1.5+1.5*i,-24,w+0.25,0.12,14.23,"b2e6ed")
		part(-66+w,0.8+1.5*i,-24,0.74,1.62,14.52,"fff5de")
	part(-66,24,-24,1,48,14.45,"ffffe3")
	for i in range(2,22,3):
		var h = 48*sqrt(1.0-i/23.0)
		part(-66+i,h/2,-24,0.14,h,14.3,"80c3db")

func plaza():
	part(-50,0.26,50,76,0.2,76,"bdb6ad","box",6)
	part(-78,6,50,17,12,70,"f7eada")
	for z in range(16,86,3):
		part(-69.4,6,z,0.2,9,1.8,"466078")
		part(-68,6,z,1.27,11,1.27,"fff2d5","cyl")
	part(-70,12,50,9,1.2,71,"fff0d5")
	for k in 6:
		part(-70,12.7+k*0.53,50,8,0.6,29-k*4,"f9e9cf")
		part(-66,0.5+k*0.35,50,10-k,0.4,29,"cebaa7")
	for z in [26,74]:
		part(-25,8.7,z,0.20,17.4,0.16,"d2cabc","cyl")
		for k in 3:
			part(-25,15.8,z-1-k*2,0.09,3,2,"0067b4" if k==1 else "e2293e")
		for n in [-0.5,0,0.5]:
			part(-24.92,15.55,z-1+n,0.13,1.32,0.24,"ffda33")
		part(-24.91,16.55,z-1,0.14,0.5,0.5,"ffda33","ball")
	for k in 3: part(-44,0.86+k,50,10-k*2,1.12,13-k*2,"967763")
	var bronze="493b32"
	part(-44,6.55,50,2.42,2.6,5.94,bronze,"leaf")
	for s in [-1,1]:
		for t in [-1,1]:
			part(-44+s*0.74,4.86,50+t*1.94,0.53,3.6,0.56,bronze,"cyl")
	part(-44,7.52,47.71,1.62,3.26,1.44,bronze,"leaf")
	part(-44,8.79,47.03,1.35,1.45,2.76,bronze,"leaf")
	part(-44,9.52,47.53,0.56,1.07,0.62,bronze,"cone")
	part(-44,9.0,50.47,1.74,3.43,1.48,bronze,"leaf")
	part(-44,11.08,50.39,1.19,1.32,1.12,bronze,"ball")
	part(-44,11.77,50.39,1.65,0.92,1.52,bronze,"cone")
	part(-43.24,9.91,49.06,0.55,0.65,3.04,bronze,"cyl",0,0.12)
	part(-43.24,9.99,49.22,0.49,0.54,3.12,bronze)
	part(-44,5.9,52.92,0.57,3.52,0.85,bronze,"leaf")

func move_cars(dt,p,wide=false):
	time+=dt
	var phase = int(time/7.0)%2
	if phase!=light_phase:
		light_phase = phase
		for j in 2:
			var mat = StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color("39f69f" if j==phase else "ff4631")
			for sig in signals[j]:
				sig.material_override = mat
				sig.position.y = 4.03 if j==phase else 4.86
	var hit = false
	for a in traffic:
		var dist = -wrapf(a[4],-50.0,50.0)*a[2]
		var wait_light = (0 if a[1] else 1)!=phase and dist>=13 and dist<16 and (wide or abs(a[4])<286)
		if not wait_light:
			a[4] += a[2]*a[5]*dt
		if wide:
			var offset=p.y if a[1] else p.x
			a[4]=wrapf(a[4]-offset,-306.0,306.0)+offset
		else: a[4]=wrapf(a[4],-307.0,307.0)
		var lane=a[3]
		if wide:
			var side=p.x if a[1] else p.y
			lane=side+wrapf(lane-side,-350,350)
		var v = Vector2(lane,a[4]) if a[1] else Vector2(a[4],lane)
		a[0].position = Vector3(v.x,0,v.y)
		a[0].visible = v.distance_squared_to(p)<24000 and max(abs(v.x),abs(v.y))<1806
		if a[0].visible and not wait_light:animate_wheels(a[0],a[5],0,dt)
		var diff = (v-p).abs()
		if diff.x<(1.52 if a[1] else 2.5) and diff.y<(2.5 if a[1] else 1.52):
			hit = true
	return hit
