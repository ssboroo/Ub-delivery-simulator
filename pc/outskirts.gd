extends "res://geometry.gd"

const Book=preload("res://dispatch.gd")
var rng=RandomNumberGenerator.new()
var sites=[]
var rows=[]
var district=0

func create(book):
	rng.seed=824
	var road=Node3D.new()
	var variations=[]
	for x in [0,100]:
		for z in [0,100]:
			for rot in 2:
				var origin=Vector3(x,0,z)
				var mat=Basis(Vector3.UP,PI/2*rot)
				for s in [-1,1]:
					for pair in [[0.14,0.105,"efc549"],[8.72,0.2,"efecde"]]:
						stripe(mat,origin,s*pair[0],50,pair[1],74,pair[2])
					for i in range(17,88,8):
						stripe(mat,origin,4.5*s,i,0.17,3.8,"ecece1")
				for k in range(-6,7):
					for off in [11,89]:stripe(mat,origin,1.3*k,off,0.65,3.2,"e6e6df")
	finish(road)
	for i in 18:
		var template=Node3D.new()
		for x in [50,150]:
			for z in [50,150]:
				generate_block(x,z,i%9)
		finish(template)
		variations.append(template)
	for x in range(-2000,2001,200):
		for z in range(-2000,2001,200):
			var cell=Node3D.new()
			cell.position=Vector3(x,0,z)
			add_child(cell)
			cell.add_child(road.duplicate())
			if x< -400 or z< -400 or x>=400 or z>=400:
				var zone=Book.zone(Vector2(x+100,z+100))
				var piece=variations[zone+9*rng.randi_range(0,1)].duplicate()
				piece.rotation.y=rng.randi_range(0,3)*PI/2
				piece.position=Vector3(100,0,100)-piece.basis*Vector3(100,0,100)
				cell.add_child(piece)
			rows.append([cell,Vector2(x+100,z+100)])
			cell.visible=false
	road.free()
	for v in variations:v.free()
	for store in book.stores:
		var node=shop(store)
		sites.append([node,store.p])
		node.visible=false
	track(Vector2.ZERO,false)

func stripe(mat,origin,x,z,w,d,c):
	batch("box",c,Transform3D(mat.scaled_local(Vector3(w,0.02,d)),origin+mat*Vector3(x,0.015,z)))

func generate_block(x,z,zone):
	var walls=["b4c0c3","d6b98f","dd9567","daa897","c3d3db","90a6bc","e4ded0","c5c4c5","afbfca"]
	var theme=walls[zone]
	part(x,0.09,z,81.6,0.18,81.6,"c4c2b9","box",6)
	part(x,0.16,z,73,0.12,73,"93a76e" if zone in [1,2,6,7] else "aca99e")
	for s in [-1,1]:
		for t in [-1,1]:
			var a=x+s*18
			var b=z+t*18
			var h=rng.randi_range(3,7)
			if zone in [1,2] and rng.randf()<0.72:
				part(a,1.73,b,17,3.06,17,"f4e5cb","cyl")
				part(a,4.32,b,18,2.6,18,"f2ede6","cone")
				part(a,2.6,b,17.12,0.29,17.12,"4688b7","cyl")
				part(a,1.48,b+8.5,2.2,2.7,0.16,"b44921")
				part(a+1,5.6,b,0.51,2.5,0.51,"5e5454")
				part(a,1.1,b-13,31,2,0.24,"886341")
			elif zone in [0,8]:
				part(a,4.6,b,30,9,29,theme)
				part(a,9.3,b,31,0.8,30,"6d8795")
				part(a,3.55,b+14.6*t,10,6.9,0.4,"596272")
				for j in 3:part(a+15*s,1.7,b+8*j-8,3,3,7,["cb642d","275989","527c67"][j])
				if t==1:part(a,10,b-7,2.6,20,2.6,"825347","cyl")
			else:
				if zone in [5,7]:h+=rng.randi_range(3,9)
				if zone==6:h=3
				var top=3.5*h
				part(a,top/2,b,29,top,29,theme)
				part(a,top,b,29.8,0.54,29.8,"f4e9de")
				part(a,top+0.6,b,15,1.6,11,"758198")
				for k in h:
					part(a,2.05+k*3.5,b,29.15,1.67,29.15,"426887","box",5)
				for j in [-11,-4,4,11]:
					part(a+j,top/2,b,1.2,top,29.5,theme)
					part(a,top/2,b+j,29.5,top,1.2,theme)
				part(a+14.8*s,3.8,b,0.6,1.2,28,"eee2be")
			for j in [Vector2(37*s,15*t),Vector2(15*s,37*t),Vector2(s*37,t*34)]:
				linden(x+j.x,z+j.y,5.2,"627f42" if zone<6 else "496b3e")
			part(x+39*s,3.8,z+19*t,0.17,7.6,0.17,"3b4753")
			part(x+41*s,7.6,z+19*t,4.2,0.16,0.23,"38465b")
			part(x+42.4*s,7.48,z+19*t,1.5,0.17,0.53,"fff8cc","box",1)

