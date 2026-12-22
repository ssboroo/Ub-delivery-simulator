extends RefCounted

static func snap(v):
	return snappedf(v,100.0)

static func valid(p,edge=300):
	return max(abs(p.x),abs(p.y))<=edge+8 and min(abs(snap(p.x)-p.x),abs(snap(p.y)-p.y))<=8

static func path(a,b):
	var ax = snap(a.x)
	var az = snap(a.y)
	var bx = snap(b.x)
	var bz = snap(b.y)
	var av = abs(ax-a.x)<abs(az-a.y)
	var bv = abs(bx-b.x)<abs(bz-b.y)
	var out = [a]
	if av!=bv:
		out.append(Vector2(ax,bz) if av else Vector2(bx,az))
	elif av and ax!=bx:
		var k = az if abs(az-a.y)+abs(az-b.y)<=abs(bz-a.y)+abs(bz-b.y) else bz
		out.append_array([Vector2(ax,k),Vector2(bx,k)])
	elif not av and az!=bz:
		var k = ax if abs(ax-a.x)+abs(ax-b.x)<=abs(bx-a.x)+abs(bx-b.x) else bx
		out.append_array([Vector2(k,az),Vector2(k,bz)])
	out.append(b)
	return out

static func length(route):
	var d = 0.0
	for i in range(1,route.size()):
		d+=route[i-1].distance_to(route[i])
	return d

static func drive(pos,speed,yaw,throttle,steer,braking,dt,vehicle,wet,edge=300):
	var traction = 0.8 if wet else 1.0
	var accel = [7,10,12,8.6][vehicle]
	var top = [16,24,30,25][vehicle]
	if braking or throttle==0 or speed*throttle<0:
		var decel = 20 if braking else 15 if throttle!=0 else 3.4
		speed = move_toward(speed,0,decel*traction*dt)
	else:
		speed = clampf(speed+throttle*accel*dt,-6,top)
	yaw+=steer*[2.15,2.42,1.93,1.68][vehicle]*dt*sign(speed)*traction*clampf(abs(speed)/1.8,0,1)/(1+abs(speed)*0.023)
	var next = pos+Vector2(sin(yaw),-cos(yaw))*speed*dt
	if valid(next,edge):
		pos=next
	else:
		if valid(Vector2(next.x,pos.y),edge): pos.x=next.x
		if valid(Vector2(pos.x,next.y),edge): pos.y=next.y
		speed*=pow(0.94,dt*60)
	return [pos,speed,yaw]
