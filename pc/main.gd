extends Node3D

const D = preload("res://story.gd")
const Nav = preload("res://nav.gd")
const START = Vector2(5.8,64)
var save_path = "user://campaign.cfg"
const HOT = Color("ff822f")
const MINT = Color("47ffbc")
var shift = preload("res://shift.gd").new()
var city = preload("res://city.gd").new()
var sound = preload("res://audio.gd").new()
var camera = Camera3D.new()
var hud = preload("res://hud.gd").new()
var models = []
var clients=[]
var client_id=0
var client_light=OmniLight3D.new()
var beam=SpotLight3D.new()
var face=Vector3.FORWARD
var arrows = []
var beacon = Node3D.new()
var path_mat = StandardMaterial3D.new()
var mode = "home"
var previous = "home"
var selection = 0
var data = {}
var pos = START
var yaw = 0.0
var speed = 0.0
var clock = 0.0
var stage = 0
var hits = 0
var job = []
var side = false
var step_mode = "intro"
var sky = 0
var active_car = 0
var nav = []
var distance = 0.0
var collision_delay = 0.0
var timer = 0.0
var tune_time = 0.0
var notice = ""
var notice_time = 0.0
var view = 0
var low = false
var steer = 0
var reward = 0
var choice_note = ""
var testing = false
var save_ok = true

func fresh():
	return {"dispatch":shift.Book.fresh(),"chapter":0,"money":50000,"car":0,"owned":[0],"choices":[],"ending":-1,"side":0,"stars":0,"slot":{},"sound":true,"low":false}

func _ready():
	testing = "--verify" in OS.get_cmdline_user_args()
	if testing: save_path="user://qa.cfg"
	data = fresh()
	if not testing: read_save()
	add_child(city)
	city.build(shift.book)
	add_child(sound)
	sound.enabled = data.sound
	add_child(camera)
	camera.current = true
	camera.far = 920
	camera.near = 0.055
	var raw = JSON.parse_string(FileAccess.get_file_as_string("res://assets/vehicles.json"))
	for i in raw.size(): models.append(city.vehicle(raw[i],i))
	models.append(city.delivery_van())
	for i in 8: clients.append(city.customer(i))
	make_guidance()
	shift.setup(self)
	add_child(beam)
	beam.visible=false
	beam.light_color=Color("fff0cc")
	beam.spot_range=31.0
	beam.spot_angle=32.0
	beam.spot_attenuation=1.36
	beam.spot_angle_attenuation=1.69
	beam.shadow_enabled=false
	add_child(client_light)
	client_light.light_color=Color("ffdfba")
	client_light.omni_range=3.5
	client_light.light_energy=0.65
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.g = self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quality()
	home()
	if "--verify" in OS.get_cmdline_user_args(): call_deferred("verify")

func read_save():
	for f in [save_path,save_path+".bak"]:
		var cfg = ConfigFile.new()
		if cfg.load(f)!=OK: continue
		var payload = cfg.get_value("radio","state",{})
		if typeof(payload)==TYPE_DICTIONARY and payload.get("chapter",-1) in range(13) and payload.get("car",-1) in range(4):
			data.merge(payload,true)
			return

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("radio","state",data)
	save_ok = cfg.save(save_path+".new")==OK
	if save_ok:
		if FileAccess.file_exists(save_path):
			DirAccess.copy_absolute(save_path,save_path+".bak")
		save_ok = DirAccess.rename_absolute(save_path+".new",save_path)==OK
	if not save_ok: say("Ахиц хадгалагдсангүй!")

func checkpoint():
	if not side:
		data.slot = {"pos":pos,"yaw":yaw,"clock":clock,"hits":hits,"stage":stage,"step":step_mode,"reward":reward}
		save_game()

func change(next):
	mode = next
	selection = 0
	hud.buttons.clear()
	hud.queue_redraw()

func quality():
	low = data.low
	city.sun.shadow_enabled = not low
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X

