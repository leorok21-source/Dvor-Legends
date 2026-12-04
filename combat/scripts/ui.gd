extends Control
const Data=preload("res://scripts/data.gd")
const GOLD=Color("e4bb79")
const PAPER=Color("e9e5d8")
const MUTED=Color("a6afa9")
const INK=Color("121b21")
var game: Node2D
var font:=preload("res://assets/font.ttf")
var bold:=preload("res://assets/bold.ttf")
var head:=preload("res://assets/art/head.svg")
var roster_page:=0
var clothes_page:=0
var accessory_page:=0
var accessory_category:=0
var journal_page:=0
var hits: Array=[]
var head_cache: Dictionary={}
var shirt_cache: Dictionary={}
var casino_room:=preload("res://assets/casino-room-07.png")

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func text(value: String,pos: Vector2,size: int=16,color: Color=PAPER,heavy: bool=false,center: bool=false) -> void:
	var face: Font=bold if heavy else font
	if size<=10: size=14
	elif size<=13: size=16
	elif size<=16: size=18
	elif size<=20: size+=2
	var width:=face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(face,pos-Vector2(width/2 if center else 0,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func box(rect: Rect2,color: Color=Color("182328"),stroke: Color=Color.TRANSPARENT,radius: int=12) -> void:
	var s:=StyleBoxFlat.new()
	s.bg_color=color
	s.border_color=stroke
	s.set_border_width_all(1 if stroke.a>0 else 0)
	s.set_corner_radius_all(radius)
	draw_style_box(s,rect)

func button(rect: Rect2,label: String,action: Callable,primary: bool=false,disabled: bool=false) -> void:
	box(rect,GOLD.darkened(.1) if primary else Color("253238"),Color("405052") if not primary else Color("f0cf96"),9)
	text(label,rect.position+Vector2(rect.size.x/2,rect.size.y/2+7),18,INK if primary else PAPER,true,true)
	if disabled:
		box(rect,Color(0,0,0,.45),Color.TRANSPARENT,9)
	else: hits.append({"rect":rect,"action":action})

func portrait(id: int,pos: Vector2,size: float=52.0,tint: Color=Color.WHITE) -> void:
	var color:=Color(Data.HEROES[id].color)
	box(Rect2(pos,Vector2(size,size)),color.darkened(.55),color.darkened(.12),9)
	if game.mode in ["roster","dojo_setup","yard","growth","towers"]:
		var rank:int=Data.Dev.RANK[id]
		draw_rect(Rect2(pos,Vector2(size,size)),Color(Data.Dev.COLORS[rank]),false,3)
		if rank==4:draw_rect(Rect2(pos+Vector2(3,3),Vector2(size-6,size-6)),GOLD,false,2)
	if not head_cache.has(id):head_cache[id]=preload("res://scripts/portrait_bank.gd").texture(id)
	draw_texture_rect(preload("res://assets/crew19/human.webp") if id==47 and game.data.fighters[id].outfit!=0 else head_cache[id],Rect2(pos+Vector2(size*.12,-size*.02),Vector2(size*.76,size*.95)),false,tint)
	if int(game.data.fighters[id].accessory)==1:
		draw_line(pos+Vector2(8,12),pos+Vector2(size-5,12),Color("16212d"),8)

func bar(rect: Rect2,value: float,maximum: float,color: Color=Color("88aa87")) -> void:
	box(rect,Color("10191d"),Color.TRANSPARENT,3)
	if value>0: box(Rect2(rect.position,Vector2(rect.size.x*clampf(value/maxf(1,maximum),0,1),rect.size.y)),color,Color.TRANSPARENT,3)

func header(subtitle: String) -> void:
	box(Rect2(14,12,1252,96),Color(.045,.071,.083,.94),Color(.6,.6,.47,.27),14)
	text("ДВОРОВЫЕ ЛЕГЕНДЫ",Vector2(34,48),28,PAPER,true)
	text(subtitle,Vector2(36,72),11,MUTED)
	button(Rect2(908,29,165,43),"НАСТРОЙКИ",Callable(game,"open_audio"))
	box(Rect2(1090,29,154,43),Color("2d342d"),Color("675c3c"),9)
	text("%d  ТГР" % game.data.coins,Vector2(1167,57),17,GOLD,true,true)
	text("УР. %d" % game.data.player_level,Vector2(35,98),17,GOLD,true)
	text("%d / %d ОП" % [game.data.xp,game.data.xp_required()],Vector2(145,98),16,PAPER)
	box(Rect2(348,84,699,14),Color("34423b"),Color("68705a"),4)
	bar(Rect2(350,86,695,10),game.data.xp,game.data.xp_required(),GOLD)

func back_button() -> void:
	button(Rect2(30,626,182,55),"←  ВО ДВОР",Callable(game,"show_yard"))

func selected_name() -> void:
	var id: int=game.active_selected
	box(Rect2(875,110,360,69),Color(.07,.10,.12,.9),Color("3b4b4c"))
	portrait(id,Vector2(891,118),50)
	text(Data.hero_name(id),Vector2(956,138),21,PAPER,true)
	text(Data.HEROES[id].style,Vector2(956,161),12,MUTED)
	button(Rect2(1164,119,56,48),"→",cycle_hero)

func cycle_hero() -> void:
	var ids: Array=game.data.open_ids()
	var index: int=ids.find(game.active_selected)
	game.choose_hero(int(ids[(index+1)%ids.size()]))

func _draw() -> void:
	if not is_instance_valid(game) or game.data==null: return
	hits.clear()
	for runner in game.mission_runners:
		if is_instance_valid(runner.actor): runner.actor.visible=game.mode=="expeditions" and game.loot_report.is_empty() and game.modal.is_empty() and game.journal_report.is_empty()
	match game.mode:
		"growth":growth_screen()
		"dojo_setup":dojo_setup()
		"controls":control_settings()
		"layout":
			draw_rect(game.screen_bounds,Color("#14222a"))
			text("Перетащи крестовину, стик или кнопку на удобное место",Vector2(640,110),26,PAPER,true,true)
			draw_controls()
			button(Rect2(470,625,340,55),"ГОТОВО",func():game.mode="controls",true)
		"fight_choice":
			draw_rect(game.screen_bounds,Color("#101b24ed"))
			text("КТО ВЕДЁТ БОЙ?",Vector2(640,270),36,GOLD,true,true)
			button(Rect2(240,330,380,78),"РУЧНОЙ БОЙ",Callable(game,"select_mode").bind(true),true)
			button(Rect2(660,330,380,78),"АВТОБОЙ",Callable(game,"select_mode").bind(false))
		"finish_prompt":
			text("ДОБИВАЙ!",Vector2(640,150),66,GOLD,true,true)
			for k in 5:
				var symbol=["←","↓","→","Рука","Нога"][k]
				button(Rect2(313+k*133,425,122,48),symbol,Callable(game,"fin_input").bind(symbol))
			button(Rect2(410,510,460,70),"ДОБИТЬ   ·   %d" % ceili(game.fin_time),Callable(game,"start_finisher"),true)
			button(Rect2(490,610,300,48),"ПРОПУСТИТЬ",Callable(game,"end_finisher"))
		"finisher":
			if game.fin_duration>0:
				var victor=game.a if game.fin_won else game.b
				text(victor.fighter_name.to_upper()+" ПОБЕДИЛ",Vector2(640,106),32,PAPER,true,true)
				var violent:bool=game.controls.option("brutal",false)
				text("ДОБИВАЛИТИ!",Vector2(640,170),58,Color("#b42030") if violent else GOLD,true,true)
				if violent:
					for i in range(18):
						var x:float=425+i*25
						var length:float=minf(45.0,game.fin_duration*(11+i%5*8))
						draw_line(Vector2(x,169),Vector2(x,169+length),Color("#951524"),3,true)
			button(Rect2(965,636,264,55),"ПРОПУСТИТЬ",Callable(game,"end_finisher"))
		"collection":
			draw_rect(game.screen_bounds,Color("#111f29"))
			text("ДОБИВАЛИТИ  /  "+Data.hero_name(game.active_selected),Vector2(90,142),34,GOLD,true)
			text("Базовое добивание открыто. После победы нажми «Добить» за восемь секунд.",Vector2(90,250),22,PAPER)
			text(game.Finishers.TRACKS[game.active_selected][0]+"   ·   "+"  ".join(game.Finishers.combination(game.active_selected)),Vector2(90,312),25,GOLD,true)
			button(Rect2(90,350,420,65),"ТРЕНИРОВКА",Callable(game,"rehearse"),true)
			var alt=game.Finishers.combination(game.active_selected).duplicate()
			alt.reverse()
			var unlocked=game.data.collection_complete(game.active_selected)
			text("Второе добивание · "+"  ".join(alt)+"   /   Собери три стилевых костюма",Vector2(90,458),19,PAPER)
			button(Rect2(540,350,420,65),"ВТОРОЕ ДОБИВАНИЕ",Callable(game,"rehearse").bind(true),false,not unlocked)
			button(Rect2(90,545,240,52),"К БОЙЦАМ",Callable(game,"open_screen").bind("roster"))
		"invite":
			header("БАШНЯ ВРЕМЕНИ · 20 ЭТАЖЕЙ")
			text("Победа даёт каждому бойцу +5% к базовой силе и здоровью.",Vector2(80,240),24,GOLD)
			for i in 3:team_card(game.data.team[i],Rect2(80+i*370,320,340,106),true)
			button(Rect2(200,490,370,66),"ВЫБРАТЬ ТРОЙКУ",Callable(game,"open_screen").bind("roster"))
			button(Rect2(650,490,370,66),"ВОЙТИ В БАШНЮ",Callable(game,"enter_tower").bind(5),true,not game.data.offer_valid("tower"))
			back_button()
		"yard": yard()
		"districts":districts()
		"garage":garage()
		"encounter":encounter()
		"highlight":highlight_screen()
		"roster": roster()
		"shop": shop()
		"market":market_screen()
		"wardrobe": wardrobe()
		"upgrades": upgrades()
		"training": training()
		"audio": audio_settings()
		"hub": mode_hub()
		"league","belts":league_screen()
		"towers": towers()
		"expeditions": expeditions()
		"inventory": inventory_screen()
		"journal_archive": journal_archive()
		"battle": battle()
		"raid": raid_overlay()
		"station": station_screen()
		"casino": casino_lobby()
		"slots": slot_machine()
		"blackjack": blackjack_table()
		"poker": poker_table()
		"roulette": roulette_table()
		"vault": vault_screen()
		"pause":
			battle()
			pause_screen()
		"result": result_screen()
	for event in game.events:
		if event.get("small",false):
			box(Rect2(event.pos-Vector2(102,25),Vector2(204,34)),Color(.05,.09,.1,.9),Color("766c4e"),8)
			text(event.text,event.pos-Vector2(0,3),12,event.color,false,true)
		else: text(event.text,event.pos,21,event.color,true,true)
	if not game.dialogue.is_empty() and game.mode in ["yard","garage","battle","result","finisher"]:
		speech_caption()
	if not game.modal.is_empty():
		modal_box(game.modal.title,game.modal.message)
	elif not game.journal_report.is_empty():
		journal_popup()
	elif not game.loot_report.is_empty():
		loot_popup()
	if game.notice_time>0:
		box(Rect2(270,94,740,44),Color(.04,.07,.08,.96),Color("a69161"),9)
		text(game.notice,Vector2(640,122),14,GOLD,false,true)

func yard() -> void:
	header("СВОЙ ДВОР  /  1996  /  %d ПОБЕД" % game.data.wins)
	var id: int=game.active_selected
	box(Rect2(26,112,284,137),Color(.05,.09,.11,.91),Color("4c5a54"))
	text(shorten(Data.hero_name(id),246,22),Vector2(43,144),22,PAPER,true)
	text(Data.HEROES[id].style,Vector2(44,168),13,GOLD)
	bar(Rect2(44,184,245,10),game.data.fighters[id].hp,game.data.max_hp(id))
	text("%d / %d   ·   мастерство %d" % [int(game.data.fighters[id].hp),int(game.data.max_hp(id)),int(game.data.fighters[id].train)],Vector2(44,217),12,MUTED)
	box(Rect2(970,112,282,115),Color(.05,.09,.11,.9),Color("4c5a54"))
	text("СЛЕДУЮЩИЙ БОЙ",Vector2(989,140),12,MUTED,true)
	text("Разборка %d" % (game.data.completed+1) if game.data.completed<40 else "Двор держим",Vector2(989,172),25,PAPER,true)
	var ring:bool=game.ringing>=0
	var invite:bool=game.data.offer_valid("job") or game.data.offer_valid("tower")
	var dx:=sin(Time.get_ticks_msec()*.038)*5 if ring else 0.0
	var handset:=Rect2(1134+dx,242,108,58)
	var pulse:float=1+.09*sin(Time.get_ticks_msec()*.012) if ring else 1.0
	draw_texture_rect(preload("res://assets/district/handset.png"),Rect2(handset.get_center()-Vector2(32,25)*pulse,Vector2(64,50)*pulse),false,GOLD if ring or invite else PAPER)
	hits.append({"rect":handset,"action":Callable(game,"handset")})
	if ring or invite:text("ОТВЕТИТЬ" if ring else "%d:%02d"%[int(maxf(0,game.data.offer.until-game.data.now_value()))/60,int(maxf(0,game.data.offer.until-game.data.now_value()))%60],handset.position+Vector2(54,78),14,GOLD,true,true)
	var horn:=Rect2(1145,340,86,74)
	box(horn,Color(.05,.09,.11,.9),Color("4c5a54"),8)
	draw_texture_rect(preload("res://assets/district/horn.png"),Rect2(1157,346,62,55),false)
	hits.append({"rect":horn,"action":Callable(game,"speaker_play")})
	var next_id: int=game.data.next_unlock_id()
	text("%s · ур. %d" % [Data.HEROES[next_id].name,Data.HEROES[next_id].unlock] if next_id>=0 else "За опыт всё открыто",Vector2(989,201),16,GOLD)

	for i in 3:
		var hero: int=game.data.team[i]
		var rect:=Rect2(27+i*215,486,202,78)
		team_card(hero,rect,hero==id)
		hits.append({"rect":rect,"action":Callable(self,"select_team_slot").bind(i)})
	button(Rect2(705,507,148,50),"ОТДОХНУТЬ",Callable(self,"free_rest"))
	button(Rect2(870,507,148,50),"ЛЕЧЕНИЕ",Callable(game,"heal_everyone"))
	text("Твоя тройка. Нажми бойца, чтобы выбрать его.",Vector2(31,586),12,Color("f1dfbb"))
	box(Rect2(14,603,1252,104),Color(.045,.071,.083,.96),Color("424d47"),14)
	for entry in [["БОЙЦЫ","roster"],["ЛАРЁК","shop"],["ШМОТ","wardrobe"],["ПРОКАЧКА","training"],["ДВОР","upgrades"]]:
		var n: int=[["БОЙЦЫ","roster"],["ЛАРЁК","shop"],["ШМОТ","wardrobe"],["ПРОКАЧКА","training"],["ДВОР","upgrades"]].find(entry)
		button(Rect2(26+n*153,624,142,57),entry[0],Callable(game,"open_screen").bind(entry[1]))
	button(Rect2(1046,619,198,70),"БОЙ  →",Callable(game,"begin_battle"),true)
	button(Rect2(807,633,219,46),"РЕЖИМЫ",Callable(game,"open_screen").bind("hub"))
	text("башни · вылазки · инвентарь",Vector2(910,697),9,MUTED,false,true)

func free_rest() -> void:
	game.toast(game.data.rest())

func select_team_slot(slot: int) -> void:
	game.selected_slot=slot
	game.active_selected=game.data.team[slot]

func team_card(id: int,rect: Rect2,selected: bool) -> void:
	box(rect,Color(.07,.105,.125,.96),GOLD if selected else Color("40534e"),10)
	portrait(id,rect.position+Vector2(10,10),49)
	text(shorten(Data.hero_name(id),rect.size.x-80,16),rect.position+Vector2(69,27),13,PAPER,true)
	text(Data.HEROES[id].style,rect.position+Vector2(69,46),10,MUTED)
	bar(Rect2(rect.position+Vector2(69,56),Vector2(rect.size.x-80,7)),game.data.fighters[id].hp,game.data.max_hp(id))

func roster() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.95))
	header("ОТРЯД  /  БОЙЦЫ, ХАРАКТЕРЫ И СВОЯ ТРОЙКА")
	button(Rect2(219,116,265,43),"ДОБИВАЛИТИ",func():game.mode="collection")
	var page_starts:Array=[0,8,14,18,22,26,32,38,42,47]
	var page_ends:Array=[8,14,18,22,26,32,38,42,47,Data.HEROES.size()]
	text("СТРАНИЦА %d / %d" % [roster_page+1,page_starts.size()],Vector2(32,146),18,GOLD,true)
	button(Rect2(985,116,263,43),"ДРУГИЕ БОЙЦЫ  →",Callable(self,"roster_next"))
	button(Rect2(515,116,410,43),"ПОЯСА · "+Data.hero_name(game.active_selected),Callable(self,"show_belts"))
	var start:int=page_starts[roster_page]
	var end:int=page_ends[roster_page]
	for id in range(start, mini(end, Data.HEROES.size())):
		if id==45:continue
		var n:int=id-start-(1 if id==46 else 0)
		var x:=29+(n%4)*312
		var y:=174+(n/4)*124
		var rect:=Rect2(x,y,291,108)
		var open:bool=game.data.is_open(id)
		box(rect,Color("1c2a30") if open else Color("182125"),GOLD if game.active_selected==id else Color("34443f"))
		portrait(id,Vector2(x+12,y+13),62,Color.WHITE if open else Color(.5,.5,.46))
		var name_lines:=wrap_words(Data.hero_name(id),151,14)
		for row in mini(name_lines.size(),2):text(name_lines[row],Vector2(x+85,y+26+row*20),14,PAPER if open else MUTED,true)
		text(Data.HEROES[id].style,Vector2(x+85,y+68),10,GOLD if open else MUTED)
		if open:
			bar(Rect2(x+85,y+79,188,7),game.data.fighters[id].hp,game.data.max_hp(id))
			text("В ТРОЙКЕ" if id in game.data.team else "В ЗАПАСЕ",Vector2(x+85,y+96),9,MUTED,true)
		elif id==46:text("БАШНЯ · 15 ЭТАЖЕЙ",Vector2(x+85,y+88),10,GOLD,true)
		else:text("ТОЛЬКО ЗА ТУГРИКИ" if Data.HEROES[id].get("paid_only",false) else ("УР. %d ИЛИ НАЙМ" % Data.HEROES[id].unlock if id>=11 else "УРОВЕНЬ %d" % Data.HEROES[id].unlock),Vector2(x+85,y+88),10,MUTED,true)
		hits.append({"rect":rect,"action":Callable(game,"choose_hero").bind(id)})
	if roster_page>=2 and roster_page not in [5,6,8,9]:
		box(Rect2(30,313,1217,105),Color("1a3034"),Color("7c7759"),12)
		text("КИНОЛЕГЕНДЫ · ТОЛЬКО ЗА ТУГРИКИ" if roster_page>=3 else "ЧЕТЫРЕ МАСТЕРА · БЕЗ ТРЕБОВАНИЯ УРОВНЯ",Vector2(51,352),23,GOLD,true)
		text("У каждого — свой стиль и три случайных спецприёма. Базовая стойка доступна сразу.",Vector2(51,392),16,MUTED)
	var id:int=game.active_selected
	text(Data.HEROES[id].name+" — "+Data.HEROES[id].bio,Vector2(34,461),14,PAPER)
	if id==46 and not game.data.is_open(id):
		text("Пройди 15 этажей башни Авторитеты",Vector2(34,500),16,GOLD)
	elif id>=11 and not game.data.is_open(id):
		text("Найм за тугрики, без требования уровня." if Data.HEROES[id].get("paid_only",false) else "Бесплатно на ур. %d или раньше за тугрики." % Data.HEROES[id].unlock,Vector2(34,500),14,GOLD)
		button(Rect2(905,475,342,48),"НАНЯТЬ · %d ТГР" % Data.HEROES[id].hire,Callable(game,"recruit_selected"),true)
	else:text("Выбери бойца, затем место в тройке:",Vector2(34,513),15,GOLD)
	button(Rect2(32,550,287,71),"СПЕЦПРИЁМЫ",func():game.mode="growth")
	for slot in 3:
		var rect:=Rect2(342+slot*235,550,220,71)
		team_card(game.data.team[slot],rect,game.selected_slot==slot)
		hits.append({"rect":rect,"action":Callable(game,"put_in_team").bind(slot)})
	back_button()
	text("Найм — только за игровую валюту. Открытые бойцы остаются навсегда.",Vector2(344,680),11,MUTED)

