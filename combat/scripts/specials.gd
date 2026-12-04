class_name YardSpecials
extends RefCounted
const NAMES:Array=["ДВОРОВАЯ СЕРИЯ","КРАСНЫЙ ДРАКОН","ДВОЙНОЙ КИК","ЧИСТАЯ РАБОТА","ЧЕРЕЗ БЕДРО","КОЛЕНО В ПРЫЖКЕ","ТАЙСКАЯ СВЯЗКА","СЛОМ ТЕМПА","ТОЧНЫЙ НАТИСК","УЛИЧНАЯ ДВОЙКА","ВСТРЕЧНАЯ ТРОЙКА","ЗАДЕРЖАНИЕ","ПЛЕЧО ПРОРАБА","ПОСЛЕДНЯЯ РЮМКА","ПУТЬ КУЛАКА","ЦЕНТРАЛЬНАЯ ЛИНИЯ","ТАН-СУДО","АЙКИДО","ЛЕВАЯ ПЕЧАТЬ","БЛИЖНИЙ БОЙ","СТАЛЬНОЙ МОЛОТ","НЕОСПОРИМЫЙ","ПЬЯНЫЙ МАСТЕР","КРУГ КАПОЭЙРЫ","ТЯЖЁЛАЯ СМЕНА","КУНГ-ФУ"]
const SEQUENCES:Array=[
 [["body",.85,1],["hook",.9,0],["knee",1.35,1]],
 [["cross",.85,1],["middle",1.0,1],["high",1.4,1]],
 [["front",2.9,1]],
 [["jab",.55,0],["cross",.65,1],["hook",.75,0],["body",.8,1],["upper",1.1,1]],
 [["clinch",.65,0],["throw",2.4,1]],
 [["high",.9,1],["middle",1.0,1],["front",1.6,1]],
 [["elbow",1.0,0],["elbow",1.0,1],["knee",1.5,1]],
 [["hook",.8,1],["sweep",1.0,1],["throw",1.7,0]],
 [["front",.9,1],["front",2.0,1]],
 [["cross",1.0,1],["middle",1.7,1]],
 [["jab",.85,0],["cross",1.0,1],["hook",1.2,0]],
 [["clinch",.7,0],["throw",2.0,1]],
 [["shoulder",3.0,1]],
 [["slip",0,0],["hook",1.4,1],["upper",1.6,0]]]
static func sequence(id:int) -> Array:
	if id>=14:return variant_sequence(id,0)
	var result:Array=[]
	for row in SEQUENCES[clampi(id,0,13)]:
		var kind:String=row[0]
		var duration:=.43 if kind in ["jab","cross","hook","body","upper","elbow"] else (.96 if kind in ["front","throw"] else .64)
		result.append({"name":NAMES[id],"kind":kind,"power":float(row[1]),"duration":duration,"cost":0.0,"hand":int(row[2]),"special":true})
	return result

