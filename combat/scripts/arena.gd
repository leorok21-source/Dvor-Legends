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
	var pos:Vector2=actor.body_global()+Vector2(actor.facing*50,-32)
	if kind=="quake":pos.y=actor.anchor_y+160
	shots.append({"pos":pos,"left":shooter_left,"v":actor.facing*(555 if kind=="star" else 435),"kind":kind,"power":power,"life":2.6})
	game.play_sound("whoosh")

func travel(dt:float)->void:
	for index in range(shots.size()-1,-1,-1):
		var shot:Dictionary=shots[index]
		var old:Vector2=shot.pos
		shot.pos.x+=shot.v*dt
		shot.life-=dt
		var defender=game.b if shot.left else game.a
		if shot.life<=0 or absf(shot.pos.x-640)>850:
			shots.remove_at(index)
			continue
		var top:Vector2=defender.head_global()-Vector2(35,25)
		var hurt=Rect2(top,Vector2(70,213))
		if shot.kind=="quake":hurt=Rect2(defender.foot_global(1)-Vector2(45,36),Vector2(90,76))
		if defender.down or old.y<hurt.position.y or old.y>hurt.end.y:continue
		if maxf(old.x,shot.pos.x)<hurt.position.x or minf(old.x,shot.pos.x)>hurt.end.x:continue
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
		elif shot.kind=="energy":
			draw_line(p,p-Vector2(signf(shot.v)*50,0),Color(.22,1,.6,.5),14,true)
			draw_circle(p,17,Color(.28,1,.60,.65))
			draw_circle(p,8,Color("#d0ffce"))
		else:draw_arc(p,38,PI,TAU,18,Color("#dfa265"),6,true)
	for part in sparks:draw_line(part.p,part.p-part.v*.024,part.c,3,true)
	if not arm.is_empty():
		draw_set_transform(arm.p,arm.rot,Vector2(arm.sign,1)*arm.scale)
		draw_texture_rect_region(SPRITES.atlas(arm.id),Rect2(-145,-191,290,348),SPRITES.region(9))
		draw_set_transform(Vector2.ZERO)
