extends "res://people.gd"

func vehicle(parts,idx):
	if idx==2:return sedan("e9e9e3",true)
	var root = Node3D.new()
	add_child(root)
	contact(root,1.55,3.48)
	for i in parts.size():
		var a=parts[i]
		if i in range(0,8) or i in range(18,26):
			continue
		if i>=parts.size()-11:
			continue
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
		if a[1] in ["ff5908","2375cd"] and i<46:style=3
		if a[1]=="a8bcc9":style=4
		if i==43:style=1
		batch(k,a[1],Transform3D(b,Vector3(a[11],a[12],a[13])),style)
	if idx<2:
		for s in [-1,1]:
			sign3(root,"UB\nDELIVERY",Vector3(0.387*s,1.405,0.82),s*PI/2,0.115)
		sign3(root,"UB",Vector3(0,1.47,1.197),0,0.255)
		sign3(root,"D E L I V E R Y",Vector3(0,1.275,1.197),0,0.086)
		part(0,0.48,1.12,0.31,0.096,0.025,"fff4e4")
		sign3(root,"0001 УБ",Vector3(0,0.48,1.135),0,0.052,Color("263448"))
	var steel="b1b7c3"
	var black="171d27"
	# Case guards, locking catches and reflective chevrons.
	for s in [-1,1]:
		for k in [-1,1]:
			soft(0.36*s,1.366,0.819+0.344*k,0.056,0.57,0.064,0.023,black)
			soft(0.36*s,1.724,0.819+0.344*k,0.077,0.092,0.081,0.019,black)
			part(0.39*s,1.355,0.819+0.344*k,0.011,0.033,0.034,steel,"ball",4)
		soft(0.24*s,1.64,1.201,0.092,0.124,0.032,0.012,black)
		part(0.24*s,1.643,1.22,0.059,0.065,0.019,steel,"box",4)
		for j in 3:
			part(s*(0.169+0.066*j),1.162,1.194,0.055,0.044,0.011,"ffd897","box",1)
		part(s*0.249,0.794,1.048,0.072,0.047,0.054,"ff991b","ball",1)
		for j in 4:
			part(s*0.299,0.676,0.531+0.06*j,0.015,0.097,0.033,black)
		rod(Vector3(s*0.275,0.84,0.634),Vector3(s*0.275,0.85,0.967),0.032,steel,4)
		for j in 3:
			part(0.351*s,1.296+j*0.036,-0.208,0.041,0.014,0.104,black,"ball")
		part(0.301*s,0.568,-0.191,0.008,0.038,0.145,"313644")
	# Full-face shell, visor gasket and reflective shield.
	shell([[1.674,0.122,0.14,-0.067],[1.7,0.171,0.18,-0.076],[1.829,0.197,0.221,-0.092],[1.967,0.191,0.212,-0.091],[2.052,0.144,0.171,-0.071],[2.096,0.072,0.086,-0.061],[2.104,0.003,0.003,-0.061]],"f56015",0.95,3,36)
	part(0,1.89,-0.182,0.418,0.226,0.396,black,"ball")
	part(0,1.893,-0.191,0.42,0.196,0.405,"37516b","ball",2)
	part(0,1.762,-0.202,0.372,0.132,0.345,"202734","ball")
	part(0,1.699,-0.064,0.36,0.067,0.383,black,"ball")
	part(0,1.817,0.126,0.163,0.038,0.009,black)
	part(0,1.82,0.132,0.119,0.012,0.008,"ef3124","box",1)
	for s in [-1,1]:
		rod(Vector3(0.194*s,1.886,-0.13),Vector3(0.217*s,1.886,-0.13),0.074,steel,4)
		rod(Vector3(0.217*s,1.886,-0.13),Vector3(0.222*s,1.886,-0.13),0.048,black)
		for j in 4:
			part(0.19*s,1.86+0.014*j,-0.049,0.019,0.007,0.067,"ffe6c0","box",1)
	sign3(root,"UB",Vector3(0,1.911,0.131),0,0.061)
	soft(0,0.812,1.101,0.298,0.063,0.043,0.02,"ff3020",1)
	for i in range(-4,5):part(i*0.03,0.809,1.125,0.014,0.033,0.008,"ffc285","box",1)
	finish(root)
	for z in [-0.79,0.79]:wheel(root,0,z,0.321,true)
	return root

