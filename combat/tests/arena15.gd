extends SceneTree
var failed:Array=[]
func expect(ok:bool,label:String)->void:
	if not ok:failed.append(label)
func _initialize()->void:run.call_deferred()
func run()->void:
	var game=load("res://main.tscn").instantiate()
	game.test_mode=true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.test_mode=false
	game.data.sound=false
	game.data.highlights_enabled=false
	game.begin_battle()
	expect(game.mode=="fight_choice","pre-fight selection")
	game.select_mode(true)
	game.a.position.x=540
	game.b.position.x=712
	game.entry_a=0
	game.entry_b=0
	game.b.health=3000
	game.ai_b=999
	game.arena.show()
	game.b.hero_id=1
	for kind in ["arm_high","arm_low","leg_high","leg_low"]:
		game.a.stamina=100
		game.a.current_move={}
		game.b.stunned=0
		game.a.position.x=540
		game.b.position.x=698
		game.manual_hit(kind)
		expect(not game.a.current_move.is_empty(),"input "+kind)
		game.a.move_elapsed=game.a.move_duration*.45
		var prior:float=game.b.health
		game.resolve_move(game.a,game.b,game.left_team[game.left_slot])
		expect(game.b.health<prior,"melee contact "+kind)
	expect(game.arena.sparks.is_empty(),"ordinary hits do not emit sparks")
	game.a.current_move={}
	game.arena.freeze=0
	game.controls.axis=Vector2.LEFT
	game.combat_step(.01)
	expect(game.a.held_guard,"back guard")
	game.controls.axis=Vector2.ZERO
	game.a.position.x=380
	game.b.position.x=760
	for shot_kind in ["energy","soulfire","star","breath"]:
		for shooter in [game.a,game.b]:
			var target=game.b if shooter==game.a else game.a
			var hp:float=target.health
			game.arena.launch(shooter,shot_kind,1)
			var origin:Vector2=game.arena.shots[0].pos
			var joint:Vector2=shooter.head_global() if shot_kind=="breath" else shooter.hand_global(int(shooter.current_move.get("hand",1)))
			expect(origin.distance_to(joint)<48,"projectile release "+shot_kind)
			game.arena.travel(.02)
			expect(target.health==hp and game.arena.shots.size()==1,"projectile in flight")
			for tick in 160:game.arena.travel(.01)
			expect(target.health<hp and game.arena.shots.is_empty(),"projectile collision "+shot_kind)
	for scheme in [false,true]:
		game.controls.settings.set_value("input","stick",scheme)
		game.controls.pad(game.controls.center()+Vector2(0,-64),1,true)
		expect(game.controls.axis.y<-.4,"movement layout")
		game.controls.pad(game.controls.center(),1,false)
	game.controls.settings.set_value("input","brutal",false)
	game.b.down=true
	game.knockout(true)
	expect(game.mode=="finisher","automatic manual-mode finisher")
	for i in 1400:
		if game.mode!="finisher":break
		game.tick_finisher(.012)
	expect(game.mode=="result" and not game.b.arm_lost,"normal finish")
	game.show_yard()
	game.active_selected=1
	game.controls.settings.set_value("input","brutal",true)
	game.rehearse()
	game.start_finisher()
	for i in 1200:
		game.tick_finisher(.013)
		if game.fin_duration>0:break
	expect(game.fin_duration>0 and not game.b.head_lost and not game.b.arm_lost and not game.controls.option("brutal",false),"legacy adult preference still uses normal combo finish")
	game.end_finisher()
	game.show_yard()
	game.begin_battle()
	game.select_mode(false)
	var count:int=game.total_landed
	for i in 2400:
		game.combat_step(.00833)
		if game.total_landed>count:break
	expect(game.total_landed>count,"autobattle landed hit")
	if "--capture" in OS.get_cmdline_user_args():
		game.controls.manual=true
		game.b.hero_id=1
		game.b.current_move={}
		game.a.current_move={}
		game.a.stunned=0
		game.b.stunned=0
		game.a.position.x=460
		game.b.position.x=815
		game.arena.show()
		game.ui.queue_redraw()
		game.a.queue_redraw()
		game.b.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		expect(image!=null and image.get_width()>=1000,"render frame")
		if image!=null:expect(image.save_png(OS.get_environment("DVOR_CAPTURE"))==OK,"screenshot")
	print("ARENA15 ",failed)
	game.stop_audio()
	await create_timer(.2).timeout
	game.free()
	quit(0 if failed.is_empty() else 1)
