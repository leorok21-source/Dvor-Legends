class_name YardData
extends RefCounted

const Looks=preload("res://scripts/looks.gd")
var adult_text:=false
var pending_station:Dictionary={}
var offer:Dictionary={}
var speaker_volume:=.65
const Dev=preload("res://scripts/development.gd")
const Trade=preload("res://scripts/trade.gd")
var trading_clock:Callable=Time.get_datetime_dict_from_system
var casino_state:Dictionary={}
const HEROES := [
	{"id":"syava", "name":"Сява", "style":"Рукопашник", "color":"2874ba", "unlock":0, "hp":136, "atk":14.0, "speed":1.0, "bio":"Прёт вперёд, давит сериями и бьёт по корпусу."},
	{"id":"vovan", "name":"Вован", "style":"Каратист", "color":"c4403b", "unlock":5, "hp":142, "atk":15.0, "speed":1.05, "bio":"Держит дистанцию. Встречает прямыми и точными ударами ног."},
	{"id":"leha", "name":"Лёха", "style":"Кикбоксёр", "color":"242831", "unlock":10, "hp":150, "atk":16.5, "speed":1.08, "bio":"Связывает бокс с лоу-киками, коленями и ударами в голову."},
	{"id":"kolyan", "name":"Колян", "style":"Боксёр", "color":"d0d2cd", "unlock":15, "hp":154, "atk":17.5, "speed":1.17, "bio":"Нырки, работа по этажам, быстрые двойки и контратаки."},
	{"id":"zhora", "name":"Жора", "style":"Самбист", "color":"282a31", "unlock":20, "hp":178, "atk":18.0, "speed":0.91, "bio":"Сближается, цепляет ноги и проводит броски через бедро."},
	{"id":"ruslan", "name":"Руслан", "style":"Тхэквондист", "color":"717b85", "unlock":25, "hp":158, "atk":19.5, "speed":1.12, "bio":"Быстрые высокие удары, развороты и длинные комбинации ногами."},
	{"id":"miha", "name":"Миха", "style":"Тайский бокс", "color":"64866a", "unlock":30, "hp":185, "atk":20.0, "speed":1.03, "bio":"Жёсткие лоу-кики, локти и колени в ближнем бою."},
	{"id":"kostyan", "name":"Костян", "style":"Кудо", "color":"ad8151", "unlock":35, "hp":188, "atk":21.0, "speed":1.02, "bio":"Сочетает удары, захваты, подсечки и короткие серии."},
	{"id":"pasha", "name":"Паша", "style":"Сават", "color":"78648e", "unlock":40, "hp":170, "atk":22.0, "speed":1.18, "bio":"Подвижный технарь. Стопы, смена дистанции и встречные удары."},
	{"id":"dimon", "name":"Димон", "style":"Кикбоксинг", "color":"66806d", "unlock":0, "hp":115, "atk":10.5, "speed":0.95, "guest":true, "bio":"Прямые, лоу-кики и удары ногой в корпус. Стартовый напарник."},
	{"id":"ryzhiy", "name":"Рыжий", "style":"Любитель бокса", "color":"ab794b", "unlock":0, "hp":112, "atk":11.0, "speed":1.0, "guest":true, "bio":"Стартовый напарник. Бережёт голову, любит встречный прямой."},
	{"id": "stepa", "name": "Мент Стёпа", "style": "Задержание", "color": "647383", "unlock": 45, "hp": 168, "atk": 16.2, "speed": 1.0, "hire": 1200, "bio": "Захват запрещает замену на 4 секунды."},
	{"id": "stepanych", "name": "Степаныч", "style": "Силовой напор", "color": "c7a535", "unlock": 50, "hp": 210, "atk": 18.0, "speed": 0.78, "hire": 1000, "bio": "Меньше оглушается. Спецприём — удар плечом."},
	{"id": "sidor", "name": "Сидорович", "style": "Пьяный маятник", "color": "6e745d", "unlock": 55, "hp": 148, "atk": 16.0, "speed": 1.02, "hire": 800, "bio": "Уклон даёт контрудар, но расходует выносливость."},
	{"id": "boris", "name": "Борис Ли", "style": "Джит-кун-до", "color": "c8c9b9", "unlock": -1, "hp": 164, "atk": 18.2, "speed": 1.17, "hire": 1800, "paid_only": true, "bio": "Опережающий кулак. Три случайных спецприёма."},
	{"id": "izya", "name": "Изя Манович", "style": "Вин Чун", "color": "24272d", "unlock": -1, "hp": 174, "atk": 17.5, "speed": 1.16, "hire": 1800, "paid_only": true, "bio": "Центральная линия, короткие серии и низкая стойка."},
	{"id": "chuck", "name": "Чак Норкин", "style": "Карате", "color": "2e3036", "unlock": -1, "hp": 190, "atk": 19.0, "speed": 1.01, "hire": 1700, "paid_only": true, "bio": "Широкая стойка, развороты и встречные удары ногами."},
	{"id": "steven", "name": "Стивен «С крыши» Сигал", "short": "Стивен Сигал", "style": "Айкидо", "color": "252e32", "unlock": -1, "hp": 202, "atk": 17.7, "speed": 0.96, "hire": 1700, "paid_only": true, "bio": "Открытые ладони, перехваты, заломы и броски."},
	{"id": "grigor", "name": "Хроник Григор", "style": "ММА · левша", "color": "427f59", "unlock": -1, "hp": 180, "atk": 19.1, "speed": 1.1, "hire": 2200, "paid_only": true, "bio": "Левосторонняя стойка, встречный левый, работа по этажам."},
	{"id": "stath", "name": "Женя Статхович", "style": "Ближний бой", "color": "414950", "unlock": -1, "hp": 183, "atk": 18.9, "speed": 1.12, "hire": 2200, "paid_only": true, "bio": "Короткий бокс, локти, колени и перехваты."},
	{"id": "artur", "name": "Артур Шварцененко", "style": "Стальной напор", "color": "687d80", "unlock": -1, "hp": 238, "atk": 21.5, "speed": 0.78, "hire": 2800, "paid_only": true, "bio": "Тяжёлые прямые, молот и силовые захваты."},
	{"id": "boyki", "name": "Юра Бойкий", "style": "Акробатическое ММА", "color": "574e48", "unlock": -1, "hp": 192, "atk": 20.2, "speed": 1.13, "hire": 2500, "paid_only": true, "bio": "Прыжки, развороты, локти и мощные удары ногами."},
	{"id": "chan", "name": "Женя Чан", "style": "Пьяный мастер", "color": "717e83", "unlock": -1, "hp": 171, "atk": 17.9, "speed": 1.18, "hire": 2300, "paid_only": true, "bio": "Маятник, обманные ладони и неожиданные подсечки."},
	{"id": "marik", "name": "Марик Дамасскис", "style": "Капоэйра", "color": "d0cbb4", "unlock": -1, "hp": 175, "atk": 19.4, "speed": 1.16, "hire": 2400, "paid_only": true, "bio": "Джинга, мейя-луа, ау и растейра."},
	{"id": "denis", "name": "Денис Трухер", "style": "Уличный силовой бой", "color": "775a43", "unlock": -1, "hp": 207, "atk": 20.4, "speed": 0.91, "hire": 2300, "paid_only": true, "bio": "Плотный блок, удары по корпусу и тяжёлые хуки."},
	{"id": "kin", "name": "Кин Рувез", "style": "Кино-кунг-фу", "color": "273d3c", "unlock": -1, "hp": 178, "atk": 18.8, "speed": 1.17, "hire": 2500, "paid_only": true, "bio": "Перехваты, быстрые серии, ладони и развороты."},
	{"id": "rurik", "name": "Миха Рюрик", "style": "Профессиональный бокс", "color": "7b5f4a", "unlock": -1, "hp": 206, "atk": 20.8, "speed": 0.95, "hire": 2600, "paid_only": true, "bio": "Тяжёлый боксёр. Серии по корпусу, плотный прессинг и силовой обмен."},
	{"id": "varenberg", "name": "Женя Клод Варенберг", "style": "Кикбоксинг", "color": "b34238", "unlock": -1, "hp": 188, "atk": 20.1, "speed": 1.14, "hire": 2800, "paid_only": true, "bio": "Развороты, высокие удары, шпагатные финты и кинематографичный темп."},
	{"id": "patrickov", "name": "Роберт с Патриков", "style": "Жидкий металл", "color": "8a98a2", "unlock": -1, "hp": 214, "atk": 20.6, "speed": 1.02, "hire": 3200, "paid_only": true, "bio": "Холодный преследователь. Острые контры, таран и нечеловеческая стойкость."},
	{"id": "shantsun", "name": "Шан Цун", "style": "Магия душ", "color": "c5a35c", "unlock": -1, "hp": 184, "atk": 21.2, "speed": 1.05, "hire": 3500, "paid_only": true, "bio": "Колдун. Давит магическими сериями, призрачным пламенем и похищением души."}, 
	{"id":"ninja","name":"Ниндзя","style":"Теневой бой","color":"344557","unlock":-1,"hp":155,"atk":17.5,"speed":1.25,"hire":1900,"paid_only":true,"bio":"Держит дистанцию сюрикеном и исчезает в дыму."},
	{"id":"alkash","name":"Алкаш","style":"Шаткая стойка","color":"826c60","unlock":25,"hp":162,"atk":15.2,"speed":.98,"hire":700,"bio":"Бывший грузчик. Сбивает ритм коротким шагом и тяжёлым плечом."},
{"id":"bolo","name":"Болонов Йевгений","style":"Силовое кунг-фу","color":"8e4239","unlock":-1,"hp":226,"atk":21.2,"speed":0.88,"hire":2800,"paid_only":true,"bio":"Силовое кунг-фу. Три случайных спецприёма."},
{"id":"hardy","name":"Антон Тяж","style":"ММА и силовая борьба","color":"526a60","unlock":-1,"hp":207,"atk":20.1,"speed":0.98,"hire":2600,"paid_only":true,"bio":"ММА и силовая борьба. Три случайных спецприёма."},
{"id":"roberts","name":"Эдик Брозерс","style":"Карате и кикбоксинг","color":"9a8171","unlock":-1,"hp":176,"atk":18.8,"speed":1.1,"hire":2200,"paid_only":true,"bio":"Карате и кикбоксинг. Три случайных спецприёма."},
{"id":"diesel","name":"Витя Бенз","style":"Уличный силовой бой","color":"77796a","unlock":-1,"hp":219,"atk":20.8,"speed":0.91,"hire":2700,"paid_only":true,"bio":"Уличный силовой бой. Три случайных спецприёма."},
{"id":"adkins","name":"Стас Едкий","style":"Акробатический кикбоксинг","color":"495d70","unlock":-1,"hp":188,"atk":20.3,"speed":1.16,"hire":2800,"paid_only":true,"bio":"Акробатический кикбоксинг. Три случайных спецприёма."},
{"id":"stallone","name":"Слава Сталёнов","style":"Бокс и армейский ближний бой","color":"866b51","unlock":-1,"hp":205,"atk":20,"speed":0.96,"hire":2700,"paid_only":true,"bio":"Бокс и армейский ближний бой. Три случайных спецприёма."},
{"id":"lundgren","name":"Долгий Лёндрик","style":"Кёкусинкай и тяжёлый кикбоксинг","color":"617689","unlock":-1,"hp":217,"atk":21.1,"speed":0.94,"hire":2800,"paid_only":true,"bio":"Кёкусинкай и тяжёлый кикбоксинг. Три случайных спецприёма."},
{"id":"ja","name":"Толя Джа","style":"Муай-тай","color":"9b704d","unlock":-1,"hp":173,"atk":19.4,"speed":1.18,"hire":2500,"paid_only":true,"bio":"Муай-тай. Три случайных спецприёма."},
{"id":"jet","name":"Женя Литой","style":"Ушу и саньда","color":"64716b","unlock":-1,"hp":169,"atk":19,"speed":1.23,"hire":2600,"paid_only":true,"bio":"Ушу и саньда. Три случайных спецприёма."},
{"id":"snipes","name":"Вася Снайперс","style":"Карате и капоэйра","color":"383b46","unlock":-1,"hp":185,"atk":19.8,"speed":1.15,"hire":2700,"paid_only":true,"bio":"Карате и капоэйра. Три случайных спецприёма."},
{"id":"docent","name":"Доцент","style":"Тюремная рукопашка","color":"504f4b","unlock":1,"hp":179,"atk":15,"speed":1,"bio":"Тюремная рукопашка","hire":0},
{"id":"fomich","name":"Фомич","style":"Контрбокс","color":"352f2b","unlock":1,"hp":184,"atk":16,"speed":1.05,"bio":"Контрбокс","hire":0},
{"id":"general","name":"Генерал Расторгуйкин","style":"Полицейская рукопашка","color":"465249","unlock":1,"hp":188,"atk":16,"speed":1,"bio":"Полицейская рукопашка","hire":0},
{"id":"guardboss","name":"Шкаф","style":"Тяжёлая рукопашка","color":"242426","unlock":999,"hp":210,"atk":18,"speed":0.84,"bio":"Тяжёлая рукопашка","hire":0},
{"id":"deputy","name":"Народный депутат","style":"Грязный бокс","color":"921f4c","unlock":999,"hp":192,"atk":17,"speed":0.94,"bio":"Грязный бокс","hire":0},
{"id":"cybercop","name":"Робомусор","style":"Механический патруль","color":"485867","hp":197,"atk":16,"speed":0.82,"bio":"Сверяет прицел и методично сокращает дистанцию.","unlock":1,"hire":0},
{"id":"drone","name":"Дрон Пул","style":"Акробатика наёмника","color":"912d42","hp":159,"atk":14,"speed":1.23,"bio":"Две катаны. Одной неудобно показывать кавычки.","unlock":1,"hire":0},
{"id":"fedya","name":"Федя Хибара","style":"Штурмовой бокс","color":"403b39","hp":184,"atk":16,"speed":1.02,"bio":"Держит соперника в тесном углу.","unlock":1,"hire":0},
{"id":"lex","name":"Лекс Блэйдов","style":"Ночное фехтование","color":"443849","hp":171,"atk":15,"speed":1.13,"bio":"Знает, когда погаснет каждый фонарь в районе.","unlock":1,"hire":0},
{"id":"maks","name":"Макс Кувалда","style":"Силовой натиск","color":"73614b","hp":202,"atk":17,"speed":0.79,"bio":"После его смены петли на дверях клуба меняют парами.","unlock":1,"hire":0}
]
var vault_principal:=0
var vault_interest:=0.0
var vault_checked:=0.0
var vault_last_bonus:=0.0
var city_progress:Array=[0,0,0,0]
var garage_levels:Array=[0,0,0,0,0,0]
var highlights_enabled:=true
var league:Dictionary={}
var belts:Dictionary={}
var season:=0
var battery_saver:=false
var coins := 240
var completed := 0
var player_level := 1
var xp := 0
var unlocked_ids: Array = [0,9,10]
var music_volume := 0.65
var effects_volume := 0.85
var voices_enabled := true
var wins := 0
var losses := 0
var team: Array = [0,9,10]
var selected := 0
var fighters: Array = []
var yard_level := 0
var music := false
var sound := true
var last_rest := 0.0
var test_mode := false
var saved_at := 0.0
var save_path: String="user://yard-save.json"
var inventory: Dictionary={"pie":0,"beer":6,"cigs":2,"seeds":2,"parts":0}
var costume_drops: Array=[]
var jobs: Array=[]
var expedition_history:Array=[]
var job_serial:=0
var bank_level:=1
var bank_balance:=0.0
var bank_checked:=0.0
var tower_run: Dictionary={}
var tower_records: Array=[0,0,0,0,0,0]
var tower_clears: Array=[0,0,0,0,0,0]
const TOWERS: Array=[
 {"name":"ПАНЕЛЬКА","floors":5,"unlock":1,"difficulty":0,"bonus":2000},
 {"name":"ВЫСОТКА","floors":10,"unlock":5,"difficulty":7,"bonus":5000},
 {"name":"АВТОРИТЕТЫ","floors":15,"unlock":10,"difficulty":14,"bonus":10000},
 {"name":"ВЫЖИВАНИЕ","floors":10,"unlock":1,"difficulty":0,"bonus":5000,"survival":true},
 {"name":"ЦИТАДЕЛЬ","floors":14,"unlock":10,"difficulty":24,"bonus":3000,"hard":true},
 {"name":"БАШНЯ ВРЕМЕНИ","floors":20,"unlock":1,"difficulty":20,"bonus":6000}]