func shop(store):
	var root=Node3D.new()
	add_child(root)
	var tint=Color(Book.STORES[store.kind][1]).darkened(0.46)
	var oak=Color("9e6e4d")
	var metal=Color("202833")
	root.position=Vector3(store.p.x+9,0.2,store.p.y)
	root.rotation.y=-PI/2
	part(0,2,0,10,4,2.54,metal)
	part(0,1.85,1.31,9.74,2.75,0.16,"29201e")
	part(0,4.18,1.37,10.3,1.8,0.43,tint)
	part(0,5.11,1.32,10.4,0.14,0.68,metal)
	part(0,1.101,2.05,7.91,0.14,1.29,"e1c8a5")
	part(0,0.54,1.9,7.85,1.05,0.86,metal)
	for j in 56:part(j*0.138-3.79,0.554,2.369,0.122,0.973,0.086,oak.lightened((j%4)*0.021))
	part(0,1.009,2.424,7.77,0.025,0.018,"ffe2ac","box",1)
	for j in 76:part(j*0.13-4.9,1.994,1.41,0.111,2.82,0.05,"47322a")
	for j in 13:
		var col="e6d2b1" if j%2 else tint
		batch("box",col,Transform3D(Basis(Vector3.RIGHT,0.21).scaled_local(Vector3(0.79,0.081,2.07)),Vector3((j-6)*0.79,3.323,2.234)))
		part((j-6)*0.79,3.064,3.213,0.79,0.196,0.09,col)
		part((j-6)*0.79,2.974,3.214,0.79,0.133,0.09,col,"ball")
	for s in [-1,1]:
		part(s*4.45,1.5,1.48,0.4,3,0.32,metal)
		part(s*4.45,1.48,1.66,0.165,2.91,0.06,oak)
		part(s*3.03,2.05,1.532,2.26,1.899,0.11,"14171c")
		for k in 3:
			var y=1.18+0.47*k
			part(s*3.03,y,1.75,2.21,0.066,0.49,oak)
			part(s*3.03,y+0.411,1.955,2.07,0.021,0.03,"ffd098","box",1)
			for j in 6:
				var x=s*(2.15+j*0.349)
				if store.kind==0:
					part(x,y+0.197,1.824,0.234,0.31,0.218,"ae764c" if j%2 else tint,"cyl")
					part(x,y+0.337,1.824,0.245,0.047,0.242,"cfb384","cyl")
					part(x,y+0.209,1.947,0.123,0.101,0.006,"f3dfba")
				elif store.kind==3:
					part(x,y+0.111,1.812,0.165,0.198,0.165,"cab8a9","cyl")
					part(x,y+0.244,1.812,0.264,0.243,0.25,"4c6a38","leaf")
					part(x,y+0.333,1.857,0.199,0.162,0.201,["eeb253","c94e5a","f8ecdb"][k],"ball")
				else:
					part(x,y+0.187,1.815,0.272,0.271,0.278,[tint,oak,"bc7650"][k])
					part(x,y+0.2,1.958,0.079,0.284,0.01,"e2ceab")
		for k in [1.67,3.47]:
			part(k*s,2.826,2.36,0.023,0.776,0.023,metal,"cyl")
			part(k*s,2.556,2.36,0.49,0.334,0.49,metal,"cone")
			part(k*s,2.382,2.36,0.303,0.147,0.303,"ffe2ae","ball",1)
		if store.kind==0:
			for j in 3:
				var x=s*(1.436+j*0.293)
				part(x,1.319,2.382,0.202,0.285,0.202,"f9e5c8","cyl")
				part(x,1.315,2.382,0.206,0.119,0.206,tint,"cyl")
				part(x,1.479,2.382,0.214,0.046,0.214,metal,"cyl")
		part(s*3.41,1.334,2.24,0.489,0.365,0.487,oak,"cyl")
		for j in 7:
			part(s*3.41+cos(j)*0.197,1.62+(j%3)*0.11,2.24+sin(j)*0.19,0.268,0.452,0.28,"527a3b","leaf")
		for j in 3:part(3.689*s,4.027+0.147*j,1.613,0.486-0.087*j,0.049,0.034,"eba863","box",1)
	part(0,2.08,1.593,2.841,1.474,0.104,oak)
	part(0,2.08,1.655,2.748,1.39,0.054,"192328")
	sign3(root,"•   UB   •",Vector3(0,2.461,1.706),0,0.148,Color("f9d391"))
	sign3(root,"АВАХ ЦЭГ",Vector3(0,2.199,1.707),0,0.217)
	sign3(root,store.name.to_upper(),Vector3(0,4.076,1.62),0,0.586)
	finish(root)
	return root

func track(p,on):
	for row in rows:row[0].visible=row[1].distance_squared_to(p)<345000
	for site in sites:site[0].visible=on and site[1].distance_squared_to(p)<60000