const VARIANTS:Dictionary={
51:[{"name":"Стальной пресс","rows":[["body",1.067,0],["hook",1.067,1],["hammer",1.067,0]]},{"name":"Кувалда","rows":[["hammer",3.2,0]]},{"name":"Стенобой","rows":[["shoulder",3.2,0]]}],
50:[{"name":"Ночная охота","rows":[["intercept",1.067,0],["middle",1.067,1],["front",1.067,0]]},{"name":"Серебряный клинок","rows":[["silver",1.6,0],["slash",1.6,1]]},{"name":"Тёмный рывок","rows":[["lunge",1.6,0],["cross",1.6,1]]}],
49:[{"name":"Карательный натиск","rows":[["body",1.067,0],["elbow",1.067,1],["upper",1.067,0]]},{"name":"Последний довод","rows":[["pistol",3.2,0]]},{"name":"Без пощады","rows":[["shoulder",0.8,0],["body",0.8,1],["elbow",0.8,0],["hook",0.8,1]]}],
48:[{"name":"Болтливый наёмник","rows":[["jab",1.067,0],["chain",1.067,1],["flyingknee",1.067,0]]},{"name":"Два ствола","rows":[["pistol",0.8,0],["pistol",0.8,1],["pistol",0.8,0],["pistol",0.8,1]]},{"name":"Катана-паника","rows":[["slash",1.067,0],["slash",1.067,1],["slash",1.067,0]]}],
47:[{"name":"Служить и охранять","rows":[["shoulder",1.6,0],["cross",1.6,1]]},{"name":"Автонаведение","rows":[["service",3.2,0]]},{"name":"Протокол задержания","rows":[["body",1.067,0],["elbow",1.067,1],["shoulder",1.067,0]]}],
42:[{"name":"Редиска","rows":[["body",1.07,0],["hook",1.07,1],["upper",1.07,0]]},{"name":"Подарок с зоны","rows":[["knife",3.2,0]]},{"name":"Серый волк","rows":[["shoulder",0.8,0],["hook",0.8,1],["hook",0.8,0],["headbutt",0.8,1]]}],
43:[{"name":"Серьёзный разговор","rows":[["jab",1.07,0],["cross",1.07,1],["hook",1.07,0]]},{"name":"Деловое предложение","rows":[["pistol",3.2,0]]},{"name":"Последний аргумент","rows":[["parry",0,0],["hook",1.6,1]]}],
44:[{"name":"Приказ генерала","rows":[["jab",1.07,0],["cross",1.07,1],["front",1.07,0]]},{"name":"Табельный аргумент","rows":[["service",3.2,0]]},{"name":"Оперативное задержание","rows":[["guard",0,0],["cross",1.6,1]]}],
45:[{"name":"Пропускной режим","rows":[["shoulder",3.2,0]]},{"name":"Охрана не спит","rows":[["guard",0,0],["hammer",1.6,1]]},{"name":"Бетонный кулак","rows":[["hammer",3.2,0]]}],
46:[{"name":"Депутатская неприкосновенность","rows":[["immunity",0,0],["cross",1.6,1]]},{"name":"Приватизация","rows":[["body",1.07,0],["body",1.07,1],["upper",1.07,0]]},{"name":"Депутатский мандат","rows":[["cross",1.07,0],["hook",1.07,1],["headbutt",1.07,0]]}],

32:[{"name":"ЖЕЛЕЗНАЯ ЛАДОНЬ","rows":[["palm",1.6,0],["hammer",1.6,1]]},{"name":"МЕДВЕЖЬЯ ХВАТКА","rows":[["clinch",0.4,0],["throw",1.6,1]]},{"name":"КИТАЙСКИЙ МОЛОТ","rows":[["body",1.0666666666666667,0],["cross",1.0666666666666667,1],["hammer",1.0666666666666667,0]]}],
33:[{"name":"ТЯЖЁЛЫЙ РАУНД","rows":[["hook",1.0666666666666667,0],["body",1.0666666666666667,1],["upper",1.0666666666666667,0]]},{"name":"БОРЦОВСКИЙ ЗАХВАТ","rows":[["clinch",0.4,0],["sweep",1.0666666666666667,1],["throw",1.0666666666666667,0]]},{"name":"БУЛЬДОЗЕР","rows":[["shoulder",1.6,0],["knee",1.6,1]]}],
34:[{"name":"ЧИСТАЯ ТЕХНИКА","rows":[["jab",1.0666666666666667,0],["cross",1.0666666666666667,1],["high",1.0666666666666667,0]]},{"name":"СТОП-КИК","rows":[["front",1.6,0],["middle",1.6,1]]},{"name":"КОНТРАТАКА","rows":[["parry",0.4,0],["cross",1.0666666666666667,1],["front",1.0666666666666667,0]]}],
35:[{"name":"ПОЛНЫЙ ГАЗ","rows":[["shoulder",1.6,0],["hammer",1.6,1]]},{"name":"КРУТЯЩИЙ МОМЕНТ","rows":[["body",1.0666666666666667,0],["hook",1.0666666666666667,1],["cross",1.0666666666666667,0]]},{"name":"СЕМЕЙНЫЙ ПОДРЯД","rows":[["clinch",0.4,0],["knee",1.0666666666666667,1],["throw",1.0666666666666667,0]]}],
36:[{"name":"ВОЗДУШНАЯ ДВОЙНОЙ КИК","rows":[["flyingknee",1.6,0],["front",1.6,1]]},{"name":"ТРИ УДАРА В ПРЫЖКЕ","rows":[["middle",1.0666666666666667,0],["high",1.0666666666666667,1],["flyingknee",1.0666666666666667,0]]},{"name":"ОБРАТНЫЙ ВИНТ","rows":[["low",1.0666666666666667,0],["front",1.0666666666666667,1],["high",1.0666666666666667,0]]}],
37:[{"name":"ЖЕЛЕЗНЫЙ РАУНД","rows":[["body",1.0666666666666667,0],["hook",1.0666666666666667,1],["upper",1.0666666666666667,0]]},{"name":"ВТОРОЕ ДЫХАНИЕ","rows":[["slip",0.4,0],["jab",1.0666666666666667,1],["cross",1.0666666666666667,0]]},{"name":"СТАЛЬНАЯ ДВОЙКА","rows":[["cross",1.6,0],["hammer",1.6,1]]}],
38:[{"name":"СЕВЕРНЫЙ УДАР","rows":[["cross",1.6,0],["high",1.6,1]]},{"name":"ЛЕДЯНОЙ МОЛОТ","rows":[["hammer",1.6,0],["body",1.6,1]]},{"name":"ДВОЙНОЙ КИК","rows":[["middle",1.0666666666666667,0],["front",1.0666666666666667,1],["front",1.0666666666666667,0]]}],
39:[{"name":"ВОСЕМЬ КОНЕЧНОСТЕЙ","rows":[["elbow",1.0666666666666667,0],["knee",1.0666666666666667,1],["elbow",1.0666666666666667,0]]},{"name":"ЛЕТЯЩЕЕ КОЛЕНО","rows":[["flyingknee",3.2,0]]},{"name":"ТАЙСКИЙ КЛИНЧ","rows":[["clinch",0.4,0],["knee",1.0666666666666667,1],["knee",1.0666666666666667,0]]}],
40:[{"name":"БЫСТРЫЕ ЛАДОНИ","rows":[["palm",1.0666666666666667,0],["chain",1.0666666666666667,1],["palm",1.0666666666666667,0]]},{"name":"ЛЕТЯЩИЙ ДРАКОН","rows":[["front",1.6,0],["front",1.6,1]]},{"name":"ВЕТЕР УШУ","rows":[["slip",0.4,0],["sweep",1.0666666666666667,1],["high",1.0666666666666667,0]]}],
41:[{"name":"НОЧНОЙ КРУГ","rows":[["middle",1.6,0],["front",1.6,1]]},{"name":"ТЕНЕВОЙ ШАГ","rows":[["slip",0.4,0],["palm",1.0666666666666667,1],["front",1.0666666666666667,0]]},{"name":"ОХОТНИК","rows":[["rasteira",1.6,0],["high",1.6,1]]}],

 0:[{"name":NAMES[0],"rows":SEQUENCES[0]},{"name":"СКВОЗЬ СТРОЙ","rows":[["jab",1.2,0],["knee",1.7,1]]},{"name":"КОРОТКИЙ РАЗГОВОР","rows":[["knee",.9,1],["jab",1,0],["body",1.3,1]]}],
 1:[{"name":NAMES[1],"rows":SEQUENCES[1]},{"name":"ЛИНИЯ ПОЯСА","rows":[["front",1.2,0],["high",1.7,1]]},{"name":"НАТИСК ДВОРА","rows":[["high",.9,1],["front",1,0],["front",1.3,1]]}],
 2:[{"name":NAMES[2],"rows":SEQUENCES[2]},{"name":"ДАЛЬНИЙ КРУГ","rows":[["middle",1.2,0],["front",1.7,1]]},{"name":"ЛЕСТНИЦА НОГ","rows":[["front",.9,1],["middle",1,0],["high",1.3,1]]}],
 3:[{"name":NAMES[3],"rows":SEQUENCES[3]},{"name":"ГОНГ","rows":[["body",1.2,0],["upper",1.7,1]]},{"name":"ПРАВЫЙ ОТВЕТ","rows":[["upper",.9,1],["body",1,0],["hook",1.3,1]]}],
 4:[{"name":NAMES[4],"rows":SEQUENCES[4]},{"name":"БЕДРО И ПЛЕЧО","rows":[["clinch",1.2,0],["throw",1.7,1]]},{"name":"КОВЕР","rows":[["throw",.9,1],["clinch",1,0],["sweep",1.3,1]]}],
 5:[{"name":NAMES[5],"rows":SEQUENCES[5]},{"name":"СТАЛЬНОЙ ВЕЕР","rows":[["front",1.2,0],["high",1.7,1]]},{"name":"ВЫСОТА","rows":[["high",.9,1],["front",1,0],["flyingknee",1.3,1]]}],
 6:[{"name":NAMES[6],"rows":SEQUENCES[6]},{"name":"ДВА ЛОКТЯ","rows":[["elbow",1.2,0],["knee",1.7,1]]},{"name":"КЛИНЧ У СЕТКИ","rows":[["knee",.9,1],["elbow",1,0],["clinch",1.3,1]]}],
 7:[{"name":NAMES[7],"rows":SEQUENCES[7]},{"name":"СМЕНА РИТМА","rows":[["body",1.2,0],["front",1.7,1]]},{"name":"ПЕРЕХОД","rows":[["front",.9,1],["body",1,0],["throw",1.3,1]]}],
 8:[{"name":NAMES[8],"rows":SEQUENCES[8]},{"name":"ШАГ САВАТА","rows":[["front",1.2,0],["cross",1.7,1]]},{"name":"ПОВОРОТ","rows":[["cross",.9,1],["front",1,0],["front",1.3,1]]}],
 9:[{"name":NAMES[9],"rows":SEQUENCES[9]},{"name":"ГАРАЖНЫЙ КЛЮЧ","rows":[["low",1.2,0],["jab",1.7,1]]},{"name":"ТРЕТЬЯ ПЕРЕДАЧА","rows":[["jab",.9,1],["low",1,0],["middle",1.3,1]]}],
 10:[{"name":NAMES[10],"rows":SEQUENCES[10]},{"name":"ВСТРЕЧНЫЙ","rows":[["cross",1.2,0],["upper",1.7,1]]},{"name":"ЛИСИЙ ХВОСТ","rows":[["upper",.9,1],["cross",1,0],["jab",1.3,1]]}],
 11:[{"name":NAMES[11],"rows":SEQUENCES[11]},{"name":"НАРЯД","rows":[["parry",1.2,0],["wristthrow",1.7,1]]},{"name":"ОЦЕПЛЕНИЕ","rows":[["wristthrow",.9,1],["parry",1,0],["clinch",1.3,1]]}],
 12:[{"name":NAMES[12],"rows":SEQUENCES[12]},{"name":"ПЕРЕКРЫТИЕ","rows":[["shoulder",1.2,0],["hammer",1.7,1]]},{"name":"ТЯЖЁЛЫЙ ГРУЗ","rows":[["hammer",.9,1],["shoulder",1,0],["hook",1.3,1]]}],
 13:[{"name":NAMES[13],"rows":SEQUENCES[13]},{"name":"МИМО КАССЫ","rows":[["slip",1.2,0],["hook",1.7,1]]},{"name":"КРИВОЙ КРУГ","rows":[["hook",.9,1],["slip",1,0],["upper",1.3,1]]}],
 31:[{"name":"С ПОДНОЖКИ","rows":[["front",1,1],["shoulder",1.8,0]]},{"name":"КРИВОЙ МАРШРУТ","rows":[["slip",0,0],["body",1.2,1],["hook",1.5,0]]},{"name":"ГРУЗОВАЯ СМЕНА","rows":[["clinch",.8,1],["hammer",2,0]]}],
 30:[{"name":"ЗВЁЗДНЫЙ ДОЖДЬ","rows":[["star",1,1],["star",1,0],["star",1.3,1]]},{"name":"ШАГ СКВОЗЬ ДЫМ","rows":[["blink",0,0],["palm",1.6,1]]},{"name":"НОЧНОЙ ВИХРЬ","rows":[["slip",0,0],["front",2,1]]}],
 14:[
 {"name":"ВСТРЕЧНОЕ КОЛЕНО","rows":[["knee",3.0,1]]},
 {"name":"ТРИ ВЫСОТЫ","rows":[["low",1.0,1],["middle",1.1,1],["high",1.4,1]]},
 {"name":"ДЮЙМОВЫЙ УДАР","rows":[["inch",3.2,1]]}],
 15:[
 {"name":"НИЗКАЯ ЛИНИЯ","rows":[["lowchain",.55,0],["lowchain",.55,1],["lowchain",.6,0],["lowchain",.65,1],["palm",.9,0]]},
 {"name":"ЦЕПНЫЕ КУЛАКИ","rows":[["chain",.5,1],["chain",.5,0],["chain",.5,1],["chain",.5,0],["chain",.6,1],["chain",.8,0]]},
 {"name":"ТРИ ПРЯМЫХ","rows":[["chain",.95,0],["chain",.95,1],["chain",1.15,0]]}],
 16:[
 {"name":"КРУГОВОЙ ПРИГОВОР","rows":[["front",3.0,1]]},
 {"name":"ПО ЭТАЖАМ","rows":[["body",.8,0],["cross",.9,1],["middle",1.6,1]]},
 {"name":"ВСТРЕЧНЫЙ НАТИСК","rows":[["parry",0,0],["cross",1.0,1],["high",1.9,1]]}],
 17:[
 {"name":"ПЕРЕХВАТ И БРОСОК","rows":[["parry",0,0],["wristthrow",3.0,1]]},
 {"name":"ЗАЛОМ И ПОДСЕЧКА","rows":[["clinch",.6,0],["sweep",1.0,1],["throw",1.6,0]]},
 {"name":"БЛИЖНИЙ КОНТРОЛЬ","rows":[["palm",.8,1],["body",.8,0],["wristthrow",1.8,1]]}],
18:[{"name": "ЛЕВАЯ ПЕЧАТЬ", "rows": [["jab", 0.6, 1], ["cross", 1.4, 0], ["hook", 1.2, 0]]}, {"name": "ПО ЭТАЖАМ", "rows": [["low", 0.8, 1], ["body", 0.9, 0], ["upper", 1.6, 0]]}, {"name": "ИРЛАНДСКИЙ НАТИСК", "rows": [["cross", 0.9, 0], ["front", 2.3, 1]]}],
19:[{"name": "ЭКСПРЕСС ДОМОЙ", "rows": [["body", 0.7, 0], ["elbow", 1.1, 1], ["knee", 1.5, 1]]}, {"name": "БЛИЖНИЙ КОНТАКТ", "rows": [["parry", 0, 0], ["palm", 0.9, 1], ["wristthrow", 2.2, 1]]}, {"name": "БЕЗ ЛИШНИХ СЛОВ", "rows": [["jab", 0.65, 0], ["cross", 0.8, 1], ["hook", 0.8, 0], ["upper", 1.15, 1]]}],
20:[{"name": "СТАЛЬНОЙ МОЛОТ", "rows": [["cross", 1.0, 0], ["hammer", 2.3, 1]]}, {"name": "НЕОСТАНОВИМЫЙ", "rows": [["shoulder", 1.3, 1], ["body", 0.9, 0], ["cross", 1.5, 1]]}, {"name": "ПРОТОКОЛ ЗАХВАТА", "rows": [["clinch", 0.7, 0], ["throw", 2.6, 1]]}],
21:[{"name": "НЕОСПОРИМЫЙ", "rows": [["middle", 1.0, 1], ["flyingknee", 2.4, 1]]}, {"name": "ПРЫЖОК И КОЛЕНО", "rows": [["elbow", 1.0, 0], ["flyingknee", 2.4, 1]]}, {"name": "ТРИ ЭТАЖА", "rows": [["low", 0.8, 1], ["middle", 1.0, 1], ["high", 1.7, 1]]}],
22:[{"name": "ВОСЕМЬ БЕССМЕРТНЫХ", "rows": [["slip", 0, 0], ["palm", 0.8, 0], ["body", 0.8, 1], ["hook", 1.1, 0], ["front", 1.0, 1]]}, {"name": "ПУСТАЯ ЧАШКА", "rows": [["parry", 0, 0], ["palm", 1.0, 1], ["upper", 1.3, 0], ["sweep", 1.0, 1]]}, {"name": "ПЬЯНЫЙ ДРАКОН", "rows": [["slip", 0, 0], ["elbow", 1.0, 0], ["front", 2.2, 1]]}],
23:[{"name": "КРУГ КАПОЭЙРЫ", "rows": [["middle", 1.2, 1], ["high", 2.1, 1]]}, {"name": "ДЖИНГА И РАСТЕЙРА", "rows": [["slip", 0, 0], ["rasteira", 1.2, 1], ["front", 2.0, 1]]}, {"name": "АРМАДА", "rows": [["middle", 0.9, 1], ["front", 1.0, 1], ["middle", 1.5, 1]]}],
24:[{"name": "ТЯЖЁЛАЯ СМЕНА", "rows": [["body", 0.9, 0], ["body", 0.9, 1], ["hook", 1.7, 0]]}, {"name": "ЖЕЛЕЗНЫЙ ПОДБОРОДОК", "rows": [["guard", 0, 0], ["upper", 1.5, 1], ["elbow", 1.9, 0]]}, {"name": "БАР ЗАКРЫВАЕТСЯ", "rows": [["clinch", 0.7, 0], ["knee", 1.0, 1], ["hook", 1.7, 0]]}],

26:[{"name":"ЖЕЛЕЗНЫЙ ПРАВЫЙ","rows":[["jab",0.7,0],["cross",1.25,1],["hook",1.55,0]]}, {"name":"ПО ПЕЧЕНИ","rows":[["body",0.95,0],["body",1.05,1],["upper",1.45,0]]}, {"name":"РЕСТЛЕРСКИЙ НАТИСК","rows":[["slip",0,0],["hook",1.0,1],["shoulder",1.8,1]]}],
27:[{"name":"БРЮССЕЛЬСКАЯ ДВОЙНОЙ КИК","rows":[["middle",1.0,1],["front",2.1,1]]}, {"name":"ТРИ УРОВНЯ","rows":[["low",0.8,1],["middle",1.0,1],["high",1.55,1]]}, {"name":"КИНОПРЫЖОК","rows":[["elbow",0.9,0],["flyingknee",2.2,1]]}],
28:[{"name":"ЖИДКИЙ КЛИНОК","rows":[["intercept",1.0,0],["cross",1.1,1],["hammer",1.8,1]]}, {"name":"МЕТАЛЛИЧЕСКИЙ ТАРАН","rows":[["shoulder",1.4,1],["body",1.1,0],["cross",1.4,1]]}, {"name":"ХОЛОДНОЕ ПРЕСЛЕДОВАНИЕ","rows":[["parry",0,0],["jab",0.8,0],["cross",1.1,1],["hook",1.3,0]]}],
29:[{"name":"ЧУЖОЙ ОБЛИК","rows":[["morph",0,1]]},{"name":"ПЕЧАТЬ ДУШ","rows":[["soulfire",2,1]]},{"name":"ПРИЗРАЧНОЕ ПЛАМЯ","rows":[["energy",2,1]]}],
25:[{"name": "Я ЗНАЮ КУНГ-ФУ", "rows": [["chain", 0.5, 0], ["chain", 0.5, 1], ["palm", 0.9, 0], ["high", 1.5, 1]]}, {"name": "ПЕРЕЗАГРУЗКА", "rows": [["parry", 0, 0], ["intercept", 1.0, 0], ["body", 0.9, 1], ["front", 1.5, 1]]}, {"name": "ПО ТУ СТОРОНУ", "rows": [["slip", 0, 0], ["palm", 0.9, 1], ["chain", 0.7, 0], ["wristthrow", 1.8, 1]]}]
}
static func pick(id:int,random:RandomNumberGenerator) -> Dictionary:
	if not VARIANTS.has(id):return {"name":NAMES[id],"moves":sequence(id),"index":-1}
	var index:=random.randi_range(0,2)
	return {"name":VARIANTS[id][index].name,"moves":variant_sequence(id,index),"index":index}
static func variant_sequence(id:int,index:int) -> Array:
	var spec:Dictionary=VARIANTS[id][index]
	var result:Array=[]
	for row in spec.rows:
		var kind:String=row[0]
		var duration:=.18 if kind in ["chain","lowchain"] else (.92 if kind in ["groin","wristthrow","throw","front"] else (.67 if kind=="inch" else .55))
		if id==15 and index==2:duration=.25
		if kind in ["high","flyingknee","middle","rasteira"]:duration={"high":1.28,"flyingknee":1.0,"middle":1.0,"rasteira":.97}[kind]
		if id in [47,51]:duration*=1.28
		if id in [48,50]:duration*=.72
		result.append({"name":spec.name,"kind":kind,"power":float(row[1]),"duration":duration,"cost":0.0,"hand":int(row[2]),"special":true})
	return result
