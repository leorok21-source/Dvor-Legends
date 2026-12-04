extends RefCounted
const FIRST_SUIT:=7
const LAST_SUIT:=18
const FIRST_COMBAT:=68
const SUITS=[
 ["Бирюзовая волна","398684","353453","dccef3"],["Бордо","88434d","44323f","ece5d3"],
 ["Олимпиец","3862a5","243b67","f2c454"],["Лесной клуб","456249","34443a","e3ddbe"],
 ["Асфальт","47474e","38383d","cf514e"],["Регата","d4d7cc","24374d","49596b"],
 ["Сирень","735874","403447","c4a5cf"],["Медный круг","355966","2b4049","d19159"],
 ["Сафари","ae9d76","60684c","f0d59e"],["Ночной экспресс","373d58","34334e","68c8c3"],
 ["Лимитка · Бронза","886d45","564735","e4bb76"],["Лимитка · Иней","9baebd","404c60","bcecf4"]]
const ORDINARY=["Цепь панцирная","Цепь якорная","Часы с кожаным ремешком","Часы хромограф","Перстень с ониксом","Перстень с янтарём","Дымчатые авиаторы","Очки в медной оправе","Кепка виноградная","Кепка джинсовая","Плетёный браслет","Медный браслет","Ремень с овальной пряжкой","Полосатый напульсник","Махровый напульсник"]
const COMBAT=["Когти зверя","Молот громовержца","Перчатка космоса","Круглый щит","Кибернетическая рука","Перчатка с лезвиями","Огненные наручи","Энергетический клинок","Механический кулак","Меч за спиной","Клинок жидкого металла","Длинные когти зверя","Костяные когти","Энергетические когти","Катана","Две катаны","Меч викинга","Меч крестоносца","Ледяной меч","Огненный меч","Световой меч","Два энергетических клинка","Боевой топор","Топор громовержца","Кувалда","Булава","Кинжал","Два кинжала","Нунчаки","Боевой шест","Сай","Тонфа","Металлическая труба","Бейсбольная бита","Монтировка","Коса","Мачете","Средневековый щит","Демоническая перчатка","Ледяные кулаки","Электрические наручи","Кибернетические наручи","Кастеты","Круглый энергетический щит","Декоративный револьвер","Декоративный плазменный пистолет"]
const SLOTS=["neck","neck","wrist","wrist","ring","ring","eyes","eyes","head","head","wrist","wrist","belt","wrist","wrist"]

static func suit(id:int)->Dictionary:
	var row:Array=SUITS[id-FIRST_SUIT]
	return {"name":row[0],"kind":"track","top":row[1],"pants":row[2],"trim":row[3],"hat":"none","band":"","shoe":"black","price":550+(id-FIRST_SUIT)*65}

static func open(now:Dictionary,market:bool)->bool:
	return int(now.weekday) in [2,5] if market else int(now.hour)>=7 and int(now.hour)<22

static func countdown(now:Dictionary,market:bool)->String:
	var seconds:int=int(now.hour)*3600+int(now.minute)*60+int(now.second)
	if market:
		var days:=1
		while (int(now.weekday)+days)%7 not in [2,5]:days+=1
		seconds=days*86400-seconds
	else:seconds=posmod(7*3600-seconds,86400)
	return "До открытия %d ч %02d мин"%[seconds/3600,(seconds%3600+59)/60] if seconds%3600<3541 else "До открытия %d ч"%[seconds/3600+1]

static func stock(now:Dictionary)->Array:
	var day:=int(Time.get_unix_time_from_datetime_dict(now)/86400)
	var cycle:=int((day+3)/7)*2+(1 if int(now.weekday)==5 else 0)
	return [["outfit",17+posmod(cycle,2)],["outfit",7+posmod(cycle*3,10)],["accessory",FIRST_COMBAT+posmod(cycle,COMBAT.size())],["accessory",FIRST_COMBAT+posmod(cycle+int(COMBAT.size()/2.0),COMBAT.size())],["accessory",53+posmod(cycle*7,15)]]
