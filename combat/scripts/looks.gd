extends RefCounted
const STYLES: Array=[
	[
		{
			"name": "Бригада",
			"kind": "track",
			"top": "343d4c",
			"pants": "343d4c",
			"trim": "c8b584",
			"band": "",
			"price": 450
		},
		{
			"name": "Подпольный клуб",
			"kind": "shorts",
			"top": "222222",
			"pants": "27272e",
			"trim": "dfddd0",
			"band": "",
			"price": 650
		},
		{
			"name": "Кожаный авторитет",
			"kind": "vest",
			"top": "302c29",
			"pants": "27272e",
			"trim": "a57a4c",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Красная повязка · Ryu",
			"kind": "gi",
			"top": "e4e0cc",
			"pants": "e4e0cc",
			"trim": "22252b",
			"band": "c43a32",
			"price": 450
		},
		{
			"name": "Кобра · додзё",
			"kind": "gi",
			"top": "25292d",
			"pants": "25292d",
			"trim": "d3ae53",
			"band": "",
			"price": 650
		},
		{
			"name": "Оранжевый воин",
			"kind": "gi",
			"top": "df7a24",
			"pants": "df7a24",
			"trim": "263f78",
			"band": "263f78",
			"price": 850
		}
	],
	[
		{
			"name": "Кровавый спорт",
			"kind": "shorts",
			"top": "bc342f",
			"pants": "272631",
			"trim": "c9ac5c",
			"band": "",
			"price": 450
		},
		{
			"name": "Кикбоксёр",
			"kind": "thai",
			"top": "a83131",
			"pants": "a83131",
			"trim": "d5b063",
			"band": "",
			"price": 650
		},
		{
			"name": "В поисках приключений",
			"kind": "shorts",
			"top": "b89257",
			"pants": "b89257",
			"trim": "342c28",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Али · белый ринг",
			"kind": "boxing",
			"top": "ece9db",
			"pants": "ece9db",
			"trim": "242934",
			"band": "",
			"price": 450
		},
		{
			"name": "Бой с тенью · тренировка",
			"kind": "track",
			"top": "293542",
			"pants": "293542",
			"trim": "cad3d3",
			"band": "",
			"price": 650
		},
		{
			"name": "Рокки · итальянский жеребец",
			"kind": "boxing",
			"top": "b62c36",
			"pants": "b62c36",
			"trim": "ece4d6",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Красная куртка самбо",
			"kind": "sambo",
			"top": "b43e3d",
			"pants": "b43e3d",
			"trim": "25292e",
			"band": "",
			"price": 450
		},
		{
			"name": "Синий чемпион",
			"kind": "sambo",
			"top": "315c91",
			"pants": "315c91",
			"trim": "ded9c9",
			"band": "",
			"price": 650
		},
		{
			"name": "Белое дзюдоги",
			"kind": "gi",
			"top": "e2dfce",
			"pants": "e2dfce",
			"trim": "24282f",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Хворанг · добок",
			"kind": "dobok",
			"top": "e4e3d8",
			"pants": "e4e3d8",
			"trim": "244e8b",
			"band": "e2ddd0",
			"price": 450
		},
		{
			"name": "Хворанг · байкер",
			"kind": "vest",
			"top": "a24c35",
			"pants": "252830",
			"trim": "c8c0a3",
			"band": "294777",
			"price": 650
		},
		{
			"name": "Бэк · чёрный пояс",
			"kind": "dobok",
			"top": "e7e6da",
			"pants": "e7e6da",
			"trim": "252830",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Тайский чемпион",
			"kind": "thai",
			"top": "393856",
			"pants": "393856",
			"trim": "d6b363",
			"band": "9d312c",
			"price": 450
		},
		{
			"name": "Онг-Бак · бинты",
			"kind": "thai",
			"top": "7e563a",
			"pants": "7e563a",
			"trim": "d1c7a0",
			"band": "",
			"price": 650
		},
		{
			"name": "Золотой стадион",
			"kind": "thai",
			"top": "b89445",
			"pants": "b89445",
			"trim": "9b292d",
			"band": "9b292d",
			"price": 850
		}
	],
	[
		{
			"name": "Белое кудоги",
			"kind": "gi",
			"top": "e2dfd2",
			"pants": "e2dfd2",
			"trim": "22252d",
			"band": "",
			"price": 450
		},
		{
			"name": "Синее кудоги",
			"kind": "gi",
			"top": "2e4d75",
			"pants": "2e4d75",
			"trim": "d5d2c6",
			"band": "",
			"price": 650
		},
		{
			"name": "Чёрный мастер",
			"kind": "gi",
			"top": "2b2c32",
			"pants": "2b2c32",
			"trim": "b68b54",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Французский ринг",
			"kind": "savate",
			"top": "e1dccc",
			"pants": "252d3b",
			"trim": "b4483e",
			"band": "",
			"price": 450
		},
		{
			"name": "Синий сават",
			"kind": "savate",
			"top": "365b94",
			"pants": "365b94",
			"trim": "e2dfd2",
			"band": "",
			"price": 650
		},
		{
			"name": "Парижский чемпион",
			"kind": "savate",
			"top": "9d343d",
			"pants": "30303c",
			"trim": "d1ae65",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Кровавый спорт",
			"kind": "shorts",
			"top": "bc342f",
			"pants": "272631",
			"trim": "c9ac5c",
			"band": "",
			"price": 450
		},
		{
			"name": "Кикбоксёр",
			"kind": "thai",
			"top": "a83131",
			"pants": "a83131",
			"trim": "d5b063",
			"band": "",
			"price": 650
		},
		{
			"name": "В поисках приключений",
			"kind": "shorts",
			"top": "b89257",
			"pants": "b89257",
			"trim": "342c28",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Али · белый ринг",
			"kind": "boxing",
			"top": "ece9db",
			"pants": "ece9db",
			"trim": "242934",
			"band": "",
			"price": 450
		},
		{
			"name": "Бой с тенью · тренировка",
			"kind": "track",
			"top": "293542",
			"pants": "293542",
			"trim": "cad3d3",
			"band": "",
			"price": 650
		},
		{
			"name": "Рокки · итальянский жеребец",
			"kind": "boxing",
			"top": "b62c36",
			"pants": "b62c36",
			"trim": "ece4d6",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Спецназ",
			"kind": "swat",
			"top": "242c34",
			"pants": "242c34",
			"trim": "62737d",
			"hat": "swat",
			"band": "",
			"price": 450
		},
		{
			"name": "Американский коп",
			"kind": "police",
			"top": "294c72",
			"pants": "243444",
			"trim": "d5b257",
			"hat": "uscap",
			"band": "",
			"price": 650
		},
		{
			"name": "Парадная форма",
			"kind": "police",
			"top": "6f8394",
			"pants": "354656",
			"trim": "b53939",
			"hat": "police",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Синяя роба",
			"kind": "overalls",
			"top": "2e3b50",
			"pants": "2e3b50",
			"trim": "858b90",
			"hat": "whitehelmet",
			"band": "",
			"price": 450
		},
		{
			"name": "Серая роба",
			"kind": "overalls",
			"top": "767a7a",
			"pants": "686c6d",
			"trim": "c1c2b8",
			"hat": "none",
			"band": "",
			"price": 650
		},
		{
			"name": "Кожаное пальто",
			"kind": "coat",
			"top": "332d29",
			"pants": "30343b",
			"trim": "66564b",
			"hat": "furcap",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Пиджак и шапка",
			"kind": "drunk",
			"top": "71503c",
			"pants": "4b4b49",
			"trim": "ada390",
			"hat": "knit",
			"band": "",
			"price": 450
		},
		{
			"name": "Тельняшка ВДВ",
			"kind": "telnyashka",
			"top": "d8d8cc",
			"pants": "576557",
			"trim": "2f5683",
			"hat": "beret",
			"band": "",
			"price": 650
		},
		{
			"name": "Грязный костюм",
			"kind": "drunk",
			"top": "888477",
			"pants": "36567c",
			"trim": "504f47",
			"hat": "none",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Кулаки ярости",
			"kind": "tank",
			"top": "eee9d7",
			"pants": "2e527c",
			"trim": "1e2630",
			"shoe": "kungfu",
			"hat": "none",
			"band": "",
			"price": 450
		},
		{
			"name": "Игра смерти",
			"kind": "dragon",
			"top": "ebc52d",
			"pants": "ebc52d",
			"trim": "171e24",
			"shoe": "yellow",
			"hat": "none",
			"band": "",
			"price": 650
		},
		{
			"name": "Выход дракона",
			"kind": "kungfugi",
			"top": "e7e4d7",
			"pants": "222a32",
			"trim": "c5c5bc",
			"shoe": "kungfu",
			"hat": "none",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Чёрный чаншань",
			"kind": "changshan",
			"top": "20282b",
			"pants": "20282b",
			"trim": "666c63",
			"shoe": "kungfu",
			"hat": "none",
			"band": "",
			"price": 450
		},
		{
			"name": "Белый костюм",
			"kind": "blazer",
			"top": "e9e8df",
			"pants": "e9e8df",
			"trim": "bebfb8",
			"shoe": "white",
			"hat": "none",
			"band": "",
			"price": 650
		},
		{
			"name": "Зал Вин Чун",
			"kind": "kungfugi",
			"top": "e6e6dd",
			"pants": "253e5b",
			"trim": "d6d7cb",
			"shoe": "kungfu",
			"hat": "none",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Чёрное кимоно",
			"kind": "gi",
			"top": "242a30",
			"pants": "242a30",
			"trim": "939c98",
			"shoe": "bare",
			"hat": "none",
			"band": "",
			"price": 450
		},
		{
			"name": "Уокер",
			"kind": "walker",
			"top": "9a7159",
			"pants": "375570",
			"trim": "d6c4a0",
			"shoe": "brown",
			"hat": "none",
			"band": "",
			"price": 650
		},
		{
			"name": "Турнирный мастер",
			"kind": "gi",
			"top": "e4e2d6",
			"pants": "e4e2d6",
			"trim": "242a30",
			"shoe": "bare",
			"hat": "none",
			"band": "",
			"price": 850
		}
	],
	[
		{
			"name": "Айкидо · хакама",
			"kind": "hakama",
			"top": "202a30",
			"pants": "17222b",
			"trim": "4f5a60",
			"shoe": "bare",
			"hat": "none",
			"band": "",
			"price": 450
		},
		{
			"name": "Кожаная куртка",
			"kind": "leather",
			"top": "282c2c",
			"pants": "28333e",
			"trim": "777a6c",
			"shoe": "black",
			"hat": "none",
			"band": "",
			"price": 650
		},
		{
			"name": "Тёмный костюм",
			"kind": "blazer",
			"top": "30363b",
			"pants": "30363b",
			"trim": "121d25",
			"shoe": "black",
			"hat": "none",
			"band": "",
			"price": 850
		}
	]
,
[{"name": "Изумрудный ринг", "kind": "shorts", "top": "b38b65", "pants": "285b43", "trim": "d6b564", "shoe": "bare", "hat": "none", "band": "", "tattoo": "grigor", "price": 550}, {"name": "Пресс-конференция", "kind": "blazer", "top": "36475b", "pants": "36475b", "trim": "d9d8ce", "shoe": "black", "hat": "none", "band": "", "pinstripe": true, "price": 750}, {"name": "Красный угол", "kind": "shorts", "top": "b38b65", "pants": "a13c36", "trim": "d9c779", "shoe": "bare", "hat": "none", "band": "", "tattoo": "grigor", "gloves": true, "price": 950}],
[{"name": "Перевозчик", "kind": "blazer", "top": "202c34", "pants": "202c34", "trim": "e4e0d0", "shoe": "black", "hat": "none", "band": "", "tie": true, "price": 550}, {"name": "Механик", "kind": "leather", "top": "5b6354", "pants": "27343d", "trim": "7b8672", "shoe": "black", "hat": "none", "band": "", "price": 750}, {"name": "Адреналин", "kind": "tank", "top": "dedbcc", "pants": "354553", "trim": "a48d64", "shoe": "black", "hat": "none", "band": "", "tie": true, "price": 950}],
[{"name": "Модель 1984", "kind": "leather", "top": "252c30", "pants": "293038", "trim": "939e9b", "shoe": "black", "hat": "none", "band": "", "robot": 0, "price": 550}, {"name": "Повреждённая оболочка", "kind": "leather", "top": "252c30", "pants": "293038", "trim": "a8b8b6", "shoe": "black", "hat": "none", "band": "", "robot": 1, "price": 750}, {"name": "Эндоскелет", "kind": "endo", "top": "a5babd", "pants": "8eaaae", "trim": "d6e0d5", "shoe": "black", "hat": "none", "band": "", "robot": 2, "price": 950}],
[{"name": "На районе", "kind": "track", "top": "535854", "pants": "2d383d", "trim": "b1b4a3", "shoe": "black", "hat": "none", "band": "", "price": 550}, {"name": "Неоспоримый", "kind": "shorts", "top": "c49a76", "pants": "202b31", "trim": "b7a16b", "shoe": "bare", "hat": "none", "band": "", "tattoo": "boyka", "price": 750}, {"name": "Заключённый", "kind": "track", "top": "969b8d", "pants": "757e76", "trim": "d6d4c0", "shoe": "black", "hat": "none", "band": "", "prison": true, "price": 950}],
[{"name": "Пьяный мастер", "kind": "changshan", "top": "7a493a", "pants": "445d67", "trim": "c6aa73", "shoe": "kungfu", "hat": "none", "band": "", "sash": true, "price": 550}, {"name": "Дракон порта", "kind": "tank", "top": "ddd9c6", "pants": "6d5c49", "trim": "3a494e", "shoe": "kungfu", "hat": "none", "band": "", "price": 750}, {"name": "Полицейская история", "kind": "walker", "top": "657b61", "pants": "aba486", "trim": "38473e", "shoe": "brown", "hat": "none", "band": "", "price": 950}],
[{"name": "Сила круга", "kind": "capoeira", "top": "c29b78", "pants": "e0dfcc", "trim": "3c8d65", "shoe": "bare", "hat": "none", "band": "", "capoeira": true, "price": 550}, {"name": "Плачущий воин", "kind": "blazer", "top": "202b32", "pants": "202b32", "trim": "8b9491", "shoe": "black", "hat": "none", "band": "", "longhair": true, "price": 750}, {"name": "Двойной дракон", "kind": "vest", "top": "9d3c36", "pants": "66717a", "trim": "c6a66d", "shoe": "black", "hat": "none", "band": "", "gloves": true, "price": 950}],
[{"name": "Мачете", "kind": "vest", "top": "302c29", "pants": "303537", "trim": "a2926f", "shoe": "black", "hat": "none", "band": "", "tattoo": "trejo", "price": 550}, {"name": "Тюремный двор", "kind": "tank", "top": "d3ceba", "pants": "506c80", "trim": "354b5b", "shoe": "black", "hat": "none", "band": "", "tattoo": "trejo", "price": 750}, {"name": "Барный вышибала", "kind": "walker", "top": "80664e", "pants": "303d3e", "trim": "b5a170", "shoe": "black", "hat": "none", "band": "", "price": 950}],
[{"name": "Матрица", "kind": "coat", "top": "19282b", "pants": "19282b", "trim": "465953", "shoe": "black", "hat": "none", "band": "", "shades": true, "longhair": true, "price": 550}, {"name": "Джонни Мнемоник", "kind": "blazer", "top": "687579", "pants": "687579", "trim": "24363c", "shoe": "black", "hat": "none", "band": "", "tie": true, "price": 750}, {"name": "Сильверхенд", "kind": "vest", "top": "252c31", "pants": "625345", "trim": "a5b8bd", "shoe": "black", "hat": "none", "band": "", "cyberarm": true, "tattoo": "silver", "shades": true, "longhair": true, "price": 950}]
]