func home():
	if shift.running:shift.leave()
	change("home")
	notice_time = 0
	job = []
	side = false
	pos = START
	yaw = 0
	speed = 0
	steer = 0
	sky = 0
	city.set_sky(sky)
	active_car = 0
	update_guide()
	show_car(0)

func launch():
	if data.chapter>=12:
		change("ending")
		return
	side = false
	job = D.STORY[data.chapter]
	if data.slot.is_empty():
		begin()
	else:
		var s = data.slot
		pos=s.pos
		yaw=s.yaw
		hits=s.hits
		clock=s.clock
		stage=s.stage
		step_mode=s.step
		reward=s.reward
		speed=0
		prepare()

func begin():
	stage=0
	hits=0
	speed=0
	reward=0
	step_mode = "intro"
	var last = pos
	var total = 0.0
	for point in job[2]:
		total+=Nav.length(Nav.path(last,D.POINTS[point]))
		last=D.POINTS[point]
	clock = ceil(34+total/(10.8 if job[4]==1 else 7.5))
	prepare()
	checkpoint()

func prepare():
	sky=job[3]
	active_car=data.car
	city.set_sky(sky)
	collision_delay=0.8
	update_guide()
	change(step_mode)
	show_car(0)
	sound.cue(12)

func start_extra():
	side=true
	job=[]
	pos=START
	yaw=0
	speed=0
	sky=data.side%5
	city.set_sky(sky)
	active_car=data.car
	update_guide()
	change("drive")
	say("E  •  Нэмэлт захиалга авах")

func extra(i):
	var n = (data.side+i*11)%30
	var a = (7*n)%24
	var b = (5*n+7+2*floori(n/24.0))%24
	return ["Хотын захиалга %02d"%(n+1), D.CARGO[n%10],[a,b],sky,n%3,"Диспетчер","%s орчмоос барааг авч %s руу хүргээрэй."%[D.PLACES[a],D.PLACES[b]],["Захиалга бэлэн. Хүлээн авагч руу хөдөлж болно.","Баярлалаа! Дараагийн захиалгад амжилт хүсье."]]

func stop_id():
	return job[2][stage]

func target():
	if shift.running:return shift.book.target(shift.book.current())
	return D.POINTS[stop_id()]

func arrived():
	return not job.is_empty() and pos.distance_to(target())<=6.7

func interact():
	if job.is_empty():
		change("orders")
	elif arrived():
		speed=0
		if job[4]==3 and stage==1:
			tune_time=0
			change("tune")
			sound.cue(-3)
		else: talk()
	else: say("Тэмдэг хүртэл %d м"%roundi(distance))

func tune():
	if abs(sin(tune_time*2.4))<0.25 and tune_time>0.3:
		talk()
	else:
		sound.cue(-1)
		say("Зүү ногоон зурваст ороход дахин дар")

func talk():
	step_mode="talk"
	change("talk")
	if job[4]==3 and stage==1:
		sound.cue({2:-4,5:-5,8:-2,11:-6}.get(data.chapter,-2))
	elif not side and data.chapter==4 and stage==1: sound.cue(-5)
	else: sound.cue(16)
	checkpoint()

func next_stop():
	if stage+1<job[2].size():
		stage+=1
		step_mode="drive"
		change("drive")
		update_guide()
		checkpoint()
		return
	var stars = rating()
	reward=base_pay()+100*floori(clock/5.0)
	if clock<=0: reward=int(reward*0.7)
	if job[4]==2 and hits>0: reward=int(reward*0.75)
	data.money+=reward
	data.stars+=stars
	if side:
		data.side+=1
		save_game()
	step_mode="receipt"
	change("receipt")
	checkpoint()
	sound.cue(21)

func base_pay():
	return 6000+job[4]*1300+(0 if side else 1100*data.chapter)

func rating():
	return 3 if clock<=0 or (job[4]==2 and hits>0) else 4 if hits else 5

func after_receipt():
	if side:
		job=[]
		update_guide()
		change("drive")
	elif D.DECISIONS.has(data.chapter):
		change("decision")
	elif data.chapter==11:
		change("final")
	else: advance()

