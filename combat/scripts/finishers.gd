extends RefCounted

# Ordered by the stable save-game fighter index. The last beat gets the slow close-up.
const TRACKS=[
 ["Дворовый почерк","jab body hook"],["Красный пояс","front parry front"],["Три этажа","low middle flyingknee"],
 ["Глухой угол","jab jab body upper"],["На лопатки","clinch sweep throw"],["Над крышей","high flyingknee high"],
 ["Восемь точек","elbow knee elbow flyingknee"],["Захлопнуть дверь","cross sweep shoulder"],["Поворот ключа","front slip front"],
 ["Гаражная двойка","body middle"],["Лисья петля","slip jab upper"],["Протокол","parry clinch wristthrow"],
 ["После смены","shoulder hammer shoulder"],["Качели","slip hook slip upper"],["На расстоянии дюйма","intercept chain knee inch"],
 ["Одна линия","parry chain chain chain palm"],["Полный оборот","middle cross high front"],["Чужая инерция","parry wristthrow clinch throw"],
 ["До гонга","jab elbow knee cross"],["В тесном коридоре","intercept clinch elbow hammer"],["Стальная хватка","hammer shoulder clinch throw"],
 ["Выше сетки","low flyingknee high flyingknee"],["Пустой стакан","slip palm slip high front"],["Круг без разрыва","rasteira high middle front"],
 ["Последний дубль","body clinch hammer elbow"],["Между кадрами","palm slip chain front"],["У канатов","body jab body hook upper"],
 ["Над рингом","front high flyingknee flyingknee"],["Текучая сталь","palm intercept shoulder hammer"],["Сборщик теней","palm chain cross upper"],
 ["Дымовой след","blink chain slip high"],["Последний автобус","slip shoulder body hammer"],
["Гора не сдвинется","clinch hammer throw"],
["Последний раунд","clinch knee throw"],
["Лучший из лучших","parry front high"],
["Финишная прямая","shoulder clinch hammer"],
["Двойной натиск","middle flyingknee front"],
["Последний гонг","body hook upper"],
["Северный приговор","cross middle high"],
["Гром Бангкока","clinch elbow flyingknee"],
["Путь дракона","palm sweep front"],
["Ночной охотник","rasteira middle front"],
["Урок хороших манер","body upper hook"],
["Вопрос решён","jab cross hook"],
["Дело закрыто","front cross hammer"],
["Проход закрыт","shoulder hammer"],
["Последнее чтение","body hook upper headbutt"],
["Приговор исполнен","shoulder elbow cross hammer"],
["Четвёртая стена","slip jab slash spin flyingknee"],
["Финальный допрос","body elbow knee body upper"],
["Охота окончена","lunge silver middle slash"],
["Выключен","shoulder body hook hammer"]
]
static func combination(id:int) -> Array:
	return [["←","↓","Рука"],["↓","→","Нога"],["→","←","Рука"],["←","→","Нога"]][id%4]

static func moves(id:int) -> Array:
	var result=[]
	var kinds=TRACKS[id][1].split(" ")
	for i in kinds.size():
		result.append({"name":TRACKS[id][0],"kind":kinds[i],"cost":0,"power":0,"hand":i%2,"duration":.72 if i==kinds.size()-1 else .37})
	return result

const LINES=[
 "Своих во дворе не бросают.","Пояс завязал покрепче.","До третьего удара редко доходит.",
 "Гонг уже прозвенел.","Место на ковре свободно.","Выше только антенна.",
 "Считай локти заново.","Ритм сбился? Так и задумано.","Поворот был за мной.",
 "До гаража провожу.","Рыжего за углом не ждали?","Протокол подпишешь утром.",
 "Всё, перекрытие держит.","Земля опять качнулась.","Мне и ладони хватило.",
 "По центру очередь закрыта.","Круг замкнулся.","Спасибо за инерцию.",
 "Последнее слово за левой.","Коридор свободен.","Нагрузка в пределах нормы.",
 "Вот теперь приземлился.","Стакан цел? Тогда порядок.","Музыка кончилась, круг остался.",
 "Смена окончена.","Ты видел только первый кадр.","У канатов стало тихо.",
 "Крыши сегодня низко.","Сталь запоминает форму.","Твоё эхо заговорит моим голосом.",
 "Дым рассеется раньше следа.","Мой автобус ещё не ушёл.",
"Гора не сдвинется.",
"Последний раунд.",
"Лучший из лучших.",
"Финишная прямая.",
"Двойной натиск.",
"Последний гонг.",
"Северный приговор.",
"Гром Бангкока.",
"Путь дракона.",
"Ночной охотник.",
"Всё, урок окончен.",
"Вопрос закрыли.",
"На этом всё.",
"Разговор окончен.",
"Вопрос закрыт!","Приговор приведён в исполнение.","Ну всё, титры пошли.","Я тебя предупреждал.","Охота окончена.","Бой закончен."
]