const ROUTES: Array=[
 {"name":"ГАРАЖИ","description":"Тугрики, детали, одежда","color":"7a8e81"},
 {"name":"РЫНОК","description":"Пиво, семки, сигареты","color":"ba9d6d"},
 {"name":"СТАРЫЙ СПОРТЗАЛ","description":"Костюмы, семки, тугрики","color":"838aaa"},
{"name": "ЗАБРОШЕННЫЙ ЗАВОД", "description": "Медь из щитовой", "event": "Нашёл связку ключей от электроцеха.", "seconds": 480, "item": "parts", "amount": 4, "color": "938568"},
{"name": "ВОКЗАЛ", "description": "Багаж и забытые вещи", "event": "Носильщик показал невостребованный чемодан.", "seconds": 180, "item": "coins", "amount": 95, "color": "938568"},
{"name": "СТРОЙКА", "description": "Запасы бригады", "event": "Прораб отдал ящик за помощь с разгрузкой.", "seconds": 360, "item": "parts", "amount": 3, "color": "938568"},
{"name": "ПОДПОЛЬНАЯ КАЧАЛКА", "description": "Экипировка боксёров", "event": "Выиграл спор у дежурного тренера.", "seconds": 420, "item": "gear", "amount": 1, "color": "938568"},
{"name": "НОЧНОЙ КЛУБ", "description": "Гардероб после закрытия", "event": "Гардеробщик нашёл жетон без хозяина.", "seconds": 600, "item": "gear", "amount": 1, "color": "938568"},
{"name": "КОМИССИОННЫЙ МАГАЗИН", "description": "Уценённая одежда", "event": "Хозяйка вынесла куртку с целой молнией.", "seconds": 300, "item": "costume", "amount": 1, "color": "938568"},
{"name": "ОСОБНЯК АВТОРИТЕТА", "description": "Хозяйский тайник", "event": "За картиной обнаружился конверт.", "seconds": 1100, "item": "coins", "amount": 380, "color": "938568"},
{"name": "КИНОСТУДИЯ", "description": "Костюмы со съёмок", "event": "Костюмер дал примерить дублёрский наряд.", "seconds": 900, "item": "costume", "amount": 1, "color": "938568"},
{"name": "ПРОМЫШЛЕННАЯ ЗОНА", "description": "Запчасти у проходной", "event": "Сторож променял подшипники на новости.", "seconds": 720, "item": "parts", "amount": 7, "color": "938568"},
{"name": "ЗАБРОШЕННЫЙ СКЛАД", "description": "Ящики снабжения", "event": "На антресолях уцелела коробка провизии.", "seconds": 520, "item": "seeds", "amount": 4, "color": "938568"},
{"name": "АВТОБАЗА", "description": "Ремкомплекты водителей", "event": "Диспетчер отдал списанный инструмент.", "seconds": 390, "item": "parts", "amount": 5, "color": "938568"},
{"name": "СТАРЫЙ УНИВЕРМАГ", "description": "Остатки коллекции", "event": "В витрине сохранился манекен в костюме.", "seconds": 650, "item": "costume", "amount": 1, "color": "938568"},
{"name": "ПОДВАЛЫ РАЙОНА", "description": "Тайники жильцов", "event": "За трубой отопления звякнула мелочь.", "seconds": 150, "item": "coins", "amount": 65, "color": "938568"}]
const DURATIONS: Array=[60,300,1200,3600]