func roster_next() -> void:
	roster_page=(roster_page+1)%10

func shop() -> void:
	var now:Dictionary=game.data.trading_clock.call()
	if not Data.Trade.open(now,false):
		draw_rect(game.screen_bounds,Color("#14202a"))
		header("ЛАРЁК ЗАКРЫТ")
		text("Работаем с 07:00 до 22:00",Vector2(640,315),32,GOLD,true,true)
		text(Data.Trade.countdown(now,false),Vector2(640,380),24,PAPER,false,true)
		back_button()
		return
	draw_rect(Rect2(0,0,852,720),Color(.035,.055,.065,.95))
	draw_rect(Rect2(852,0,428,720),Color(.035,.055,.065,.24))
	header("ЛАРЁК  /  ПОКУПКИ ЗА ИГРОВЫЕ ТУГРИКИ")
	selected_name()
	var items: Array=[
		["beer","ПИВО","35 ТГР","Здоровье +65","Лечение после драки"],
		["cigs","СИГАРЕТЫ","30 ТГР","Сила +15% на бой","Выносливость −10%"],
		["seeds","СЕМКИ","160 ТГР","Мастерство +1 навсегда","Сила +0,9 · здоровье +5"]]
	for i in 3:
		var x:=31+i*271
		box(Rect2(x,144,250,336),Color("1b2a30"),Color("4b5649"),14)
		consumable_icon(i,Vector2(x+125,226))
		text(items[i][1],Vector2(x+125,306),20,PAPER,true,true)
		text(items[i][3],Vector2(x+125,343),11,MUTED,false,true)
		text(items[i][4],Vector2(x+125,365),11,MUTED,false,true)
		button(Rect2(x+18,402,214,55),items[i][2]+"  ·  В РЮКЗАК",Callable(game,"buy").bind(items[i][0]),true)
	var id: int=game.active_selected
	box(Rect2(893,421,323,109),Color("17262a"),Color("53604c"))
	text("Здоровье: %d / %d" % [int(game.data.fighters[id].hp),int(game.data.max_hp(id))],Vector2(912,453),17,PAPER,true)
	bar(Rect2(912,466,283,10),game.data.fighters[id].hp,game.data.max_hp(id))
	text("Тренировка %d / 20" % int(game.data.fighters[id].train),Vector2(912,507),13,GOLD)
	if game.data.fighters[id].boost: text("УСИЛЕНИЕ ГОТОВО",Vector2(1049,555),12,GOLD,true,true)
	draw_texture_rect(preload("res://assets/district/pie.png"),Rect2(35,483,48,40),false)
	text("ПИРОЖОК · 300 ТГР · спецприёмы +25% на 3 боя",Vector2(92,519),18,GOLD,true)
	text("В рюкзаке: %d · %s: осталось боёв %d"%[game.data.inventory.pie,Data.hero_name(id),game.data.fighters[id].pie_fights],Vector2(35,548),15,PAPER)
	for j in 4:
		button(Rect2(32+j*200,558,192,46),["КУПИТЬ 1","КУПИТЬ 5","БОЙЦУ","ВСЕЙ ТРОЙКЕ"][j],Callable(game,"shop_pie").bind([1,5,0,-1][j]))
	back_button()
	button(Rect2(238,626,245,55),"ИНВЕНТАРЬ",Callable(game,"open_screen").bind("inventory"))
	button(Rect2(505,626,267,55),"БЕСПЛАТНЫЙ ОТДЫХ",Callable(self,"free_rest"))

func consumable_icon(kind: int,pos: Vector2) -> void:
	if kind==0:
		box(Rect2(pos+Vector2(-17,-45),Vector2(34,85)),Color("765635"),Color("bd9a58"),8)
		box(Rect2(pos+Vector2(-8,-70),Vector2(16,32)),Color("795a32"),Color("b79e56"),4)
		box(Rect2(pos+Vector2(-20,-77),Vector2(40,10)),Color("b7b8a7"),Color.TRANSPARENT,3)
		box(Rect2(pos+Vector2(-15,-10),Vector2(30,32)),Color("d5c193"),Color.TRANSPARENT,2)
		text("ДВОР",pos+Vector2(0,10),9,INK,true,true)
	elif kind==1:
		box(Rect2(pos+Vector2(-36,-50),Vector2(72,94)),Color("e1d4ad"),Color("847458"),5)
		draw_rect(Rect2(pos+Vector2(-35,-15),Vector2(70,30)),Color("a5493f"))
		for i in 3:
			draw_line(pos+Vector2(-20+i*18,-41),pos+Vector2(-20+i*18,-70),Color("d5d2b9"),8,true)
		text("СИГАРЕТЫ",pos+Vector2(0,5),10,PAPER,true,true)
	else:
		box(Rect2(pos+Vector2(-43,-51),Vector2(86,104)),Color("88734e"),Color("c4ad72"),5)
		for i in 16:
			var p:=pos+Vector2(-27+(i*17)%57,-34+(i*29)%70)
			draw_set_transform(p,.4)
			draw_style_box(seed_style(),Rect2(-4,-9,8,18))
			draw_line(Vector2(-1,-6),Vector2(-1,6),Color("9a9d8b"),1)
			draw_set_transform(Vector2.ZERO)

func seed_style() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color("252b26")
	s.set_corner_radius_all(4)
	return s

func market_screen()->void:
	var now:Dictionary=game.data.trading_clock.call()
	draw_rect(game.screen_bounds,Color("#1d2024"))
	header("ЧЁРНЫЙ РЫНОК · ВТОРНИК И ПЯТНИЦА")
	if not Data.Trade.open(now,true):
		text("Сегодня рынок закрыт",Vector2(640,310),32,GOLD,true,true)
		text(Data.Trade.countdown(now,true),Vector2(640,375),24,PAPER,false,true)
	else:
		selected_name()
		var hero:int=game.active_selected
		button(Rect2(310,578,825,48),Data.Dev.ITEM[hero]+(" · В коллекции" if game.data.fighters[hero].personal else " · 900 ТГР"),func():game.toast(game.data.personal_item(hero,true)),true,game.data.fighters[hero].personal)
		var stock:Array=Data.Trade.stock(now)
		for n in stock.size():
			var item:Array=stock[n]
			var id:int=item[1]
			var outfit:bool=item[0]=="outfit"
			var owned:bool=id in game.data.fighters[game.active_selected]["owned_outfits" if outfit else "owned_accessories"]
			var label:String=Data.Looks.look(game.active_selected,id).name if outfit else Data.Looks.ACCESSORIES[id]
			text(label,Vector2(95,207+n*76),22,PAPER)
			var price:=Data.Looks.price(item[0],id,game.active_selected)*3/4
			button(Rect2(758,170+n*76,370,56),"НАДЕТЬ" if owned else "КУПИТЬ · %d ТГР"%price,Callable(game,"market_purchase").bind(item[0],id),true)
	back_button()

