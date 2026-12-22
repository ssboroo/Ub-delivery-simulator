extends Control

const B=preload("res://dispatch.gd")
const D=preload("res://story.gd")
const FACE=preload("res://assets/Body.ttf")
const DISPLAY=preload("res://assets/Title.ttf")
const ICON=preload("res://assets/icon.svg")
const HOT=Color("ff833a")
const GOLD=Color("ffbf62")
const MINT=Color("62f7c5")
const DARK=Color("0a1425")
const INK=Color("0d192cf5")
const SOFT=Color("bfcfe2")
const EDGE=Color("304059")
const WHITE=Color("f7fcff")
var g
var buttons=[]
var fills={}
var shade=GradientTexture2D.new()

func _ready():
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color("061123e8"),Color("08142ddb"),Color("0c162f00")])
	grad.offsets=PackedFloat32Array([0.0,0.29,0.75])
	shade.gradient=grad
	shade.fill_to=Vector2(1,0)

func hover(pt):
	for i in buttons.size():
		if buttons[i][0].has_point(pt): return i
	return -1

func money(v):
	var s=str(int(v))
	var result=""
	while s.length()>3:
		result=" "+s.right(3)+result
		s=s.left(s.length()-3)
	return s+result+" ₮"

func text(s,x,y,sz=18,color=WHITE,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT,f=FACE):
	draw_string(f,Vector2(x,y),str(s),align,w,sz,color)

func paragraph(s,x,y,w,sz=20,color=WHITE):
	draw_multiline_string(FACE,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,sz,-1,color)

func panel(x,y,w,h,col=INK,r=14,border=false):
	var key=str(col)+":"+str(r)+str(border)
	if not fills.has(key):
		var box=StyleBoxFlat.new()
		box.bg_color=col
		box.set_corner_radius_all(r)
		if border:
			box.set_border_width_all(1)
			box.border_color=EDGE
		fills[key]=box
	draw_style_box(fills[key],Rect2(x,y,w,h))

func button(id,label,x,y,w,h=50,info="",sz=17):
	var selected=buttons.size()==g.selection
	var hot=HOT if selected else Color("182841")
	panel(x,y,w,h,hot,11,not selected)
	if selected:
		draw_colored_polygon(PackedVector2Array([Vector2(x+16,y+h/2-6),Vector2(x+16,y+h/2+6),Vector2(x+25,y+h/2)]),DARK)
	text(label,x+36,y+h/2+sz*0.34,sz,DARK if selected else WHITE,w-42)
	if info!="":
		text(info,x,y+h/2+5,14,DARK if selected else GOLD,w-18,HORIZONTAL_ALIGNMENT_RIGHT)
	buttons.append([Rect2(x,y,w,h),id])

func title(label,sub="UB  /  DELIVERY"):
	panel(302,56,676,608,INK,23,true)
	text(sub,344,109,14,HOT)
	text(label,344,153,32)
	draw_line(Vector2(344,177),Vector2(932,177),EDGE,1.2)

func chip(x,y,w,s,color=WHITE):
	panel(x,y,w,43,INK,10)
	text(s,x,y+28,16,color,w,HORIZONTAL_ALIGNMENT_CENTER)

func _draw():
	if not g:return
	buttons.clear()
	if g.shift.running and g.mode not in ["settings","help"]:
		sim_screen()
	elif g.mode=="drive":
		if g.sky==2: rain()
		driving()
	elif g.mode in ["home","garage"]:
		draw_texture_rect(shade,Rect2(0,0,1280,720),false)
		menu()
	elif g.mode in ["intro","talk","receipt","answer","ending","decision","final","tune"]:
		cinema()
	else:
		draw_rect(Rect2(0,0,1280,720),Color("040e2099"))
		dialogs()
	if g.notice_time>0:
		chip(420,113,440,g.notice,GOLD)

