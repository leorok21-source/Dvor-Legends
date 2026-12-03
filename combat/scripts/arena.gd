extends Node2D
const ART=preload("res://assets/fight/arena.webp")
const SPRITES=preload("res://scripts/fight_sprite.gd")
var game
var shots:Array=[]
var arm:Dictionary={}
var sparks:Array=[]
var freeze:=0.0
var was_brutal:=false

func visible_rect()->Rect2:
	return game.screen_bounds

func launch(actor,kind:String,power:float)->void:
	var shooter_left:bool=actor==game.a
	var pos:Vector2=actor.projectile_origin(kind,int(actor.current_move.get("hand",1)))
	var target=game.b if shooter_left else game.a
	var aim:Vector2=target.body_global()
	var speed:float=555 if kind=="star" else (310 if kind=="breath" else 435)
	var flight_time:=maxf(.1,absf(aim.x-pos.x)/speed)
	var vertical_speed:float=(aim.y-pos.y)/flight_time
	shots.append({"pos":pos,"left":shooter_left,"v":actor.facing*speed,"vy":vertical_speed,"kind":kind,"power":power,"life":2.6})
	game.play_sound("whoosh")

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
		var damage:float=shot.power*(.16 if block else 1)
		defender.receive_hit(damage,signf(shot.v)*damage*2,false)
		game.total_landed+=1
		var state:Dictionary=game.left_team[game.left_slot] if shot.left else game.right_team[game.right_slot]
		state.sp=minf(100,state.sp+10)
		impact(shot.pos,signf(shot.v),false)
		game.play_sound("block" if block else "hit")
		shots.remove_at(index)

func impact(pos:Vector2,direction:float,brutal:bool)->void:
	freeze=.05
	for i in (9 if game.data.battery_saver else 20):
		sparks.append({"p":pos,"v":Vector2(direction*game.fx_rng.randf_range(-80,275),game.fx_rng.randf_range(-230,65)),"t":.48,"c":Color("#b23136") if brutal and i%3 else Color("#ffce85")})

func finish(target,direction:float,brutal:bool)->void:
	was_brutal=brutal
	impact(target.body_global(),direction,brutal)
	if not brutal:return
	target.arm_lost=true
	arm={"p":target.position,"v":Vector2(direction*225,-285),"rot":0.0,"sign":target.facing,"id":target.hero_id,"scale":target.scale.x}

func effects(dt:float)->void:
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
	draw_texture_rect(ART,rect,false)
	for who in [game.a,game.b]:
		if is_instance_valid(who):
			draw_set_transform(Vector2(who.position.x,who.anchor_y+190),0,Vector2(1,.16))
			draw_circle(Vector2.ZERO,70,Color(0,0,0,.38))
	draw_set_transform(Vector2.ZERO)
	for shot in shots:
		var p:Vector2=shot.pos
		if shot.kind=="star":
			for k in 4:
				var v=Vector2.RIGHT.rotated(k*PI*.5+shot.life*18)
				draw_colored_polygon(PackedVector2Array([p,p+v*16,p+v.rotated(.72)*8]),Color("#d5e3eb"))
		else:
			var cloud:bool=shot.kind=="breath"
			var age:float=2.6-shot.life
			var dir:=signf(shot.v)
			var shade:=Color("#526c28") if cloud else Color("#13645d")
			var light:=Color("#bad473") if cloud else (Color("#f5be69") if shot.kind=="soulfire" else Color("#92ffcb"))
			var length:=minf(age*absf(shot.v),85)
			for j in range(12,-1,-1):
				var t:=j/12.0
				var offset:=Vector2(-dir*t*length,sin(age*10+t*8)*t*10)
				var radius:float=(13+9*sin(t*PI)) if cloud else (3+12*(1-t))
				draw_circle(p+offset,radius*1.3,Color(shade,.26),true,-1,true)
				draw_circle(p+offset+Vector2(0,cos(t*9+age*7)*5),radius*.72,Color(light,.24 if cloud else .56),true,-1,true)
			if not cloud:
				draw_set_transform(p,0,Vector2(dir,1))
				draw_colored_polygon(PackedVector2Array([Vector2(-19,-6),Vector2(-8,-15),Vector2(9,-13),Vector2(17,-4),Vector2(12,2),Vector2(11,10),Vector2(4,13),Vector2(-2,6),Vector2(-14,4)]),light)
				draw_colored_polygon(PackedVector2Array([Vector2(1,-6),Vector2(11,-8),Vector2(6,-1),Vector2(1,-1)]),Color("#18322e"))
				draw_set_transform(Vector2.ZERO)
	for part in sparks:draw_line(part.p,part.p-part.v*.024,part.c,3,true)
	if not arm.is_empty():
		draw_set_transform(arm.p,arm.rot,Vector2(arm.sign,1)*arm.scale)
		draw_texture_rect_region(SPRITES.atlas(arm.id),Rect2(-145,-191,290,348),SPRITES.region(9))
		draw_set_transform(Vector2.ZERO)
