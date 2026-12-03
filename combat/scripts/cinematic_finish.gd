extends Node2D
# Isolated cinematic timeline. No live combat input or damage rules are changed.
const CUSTOM=[0,1,2,11,14,20,22]
var game
var winner
var target
var time:float=0
var last:int=-1
var id:int=-1
var debris:Array=[]
var marks:Array=[]
var prop:String=""
var prop_pos:=Vector2.ZERO
var prop_angle:float=0
var raised:bool=false
var done:bool=false
var flash:float=0
var origin:Vector2
var opponent_origin:Vector2

func begin(w,t)->void:
	winner=w
	target=t
	id=w.hero_id
	time=0
	last=-1
	debris.clear()
	marks.clear()
	prop=""
	raised=false
	done=false
	flash=0
	origin=w.position
	opponent_origin=t.position
	z_index=20
	target.down=false
	target.current_move={}
	target.stunned=0
	target.rotation=0
	winner.current_move={}
	winner.stunned=0
	winner.walk=0
	show()

func burst(p:Vector2,amount:int=22,glass:bool=false)->void:
	for i in range(amount):
		debris.append({"p":p,"v":Vector2(randf_range(-170,170),randf_range(-260,55)),"life":randf_range(.6,1.4),"glass":glass})
	if not glass:marks.append(p)

func cue(n:int,kind:String="hit")->bool:
	if n<=last:return false
	last=n
	game.play_sound(kind)
	flash=.09
	return true

func pose(actor,hand:Vector2,dt:float)->void:
	actor.aim[1]=hand
	actor.aim_timeout[1]=0
	actor.step(dt)

func strike(kind:String,duration:float=.65)->void:
	winner.start_move({"name":"Добивалити","kind":kind,"cost":0,"power":0,"duration":duration,"hand":1})

func sever(p:Vector2)->void:
	target.head_lost=true
	debris.append({"p":p,"v":Vector2(winner.facing*210,-310),"life":1.6,"head":true,"tex":target.textures.head})
	burst(p,36)

