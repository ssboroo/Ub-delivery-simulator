extends RefCounted

const Nav = preload("res://nav.gd")
const ZONES = ["Толгойт","Дэнжийн мянга","Дарь-Эх","3, 4-р хороолол","Хотын төв","Сансар","Яармаг","Зайсан","Амгалан"]
const STORES = [
	["Өглөө кофе","0b9087",["Латте","Американо","Капучино","Мөстэй кофе"],"Халуун"],
	["Гэрийн бууз","bc4327",["Бууз","Хуушуур","Цуйван","Банштай цай"],"Халуун"],
	["Бялууны цех","b64173",["Жимстэй бялуу","Бяслагтай бялуу","Кремтэй бялуу","Эклер"],"Эмзэг"],
	["Навч цэцэг","39835e",["Сарнай","Сараана","Алтанзул","Цэцгийн баглаа"],"Эмзэг"],
	["Зуух пицца","c2372d",["Бяслагтай пицца","Мөөгтэй пицца","Махтай пицца","Ногоотой пицца"],"Халуун"],
	["Бичиг төв","276594",["Гэрээ","Тасалбар","Нотариатын хувь","Зургийн цомог"],"Буухиа"],
	["Хүнсний сагс","517b29",["Сүү, талх","Жимсний хайрцаг","Ногооны багц","Цагаан идээ"],"Энгийн"],
	["Гэрэл электроник","6156ba",["Чихэвч","Камер","Дэлгэц","Проектор"],"Эмзэг"],
	["Шуурхай илгээмж","a76323",["Спорт цүнх","Шинэ гутал","Бэлгийн хайрцаг","Номын багц"],"Буухиа"]
]
const NAMES = ["Энхжин","Тэмүүжин","Солонго","Сүхбат","Номин","Хулан","Билгүүн","Болор","Анужин","Ганзориг","Амар","Уянга","Оюун","Мөнхбат","Сарнай","Алтан","Цэлмэг","Ундрал","Мичид","Эрдэнэ","Төгөлдөр","Энэрэл","Золбоо","Баяр","Туул","Энхээ","Ариунаа","Идэр","Энхтөр","Дөлгөөн","Гэрэл","Марал"]
const STREETS = ["Нарны зам","Энх тайвны өргөн чөлөө","Залуусын гудамж","Жимсний гудамж","Сургуулийн зам","Хөтлийн зам"]
const LEVELS = ["Дадлагажигч","Хүргэгч","Ахлах хүргэгч","Шуурхай хүргэгч","Салбарын эрхлэгч","Захирал"]
const LEVEL_XP = [0,3,10,24,50,100]
const UPGRADES = [
	["Илүү том хайрцаг",18000,"Багтаамж нэгээр нэмэгдэнэ. Дээд хязгаар 4."],
	["Дулаан цүнх",22000,"Халуун захиалгын хугацаа 25% уртасна."],
	["Зөөлөвчтэй хайрцаг",30000,"Эмзэг ачааны эхний мөргөлтийн хохирлыг арилгана."],
	["Хүргэлтийн салбар",65000,"Хүргэгч ажилд авах боломж нээгдэнэ."],
	["Хүргэгч ажилд авах",40000,"Амжилттай захиалга бүрд ажилтан тус бүр 900 ₮ олно."]
]
var stores=[]
var homes=[]
var rng = RandomNumberGenerator.new()
var offers=[]
var s={}
var selection=0
var report={}
var batch=0

static func fresh():
	return {"queue":[],"number":0,"success":0,"failed":0,"combo":0,"earned":0,"best":0,
		"shift":1,"done":0,"daily":0,"km":0.0,"time":0.0,"pos":Vector2(5.8,64),"yaw":0.0,
		"up":[0,0,0,0,0],"zones":[],"score":0,"history":[],"last_bonus":0,"choice":0}

static func zone(p):
	return clampi(floori((p.y+1800)/1200),0,2)*3+clampi(floori((p.x+1800)/1200),0,2)

static func normal(p):
	var diff=Vector2(Nav.snap(p.x),Nav.snap(p.y))-p
	return Vector2(sign(diff.x),0) if abs(diff.x)<abs(diff.y) else Vector2(0,sign(diff.y))

func _init():
	for area in 9:
		var center=Vector2((area%3-1)*1200,(floori(area/3.0)-1)*1200)
		for i in 9:
			var k=(i+4)%9
			var store_pos=center+Vector2((k%3-1)*400+6,(floori(k/3.0)-1)*400+25)
			stores.append({"p":store_pos,"area":area,"kind":i,"name":STORES[i][0]})
		for i in 36:
			var addr=center+Vector2((i%6)*200-500+6,floori(i/6.0)*200-545)
			if i%2: addr=center+Vector2(addr.y-center.y,addr.x-center.x-12)
			if area==4 and i==0:addr=Vector2(6,-138)
			homes.append({"p":addr,"area":area,"address":"%d-р байр  /  %d-р орц"%[1+i,1+i%4],"street":STREETS[i%6]})

func level():
	var n=0
	for req in LEVEL_XP:
		if s.success>=req:n+=1
	return n-1

func capacity(car):
	return mini(4,[1,2,3,4][car]+s.up[0])

