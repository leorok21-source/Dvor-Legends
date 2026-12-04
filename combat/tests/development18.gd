extends SceneTree
const Data=preload("res://scripts/data.gd")
var errors:Array=[]
func check(value:bool,label:String)->void:
	if not value:errors.append(label)
func _initialize()->void:run.call_deferred()
func run()->void:
	var d=Data.new()
	d.save_path="user://growth-test-%d.json"%OS.get_process_id()
	d.coins=100000
	d.trading_clock=func():return {"weekday":2,"hour":12}
	d.personal_item(0,true)
	check(d.fighters[0].wear and d.fighters[0].personal and d.coins==99100,"market purchase")
	d.personal_item(0,false)
	check(not d.fighters[0].wear,"unequip")
	for i in 19:d.upgrade_move(0,1)
	var coins:int=d.coins
	d.upgrade_move(0,1)
	check(d.fighters[0].levels==[1,20,1] and d.coins==coins,"independent levels and cap")
	var job_id:=1
	while posmod(hash(str(job_id)+":9"),5)!=0:job_id+=1
	d.jobs.append({"id":job_id,"hero":9,"route":0,"finish":2,"duration":1,"paused":0,"loot":{"coins":0},"journal":[]})
	var report:Dictionary=d.claim_job(job_id,5)
	check(report.ok and report.loot.has("personal") and d.fighters[9].personal and not d.fighters[10].personal,"owner-only expedition reward")
	var saved=Data.new()
	saved.save_path=d.save_path
	saved.load_game()
	check(saved.fighters[0].levels==[1,20,1] and saved.fighters[0].personal,"saved progress")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(d.save_path))
	var g=load("res://main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.set_physics_process(false)
	var state=g.data.fighters.duplicate(true)
	var balance=g.data.coins
	for id in Data.HEROES.size():
		check(Data.Dev.RANK[id] in range(5) and not Data.Dev.ITEM[id].is_empty(),"catalog")
		g.dojo_hero=id
		g.start_dojo()
		for n in 3:
			g.dojo_special(n)
			check(g.a.special_name==g.Specials.VARIANTS[id][n].name,"demo %d/%d"%[id,n])
	g.dojo_enemy=42
	g.dojo_behavior=1
	g.dojo_manual=false
	g.start_dojo()
	for i in 120:g.combat_step(.016)
	g.a.receive_hit(100000,1,false)
	check(not g.a.down and g.a.health==g.a.real_hp_max and g.b.held_guard,"practice rules")
	g.dojo_finish()
	check(g.mode=="finisher" and not g.controls.option("brutal",false),"combo")
	g.end_finisher()
	g.exit_dojo()
	check(g.data.fighters==state and balance==g.data.coins,"practice isolation")
	g.test_mode=false
	g.data.sound=false
	g.data.voices_enabled=true
	g.data.effects_volume=1
	for adult in [false,true]:
		g.set_text_mode(adult)
		check(g.voice_player.playing and g.voice_player.stream.get_length()>.2,"voice playback")
		check(("/adult/" in g.voice_player.stream.resource_path)==adult,"voice mode")
	g.stop_audio()
	g.free()
	print("DEVELOPMENT18 ",errors)
	quit(0 if errors.is_empty() else 1)