func menu():
	draw_texture_rect(ICON,Rect2(65,42,34,34),false)
	text("УЛААНБААТАР     /     МОНГОЛ",115,65,15)
	chip(1048,39,173,money(g.data.money),GOLD)
	if g.mode=="garage":
		text("Гараж",67,191,54)
		text("Хүргэлтээр олсон мөнгөөрөө унаа аваарай.",70,229,16,SOFT)
		for i in 4:
			var s = "%d км/ц"%[58,86,108,90][i]
			var price = "Сонгосон" if i==g.data.car else "Унах" if i in g.data.owned else money(D.PRICES[i])
			button("car"+str(i),D.RIDES[i]+"  •  "+s,70,253+65*i,475,56,price)
		text("Фургоноор бөөн ачааны захиалга нээгдэнэ.",72,544,16,GOLD)
		button("home","Үндсэн цэс",70,573,475)
		return
	draw_set_transform(Vector2(78,128),0,Vector2.ONE)
	text("UB",147,87,105,WHITE,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
	for i in 3:
		draw_rect(Rect2(25-11*i,22+22*i,104+10*i,13),WHITE)
	text("DELIVERY",-7,157,68,HOT,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(75,318),Vector2(124,318),HOT,3)
	text("S I M U L A T O R",142,325,20)
	draw_line(Vector2(352,318),Vector2(484,318),HOT,3)
	var ch=g.data.chapter

	var s=g.data.dispatch
	button("sim","Хүргэлт эхлүүлэх" if s.queue.is_empty() else "Хүргэлтээ үргэлжлүүлэх",72,350,400,63,"Ээлж %d"%s.shift,18)
	button("story","Хотын дуу",72,424,194,54,("%02d/12"%min(12,ch+1)),15)
	button("roam","Чөлөөт аялал",278,424,194,54,"",15)
	button("garage","Гараж",72,491,400,49,D.RIDES[g.data.car])
	button("settings","Тохиргоо",72,550,194,46,"",16)
	button("help","Заавар",278,550,194,46,"",16)
	if ch>0 or not g.data.slot.is_empty():
		button("restart","Шинээр",72,606,194,42,"",15)
		button("exit","Гарах",278,606,194,42,"",15)
	else: button("exit","Гарах",72,606,400,42,"",15)
	text("Сум  /  Enter     •     F11  Бүтэн дэлгэц",74,691,14,SOFT)
	text("UB  /  SIM  2.0",998,677,18,WHITE,208,HORIZONTAL_ALIGNMENT_RIGHT,DISPLAY)
	for i in 27:
		var h=4+abs(sin(g.timer*2+i*0.76))*13
		draw_rect(Rect2(1046+6*i,648-h,3,h),HOT)

func dialogs():
	match g.mode:
		"pause":
			title("Түр зогссон")
			button("continue","Үргэлжлүүлэх",345,204,590)
			button("map","Газрын зураг",345,265,590)
			button("settings","Тохиргоо",345,326,590)
			button("help","Удирдлага",345,387,590)
			button("retry","Сүүлийн цэгээс эхлэх" if not g.side else "Төв рүү буцах",345,448,590)
			button("home","Үндсэн цэс",345,509,590)
			text("Чөлөөт аяллын захиалга цуцлагдана." if g.side else "Сүүлд хүрсэн цэгээс үргэлжилнэ.",348,602,16,SOFT)
		"settings":
			title("Тохиргоо")
			button("full","Бүтэн дэлгэц",345,212,590,54,"F11")
			button("quality","График ба сүүдэр",345,282,590,54,"Хөнгөн" if g.low else "Өндөр")
			button("audio","Хөгжим ба дуу",345,352,590,54,"Асаалттай" if g.sound.enabled else "Унтраалттай")
			if g.side: button("weather","Орчин",345,422,590,54,D.SKY[g.sky])
			button("back","Буцах",345,548,590)
		"help":
			title("Удирдлага")
			var rows=[["W S  /  Сум","Хурдасгах ба ухрах"],["A D  /  Сум","Жолоодох"],["Space","Тоормос  /  Долгион барих"],["E  /  Enter","Авах, өгөх, сонгох"],["M  /  C","Газрын зураг  /  Камер солих"],["Esc","Түр зогсох эсвэл цэс рүү буцах"]]
			for i in rows.size():
				text(rows[i][0],350,221+39*i,17,HOT)
				text(rows[i][1],523,221+39*i,17)
			paragraph("Q • Захиалга ба бизнес. Tab • Чиглэл солих. E дарж буугаад WASD-аар лангуу эсвэл хүлээн авагч руу алх. Нэр, дугаарыг тааруулж E дар. F дарвал унаандаа буцна. Хоцорсон хүргэлт цуцлагдана.",347,470,578,16,SOFT)
			button("back","Буцах",345,570,590)
		"reset":
			title("Шинээр эхлэх үү?")
			paragraph("«Хотын дуу» түүхийн явц, сонголтыг шинээр эхлүүлнэ. Хүргэлтийн ахиц, мөнгө, унаа хэвээр үлдэнэ.",348,259,556,21)
			button("home","Одоогийн түүхээ хадгалах",345,432,590)
			button("confirm","Түүхийг шинээр эхлэх",345,504,590)
		"orders":
			title("Захиалга сонгох","ЧӨЛӨӨТ АЯЛАЛ   /   "+money(g.data.money))
			for i in 3:
				var job=g.extra(i)
				button("order"+str(i),job[1],344,202+109*i,590,55,money(6000+job[4]*1300))
				text(D.PLACES[job[2][0]]+"  —  "+D.PLACES[job[2][1]],351,284+109*i,15,SOFT)
			button("continue","Чөлөөтэй аялах",344,562,590)
		"map":
			panel(35,27,1210,666,INK,20)
			text("Хотын зураг",75,109,32)
			text(D.SKY[g.sky]+"    /    "+D.RIDES[g.active_car],76,154,17,HOT)
			if not g.job.is_empty():
				text(g.job[1],74,231,23,WHITE,426)
				for i in g.job[2].size():
					var col=MINT if i==g.stage else SOFT
					text(str(i+1)+"   "+D.PLACES[g.job[2][i]],77,290+i*50,19,col)
				text("Үлдсэн зам    %d м"%g.distance,75,481,18,GOLD)
			else: text("Чөлөөт аялал",75,240,23)
			button("continue","Буцах",73,587,392)
			mapbox(Vector2(861,359),630,true)

func cinema():
	draw_rect(Rect2(0,0,1280,43),DARK)
	draw_rect(Rect2(0,683,1280,37),DARK)
	var ch=g.data.chapter
	var job=g.job
	var tag="ЧӨЛӨӨТ АЯЛАЛ" if g.side else D.ACTS[mini(2,ch/4)].to_upper()
	text(tag,53,28,15,HOT)
	text("UB DELIVERY    /    88.3 FM",863,28,14,SOFT,360,HORIZONTAL_ALIGNMENT_RIGHT)
	if g.mode=="ending":
		draw_rect(Rect2(0,43,1280,640),Color("071427c4"))
		var e=D.ENDINGS[g.data.ending]
		text("ТӨГСГӨЛ    0%d  /  03   •   12 ХҮРГЭЛТ"%(g.data.ending+1),172,158,16,HOT)
		text(e[0],169,225,46)
		paragraph(e[1],172,294,928,23)
		text("ХОТЫН ДУУ    /    Тэмүүлэн, Саруул, Бат, Дулмаа, Дорж, Оюунаа, Алтан",172,491,15,GOLD)
		button("roam","Чөлөөт аялал",172,545,370,54)
		button("home","Үндсэн цэс",557,545,370,54)
		return
	var y=389
	if g.mode in ["decision","final"]: y=292
	panel(94,y,1092,661-y,INK,20,true)
	if g.mode=="decision":
		var q=D.DECISIONS[ch]
		text("СОНГОЛТ   /   ТАНД ИТГЭСЭН ХҮН   %d"%g.trust(),137,348,15,HOT)
		text(q[0],134,406,34)
		for i in 2: button("decision"+str(i),q[i+1],136,457+72*i,1005,58)
		return
	if g.mode=="final":
		text("ЭФИР   /   ИТГЭЛ   %d   /   3"%g.trust(),136,335,15,HOT)
		text("Хотод юу сонсгох вэ?",135,386,34)
		button("ending0","Өөрийнхөө үгээр захиа уншъя",136,416,1004,55)
		button("ending1","Ээжийнхээ бэлэн нэвтрүүлгийг тавья",136,483,1004,55)
		if g.trust()==3: button("ending2","Бүх хүнийг шууд эфирт урья",136,550,1004,55)
		else: text("Хамтын эфирт гурван хүний итгэл хэрэгтэй.",148,588,18,SOFT)
		return
	if g.mode=="tune":
		text("88.3  /  FM",137,443,27,GOLD)
		text("Зүүг ногоон зурваст ороход Space дар.",137,484,21)
		panel(138,519,1000,10,EDGE,4)
		panel(513,519,250,10,MINT,4)
		panel(634+500*sin(g.tune_time*2.4),503,8,42,WHITE,4)
		button("tune","Долгион барих",810,572,330,55,"Space")
		return
	if g.mode=="receipt":
		text("ХҮРГЭЛТ ДУУСЛАА",136,445,17,MINT)
		text("+ "+money(g.reward),136,517,46)
		text("Үнэлгээ   %d / 5     •     Үлдэгдэл   %s"%[g.rating(),money(g.data.money)],138,574,18,GOLD)
		text("Хугацаа хэтэрсэн" if g.clock<=0 else "Үлдсэн хугацаа   "+clock(),138,612,16,SOFT)
		button("paid","Үргэлжлүүлэх",824,566,317,54,"Enter")
		return
	var line=""
	var label=""
	var id=""
	if g.mode=="intro":
		text("№ %02d     /     "%(ch+1)+job[0] if not g.side else job[0],135,449,28)
		line=job[5]+": "+job[6]
		label="Замд гарах"
		id="go"
		text(D.TYPES[job[4]]+"   •   "+D.SKY[g.sky]+"   •   "+money(g.base_pay()),136,609,17,GOLD)
	elif g.mode=="talk":
		text(D.PLACES[g.stop_id()],134,449,27)
		line=job[7][g.stage]
		label="Үргэлжлүүлэх"
		id="next"
		text(job[1]+"   /   "+str(g.stage+1)+"  •  "+str(job[2].size()),136,609,17,GOLD)
	else:
		text("Шийдвэр",134,449,28,HOT)
		line=g.choice_note
		label="Дараагийн хэсэг"
		id="story"
	paragraph(line,136,498,989,20)
	button(id,label,814,571,327,54,"Enter")

func clock():
	return "%02d:%02d"%[int(g.clock/60),int(g.clock)%60]

func rain():
	for i in 235:
		var v=Vector2(fposmod(131*i-g.timer*157,1290),fposmod(i*83+g.timer*875,740))
		draw_line(v,v+Vector2(-3,18),Color("d3edf97e"),1.15)

func driving():
	var job=g.job
	if job.is_empty():
		button("act","Захиалга авах",30,27,307,55,"E")
	else:
		panel(28,25,380,131)
		var color=HOT if g.stage==0 else MINT
		text("АЧАА АВАХ" if g.stage==0 else "ХҮРГЭХ   %d / %d"%[g.stage,job[2].size()-1],50,58,15,color)
		text(clock(),279,59,18,GOLD,103,HORIZONTAL_ALIGNMENT_RIGHT)
		text(D.PLACES[g.stop_id()],49,97,22,WHITE,344)
		text(job[1],50,129,15,SOFT)
		text("%d м"%roundi(g.distance),272,130,16,color,110,HORIZONTAL_ALIGNMENT_RIGHT)
		if g.arrived():
			var msg="Бараа авах" if g.stage==0 else "Долгион тааруулах" if job[4]==3 and g.stage==1 else "Хүлээлгэж өгөх"
			button("act",msg,469,592,342,61,"E")
		else:
			var v=g.target()
			for p in g.nav:
				if g.pos.distance_to(p)>12:
					v=p
					break
			var delta=v-g.pos
			var angle=wrapf(atan2(delta.x,-delta.y)-g.yaw,-PI,PI)
			var move="Буцаж эргэ" if abs(angle)>2.4 else "Чигээрээ" if abs(angle)<0.55 else "Баруун" if angle>0 else "Зүүн"
			chip(526,29,228,move+"   "+str(roundi(delta.length()))+" м",color)
	chip(1032,26,220,money(g.data.money),GOLD)
	chip(1032,78,220,D.SKY[g.sky]+"    •    "+D.RIDES[g.active_car],SOFT)
	mapbox(Vector2(148,557),216,false)
	panel(1019,593,225,76)
	text("%03d"%roundi(abs(g.speed)*3.6),1036,647,38,WHITE,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
	text("км/ц",1178,646,16,MINT)
	panel(288,672,704,35,INK,10)
	text("WASD  Зам    •    Space  Тоормос    •    C  Камер    •    M  Зураг    •    Esc  Цэс",259,696,15,WHITE,762,HORIZONTAL_ALIGNMENT_CENTER)
	if not g.save_ok: text("Ахиц хадгалагдсангүй",34,208,14,HOT)

func mapbox(center,width,full):
	var wide=g.shift.running
	var edge=1800 if wide else 300
	var scale_=width/((3830.0 if wide else 740.0) if full else 245.0)
	var origin=center if full else center-g.pos*scale_
	var bounds=Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width)
	panel(bounds.position.x-5,bounds.position.y-5,width+10,width+10,INK,11,true)
	draw_rect(bounds,Color("14243b"))
	if wide and full:
		for i in 9:
			var base=center+scale_*Vector2(1200*(i%3-1),1200*(floori(i/3.0)-1))
			draw_rect(Rect2(base-Vector2.ONE*600*scale_,Vector2.ONE*1200*scale_),Color("1e4142" if i%2 else "1e2b45"))
	for n in range(-edge,edge+1,100):
		for r in [Rect2(n-9,-edge-9,18,2*edge+18),Rect2(-edge-9,n-9,2*edge+18,18)]:
			var clipped=bounds.intersection(Rect2(origin+r.position*scale_,r.size*scale_))
			if clipped.has_area(): draw_rect(clipped,Color("3f5671"))
	var tint=HOT if g.stage==0 else MINT
	for i in range(1,g.nav.size()):
		var a=origin+g.nav[i-1]*scale_
		var b=origin+g.nav[i]*scale_
		var length_=a.distance_to(b)
		if not full:
			if a.distance_to(center)>width:break
			if not bounds.has_point(b):
				if not bounds.has_point(a): break
				var diff=b-a
				var cut=1.0
				for j in 2:
					if abs(diff[j])>0.01:
						cut=minf(cut,((bounds.end[j] if diff[j]>0 else bounds.position[j])-a[j])/diff[j])
				b=a+diff*cut
		if length_>0: draw_line(a,b,tint,5,true)
	if wide:
		var b = g.shift.book
		if full:
			for i in 9:
				var base=center+scale_*Vector2(1200*(i%3-1),1200*(floori(i/3.0)-1))
				panel(base.x-84,base.y-49,168,26,INK,6)
				text(B.ZONES[i],base.x-84,base.y-31,14,MINT if i in b.s.zones else WHITE,168,HORIZONTAL_ALIGNMENT_CENTER)
		for site in b.stores:
			var at=origin+site.p*scale_
			if bounds.has_point(at):draw_rect(Rect2(at-Vector2.ONE*3,Vector2.ONE*6),GOLD)
		for o in b.s.queue:
			var at=origin+b.target(o)*scale_
			if bounds.has_point(at):
				draw_circle(at,9,WHITE)
				draw_circle(at,6,HOT if not o.picked else MINT)
	for i in (0 if wide else D.POINTS.size()):
		var v=origin+D.POINTS[i]*scale_
		if not bounds.has_point(v):continue
		var goal=not g.job.is_empty() and i==g.stop_id()
		draw_circle(v,8 if goal else 3,tint if goal else SOFT)
		if full and (i!=16 or goal):
			var at=clampf(v.x-66,565,1021)
			var y=v.y+20 if i in [7,15,19,21] else v.y-9
			text(D.PLACES[i],at,y,10 if i==5 else 12,GOLD if goal else WHITE,136,HORIZONTAL_ALIGNMENT_CENTER)
	var p=origin+g.pos*scale_
	var triangle=PackedVector2Array()
	for vertex in [Vector2(0,-15),Vector2(10,9),Vector2(0,5),Vector2(-10,9)]:
		triangle.append(p+vertex.rotated(g.yaw))
	draw_colored_polygon(triangle,WHITE)
	if not full:text("N",143,472,14,SOFT)

func fmt_time(value):
	var secs=maxi(0,ceili(value))
	return "%02d:%02d"%[int(secs/60.0),secs%60]

func meters(d):
	return "%d м"%roundi(d) if d<1000 else "%.2f км"%(d/1000.0)

func sim_screen():
	var shift=g.shift
	var book=shift.book
	var s=book.s
	var o=book.current()
	if g.mode=="handover":
		chip(320,68,640,B.NAMES[shift.book.report.order.person]+"  •  Бараагаа авлаа. Баярлалаа!",MINT)
		return
	if g.mode in ["drive","walk"]:
		if g.sky==2:rain()
		if not o.is_empty():
			var shop=book.stores[o.store]
			var dest=book.homes[o.dest]
			var tint=MINT if o.picked else HOT
			var name_=B.NAMES[o.person] if o.picked else shop.name
			panel(26,24,384,151,INK,17,true)
			text("ХҮРГЭХ" if o.picked else "АЧАА АВАХ",48,56,14,tint)
			text("№%d"%o.code,175,56,15,SOFT)
			text(fmt_time(o.left),274,59,21,Color("ff6952") if o.left<20 else GOLD,115,HORIZONTAL_ALIGNMENT_RIGHT)
			text(name_,47,93,24)
			text(B.ZONES[dest.area]+"  •  "+dest.address if o.picked else B.ZONES[shop.area]+"  •  "+o.type,48,120,15,SOFT)
			text(o.item,48,148,16,WHITE,250)
			if g.mode=="drive":text(meters(g.distance),266,148,16,tint,122,HORIZONTAL_ALIGNMENT_RIGHT)
			panel(47,160,340,4,EDGE,2)
			panel(47,160,340*clampf(o.left/o.total,0.001,1),4,tint,2)
			if g.mode=="drive":
				if g.arrived():
					button("walk","Бараа хүргэх" if o.picked else "Лангуунд очих",457,586,366,57,"E  •  Буух")
				else:
					var v=g.target()
					for point in g.nav:
						if point.distance_to(g.pos)>13:
							v=point
							break
					var d=v-g.pos
					var a=wrapf(atan2(d.x,-d.y)-g.yaw,-PI,PI)
					var label="Буцаж эргэ" if abs(a)>2.45 else "Чигээрээ" if abs(a)<0.55 else "Баруун" if a>0 else "Зүүн"
					chip(515,27,250,label+"   "+meters(d.length()),tint)
				var row=0
				for other in s.queue:
					if other==o:continue
					chip(27,187+row*48,328,"№%d   %s   %s"%[other.code,other.item,fmt_time(other.left)],GOLD)
					row+=1
			else:
				var instruction="W  •  Лангуу руу ойртоорой"
				if o.picked:instruction="A / D  •  "+B.NAMES[o.person]+" руу очно уу"
				if shift.focus_index>=0:button("exchange","Хүлээлгэж өгөх" if o.picked else "Бараагаа шалгах",462,560,356,56,"E")
				else:chip(399,560,482,instruction,GOLD)
				chip(399,632,482,"WASD  Алхах      •      F  Унаандаа буцах",WHITE)
		else:
			button("board","Захиалга сонгох",27,27,345,59,"Q")
		chip(1017,26,236,money(g.data.money),GOLD)
		chip(1017,78,236,B.ZONES[B.zone(g.pos)],WHITE)
		if g.mode=="walk":return
		mapbox(Vector2(148,557),216,false)
		panel(1006,587,246,80)
		text("%03d"%roundi(abs(g.speed)*3.6),1024,643,38,WHITE,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
		text("км/ц",1170,640,17,MINT)
		text(D.SKY[g.sky]+"  /  "+D.RIDES[g.active_car],1010,573,15,WHITE,237,HORIZONTAL_ALIGNMENT_RIGHT)
		panel(280,669,726,36,INK,10)
		text("WASD  Жолоо    •    E  Буух    •    Q  Захиалга    •    Tab  Солих    •    M  Зураг    •    Esc  Цэс",281,694,14,WHITE,725,HORIZONTAL_ALIGNMENT_CENTER)
		return
	draw_rect(Rect2(0,0,1280,720),Color("061327a1"))
	match g.mode:
		"board":board(book)
		"desk":office(book)
		"counter":
			panel(276,161,728,415,INK,24,true)
			text(book.stores[o.store].name,320,221,31)
			text("АВАХ   /   №%d    •    %s"%[o.code,o.item],320,269,20,HOT)
			text(fmt_time(o.left),812,221,22,GOLD,135,HORIZONTAL_ALIGNMENT_RIGHT)
			for i in 3:
				var code=o.code if i==o.slot else 1000+(o.code+i*101+91)%9000
				var item=B.STORES[book.stores[o.store].kind][2]
				var label=o.item if i==o.slot else item[(item.find(o.item.trim_suffix(" × 12"))+posmod(i-o.slot,3))%4]+(" × 12" if o.type=="Бөөн ачаа" else "")
				button("bag"+str(i),label,321,296+68*i,638,56,"№%d"%code,19)
			text("Дугаар, барааг шалгаад Enter дар.  Алдаа бүр −8 сек.",321,539,16,SOFT)
		"summary":
			var r=book.report
			title("Хүргэлт амжилттай" if r.success else r.reason,"ЭЭЛЖ %02d    /    %d ИЛГЭЭМЖ    /    №%d"%[r.day,r.done,r.order.code])
			text("+ "+money(r.pay),345,250,42,MINT if r.success else HOT)
			text(r.order.item+"   •   "+B.NAMES[r.order.person],345,289,20)
			var rows=[["Хөлс",money(r.order.fee if r.success else 0)],["Хурд ба дарааллын нэмэгдэл",money(r.tip)],["Бүс ба ээлжийн урамшуулал",money(r.bonus)],["Ажилтны орлого",money(r.staff)],["Ачааны гэмтэл","− "+money(r.loss)],["Ээлжийн нийт орлого",money(r.daily)]]
			for i in rows.size():
				text(rows[i][0],345,336+31*i,16,SOFT)
				text(rows[i][1],690,336+31*i,16,WHITE,239,HORIZONTAL_ALIGNMENT_RIGHT)
			text("Үнэлгээ   %d / 5     •     Дараалсан амжилт   %d"%[r.stars,s.combo],345,533,16,GOLD)
			button("board" if s.queue.is_empty() else "continue","Дараагийн захиалга" if s.queue.is_empty() else "Дараагийн цэг",345,568,315,53)
			button("desk","Тайлан ба бизнес",674,568,255,53)
		"map":
			panel(35,27,1210,666,INK,20)
			text("Улаанбаатар",74,106,32)
			text("9 БҮС    /    81 САЛБАР    /    324 ХАЯГ",77,150,15,HOT)
			text("Байршил   •   "+B.ZONES[B.zone(g.pos)],77,212,19,SOFT)
			if not o.is_empty():
				text(book.stores[o.store].name,75,300,23,HOT)
				text(B.ZONES[book.stores[o.store].area],75,337,16,SOFT)
				text(B.NAMES[o.person]+"   /   "+B.ZONES[book.homes[o.dest].area],75,404,21,MINT)
				text(book.homes[o.dest].address,75,442,17,WHITE)
				text("Дараагийн цэг    "+meters(g.distance),75,516,17,GOLD)
			button("continue","Буцах",74,580,393,53,"M")
			mapbox(Vector2(861,359),630,true)
		"pause":
			title("Түр зогссон","ХҮРГЭЛТ    /    "+B.ZONES[B.zone(g.pos)])
			for i in 6:
				button(["continue","board","desk","settings","help","home"][i],["Үргэлжлүүлэх","Захиалгууд","Тайлан ба бизнес","Тохиргоо","Удирдлага","Хадгалаад гарах"][i],345,207+i*61,590)
			text("Түр зогсоосон үед хугацаа хасагдахгүй.",345,613,16,SOFT)
		"cancel":
			title("Захиалгаа цуцлах уу?")
			paragraph("№%d  •  %s\nХөлс авахгүй. Дараалсан амжилт тасарна."%[o.code,o.item],350,270,570,20)
			button("board","Буцах",345,429,588)
			button("drop","Цуцлах",345,500,588)

func board(book):
	var s=book.s
	panel(37,28,1206,664,INK,23,true)
	text("Хүргэлтийн захиалга",73,91,32)
	text("ЭЭЛЖ %02d  /  ХҮРГЭСЭН  %d / 6   •   "%[s.shift,s.done]+B.LEVELS[book.level()],75,127,14,SOFT)
	text(money(g.data.money),904,88,24,GOLD,295,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(74,146),Vector2(1200,146),EDGE,1.3)
	text("ШИНЭ ЗАХИАЛГА",75,179,15,HOT)
	text("ЗАМ     /     ХУГАЦАА     /     ХӨЛС",521,179,13,SOFT)
	for i in book.offers.size():
		var o=book.offers[i]
		var shop=book.stores[o.store]
		var dest=book.homes[o.dest]
		var y=195+i*74
		var selected=g.selection==buttons.size()
		panel(74,y,708,66,Color("233852") if selected else Color("16253b"),11,true)
		panel(74,y+7,5,52,HOT if selected else Color(B.STORES[shop.kind][1]),3)
		text(shop.name,94,y+26,16,WHITE,185)
		var font_size=16
		while font_size>12 and FACE.get_string_size(o.item,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>203:
			font_size-=1
		text(o.item,283,y+26,font_size,SOFT,203)
		text(B.ZONES[shop.area]+"   →   "+B.ZONES[dest.area]+"    •    "+o.type,94,y+51,14,MINT if selected else SOFT,389)
		text(meters(o.m),493,y+40,15,WHITE)
		text(fmt_time(o.total),580,y+40,16,SOFT)
		text(money(o.fee),642,y+40,17,HOT if selected else GOLD,123,HORIZONTAL_ALIGNMENT_RIGHT)
		buttons.append([Rect2(74,y,708,66),"offer"+str(i)])
	text("МИНИЙ АЧАА      %d / %d"%[s.queue.size(),book.capacity(g.active_car)],817,179,15,MINT)
	if s.queue.is_empty():
		paragraph("Хөлс, зам, хугацааг харж захиалгаа сонгоно уу. Улбар шар сум таныг авах цэг рүү хөтөлнө.",818,233,354,18)
		paragraph("Цэг дээр E дарж бууна. Зөв бараагаа сонгоод эзний нэр, дугаарыг тулгаж өгнө.",818,358,356,17,SOFT)
	else:
		for i in s.queue.size():
			var o=s.queue[i]
			button("track"+str(i),"№%d   %s"%[o.code,o.item],815,192+i*55,382,48,fmt_time(o.left),15)
		button("cancel","Одоогийн захиалгыг цуцлах",815,422,382,40,"",15)
	button("desk","Тайлан ба бизнес",815,487,382,49)
	button("board","Шинэ санал харах",815,546,382,49)
	button("continue","Замд буцах",815,605,382,49,"Q")
	text("Enter   Сонгох     •     Tab   Чиглэл солих     •     Хоцорвол захиалга цуцлагдана.",76,660,14,SOFT)

func office(book):
	var s=book.s
	panel(65,49,1150,622,INK,23,true)
	text("Миний хүргэлт",108,115,32)
	text(money(g.data.money),844,113,24,GOLD,327,HORIZONTAL_ALIGNMENT_RIGHT)
	text(B.LEVELS[book.level()]+"    •    Ээлж %02d"%s.shift,109,159,17,HOT)
	var score="%.1f / 5"%(float(s.score)/s.success) if s.success else "—"
	var rows=[["Амжилттай",str(s.success)],["Цуцлагдсан",str(s.failed)],["Дундаж үнэлгээ",score],["Хамгийн урт цуврал",str(s.best)],["Туулсан зам","%.2f км"%s.km],["Хүргэсэн бүс","%d / 9"%s.zones.size()],["Нийт орлого",money(s.earned)]]
	for i in rows.size():
		text(rows[i][0],110,212+i*39,17,SOFT)
		text(rows[i][1],338,212+i*39,18,WHITE,166,HORIZONTAL_ALIGNMENT_RIGHT)
	paragraph("6 хүргэлт тутамд 12,000 ₮. Есөн бүсэд хүргэвэл нэг удаа 30,000 ₮ нэмнэ.",110,510,390,16,GOLD)
	for i in 5:
		var up=B.UPGRADES[i]
		var price=money(up[1]) if s.up[i]<(3 if i==4 else 1) else "Авсан"
		button("equip"+str(i),up[0]+("  %d/3"%s.up[4] if i==4 else ""),552,152+88*i,617,49,price)
		text(up[2],560,225+88*i,15,SOFT)
	button("board","Захиалгууд",108,587,391,51)
	button("continue","Замд буцах",553,593,615,45)