func current():
	if s.queue.is_empty():return {}
	s.choice=clampi(s.choice,0,s.queue.size()-1)
	return s.queue[s.choice]

func target(o):
	return homes[o.dest].p if o.picked else stores[o.store].p

func get_order(p,si,hi,serial):
	var store=stores[si]
	var home=homes[hi]
	var kind=STORES[store.kind]
	var first=Nav.length(Nav.path(p,store.p))
	var second=Nav.length(Nav.path(store.p,home.p))
	var meters=roundi(first+second)
	var time_limit=ceil(36+meters/(10.1 if kind[3]=="Буухиа" else 8.1)+4*floori(meters/400.0))
	if kind[3]=="Халуун" and s.up[1]>0:time_limit=ceil(time_limit*1.25)
	var fee=4300+300*ceili(meters/75.0)+[600,900,1500,700,1200,1800,300,1900,2000][store.kind]
	var person=(serial*31+hi*7+si*3)%NAMES.size()
	return {"store":si,"dest":hi,"id":serial,"code":1000+serial*1877%9000,
		"item":kind[2][(serial+hi*3)%4],"type":kind[3],"total":time_limit,"left":time_limit,
		"fee":fee,"person":person,"picked":false,"hits":0,"wrong":0,"m":meters,
		"slot":(serial*7+hi)%3,"owner":(serial*11+si+hi)%3}

func fill_board(p,car=0):
	batch+=1
	rng.seed=127+s.number*813+batch*1231+s.shift
	offers=[]
	var order=[]
	for i in stores.size():order.append(i)
	order.sort_custom(func(a,b):return p.distance_squared_to(stores[a].p)<p.distance_squared_to(stores[b].p))
	for i in 6:
		var si=order[i] if i<3 else order[rng.randi_range(3,9)]
		if not s.queue.is_empty() and i==0:si=s.queue[0].store
		var candidates=[]
		var src=stores[si].p
		for j in homes.size():
			var dist=src.distance_to(homes[j].p)
			if dist<90:continue
			if (i<=1 and dist<430) or (i==2 and dist<760) or (i==3 and dist>630 and dist<1200) or (i==4 and dist>950 and dist<1800) or (i==5 and dist>1800):
				candidates.append(j)
		var hi=candidates[rng.randi_range(0,candidates.size()-1)]
		if s.number==0 and i==0 and p.distance_to(Vector2(5.8,64))<30:
			si=36
			hi=144
		var ticket=get_order(p,si,hi,s.number+1+i)
		ticket.guide=s.number==0 and i==0
		if ticket.guide:
			ticket.total+=45
			ticket.left=ticket.total
		if car==3 and i>=4:
			ticket.item+=" × 12"
			ticket.type="Бөөн ачаа"
			ticket.fee+=12500
			ticket.total=ceil(ticket.total*0.85)
			ticket.left=ticket.total
		offers.append(ticket)

func accept(idx,car):
	if idx<0 or idx>=offers.size() or s.queue.size()>=capacity(car):return false
	if offers[idx].type=="Бөөн ачаа" and car!=3:return false
	var o=offers[idx]
	s.number=o.id
	s.queue.append(o)
	s.choice=s.queue.size()-1
	offers.clear()
	return true

func charge(data,id):
	var price=UPGRADES[id][1]
	if s.up[id]>=(3 if id==4 else 1):return "Дээд түвшинд хүрсэн"
	if id==4 and not s.up[3]:return "Эхлээд салбар нээнэ үү"
	if data.money<price:return "Мөнгө хүрэлцэхгүй байна"
	data.money-=price
	s.up[id]+=1
	return "Худалдан авлаа"

func finish(index,success,reason=""):
	var o=s.queue[index]
	var stars=0
	var tip=0
	var loss=0
	var bonus=0
	var staff=0
	var price=0
	if success:
		var damage=maxi(o.hits-(s.up[2] if o.type=="Эмзэг" else 0),0)
		stars=clampi(5-damage-o.wrong-(1 if o.left<o.total*0.08 else 0),1,5)
		if o.type=="Эмзэг": loss=int(o.fee*minf(0.6,damage*0.2))
		s.combo+=1
		s.best=maxi(s.best,s.combo)
		s.success+=1
		s.score+=stars
		s.done+=1
		tip=100*floori(10*o.left/o.total)+mini(10,s.combo)*150+level()*200
		staff=s.up[4]*900
		var area=homes[o.dest].area
		if area not in s.zones:
			s.zones.append(area)
			bonus+=2000
			if s.zones.size()==9:bonus+=30000
		if s.done==6:bonus+=12000
		price=o.fee+tip+staff+bonus-loss
		s.earned+=price
		s.daily+=price
	else:
		s.failed+=1
		s.combo=0
	report={"order":o,"success":success,"reason":reason,"tip":tip,"loss":loss,"staff":staff,"bonus":bonus,"pay":price,"stars":stars,"day":s.shift,"done":s.done,"daily":s.daily}
	if s.done>=6:
		s.done=0
		s.daily=0
		s.shift+=1
	s.history.push_front([o.code,o.item,price])
	if s.history.size()>5:s.history.pop_back()
	s.queue.remove_at(index)
	if s.choice>index:s.choice-=1
	if s.choice>=s.queue.size():s.choice=0
	return price
