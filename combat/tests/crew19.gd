extends SceneTree
var failures:Array=[]
func check(value:bool,label:String)->void:
	if not value:failures.append(label)
func _initialize()->void:run.call_deferred()
func run()->void:
	var g=load("res://main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.set_physics_process(false)
	for id in range(47,52):
		check(g.data.is_open(id),"roster")
		g.dojo_hero=id
		for suit in 3:
			g.data.fighters[id].outfit=suit
			g.start_dojo()
			check(g.a.textures.head!=null and g.a.costume==suit and g.data.Looks.crew_texture(id,suit)!=null,"appearance")
		g.data.fighters[id].outfit=0
		g.start_dojo()
		for n in 3:
			g.dojo_special(n)
			var name_:String=g.Specials.VARIANTS[id][n].name
			check(g.a.special_name==name_,"special "+name_)
			for t in 180:g.combat_step(.016)
		for hand in 2:
			for dir in [-1,1]:
				g.a.facing=dir
				var point=g.a.hand_global(hand)+g.a.global_transform.basis_xform(Vector2(dir*42,-13))
				check(point.distance_to(g.a.projectile_origin("pistol",hand))<.01,"muzzle")
		g.a.facing=1
		g.dojo_finish()
		for t in 1000:
			if g.mode!="finisher":break
			g.tick_finisher(.016)
		check(g.mode=="battle","finish")
		if "--capture" in OS.get_cmdline_user_args():
			g.dojo_special(2 if id==48 else 1)
			g.a.step(.18)
			g.arena.show()
			g.ui.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(OS.get_environment("DVOR_SHOTS")+"/crew%d.png"%id)==OK,"capture")
	# Keep the existing fighter checks and exercise the expanded cosmetic catalogue.
	check(g.data.Looks.ACCESSORIES.size()==114,"expanded arsenal catalogue")
	g.dojo_hero=47
	g.start_dojo()
	for item in range(78,114):
		g.a.accessories=[item]
		g.a.accessory=item
		for dir in [-1,1]:
			g.a.facing=dir
			g.a.queue_redraw()
			await process_frame
			check(g.a.has_accessory(item),"equipped cosmetic %d"%item)
		if "--capture" in OS.get_cmdline_user_args() and item in [78,79,82,91,105]:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(OS.get_environment("DVOR_SHOTS")+"/crew_weapon%d.png"%item)==OK,"weapon capture")
	g.stop_audio()
	g.free()
	print("CREW19 ",failures)
	quit(0 if failures.is_empty() else 1)
