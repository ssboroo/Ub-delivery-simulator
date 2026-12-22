extends RefCounted
# Runs with an isolated save file. Long drives are shortened to arrival events.
const D=preload("res://story.gd")
const Nav=preload("res://nav.gd")
var failures=0

func check(ok,msg):
	if not ok:
		push_error(msg)
		failures+=1

func run(g):
	for a in D.POINTS:
		for b in D.POINTS:
			var path=Nav.path(a,b)
			for i in range(1,path.size()):
				for k in 51:
					check(Nav.valid(path[i-1].lerp(path[i],k/50.0)),"Off-road route")
	for i in 3:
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
	g.get_tree().quit(0 if failures==0 else 1)