func _init() -> void:
	bank_checked=Time.get_unix_time_from_system()
	vault_checked=bank_checked
	for h in HEROES:
		fighters.append({"hp": float(h.hp), "levels":[1,1,1],"personal":false,"wear":false,"stance_mode":1, "train":0, "outfit":0, "owned_outfits":([0,1,2] if fighters.size()>=47 else [0]), "accessory":0, "equipped_accessories":[], "owned_accessories":[0], "tower_bonuses":0,"pie_fights":0,"boost":false,"stats":{"power":0,"health":0,"defense":0,"endurance":0,"speed":0}})

func is_open(id: int) -> bool:
	return id >= 0 and id < HEROES.size() and (id in unlocked_ids or (not HEROES[id].get("paid_only",false) and player_level >= HEROES[id].unlock))

func open_ids() -> Array:
	var ids: Array = []
	for i in HEROES.size():
		if is_open(i): ids.append(i)
	return ids

func max_hp(id: int) -> float:
	return float(HEROES[id].hp)*(1+.05*int(fighters[id].tower_bonuses)) + float(fighters[id].train) * 5.0 + float(fighters[id].stats.health)*10.0

func attack(id: int) -> float:
	return (1.03 if fighters[id].wear else 1.0)*(float(HEROES[id].atk)*(1+.05*int(fighters[id].tower_bonuses)) + float(fighters[id].train) * 0.9 + float(fighters[id].stats.power)*1.5)

func equip(id: int, slot: int) -> String:
	if not is_open(id): return "Этот боец ещё не открыт"
	if slot < 0 or slot > 2: return "Выбери место в тройке"
	if id in team:
		var old := team.find(id)
		var displaced: int = team[slot]
		team[slot] = id
		team[old] = displaced
	else: team[slot] = id
	save_game()
	return HEROES[id].name + " в тройке"

func purchase(kind: String,id: int) -> String:
	if kind in ["beer","cigs","seeds"] and not Trade.open(trading_clock.call(),false):return "Ларёк закрыт"
	if kind in ["beer","cigs","seeds"]:
		var price:int={"beer":35,"cigs":30,"seeds":160}[kind]
		if coins<price: return "Не хватает тугриков"
		coins-=price
		inventory[kind]=int(inventory[kind])+1
		save_game()
		return "Добавлено в инвентарь"
	if kind=="yard":
		if yard_level>=3: return "Двор уже полностью обустроен"
		var price:int=[180,280,400][yard_level]
		if coins<price: return "Не хватает тугриков"
		coins-=price
		yard_level+=1
		save_game()
		return "Двор стал уютнее"
	return "Неизвестная покупка"

