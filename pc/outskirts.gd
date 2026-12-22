extends "res://models.gd"

const Book=preload("res://dispatch.gd")
var rng=RandomNumberGenerator.new()
var sites=[]
var belt=Node3D.new()
var rows=[]
var district=0

func create(book):
	rng.seed=824
	var road=Node3D.new()
	var variations=[]
	add_child(belt)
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
	for i in 80:
		var a=i*TAU/80
		part(cos(a)*480,-40,sin(a)*480,246,rng.randf_range(132,210),240,"526b85","leaf",1)
	finish(belt)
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
	part(x,0.09,z,81.6,0.18,81.6,"c4c2b9")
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
					part(a,2.05+k*3.5,b,29.15,1.67,29.15,"426887","box",2)
				for j in [-11,-4,4,11]:
					part(a+j,top/2,b,1.2,top,29.5,theme)
					part(a,top/2,b+j,29.5,top,1.2,theme)
				part(a+14.8*s,3.8,b,0.6,1.2,28,"eee2be")
			for j in [Vector2(37*s,15*t),Vector2(15*s,37*t),Vector2(s*37,t*34)]:
				part(x+j.x,1.9,z+j.y,0.38,3.8,0.38,"634839")
				part(x+j.x,4.55,z+j.y,3.65,5.2,3.65,"659751" if zone<6 else "508d6a","leaf")
			part(x+39*s,3.8,z+19*t,0.17,7.6,0.17,"3b4753")
			part(x+41*s,7.6,z+19*t,4.2,0.16,0.23,"38465b")
			part(x+42.4*s,7.48,z+19*t,1.5,0.17,0.53,"fff8cc","box",1)

func shop(store):
	var root=Node3D.new()
	add_child(root)
	var tint=Book.STORES[store.kind][1]
	root.position=Vector3(store.p.x+9,0.2,store.p.y)
	root.rotation.y=-PI/2
	part(0,2,0,10,4,2.54,tint)
	part(0,1.85,1.31,9.74,2.75,0.16,"173250")
	part(0,4.18,1.37,10.3,1.8,0.43,tint)
	part(0,5.11,1.32,10.4,0.14,0.68,"ffe9c8")
	part(0,1.14,2.05,6.7,0.18,1.3,"fff3dc")
	part(0,0.6,1.9,6.42,1.16,0.86,tint)
	for i in 13:
		part((i-6)*0.79,3.17,1.98,0.79,0.28,1.72,"ffe6cd" if i%2 else tint)
	for s in [-1,1]:
		part(s*4.45,1.5,1.48,0.4,3,0.32,"ffe6cd")
		for k in 3:
			part(s*2.9,1.61+0.42*k,1.52,2.08,0.08,0.43,"dfaf85")
			for j in 4:part(s*(2.1+j*0.49),1.84+0.42*k,1.64,0.31,0.32,0.3,["ecba69","f27836","72daba"][k])
	sign3(root,store.name.to_upper(),Vector3(0,4.23,1.616),0,0.78)
	sign3(root,"АВАХ ЦЭГ",Vector3(0,0.69,2.36),0,0.38)
	finish(root)
	return root

func track(p,on):
	belt.position=Vector3(p.x,0,p.y)
	for row in rows:row[0].visible=row[1].distance_squared_to(p)<345000
	for site in sites:site[0].visible=on and site[1].distance_squared_to(p)<60000
