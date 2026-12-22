extends RefCounted
const Book=preload("res://dispatch.gd")
const Nav=preload("res://nav.gd")
var book=Book.new()
var g
var running=false
var meet=Node3D.new()
var guests=[]
var signs=[]
var entrance=Node3D.new()
var plaque
var foot=Vector2.ZERO
var last_save=0.0
var focus_index=-1
var cooldown=0.0
var last_site=""
var sky_tick=-1
var parcel=Node3D.new()
var ticket
var hand_time=0.0
var hand_from=Vector3.ZERO
var hand_to=Vector3.ZERO

func setup(main):
	g=main
	g.add_child(meet)
	g.add_child(parcel)
	parcel.visible=false
	g.city.part(0,0,0,0.52,0.32,0.37,"c18b58")
	g.city.part(0,0.142,0,0.54,0.042,0.389,"ecad6d")
	g.city.part(0,0,0,0.13,0.332,0.397,"ffeeab")
	g.city.part(0,0.165,0,0.38,0.012,0.19,"faf0e1")
	g.city.finish(parcel)
	ticket=g.city.sign3(parcel,"UB",Vector3(0,0.174,0),0,0.062,Color("323344"))
	ticket.rotation.x=-PI/2
	meet.add_child(entrance)
	var city=g.city
	city.part(0,1.94,-2.8,9.1,3.87,1.1,"456782")
	city.part(0,1.59,-2.18,2.5,3.18,0.18,"172d43")
	city.part(0,3.82,-2.18,9.4,1.02,0.44,"193451")
	city.part(0,3.2,-1.82,9.4,0.13,1.16,"b5c4d9")
	for i in [-3.04,3.04]:
		city.part(i,1.8,-2.17,2,1.52,0.1,"f6d4a1","box",1)
		city.part(i,1.8,-2.08,0.1,1.52,0.1,"21324a")
	city.finish(entrance)
	plaque=city.sign3(entrance,"",Vector3(0,3.81,-1.94),0,0.48)
	for i in 3:
		var actor=Node3D.new()
		meet.add_child(actor)
		actor.position=Vector3(2.55*(i-1),0,0)
		guests.append(actor)
		var label=city.sign3(actor,"",Vector3(0,2.4,0),0,0.215)
		label.outline_size=18
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		signs.append(label)
	meet.visible=false

func start():
	book.s=g.data.dispatch
	running=true
	g.side=false
	g.pos=book.s.pos
	g.yaw=book.s.yaw
	g.speed=0
	g.active_car=g.data.car
	g.collision_delay=1
	sky_tick=-1
	weather()
	select_current()
	if book.s.queue.is_empty(): open_board()
	else: g.change("drive")

func save():
	if not running:return
	book.s.pos=g.pos
	book.s.yaw=g.yaw
	g.data.dispatch=book.s
	g.save_game()
	last_save=0

func leave():
	save()
	meet.visible=false
	parcel.visible=false
	running=false
	g.city.outer.track(g.START,false)
	last_site=""

func open_board():
	g.speed=0
	book.fill_board(g.pos,g.active_car)
	g.change("board")

func select_current():
	var o=book.current()
	g.job=[] if o.is_empty() else ["",o.item,[0,0],g.sky,0,"","",["",""]]
	g.stage=1 if not o.is_empty() and o.picked else 0
	g.clock=o.left if not o.is_empty() else 0.0
	last_site=""
	g.update_guide()
	if o.is_empty():meet.visible=false

func location(t):
	var o=book.current()
	var id=str(o.code)+":"+str(o.picked)
	if last_site==id:return
	last_site=id
	meet.visible=true
	var f=Book.normal(t)
	g.face=Vector3(f.x,0,f.y)
	meet.position=Vector3(t.x,0.21,t.y)-g.face*5.7
	meet.rotation.y=atan2(f.x,f.y)
	entrance.visible=o.picked
	plaque.text=book.homes[o.dest].address.to_upper()
	for i in 3:
		var root=guests[i]
		root.visible=o.picked or i==1
		for old in root.get_children():
			if old!=signs[i]: old.queue_free()
		var n=posmod(o.person+(i-o.owner)*7,Book.NAMES.size())
		var skin=n%8 if o.picked else book.stores[o.store].kind%8
		var npc=g.clients[skin].duplicate()
		root.add_child(npc)
		npc.position=Vector3.ZERO
		npc.rotation=Vector3.ZERO
		npc.visible=true
		npc.get_node("Package").visible=not o.picked
		signs[i].visible=true
		signs[i].text=(Book.NAMES[n]+"  •  "+str(o.code if o.owner==i else 1000+(o.code+257*i+41)%9000)) if o.picked else "Захиалга авах"
		signs[i].modulate=Color("fff4ce")

func walk():
	if not g.arrived():return
	g.speed=0
	foot=Vector2(0,3.95)
	focus_index=-1
	g.change("walk")
	walk_view()

func walk_view():
	var at=meet.to_global(Vector3(foot.x,1.57,foot.y))
	var dir=meet.global_transform.basis.z
	g.camera.position=at
	parcel.visible=book.current().picked
	if parcel.visible:
		parcel.rotation.y=meet.rotation.y
		parcel.position=at-dir*0.78-Vector3.UP*0.63
		ticket.text="UB  •  "+str(book.current().code)
	g.camera.fov=77
	g.camera.look_at(at-dir*4+Vector3.UP*0.26)
	g.client_light.visible=true
	g.client_light.position=at+Vector3.UP*0.55
	for model in g.models:model.visible=false
	g.beacon.visible=false
	for n in g.arrows:n.visible=false

