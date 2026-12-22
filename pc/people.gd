extends "res://geometry.gd"

# Heights are in metres. +Z faces the player at the sidewalk.
func customer(idx):
	var person=Node3D.new()
	add_child(person)
	var coat=Color(["1d6359","983e34","455b71","ad5723","626b48","5a4168","84493b","304563"][idx])
	var skin=Color(["d19a73","edb58e","c58f6c","e4a579"][idx%4])
	var hair=Color(["201e23","362626","534c49","211e20","7f7871","1c1718","342629","19191a"][idx])
	var long_hair=idx in [1,2,5]
	var trim=coat.darkened(0.44)
	var scarf=Color("ca9768" if idx%2 else "252d38")
	var pants=Color("2c3545" if idx%3 else "31302f")
	var accent=Color("dccabb")
	var zip=Color("adac9e")
	contact(person,1.17,0.79,0.022)
	for s in [-1,1]:
		var x=s*0.123
		var step=0.064*s*(1 if idx%2 else -1)
		soft(x,0.041,step+0.041,0.125,0.05,0.298,0.023,"b3a694")
		soft(x,0.077,step+0.041,0.122,0.087,0.285,0.042,"29272a")
		part(x,0.116,step-0.03,0.123,0.17,0.163,"28272a","ball")
		for i in 4:part(x,0.12+i*0.003,step+0.108-i*0.018,0.068,0.008,0.009,"a3998a")
		shell([[0.12,0.066,0.071,step,x],[0.165,0.075,0.078,step,x],[0.19,0.068,0.072,step,x],[0.22,0.073,0.079,step,x],[0.39,0.079,0.085,step*0.5,x],[0.5,0.074,0.08,0.028+step*0.5,x],[0.53,0.081,0.092,0.026+step*0.5,x],[0.55,0.079,0.084,0.026+step*0.5,x],[0.78,0.1,0.108,0,x*0.87],[0.94,0.108,0.126,0,x*0.85]],pants,0.86)
	# Waist, placket, seams and sloped pockets.
	var hem=0.754 if long_hair else 0.825
	shell([[hem-0.01,0.12,0.09],[hem,0.223,0.152],[hem+0.035,0.228,0.16],[1.03,0.203,0.141],[1.17,0.208,0.145],[1.31,0.228,0.151],[1.39,0.224,0.135],[1.438,0.186,0.109],[1.472,0.114,0.103],[1.47,0.055,0.07]],coat,0.76)
	for j in [[hem,0.161,1.03,0.144],[1.03,0.144,1.31,0.155],[1.31,0.155,1.44,0.117]]:
		rod(Vector3(0,j[0],j[1]),Vector3(0,j[2],j[3]),0.016,trim)
		rod(Vector3(0,j[0],j[1]+0.008),Vector3(0,j[2],j[3]+0.008),0.004,zip,4)
	part(0.009,1.337,0.163,0.018,0.044,0.01,zip,"box",4)
	for s in [-1,1]:
		rod(Vector3(s*0.072,0.919,0.151),Vector3(s*0.172,1.024,0.096),0.021,trim)
		var x=s*0.24
		shell([[1.018,0.047,0.044,0.052,x*1.18],[1.05,0.081,0.084,0.026,x*1.18],[1.115,0.083,0.084,0.005,x*1.17],[1.14,0.074,0.082,0,x*1.155],[1.21,0.085,0.091,0,x*1.11],[1.325,0.092,0.095,0,x],[1.386,0.079,0.08,0,x*0.96],[1.43,0.03,0.035,0,x*0.84]],coat)
		var elbow=Vector3(s*0.283,1.064,0.017)
		var wrist=Vector3(s*0.224,1.041,0.268)
		part(elbow.x,elbow.y,elbow.z,0.162,0.15,0.169,coat,"ball")
		finish(person)
		var joint=Node3D.new()
		joint.name="LeftArm" if s<0 else "RightArm"
		joint.position=elbow
		person.add_child(joint)
		rod(elbow,wrist,0.135,coat)
		rod(elbow.lerp(wrist,0.81),wrist,0.126,trim)
		part(x*0.884,1.047,0.29,0.095,0.092,0.12,skin,"ball")
		for i in 4:
			part(x*0.838,1.008+i*0.018,0.337,0.047,0.021,0.081-i*0.003,skin,"ball")
		part(x*0.795,1.082,0.314,0.052,0.039,0.077,skin,"ball")
		finish(joint)
		for piece in joint.get_children():piece.position-=elbow
	part(0.113,1.295,0.139,0.096,0.036,0.015,trim)
	part(0.113,1.296,0.149,0.062,0.011,0.006,accent)
	part(0,1.493,0,0.142,0.164,0.142,skin,"cyl")
	shell([[1.375,0.101,0.11],[1.422,0.163,0.157],[1.457,0.159,0.14],[1.47,0.14,0.131],[1.489,0.15,0.134],[1.518,0.121,0.12],[1.522,0.066,0.075]],scarf)
	finish(person)
	var head=Node3D.new()
	head.name="Face"
	person.add_child(head)
	head.position.y=1.493
	head.scale=Vector3.ONE*1.056
	sculpt_face(idx,skin,hair,coat,long_hair)
	finish(head)
	var parcel=Node3D.new()
	parcel.name="Package"
	person.add_child(parcel)
	wrap_box(parcel)
	person.scale=Vector3.ONE*[1.0,0.96,0.94,1.04,0.99,0.96,1.025,1.02][idx]
	return person

