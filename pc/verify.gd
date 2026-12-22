extends RefCounted
# Runs with an isolated save file. Long drives are shortened to arrival events.
const D=preload("res://story.gd")
const Nav=preload("res://nav.gd")
var failures=0

func check(ok,msg):
	if not ok:
		push_error(msg)
		failures+=1

func visuals(g):
	for i in g.models.size():
		var body=g.models[i]
		var count=0
		g.city.animate_wheels(body,9.0,1,0.025)
		for axle in body.get_children():
			if not axle.has_node("Wheel"):continue
			var wheel=axle.get_node("Wheel")
			check(wheel.rotation.x<0.0,"Wheel failed to spin")
			check((axle.rotation.y<0.0)==(axle.position.z<0.0),"Unexpected steering axle")
			count+=1
		check(count==(2 if i<2 else 4),"Incorrect wheel count")
	for actor in g.clients:
		for piece in ["Face","Package","LeftArm","RightArm"]:
			check(actor.has_node(piece),"Actor missing "+piece)
	for i in 5:
		g.sky=i
		g.city.set_sky(i)
		g.mode="drive"
		g.show_car(0.0)
		check(g.beam.visible==(i>=2),"Incorrect headlight state")
		check(g.city.asphalt.get_shader_parameter("rain")==float(i==2),"Incorrect road material")
	g.home()
	print("Model QA: wheels, steering, characters, headlights and wet road. Failures: ",failures)

func run(g):
	visuals(g)
	for a in D.POINTS:
		for b in D.POINTS:
			var path=Nav.path(a,b)
			for i in range(1,path.size()):
				for k in 51:
					check(Nav.valid(path[i-1].lerp(path[i],k/50.0)),"Off-road route")
	for i in 4:
		var p=g.START
		var speed=0.0
		for n in 2:
			var end = D.POINTS[[0,18][n]]
			for k in 900:
				if p.distance_to(end)<=6.7: break
				var tick=Nav.drive(p,speed,0,1,0,false,1.0/60,i,false)
				p=tick[0]
				speed=tick[1]
			check(p.distance_to(end)<=6.7,"Missed first delivery")
			speed=0.0
	for end in 3:
		g.data=g.fresh()
		g.home()
		g.launch()
		for n in 12:
			check(g.mode=="intro" and g.data.chapter==n,"Invalid brief %d"%n)
			g.act("go")
			for point in g.job[2]:
				check(g.mode=="drive" and g.stop_id()==point,"Unexpected stage")
				g.pos=D.POINTS[point]
				g._physics_process(1.0/60)
				g.interact()
				if g.mode=="tune":
					g.tune_time=0.65
					g.tune()
					check(g.mode=="tune","Radio lock outside band")
					g.tune_time=PI/2.4
					g.tune()
				check(g.mode=="talk","Dialogue skipped")
				g.act("next")
			check(g.mode=="receipt","Payment missing")
			var balance=g.data.money
			g.home()
			g.data=g.fresh()
			g.read_save()
			g.launch()
			check(g.data.money==balance and g.mode=="receipt","Receipt replay")
			g.act("paid")
			if g.mode=="decision":
				g.decide(0 if end==2 else 1)
				g.launch()
		check(g.mode=="final","No final choice")
		if end<2:
			g.ending(2)
			check(g.mode=="final","Secret ending should be locked")
		g.ending(end)
		check(g.mode=="ending" and g.data.ending==end,"Ending missing")
	g.start_extra()
	for n in 30:
		g.act("order0")
		g.act("go")
		for point in g.job[2]:
			g.pos=D.POINTS[point]
			g.interact()
			g.act("next")
		g.act("paid")
		check(g.job.is_empty() and g.data.side==n+1,"Broken side job")
	g.buy(1)
	g.buy(2)
	var paid=g.data.money
	g.buy(1)
	check(g.data.money==paid and g.data.owned.size()==3,"Garage double charge")
	print("Campaign QA: 36 story runs, 3 endings, 30 side jobs, 576 routes, saves and garage. Failures: ",failures)
	verify_shift(g)
	g.get_tree().quit(0 if failures==0 else 1)

