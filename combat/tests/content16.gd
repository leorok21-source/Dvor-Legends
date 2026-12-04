extends SceneTree
const Data=preload("res://scripts/data.gd")
const Casino=preload("res://scripts/casino.gd")
var errors:Array=[]
func check(ok:bool,label:String):
	if not ok:errors.append(label)
func _initialize():run.call_deferred()
func run():
	var d=Data.new()
	d.save_path="user://district-test-%d.json"%OS.get_process_id()
	d.coins=30000
	d.player_level=35
	d.team=[42,43,44]
	d.fighters[0].owned_outfits.append(3)
	d.save_game()
	var f=FileAccess.open(d.save_path,FileAccess.READ)
	var legacy:Dictionary=JSON.parse_string(f.get_as_text())
	f.close()
	legacy.version=9
	legacy.fighters.resize(42)
	legacy.team=[0,9,10]
	legacy.inventory.erase("pie")
	legacy.erase("offer")
	f=FileAccess.open(d.save_path,FileAccess.WRITE)
	f.store_string(JSON.stringify(legacy))
	f.close()
	d=Data.new()
	d.save_path="user://district-test-%d.json"%OS.get_process_id()
	d.load_game()
	check(d.coins==30000 and 3 in d.fighters[0].owned_outfits and d.team==[0,9,10] and d.is_open(42) and not d.is_open(46),"old save")
	d.team=[42,43,44]
	d.trading_clock=func():return {"hour":12}
	d.buy_pies(5)
	d.eat_pies(d.team)
	d.eat_pies([42])
	check(d.inventory.pie==1 and d.fighters[42].pie_fights==6 and d.fighters[43].pie_fights==3,"pie stack")
	d.start_tower(5)
	check(d.tower_run.is_empty(),"call gate")
	d.finish_call(5)
	check(not d.offer_valid("tower",d.offer.until+1),"expiry")
	d.start_tower(5)
	check(d.tower_run.active and d.offer.is_empty(),"tower entrance")
	var hp:float=d.max_hp(42)
	for floor_ in 20:
		d.tower_run.phase="battle"
		d.tower_reward(true)
	check(is_equal_approx(d.max_hp(42)-hp,.05*Data.HEROES[42].hp) and d.tower_clears[5]==1 and not d.is_open(46),"permanent team reward")
	var saved:int=d.coins
	var again=Data.new()
	again.save_path=d.save_path
	again.load_game()
	check(not again.tower_reward(true).ok and again.coins==saved and again.tower_clears[5]==1,"one settlement")
	d.start_tower(2)
	d.tower_run.floor=15
	d.tower_run.phase="battle"
	d.tower_reward(true)
	check(d.is_open(46) and 45 in d.fighters[46].owned_accessories and 46 in d.fighters[0].owned_accessories,"deputy and clothes")
	d.finish_call(0)
	for id in [42,43,44]:
		var res=d.dispatch(id,3+id-42,60,-1,id==42)
		check(res.ok,"parallel jobs")
	for job in d.jobs.duplicate():
		job.choice=1
		job.loot.costume=4
		var report=d.claim_job(job.id,job.finish+400)
		check(report.ok and report.loot.costume in d.fighters[job.hero].owned_outfits,"targeted outfit")
	var hands=[[0,14,30,45,9],[0,13,30,45,9],[0,13,1,14,9],[0,13,26,45,9],[0,14,28,42,4],[0,2,5,7,9],[0,13,26,1,14],[0,13,26,39,9],[0,1,2,3,4],[9,10,11,12,0]]
	for i in hands.size():check(Casino.poker_rank(hands[i]).base==[0,100,250,500,1000,2000,3500,7500,15000,50000][i],"poker %d"%i)
	check(Casino.poker_rank([9,23,37,51,0]).base==1000,"high ace")
	for n in 37:
		check(Casino.roulette_return(n,n,10)==360,"straight up")
		check(Casino.roulette_return(n,37,10)+Casino.roulette_return(n,38,10)==(0 if n==0 else 20),"colour")
		check(Casino.roulette_return(n,39,10)+Casino.roulette_return(n,40,10)==(0 if n==0 else 20),"parity")
		check(Casino.roulette_return(n,41,10)+Casino.roulette_return(n,42,10)+Casino.roulette_return(n,43,10)==(0 if n==0 else 30),"dozens")
	var c=Casino.new(d)
	c.select_game("roulette")
	c.roulette_spin(10,37)
	c.finish_roulette()
	var balance:int=d.coins
	c.finish_roulette()
	check(d.coins==balance,"roulette pays once")
	var g=load("res://main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.set_physics_process(false)
	g.data.team=[42,43,44]
	g.data.player_level=35
	g.data.start_tower(0)
	for floor_ in [4,5]:
		g.data.tower_run.floor=floor_
		g.begin_battle(false,true)
		check(g.right_team.size()==1 and g.left_team.size()==3 and g.b.hero_id==(45 if floor_==4 else 46),"solo boss")
		g.combat_step(.016)
		check(g.battle_time==0,"intro gates fight")
		for i in 600:g.combat_step(.016)
		check(g.battle_time>0,"intro finishes")
		check(not g.music_player.playing,"no combat music")
	for id in range(42,47):
		for outfit in [0,4,5,6]:
			var a=g.actor_for(id)
			a.costume=outfit
			check(a.textures.head!=null and not Data.Looks.character_look(id,outfit).is_empty(),"outfit and face")
			for i in 3:check(not g.Specials.variant_sequence(id,i).is_empty(),"special")
			check(not g.Finishers.moves(id).is_empty(),"finish")
			a.free()
	# Start the range checks with fresh actors facing each other.
	g.begin_battle()
	g.a.position.x=450
	g.b.position.x=820
	g.a.facing=1
	g.b.facing=-1
	for kind in ["knife","pistol","service","energy","star","breath"]:
		for shooter in [g.a,g.b]:
			shooter.current_move={"kind":kind,"hand":1}
			shooter.position.x=450 if shooter==g.a else 820
			var target=g.b if shooter==g.a else g.a
			target.health=1000
			target.down=false
			g.arena.launch(shooter,kind,10)
			check(g.arena.shots[-1].pos.distance_to(shooter.projectile_origin(kind,1))<.01,"origin")
			for i in 180:g.arena.travel(.01)
			check(target.health<1000,"ranged damage "+kind)
	if "--capture" in OS.get_cmdline_user_args():
		g.data.team=[42,43,44]
		g.show_yard()
		await shot("yard")
		g.data.start_tower(0)
		g.data.tower_run.floor=5
		g.begin_battle(false,true)
		g.combat_step(.016)
		await shot("deputy")
		g.show_yard()
		g.casino_select("roulette")
		await shot("roulette")
		g.open_screen("expeditions")
		g.choose_route(10)
		await shot("studio")
	g.stop_audio()
	g.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(d.save_path))
	print("DISTRICT CONTENT ",errors)
	quit(0 if errors.is_empty() else 1)

func shot(label:String):
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	check(image.save_png(OS.get_environment("DVOR_SHOTS")+"/"+label+".png")==OK,label)
