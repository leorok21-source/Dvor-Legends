extends Node2D
const ART=preload("res://assets/fight/arena.webp")
const SPRITES=preload("res://scripts/fight_sprite.gd")
var game
var shots:Array=[]
var arm:Dictionary={}
var sparks:Array=[]
var freeze:=0.0
var dissolves:Array=[]
var was_brutal:=false

func visible_rect()->Rect2:
	return game.screen_bounds

func launch(actor,kind:String,power:float)->void:
	var shooter_left:bool=actor==game.a
	var pos:Vector2=actor.projectile_origin(kind,int(actor.current_move.get("hand",1)))
	var target=game.b if shooter_left else game.a
	var aim:Vector2=target.body_global()
	var speed:float=1200 if kind in ["pistol","service"] else 555 if kind=="star" else (310 if kind=="breath" else 435)
	var flight_time:=maxf(.1,absf(aim.x-pos.x)/speed)
	var vertical_speed:float=(aim.y-pos.y)/flight_time
	shots.append({"pos":pos,"left":shooter_left,"v":actor.facing*speed,"vy":vertical_speed,"kind":kind,"power":power,"rank":int(actor.current_move.get("fx_level",1)),"life":2.6})
	game.play_sound("shot" if kind in ["service","pistol"] else "whoosh")

func travel(dt:float)->void:
	for index in range(shots.size()-1,-1,-1):
		var shot:Dictionary=shots[index]
		var old:Vector2=shot.pos
		shot.pos+=Vector2(shot.v,shot.vy)*dt
		shot.life-=dt
		var defender=game.b if shot.left else game.a
		if shot.life<=0 or absf(shot.pos.x-640)>850:
			shots.remove_at(index)
			continue
		var top:Vector2=defender.head_global()-Vector2(35,25)
		var hurt=Rect2(top,Vector2(70,213))
		if shot.kind=="breath":hurt=hurt.grow(15)
		if defender.down or not (hurt.has_point(old) or hurt.has_point(shot.pos) or hurt.has_point(Geometry2D.get_closest_point_to_segment(hurt.get_center(),old,shot.pos))):continue
		var block:bool=defender.held_guard or defender.current_move.get("kind","") in ["guard","parry"]
		var defense:float=float((game.right_team[game.right_slot] if shot.left else game.left_team[game.left_slot]).get("defense",0))
		var damage:float=shot.power*(.16 if block else 1)*(1-defense)
		defender.receive_hit(damage,signf(shot.v)*damage*2,false)
		game.total_landed+=1
		var state:Dictionary=game.left_team[game.left_slot] if shot.left else game.right_team[game.right_slot]
		state.sp=minf(100,state.sp+10)
		if shot.kind in ["energy","soulfire"]:dissolves.append({"p":shot.pos,"time":0.0})
		impact(shot.pos,signf(shot.v),false)
		rank_effect(shot.pos,int(shot.get("rank",1)))
		game.play_sound("block" if block else "hit")
		shots.remove_at(index)

func impact(pos:Vector2,direction:float,brutal:bool)->void:
	freeze=.05
	if not brutal:return
	for i in (9 if game.data.battery_saver else 20):
		sparks.append({"p":pos,"v":Vector2(direction*game.fx_rng.randf_range(-80,275),game.fx_rng.randf_range(-230,65)),"t":.48,"c":Color("#b23136")})

func finish(target,direction:float,brutal:bool)->void:
	was_brutal=brutal
	impact(target.body_global(),direction,brutal)
	if not brutal:return
	target.arm_lost=true
	arm={"p":target.position,"v":Vector2(direction*225,-285),"rot":0.0,"sign":target.facing,"id":target.hero_id,"scale":target.scale.x,"tint":target.accent,"upper":target.textures.upperarm,"lower":target.textures.forearm,"fist":target.textures.fist}

func effects(dt:float)->void:
	for i in range(dissolves.size()-1,-1,-1):
		dissolves[i].time+=dt
		if dissolves[i].time>.32:dissolves.remove_at(i)
	for index in range(sparks.size()-1,-1,-1):
		var part:Dictionary=sparks[index]
		part.t-=dt
		if part.t<0:sparks.remove_at(index);continue
		part.p+=part.v*dt
		part.v.y+=570*dt
	if not arm.is_empty() and arm.p.y<563:
		arm.v.y+=720*dt
		arm.p+=arm.v*dt
		arm.rot+=dt*4
	queue_redraw()

