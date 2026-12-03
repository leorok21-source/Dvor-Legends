extends SceneTree
func _initialize():run.call_deferred()
func run():
	var game=load("res://main.tscn").instantiate()
	game.test_mode=true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.rng.seed=782
	game.begin_battle()
	for tick in 2400:
		game.combat_step(1.0/120)
		if game.total_landed>0:break
	if game.total_landed==0:
		quit(1)
		return
	if "--capture" in OS.get_cmdline_user_args():
		game.ui.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(OS.get_environment("DVOR_CAPTURE"))!=OK:
			quit(1)
			return
	print("Classic fight verified, landed hits: ",game.total_landed)
	game.stop_audio()
	game.free()
	quit()