const EXTRA_STYLE_LOOKS: Dictionary={
	12:[
		{"name":"Прораб двора","kind":"work","top":"d8b13c","pants":"5a5e4d","trim":"e2dfd0","hat":"helmet","band":"","price":550},
		{"name":"Ветеран завода","kind":"overalls","top":"5d6974","pants":"3d4b57","trim":"c7b17a","hat":"none","band":"","price":750},
		{"name":"Силовик в жилете","kind":"vest","top":"3b302a","pants":"2a2f34","trim":"b99a63","hat":"none","band":"","price":950}
	],
	26:[
		{"name":"Рестлер","kind":"vest","top":"3a2f2b","pants":"25292d","trim":"cab07a","shoe":"black","hat":"none","band":"","price":550},
		{"name":"Харли и ковбой","kind":"leather","top":"3a2b28","pants":"2f3439","trim":"ad8b62","shoe":"black","hat":"none","band":"","price":750},
		{"name":"Город грехов","kind":"blazer","top":"24272d","pants":"24272d","trim":"c8c8c3","shoe":"black","hat":"none","band":"","price":950}
	],
	27:[
		{"name":"Кровавый спорт","kind":"shorts","top":"bc342f","pants":"272631","trim":"c9ac5c","shoe":"bare","hat":"none","band":"","price":550},
		{"name":"Кикбоксёр","kind":"thai","top":"a83131","pants":"a83131","trim":"d5b063","shoe":"bare","hat":"none","band":"","price":750},
		{"name":"Универсальный солдат","kind":"track","top":"7e8b7d","pants":"5e6b63","trim":"d2d0c2","shoe":"black","hat":"none","band":"","price":950}
	],
	28:[
		{"name":"Полицейский T-1000","kind":"police","top":"4a5d70","pants":"2d3f52","trim":"d1b66a","shoe":"black","hat":"police","band":"","price":550},
		{"name":"Жидкий металл","kind":"endo","top":"a8b7bc","pants":"95a5ab","trim":"d8e0dd","shoe":"black","hat":"none","band":"","robot":2,"price":750},
		{"name":"Мотошлем","kind":"police","top":"384a59","pants":"2a3948","trim":"c0b27d","shoe":"black","hat":"swat","band":"","price":950}
	],
	29:[
		{"name":"Кожаный плащ","kind":"coat","top":"1c1f24","pants":"1c1f24","trim":"6d5f55","shoe":"black","hat":"none","band":"","price":550},
		{"name":"Финальная битва","kind":"vest","top":"202428","pants":"202428","trim":"b8b7b0","shoe":"black","hat":"none","band":"","price":750},
		{"name":"Жёлтая жилетка","kind":"changshan","top":"be9d3c","pants":"1e2328","trim":"464d53","shoe":"kungfu","hat":"none","band":"","price":950}
	]
}
const EXTRA_BASE_LOOKS: Dictionary={
	26:{"name":"Боксёр","kind":"boxing","top":"ece9db","pants":"ece9db","trim":"242934","shoe":"bare","hat":"none","band":""},
	27:{"name":"Кикбоксёр","kind":"thai","top":"a83131","pants":"a83131","trim":"d5b063","shoe":"bare","hat":"none","band":""},
	28:{"name":"Детектив","kind":"police","top":"4a5d70","pants":"2d3f52","trim":"d1b66a","shoe":"black","hat":"police","band":""},
	29:{"name":"Колдун","kind":"changshan","top":"2b2322","pants":"2b2322","trim":"a6925b","shoe":"kungfu","hat":"none","band":""}
}
const ACCESSORIES: Array=["Без аксессуара","Кепка","Цепочка","Барсетка","Красная бандана","Чёрная шапка","Очки","Золотые часы","Спортивная сумка","Белые бинты","Красная кепка","Серебряная цепь","Синий напульсник","Белая повязка","Берет","Козырёк","Ушанка","Каска хром","Кожаный жилет","Джинсовый жилет","Жилет дорожника","Дутая безрукавка","Тельняшка сверху","Шарф в клетку","Крест на цепи","Жетон","Красный ремень","Ремень с бляхой","Поясная сумка","Пояс каратиста","Монтажный пояс","Наколенники","Щитки","Белые гетры","Красные гетры","Бинты на голени","Манжеты на брюки","Чёрные перчатки","Красные бинты","Кожаный браслет","Серебряные часы","Чёрный рюкзак","Сумка почтальона","Спортивные очки","Золотые очки"]
static func look(hero:int,variant:int) -> Dictionary:
	if variant<4 or variant>6:
		return {}
	if hero>=30:
		var idx=variant-4
		var ninja=hero==30
		return {"name":(["Ночной караул","Пепельный странник","Красный туман"] if ninja else ["Пиджак грузчика","Телогрейка","На рыбалке"])[idx],"kind":(["gi","track","changshan"] if ninja else ["blazer","work","vest"])[idx],"top":(["273d50","839398","854347"] if ninja else ["795f49","585f4a","39444e"])[idx],"pants":["252f3c","43504a","383038"][idx],"trim":"ada996","hat":"none","band":"","shoe":"black","price":450}
	if EXTRA_STYLE_LOOKS.has(hero):
		return EXTRA_STYLE_LOOKS[hero][variant-4]
	return STYLES[clampi(hero,0,STYLES.size()-1)][variant-4]