func _draw()->void:
	if not is_instance_valid(game):return
	var rect=visible_rect()
	var background:Texture2D=ART
	if game.dojo:
		if game.dojo_arena==1:background=game.yard_texture
		elif game.dojo_arena>=2:background=game.city_textures[game.dojo_arena-2]
	elif game.battle_kind=="campaign":background=game.yard_texture
	elif game.battle_kind=="tower":background=preload("res://assets/art/tower.svg")
	elif game.battle_kind=="district":background=game.city_textures[clampi(game.district_id,0,3)]
	draw_texture_rect(background,rect,false)
	for who in [game.a,game.b]:
		if is_instance_valid(who):
			draw_set_transform(Vector2(who.position.x,who.anchor_y+190),0,Vector2(1,.16))
			draw_circle(Vector2.ZERO,70,Color(0,0,0,.38))
	draw_set_transform(Vector2.ZERO)
	if not game.tossed_phone.is_empty():
		draw_set_transform(game.tossed_phone.p,game.tossed_phone.t*7)
		draw_texture_rect(preload("res://assets/district/brick.png"),Rect2(-12,-24,24,48),false)
		draw_set_transform(Vector2.ZERO)
	for shot in shots:
		var p:Vector2=shot.pos
		if shot.kind in ["star","knife"]:
			draw_set_transform(p,shot.life*15 if shot.kind=="star" else Vector2(shot.v,shot.vy).angle(),Vector2.ONE)
			var blade:Texture2D=preload("res://assets/district/star.png") if shot.kind=="star" else preload("res://assets/district/knife.png")
			draw_texture_rect(blade,Rect2(-16,-16,32,32) if shot.kind=="star" else Rect2(-25,-6,50,12),false)
			draw_set_transform(Vector2.ZERO)
		elif shot.kind in ["pistol","service"]:
			draw_line(p,p-Vector2(shot.v,shot.vy).normalized()*17,Color("#fce5a2"),2,true)
		else:
			var cloud:bool=shot.kind=="breath"
			var age:float=2.6-shot.life
			var dir:=signf(shot.v)
			var shade:=Color("#526c28") if cloud else Color("#13645d")
			var light:=Color("#bad473") if cloud else Color("#92ffcb")
			var length:=minf(age*absf(shot.v),85)
			for j in range(12,-1,-1):
				var t:=j/12.0
				var offset:=Vector2(-dir*t*length,sin(age*10+t*8)*t*10)
				var radius:float=(13+9*sin(t*PI)) if cloud else (3+12*(1-t))
				draw_circle(p+offset,radius*1.3,Color(shade,.26),true,-1,true)
				draw_circle(p+offset+Vector2(0,cos(t*9+age*7)*5),radius*.72,Color(light,.24 if cloud else .56),true,-1,true)
			if not cloud:preload("res://scripts/soul_orb.gd").paint(self,p,18,age)
	for burst in dissolves:
		for j in (6 if game.data.battery_saver else 12):
			var dir:=Vector2.from_angle(j*2.4)
			draw_circle(burst.p+dir*burst.time*(100+j*7),3,Color(.4,1,.68,1-burst.time/.32))
	for part in sparks:draw_line(part.p,part.p-part.v*.024,part.c,3,true)
	if not arm.is_empty():
		draw_set_transform(arm.p,arm.rot,Vector2(arm.sign,1)*arm.scale)
		draw_texture_rect(arm.upper,Rect2(-16,-58,32,64),false,arm.tint)
		draw_texture_rect(arm.lower,Rect2(-14,0,28,57),false,arm.tint)
		draw_texture_rect(arm.fist,Rect2(-17,47,34,32),false)
		draw_set_transform(Vector2.ZERO)

func rank_effect(point:Vector2,level:int)->void:
	if level<5:return
	var count:=10 if level>=10 else 5
	for i in count:sparks.append({"p":point,"v":Vector2.from_angle(TAU*i/count)*180,"t":.32,"c":Color.GOLD if level>=10 else Color.SKY_BLUE})