func wardrobe() -> void:
	draw_rect(Rect2(0,0,852,720),Color(.035,.055,.065,.97))
	header("ШМОТ  /  КОСТЮМЫ И АКСЕССУАРЫ")
	selected_name()
	text("СПОРТ 90-х" if clothes_page>=2 else ("КОСТЮМЫ ПО СТИЛЮ" if clothes_page==1 else "ДВОРОВЫЕ КОСТЮМЫ"),Vector2(32,143),20,GOLD,true)
	button(Rect2(295,117,228,40),"ЧЁРНЫЙ РЫНОК",Callable(game,"open_screen").bind("market"))
	button(Rect2(535,117,286,40),["СТИЛЬ →","СПОРТ 90-х →","СПОРТ 2/3 →","СПОРТ 3/3 →","ПОВСЕДНЕВНЫЕ →"][clothes_page],Callable(game,"wardrobe_page").bind(1))
	var id:int=game.active_selected
	var count:=3 if clothes_page==1 else 4
	for n in count:
		var i:int=7+(clothes_page-2)*4+n if clothes_page>=2 else (n+4 if clothes_page==1 else n)
		if id==47 and i in [2,3,4,5,6]:continue
		if i>=17 and i not in game.data.fighters[id].owned_outfits:continue
		var w:=252 if clothes_page==1 else 187
		var x:=31+n*(270 if clothes_page==1 else 205)
		box(Rect2(x,174,w,181),Color("1c2a2f"),GOLD if game.data.fighters[id].outfit==i else Color("3e4e48"))
		var label:String=["СВОЙ КОСТЮМ","ЛЕСНОЙ","СИРЕНЕВЫЙ","ПЕСОЧНЫЙ"][i] if i<4 else Data.Looks.look(id,i).name
		if id>=47:label=Data.Looks.look(id,i).name
		var label_lines:=wrap_words(label,w-24,18)
		for line_index in mini(label_lines.size(),2): text(label_lines[line_index],Vector2(x+12,204+line_index*23),14,PAPER,true)
		if id>=47 and i<7:
			var tex:Texture2D=Data.Looks.crew_texture(id,i) if i<3 else preload("res://scripts/dress_art.gd").jackets[i-3]
			draw_texture_rect(tex,Rect2(x+w/2-31,217,62,76),false)
		elif i>=7:
			draw_texture_rect(preload("res://scripts/dress_art.gd").jackets[(i-7)%10],Rect2(x+w/2-31,217,62,76),false)
		elif id in [42,43,44] and (i==0 or i>=4):
			var key:=4000+id*10+i
			if not shirt_cache.has(key):shirt_cache[key]=load("res://assets/district/suit%d_%d.webp"%[id,i-3 if i>=4 else 0])
			draw_texture_rect(shirt_cache[key],Rect2(x+w/2-32,212,64,83),false)
		elif i<4:
			var shirt_id:int=id if i==0 else 10+i
			if id>=42 and i==0:
				shirt_id=100+id
				shirt_cache[shirt_id]=preload("res://scripts/portrait_bank.gd").texture(id)
			elif id>=11 and i==0:
				if not shirt_cache.has(100+id):shirt_cache[100+id]=load("res://assets/art/newthumb%d.svg" % id)
				shirt_id=100+id
			if not shirt_cache.has(shirt_id): shirt_cache[shirt_id]=load("res://assets/art/thumb%d.svg" % shirt_id)
			draw_texture_rect(shirt_cache[shirt_id],Rect2(x+w/2-36,213,72,65),false)
		else:
			var look:Dictionary=Data.Looks.look(id,i)
			text({"capoeira":"Абада · корда · босиком","endo":"Металл · шарниры · красный глаз","gi":"Кимоно · пояс · босиком","dobok":"Добок · пояс · босиком","boxing":"Шорты · перчатки","thai":"Тайские шорты · бинты","shorts":"Шорты · голый торс","sambo":"Куртка · шорты · пояс","vest":"Жилет · брюки · ботинки","track":"Олимпийка · брюки","savate":"Майка · брюки · боксёрки","police":"Форма · фуражка · ботинки","swat":"Бронежилет · шлем","overalls":"Рабочая роба","coat":"Пальто · формовка","drunk":"Потрёпанная одежда","telnyashka":"Тельняшка · берет ВДВ","tank":"Майка · брюки · туфли","dragon":"Жёлтый костюм · полоски","kungfugi":"Кимоно · брюки · туфли","changshan":"Чаншань · мягкие туфли","blazer":"Костюм · туфли","walker":"Рубашка · джинсы","hakama":"Кимоно · хакама","leather":"Кожаная куртка · брюки"}.get(look.kind,"Металл · шарниры · красный глаз"),Vector2(x+12,263),13,MUTED)
			
		var owned:bool=i in game.data.fighters[id].owned_outfits
		button(Rect2(x+10,298,w-20,44),"НАДЕТЬ" if owned else "%d ТГР" % Data.Looks.price("outfit",i,id),Callable(game,"buy_clothes").bind("outfit",i),not owned)
	for group in 6:
		button(Rect2(31+group*133,366,127,39),Data.Looks.CATEGORIES[group],Callable(game,"accessory_category").bind(group),accessory_category==group)
	var items:Array=Data.Looks.category_items(accessory_category)
	var pages:int=maxi(1,ceili(items.size()/4.0))
	for n in 4:
		var offset:int=accessory_page*4+n
		if offset>=items.size():continue
		var i:int=items[offset]
		var x:=31+n*205
		var equipped:bool=i in game.data.fighters[id].equipped_accessories
		box(Rect2(x,417,187,147),Color("1b292e"),GOLD if equipped else Color("3e4e48"))
		var lines:=wrap_words(Data.Looks.ACCESSORIES[i],143,17)
		for row in mini(lines.size(),2):text(lines[row],Vector2(x+10,443+row*22),17,PAPER,true)
		text("НАДЕТО" if equipped else "Виден в бою",Vector2(x+10,490),14,GOLD if equipped else MUTED)
		var owned:bool=i in game.data.fighters[id].owned_accessories
		button(Rect2(x+10,505,167,44),"НАДЕТЬ" if owned else ("%d ТГР" % Data.Looks.price("accessory",i,id) if game.try_item==i else "ПРИМЕРИТЬ"),Callable(game,"buy_clothes").bind("accessory",i),not owned)
	button(Rect2(31,572,220,38),"СНЯТЬ СЛОЙ",Callable(game,"remove_accessory_category"))
	text("%d / %d" % [accessory_page+1,pages],Vector2(480,598),18,MUTED,false,true)
	button(Rect2(596,572,225,38),"ЕЩЁ ТОВАРЫ  →",Callable(game,"accessory_page").bind(1),false,pages<=1)
	text("КОМПЛЕКТ СОБРАН: новая стойка и победная поза!" if game.data.collection_complete(id) else "Все 3 образа стиля → особая стойка и победная поза.",Vector2(232,663),14,GOLD if game.data.collection_complete(id) else MUTED)
	box(Rect2(865,543,370,153),Color(.04,.075,.09,.95),Color("697363"),12)
	text("СТОЙКИ",Vector2(889,575),20,GOLD,true)
	var collection:bool=game.data.collection_complete(id)
	var selected:bool=collection and int(game.data.fighters[id].get("stance_mode",1))==1
	button(Rect2(882,591,157,45),"БАЗОВАЯ",Callable(game,"choose_stance").bind(false),not selected)
	button(Rect2(1050,591,168,45),"КОЛЛЕКЦИЯ",Callable(game,"choose_stance").bind(true),selected,not collection)
	text("Награда за 3 скина стиля" if not collection else "Доступны обе стойки",Vector2(1050,672),14,MUTED,false,true)
	back_button()

func upgrades() -> void:
	draw_rect(game.screen_bounds,Color(.035,.055,.065,.84))
	header("ОБУСТРОЙСТВО ДВОРА")
	var names: Array=["НОВАЯ ЛАВОЧКА","ДВОРОВЫЙ ФОНАРЬ","МАГНИТОФОН"]
	var captions: Array=["Деревянные сиденья для тройки","Тёплая лампа над лестницей","Появится возле лестницы"]
	var prices: Array=[180,280,400]
	for i in 3:
		var x:=55+i*397
		box(Rect2(x,176,375,324),Color("1a292f"),Color("526050"),16)
		text("0%d" % (i+1),Vector2(x+30,230),37,GOLD,true)
		text(names[i],Vector2(x+30,292),20,PAPER,true)
		text(captions[i],Vector2(x+30,331),13,MUTED)
		var bought: bool=game.data.yard_level>i
		button(Rect2(x+25,403,325,61),"УЖЕ ВО ДВОРЕ" if bought else "%d ТГР" % prices[i],Callable(game,"buy").bind("yard"),not bought,bought or game.data.yard_level<i)
	text("Улучшения появляются в подъезде. Покупаются по порядку.",Vector2(55,550),14,MUTED)
	back_button()

func battle() -> void:
	var left:Dictionary=game.left_team[game.left_slot]
	var right:Dictionary=game.right_team[game.right_slot]
	for side in 2:
		var x=58 if side==0 else 740
		var who=game.a if side==0 else game.b
		var state=left if side==0 else right
		text(state.name,Vector2(x,40),23,PAPER,true)
		bar(Rect2(x,51,484,20),who.health,state.max,Color("#69a353"))
		bar(Rect2(x,77,484,6),state.sp,100,GOLD)
	text("∞" if game.dojo else "%02d"%ceili(game.remaining_time()),Vector2(640,70),40,GOLD,true,true)
	if game.dojo:
		for n in 3:button(Rect2(35+n*165,100,154,45),"Приём "+str(n+1),Callable(game,"dojo_special").bind(n))
		button(Rect2(540,100,200,45),"Добивалити",Callable(game,"dojo_finish"))
		button(Rect2(750,100,215,45),"Сброс позиций",Callable(game,"start_dojo"))
		button(Rect2(975,100,205,45),"Выйти",Callable(game,"exit_dojo"))
		if game.controls.manual:draw_controls()
		return
	button(Rect2(1205,97,52,44),"Ⅱ",Callable(game,"pause_battle"))
	for slot in game.left_team.size():
		var mate=game.left_team[slot]
		button(Rect2(396+slot*163,648,153,47),str(mate.name),Callable(game,"tag").bind(slot),slot==game.left_slot,mate.hp<=0)
	if game.controls.manual:draw_controls()

func combat_card(state: Dictionary,rect: Rect2,active: bool,own: bool,slot: int) -> void:
	var dead: bool=state.hp<=0
	box(rect,Color("23352d") if active else Color("1a262b"),GOLD if active and own else (Color("ae7d6a") if active else Color("3d4a45")),9)
	var size:=47 if own else 39
	portrait(int(state.id),rect.position+Vector2(8,10),size,Color(.35,.37,.34) if dead else Color.WHITE)
	var card_name:String=state.name
	var available:float=rect.size.x-size-29
	if bold.get_string_size(card_name,HORIZONTAL_ALIGNMENT_LEFT,-1,18 if own else 16).x>available:
		var words:Array=card_name.split(" ")
		card_name=words[0]+" "+str(words[1]).left(1)+"." if words.size()>1 else shorten(card_name,available,18 if own else 16)
	text(card_name,rect.position+Vector2(size+19,27),16 if own else 13,PAPER if not dead else MUTED,true)
	bar(Rect2(rect.position+Vector2(size+19,40),Vector2(rect.size.x-size-30,8)),float(state.hp),float(state.max),Color("93ad88") if own else Color("b97b69"))
	text("ВЫБЫЛ" if dead else ("В БОЮ" if active else "НА ЗАМЕНУ"),rect.position+Vector2(size+19,67 if own else 65),9,GOLD if active else MUTED,true)
	bar(Rect2(rect.position+Vector2(size+19,53),Vector2(rect.size.x-size-30,4)),float(state.get("sp",0)),100,GOLD)
	if own and not dead and not active: hits.append({"rect":rect,"action":Callable(game,"tag").bind(slot)})

func pause_screen() -> void:
	hits.clear()
	draw_rect(game.screen_bounds,Color(0,0,0,.68))
	box(Rect2(400,184,480,337),Color("17262c"),Color("6a6b51"),17)
	text("ПАУЗА",Vector2(640,247),35,GOLD,true,true)
	text("Здоровье бойцов сохранено.",Vector2(640,291),14,MUTED,false,true)
	button(Rect2(441,325,398,62),"ПРОДОЛЖИТЬ",Callable(self,"resume"),true)
	button(Rect2(441,403,398,60),"ОТСТУПИТЬ ВО ДВОР",Callable(game,"retreat"))
	button(Rect2(441,474,398,43),"НАСТРОЙКИ",Callable(game,"open_audio"))

func resume() -> void:
	game.resume_battle()

func result_screen() -> void:
	if game.result.has("league_title"):
		draw_rect(game.screen_bounds,Color(.025,.045,.06,.91))
		header("ТУРНИР")
		text("ПОЯС ТВОЙ" if game.result.champion else ("ПОБЕДА" if game.result.won else "ТУРНИР ОКОНЧЕН"),Vector2(640,212),46,GOLD,true,true)
		draw_belt(640,329,game.data.season)
		text(game.result.league_title,Vector2(640,445),30,PAPER,true,true)
		button(Rect2(386,515,508,65),"К ТУРНИРУ",Callable(game,"open_screen").bind("league"),true)
		back_button()
		return
	if game.result.get("district",false) and not game.result.get("raid",false):
		district_result()
		return
	if game.result.get("raid",false):
		raid_result()
		return
	if game.result.get("tower",false):
		tower_result()
		return
	draw_rect(game.screen_bounds,Color(.02,.04,.05,.79))
	box(Rect2(315,97,650,525),Color("14242a"),Color("7e7956"),20)
	var won: bool=game.result.get("won",false)
	text("ПОБЕДА" if won else "ПОРАЖЕНИЕ",Vector2(640,163),40,GOLD if won else Color("cc998c"),true,true)
	text("Вся тройка соперника выбыла" if won else "Твоя тройка выбыла. Подлечись и попробуй ещё.",Vector2(640,203),14,MUTED,false,true)
	text("+%d ТГР" % game.result.get("money",0),Vector2(640,259),30,GOLD,true,true)
	text("+%d ОП  ·  УРОВЕНЬ %d" % [game.result.get("xp",0),game.data.player_level],Vector2(640,298),21,PAPER,true,true)
	bar(Rect2(397,316,486,13),game.data.xp,game.data.xp_required(),GOLD)
	text("%d / %d ОП" % [game.data.xp,game.data.xp_required()],Vector2(640,356),16,GOLD,false,true)
	var unlocked: Array=game.result.get("unlocked",[])
	if not unlocked.is_empty():
		var id: int=unlocked[0]
		portrait(id,Vector2(454,367),88)
		text("НОВЫЙ БОЕЦ",Vector2(564,388),12,GOLD,true)
		text(Data.hero_name(id),Vector2(564,422),30,PAPER,true)
		text(Data.HEROES[id].style,Vector2(564,448),15,MUTED)
	else:
		text("Здоровье после драки остаётся потерянным.",Vector2(640,393),14,PAPER,false,true)
		text("Запасные сохранили здоровье, если не выходили в бой.",Vector2(640,425),12,MUTED,false,true)
	button(Rect2(379,459,522,68),"ВО ДВОР  →",Callable(game,"show_yard"),true)
	text("Уровень %d · побед %d · тугриков %d" % [game.data.player_level,game.data.wins,game.data.coins],Vector2(640,575),12,MUTED,false,true)
	if game.result.get("bank_income",0)>0:text("В банке: +%.1f ТГР" % game.result.bank_income,Vector2(640,606),14,GOLD,false,true)