func decide(i):
	data.choices.append(i)
	if i==1: data.money+=6000
	choice_note=D.DECISIONS[data.chapter][i+3]
	data.chapter+=1
	data.slot={}
	save_game()
	change("answer")

func advance():
	data.chapter+=1
	data.slot={}
	save_game()
	launch()

func trust():
	return data.choices.count(0)

func ending(i):
	if i==2 and trust()!=3: return
	data.ending=i
	data.chapter=12
	data.slot={}
	save_game()
	change("ending")
	sound.cue([-3,-4,-6][i])

func say(line):
	notice=line
	notice_time=2.1

func buy(i):
	shift.book.s=data.dispatch
	if data.dispatch.queue.size()>shift.book.capacity(i):
		say("Идэвхтэй захиалга багтахгүй байна")
		return
	for o in data.dispatch.queue:
		if o.type=="Бөөн ачаа" and i!=3:
			say("Эхлээд бөөн ачаагаа хүргэнэ үү")
			return
	if i not in data.owned:
		if data.money<D.PRICES[i]:
			say("Үлдэгдэл хүрэлцэхгүй байна")
			return
		data.money-=D.PRICES[i]
		data.owned.append(i)
	data.car=i
	active_car=i
	sound.cue(16)
	save_game()

func act(id):
	sound.cue(7)
	if shift.action(id):return
	match id:
		"home": home()
		"story": launch()
		"roam": start_extra()
		"garage":
			active_car=data.car
			change("garage")
		"settings","help":
			previous=mode
			change(id)
		"back": change(previous)
		"exit": get_tree().quit()
		"go":
			step_mode="drive"
			change("drive")
			checkpoint()
		"next": next_stop()
		"paid": after_receipt()
		"continue": change("drive")
		"map": change("map")
		"pause": change("pause")
		"restart": change("reset")
		"confirm":
			var old = data
			data=fresh()
			data.dispatch=old.dispatch
			data.money=old.money
			data.car=old.car
			data.owned=old.owned
			data.sound=old.sound
			data.low=old.low
			pos=START
			yaw=0
			launch()
		"full": fullscreen()
		"quality":
			data.low=not data.low
			quality()
			save_game()
		"audio":
			data.sound=not data.sound
			sound.enabled=data.sound
			save_game()
		"weather":
			sky=(sky+1)%5
			city.set_sky(sky)
		"retry":
			if not data.slot.is_empty() and not side: launch()
			else:
				pos=START
				yaw=0
				speed=0
				change("drive")
		"act": interact()
		"tune": tune()
		_:
			var idx = int(id.right(1))
			if id.begins_with("car"): buy(idx)
			elif id.begins_with("decision"): decide(idx)
			elif id.begins_with("ending"): ending(idx)
			elif id.begins_with("order"):
				job=extra(idx)
				begin()

func fullscreen():
	var win=get_window()
	win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and shift.running:shift.save()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode in ["drive","walk","counter"] and is_instance_valid(hud):
		change("pause")

func _input(event):
	if event is InputEventMouseMotion:
		var n = hud.hover(event.position)
		if n>=0: selection=n
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var n = hud.hover(event.position)
		if n>=0: act(hud.buttons[n][1])
	if not (event is InputEventKey and event.pressed and not event.echo): return
	var k = event.physical_keycode
	if k==KEY_F11: fullscreen()
	if shift.running and shift.key(k):return
	if k==KEY_ESCAPE:
		match mode:
			"drive": change("pause")
			"map","pause","orders": change("drive")
			"settings","help": change(previous)
			"home": pass
			_: home()
		return
	if mode=="drive":
		if k==KEY_E: interact()
		if k==KEY_M: change("map")
		if k==KEY_C: view=(view+1)%3
		return
	if mode=="map" and k==KEY_M: change("drive")
	if mode=="tune" and k==KEY_SPACE: tune()
	if hud.buttons.is_empty(): return
	if k in [KEY_DOWN,KEY_S,KEY_RIGHT,KEY_D]:
		selection=(selection+1)%hud.buttons.size()
	elif k in [KEY_UP,KEY_W,KEY_LEFT,KEY_A]:
		selection=posmod(selection-1,hud.buttons.size())
	elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_E] and selection<hud.buttons.size():
		act(hud.buttons[selection][1])

