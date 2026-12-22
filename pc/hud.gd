extends Control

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
	if g.mode=="drive":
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
		for i in 3:
			var s = "%d км/ц"%[58,86,108][i]
			var price = "Сонгосон" if i==g.data.car else "Унах" if i in g.data.owned else money(D.PRICES[i])
			button("car"+str(i),D.RIDES[i]+"  •  "+s,70,275+75*i,440,61,price)
		button("home","Үндсэн цэс",70,525,440)
		return
	draw_set_transform(Vector2(78,128),0,Vector2.ONE)
	text("UB",147,87,105,WHITE,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
	for i in 3:
		draw_rect(Rect2(25-11*i,22+22*i,104+10*i,13),WHITE)
	text("DELIVERY",-7,157,68,HOT,-1,HORIZONTAL_ALIGNMENT_LEFT,DISPLAY)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(75,318),Vector2(124,318),HOT,3)
	text("Х О Т Ы Н    Д У У",142,325,20)
	draw_line(Vector2(352,318),Vector2(484,318),HOT,3)
	var ch=g.data.chapter
	var label="Түүхийг эхлүүлэх" if ch==0 and g.data.slot.is_empty() else "Үргэлжлүүлэх" if ch<12 else "Төгсгөл"
	button("story",label,72,366,400,56,("%02d / 12"%min(12,ch+1)))
	button("roam","Чөлөөт аялал",72,432,400,49,"30 захиалга")
	button("garage","Гараж",72,491,400,49,D.RIDES[g.data.car])
	button("settings","Тохиргоо",72,550,194,46,"",16)
	button("help","Заавар",278,550,194,46,"",16)
	if ch>0 or not g.data.slot.is_empty():
		button("restart","Шинээр",72,606,194,42,"",15)
		button("exit","Гарах",278,606,194,42,"",15)
	else: button("exit","Гарах",72,606,400,42,"",15)
	text("Сум  /  Enter     •     F11  Бүтэн дэлгэц",74,691,14,SOFT)
	text("UB  /  88.3   FM",998,677,18,WHITE,208,HORIZONTAL_ALIGNMENT_RIGHT,DISPLAY)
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
			paragraph("Улбар шар сумыг дагаж ачаагаа ав. Ногоон сум дараагийн цэгийг заана. Тойрогт ороход унаа зогсоно. Мөргөлдвөл 4 секунд хасагдана. Хоцорсон ч түүх үргэлжилнэ.",347,470,578,16,SOFT)
			button("back","Буцах",345,570,590)
		"reset":
			title("Шинээр эхлэх үү?")
			paragraph("Одоогийн хадгалалт, мөнгө, худалдаж авсан унаа болон сонголтууд арилна.",348,259,556,21)
			button("home","Одоогийн түүхээ хадгалах",345,432,590)
			button("confirm","Бүгдийг шинээр эхлэх",345,504,590)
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
	var scale_=width/(740.0 if full else 245.0)
	var origin=center if full else center-g.pos*scale_
	var bounds=Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width)
	panel(bounds.position.x-5,bounds.position.y-5,width+10,width+10,INK,11,true)
	draw_rect(bounds,Color("14243b"))
	for n in range(-300,301,100):
		for r in [Rect2(n-9,-309,18,618),Rect2(-309,n-9,618,18)]:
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
	for i in D.POINTS.size():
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