func handle_click(pos: Vector2) -> void:
	for i in range(hits.size()-1,-1,-1):
		if hits[i].rect.has_point(pos):
			var action: Callable=hits[i].action
			game.play_sound("ui")
			action.call()
			return


func training() -> void:
	draw_rect(Rect2(0,0,852,720),Color(.035,.055,.065,.96))
	draw_rect(Rect2(852,0,428,720),Color(.035,.055,.065,.24))
	header("ПРОКАЧКА  /  ХАРАКТЕРИСТИКИ КАЖДОГО БОЙЦА ЗА ТУГРИКИ")
	selected_name()
	var id:int=game.active_selected
	var rows:Array=[
		["power","СИЛА","Урон +1,5", "%.1f урона" % game.data.attack(id)],
		["health","ЗДОРОВЬЕ","Максимум +10", "%d здоровья" % int(game.data.max_hp(id))],
		["defense","ЗАЩИТА","Входящий урон −1,8%", "Защита %d%%" % int(game.data.defense(id)*100)],
		["endurance","ВЫНОСЛИВОСТЬ","Запас сил +5", "%d выносливости" % int(game.data.max_stamina(id))],
		["speed","СКОРОСТЬ","Скорость приёмов +1,5%", "Темп x%.2f" % game.data.speed(id)]]
	for i in rows.size():
		var row:Array=rows[i]
		var rect:=Rect2(30+(i%2)*403,151+(i/2)*145,382,132)
		box(rect,Color("1b2a30"),Color("53614f"),12)
		text(row[1],rect.position+Vector2(17,29),20,GOLD,true)
		text(row[3],rect.position+Vector2(17,55),16,PAPER)
		text(row[2],rect.position+Vector2(17,80),12,MUTED)
		var lv:int=int(game.data.fighters[id].stats[row[0]])
		text("%d / 20" % lv,rect.position+Vector2(17,112),13,MUTED)
		button(Rect2(rect.position+Vector2(215,83),Vector2(152,39)),"МАКС." if lv>=20 else "%d ТГР  +" % game.data.upgrade_cost(id,row[0]),Callable(game,"upgrade_stat").bind(row[0]),true,lv>=20)
	box(Rect2(433,441,382,132),Color("1b2a30"),Color("53614f"),12)
	text("ЛИЧНАЯ ПРОКАЧКА",Vector2(450,476),19,GOLD,true)
	text("Улучшается выбранный боец.",Vector2(450,506),14,PAPER)
	text("Опыт игрока открывает новых.",Vector2(450,537),14,MUTED)
	back_button()

	button(Rect2(870,640,375,54),"ПРАКТИКА ДОБИВАЛИТИ",Callable(game,"rehearse"))

func audio_settings() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.97))
	button(Rect2(838,26,384,60),"УПРАВЛЕНИЕ",Callable(game,"control_screen"))
	text("НАСТРОЙКИ",Vector2(50,78),32,GOLD,true)
	for index in 2:
		var kind:String="effects" if index==0 else "music"
		var y:int=130+index*130
		text("ОБЩАЯ ГРОМКОСТЬ" if index==0 else "МУЗЫКА",Vector2(52,y),24,PAPER,true)
		var value:float=game.data.effects_volume if index==0 else game.data.music_volume
		for i in 5:
			var amount:float=float(i)/4
			button(Rect2(52+i*221,y+29,199,58),"%d%%" % int(amount*100),Callable(game,"set_volume").bind(kind,amount),absf(value-amount)<.13)
	button(Rect2(52,391,450,54),"ГОЛОС: ВКЛ" if game.data.voices_enabled else "ГОЛОС: ВЫКЛ",Callable(game,"toggle_voices"))
	button(Rect2(530,391,450,54),"ЭФФЕКТЫ: ВКЛ" if game.data.sound else "ЭФФЕКТЫ: ВЫКЛ",Callable(game,"toggle_sound"))
	button(Rect2(52,477,450,66),"ОБЫЧНЫЕ РЕПЛИКИ",Callable(game,"set_text_mode").bind(false),not game.data.adult_text)
	button(Rect2(530,477,450,66),"РЕПЛИКИ 18+",Callable(game,"set_text_mode").bind(true),game.data.adult_text)
	button(Rect2(994,391,240,58),"РУПОР %d%%"%int(game.data.speaker_volume*100),Callable(game,"speaker_level"))
	button(Rect2(52,595,450,47),"BATTERY SAVER: ВКЛ" if game.data.battery_saver else "BATTERY SAVER: ВЫКЛ",Callable(game,"toggle_battery_saver"),game.data.battery_saver)
	button(Rect2(530,595,450,47),"ПОВТОРЫ: ВКЛ" if game.data.highlights_enabled else "ПОВТОРЫ: ВЫКЛ",Callable(game,"toggle_highlights"),game.data.highlights_enabled)
	button(Rect2(52,655,250,48),"←  НАЗАД",Callable(game,"close_audio"))

func wrap_words(value:String,width:float,size:int) -> Array[String]:
	var lines:Array[String]=[]
	var current:=""
	for word in value.split(" "):
		var candidate:String=word if current.is_empty() else current+" "+word
		if bold.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and not current.is_empty():
			lines.append(current)
			current=word
		else: current=candidate
	if not current.is_empty(): lines.append(current)
	return lines

func speech_caption() -> void:
	var line:Dictionary=game.dialogue
	var rows:=wrap_words(line.text,366,22)
	var height:=54+rows.size()*27
	var rect:Rect2
	if game.mode in ["battle","pause","result"]:
		rect=Rect2(26 if line.left else 854,205,400,height)
	else:
		var point:Vector2=line.pos
		rect=Rect2(clampf(point.x-200,18,862),clampf(point.y-height-30,230,410),400,height)
	box(rect,Color(.045,.075,.09,.96),GOLD,12)
	text(line.name.to_upper(),rect.position+Vector2(17,25),15,GOLD,true)
	for i in rows.size(): text(rows[i],rect.position+Vector2(17,56+i*27),20,PAPER,true)

func mode_hub() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.96))
	header("ЧЕМ ЗАЙМЁМСЯ СЕГОДНЯ")
	var cards:Array=[
	 ["БАШНИ","Этажи, выживание и Цитадель.","towers"],
	 ["ВЫЛАЗКИ","Находки, дневники и касса.","expeditions"],
	 ["ИНВЕНТАРЬ","Одежда, расходники и лечение.","inventory"],
	 ["ПОДРАБОТКА","Быстрая разборка за тугрики.","replay"],
	 ["КАЗИНО","Автомат, блэкджек, видеопокер.","casino"],
	 ["БАНК","Вклад, проценты и доход от боёв.","vault"],
	 ["РАЙОНЫ","Четыре района и их авторитеты.","districts"],
	 ["ГАРАЖ","Своя база, ремонт и трофеи.","garage"]]
	for i in 8:
		var x:=29+(i%4)*312
		var y:=137+(i/4)*230
		box(Rect2(x,y,288,209),Color("172b30"),Color("546559"),16)
		text("0%d" % (i+1),Vector2(x+22,y+45),29,GOLD,true)
		text(cards[i][0],Vector2(x+72,y+45),21,PAPER,true)
		var captions:=wrap_words(cards[i][1],230,16)
		for row in mini(captions.size(),2):text(captions[row],Vector2(x+15,y+84+row*22),12,MUTED)
		button(Rect2(x+15,y+128,258,55),"ОТКРЫТЬ",Callable(game,"open_screen").bind(cards[i][2]) if cards[i][2]!="replay" else Callable(game,"begin_battle").bind(true),true)
	button(Rect2(330,607,365,69),"ТРЕНИРОВОЧНАЯ ПЛОЩАДКА",func():game.mode="dojo_setup")
	button(Rect2(711,607,535,69),"ТУРНИР   /   БОЙ ЗА ПОЯС",Callable(game,"open_screen").bind("league"),true)
	back_button()

func towers() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.96))
	header("БАШНИ  /  ВЫБЕРИ ПРАВИЛА ПРОХОЖДЕНИЯ")
	for id in 5:
		var tower:Dictionary=Data.TOWERS[id]
		var x:=24+id*250
		var active:bool=game.data.tower_run.get("active",false)
		var mine:bool=active and int(game.data.tower_run.id)==id
		box(Rect2(x,148,237,382),Color("1a292f"),GOLD if mine else Color("58634e"),16)
		text(tower.name,Vector2(x+12,188),21,GOLD,true)
		text("%dэтажка" % tower.floors,Vector2(x+16,232),26,PAPER,true)
		text("РАНЕНИЯ ОСТАЮТСЯ" if id==3 else ("ВЫСОКАЯ СЛОЖНОСТЬ" if id==4 else "ПОЛНОЕ ЗДОРОВЬЕ"),Vector2(x+12,275),13,Color("df8e76") if id==3 else MUTED,true)
		text("БОНУС: %d ТГР" % tower.bonus,Vector2(x+12,305),16,GOLD,true)
		for floor_ in 5:
			var width:=150-floor_*22
			box(Rect2(x+118-width/2,386-floor_*19,width,14),Color("3b5048"),Color("7d7a57"),3)
		text("Рекорд: %d / %d" % [int(game.data.tower_records[id]),tower.floors],Vector2(x+16,416),16,MUTED)
		text("С уровня %d" % tower.unlock,Vector2(x+16,445),15,MUTED)
		var disabled:bool=game.data.player_level<int(tower.unlock) or (active and not mine)
		button(Rect2(x+12,469,213,47),"ДАЛЬШЕ · ЭТАЖ %d" % game.data.tower_run.floor if mine else "НАЧАТЬ",Callable(game,"enter_tower").bind(id),true,disabled)
	if game.data.tower_run.get("active",false) and int(game.data.tower_run.id)==5:
		button(Rect2(300,640,495,48),"ПРОДОЛЖИТЬ БАШНЮ ВРЕМЕНИ",Callable(game,"enter_tower").bind(5),true)
	text("Выживание: без лечения и воскрешений между этажами. Начало — с полным здоровьем.",Vector2(33,574),17,MUTED)
	text("Башня времени · полных прохождений: %d"%game.data.tower_clears[5],Vector2(33,605),16,MUTED)
	back_button()
	if game.data.tower_run.get("active",false): button(Rect2(823,626,410,55),"ПОКИНУТЬ ТЕКУЩУЮ БАШНЮ",Callable(game,"abandon_tower"))

func tower_result() -> void:
	draw_rect(game.screen_bounds,Color(.02,.04,.05,.82))
	box(Rect2(294,84,692,562),Color("14242a"),Color("7e7956"),20)
	var report:Dictionary=game.result
	var title:String="БАШНЯ ПРОЙДЕНА" if report.get("complete",false) else ("ЭТАЖ ВЗЯТ" if report.won else "БАШНЯ ОСТАНОВЛЕНА")
	text(title,Vector2(640,144),31,GOLD,true,true)
	text("%s  ·  ЭТАЖ %d / %d" % [report.name,report.floor,report.total],Vector2(640,187),18,PAPER,true,true)
	text("+%d ТГР   ·   +%d ОП" % [report.money,report.xp],Vector2(640,245),27,GOLD,true,true)
	bar(Rect2(388,277,504,13),game.data.xp,game.data.xp_required(),GOLD)
	text("Уровень %d   ·   %d / %d ОП" % [game.data.player_level,game.data.xp,game.data.xp_required()],Vector2(640,322),17,MUTED,false,true)
	if report.get("complete",false): text("Бонус вершины: костюм и 3 бутылки пива.",Vector2(640,383),19,PAPER,false,true)
	elif report.won: text("Ранения и нокауты перейдут на следующий этаж." if game.data.survival() else "На следующем этаже вся тройка будет здорова.",Vector2(640,383),18,PAPER,false,true)
	else: text("Полученные награды остались у тебя.",Vector2(640,383),19,PAPER,false,true)
	var next:bool=report.won and not report.get("complete",false)
	button(Rect2(373,435,534,66),"СЛЕДУЮЩИЙ ЭТАЖ  →" if next else "ВО ДВОР  →",Callable(game,"start_tower_floor") if next else Callable(game,"show_yard"),true)
	if next: button(Rect2(478,521,324,49),"ПРОДОЛЖУ ПОЗЖЕ",Callable(game,"show_yard"))
	text("В банке: +%.1f ТГР" % game.result.get("bank_income",0) if game.result.get("bank_income",0)>0 else "Награды сохраняются после каждого этажа.",Vector2(640,611),15,MUTED,false,true)

