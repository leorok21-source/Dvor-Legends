extends RefCounted

const FILE = "user://combat-controls.cfg"
const POLICIES = ["Всегда","Случайно","В финалах","Никогда"]
var settings := ConfigFile.new()
var manual := false
var finger := -1
var axis := Vector2.ZERO
var jump := 0.0
var jump_ready := true
var chain := 0
var buffered := ""
var first := true

func load_preferences() -> void:
	first = settings.load(FILE) != OK

func option(key:String, fallback:Variant) -> Variant:
	if key=="brutal":return false
	return settings.get_value("input",key,fallback)

func change(key:String,value:Variant) -> void:
	if key in ["swap","offset"]:
		for field in ["pad_pos","strike_0","strike_1","strike_2","strike_3","strike_4"]:
			if settings.has_section_key("input",field):settings.erase_section_key("input",field)
	settings.set_value("input",key,value)
	settings.save(FILE)
	first=false

func reset() -> void:
	finger=-1
	axis=Vector2.ZERO
	jump=0
	jump_ready=true
	buffered=""
	chain=0

func center() -> Vector2:
	return option("pad_pos",Vector2(1090 if option("swap",false) else 190,460+int(option("offset",0))))

func radius() -> float:
	return 75*float(option("size",1.0))

func pad(position:Vector2,index:int,pressed:bool) -> bool:
	if not pressed:
		if index!=finger:return false
		finger=-1
		axis=Vector2.ZERO
		jump_ready=true
		return true
	if finger!=index:
		if finger!=-1 or position.distance_to(center())>radius()*1.35:return false
		finger=index
	var offset=(position-center())/radius()
	var sensitivity=float(option("sensitivity",1.0))
	axis=(offset*sensitivity).limit_length(1)
	if not option("stick",false):
		axis=Vector2(signf(axis.x) if absf(axis.x)>.30 else 0,signf(axis.y) if absf(axis.y)>.30 else 0)
	if axis.y>-.45:jump_ready=true
	return true

func step(actor,dt:float) -> void:
	if axis.y<-.45 and jump_ready and jump<=0 and not actor.down and actor.stunned<=0:
		jump=.52
		jump_ready=false
	jump=maxf(0,jump-dt)
	if not actor.down and not actor.throw_mode and actor.stunned<=0:
		if jump>0:actor.position.y-=96*sin(PI*jump/.52)
		elif axis.y>.45:actor.position.y+=38

func action_center(i:int) -> Vector2:
	var origin=center()
	var x=185 if option("swap",false) else 1095
	var inward=1 if option("swap",false) else -1
	var slots=[Vector2(-.68,-.7),Vector2(-.68,.7),Vector2(.68,-.7),Vector2(.68,.7),Vector2(inward*2.05,0)]
	return option("strike_%d"%i,Vector2(x,clampf(origin.y+60,335,565))+slots[i]*radius())

func nearest_handle(pos:Vector2) -> int:
	if pos.distance_to(center())<radius():return 5
	for i in 5:
		if pos.distance_to(action_center(i))<radius()*.7:return i
	return -1

func shift_handle(handle:int,pos:Vector2) -> void:
	var r=radius() if handle==5 else radius()*.65
	var location=pos.clamp(Vector2(r,190+r),Vector2(1280-r,586-r))
	settings.set_value("input","pad_pos" if handle==5 else "strike_%d"%handle,location)