func wheel(car,x,z,r,bike=false,detailed=true):
	var axle=Node3D.new()
	car.add_child(axle)
	axle.position=Vector3(x,r,z)
	axle.name="Steer" if z<0 else "Axle"
	var spin=Node3D.new()
	axle.add_child(spin)
	spin.name="Wheel"
	spin.set_meta("r",r)
	var width=0.162 if bike else 0.23
	var edge=width*0.5
	if bike:
		if not meshes.has("rubber"):
			var tyre=TorusMesh.new()
			tyre.inner_radius=0.156
			tyre.outer_radius=0.322
			tyre.rings=48
			tyre.ring_segments=16
			meshes.rubber=tyre
		batch("rubber","14171e",Transform3D(Basis(Vector3.BACK,PI/2),Vector3.ZERO))
	else:
		rod(Vector3.LEFT*edge,Vector3.RIGHT*edge,r*2,"11141a")
	for s in ([-1,1] if bike else [sign(x)]):
		var axis=Vector3(s,0,0)
		var a=axis*(edge+0.003)
		if bike:a=axis*0.042
		rod(axis*0.004,a,r*1.25,"a3acb5",4)
		rod(a,a+axis*0.006,r*1.12,"1b242e")
		rod(a+axis*0.006,a+axis*0.011,r*0.86,"687078",4)
		for i in 7:
			var angle=TAU*i/7
			var v=Vector3(0,sin(angle),cos(angle))
			rod(a+axis*0.019+v*0.024,a+axis*0.007+v*r*0.59,0.025 if bike else 0.044,"cbd2da",4)
		rod(a,a+axis*0.031,r*0.38,"9ba7ad",4)
		if detailed:
			rod(a+axis*0.031,a+axis*0.035,r*0.19,"252933")
			for i in 5:
				var angle=TAU*i/5
				var v=Vector3(0,sin(angle),cos(angle))*r*0.142
				rod(a+axis*0.031+v,a+axis*0.039+v,0.012,"202430")
			for i in 36:
				var angle=TAU*i/36
				var v=Vector3(0,sin(angle),cos(angle))
				rod(v*r*1.001,v.rotated(Vector3.RIGHT,0.042)*r*0.977+axis*edge*0.58,0.009,"2d3035")
	finish(spin)

func animate_wheels(car,velocity,steering,dt):
	for axle in car.get_children():
		if not axle.has_node("Wheel"):continue
		var w=axle.get_node("Wheel")
		w.rotate_x(-velocity*dt/float(w.get_meta("r")))
		if axle.position.z<0:axle.rotation.y=lerpf(axle.rotation.y,-steering*0.33,minf(1,dt*9))

var traffic_prototypes={}
func traffic_car(color):
	if traffic_prototypes.has(color):
		var copy=traffic_prototypes[color].duplicate()
		add_child(copy)
		return copy
	var car=sedan(color,false)
	traffic_prototypes[color]=car
	return car