func expeditions() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.93))
	header("ВЫЛАЗКИ  /  ДОБЫЧА УЧИТЫВАЕТСЯ И ПОСЛЕ ЗАКРЫТИЯ ИГРЫ")
	selected_name()
	box(Rect2(29,145,366,365),Color("1b2a30"),Color("53614f"),12)
	text("ПРЕДЛОЖЕНИЕ ПО ТЕЛЕФОНУ" if game.contract_screen else "КУДА ОТПРАВИМ?",Vector2(46,177),19,GOLD,true)
	var route:int=game.expedition_route
	var route_key:=2000+route
	if not shirt_cache.has(route_key):shirt_cache[route_key]=load("res://assets/district/route%d.webp"%route)
	draw_texture_rect(shirt_cache[route_key],Rect2(109,184,207,115),false)
	var spec:Dictionary=Data.ROUTES[route]
	button(Rect2(44,205,56,72),"‹",Callable(game,"choose_route").bind(posmod(route-1,Data.ROUTES.size())))
	button(Rect2(322,205,56,72),"›",Callable(game,"choose_route").bind((route+1)%Data.ROUTES.size()))
	text(shorten(spec.name,215,16),Vector2(211,315),16,GOLD,true,true)
	text(spec.description,Vector2(47,335),14,PAPER)
	if spec.has("seconds"):text("В пути %d мин %02d сек"%[int(spec.seconds)/60,int(spec.seconds)%60],Vector2(47,411),18,GOLD)
	else:
		for i in 4:
			button(Rect2(44+i*85,391,78,42),["1 М","5 М","20 М","1 Ч"][i],Callable(game,"choose_duration").bind(int(Data.DURATIONS[i])),game.expedition_duration==Data.DURATIONS[i])
	button(Rect2(44,449,335,48),"ОТПРАВИТЬ "+Data.hero_name(game.active_selected).to_upper(),Callable(game,"dispatch_selected"),true,game.data.has_job(game.active_selected) or game.data.jobs.size()>=3)
	for i in 3:
		var y:=191+i*122
		box(Rect2(421,y,825,117),Color("1b2a30"),Color("53614f"),12)
		if i>=game.data.jobs.size():
			text("Свободная вылазка",Vector2(838,y+64),21,MUTED,false,true)
			continue
		var job:Dictionary=game.data.jobs[i]
		var ready:bool=game.data.job_ready(job)
		var paused:bool=float(job.paused)>0
		text(Data.HEROES[int(job.hero)].name,Vector2(552,y+29),22,PAPER,true)
		text(Data.ROUTES[int(job.route)].name,Vector2(730,y+29),12,GOLD)
		var notes:Array=game.data.journal_notes(job)
		var latest:String=notes[-1].text if not notes.is_empty() else "В пути..."
		text(shorten(latest,420,16),Vector2(552,y+52),12,PAPER)
		text(shorten("Нашёл: "+loot_text(game.data.discovered_loot(job)),420,14),Vector2(552,y+74),10,GOLD)
		text("ДНЕВНИК →",Vector2(825,y+109),12,GOLD,true)
		hits.append({"rect":Rect2(540,y+30,445,76),"action":Callable(game,"open_journal").bind(int(job.id))})
		bar(Rect2(552,y+82,420,7),game.data.job_progress(job),1,GOLD if ready else Color("92b392"))
		var remaining:int=maxi(0,int(ceil(float(job.finish)-(float(job.paused) if paused else Time.get_unix_time_from_system()))))
		text("Добыча готова" if ready else ("Пауза на бой" if paused else "Осталось %d:%02d" % [remaining/60,remaining%60]),Vector2(552,y+109),13,MUTED)
		var choice_pending:bool=int(job.get("encounter",-1))>=0 and int(job.get("choice",-1))<0 and game.data.job_progress(job)>=.5
		button(Rect2(1001,y+38,225,49),"СОБЫТИЕ!" if choice_pending else ("ЗАБРАТЬ" if ready else "ОТОЗВАТЬ"),Callable(game,"open_encounter").bind(int(job.id)) if choice_pending else (Callable(game,"claim_expedition").bind(int(job.id)) if ready else Callable(game,"recall_expedition").bind(int(job.id))),ready or choice_pending)
	box(Rect2(29,531,366,157),Color("1b2a30"),Color("53614f"),12)
	text("ДВОРОВАЯ КАССА",Vector2(45,559),19,GOLD,true)
	text("%d ТГР  ·  %.0f / МИН" % [int(game.data.bank_balance),game.data.bank_rate()],Vector2(45,591),21,PAPER,true)
	text("Ур. %d · накопление до 8 часов" % game.data.bank_level,Vector2(45,618),11,MUTED)
	button(Rect2(43,635,147,41),"ЗАБРАТЬ",Callable(game,"collect_idle"),true)
	button(Rect2(205,635,174,41),"УЛУЧШИТЬ",Callable(game,"improve_idle"))
	text("В бою участник временно приостанавливает свою вылазку.",Vector2(428,581),14,MUTED)
	text("При отзыве до завершения добыча не выдаётся.",Vector2(428,611),13,MUTED)
	button(Rect2(1055,637,180,50),"ВО ДВОР",Callable(game,"show_yard"))
	button(Rect2(834,637,199,50),"АРХИВ",Callable(game,"open_screen").bind("journal_archive"))

func inventory_screen() -> void:
	draw_rect(Rect2(0,0,852,720),Color(.035,.055,.065,.96))
	draw_rect(Rect2(852,0,428,720),Color(.035,.055,.065,.24))
	header("ИНВЕНТАРЬ  /  ВЫБЕРИ БОЙЦА И ПРИМЕНИ ПРИПАСЫ")
	selected_name()
	var kinds:Array=["beer","cigs","seeds"]
	for i in 3:
		var x:=30+i*272
		var kind:String=kinds[i]
		box(Rect2(x,146,250,248),Color("1b2a30"),Color("53614f"),12)
		consumable_icon(i,Vector2(x+65,228))
		text(["ПИВО","СИГАРЕТЫ","СЕМКИ"][i],Vector2(x+132,196),17,GOLD,true)
		text("× %d" % int(game.data.inventory[kind]),Vector2(x+132,242),29,PAPER,true)
		text(["Здоровье +65","Усиление на бой","Мастерство +1"][i],Vector2(x+125,302),13,MUTED,false,true)
		button(Rect2(x+14,329,222,49),"ИСПОЛЬЗОВАТЬ",Callable(game,"use_inventory").bind(kind),true,int(game.data.inventory[kind])<=0)
	for variant in range(1,4):
		var x:=30+(variant-1)*272
		var count:int=game.data.costume_drops.count(variant)
		box(Rect2(x,418,250,155),Color("1b2a30"),Color("53614f"),12)
		text("КОСТЮМ  × %d" % count,Vector2(x+15,450),18,GOLD,true)
		text(["Зелёный","Фиолетовый","Песочный"][variant-1],Vector2(x+15,477),15,PAPER)
		button(Rect2(x+13,511,137,45),"НАДЕТЬ",Callable(game,"use_costume").bind(variant),true,count<=0)
		button(Rect2(x+160,511,77,45),"+60",Callable(game,"sell_costume").bind(variant),false,count<=0)
	back_button()
	button(Rect2(235,626,279,55),"ЛЕЧИТЬ ВСЕХ",Callable(game,"heal_everyone"),true)
	text("Детали: %d" % int(game.data.inventory.parts),Vector2(555,660),22,GOLD,true)

func modal_box(title:String,message:String) -> void:
	hits.clear()
	draw_rect(game.screen_bounds,Color(0,0,0,.62))
	box(Rect2(305,238,670,241),Color("18292e"),GOLD,15)
	text(title,Vector2(640,294),23,GOLD,true,true)
	text(message,Vector2(640,348),19,PAPER,false,true)
	button(Rect2(480,399,320,54),"ПОНЯТНО",Callable(game,"close_modal"),true)

func loot_popup() -> void:
	hits.clear()
	draw_rect(game.screen_bounds,Color(0,0,0,.68))
	box(Rect2(330,130,620,459),Color("18292e"),GOLD,16)
	var report:Dictionary=game.loot_report
	var loot:Dictionary=report.loot
	text("С ВЫЛАЗКИ ВЕРНУЛСЯ",Vector2(640,174),24,GOLD,true,true)
	text(Data.HEROES[int(report.hero)].name,Vector2(640,213),25,PAPER,true,true)
	text("+%d ТГР" % int(loot.coins),Vector2(640,267),29,GOLD,true,true)
	text("Пиво +%d   Сигареты +%d   Семки +%d" % [int(loot.beer),int(loot.cigs),int(loot.seeds)],Vector2(640,318),17,PAPER,false,true)
	text("Детали +%d" % int(loot.parts),Vector2(640,358),19,PAPER,false,true)
	if int(loot.get("costume",0))>0: text("НАЙДЕН СПОРТИВНЫЙ КОСТЮМ!",Vector2(640,410),21,GOLD,true,true)
	button(Rect2(435,491,410,60),"ОТЛИЧНО",Callable(game,"close_modal"),true)
	button(Rect2(435,421,410,49),"ЧИТАТЬ ДНЕВНИК",Callable(game,"open_loot_journal"))


func shorten(value:String,width:float,size:int) -> String:
	var rendered:int=18 if size<=16 else size
	while font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,rendered).x>width and value.length()>2: value=value.substr(0,value.length()-2)+"…"
	return value

func wrapped(value:String,width:float,size:int) -> Array:
	var rows:Array=[]
	var row:String=""
	for word in value.split(" "):
		var candidate:String=row+(" " if not row.is_empty() else "")+word
		if font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and not row.is_empty():
			rows.append(row)
			row=word
		else: row=candidate
	if not row.is_empty(): rows.append(row)
	return rows

func loot_text(loot:Dictionary) -> String:
	var parts:Array=[]
	for pair in [["coins","ТГР"],["beer","пиво"],["seeds","семки"],["cigs","сиги"],["parts","детали"]]:
		var count:int=int(loot.get(pair[0],0))
		if count>0: parts.append("%s ×%d" % [pair[1],count])
	if int(loot.get("costume",0))>0: parts.append("костюм бойцу")
	if loot.has("personal"):parts.append(str(loot.personal))
	if loot.has("accessory"):parts.append(Data.Looks.ACCESSORIES[int(loot.accessory)])
	return "пока осматривается" if parts.is_empty() else ", ".join(parts)

func journal_popup() -> void:
	hits.clear()
	draw_rect(game.screen_bounds,Color(0,0,0,.72))
	box(Rect2(242,65,796,604),Color("18292e"),GOLD,16)
	var report:Dictionary=game.journal_report
	text("ДНЕВНИК: "+Data.HEROES[int(report.hero)].name.to_upper(),Vector2(640,115),28,GOLD,true,true)
	text(Data.ROUTES[int(report.route)].name,Vector2(640,154),18,MUTED,true,true)
	var pages:int=maxi(1,ceili(report.notes.size()/4.0))
	journal_page=clampi(journal_page,0,pages-1)
	var shown:Array=report.notes.slice(journal_page*4,journal_page*4+4)
	var used_height:float=0
	for entry in shown:
		used_height+=min(2,wrapped(entry.text,639,18).size())*22
		if not loot_text(entry.get("found",{})).begins_with("пока"): used_height+=21
	var gap:float=clampf((375.0-used_height)/maxi(1,shown.size()),5,18)
	var y:float=195
	for entry in shown:
		text("%02d:%02d" % [int(entry.seconds)/60,int(entry.seconds)%60],Vector2(268,y),13,GOLD,true)
		var lines:Array=wrapped(entry.text,639,18)
		for line in lines.slice(0,2):
			text(line,Vector2(350,y),16,PAPER)
			y+=22
		var found:String=loot_text(entry.get("found",{}))
		if not found.begins_with("пока"):
			text("Нашёл: "+found,Vector2(350,y-2),12,GOLD)
			y+=21
		y+=gap
	button(Rect2(285,598,390,53),"ЗАКРЫТЬ ДНЕВНИК",Callable(game,"close_journal"),true)
	button(Rect2(702,598,290,53),"%d / %d →" % [journal_page+1,pages],func():journal_page=posmod(journal_page+1,pages),false,pages<=1)

func journal_archive() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.94))
	header("АРХИВ ВЫЛАЗОК  /  ПОСЛЕДНИЕ 12 ИСТОРИЙ")
	for row in 6:
		var index:int=game.data.expedition_history.size()-1-(game.archive_page*6+row)
		if index<0: break
		var record:Dictionary=game.data.expedition_history[index]
		var rect:=Rect2(30,129+row*77,1210,66)
		box(rect,Color("1b2a30"),Color("53614f"),10)
		text(Data.HEROES[int(record.hero)].name+" · "+Data.ROUTES[int(record.route)].name,rect.position+Vector2(16,28),20,PAPER,true)
		text("Записей: %d · Добыча: %d ТГР" % [record.notes.size(),int(record.loot.coins)],rect.position+Vector2(16,53),12,MUTED)
		text("ЧИТАТЬ →",rect.position+Vector2(1025,39),18,GOLD,true)
		hits.append({"rect":rect,"action":Callable(game,"history_journal").bind(index)})
	if game.data.expedition_history.is_empty(): text("Первые истории появятся после возвращения бойцов.",Vector2(640,320),23,MUTED,false,true)
	back_button()
	button(Rect2(1000,626,233,55),"СТРАНИЦА %d / 2" % (game.archive_page+1),Callable(game,"archive_next"))

func raid_overlay() -> void:
	box(Rect2(218,20,844,108),Color(.05,.075,.095,.96),Color("b16154"),14)
	text("0:00  ·  ОБЛАВА!",Vector2(640,63),32,Color("e2a087"),true,true)
	text("Всем стоять! На землю!",Vector2(640,104),22,PAPER,true,true)
	box(Rect2(288,619,704,70),Color(.04,.07,.085,.96),Color("8c6956"),12)
	text("Затянули разборку — патруль разгоняет всех.",Vector2(640,660),22,PAPER,true,true)

func raid_result() -> void:
	draw_rect(game.screen_bounds,Color(.02,.04,.05,.82))
	box(Rect2(278,93,724,536),Color("14242a"),Color("aa7760"),20)
	text("ОБЛАВА",Vector2(640,161),40,Color("e2a087"),true,true)
	text("Полторы минуты вышли. Разогнали обе стороны.",Vector2(640,211),20,PAPER,false,true)
	text("Все оставшиеся бойцы выбыли.",Vector2(640,253),20,PAPER,false,true)
	text("Башня остановлена. Здоровье двора сохранено." if game.result.get("tower",false) else "Тройке нужно восстановить здоровье во дворе.",Vector2(640,299),17,MUTED,false,true)
	text("За победу награды нет.",Vector2(640,347),21,GOLD,true,true)
	text("На восстановление: +%d ТГР  ·  +%d ОП" % [game.result.get("money",0),game.result.get("xp",0)],Vector2(640,390),18,MUTED,false,true)
	button(Rect2(370,451,540,65),"ВО ДВОР  →",Callable(game,"show_yard"),true)
	text("Следующая разборка снова начнётся с 1:30.",Vector2(640,573),17,MUTED,false,true)