func sculpt_face(idx,skin,hair,coat,long_hair):
	shell([[0.022,0.018,0.027,0.066],[0.029,0.044,0.048,0.053],[0.047,0.066,0.078,0.028],[0.078,0.085,0.09,0.014],[0.117,0.096,0.1,0.003],[0.142,0.098,0.096,0.002],[0.168,0.098,0.104,0],[0.214,0.093,0.098,0],[0.246,0.074,0.077],[0.264,0.01,0.012]],skin,0.84,0,32)
	# Ears, lids, iris, brow ridges and hair around the temples.
	for s in [-1,1]:
		part(s*0.097,0.112,-0.004,0.033,0.061,0.034,skin,"ball")
		part(s*0.104,0.114,0.006,0.014,0.033,0.018,skin.darkened(0.18),"ball")
		var x=0.039*s
		part(x,0.135,0.095,0.041,0.014,0.013,"f3d7bd","ball",0,s*0.22)
		part(x,0.135,0.101,0.015,0.016,0.006,"302124","ball")
		part(x-0.002,0.138,0.104,0.003,0.003,0.003,"eeeeea","ball",1)
		rod(Vector3(0.018*s,0.139,0.102),Vector3(0.062*s,0.143,0.089),0.004,hair)
		rod(Vector3(0.019*s,0.157,0.105),Vector3(0.052*s,0.164,0.097),0.008,hair)
		rod(Vector3(0.052*s,0.164,0.097),Vector3(0.073*s,0.158,0.082),0.005,hair)
		part(s*0.091,0.166,0.025,0.033,0.089,0.067,hair,"ball")
		if long_hair:
			part(s*0.098,0.068,-0.056,0.072,0.383,0.146,hair,"ball")
			part(s*0.098,0.093,0.031,0.023,0.215,0.039,hair.lightened(0.04),"ball")
		if idx in [4,7]:
			for dy in [-0.022,0.022]:part(x,0.136+dy,0.112,0.068,0.005,0.005,"2a2929")
			for a in [-1,1]:part(x+a*0.033,0.136,0.112,0.005,0.046,0.005,"2a2929")
			rod(Vector3(s*0.072,0.151,0.112),Vector3(0.11*s,0.14,0),0.005,"2a2929")
			part(0,0.14,0.112,0.018,0.005,0.005,"2a2929")
	part(0,0.119,0.102,0.026,0.067,0.024,skin,"ball")
	part(0,0.099,0.11,0.034,0.022,0.024,skin,"ball")
	part(0,0.071,0.105,0.052,0.012,0.009,skin.lerp(Color("9d4846"),0.7),"ball")
	for s in [-1,1]:rod(Vector3.ZERO+Vector3(0,0.072,0.11),Vector3(0.026*s,0.076,0.104),0.003,"65322d")
	part(0,0.169,-0.051,0.211,0.232,0.163,hair,"ball")
	part(0,0.224,0,0.214,0.132,0.211,hair,"ball")
	for j in 12:
		var a=(j-5.5)*0.175
		part(0.086*sin(a),0.227+0.015*sin(a*3+idx),0.077*cos(a),0.053,0.071,0.06,hair.lightened((j%3)*0.013),"ball")
	if long_hair:
		part(0,0.056,-0.095,0.222,0.383,0.13,hair,"ball")
	if idx in [0,3,6]:
		shell([[0.19,0.119,0.125],[0.208,0.124,0.128],[0.266,0.107,0.117],[0.291,0.063,0.066],[0.3,0.005,0.005]],coat)
		part(0,0.193,0.117,0.202,0.017,0.168,coat,"ball")
		part(0,0.24,0.124,0.051,0.031,0.008,"ffedd0")

func wrap_box(root):
	soft(0,1.069,0.337,0.372,0.23,0.267,0.009,"bf8656")
	part(0,1.168,0.337,0.379,0.042,0.278,"d6a16d")
	part(0,1.073,0.337,0.06,0.237,0.283,"edc48b")
	part(-0.096,1.071,0.478,0.122,0.078,0.003,"f7efdb")
	for k in 16:part(-0.142+k*0.006,1.07,0.481,0.0018+(k%3)*0.001,0.044,0.003,"332a2b")
	sign3(root,"UB",Vector3(0.102,1.061,0.477),0,0.061,Color("352626"))
	finish(root)