func weather():
	var period=floori(book.s.time/225.0)
	if period==sky_tick:return
	sky_tick=period
	g.sky=[0,1,2,3,4,0,2,1,3,4][period%10]
	g.city.set_sky(g.sky)

func cycle():
	if book.s.queue.size()<2:
		open_board()
		return
	book.s.choice=(book.s.choice+1)%book.s.queue.size()
	select_current()
	save()
	g.say("Идэвхтэй захиалга  №%d"%book.current().code)

func hand_view(dt):
	hand_time+=dt
	var t=clampf(hand_time/0.75,0,1)
	parcel.position=hand_from.lerp(hand_to,smoothstep(0.0,1.0,t))+Vector3.UP*0.18*sin(PI*t)
	g.camera.look_at(hand_to+Vector3.UP*0.39)
	if hand_time>=1.35:
		parcel.visible=false
		select_current()
		g.change("summary")

func tick(dt):
	if g.mode not in ["drive","walk","counter"]:return
	last_save+=dt
	book.s.time+=dt
	cooldown-=dt
	weather()
	for o in book.s.queue:o.left-=dt
	for i in book.s.queue.size():
		if book.s.queue[i].left<=0:
			complete(i,false,"Хугацаа дууссан")
			return
	if last_save>=5:save()
	if g.mode=="drive":
		if not book.s.queue.is_empty():g.clock=book.current().left
	elif g.mode=="walk":
		var movement=Vector2(g.down(KEY_D,KEY_RIGHT)-g.down(KEY_A,KEY_LEFT),g.down(KEY_S,KEY_DOWN)-g.down(KEY_W,KEY_UP))
		foot=(foot+movement.normalized()*dt*3.65).clamp(Vector2(-3.5,1.18),Vector2(3.5,4.12))
		focus_index=-1
		for i in 3:
			var delta=abs(foot.x-2.55*(i-1))
			if guests[i].visible and delta<1.12 and foot.y<2.45:focus_index=i
			signs[i].modulate=g.MINT if i==focus_index else Color("fff4ce")

func crashed():
	for o in book.s.queue:
		o.left-=4.0
		if o.picked:o.hits+=1

func wrong():
	if cooldown>0:return
	var o=book.current()
	o.wrong+=1
	o.left-=8.0
	cooldown=0.6
	g.sound.cue(-1)
	g.say("Зөрүүтэй байна  •  −8 сек")
	if o.left<=0:complete(book.s.choice,false,"Хугацаа дууссан")

func exchange():
	if focus_index<0:
		g.say("W A S D  •  Хүн рүү ойртоорой")
		return
	var o=book.current()
	if not o.picked:g.change("counter")
	elif focus_index!=o.owner:wrong()
	else:complete(book.s.choice,true)

func collect(idx):
	var o=book.current()
	if idx!=o.slot:
		wrong()
		return
	o.picked=true
	g.sound.cue(16)
	select_current()
	g.change("drive")
	save()
	g.say("Ачаа авлаа  •  "+Book.NAMES[o.person]+" руу явна уу")

func complete(i,success,why=""):
	var hand=success and g.mode=="walk"
	if hand:
		for sign_label in signs:sign_label.visible=false
		hand_time=0
		hand_from=parcel.position
		hand_to=guests[focus_index].to_global(Vector3(0,1.02,0.38))
		parcel.visible=true
	g.data.money+=book.finish(i,success,why)
	g.speed=0
	g.notice_time=0
	if not hand:select_current()
	save()
	g.change("handover" if hand else "summary")
	g.sound.cue(21 if success else -1)

func key(k):
	match g.mode:
		"handover":return true
		"drive":
			if k==KEY_Q:open_board()
			elif k==KEY_TAB:cycle()
			elif k==KEY_E:
				if g.job.is_empty():open_board()
				elif g.arrived():walk()
				else:g.say("Зогсоол хүртэл %d м"%roundi(g.distance))
			else:return false
			return true
		"walk":
			if k==KEY_E:exchange()
			if k in [KEY_F,KEY_ESCAPE]:g.change("drive")
			return true
		"counter":
			if k==KEY_ESCAPE:g.change("walk");return true
		"board","summary","desk":
			if k==KEY_ESCAPE or (k==KEY_Q and g.mode=="board"):
				g.change("drive")
				return true
		"cancel":
			if k==KEY_ESCAPE:open_board();return true
	return false

func action(id):
	match id:
		"sim":start()
		"board":open_board()
		"walk":walk()
		"exchange":exchange()
		"desk":g.change("desk")
		"cancel":g.change("cancel")
		"drop":complete(book.s.choice,false,"Захиалга цуцалсан")
		"switch":cycle()
		_:
			var idx=int(id.right(1))
			if id.begins_with("offer"):
				if book.accept(idx,g.active_car):
					g.change("drive")
					select_current()
					save()
				else:g.say("Хайрцаг дүүрсэн байна")
			elif id.begins_with("bag"):collect(idx)
			elif id.begins_with("equip"):
				g.say(book.charge(g.data,idx))
				save()
			elif id.begins_with("track"):
				book.s.choice=idx
				select_current()
				g.change("drive")
				save()
			else:return false
	return true