func station_screen() -> void:
	var elapsed:float=game.station_scene.elapsed
	box(Rect2(18,12,1244,96),Color(.035,.065,.08,.97),Color("78847a"),14)
	text("ДЕЖУРНАЯ ЧАСТЬ",Vector2(640,50),30,GOLD,true,true)
	text("Считаем здоровье, оставшееся до задержания",Vector2(640,84),20,PAPER,false,true)
	for side in 2:
		var x:=30+side*650
		box(Rect2(x,121,598,160),Color(.04,.07,.09,.96),Color("6c796d"),12)
		text("ТВОЯ ТРОЙКА" if side==0 else "СОПЕРНИКИ",Vector2(x+18,151),17,GOLD,true)
		var team:Array=game.result.left if side==0 else game.result.right
		var total:=0.0
		for i in team.size():
			var amount:float=roundf(float(team[i].hp)*clampf((elapsed-.4-i*.7)/.7,0,1)*10)/10.0
			total+=amount
			text(team[i].name,Vector2(x+18,180+i*31),16,PAPER)
			text("%.1f" % amount,Vector2(x+245,180+i*31),18,GOLD,true)
		text("ИТОГО",Vector2(x+397,180),16,MUTED,true)
		text("%.1f" % total,Vector2(x+397,232),32,GOLD,true)
	if elapsed<4.2:text("ПОДСЧЁТ…",Vector2(640,316),25,PAPER,true,true)
	else:
		var title:String="НИЧЬЯ" if game.result.get("draw",false) else ("ПОБЕДА ПО ЗДОРОВЬЮ" if game.result.won else "ПОРАЖЕНИЕ ПО ЗДОРОВЬЮ")
		text(title,Vector2(640,316),26,GOLD if game.result.won else PAPER,true,true)
	for side in 2:
		var team:Array=game.result.left if side==0 else game.result.right
		for i in team.size():text(team[i].name,Vector2(120+i*190 if side==0 else 780+i*190,568),14,PAPER,true,true)
	box(Rect2(28,587,1224,40),Color(.04,.07,.08,.95),Color("637269"),8)
	text(game.station_scene.protocol(),Vector2(640,614),15,MUTED,false,true)
	if elapsed>=4.2:
		text("+%d ТГР · +%d ОП" % [game.result.money,game.result.xp],Vector2(36,666),20,GOLD,true)
		if game.result.get("bank_income",0)>0:text("В банк +%.1f" % game.result.bank_income,Vector2(36,695),14,MUTED)
		var next:bool=game.result.get("tower",false) and game.result.won and game.data.tower_run.get("active",false)
		if next:button(Rect2(386,643,390,53),"СЛЕДУЮЩИЙ ЭТАЖ",Callable(game,"leave_station").bind(true),true)
		button(Rect2(824,643,400,53),"ВО ДВОР",Callable(game,"leave_station").bind(false),not next)

func casino_base(title:String) -> void:
	draw_texture_rect(casino_room,Rect2(0,0,1280,720),false)
	draw_rect(game.screen_bounds,Color(.025,.015,.02,.30))
	casino_panel(Rect2(23,17,1234,95),Color(.06,.045,.045,.96),16)
	text("КАЗИНО «ПОДВАЛ»",Vector2(48,58),29,GOLD,true)
	text(title,Vector2(49,88),15,Color("c5baa5"))
	button(Rect2(785,36,162,49),"НАСТРОЙКИ",Callable(game,"open_audio"))
	casino_panel(Rect2(968,33,267,57),Color("21362c"),10)
	casino_chip(Vector2(997,61),15,Color("8e4b32"),"",false)
	text("%d ТГР" % game.data.coins,Vector2(1120,70),23,GOLD,true,true)
	button(Rect2(29,644,236,53),"←  КАЗИНО",Callable(game,"open_screen").bind("casino"))

func casino_lobby() -> void:
	casino_base("ЧЕТЫРЕ ИГРЫ · СТАВКИ В ТУГРИКАХ")
	var games:Array=[["ОДНОРУКИЙ БАНДИТ","slots","Три барабана и большой рычаг."],["БЛЭКДЖЕК","blackjack","Сыграй до 21 против дилера."],["ВИДЕОПОКЕР","poker","Удерживай карты и меняй остальные."]]
	for i in 3:
		var x:=31+i*416
		casino_panel(Rect2(x,151,388,398),Color("29221f"),20)
		box(Rect2(x+13,164,362,230),Color("122d28"),Color("795f3a"),12)
		if i==0:
			casino_panel(Rect2(x+46,190,296,170),Color("5a2c2c"),16)
			for n in 3:
				box(Rect2(x+62+n*84,218,77,104),Color("e3dcc7"),Color("af9564"),8)
				text("7",Vector2(x+100+n*84,292),61,Color("a43c39"),true,true)
			for n in 11:draw_circle(Vector2(x+65+n*25,202),3,Color("e8c780"))
		elif i==1:
			playing_card(0,Rect2(x+72,185,110,169))
			playing_card(38,Rect2(x+174,202,110,169))
			casino_chip(Vector2(x+288,340),35,Color("a33e3b"),"21",true)
		else:
			for n in 5:
				var rect:=Rect2(x+33+n*66,208+absf(n-2)*5,61,120)
				box(rect,Color("e9e3d0"),GOLD,7)
				text(["A","K","Q","J","10"][n],rect.position+Vector2(12,32),23,Color("263c3b"),true)
				card_suit(2,rect.position+Vector2(31,80),18)
		text(games[i][0],Vector2(x+194,429),22,PAPER,true,true)
		text(games[i][2],Vector2(x+194,466),14,Color("c8bdab"),false,true)
		var busy:bool=game.casino.active() and game.data.casino_state.get("game","")!=games[i][1]
		var pending:bool=game.casino.active() and game.data.casino_state.get("game","")==games[i][1]
		button(Rect2(x+22,489,344,44),"ПРОДОЛЖИТЬ" if pending else "К СТОЛУ",Callable(game,"casino_select").bind(games[i][1]),true,busy)
		if not busy:hits.append({"rect":Rect2(x,151,388,398),"action":Callable(game,"casino_select").bind(games[i][1])})
	button(Rect2(885,636,343,52),"ЕВРОПЕЙСКАЯ РУЛЕТКА",Callable(game,"casino_select").bind("roulette"),true,game.casino.active() and game.data.casino_state.get("game")!="roulette")
	casino_panel(Rect2(260,568,760,48),Color(.04,.06,.045,.94),11)
	text("Выплаты включают ставку. Незаконченные партии сохраняются.",Vector2(640,601),16,Color("d1c4ac"),false,true)
	button(Rect2(29,644,236,53),"←  РЕЖИМЫ",Callable(game,"open_screen").bind("hub"))

func casino_bets(y:float=572) -> void:
	text("СТАВКА",Vector2(35,y+36),18,GOLD,true)
	for i in game.Casino.BETS.size():
		var amount:int=game.Casino.BETS[i]
		var center:=Vector2(215+i*127,y+26)
		var color:Color=[Color("345d7b"),Color("90423d"),Color("346c54"),Color("2b303b")][i]
		casino_chip(center,29,color,str(amount),game.casino_bet==amount)
		if game.casino.active():draw_circle(center,29,Color(0,0,0,.40))
		else:hits.append({"rect":Rect2(center-Vector2(55,29),Vector2(110,58)),"action":Callable(game,"casino_set_bet").bind(amount)})

func slot_symbol(symbol:int,center:Vector2) -> void:
	match symbol:
		0:text("7",center+Vector2(0,43),100,Color("bc3938"),true,true)
		1:
			box(Rect2(center-Vector2(91,42),Vector2(182,84)),Color("1b2530"),GOLD,9)
			text("BAR",center+Vector2(0,20),46,GOLD,true,true)
		2:
			draw_arc(center-Vector2(0,4),48,PI,TAU,30,Color("c9a94c"),40,true)
			draw_line(center+Vector2(-57,27),center+Vector2(57,27),Color("d2b45a"),13,true)
			draw_circle(center+Vector2(0,42),12,Color("a18a4e"))
		3:
			draw_line(center-Vector2(18,4),center+Vector2(17,-58),Color("4b754a"),6,true)
			draw_line(center+Vector2(28,10),center+Vector2(17,-58),Color("4b754a"),6,true)
			for point in [Vector2(-20,15),Vector2(30,27)]:
				draw_circle(center+point,33,Color("b5333d"))
				draw_circle(center+point-Vector2(9,10),8,Color("ed8f86"))
		4:
			draw_set_transform(center,-.45,Vector2(1.45,.9))
			draw_circle(Vector2.ZERO,44,Color("cfb34e"))
			draw_circle(Vector2(-13,-10),9,Color("e8d17a"))
			draw_set_transform(Vector2.ZERO)

func slot_machine() -> void:
	casino_base("ОДНОРУКИЙ БАНДИТ")
	var state:Dictionary=game.data.casino_state
	var spinning:bool=state.get("phase","")=="spin"
	text("Три одинаковых: 7 ×159 · BAR ×39 · колокол ×19 · вишни ×9 · лимон ×5",Vector2(640,158),16,GOLD,false,true)
	text("Две вишни — ×5. Остальные сочетания — без выплаты.",Vector2(640,190),16,MUTED,false,true)
	casino_panel(Rect2(80,212,968,291),Color("432522"),22)
	for bulb in 31:
		var glow:Color=Color("e0bd73") if posmod(bulb+int(game.clock*4),3)!=0 else Color("8e6d40")
		draw_circle(Vector2(101+bulb*30.6,224),3,glow)
		draw_circle(Vector2(101+bulb*30.6,490),3,glow)
	for i in 3:
		box(Rect2(103+i*308,235,286,245),Color("e1d8c2"),Color("c0a46b"),12)
		for band in 12:
			var tone:float=.23*absf(float(band)-5.5)/5.5
			draw_rect(Rect2(108+i*308,242+band*19.2,276,20),Color("eee6cf").darkened(tone))
		draw_line(Vector2(111+i*308,247),Vector2(380+i*308,247),Color("fbefcc"),2,true)
		var symbol:int=int(state.get("reels",[0,0,0])[i])
		if spinning and game.spin_elapsed<1.3+i*.38:symbol=posmod(int(game.spin_elapsed*18)+i*3,5)
		slot_symbol(symbol,Vector2(246+i*308,352))
	draw_line(Vector2(1124,280),Vector2(1124,440),Color("88948b"),19,true)
	var knob:=Vector2(1124,278+minf(1,game.spin_elapsed/1.2)*70 if spinning else 278)
	draw_circle(knob+Vector2(4,6),39,Color("1c1717"))
	draw_circle(knob,38,Color("bd995a"))
	draw_circle(knob,33,Color("8e302e"))
	draw_circle(knob-Vector2(7,8),24,Color("ac4942"))
	draw_circle(knob-Vector2(15,16),8,Color("e6b89e"))
	if not spinning:hits.append({"rect":Rect2(1068,225,116,258),"action":Callable(game,"casino_action").bind("spin")})
	var message:String="БАРАБАНЫ КРУТЯТСЯ…" if spinning else ("ВЫПЛАТА: %d ТГР" % int(state.get("payout",0)) if state.get("phase","")=="done" else "Выбери ставку и потяни рычаг")
	casino_panel(Rect2(296,513,688,47),Color(.07,.055,.035,.95),11)
	text(message,Vector2(640,546),24,GOLD,true,true)
	casino_bets()
	button(Rect2(824,643,400,53),"КРУТИТЬ",Callable(game,"casino_action").bind("spin"),true,spinning)

func card_suit(suit_:int,center:Vector2,size:float) -> void:
	var color:Color=Color("ac3b40") if suit_ in [1,2] else Color("21323c")
	if suit_==0:
		draw_circle(center+Vector2(-size*.3,0),size*.30,color)
		draw_circle(center+Vector2(size*.3,0),size*.30,color)
		draw_circle(center-Vector2(0,size*.37),size*.30,color)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-3),center+Vector2(-size*.23,size*.65),center+Vector2(size*.23,size*.65)]),color)
	elif suit_==1:
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-size*.72),center+Vector2(size*.48,0),center+Vector2(0,size*.72),center+Vector2(-size*.48,0)]),color)
	elif suit_==2:
		draw_circle(center+Vector2(-size*.24,-size*.20),size*.32,color)
		draw_circle(center+Vector2(size*.24,-size*.20),size*.32,color)
		draw_colored_polygon(PackedVector2Array([center+Vector2(-size*.55,-size*.1),center+Vector2(size*.55,-size*.1),center+Vector2(0,size*.65)]),color)
	else:
		draw_circle(center+Vector2(-size*.23,size*.12),size*.31,color)
		draw_circle(center+Vector2(size*.23,size*.12),size*.31,color)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-size*.70),center+Vector2(-size*.53,size*.1),center+Vector2(size*.53,size*.1)]),color)
		draw_line(center+Vector2(0,size*.25),center+Vector2(0,size*.67),color,size*.20,true)