func down(a,b):
	return int(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b))

func _physics_process(dt):
	if shift.running:shift.tick(dt)
	if mode!="drive": return
	var throttle = down(KEY_W,KEY_UP)-down(KEY_S,KEY_DOWN)
	steer=down(KEY_D,KEY_RIGHT)-down(KEY_A,KEY_LEFT)
	var brake = Input.is_physical_key_pressed(KEY_SPACE)
	if not shift.running and not job.is_empty(): clock=maxf(0,clock-dt)
	if arrived(): speed=0
	else:
		var motion = Nav.drive(pos,speed,yaw,throttle,steer,brake,dt,active_car,sky==2,1800 if shift.running else 300)
		if shift.running:shift.book.s.km+=pos.distance_to(motion[0])/1000
		pos=motion[0]
		speed=motion[1]
		yaw=motion[2]
	collision_delay-=dt
	if city.move_cars(dt,pos,shift.running) and collision_delay<=0 and abs(speed)>2:
		collision_delay=2
		speed*=0.28
		hits+=1
		if shift.running:shift.crashed()
		clock=maxf(0,clock-4)
		sound.cue(-1)
		say("Мөргөлдсөн  /  −4 сек" if not job.is_empty() else "Мөргөлдсөн")
	update_guide()

func _process(dt):
	city.outer.track(pos,shift.running)
	timer+=dt
	notice_time-=dt
	if mode=="tune": tune_time+=dt
	sound.mix(mode=="drive",speed)
	show_car(dt)
	hud.queue_redraw()

func show_car(dt):
	beam.visible=sky>=2 and mode=="drive"
	if not beam.visible:city.asphalt.set_shader_parameter("headlamp",Vector4.ZERO)
	if shift.running and mode=="handover":
		shift.hand_view(dt)
		return
	shift.parcel.visible=false
	if shift.running and mode in ["walk","counter"]:
		shift.walk_view()
		return
	client_light.visible=mode=="talk"
	var menu = mode in ["home","garage","reset"] or (mode in ["settings","help"] and previous=="home")
	for i in models.size(): models[i].visible=i==active_car
	var car = models[active_car]
	if not menu:city.animate_wheels(car,speed,steer,dt)
	var p = Vector3(pos.x,0,pos.y)
	car.position=p
	car.rotation.y=-yaw
	if beam.visible:
		beam.light_energy=3.7 if sky==4 else 1.87
		beam.rotation=Vector3(-0.133,-yaw,0)
		beam.position=p+Vector3.UP*1.24+Vector3(sin(yaw),0,-cos(yaw))*[1.01,1.01,2.28,2.85][active_car]
		city.asphalt.set_shader_parameter("headlamp",Vector4(beam.position.x,beam.position.z,sin(yaw),-cos(yaw)))
	var lean = -steer*minf(abs(speed)*0.02,0.18) if active_car<2 and not menu else 0.0
	car.rotation.z=lerp(car.rotation.z,lean,minf(1,dt*8))
	var dir=Vector3(sin(yaw),0,-cos(yaw))
	if menu:
		var r = [5.25,5.25,7.9,10.5][active_car]
		var a = 0.79+sin(timer*0.24)*0.07 if mode!="garage" else timer*0.23
		camera.position=p+Vector3(sin(a)*r,1.46,cos(a)*r)
		camera.fov=42
		camera.look_at(p+Vector3.UP*1.33)
		camera.rotate_y(0.306)
	elif mode=="talk":
		var actor = clients[client_id]
		var focus = actor.position+Vector3.UP*1.29
		client_light.position=focus+face*1.5+Vector3.UP
		camera.position=focus+face*2.87+Vector3.UP*0.35+face.cross(Vector3.UP)*(0.58+0.18*sin(timer*0.73))
		camera.fov=39
		camera.look_at(focus)
		actor.rotation.y=atan2(face.x,face.z)+0.06*sin(timer*2)
	elif mode in ["intro","receipt","decision","answer","final","ending","tune"]:
		var angle = yaw+0.85+sin(timer*0.34)*0.14
		var radius = [5.3,5.3,8.0,10.5][active_car]
		camera.position=p+Vector3(-sin(angle)*radius,2.28,cos(angle)*radius)
		camera.fov=46
		camera.look_at(p+Vector3.UP*0.61)
	else:
		var r = [5.85,8.1,3.85][view]+[0,0,1.9,3.6][active_car]
		var height = [3.56,6.35,2.74][view]+[0,0,0.7,2.0][active_car]
		camera.position=p-dir*r+Vector3.UP*height
		camera.fov=61+abs(speed)*0.37
		camera.look_at(p+dir*5.5+Vector3.UP*0.87)
	beacon.visible = mode=="drive" and not job.is_empty()
	for n in arrows: n.visible=mode=="drive" and n.has_meta("show")