static func price(kind:String,value:int,hero:int) -> int:
	if value==0: return 0
	return int(look(hero,value).price) if kind=="outfit" and value>=4 else (150 if kind=="outfit" else (110+value*30 if value<=12 else 180+((value-13)%6)*55))

const CATEGORIES:Array=["ГОЛОВА","КОРПУС","ПОЯС","НОГИ","РУКИ"]
static func slot(value:int) -> String:
	if value in [1,4,5,10,13,14,15,16,17]: return "head"
	if value in [2,11,24,25]: return "neck"
	if value in [3,8,41,42]: return "bag"
	if value in [6,43,44]: return "eyes"
	if value in [18,19,20,21,22]: return "torso"
	if value in [26,27,28,29,30]: return "belt"
	if value==31: return "knee"
	if value in [32,33,34,35,36]: return "shin"
	if value==23:return "scarf"
	return "wrist"
static func category(value:int) -> int:
	var part:=slot(value)
	if part in ["head","eyes"]:return 0
	if part in ["neck","bag","torso","scarf"]:return 1
	if part=="belt":return 2
	if part in ["knee","shin"]:return 3
	return 4
static func category_items(group:int) -> Array:
	var result:Array=[]
	for id in range(1,ACCESSORIES.size()):
		if category(id)==group:result.append(id)
	return result