func playing_card(card:int,rect:Rect2,hidden:bool=false) -> void:
	box(Rect2(rect.position+Vector2(4,6),rect.size),Color(0,0,0,.35),Color.TRANSPARENT,12)
	box(rect,Color("ede6d2") if not hidden else Color("254c59"),Color("b49a6a"),11)
	box(rect.grow(-4),Color.TRANSPARENT,Color("ccc3aa") if not hidden else Color("bca879"),8)
	if hidden:
		for y in range(int(rect.position.y+15),int(rect.end.y-9),13):draw_line(Vector2(rect.position.x+10,y),Vector2(rect.end.x-10,y),Color("688489"),2,true)
		card_suit(3,rect.get_center(),rect.size.x*.25)
		return
	var rank:int=game.Casino.rank(card)
	var name_:String={1:"A",11:"J",12:"Q",13:"K"}.get(rank,str(rank))
	var suit_:int=game.Casino.suit(card)
	var color:Color=Color("a43b40") if suit_ in [1,2] else Color("253e41")
	text(name_,rect.position+Vector2(11,32),23,color,true)
	card_suit(suit_,rect.position+Vector2(22,47),9)
	draw_set_transform(rect.end-Vector2(20,24),PI)
	draw_string(bold,Vector2(-8,6),name_,HORIZONTAL_ALIGNMENT_LEFT,-1,22,color)
	draw_set_transform(Vector2.ZERO)
	var center:=rect.get_center()+Vector2(0,3)
	if rank==1:card_suit(suit_,center,rect.size.x*.27)
	elif rank>=11:
		var plate:=Rect2(center-Vector2(rect.size.x*.25,rect.size.y*.24),Vector2(rect.size.x*.5,rect.size.y*.48))
		box(plate,color,Color("b4965e"),4)
		draw_colored_polygon(PackedVector2Array([center+Vector2(-20,-17),center+Vector2(-23,-34),center+Vector2(-9,-27),center+Vector2(0,-40),center+Vector2(10,-27),center+Vector2(23,-34),center+Vector2(20,-17)]),GOLD)
		text(name_,center+Vector2(0,20),35,Color("e8d19e"),true,true)
		card_suit(suit_,center+Vector2(0,plate.size.y*.36),10)
	else:
		var points:Array=[]
		if rank<=3:
			points=[Vector2(0,-.24),Vector2(0,.24)]
			if rank==3:points.append(Vector2.ZERO)
		else:
			var rows:Array=[-.25,.25] if rank<=5 else ([-.27,0,.27] if rank<=8 else [-.29,-.1,.1,.29])
			for x in [-.22,.22]:
				for y in rows:points.append(Vector2(x,y))
			if rank in [5,7,9]:points.append(Vector2.ZERO)
			if rank in [8,10]:points.append_array([Vector2(0,-.14),Vector2(0,.14)])
		for point in points:card_suit(suit_,center+Vector2(point.x*rect.size.x,point.y*rect.size.y),rect.size.x*.105)

func blackjack_table() -> void:
	casino_base("БЛЭКДЖЕК · ДИЛЕР СТОИТ НА 17 · ПОБЕДА 2:1 · БЛЭКДЖЕК 3:1")
	casino_felt(Rect2(281,122,956,413))
	var state:Dictionary=game.data.casino_state
	var active:bool=state.get("phase","")=="play"
	var player:Array=state.get("player",[])
	var dealer:Array=state.get("dealer",[])
	text("ДИЛЕР",Vector2(45,180),24,GOLD,true)
	text("?" if active else str(game.Casino.value(dealer)),Vector2(45,229),33,PAPER,true)
	for i in dealer.size():playing_card(int(dealer[i]),Rect2(326+i*minf(129,850.0/maxi(1,dealer.size())),133,113,150),active and i==1)
	text("ТВОИ КАРТЫ",Vector2(45,354),24,GOLD,true)
	text(str(game.Casino.value(player)),Vector2(45,402),33,PAPER,true)
	for i in player.size():playing_card(int(player[i]),Rect2(326+i*minf(129,850.0/maxi(1,player.size())),309,113,150))
	if state.get("phase","")=="done":text("%s · ВЫПЛАТА %d" % [state.message,state.payout],Vector2(640,499),22,GOLD,true,true)
	elif active:text("Ставка: %d ТГР" % state.bet,Vector2(640,499),20,MUTED,false,true)
	else:text("Выбери ставку и начни раздачу",Vector2(640,499),22,MUTED,false,true)
	if active:
		button(Rect2(326,536,255,59),"ЕЩЁ КАРТУ",Callable(game,"casino_action").bind("hit"),true)
		button(Rect2(606,536,255,59),"ХВАТИТ",Callable(game,"casino_action").bind("stand"),true)
		button(Rect2(886,536,335,59),"УДВОИТЬ",Callable(game,"casino_action").bind("double"),false,player.size()!=2 or game.data.coins<int(state.bet))
	else:
		casino_bets(545)
		button(Rect2(824,643,400,53),"РАЗДАТЬ",Callable(game,"casino_action").bind("bj_deal"),true)

func poker_table() -> void:
	casino_base("ВИДЕОПОКЕР · ЛЮБАЯ ПАРА")
	casino_felt(Rect2(79,208,1122,302))
	var state:Dictionary=game.data.casino_state
	var active:bool=state.get("phase","")=="hold"
	text("За 10 ТГР: роял 50000 · стрит-флеш 15000 · каре 7500 · фулл-хаус 3500 · флеш 2000",Vector2(640,153),17,GOLD,false,true)
	text("Стрит 1000 · тройка 500 · две пары 250 · пара 100",Vector2(640,187),17,MUTED,false,true)
	var cards:Array=state.get("cards",[])
	for i in 5:
		var rect:=Rect2(130+i*211,220,175,220)
		if cards.size()==5:playing_card(int(cards[i]),rect)
		else:playing_card(0,rect,true)
		if active:
			hits.append({"rect":rect,"action":Callable(game,"casino_action").bind("hold",i)})
			if state.held[i]:
				draw_rect(rect,GOLD,false,5)
				draw_rect(Rect2(rect.position+Vector2(0,180),Vector2(175,40)),Color("#324d37"))
				text("HOLD",rect.position+Vector2(87,208),22,GOLD,true,true)
	var message:String="Выбери карты, которые хочешь оставить" if active else ("%s · ВЫПЛАТА %d" % [state.message,state.payout] if state.get("phase","")=="done" else "Пять карт. Один обмен. Без джокеров.")
	text(message,Vector2(640,543),22,GOLD,true,true)
	casino_bets()
	button(Rect2(824,643,400,53),"ОБМЕНЯТЬ" if active else "РАЗДАТЬ",Callable(game,"casino_action").bind("draw" if active else "poker_deal"),true)

func vault_screen() -> void:
	draw_rect(game.screen_bounds,Color("10252e"))
	header("БАНК  /  ВКЛАД В ИГРОВЫХ ТУГРИКАХ")
	box(Rect2(29,139,325,404),Color("19333d"),Color("758479"),17)
	var center:=Vector2(191,319)
	draw_circle(center+Vector2(7,10),117,Color("081a22"))
	draw_circle(center,117,Color("75827e"))
	draw_circle(center,108,Color("263e46"))
	draw_arc(center,94,0,TAU,64,Color("a7b0a2"),4,true)
	for i in 12:
		var point:Vector2=center+Vector2.from_angle(i*TAU/12)*103
		draw_circle(point,4,Color("d1c191"))
	draw_circle(center,30,Color("7a8985"))
	for i in 3:
		var direction:=Vector2.from_angle(i*TAU/3+game.clock*.035)
		draw_line(center+direction*10,center+direction*61,Color("acb4a5"),10,true)
	text("ТВОЙ ВКЛАД",Vector2(191,190),22,GOLD,true,true)
	text("Вклад хранится отдельно",Vector2(191,477),15,MUTED,false,true)
	text("от кошелька двора",Vector2(191,506),15,MUTED,false,true)
	box(Rect2(385,139,410,147),Color("172f38"),Color("67786d"),15)
	box(Rect2(817,139,430,147),Color("233b37"),GOLD,15)
	text("НА ВКЛАДЕ",Vector2(408,180),18,MUTED,true)
	text(str(game.data.vault_principal),Vector2(408,245),43,PAPER,true)
	text("ГОТОВЫЙ ДОХОД",Vector2(840,180),18,GOLD,true)
	text("%.1f ТГР" % (floor(game.data.vault_interest*10)/10.0),Vector2(840,245),39,GOLD,true)
	text("Время: +2% вклада в час · до 24 часов за одно отсутствие",Vector2(392,325),17,PAPER)
	text("Бой: +3% за победу / +1% за поражение",Vector2(392,360),17,PAPER)
	text("Этаж башни: +5% / +2% · Вершина: ещё +15%",Vector2(392,395),17,PAPER)
	text("Последний боевой доход: +%.1f ТГР" % game.data.vault_last_bonus,Vector2(392,430),17,GOLD)
	text("ПОЛОЖИТЬ",Vector2(35,585),17,MUTED,true)
	text("СНЯТЬ",Vector2(35,650),17,MUTED,true)
	for i in 4:
		var amount:int=[100,500,1000,-1][i]
		var label:String="ВСЁ" if amount<0 else str(amount)
		button(Rect2(166+i*119,550,109,49),label,Callable(game,"vault_transfer").bind("deposit",amount),false,game.data.coins<(amount if amount>0 else 1))
		button(Rect2(166+i*119,615,109,49),label,Callable(game,"vault_transfer").bind("withdraw",amount),false,game.data.vault_principal<(amount if amount>0 else 1))
	button(Rect2(686,473,560,61),"ЗАБРАТЬ ДОХОД",Callable(game,"vault_claim").bind(false),true,game.data.vault_interest<1)
	button(Rect2(686,552,560,61),"ДОБАВИТЬ ДОХОД ВО ВКЛАД",Callable(game,"vault_claim").bind(true),false,game.data.vault_interest<1)
	button(Rect2(882,635,364,55),"←  РЕЖИМЫ",Callable(game,"open_screen").bind("hub"))

func casino_panel(rect:Rect2,color:Color,radius:int=14) -> void:
	box(Rect2(rect.position+Vector2(3,6),rect.size),Color(0,0,0,.45),Color.TRANSPARENT,radius)
	box(rect,color,Color("b49560"),radius)
	box(rect.grow(-5),Color.TRANSPARENT,Color("665039"),maxi(3,radius-4))
	draw_line(rect.position+Vector2(radius,3),Vector2(rect.end.x-radius,rect.position.y+3),Color("d2b078"),1,true)

func casino_chip(center:Vector2,radius:float,color:Color,label:String,selected:bool) -> void:
	draw_circle(center+Vector2(2,4),radius,Color(0,0,0,.4))
	draw_circle(center,radius+3 if selected else radius,Color("d7bd81") if selected else Color("c0b59b"))
	draw_circle(center,radius-3,color)
	for i in 8:
		var direction:=Vector2.from_angle(i*TAU/8)
		draw_line(center+direction*(radius-7),center+direction*(radius-1),Color("d7cfb6"),5,true)
	draw_arc(center,radius*.64,0,TAU,32,Color("d1c5a5"),1,true)
	if not label.is_empty():text(label,center+Vector2(0,8),20,Color("eee5ce"),true,true)

func casino_felt(rect:Rect2) -> void:
	casino_panel(rect,Color("492f25"),42)
	box(rect.grow(-11),Color("124a3b"),Color("ba9e60"),32)
	box(rect.grow(-18),Color("164f40"),Color("58735c"),26)
	for i in 16:
		var y:float=rect.position.y+26+i*(rect.size.y-52)/15
		draw_line(Vector2(rect.position.x+31,y),Vector2(rect.end.x-31,y),Color(.48,.65,.46,.025),1,true)

func districts() -> void:
	draw_rect(game.screen_bounds,Color(.025,.045,.055,.96))
	header("ГОРОД / ЧЕТЫРЕ РАЙОНА, ЧЕТЫРЕ АВТОРИТЕТА")
	for id in 4:
		var spec:Dictionary=game.City.DISTRICTS[id]
		var x:int=29+id*312
		var progress:int=game.city.progress(id)
		var open:bool=game.city.unlocked(id)
		box(Rect2(x,140,288,449),Color("1a2d32"),GOLD if progress>=4 else Color(spec.color),15)
		draw_texture_rect(game.city_textures[id],Rect2(x+10,151,268,145),false)
		for line in wrap_words(spec.name,246,17):
			text(line,Vector2(x+16,325+wrap_words(spec.name,246,17).find(line)*24),16,GOLD,true)
		text("БОСС: "+spec.boss,Vector2(x+16,390),17,PAPER,true)
		text("Побед: %d / 4" % progress,Vector2(x+16,424),16,MUTED)
		text("Первый захват: +%d ТГР" % spec.reward,Vector2(x+16,456),14,GOLD)
		text("Босс взят · реванш +120" if progress>=4 else ("Бой %d / 4" % (progress+1)),Vector2(x+16,488),14,PAPER)
		button(Rect2(x+14,516,260,53),"РЕВАНШ" if progress>=4 else ("НА РАЙОН" if open else "ЗАКРЫТО"),Callable(game,"start_district").bind(id),open,not open)
	text("Следующий район открывается после победы над боссом. Ранения сохраняются.",Vector2(33,615),15,MUTED)
	back_button()

func district_result() -> void:
	draw_rect(game.screen_bounds,Color(.02,.04,.05,.85))
	box(Rect2(277,105,726,520),Color("14262d"),GOLD,19)
	var report:Dictionary=game.result
	var id:int=int(report.district_id)
	var spec:Dictionary=game.City.DISTRICTS[id]
	text("РАЙОН НАШ!" if report.won and report.district_complete else ("ПОБЕДА" if report.won else "ОТСТУПИЛИ"),Vector2(640,170),34,GOLD,true,true)
	text(spec.place,Vector2(640,219),23,PAPER,true,true)
	text("БОЙ %d / 4 · +%d ТГР · +%d ОП" % [report.district_round,report.money,report.xp],Vector2(640,282),22,GOLD,true,true)
	text("Бонус района: +%d ТГР" % report.district_bonus,Vector2(640,333),20,PAPER,false,true)
	text("Трофей появился в гараже" if report.won and report.district_complete else "Подлечи тройку перед следующей встречей",Vector2(640,381),18,MUTED,false,true)
	button(Rect2(345,437,590,60),"КАРТА РАЙОНОВ",Callable(game,"open_screen").bind("districts"),true)
	button(Rect2(445,522,390,51),"ВО ДВОР",Callable(game,"show_yard"))

func garage() -> void:
	header("ГАРАЖ №21 / СВОИ ЛЮДИ, СВОИ ТРОФЕИ")
	for id in 6:
		var x:int=24+id*207
		var level_:int=int(game.data.garage_levels[id])
		box(Rect2(x,526,196,118),Color(.06,.10,.12,.98),Color("56685f"),10)
		var lines:=wrap_words(game.City.FURNITURE[id].name,157,14)
		for row in mini(lines.size(),2):text(lines[row],Vector2(x+10,551+row*19),13,GOLD,true)
		text("Ур. %d / 3" % level_,Vector2(x+10,596),12,MUTED)
		button(Rect2(x+8,605,180,32),"ГОТОВО" if level_>=3 else "%d ТГР +" % game.city.furniture_price(id),Callable(game,"buy_garage").bind(id),level_<3,level_>=3)
	button(Rect2(25,660,220,42),"← ВО ДВОР",Callable(game,"show_yard"))
	text("Трофеи районов — на стене. Обстановка гаража сохраняется.",Vector2(300,687),16,MUTED)