func use_item(kind:String,id:int) -> String:
	if not is_open(id): return "Боец пока закрыт"
	if not inventory.has(kind) or int(inventory[kind])<=0: return "Этого предмета нет в инвентаре"
	var f:Dictionary=fighters[id]
	match kind:
		"beer":
			if f.hp>=max_hp(id)-0.01: return "Здоровье уже полное"
			f.hp=minf(max_hp(id),float(f.hp)+65)
		"cigs":
			if f.boost: return "Усиление уже приготовлено"
			f.boost=true
		"seeds":
			if f.train>=20: return "Максимальное мастерство"
			f.train=int(f.train)+1
			f.hp=minf(max_hp(id),float(f.hp)+5)
		_: return "Этот предмет нельзя использовать"
	inventory[kind]=int(inventory[kind])-1
	save_game()
	return {"beer":"Здоровье +65","cigs":"Усиление приготовлено","seeds":"Мастерство +1"}[kind]

func healing_need() -> int:
	var bottles:=0
	for id in open_ids():
		var missing:=maxf(0,max_hp(id)-float(fighters[id].hp))
		bottles+=int(ceil(missing/65.0))
	return bottles

func heal_all() -> Dictionary:
	var need:=healing_need()
	if need<=0: return {"ok":false,"message":"Все бойцы уже здоровы","need":0,"have":int(inventory.beer)}
	if int(inventory.beer)<need:
		return {"ok":false,"message":"Не хватает пивандрия на всех","need":need,"have":int(inventory.beer)}
	inventory.beer=int(inventory.beer)-need
	for id in open_ids(): fighters[id].hp=max_hp(id)
	save_game()
	return {"ok":true,"message":"Все бойцы восстановили здоровье","used":need}

func wear_drop(variant:int,id:int) -> String:
	if not is_open(id): return "Боец пока закрыт"
	if variant not in costume_drops: return "Такого костюма нет в инвентаре"
	if variant in fighters[id].owned_outfits: return "У этого бойца уже есть такой костюм"
	costume_drops.erase(variant)
	fighters[id].owned_outfits.append(variant)
	fighters[id].outfit=variant
	save_game()
	return "Найденный костюм надет"

func sell_drop(variant:int) -> String:
	if variant not in costume_drops: return "Такого костюма нет"
	costume_drops.erase(variant)
	coins+=60
	save_game()
	return "Костюм продан за 60 тугриков"

func buy_cosmetic(kind: String, value: int, id: int,market:=false) -> String:
	if market:
		var now:Dictionary=trading_clock.call()
		if not Trade.open(now,true) or [kind,value] not in Trade.stock(now):return "Предложение недоступно"
	elif kind=="outfit" and value>=17 and value not in fighters[id].owned_outfits:return "Только на чёрном рынке"
	if not is_open(id): return "Боец пока закрыт"
	var f: Dictionary = fighters[id]
	if kind=="accessory" and value in [45,46] and value not in fighters[id].owned_accessories:return "Победи депутата в башне"
	var owned_key := "owned_outfits" if kind == "outfit" else "owned_accessories"
	var key := "outfit" if kind == "outfit" else "accessory"
	if kind not in ["outfit","accessory"] or value<0 or value>(Trade.LAST_SUIT if kind=="outfit" else Looks.ACCESSORIES.size()-1): return "Такого предмета нет"
	var price := Looks.price(kind,value,id)
	if market:price=price*3/4
	if value in f[owned_key]:
		f[key] = value
		if kind=="accessory": equip_accessory(f,value)
		save_game()
		return "Надето"
	if coins < price: return "Не хватает тугриков"
	coins -= price
	f[owned_key].append(value)
	f[key] = value
	if kind=="accessory": equip_accessory(f,value)
	save_game()
	return "Куплено и надето"

func rest() -> String:
	var now := Time.get_unix_time_from_system()
	if now - last_rest < 30: return "Отдых будет доступен через %d сек." % int(ceil(30 - (now - last_rest)))
	last_rest = now
	for id in open_ids(): fighters[id].hp = minf(max_hp(id), fighters[id].hp + 30.0)
	save_game()
	return "Посидели во дворе: всем +30 здоровья"

func xp_required(level: int = -1) -> int:
	return 100 + ((player_level if level<0 else level)-1)*35

func gain_xp(amount: int) -> Array:
	xp += maxi(0,amount)
	var levels: Array=[]
	while player_level<55 and xp>=xp_required():
		xp-=xp_required()
		player_level+=1
		levels.append(player_level)
	if player_level>=55: xp=0
	return levels

func next_unlock_id() -> int:
	for id in [1,2,3,4,5,6,7,8,11,12,13]:
		if not is_open(id): return id
	return -1

func defense(id: int) -> float:
	return float(fighters[id].stats.defense)*0.018

func max_stamina(id: int) -> float:
	return 100.0+float(fighters[id].stats.endurance)*5.0

func speed(id: int) -> float:
	return float(HEROES[id].speed)*(1.0+float(fighters[id].stats.speed)*0.015)

func upgrade_cost(id: int,stat: String) -> int:
	var base: Dictionary={"power":70,"health":80,"defense":65,"endurance":60,"speed":85}
	if not base.has(stat): return -1
	return int(base[stat])+int(fighters[id].stats[stat])*35

func upgrade(id: int,stat: String) -> String:
	if not is_open(id): return "Сначала открой бойца"
	var price:=upgrade_cost(id,stat)
	if price<0: return "Неизвестная характеристика"
	if int(fighters[id].stats[stat])>=20: return "Максимальный уровень характеристики"
	if coins<price: return "Не хватает тугриков"
	coins-=price
	fighters[id].stats[stat]=int(fighters[id].stats[stat])+1
	if stat=="health": fighters[id].hp+=10.0
	save_game()
	return HEROES[id].name+": характеристика улучшена"

func reward(won: bool, replay: bool = false) -> Dictionary:
	var before:=open_ids()
	var old_level:=player_level
	var old_xp:=xp
	var money:=45
	var experience:=18
	if won:
		wins+=1
		money=80 if replay else Looks.ACCESSORIES.size()-10+completed*5
		experience=30 if replay else 40
		if not replay:
			completed=mini(40,completed+1)
			if completed%5==0: experience+=15
	else: losses+=1
	coins+=money
	var levels:=gain_xp(experience)
	var unlocked: Array=[]
	for id in open_ids():
		if id not in before: unlocked.append(id)
		if id not in unlocked_ids: unlocked_ids.append(id)
	var bank_bonus:=vault_battle_bonus(won,false,false)
	save_game()
	return {"bank_income":bank_bonus,"money":money,"xp":experience,"unlocked":unlocked,"old_level":old_level,"old_xp":old_xp,"level":player_level,"levels":levels,"current_xp":xp,"required_xp":xp_required()}

func save_game() -> void:
	if test_mode: return
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null: return
	file.store_string(JSON.stringify({"version":10,"offer":offer,"speaker_volume":speaker_volume,"league":league,"belts":belts,"season":season,"city_progress":city_progress,"garage_levels":garage_levels,"highlights_enabled":highlights_enabled,"battery_saver":battery_saver,"vault_principal":vault_principal,"vault_interest":vault_interest,"vault_checked":vault_checked,"vault_last_bonus":vault_last_bonus,"pending_station":pending_station,"casino_state":casino_state,"adult_text":adult_text,"inventory":inventory,"costume_drops":costume_drops,"jobs":jobs,"expedition_history":expedition_history,"job_serial":job_serial,"bank_level":bank_level,"bank_balance":bank_balance,"bank_checked":bank_checked,"tower_run":tower_run,"tower_records":tower_records,"tower_clears":tower_clears,"player_level":player_level,"xp":xp,"unlocked_ids":unlocked_ids,"music_volume":music_volume,"effects_volume":effects_volume,"voices_enabled":voices_enabled,"coins":coins,"completed":completed,"wins":wins,"losses":losses,"team":team,"fighters":fighters,"yard_level":yard_level,"sound":sound,"saved_at":Time.get_unix_time_from_system(),"last_rest":last_rest}))