const POLICE:Dictionary={"kind":"police","top":"3e5366","pants":"283b4e","trim":"b53736","band":""}

const BASES:Array=[{"name": "Советская форма", "kind": "police", "top": "687687", "pants": "354656", "trim": "a13235", "band": "", "hat": "police"}, {"name": "Прораб", "kind": "work", "top": "e0b52f", "pants": "555746", "trim": "dadccf", "band": "", "hat": "helmet"}, {"name": "Помятый вид", "kind": "drunk", "top": "6b7058", "pants": "51575b", "trim": "a8a293", "band": "", "hat": "none"}, {"name": "Кулаки ярости", "kind": "tank", "top": "eee9d7", "pants": "2e527c", "trim": "1e2630", "shoe": "kungfu", "hat": "none", "band": "", "price": 450}, {"name": "Чёрный чаншань", "kind": "changshan", "top": "20282b", "pants": "20282b", "trim": "666c63", "shoe": "kungfu", "hat": "none", "band": "", "price": 450}, {"name": "Чёрное кимоно", "kind": "gi", "top": "242a30", "pants": "242a30", "trim": "939c98", "shoe": "bare", "hat": "none", "band": "", "price": 450}, {"name": "Айкидо · хакама", "kind": "hakama", "top": "202a30", "pants": "17222b", "trim": "4f5a60", "shoe": "bare", "hat": "none", "band": "", "price": 450},{"name": "Изумрудный ринг", "kind": "shorts", "top": "b38b65", "pants": "285b43", "trim": "d6b564", "shoe": "bare", "hat": "none", "band": "", "tattoo": "grigor", "price": 550},{"name": "Перевозчик", "kind": "blazer", "top": "202c34", "pants": "202c34", "trim": "e4e0d0", "shoe": "black", "hat": "none", "band": "", "tie": true, "price": 550},{"name": "Модель 1984", "kind": "leather", "top": "252c30", "pants": "293038", "trim": "939e9b", "shoe": "black", "hat": "none", "band": "", "robot": 0, "price": 550},{"name": "На районе", "kind": "track", "top": "535854", "pants": "2d383d", "trim": "b1b4a3", "shoe": "black", "hat": "none", "band": "", "price": 550},{"name": "Пьяный мастер", "kind": "changshan", "top": "7a493a", "pants": "445d67", "trim": "c6aa73", "shoe": "kungfu", "hat": "none", "band": "", "sash": true, "price": 550},{"name": "Сила круга", "kind": "capoeira", "top": "c29b78", "pants": "e0dfcc", "trim": "3c8d65", "shoe": "bare", "hat": "none", "band": "", "capoeira": true, "price": 550},{"name": "Мачете", "kind": "vest", "top": "302c29", "pants": "303537", "trim": "a2926f", "shoe": "black", "hat": "none", "band": "", "tattoo": "trejo", "price": 550},{"name": "Матрица", "kind": "coat", "top": "19282b", "pants": "19282b", "trim": "465953", "shoe": "black", "hat": "none", "band": "", "shades": true, "longhair": true, "price": 550}]
static func character_look(hero:int,variant:int) -> Dictionary:
	if variant>=4:
		return look(hero,variant)
	var base:Dictionary
	if hero==31:
		base={"kind":"work","top":"73584c","pants":"46524f","trim":"b49c87","hat":"none","band":"","shoe":"black"}
	elif hero==30:
		base={"kind":"gi","top":"263441","pants":"1d2834","trim":"9eaaab","hat":"none","band":"","shoe":"kungfu"}
	elif EXTRA_BASE_LOOKS.has(hero):
		base = EXTRA_BASE_LOOKS[hero].duplicate()
	else:
		base = BASES[hero-11].duplicate()
	if variant>0:
		base.kind="track"
		base.top=["3f7158","76558b","a38a62"][variant-1]
		base.pants=base.top
	return base