func tick(dt:float)->bool:
	time+=dt
	flash=maxf(0,flash-dt)
	var dir:float=winner.facing
	var chest:Vector2=target.body_global()
	var head:Vector2=target.head_global()
	var t:float=time
	if id==0:
		winner.position.x=lerpf(origin.x,opponent_origin.x-dir*98,smoothstep(0,.65,t))
		if t<.85:pose(winner,Vector2(-42,-20),dt)
		elif t<1.55:
			pose(winner,Vector2(112,16),dt)
			if t>1.08 and cue(0):burst(chest,40);target.chest_mark=true
		elif t<2.2:
			pose(winner,Vector2(48,5),dt)
			prop="heart"
		else:
			pose(winner,Vector2(12,-108),dt)
			raised=true
		if t>1.45:prop="heart";prop_pos=winner.hand_global(1);winner.blood_hand=true
		if t>2.3:target.down=true
	elif id==1:
		if t>.25 and cue(0):strike("low");burst(chest,7)
		if t<1.25:
			winner.step(dt)
			target.rotation=-dir*smoothstep(.45,1.1,t)*1.12
			target.position.y=target.anchor_y+85*smoothstep(.45,1.1,t)
		else:
			if cue(1):strike("middle",.85)
			winner.step(dt)
			if t>1.62 and cue(2):sever(target.head_global());target.down=true
	elif id==2:
		if t>.3 and cue(0):strike("upper",1.0)
		winner.step(dt)
		if t>.84 and cue(1):sever(head);target.down=true
	elif id==11:
		prop="pistol"
		pose(winner,Vector2(105,-30),dt)
		prop_pos=winner.hand_global(1)
		for i in range(8):
			if t>.75+i*.25 and cue(i):burst(chest+Vector2(0,(i%3-1)*22),10);target.chest_mark=true;target.rotation=dir*.08
		if t>2.65:target.down=true
	elif id==14:
		winner.position.x=lerpf(origin.x,opponent_origin.x-dir*92,smoothstep(0,.65,t))
		pose(winner,Vector2(48,12) if t<1.1 else Vector2(102,15),dt)
		if t>1.18 and cue(0):burst(chest,32);target.chest_mark=true;target.down=true
		if t>1.8 and t<2.7:
			winner.position.x=lerpf(origin.x,opponent_origin.x,smoothstep(1.8,2.7,t))
			winner.position.y=winner.anchor_y-115*sin(PI*clampf((t-1.8)/.9,0,1))
		if t>2.7 and cue(1,"body"):burst(target.body_global(),25)
	elif id==22:
		prop="bottle"
		if t<1.5:
			pose(winner,Vector2(20,-65),dt)
			prop_pos=winner.hand_global(1)
			prop_angle=-dir*1.1
		else:
			pose(winner,Vector2(100,-25),dt)
			prop_angle=dir*(t-1.5)*9
			prop_pos=winner.hand_global(1).lerp(head,smoothstep(1.5,2.0,t))
			if t>2.0 and cue(0):burst(head,36,true);burst(head,16);target.down=true
			if t>2.0:prop=""
	elif id==20:
		prop="shotgun"
		pose(winner,Vector2(105,30) if t<1.55 else Vector2(102,-35),dt)
		prop_pos=winner.hand_global(1)
		prop_angle=dir*(.55 if t<1.55 else -.1)
		if t>.85 and cue(0):burst(target.foot_global(1),25)
		if t>1.1:target.position.y=target.anchor_y+65*smoothstep(1.1,1.55,t)
		if t>2.0 and cue(1):target.head_lost=true;burst(target.head_global(),55);target.down=true
	if target.down:target.step(dt)
	else:target.queue_redraw()
	for i in range(debris.size()-1,-1,-1):
		var d:Dictionary=debris[i]
		d.life-=dt
		if d.life<=0:debris.remove_at(i);continue
		d.p+=d.v*dt
		d.v.y+=550*dt
		if d.p.y>560:d.p.y=560;d.v*=.15
	if t>3.2:
		done=true
		winner.victory_pose=true
	queue_redraw()
	return done

func _draw()->void:
	if not is_instance_valid(winner) or not is_instance_valid(target):return
	for p in marks:
		draw_circle(p,9,Color("#791c26"))
	for d in debris:
		var p:Vector2=d.p
		if d.get("head",false):
			draw_texture_rect(d.tex,Rect2(p-Vector2(30,35),Vector2(60,70)),false)
		elif d.get("glass",false):
			draw_colored_polygon(PackedVector2Array([p,p+Vector2(8,-5),p+Vector2(3,10)]),Color("#bce7df"))
		else:draw_circle(p,3.0,Color("#a51525"))
	if prop!="":
		draw_set_transform(prop_pos,prop_angle,Vector2(winner.facing,1))
		match prop:
			"heart":
				draw_circle(Vector2(0,-7),9,Color("#941c2b"))
				draw_circle(Vector2(11,-7),9,Color("#b42a37"))
				draw_colored_polygon(PackedVector2Array([Vector2(-9,-4),Vector2(19,-4),Vector2(5,16)]),Color("#9d202d"))
			"bottle":
				draw_rect(Rect2(-8,-32,16,46),Color("#3b7856"))
				draw_rect(Rect2(-4,-44,8,15),Color("#54976c"))
				draw_rect(Rect2(-8,-13,16,15),Color("#e6d9ad"))
			"pistol":
				draw_rect(Rect2(-5,-10,34,13),Color("#343b43"))
				draw_rect(Rect2(-4,0,12,17),Color("#212830"))
			"shotgun":
				draw_rect(Rect2(-26,-6,85,10),Color("#3b424a"))
				draw_rect(Rect2(-38,0,25,13),Color("#72513a"))
				draw_rect(Rect2(10,5,23,7),Color("#72513a"))
		draw_set_transform(Vector2.ZERO)
	if flash>0 and prop in ["pistol","shotgun"]:
		draw_circle(prop_pos+Vector2(winner.facing*(55 if prop=="shotgun" else 30),0),17,Color("#ffcf77"))