func verify_shift(g):
	g.home()
	g.data=g.fresh()
	g.act("sim")
	var sim=g.shift
	var b=sim.book
	check(g.mode=="board" and b.offers.size()==6,"No offers")
	check(b.stores.size()==81 and b.homes.size()==324,"Site count")
	var coords={}
	for point in b.stores+b.homes:
		check(not coords.has(point.p) and Nav.valid(point.p,1800),"Address conflict")
		coords[point.p]=true
		check(b.zone(point.p)==point.area,"Zone mismatch")
	for shop in b.stores:
		for dest in b.homes:
			var route=Nav.path(shop.p,dest.p)
			for j in range(1,route.size()):
				var src=route[j-1]
				var end=route[j]
				# Each segment must fit in a single road corridor.
				var x=Nav.snap(src.x)
				var z=Nav.snap(src.y)
				check((abs(src.x-x)<=8 and abs(end.x-x)<=8) or (abs(src.y-z)<=8 and abs(end.y-z)<=8),"Off-road delivery")
	g.act("offer0")
	check(g.mode=="drive" and b.current().m==202,"First pickup")
	var start_money=g.data.money
	for leg in 2:
		# Drive the entire starter route in the real simulation, including traffic.
		var w=InputEventKey.new()
		w.physical_keycode=KEY_W
		w.pressed=true
		Input.parse_input_event(w.duplicate())
		Input.flush_buffered_events()
		for i in 1600:
			g._physics_process(1.0/60)
			if g.arrived():break
		w.pressed=false
		Input.parse_input_event(w.duplicate())
		Input.flush_buffered_events()
		check(g.arrived(),"Could not reach starter stop")
		sim.key(KEY_E)
		check(g.mode=="walk","Walking not started")
		sim.foot=Vector2(0,2.1)
		sim.tick(0.05)
		sim.walk_view()
		if leg==0:
			sim.key(KEY_E)
			check(g.mode=="counter","No counter")
			var before=b.current().left
			g.act("bag"+str((b.current().slot+1)%3))
			check(not b.current().picked and b.current().left==before-8,"Invalid package was accepted")
			g.act("bag"+str(b.current().slot))
			check(b.current().picked and g.mode=="drive","Pickup failed")
			g.home()
			g.data=g.fresh()
			g.read_save()
			g.act("sim")
			check(b.current().picked and b.current().left==before-8,"Pickup not saved")
		else:
			var correct=b.current().owner
			sim.foot.x=((correct+1)%3-1)*2.55
			sim.tick(0.04)
			sim.exchange()
			check(g.data.money==start_money and b.current().wrong==2,"Wrong recipient paid")
			sim.foot.x=(correct-1)*2.55
			sim.tick(0.04)
			sim.walk_view()
			sim.exchange()
			check(g.mode=="handover" and g.data.money>start_money,"No handover")
			sim.hand_view(1.6)
			check(g.mode=="summary" and b.s.success==1,"No receipt")
	var balance=g.data.money
	g.home()
	g.data=g.fresh()
	g.read_save()
	g.act("sim")
	check(b.s.queue.is_empty() and g.data.money==balance,"Duplicate receipt on restart")
	g.act("equip0")
	check(b.capacity(0)==2 and g.data.money==balance-18000,"Upgrade not applied")
	g.act("board")
	g.act("offer1")
	g.act("board")
	g.act("offer3")
	var active=b.current().code
	sim.cycle()
	check(active!=b.current().code,"Could not switch order")
	var a=b.s.queue[0]
	var c=b.s.queue[1]
	var first=a.left
	var second=c.left
	sim.tick(2)
	check(a.left==first-2 and c.left==second-2,"Clocks were not concurrent")
	g.change("pause")
	sim.tick(3)
	check(a.left==first-2,"Clock ran while paused")
	g.change("drive")
	a.left=0.1
	sim.tick(1)
	check(b.s.failed==1 and b.s.queue.size()==1 and b.current().code==active and g.data.money==balance-18000,"Timeout fee or queue error")
	g.act("drop")
	g.data.money=500000
	for i in [1,2,3,4,4,4]:b.charge(g.data,i)
	check(b.s.up==[1,1,1,1,3],"Business upgrades")
	for i in 9:
		var order=b.get_order(g.pos,9*i,36*i,100+i)
		b.s.queue.append(order)
		b.finish(0,true)
	check(b.s.shift==2 and b.s.zones.size()==9 and b.report.bonus>=30000 and b.report.staff==2700,"District or shift rewards")
	for i in 9:
		sim.book.fill_board(b.stores[i*9].p)
		check(b.offers.size()==6,"Empty board")
	g.buy(3)
	g.active_car=3
	sim.open_board()
	g.act("offer5")
	check(b.current().type=="Бөөн ачаа" and b.capacity(3)==4,"Van contract")
	g.buy(0)
	check(g.data.car==3,"Bulk vehicle check")
	print("Delivery QA: 26,244 routes, timed starter, matching, persistence, stacked jobs, late expiry and bonuses. Failures: ",failures)
