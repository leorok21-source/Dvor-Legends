extends RefCounted

# The first value sets preferred attack range; the other two are preferred
# actions inside and outside that range. The ordinary style pool supplies variety.
const PLANS=[
 [153,"body","jab"],[174,"cross","high"],[182,"knee","middle"],[148,"upper","jab"],
 [134,"throw","clinch"],[188,"middle","high"],[140,"elbow","middle"],[145,"throw","front"],
 [180,"cross","front"],[159,"cross","middle"],[147,"hook","jab"],[137,"wristthrow","clinch"],
 [136,"shoulder","cross"],[146,"upper","slip"],[165,"intercept","front"],[143,"chain","palm"],
 [186,"cross","front"],[134,"wristthrow","parry"],[155,"hook","low"],[141,"elbow","sweep"],
 [132,"hammer","shoulder"],[183,"elbow","flyingknee"],[157,"slip","front"],[175,"rasteira","middle"],
 [139,"clinch","cross"],[162,"chain","front"],[149,"body","jab"],[190,"cross","high"],
 [151,"hammer","intercept"],[265,"palm","energy"],[320,"sweep","star"],[141,"shoulder","front"],
[140,"hammer","palm"],
[170,"hook","clinch"],
[170,"jab","front"],
[170,"shoulder","hook"],
[170,"flyingknee","front"],
[170,"jab","hook"],
[170,"cross","middle"],
[170,"elbow","knee"],
[170,"palm","front"],
[170,"front","middle"],
[205,"elbow","knife"],
[245,"intercept","pistol"],
[195,"parry","front"],
[135,"hammer","shoulder"],
[150,"body","hook"],[163,"elbow","cross"],[158,"jab","flyingknee"],[134,"upper","body"],[172,"intercept","lunge"],[138,"hammer","shoulder"]
]
static func walk(actor, distance:float) -> float:
	var reach:float=PLANS[actor.style_id][0]
	if distance>reach+15:return actor.facing
	if distance<reach-18:return -actor.facing*(.75 if reach>200 else .3)
	return 0.0

static func choice(id:int,distance:float,pool:Array) -> Array:
	var plan:Array=PLANS[id]
	var preferred=plan[1] if distance<=plan[0] else plan[2]
	for row in pool:
		if row[1]==preferred:return row
	return []