func load_game() -> void:
	if test_mode or not FileAccess.file_exists(save_path): return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not parsed is Dictionary: return
	coins = maxi(0, int(parsed.get("coins",240)))
	vault_principal=maxi(0,int(parsed.get("vault_principal",0)))
	vault_interest=maxf(0,float(parsed.get("vault_interest",0)))
	vault_checked=float(parsed.get("vault_checked",Time.get_unix_time_from_system()))
	city_progress=[0,0,0,0]
	garage_levels=[0,0,0,0,0,0]
	for key in ["city_progress","garage_levels"]:
		var source=parsed.get(key,[])
		var target:Array=city_progress if key=="city_progress" else garage_levels
		if source is Array:
			for index in mini(source.size(),target.size()):target[index]=clampi(int(source[index]),0,4 if key=="city_progress" else 3)
	highlights_enabled=bool(parsed.get("highlights_enabled",true))
	league=parsed.get("league",{})
	belts=parsed.get("belts",{})
	season=int(parsed.get("season",0))
	battery_saver=bool(parsed.get("battery_saver",false))
	vault_last_bonus=maxf(0,float(parsed.get("vault_last_bonus",0)))
	vault_accrue()
	completed = maxi(0, int(parsed.get("completed",0)))
	wins = maxi(0,int(parsed.get("wins",0)))
	losses = maxi(0,int(parsed.get("losses",0)))
	yard_level = clampi(int(parsed.get("yard_level",0)),0,3)
	sound = bool(parsed.get("sound",true))
	last_rest = float(parsed.get("last_rest",0.0))
	music_volume=clampf(float(parsed.get("music_volume",0.65)),0,1)
	effects_volume=clampf(float(parsed.get("effects_volume",0.85)),0,1)
	voices_enabled=bool(parsed.get("voices_enabled",true))
	adult_text=bool(parsed.get("adult_text",false))
	if parsed.get("casino_state",{}) is Dictionary:casino_state=parsed.get("casino_state",{}).duplicate(true)
	for key in ["deck","cards","player","dealer","reels"]:
		if casino_state.get(key) is Array:casino_state[key]=casino_state[key].map(func(value):return int(value))
	for key in ["bet","payout","next"]:
		if casino_state.has(key):casino_state[key]=int(casino_state[key])
	if parsed.get("pending_station",{}) is Dictionary:pending_station=parsed.get("pending_station",{}).duplicate(true)
	if int(parsed.get("version",1))<2:
		gain_xp(wins*40+losses*18)
		for id in HEROES.size():
			if not HEROES[id].get("paid_only",false) and completed>=HEROES[id].unlock and id not in unlocked_ids: unlocked_ids.append(id)
	else:
		player_level=clampi(int(parsed.get("player_level",1)),1,55)
		xp=maxi(0,int(parsed.get("xp",0)))
		for id in parsed.get("unlocked_ids",[0,9,10]):
			if (id is int or id is float) and int(id)>=0 and int(id)<HEROES.size() and int(id) not in unlocked_ids: unlocked_ids.append(int(id))
		gain_xp(0)
	load_expansion(parsed)
	var raw: Array = parsed.get("fighters",[])
	for i in mini(raw.size(), fighters.size()):
		if raw[i] is Dictionary:
			for key in fighters[i]:
				if raw[i].has(key): fighters[i][key] = raw[i][key]
			for owned_key in ["owned_outfits","owned_accessories"]:
				var normalized: Array=[0]
				if fighters[i][owned_key] is Array:
					for value in fighters[i][owned_key]:
						if value is int or value is float:
							var integer:=clampi(int(value),0,Trade.LAST_SUIT if owned_key=="owned_outfits" else Looks.ACCESSORIES.size()-1)
							if integer not in normalized: normalized.append(integer)
				fighters[i][owned_key]=normalized
			var saved_levels= fighters[i].levels
			fighters[i].levels=[1,1,1]
			if saved_levels is Array:
				for n in mini(3,saved_levels.size()):fighters[i].levels[n]=clampi(int(saved_levels[n]),1,Dev.CAP)
			fighters[i].wear=bool(fighters[i].personal) and bool(fighters[i].wear)
			var stats_raw=fighters[i].get("stats",{})
			var stats_clean: Dictionary={"power":0,"health":0,"defense":0,"endurance":0,"speed":0}
			if stats_raw is Dictionary:
				for stat in stats_clean: stats_clean[stat]=clampi(int(stats_raw.get(stat,0)),0,20)
			fighters[i].stats=stats_clean
			fighters[i].stance_mode=clampi(int(fighters[i].get("stance_mode",1)),0,1)
			fighters[i].outfit=clampi(int(fighters[i].outfit),0,Trade.LAST_SUIT)
			fighters[i].accessory=clampi(int(fighters[i].accessory),0,Looks.ACCESSORIES.size()-1)
			if not raw[i].has("equipped_accessories"):
				fighters[i].equipped_accessories=[int(fighters[i].accessory)] if int(fighters[i].accessory)>0 else []
			var valid_accessories:Array=[]
			for item in fighters[i].equipped_accessories:
				if int(item)>0 and int(item)<Looks.ACCESSORIES.size() and int(item) in fighters[i].owned_accessories: valid_accessories.append(int(item))
			fighters[i].equipped_accessories=valid_accessories
			fighters[i].train = clampi(int(fighters[i].train),0,20)
			fighters[i].hp = clampf(float(fighters[i].hp),0,max_hp(i))
	var selected_team: Array = parsed.get("team",[0,9,10])
	var checked: Array = []
	for id in selected_team:
		if (id is float or id is int) and is_open(int(id)) and int(id) not in checked: checked.append(int(id))
	for id in open_ids():
		if checked.size() >= 3: break
		if id not in checked: checked.append(id)
	team = checked.slice(0,3)
	var elapsed := clampf(Time.get_unix_time_from_system() - float(parsed.get("saved_at",Time.get_unix_time_from_system())),0,3600)
	for id in open_ids(): fighters[id].hp = minf(max_hp(id), fighters[id].hp + floor(elapsed / 30.0))


func now_value(value:float=-1) -> float:
	return Time.get_unix_time_from_system() if value<0 else value

func has_job(id:int) -> bool:
	return jobs.any(func(job):return int(job.hero)==id)

