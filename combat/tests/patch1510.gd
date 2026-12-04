extends SceneTree
const Data=preload("res://scripts/data.gd")
const Casino=preload("res://scripts/casino.gd")
const Bank=preload("res://scripts/portrait_bank.gd")
var errors=[]
var capture=false
func expect(ok:bool,label:String):
	if not ok:errors.append(label)
func _initialize():run.call_deferred()
func snapshot(name_:String,area:=Rect2i()):
	if not capture:return
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	if area.has_area():
		im=im.get_region(area)
		im.resize(area.size.x*2,area.size.y*2,Image.INTERPOLATE_LANCZOS)
	expect(im.save_png(OS.get_environment("DVOR_SHOTS")+"/"+name_+".png")==OK,name_)
func casino_checks():
	var d=Data.new()
	d.save_path="user://payout-regression-%d.json"%OS.get_process_id()
	var c=Casino.new(d)
	for row in [["slot",15900],["blackjack",300],["natural",400],["push",100],["loss",0],["poker",2500],["pair",1000]]:
		d.coins=1000
		d.casino_state={}
		if row[0]=="slot":
			c.select_game("slots")
			c.spin(100)
			d.casino_state.reels=[0,0,0]
			d.casino_state.payout=c.slot_payout(d.casino_state.reels,100)
			c.finish_spin()
		elif row[0] in ["poker","pair"]:
			c.select_game("poker")
			c.poker_deal(100)
			d.casino_state.cards=[1,14,2,15,7] if row[0]=="poker" else [1,14,2,5,7]
			d.casino_state.held=[true,true,true,true,true]
			c.poker_draw()
		else:
			d.coins-=100
			var cards=[9,8] if row[0]!="natural" else [0,9]
			var opp=[9,7] if row[0] in ["blackjack","natural"] else ([9,8] if row[0]=="push" else [9,12])
			d.casino_state={"game":"blackjack","phase":"play","bet":100,"player":cards,"dealer":opp}
			c.settle_blackjack()
		expect(d.coins==900+int(row[1]) and d.casino_state.payout==row[1],"paid "+row[0])
		var reload_=Data.new()
		reload_.save_path=d.save_path
		reload_.load_game()
		var reopened=Casino.new(reload_)
		reopened.finish_spin()
		reopened.settle_blackjack()
		reopened.poker_draw()
		expect(reload_.coins==d.coins,"reopen "+row[0])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(d.save_path))
func run():
	capture="--capture" in OS.get_cmdline_user_args()
	casino_checks()
	var g=load("res://main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.set_physics_process(false)
	g.data.coins=500000
	for id in range(26,42):
		g.show_yard()
		g.open_screen("roster")
		g.choose_hero(id)
		g.recruit_selected()
		expect(g.data.is_open(id),"hire %d"%id)
		g.put_in_team(0)
		expect(g.data.team[0]==id,"equip %d"%id)
		var img=Bank.texture(id).get_image()
		expect(img!=null and img.get_used_rect().has_area(),"texture %d"%id)
		for outfit in [0,1,2,3,4,5,6]:
			g.data.fighters[id].outfit=outfit
			for enemy in [false,true]:
				var actor=g.actor_for(id,enemy)
				actor.costume=outfit
				expect(actor.textures.head==Bank.texture(id) and actor.facing==(-1 if enemy else 1),"face %d/%d"%[id,outfit])
				actor.step(.016)
				actor.free()
		g.data.fighters[id].outfit=0
		g.begin_battle()
		expect(g.a.hero_id==id and g.a.textures.head==Bank.texture(id),"battle %d"%id)
		g.arena.show()
		g.entry_a=0
		g.entry_b=0
		g.a.position.x=470
		g.b.position.x=800
		g.dialogue={}
		g.events.clear()
		g.notice_time=0
		g.ui.queue_redraw()
		if id==31:await snapshot("alkash")
		if id==33:
			await snapshot("cinema")
			for k in 10:
				g.a.costume=7+k
				g.a.accessories=[68+k,55]
				g.a.queue_redraw()
				await snapshot("wardrobe%d"%k)
			g.a.costume=0
			g.a.accessories=[]
			g.a.start_move({"name":"Прямой","kind":"cross","duration":.65,"power":1,"cost":0,"hand":1})
			for i in 30:g.a.step(.01)
			await snapshot("collar",Rect2i(350,102,332,282))
	print("PORTRAITS & CASINO ",errors)
	g.stop_audio()
	g.free()
	quit(0 if errors.is_empty() else 1)