func encounter() -> void:
	draw_rect(game.screen_bounds,Color(.02,.04,.05,.96))
	header("ВЫЛАЗКА / ПАЦАН ЖДЁТ РЕШЕНИЯ")
	var job:Dictionary={}
	for candidate in game.data.jobs:
		if int(candidate.id)==game.encounter_job:job=candidate
	if job.is_empty():
		button(Rect2(400,330,480,60),"НАЗАД К ВЫЛАЗКАМ",Callable(game,"open_screen").bind("expeditions"))
		return
	var event:Dictionary=game.City.ENCOUNTERS[int(job.encounter)]
	box(Rect2(170,151,940,455),Color("1c3034"),GOLD,20)
	portrait(int(job.hero),Vector2(205,186),87)
	text(event.title,Vector2(330,228),27,GOLD,true)
	var lines:=wrap_words(event.story,825,22)
	for line in lines.size():text(lines[line],Vector2(207,298+line*34),21,PAPER)
	for option in 2:
		button(Rect2(207,402+option*79,866,60),event.choices[option],Callable(game,"choose_event").bind(option),option==0)
	text("Награда добавится к добыче. Получишь её при возвращении бойца.",Vector2(640,648),18,MUTED,false,true)
	button(Rect2(30,666,250,40),"РЕШУ ПОЗЖЕ",Callable(game,"open_screen").bind("expeditions"))

func highlight_screen() -> void:
	draw_rect(Rect2(0,0,1280,83),Color(.025,.045,.055,.96))
	draw_rect(Rect2(0,620,1280,100),Color(.025,.045,.055,.96))
	text("РЕШАЮЩИЙ МОМЕНТ",Vector2(36,51),28,GOLD,true)
	text("ПОВТОР · ×0.4",Vector2(36,676),21,PAPER,true)
	button(Rect2(962,645,280,51),"К РЕЗУЛЬТАТУ →",Callable(game,"end_highlight"),true)

var belt_index:=0
func show_belts() -> void:
	belt_index=0
	game.open_screen("belts")

func next_belt(count:int) -> void:
	belt_index=(belt_index+1)%count

func draw_belt(x:float,y:float,serial:int) -> void:
	var c:Color=[Color("e8b961"),Color("c5d5d9"),Color("df9668")][posmod(serial-1,3)]
	box(Rect2(x-200,y-32,400,64),Color("322b2a"),c.darkened(.48),25)
	for dx in [-123,123]:box(Rect2(x+dx-24,y-26,48,52),c.darkened(.38),c,10)
	var sides:=6+2*posmod(serial,3)
	for ring in 3:
		var points:=PackedVector2Array()
		for i in sides:
			var angle:=TAU*i/sides
			points.append(Vector2(x+cos(angle)*(91-ring*8),y+sin(angle)*(62-ring*6)))
		draw_colored_polygon(points,[c,c.darkened(.49),c][ring])
	text(str(serial),Vector2(x,y+12),32,Color("3b3029"),true,true)

func league_screen() -> void:
	draw_rect(game.screen_bounds,Color("112027"))
	var run:Dictionary=game.data.league
	var id:int=game.active_selected
	if game.mode=="belts":
		header("ПОЯСА  /  "+Data.hero_name(id))
		var items:Array=game.data.belts.get(str(id),[])
		if items.is_empty():text("Первый пояс ждёт победы в финале",Vector2(640,340),29,PAPER,true,true)
		else:
			var item:Dictionary=items[belt_index%items.size()]
			draw_belt(640,292,int(item.serial))
			text(item.title,Vector2(640,434),34,GOLD,true,true)
			if items.size()>1:button(Rect2(445,490,390,60),"СЛЕДУЮЩИЙ ПОЯС",Callable(self,"next_belt").bind(items.size()))
		button(Rect2(32,640,285,56),"←  БОЙЦЫ",Callable(game,"open_screen").bind("roster"))
		return
	header("ТУРНИР  /  ЛИЧНЫЙ ЗАЧЁТ")
	if not run.is_empty():id=int(run.hero)
	portrait(id,Vector2(110,194),130)
	text(Data.hero_name(id),Vector2(272,248),35,PAPER,true)
	text(Data.HEROES[id].style,Vector2(274,289),20,GOLD)
	draw_belt(929,244,int(run.get("serial",game.data.season+1)))
	text(run.get("title","Следующий чемпионский пояс"),Vector2(929,355),22,GOLD,true,true)
	for i in 3:
		var r:=Rect2(59+i*392,408,370,102)
		box(r,Color("213237"),GOLD if i==int(run.get("round",0)) else MUTED)
		text(["Четвертьфинал","Полуфинал","Финал"][i],r.position+Vector2(17,35),23,PAPER,true)
		text(Data.hero_name(int(run.rivals[i])) if not run.is_empty() else "Жеребьёвка при входе",r.position+Vector2(17,76),17,GOLD)
	if run.is_empty():button(Rect2(60,540,366,60),"СМЕНИТЬ БОЙЦА",Callable(self,"cycle_hero"))
	button(Rect2(816,540,414,60),"ВЫЙТИ НА РИНГ",Callable(game,"league_fight"),true,not game.data.is_open(id))
	back_button()

func control_settings() -> void:
	draw_rect(game.screen_bounds,Color("#121f29"))
	var cfg=game.controls
	button(Rect2(850,33,346,55),"РАССТАВИТЬ КНОПКИ",func():game.mode="layout")
	text("УПРАВЛЕНИЕ",Vector2(90,82),36,GOLD,true)
	text("Выбери раскладку. Её можно поменять перед следующим боем.",Vector2(90,129),20,PAPER)
	for i in 2:
		button(Rect2(90+i*540,170,505,69),["КРЕСТОВИНА","АНАЛОГОВЫЙ СТИК"][i],Callable(game,"select_pad").bind(i==1),cfg.option("stick",false)==(i==1))
	var rows=[["Размер","size",[.8,1.0,1.15],1.0],["Прозрачность","alpha",[.4,.65,.9],.65],["Чувствительность","sensitivity",[.75,1.0,1.4],1.0],["Высота","offset",[-32,0,32],0],["Сторона движения","swap",[false,true],false],["Добивалити ИИ","finish",[0,1,2,3],0]]
	for i in rows.size():
		var row=rows[i]
		var y=273+i*65
		text(row[0],Vector2(90,y+32),20,PAPER,true)
		for k in row[2].size():
			var value=row[2][k]
			var label=str(value)
			if row[1]=="finish":label=cfg.POLICIES[k]
			elif row[1]=="swap":label=["Слева","Справа"][k]
			elif row[1]=="offset":label=["Выше","Центр","Ниже"][k]
			else:label="%d%%" % roundi(value*100)
			button(Rect2(430+k*184,y,171,47),label,Callable(cfg,"change").bind(row[1],value),cfg.option(row[1],row[3])==value)

func draw_controls() -> void:
	var cfg=game.controls
	var center:Vector2=cfg.center()
	var radius:float=cfg.radius()
	var shade=Color(.10,.16,.20,cfg.option("alpha",.65))
	draw_circle(center,radius,shade,true,-1,true)
	if cfg.option("stick",false):
		draw_circle(center+cfg.axis*radius*.55,radius*.34,Color("b19868"),true,-1,true)
	else:
		for pair in [[Vector2.LEFT,"←"],[Vector2.RIGHT,"→"],[Vector2.UP,"↑"],[Vector2.DOWN,"↓"]]:
			text(pair[1],center+pair[0]*radius*.66+Vector2(0,7),23,PAPER,true,true)
	for i in 5:
		var pos=cfg.action_center(i)
		draw_circle(pos,radius*.60,shade,true,-1,true)
		text(["Рука ↑","Рука ↓","Нога ↑","Нога ↓","Спец"][i],pos+Vector2(0,6),17,GOLD,true,true)
		if game.mode=="layout":continue
		hits.append({"rect":Rect2(pos-Vector2.ONE*radius*.63,Vector2.ONE*radius*1.26),"action":Callable(game,"manual_hit").bind(["arm_high","arm_low","leg_high","leg_low","special"][i])})

func roulette_table()->void:
	casino_base("ЕВРОПЕЙСКАЯ РУЛЕТКА")
	var state:Dictionary=game.data.casino_state
	var spinning:bool=state.get("phase")=="spin"
	var number:=int(state.get("number",0))
	var t:=clampf(game.spin_elapsed/2.4,0,1) if spinning else 1.0
	var offset:=TAU*2*pow(1-t,2)
	var center:=Vector2(239,334)
	var pocket:=TAU/37
	draw_circle(center,192,Color("#694628"))
	for i in 37:
		var angle:float=i*pocket+offset
		var color:=Color("#35654d") if i==0 else (Color("#963631") if i%2 else Color("#232627"))
		draw_arc(center,153,angle-pocket*.49,angle+pocket*.49,5,color,53,true)
		var pos:=center+Vector2.from_angle(angle)*156
		text(str(game.Casino.WHEEL[i]),pos+Vector2(0,5),13,PAPER,true,true)
	draw_circle(center,98,Color("#413326"))
	var ball_angle:float=game.Casino.WHEEL.find(number)*pocket-TAU*4*pow(1-t,2)
	draw_circle(center+Vector2.from_angle(ball_angle)*(128+52*(1-t)),7,Color.IVORY)
	var spot:int=int(state.get("spot",0)) if spinning else game.roulette_spot
	for i in 46:
		var rect:Rect2
		var label:String
		if i<=36:
			rect=Rect2(481+(i%10)*75,165+(i/10)*55,70,49)
			label=str(i)
		else:
			rect=Rect2(481+((i-37)%5)*149,394+((i-37)/5)*53,142,46)
			label=game.Casino.OUTSIDE[i-37]
		button(rect,label,Callable(game,"roulette_pick").bind(i),spot==i,spinning)
	if state.get("phase")=="done":text("Выпало %d · Выплата %d ТГР"%[number,state.payout],Vector2(840,550),21,GOLD,true,true)
	casino_bets()
	button(Rect2(830,643,390,52),"КРУТИТЬ",Callable(game,"casino_action").bind("roulette"),true,spinning)

func growth_screen()->void:
	draw_rect(game.screen_bounds,Color("#152128"))
	var id:int=game.active_selected
	var fighter:Dictionary=game.data.fighters[id]
	header("СПЕЦПРИЁМЫ · "+Data.hero_name(id))
	portrait(id,Vector2(45,115),72)
	text(Data.Dev.TITLES[Data.Dev.RANK[id]],Vector2(145,162),23,Color(Data.Dev.COLORS[Data.Dev.RANK[id]]))
	for n in 3:
		var level:int=fighter.levels[n]
		var power:=0.0
		for step in game.Specials.variant_sequence(id,n):power+=step.power
		var y:=210+n*100
		text(game.Specials.VARIANTS[id][n].name,Vector2(40,y+22),20,PAPER,true)
		text("Ур. %d/%d   ·   Базовый урон %.1f"%[level,Data.Dev.CAP,power*game.data.attack(id)*Data.Dev.factor(level)],Vector2(40,y+54),18,MUTED)
		button(Rect2(595,y,316,58),"МАКСИМУМ" if level==Data.Dev.CAP else "УЛУЧШИТЬ · %d ТГР"%Data.Dev.cost(level),Callable(self,"upgrade_selected").bind(id,n),true,level==Data.Dev.CAP or not game.data.is_open(id))
		button(Rect2(930,y,300,58),"ДЕМОНСТРАЦИЯ",Callable(self,"demo_selected").bind(id,n))
	text(Data.Dev.ITEM[id]+"  ·  +3% атаки",Vector2(45,555),22,GOLD)
	button(Rect2(700,515,530,60),("Снять" if fighter.wear else "Надеть") if fighter.personal else "Вылазка бойца или чёрный рынок",Callable(self,"wear_personal").bind(id),false,not fighter.personal)
	button(Rect2(45,625,280,55),"К БОЙЦАМ",func():game.mode="roster")

func demo_selected(id:int,n:int)->void:
	game.dojo_hero=id
	game.start_dojo(n)
func wear_personal(id:int)->void:game.toast(game.data.personal_item(id,false))
func upgrade_selected(id:int,n:int)->void:game.toast(game.data.upgrade_move(id,n))

func dojo_setup()->void:
	draw_rect(game.screen_bounds,Color("#162329"))
	header("ТРЕНИРОВОЧНАЯ ПЛОЩАДКА")
	for side in 2:
		var id:int=game.dojo_hero if side==0 else game.dojo_enemy
		var x:=80+side*610
		text("Твой боец" if side==0 else "Соперник",Vector2(x,150),22,GOLD)
		portrait(id,Vector2(x+165,172),115)
		text(Data.hero_name(id),Vector2(x+225,326),21,PAPER,true,true)
		button(Rect2(x,190,105,65),"←",Callable(self,"dojo_cycle").bind(side,-1))
		button(Rect2(x+350,190,105,65),"→",Callable(self,"dojo_cycle").bind(side,1))
	button(Rect2(60,380,550,66),"Арена · "+["Зал","Двор","Район I","Район II","Район III","Район IV"][game.dojo_arena],func():game.dojo_arena=(game.dojo_arena+1)%6)
	button(Rect2(660,380,550,66),"Соперник · "+["Стоит","Блокирует","Атакует"][game.dojo_behavior],func():game.dojo_behavior=(game.dojo_behavior+1)%3)
	button(Rect2(60,480,550,66),"Ручное управление" if game.dojo_manual else "Автобой",func():game.dojo_manual=not game.dojo_manual)
	button(Rect2(660,480,550,66),"НА ПЛОЩАДКУ",Callable(game,"start_dojo"),true)
	back_button()

func dojo_cycle(side:int,delta:int)->void:
	if side==0:game.dojo_hero=posmod(game.dojo_hero+delta,Data.HEROES.size())
	else:game.dojo_enemy=posmod(game.dojo_enemy+delta,Data.HEROES.size())