func dispatch(id:int,route:int,duration:int,at:float=-1,contract:=false) -> Dictionary:
	if contract and (not offer_valid("job",at) or route!=int(offer.route)):return {"ok":false,"message":"Предложение истекло"}
	if not is_open(id): return {"ok":false,"message":"Сначала открой бойца"}
	if has_job(id): return {"ok":false,"message":"Этот боец уже на вылазке"}
	if jobs.size()>=3: return {"ok":false,"message":"Все три вылазки уже заняты"}
	if route<0 or route>=ROUTES.size() or duration not in DURATIONS: return {"ok":false,"message":"Неверный маршрут"}
	job_serial+=1
	var now:=now_value(at)
	var tier:int=DURATIONS.find(duration)
	duration=int(ROUTES[route].get("seconds",duration))
	if route>=3:tier=0 if duration<300 else (1 if duration<600 else 2)
	var random:=RandomNumberGenerator.new()
	random.seed=int(now)*31+job_serial*901+id*17
	var cash:int=[30,120,360,900][tier]
	var multiplier:float=1.25 if route==0 else (.8 if route==1 else .95)
	var loot:Dictionary={"coins":int(cash*multiplier*(1.0+float(fighters[id].train)*.02)),"beer":[1,2,4,8][tier]+(1 if route==1 else 0),"cigs":1 if tier>0 or random.randf()<.5 else 0,"seeds":1+(1 if route==2 and tier>0 else 0),"parts":(tier+1)*(2 if route==0 else 1),"costume":0}
	if job_serial==1 or random.randf()<(.65 if route==2 else .22+.1*tier): loot.costume=random.randi_range(1,3)
	if route>=3:
		var spec:Dictionary=ROUTES[route]
		if spec.item=="costume":
			if random.randf()<.5:loot.costume=4
		elif spec.item=="gear":
			loot.accessory=random.randi_range(1,Looks.ACCESSORIES.size()-1)
		else:loot[spec.item]=int(loot.get(spec.item,0))+int(spec.amount)
	if contract:
		offer={}
		loot.coins+=250
		loot.costume=4
	jobs.append({"encounter":((job_serial-1)%4 if job_serial==1 or job_serial%3==0 else -1),"choice":-1,"id":job_serial,"hero":id,"route":route,"duration":duration,"started":now,"finish":now+duration,"paused":0.0,"loot":loot,"journal":journal_plan(route,job_serial)})
	save_game()
	return {"ok":true,"message":HEROES[id].name+" отправился на вылазку","id":job_serial}

func job_progress(job:Dictionary,at:float=-1) -> float:
	var now:=float(job.paused) if float(job.get("paused",0))>0 else now_value(at)
	return clampf(1.0-(float(job.finish)-now)/float(job.duration),0,1)

func job_ready(job:Dictionary,at:float=-1) -> bool:
	return job_progress(job,at)>=1.0

func pause_jobs(ids:Array,at:float=-1) -> void:
	var now:=now_value(at)
	for job in jobs:
		if int(job.hero) in ids and float(job.paused)<=0 and not job_ready(job,now): job.paused=now

func resume_jobs(at:float=-1) -> void:
	var now:=now_value(at)
	for job in jobs:
		if float(job.paused)>0:
			job.finish=float(job.finish)+maxf(0,now-float(job.paused))
			job.paused=0.0

func claim_job(job_id:int,at:float=-1) -> Dictionary:
	for index in jobs.size():
		var job:Dictionary=jobs[index]
		if int(job.id)!=job_id: continue
		if not job_ready(job,at): return {"ok":false,"message":"Вылазка ещё продолжается"}
		if int(job.get("encounter",-1))>=0 and int(job.get("choice",-1))<0:return {"ok":false,"message":"Сначала выбери решение события"}
		var loot:Dictionary=job.loot.duplicate(true)
		coins+=int(loot.coins)
		for item in ["beer","cigs","seeds","parts"]: inventory[item]=int(inventory[item])+int(loot.get(item,0))
		var fighter:Dictionary=fighters[int(job.hero)]
		if not fighter.personal and posmod(hash(str(job.id)+":"+str(job.hero)),5)==0:
			fighter.personal=true
			loot.personal=Dev.ITEM[int(job.hero)]
		if int(loot.get("costume",0))>0:
			var missing:=range(1,7).filter(func(v):return v not in fighter.owned_outfits)
			if missing.is_empty():
				loot.costume=0
				loot.coins+=150
				coins+=150
			else:
				loot.costume=missing[int(job.id)%missing.size()]
				fighter.owned_outfits.append(loot.costume)
		if loot.has("accessory"):
			var accessory:=int(loot.accessory)
			if accessory in fighter.owned_accessories:
				loot.erase("accessory")
				loot.coins+=75
				coins+=75
			else:fighter.owned_accessories.append(accessory)
		var notes:=journal_notes(job,at)
		expedition_history.append({"hero":int(job.hero),"route":int(job.route),"notes":notes,"loot":loot.duplicate(true),"time":now_value(at)})
		while expedition_history.size()>12: expedition_history.pop_front()
		jobs.remove_at(index)
		save_game()
		return {"ok":true,"message":"Добыча получена","loot":loot,"hero":int(job.hero),"route":int(job.route),"notes":notes}
	return {"ok":false,"message":"Эта добыча уже забрана"}

func recall_job(job_id:int) -> String:
	for index in jobs.size():
		if int(jobs[index].id)==job_id:
			jobs.remove_at(index)
			save_game()
			return "Боец вернулся без добычи"
	return "Вылазка не найдена"

func bank_rate() -> float:
	return float(bank_level)*2.0

func accrue_bank(at:float=-1) -> void:
	var now:=now_value(at)
	var elapsed:=clampf(now-bank_checked,0,28800)
	bank_balance=minf(bank_rate()*480.0,bank_balance+elapsed*bank_rate()/60.0)
	bank_checked=maxf(bank_checked,now)

func collect_bank(at:float=-1) -> int:
	accrue_bank(at)
	var amount:=int(bank_balance)
	coins+=amount
	bank_balance-=amount
	save_game()
	return amount

func improve_bank() -> String:
	if bank_level>=5: return "Касса уже максимального уровня"
	var price:=bank_level*300
	var parts:=bank_level*3
	if coins<price or int(inventory.parts)<parts: return "Нужны %d тугриков и %d деталей" % [price,parts]
	accrue_bank()
	coins-=price
	inventory.parts=int(inventory.parts)-parts
	bank_level+=1
	save_game()
	return "Дворовая касса улучшена"

func start_tower(id:int) -> String:
	if id<0 or id>=TOWERS.size(): return "Башня не найдена"
	if id==5 and not offer_valid("tower"):return "Нужно приглашение по телефону"
	if player_level<int(TOWERS[id].unlock): return "Нужен уровень %d" % TOWERS[id].unlock
	if tower_run.get("active",false): return "Сначала продолжи или заверши текущую башню"
	if id==5:offer={}
	var boosts:Array=[]
	for hero in team:
		boosts.append(bool(fighters[hero].boost))
		fighters[hero].boost=false
	tower_run={"active":true,"id":id,"floor":1,"team":team.duplicate(),"phase":"ready","boosts":boosts,"last_rewarded":0,"health":team.map(func(hero):return max_hp(hero))}
	save_game()
	return "Башня начата"

func abandon_tower() -> void:
	tower_run={}
	save_game()