func sedan(c,player):
	var car=Node3D.new()
	add_child(car)
	var dark="131e28"
	var chrome_color="aab8c5"
	var wagon=c in ["345b91","b9c7ca"]
	var tail=0.26 if wagon else 0.0
	contact(car,3.24,6.1)
	# Rounded lower sill, bonnet, shoulder, tapered greenhouse and roof.
	shell([[0.174,0.12,0.24],[0.184,0.8,2.0],[0.27,0.929,2.195],[0.52,0.955,2.205],[0.737,0.944,2.189],[0.851,0.912,2.026,0.11],[0.94,0.897,1.666,0.249],[0.987,0.847,1.551,0.25],[0.989,0.28,0.42]],c,0.29,3,40)
	shell([[0.918,0.898,1.628,0.232],[1.055,0.857,1.461,0.249],[1.388,0.742,1.023+tail,0.257+tail],[1.456,0.699,0.912+tail,0.264+tail]],"223346",0.38,2,40)
	shell([[1.391,0.75,1.05+tail,0.25+tail],[1.451,0.735,0.972+tail,0.26+tail],[1.49,0.588,0.783+tail,0.28+tail],[1.516,0.009,0.01,0.28]],c,0.45,3,40)
	for s in [-1,1]:
		rod(Vector3(0.85*s,0.928,-1.12),Vector3(0.711*s,1.427,-0.563),0.068,c,3)
		rod(Vector3(s*0.893,0.923,0.25),Vector3(s*0.726,1.428,0.25),0.086,dark)
		rod(Vector3(s*0.832,0.93,1.562),Vector3(s*0.677,1.428,1.062+tail*2),0.125,c,3)
		rod(Vector3(0.908*s,0.928,-1.022),Vector3(0.908*s,0.928,1.36),0.027,chrome_color,4)
		part(s*0.951,0.234,0,0.044,0.113,2.35,dark)
		for z in [-0.01,1.022]:
			part(s*0.95,0.801,z,0.034,0.032,0.201,chrome_color,"box",4)
		part(s*0.983,1.016,-0.89,0.312,0.151,0.228,c,"ball",3)
		part(s*1.006,1.023,-0.819,0.235,0.122,0.092,"9aaab7","ball",2)
		for z in [-1.388,1.384]:
			rod(Vector3(s*0.932,0.347,z),Vector3(s*0.963,0.347,z),0.813,"10161f")
		soft(s*0.633,0.733,2.143,0.485,0.158,0.121,0.048,"b4131e",3)
		part(s*0.632,0.769,2.206,0.44,0.035,0.016,"ff3425","box",1)
		part(s*0.511,0.714,2.206,0.199,0.026,0.013,"ffb894","box",1)
		soft(s*0.626,0.66,-2.143,0.465,0.164,0.132,0.064,"ddd7cc",2)
		part(s*0.61,0.695,-2.212,0.393,0.038,0.02,"fff3da","box",1)
		part(s*0.7,0.32,2.202,0.16,0.043,0.024,"ac1e25")
		part(s*0.68,0.33,-2.166,0.225,0.069,0.057,dark)
	soft(0,0.53,-2.202,0.873,0.377,0.085,0.039,dark)
	for j in 5:part(0,0.395+j*0.064,-2.249,0.809,0.018,0.013,chrome_color,"box",4)
	part(0,0.218,2.149,1.691,0.14,0.149,dark)
	part(0,0.742,2.201,0.82,0.035,0.025,chrome_color,"box",4)
	part(0,0.56,2.215,0.526,0.134,0.032,"f8f6eb")
	part(0,0.835,2.154,0.104,0.08,0.071,chrome_color,"ball",4)
	if player:
		sign3(car,"0001 УБ",Vector3(0,0.561,2.237),0,0.093,Color(dark))
		sign3(car,"UB DELIVERY",Vector3(0,1.18,1.636),0,0.109)
		for s in [-1,1]:
			part(s*0.957,0.545,-0.02,0.022,0.266,1.96,"ed5514","box",3)
			sign3(car,"UB DELIVERY",Vector3(s*0.972,0.552,0),s*PI/2,0.181)
		soft(0,1.575,0.303,0.813,0.177,0.402,0.063,"f65c0c",3)
		sign3(car,"EXPRESS",Vector3(0,1.572,0.511),0,0.106)
	finish(car)
	for s in [-1,1]:
		for z in [-1.388,1.384]:wheel(car,0.894*s,z,0.351,false,player)
	return car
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
		for y in [0.99,1.65,2.635]:
			soft(s*0.897,y,2.841,0.211,0.083,0.048,0.013,"97a3ac",4)
			part(s*0.937,y,2.873,0.022,0.126,0.023,"525f6c","cyl",4)
		for y in [0.71,2.854]:
			part(s*0.539,y,2.807,0.988,0.043,0.029,dark)
		rod(Vector3(0.675*s,0.754,2.858),Vector3(0.675*s,2.8,2.858),0.035,"a7b9c6",4)
		for i in 4:part((0.45+0.145*i)*s,0.802,2.831,0.122,0.055,0.018,"ffe5a3","box",1)
		part(1.104*s,1.56,0.998,0.033,0.081,3.602,"363d46")
		part(1.112*s,2.875,0.998,0.034,0.086,3.61,"9aafbe","box",4)
		part(1.116*s,1.75,0.998,0.02,0.036,3.61,orange)
		part(1.148*s,1.74,-1.835,0.25,0.43,0.12,dark)
		part(1.148*s,1.74,-1.77,0.228,0.394,0.022,"8199b3","box",2)
		for z in [-1.85,1.85]:
			rod(Vector3(s*1.04,0.451,z),Vector3(s*1.122,0.451,z),1.02,dark)
	soft(0,2.261,-1.425,2.117,0.612,1.306,0.294,white,3)
	for i in 4:part(0,0.731+0.084*i,-2.751,0.862,0.023,0.033,"97a7b5","box",4)
	contact(van,3.79,7.791)
	finish(van)
	for s in [-1,1]:
		for z in [-1.85,1.85]:wheel(van,s*1.038,z,0.447)
	return van