func make_guidance():
	add_child(beacon)
	path_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var ring=MeshInstance3D.new()
	var tor = TorusMesh.new()
	tor.inner_radius=6.45
	tor.outer_radius=6.8
	ring.mesh=tor
	ring.material_override=path_mat
	beacon.add_child(ring)
	var pin=MeshInstance3D.new()
	var marker=CylinderMesh.new()
	marker.bottom_radius=0
	marker.top_radius=1.05
	pin.mesh=marker
	pin.material_override=path_mat
	beacon.add_child(pin)
	for i in 32:
		var n=MeshInstance3D.new()
		n.mesh=city.meshes.box
		n.material_override=path_mat
		n.scale=Vector3(0.27,0.04,1.43)
		add_child(n)
		arrows.append(n)

func update_guide():
	for n in arrows: n.remove_meta("show")
	for person in clients: person.visible=false
	if job.is_empty():
		nav=[]
		return
	path_mat.albedo_color=HOT if stage==0 else MINT
	var t = target()
	if shift.running:
		shift.location(t)
	else:
		var speaker = job[7][stage].get_slice(":",0)
		client_id={"Бариста":0,"Саруул":1,"Архивч Дулмаа":2,"Дулмаа":2,"Бат":7,"Дорж":4,"Оюунаа":5,"Алтан":2,"Продюсер":6}.get(speaker,stop_id()%8)
		var person = clients[client_id]
		var diff = Vector2(Nav.snap(t.x),Nav.snap(t.y))-t
		if abs(diff.x)<abs(diff.y): face=Vector3(sign(diff.x),0,0)
		else: face=Vector3(0,0,sign(diff.y))
		person.position=Vector3(t.x,0.21,t.y)-face*4.8
		person.rotation.y=atan2(face.x,face.z)
		person.visible=true
	beacon.position=Vector3(t.x,0.11,t.y)
	beacon.get_child(1).position.y=4.5+sin(timer*3)*0.38
	nav=Nav.path(pos,t)
	distance=Nav.length(nav)
	var count=0
	var offset=8.0
	for i in range(1,nav.size()):
		var d = nav[i]-nav[i-1]
		var dir = d.normalized()
		while offset<d.length() and count<32:
			var point = nav[i-1]+dir*offset
			if point.distance_to(t)>6:
				for s in [-1,1]:
					var n = arrows[count]
					var mid = point+dir.orthogonal()*0.48*s
					n.position=Vector3(mid.x,0.09,mid.y)
					n.rotation.y=atan2(-dir.x,-dir.y)-s*0.78
					n.set_meta("show",true)
					count+=1
			offset+=7
		offset-=d.length()

func verify():
	preload("res://verify.gd").new().run(self)