func tower_reward(won:bool) -> Dictionary:
	if not tower_run.get("active",false) or tower_run.get("phase","")!="battle": return {"ok":false}
	var id:int=int(tower_run.id)
	var floor_:int=int(tower_run.floor)
	if int(tower_run.last_rewarded)>=floor_: return {"ok":false}
	var before:=open_ids()
	var old_level:=player_level
	var money:=30
	var experience:=12
	var complete:=false
	if won:
		wins+=1
		money=65+floor_*15+id*30
		experience=25+id*5
		tower_records[id]=maxi(int(tower_records[id]),floor_)
		tower_run.last_rewarded=floor_
		complete=floor_>=int(TOWERS[id].floors)
		if complete:
			for fighter in fighters:
				for item in [45,46]:
					if item not in fighter.owned_accessories:fighter.owned_accessories.append(item)
			if id==2 and 46 not in unlocked_ids:unlocked_ids.append(46)
			if id==5:
				for hero in tower_run.team:fighters[int(hero)].tower_bonuses=int(fighters[int(hero)].tower_bonuses)+1
				inventory.parts+=12
				var hero:int=int(tower_run.team.pick_random())
				var missing:=range(1,7).filter(func(v):return v not in fighters[hero].owned_outfits)
				if not missing.is_empty() and randf()<.35:fighters[hero].owned_outfits.append(missing.pick_random())
			money+=int(TOWERS[id].bonus)
			experience+=40
			tower_clears[id]=int(tower_clears[id])+1
			inventory.beer=int(inventory.beer)+3
			costume_drops.append((id%3)+1)
			tower_run.active=false
		else: tower_run.floor=floor_+1
		tower_run.phase="ready"
	else:
		losses+=1
		tower_run.active=false
		tower_run.phase="finished"
	coins+=money
	var levels:=gain_xp(experience)
	var unlocked:Array=[]
	for hero in open_ids():
		if hero not in before: unlocked.append(hero)
		if hero not in unlocked_ids: unlocked_ids.append(hero)
	var bank_bonus:=vault_battle_bonus(won,true,complete)
	save_game()
	return {"bank_income":bank_bonus,"ok":true,"tower":true,"won":won,"complete":complete,"floor":floor_,"total":int(TOWERS[id].floors),"name":TOWERS[id].name,"money":money,"xp":experience,"levels":levels,"unlocked":unlocked,"old_level":old_level,"level":player_level,"current_xp":xp,"required_xp":xp_required()}

func load_expansion(parsed:Dictionary) -> void:
	offer=parsed.get("offer",{}).duplicate(true) if parsed.get("offer") is Dictionary else {}
	speaker_volume=clampf(float(parsed.get("speaker_volume",.65)),0,1)
	var raw_inventory=parsed.get("inventory",{})
	if raw_inventory is Dictionary:
		for key in inventory: inventory[key]=maxi(0,int(raw_inventory.get(key,inventory[key])))
	for variant in parsed.get("costume_drops",[]):
		if (variant is int or variant is float) and int(variant)>=1 and int(variant)<=3: costume_drops.append(int(variant))
	job_serial=maxi(0,int(parsed.get("job_serial",0)))
	for report in parsed.get("expedition_history",[]):
		if report is Dictionary and report.has("notes") and report.notes is Array:
			expedition_history.append(report)
			while expedition_history.size()>12: expedition_history.pop_front()
	var raw_jobs=parsed.get("jobs",[])
	if raw_jobs is Array:
		var seen:Array=[]
		for job in raw_jobs:
			if not job is Dictionary or jobs.size()>=3: continue
			var hero:=int(job.get("hero",-1))
			if not is_open(hero) or hero in seen: continue
			if not job.has("loot") or not job.loot is Dictionary: continue
			var clean:Dictionary={"id":int(job.get("id",0)),"hero":hero,"route":clampi(int(job.get("route",0)),0,ROUTES.size()-1),"duration":maxi(60,int(job.get("duration",60))),"started":float(job.get("started",0)),"finish":float(job.get("finish",0)),"paused":float(job.get("paused",0)),"loot":job.loot,"journal":job.get("journal",journal_plan(clampi(int(job.get("route",0)),0,ROUTES.size()-1),int(job.get("id",0))))}
			clean.encounter=clampi(int(job.get("encounter",-1)),-1,3)
			clean.choice=clampi(int(job.get("choice",-1)),-1,1)
			if clean.choice>=0 and clean.encounter>=0:clean.choice_note=str(job.get("choice_note",preload("res://scripts/city.gd").ENCOUNTERS[clean.encounter].notes[clean.choice]))
			jobs.append(clean)
			seen.append(hero)
	# Pausing lasts only for the actually saved battle time, not the entire offline interval.
	resume_jobs(float(parsed.get("saved_at",now_value())))
	bank_level=clampi(int(parsed.get("bank_level",1)),1,5)
	bank_balance=maxf(0,float(parsed.get("bank_balance",0)))
	bank_checked=float(parsed.get("bank_checked",now_value()))
	accrue_bank()
	var records=parsed.get("tower_records",[0,0,0])
	var clears=parsed.get("tower_clears",[0,0,0])
	for id in TOWERS.size():
		if records is Array and records.size()>id: tower_records[id]=clampi(int(records[id]),0,int(TOWERS[id].floors))
		if clears is Array and clears.size()>id: tower_clears[id]=maxi(0,int(clears[id]))
	var run=parsed.get("tower_run",{})
	if run is Dictionary and run.get("active",false):
		var id:=int(run.get("id",-1))
		var crew:Array=[]
		for hero in run.get("team",[]):
			if (hero is int or hero is float) and is_open(int(hero)) and int(hero) not in crew: crew.append(int(hero))
		if id>=0 and id<TOWERS.size() and crew.size()==3:
			tower_run=run.duplicate(true)
			tower_run.id=id
			tower_run.floor=clampi(int(run.get("floor",1)),1,int(TOWERS[id].floors))
			tower_run.team=crew
			tower_run.last_rewarded=clampi(int(run.get("last_rewarded",0)),0,int(tower_run.floor)-1)
			tower_run.phase="ready"


func journal_plan(route:int,serial:int) -> Array:
	var stories:Array=[
	 ["Вышел к гаражам. Взял пакет под добычу.","Нашёл тайник. Пока только один левый кроссовок.","Поцапался с боссом мусорки.","Элитный бомж больше не причинит вреда.","Шум улёгся. Подобрал пакет с находками.","Возвращаюсь во двор. Карманы подозрительно звенят."],
	 ["Заглянул на рынок. Тут даже тишина с наценкой.","Барон семечек пытался продать пустой кулёк.","Объяснил по-пацански. Кулёк внезапно стал полным.","Нашёл пивандрий. Проверять на месте не стал.","Торгуюсь за костюм. Полосок ровно столько, сколько надо.","Уже иду обратно. Пакет шелестит, мелочь звенит."],
	 ["Зашёл в старый зал. Пахнет железом и великими планами.","Местный чемпион тренирует только разговоры.","Поцапались за единственную целую грушу.","Объяснил, что без разминки так нельзя.","В раздевалке стоит пыльный шкаф. Открываю.","Возвращаюсь. Размялся и с пустыми руками не ушёл."]]
	var lines:Array=stories[clampi(route,0,2)].duplicate()
	if serial%3==0: lines[1]="Нашёл заначку. Считаю мелочь с серьёзным лицом."
	if route>=3:
		lines[0]="Вышел на маршрут: "+str(ROUTES[route].name)
		lines[1]=ROUTES[route].description
		lines[2]=ROUTES[route].event
		lines[3]="Договорился о доле для двора."
		lines[4]="Проверил добычу и упаковал вещи."
	var moments:Array=[0.0,.18,.4,.62,.83,1.0]
	var notes:Array=[]
	for i in lines.size(): notes.append({"at":float(moments[i]),"text":lines[i]})
	return notes

func note_finds(loot:Dictionary,index:int) -> Dictionary:
	var found:Dictionary={}
	match index:
		1: found.coins=int(floor(float(loot.get("coins",0))*.4))
		2:
			found.beer=int(loot.get("beer",0))
			found.seeds=int(loot.get("seeds",0))
		3:
			found.cigs=int(loot.get("cigs",0))
			found.costume=int(loot.get("costume",0))
		4:
			found.coins=int(loot.get("coins",0))-int(floor(float(loot.get("coins",0))*.4))
			found.parts=int(loot.get("parts",0))
	return found

func discovered_loot(job:Dictionary,at:float=-1) -> Dictionary:
	var totals:Dictionary={"coins":0,"beer":0,"cigs":0,"seeds":0,"parts":0,"costume":0}
	for note in journal_notes(job,at):
		for item in note.found: totals[item]=int(totals.get(item,0))+int(note.found[item])
	return totals

func journal_notes(job:Dictionary,at:float=-1) -> Array:
	var progress:=job_progress(job,at)
	var notes:Array=[]
	var plan:Array=job.get("journal",journal_plan(int(job.route),int(job.id)))
	for i in plan.size():
		var entry:Dictionary=plan[i]
		if progress+.00001>=float(entry.at):
			notes.append({"seconds":int(float(entry.at)*float(job.duration)),"text":entry.text,"found":note_finds(job.loot,i)})
	if job.has("choice_note") and progress>=.5:
		notes.insert(mini(3,notes.size()),{"seconds":int(float(job.duration)*.5),"text":str(job.choice_note),"found":{}})
	return notes

func choose_encounter(job_id:int,choice:int,at:float=-1) -> String:
	for job in jobs:
		if int(job.id)!=job_id:continue
		var event_id:int=int(job.get("encounter",-1))
		if event_id<0 or event_id>=preload("res://scripts/city.gd").ENCOUNTERS.size():return "События нет"
		if job_progress(job,at)<.5:return "Боец ещё в пути"
		if int(job.get("choice",-1))>=0:return "Решение уже принято"
		if choice<0 or choice>1:return "Неверный выбор"
		var event:Dictionary=preload("res://scripts/city.gd").ENCOUNTERS[event_id]
		for key in event.loot[choice]:
			if key=="costume":job.loot.costume=1+int(job.id)%3
			else:job.loot[key]=int(job.loot.get(key,0))+int(event.loot[choice][key])
		job.choice=choice
		job.choice_note=event.notes[choice]
		save_game()
		return "Решение отправлено. Добыча при возвращении."
	return "Боец уже вернулся"

func survival() -> bool:
	return tower_run.get("active",false) and bool(TOWERS[int(tower_run.id)].get("survival",false))
func tower_hp(index:int,hero:int) -> float:
	if not survival(): return max_hp(hero)
	var health:Array=tower_run.get("health",[])
	return clampf(float(health[index]),0,max_hp(hero)) if health.size()==3 else max_hp(hero)
func store_tower_health(states:Array) -> void:
	if not survival(): return
	tower_run.health=states.map(func(state):return maxf(0,float(state.hp)))

func equip_accessory(f:Dictionary,value:int) -> void:
	if value==0:
		f.equipped_accessories=[]
		f.accessory=0
		return
	var equipped:Array=f.get("equipped_accessories",[])
	var slot_:String=Looks.slot(value)
	equipped=equipped.filter(func(item):return Looks.slot(int(item))!=slot_)
	equipped.append(value)
	f.equipped_accessories=equipped

func recruit(id:int) -> String:
	if id>=45:return "Награда за башню"
	if id<11 or id>=HEROES.size():return "Этот боец открывается за опыт"
	if is_open(id):return "Боец уже открыт"
	var price:int=int(HEROES[id].hire)
	if coins<price:return "Не хватает тугриков"
	coins-=price
	unlocked_ids.append(id)
	if HEROES[id].get("paid_only",false):
		fighters[id].owned_outfits.append(4)
		fighters[id].outfit=4
	save_game()
	return HEROES[id].name+" теперь со двором"
func collection_complete(id:int) -> bool:
	return [4,5,6].all(func(variant):return variant in fighters[id].owned_outfits)

func draw_reward() -> Dictionary:
	coins+=30
	var levels:=gain_xp(12)
	var bank_bonus:=vault_battle_bonus(false,false,false)
	save_game()
	return {"bank_income":bank_bonus,"money":30,"xp":12,"levels":levels,"unlocked":[],"level":player_level,"current_xp":xp,"required_xp":xp_required()}

static func hero_name(id:int) -> String:
	return HEROES[id].get("short",HEROES[id].name)
func vault_accrue(at:float=-1) -> void:
	var now:float=Time.get_unix_time_from_system() if at<0 else at
	var elapsed:float=clampf(now-vault_checked,0,86400)
	vault_interest+=float(vault_principal)*.02*elapsed/3600.0
	vault_checked=maxf(vault_checked,now)
func vault_deposit(amount:int) -> String:
	if amount<=0 or amount>coins:return "Не хватает тугриков для вклада"
	vault_accrue()
	coins-=amount
	vault_principal+=amount
	save_game()
	return "Во вклад добавлено %d тугриков" % amount
func vault_withdraw(amount:int) -> String:
	if amount<=0 or amount>vault_principal:return "Такой суммы нет во вкладе"
	vault_accrue()
	vault_principal-=amount
	coins+=amount
	save_game()
	return "Снято %d тугриков" % amount
func vault_collect(reinvest:bool=false) -> int:
	vault_accrue()
	var amount:=int(floor(vault_interest+.0000001))
	if amount<=0:return 0
	vault_interest=maxf(0,vault_interest-amount)
	if reinvest:vault_principal+=amount
	else:coins+=amount
	save_game()
	return amount
func vault_battle_bonus(won:bool,tower:bool,complete:bool) -> float:
	vault_accrue()
	var rate:float=(.05 if won else .02) if tower else (.03 if won else .01)
	if tower and won and complete:rate+=.15
	var bonus:float=float(vault_principal)*rate
	vault_interest+=bonus
	vault_last_bonus=bonus
	return bonus

func set_stance(id:int,collection:bool) -> String:
	if not is_open(id):return "Сначала найми бойца"
	if collection and not collection_complete(id):return "Сначала собери 3 скина стиля"
	fighters[id].stance_mode=1 if collection else 0
	save_game()
	return "Стойка коллекции выбрана" if collection else "Базовая стойка выбрана"

func buy_pies(count:int)->String:
	if not Trade.open(trading_clock.call(),false):return "Ларёк закрыт"
	if count not in [1,5] or coins<300*count:return "Не хватает тугриков"
	coins-=300*count
	inventory.pie+=count
	save_game()
	return "Пирожки в рюкзаке: %d"%inventory.pie

func eat_pies(crew:Array)->String:
	if crew.is_empty() or inventory.pie<crew.size():return "Пирожков не хватает"
	for id in crew:
		if not is_open(id):return "Боец недоступен"
	for id in crew:fighters[id].pie_fights=int(fighters[id].pie_fights)+3
	inventory.pie-=crew.size()
	save_game()
	return "Урон спецприёмов +25%"

func offer_valid(kind:String,at:float=-1)->bool:
	return offer.get("kind","")==kind and now_value(at)<float(offer.get("until",0))

func finish_call(index:int)->void:
	offer={"kind":"tower" if index==5 else "job","route":[3,1,10,0,12,0][index],"until":now_value()+300}
	save_game()

func upgrade_move(id:int,n:int)->String:
	if not is_open(id) or n not in [0,1,2]:return "Недоступно"
	var level:=int(fighters[id].levels[n])
	if level>=Dev.CAP:return "Максимальный уровень"
	if coins<Dev.cost(level):return "Не хватает тугриков"
	coins-=Dev.cost(level)
	fighters[id].levels[n]=level+1
	save_game()
	return "Приём улучшен"

func personal_item(id:int,buy:bool)->String:
	var f:Dictionary=fighters[id]
	if buy:
		if not Trade.open(trading_clock.call(),true) or f.personal:return "Покупка недоступна"
		if coins<900:return "Не хватает тугриков"
		coins-=900
		f.personal=true
	elif not f.personal:return "Предмет ещё не получен"
	f.wear=not f.wear
	save_game()
	return "Надето" if f.wear else "Снято"
