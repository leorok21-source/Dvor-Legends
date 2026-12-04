extends Node2D
var arena
var margin:=Vector2.ZERO
var screen_bounds:=Rect2(0,0,1280,720)
var overlay_layer:CanvasLayer
var controls=preload("res://scripts/controls.gd").new()
const Tactics=preload("res://scripts/tactics.gd")
const Finishers=preload("res://scripts/finishers.gd")
var layout_handle=-1
var fin_keys=[]
var encore=false
var fight_args=[]
var approved=false
var settings_return="yard"
var cinematic
var fin_time=0.0
var fin_duration=0.0
var fin_moves=[]
var fin_won=true
var soul
var auto_delay=0.0
var practice=false
var practice_origin="roster"

func control_screen() -> void:
	settings_return=mode
	mode="controls"

func select_pad(stick:bool) -> void:
	controls.change("stick",stick)
	mode=settings_return

func select_mode(manual:bool) -> void:
	controls.manual=manual
	approved=true
	if not begin_battle.callv(fight_args):show_yard()
	approved=false

func manual_hit(kind:String) -> void:
	if boss_intro>0 or not controls.manual or mode!="battle" or a.down or a.stunned>0 or b.down:return
	if not a.current_move.is_empty():
		if a.move_elapsed>a.move_duration*.55:controls.buffered=kind
		return
	if kind=="special":
		if left_team[left_slot].sp>=100 or not a.special_queue.is_empty():trigger_action(a,false)
		return
	var groups={"arm_high":["jab","cross","hook","palm","chain","intercept"],"arm_low":["body","lowchain","groin"],"leg_high":["high","spin","tornado","flyingknee"],"leg_low":["low","sweep","rasteira"]}
	if kind=="arm":kind="arm_high"
	if kind=="leg":kind="leg_high"
	if not groups.has(kind):return
	var pool=Moves.for_style(a.style_id).filter(func(row):return row[1] in groups[kind])
	var basic={"arm_high":["Верхний прямой","cross",1,.48,6,1],"arm_low":["Удар по корпусу","body",1,.54,7,0],"leg_high":["Высокий кик","high",1.38,.83,12,1],"leg_low":["Лоу-кик","low",1.06,.63,8,1]}
	if pool.is_empty():pool=[basic[kind]]
	var row=pool[controls.chain%pool.size()]
	if kind=="arm_high" and absf(b.position.x-a.position.x)>260 and a.style_id in [29,30,31]:
		row=["Заряд",{29:"energy",30:"star",31:"breath"}[a.style_id],1.1,.70,9,1]
	if a.stamina<row[4]:return
	controls.chain+=1
	a.special_action=false
	a.start_move({"name":row[0],"kind":row[1],"power":row[2],"duration":row[3],"cost":row[4],"hand":row[5]})
	play_sound("whoosh")

func final_bout() -> bool:
	return (battle_kind=="tower" and int(data.tower_run.floor)==int(Data.TOWERS[int(data.tower_run.id)].floors)) or (battle_kind=="tournament" and int(data.league.round)==2) or (battle_kind=="district" and district_round==4) or (battle_kind=="campaign" and data.completed==39)

func knockout(won:bool) -> void:
	if test_mode:
		finish_battle(won)
		return
	fin_won=won
	fin_keys.clear()
	fin_time=8
	mode="finish_prompt"
	encore=data.collection_complete((a if won else b).hero_id) and rng.randf()<.4
	if controls.manual and won:encore=false
	if controls.manual and won:
		start_finisher()
		return
	var policy=int(controls.option("finish",0))
	if policy==0 or (policy==1 and rng.randf()<.5) or (policy==2 and final_bout()):start_finisher()
	else:end_finisher()

func fin_input(symbol:String) -> void:
	fin_keys.append(symbol)
	if fin_keys.size()>3:fin_keys.pop_front()
	var basic=Finishers.combination(a.hero_id)
	if fin_keys==basic:
		encore=false
		start_finisher()
	var alt=basic.duplicate()
	alt.reverse()
	if fin_keys==alt and data.collection_complete(a.hero_id):
		encore=true
		start_finisher()

func start_finisher() -> void:
	if mode!="finish_prompt":return
	var winner=a if fin_won else b
	var target=b if fin_won else a
	mode="finisher"
	if winner.hero_id==48:fighter_voice(winner,"intro",true)
	play_sound("fin%d" % winner.hero_id)
	fin_time=0
	fin_duration=0
	winner.position.x=560 if fin_won else 720
	target.position.x=720 if fin_won else 560
	target.rotation=0
	target.fall=0
	target.fall_start_y=target.anchor_y
	target.position.y=target.anchor_y
	winner.walk=0
	winner.current_move={}
	winner.stunned=0
	fin_moves=Finishers.moves(winner.hero_id)
	if encore:
		var extra=Specials.variant_sequence(winner.hero_id,2)
		fin_moves=extra+fin_moves.slice(-1)
	play_sound("whoosh")

func tick_finisher(dt:float) -> void:
	fin_time+=dt
	var zoom_factor=1.0+.22*smoothstep(0,1.2,fin_time)
	get_viewport().canvas_transform=Transform2D(0,Vector2.ONE*zoom_factor,0,margin+Vector2(640,350)*(1-zoom_factor))
	var winner=a if fin_won else b
	var target=b if fin_won else a
	if is_instance_valid(cinematic):
		if cinematic.tick(dt):
			fin_duration+=dt
			if fin_duration>1.8:end_finisher()
		return
	if is_instance_valid(soul):
		var t=smoothstep(.15,2.5,fin_time)
		soul.position=target.position.lerp(winner.position,t)-Vector2(0,58*sin(t*PI))
		soul.scale=Vector2.ONE*(1-.85*t)
		soul.modulate.a=.65*(1-t)
		if fin_time<2.5:
			if not data.battery_saver or Engine.get_physics_frames()%4==0:
				particles.append({"pos":soul.position+Vector2(0,-40),"v":Vector2(fx_rng.randf_range(-35,35),-65),"life":.3})
			return
	elif not fin_moves.is_empty() or not winner.current_move.is_empty():
		if winner.current_move.is_empty():
			winner.start_move(fin_moves.pop_front())
			winner.move_hit=false
		var kind=winner.current_move.get("kind","")
		winner.step(dt*(.55 if fin_moves.is_empty() else .88))
		var phase=clampf(winner.move_elapsed/maxf(.01,winner.move_duration),0,1)
		if phase>=.4 and not winner.move_hit:
			winner.move_hit=true
			play_sound("hit")
			target.hit_flash=.15
		var beat=sin(phase*PI)
		target.rotation=winner.facing*.13*beat
		target.position.y=target.anchor_y
		if kind in ["throw","wristthrow","clinch","shoulder"]:
			target.rotation=-winner.facing*.82*beat
			target.position.y-=75*beat
		if kind in ["flyingknee","tornado","au"]:winner.position.y-=68*beat
		if winner.hero_id==22 and kind=="au":
			target.position.y-=25*beat
		if kind=="blink":winner.modulate.a=1-.92*beat
		else:winner.modulate.a=1
		return
	if fin_duration==0:
		arena.finish(target,winner.facing,false)
		winner.modulate.a=1
		target.fall=0
		target.fall_start_y=target.anchor_y
		var line=Finishers.LINES[winner.hero_id]
		dialogue={"text":line,"name":winner.fighter_name,"life":3.0,"pos":winner.head_global(),"left":fin_won}
		fighter_voice(winner,"finish",true)
	target.step(dt)
	winner.victory_pose=true
	winner.step(dt)
	fin_duration+=dt
	if fin_duration>2.1:end_finisher()

func end_finisher() -> void:
	if is_instance_valid(cinematic):cinematic.queue_free()
	cinematic=null
	get_viewport().canvas_transform=Transform2D(0,margin)
	if is_instance_valid(a):a.modulate.a=1
	if is_instance_valid(b):b.modulate.a=1
	if is_instance_valid(soul):soul.queue_free()
	soul=null
	if dojo:
		start_dojo()
		return
	if practice:
		practice=false
		show_yard()
		open_screen(practice_origin)
		return
	mode="battle"
	finish_battle(fin_won)

func rehearse(alternate:bool=false) -> void:
	encore=alternate
	practice_origin="training" if mode=="training" else "roster"
	clear_scene_actors()
	a=actor_for(active_selected)
	b=actor_for((active_selected+1)%Data.HEROES.size(),true)
	a.arena_sprite=true
	b.arena_sprite=true
	a.position=Vector2(560,a.anchor_y)
	b.position=Vector2(720,b.anchor_y)
	b.down=true
	practice=true
	mode="finish_prompt"
	fin_keys.clear()
	fin_time=8
	fin_won=true

const Casino=preload("res://scripts/casino.gd")
var dojo:=false
var dojo_hero:=0
var dojo_enemy:=1
var dojo_arena:=0
var dojo_behavior:=0
var dojo_manual:=true
var demo_index:=-1
var previous_manual:=false
var casino
const City=preload("res://scripts/city.gd")
var city
var district_id:=-1
var district_round:=1
var combo_hits:=0
var combo_window:=0.0
var combo_cooldown:=0.0
var combo_buff:=0.0
var encounter_job:=-1
var replay_frames:Array=[]
var replay_clock:=0.0
var record_clock:=0.0
var replay_ghosts:Array=[]
var replay_end:Array=[]
var casino_bet:=20
func shop_pie(action:int)->void:
	if action>0:toast(data.buy_pies(action))
	else:toast(data.eat_pies(data.team if action==-1 else [active_selected]))

const DistrictLines=preload("res://scripts/district_lines.gd")
var radio:=AudioStreamPlayer.new()
var call_wait:=24.0
var pa_wait:=7.0
var ringing:=-1
var talking:=-1
var ring_repeat:=0.0
var boss_intro:=0
var intro_wait:=0.0
var contract_screen:=false
var try_item:=-1
var tossed_phone:Dictionary={}

func district_audio(key:String,player:AudioStreamPlayer,gain:float)->float:
	var line:String=DistrictLines.TEXT.get(key,"")
	var path:="res://assets/district/voices/"+key+".ogg"
	if (data.sound or player==voice_player) and gain>0 and ResourceLoader.exists(path) and not test_mode:
		player.stream=load(path)
		player.volume_db=linear_to_db(maxf(.001,gain))
		player.play()
		return player.stream.get_length()
	return maxf(1.2,line.length()*.06)

func district_tick(dt:float)->void:
	if mode!="yard":
		radio.stop()
		if talking>=0:
			ringing=talking
			talking=-1
		return
	pa_wait-=dt
	if talking>=0:
		call_wait-=dt
		if call_wait<=0:
			data.finish_call(talking)
			talking=-1
			call_wait=rng.randf_range(55,100)
			handset()
		return
	if ringing>=0:
		ring_repeat-=dt
		if ring_repeat<=0:
			play_sound("phone")
			ring_repeat=3
		return
	if not data.offer_valid("job") and not data.offer_valid("tower"):
		call_wait-=dt
		if call_wait<=0 and not radio.playing:
			ringing=rng.randi_range(0,5)
			ring_repeat=0
			return
	if pa_wait<=0 and not radio.playing and data.speaker_volume>0:
		district_audio("pa"+str(rng.randi_range(0,29)),radio,data.speaker_volume*data.effects_volume)
		pa_wait=rng.randf_range(25,45)

func handset()->void:
	if ringing>=0:
		talking=ringing
		ringing=-1
		var key:="call"+str(talking)
		call_wait=district_audio(key,radio,data.effects_volume if data.voices_enabled else 0)
		toast(DistrictLines.TEXT[key])
		return
	if data.offer_valid("tower"):open_screen("invite")
	elif data.offer_valid("job"):
		contract_screen=true
		expedition_route=int(data.offer.route)
		open_screen("expeditions")

func speaker_play()->void:
	if talking>=0 or ringing>=0:return
	if not radio.playing:
		district_audio("pa"+str(rng.randi_range(0,29)),radio,data.speaker_volume*data.effects_volume)
		pa_wait=rng.randf_range(25,45)

func speaker_level()->void:
	data.speaker_volume=fmod(round(data.speaker_volume*4)+1,5)/4
	if data.speaker_volume==0:radio.stop()
	data.save_game()

var roulette_spot:=0
func roulette_pick(spot:int)->void:
	if not casino.active():roulette_spot=spot

var spin_elapsed:=3.0
const StationScene=preload("res://scripts/station.gd")
var station_scene:Node2D
var personal_lines:Dictionary={}
const RaidScene=preload("res://scripts/raid.gd")
const BATTLE_LIMIT:=90.0
var raid_scene:Node2D
var raid_triggered:=false
const Banter=preload("res://scripts/banter.gd")
const Data = preload("res://scripts/data.gd")
const Actor = preload("res://scripts/actor.gd")
const Specials=preload("res://scripts/specials.gd")
const Moves = preload("res://scripts/moves.gd")
const Overlay = preload("res://scripts/ui.gd")
var data: YardData
var ui: Control
var city_textures:Array=[preload("res://assets/yard.png"),preload("res://assets/art/market09.svg"),preload("res://assets/art/garages09.svg"),preload("res://assets/art/factory09.svg")]
var garage_texture:=preload("res://assets/art/interior09.svg")
var yard_texture := preload("res://assets/yard.png")
var mode := "yard"
var idle_visual_accum:=0.0
var menu_redraw_accum:=0.0
var app_suspended:=false
var stair_texture:=preload("res://assets/art/stairwell10.svg")
var last_mode := "yard"
var a: YardActor
var b: YardActor
var bench_actors: Array = []
var retiring: Array = []
var left_team: Array = []
var right_team: Array = []
var left_slot := 0
var right_slot := 0
var selected_slot := 0
var active_selected := 0
var battle_time := 0.0
var tag_cooldown := 0.0
var enemy_tag_cooldown := 0.0
var entry_a := 0.0
var entry_b := 0.0
var dead_a := 0.0
var dead_b := 0.0
var ai_a := 0.0
var ai_b := 0.0
var clock := 0.0
var save_clock := 0.0
var regeneration := 0.0
var notice := ""
var notice_time := 0.0
var events: Array = []
var particles: Array = []
var result := {}
var replay := false
var preview_actor: YardActor
var rng := RandomNumberGenerator.new()
var fx_rng:=RandomNumberGenerator.new()
var sounds := {}
var audio_pool: Array = []
var audio_index := 0
var test_mode := false
var auto_demo := false
var demo_elapsed := 0.0
var total_landed := 0
var move_history := {}
var roster_page := 0
var heal_selected := 0
var music_player: AudioStreamPlayer
var speech_clock:=5.0
var closing:=false
var dialogue: Dictionary={}
var voice_lines: Dictionary={}
var voice_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var voice_cooldown:=0.0
var step_clock:=0.0
var seed_sound_clock:=0.0
var action_sequence: Dictionary={}
var sound_log: Dictionary={}
var kick_landed:=0
var player_kicks:Dictionary={}
var battle_kind:String="campaign"
var specials_used:Dictionary={}
var mission_runners:Array=[]
var expedition_route:=0
var expedition_duration:=300
var idle_tick:=0.0
var modal:Dictionary={}
var loot_report:Dictionary={}
var journal_report:Dictionary={}
var archive_page:=0


func fit_screen() -> void:
	var size_=get_viewport_rect().size
	margin=(size_-Vector2(1280,720))*.5
	screen_bounds=Rect2(-margin,size_)
	get_viewport().canvas_transform.origin=margin
	overlay_layer.offset=margin
	queue_redraw()

func _ready() -> void:
	add_child(radio)
	rng.randomize()
	fx_rng.randomize()
	data = Data.new()
	data.test_mode = test_mode
	data.load_game()
	controls.load_preferences()
	active_selected = data.team[0]
	for name_ in ["hit","block","bell","step","punch0","punch1","punch2","body","kick","whoosh","step0","step1","cloth","ui","coins","swap","win","loss","levelup","seeds","crowd","raid_siren"]: sounds[name_]=load("res://assets/audio/%s.wav" % name_)
	for fx in ["phone","wheel","shot","stone"]:sounds[fx]=load("res://assets/district/"+fx+".wav")
	for id in Data.HEROES.size():sounds["fin%d"%id]=sounds[["kick","body","whoosh","hit"][id%4]]
	for i in 6:
		var audio := AudioStreamPlayer.new()
		audio.volume_db=-12
		add_child(audio)
		audio_pool.append(audio)
	var layer := CanvasLayer.new()
	add_child(layer)
	ui=Overlay.new()
	ui.game=self
	layer.add_child(ui)
	overlay_layer=layer
	get_viewport().size_changed.connect(fit_screen)
	fit_screen()
	arena=preload("res://arena.tscn").instantiate()
	arena.game=self
	add_child(arena)
	arena.hide()
	music_player=AudioStreamPlayer.new()
	music_player.stream=load("res://assets/audio/yard-music.wav")
	if music_player.stream is AudioStreamWAV:
		music_player.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		music_player.stream.loop_end=int(music_player.stream.get_length()*music_player.stream.mix_rate)
	music_player.volume_db=-25
	add_child(music_player)
	ambient_player=AudioStreamPlayer.new()
	ambient_player.stream=load("res://assets/audio/ambient.wav")
	ambient_player.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	ambient_player.stream.loop_end=int(ambient_player.stream.get_length()*ambient_player.stream.mix_rate)
	add_child(ambient_player)
	voice_player=AudioStreamPlayer.new()
	add_child(voice_player)
	voice_lines=JSON.parse_string(FileAccess.get_file_as_string("res://assets/voice/phrases.json"))
	personal_lines=JSON.parse_string(FileAccess.get_file_as_string("res://assets/voice/personal.json"))
	apply_audio_settings()
	casino=Casino.new(data)
	city=City.new(data)
	apply_power_settings()
	show_yard()
	if not data.pending_station.is_empty():restore_station()
	if controls.first and not test_mode:control_screen()
	get_tree().auto_accept_quit=false
	var args:=OS.get_cmdline_user_args()
	if "--demo" in args:
		auto_demo=true
		data.test_mode=true
		data.completed=10
		data.player_level=10
		data.xp=120
		data.team=[2,3,4]
		data.player_level=20
		data.coins=1200
		data.yard_level=3
		active_selected=0
		show_yard()
	if "--shot-yard" in args:
		await get_tree().create_timer(1).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://../out/Dvor-Legends-yard-0.3.png")
		shutdown()
	for screen in ["roster","shop","wardrobe","upgrades","training","audio","hub","towers","expeditions","inventory","journal"]:
		if "--shot-"+screen in args:
			data.test_mode=true
			if screen in ["expeditions","journal"]:
				var now:=Time.get_unix_time_from_system()
				data.jobs.clear()
				data.dispatch(0,0,300,now-240)
				data.dispatch(9,1,300,now-310)
				data.dispatch(10,2,1200,now-380)
				open_screen("expeditions")
				if screen=="journal": open_journal(int(data.jobs[0].id))
			elif screen=="inventory":
				data.costume_drops=[1,2,3]
				open_screen(screen)
			elif screen=="towers":
				data.player_level=10
				data.start_tower(0)
				data.tower_run.phase="battle"
				data.tower_reward(true)
				open_screen(screen)
			else: open_screen(screen)
			await get_tree().create_timer(1).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://../out/Dvor-Legends-%s-0.3.png" % screen)
			shutdown()
	if "--shot-battle" in args:
		data.test_mode=true
		data.completed=10
		data.player_level=10
		data.xp=120
		data.team=[0,1,2]
		begin_battle()
		await get_tree().create_timer(3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://../out/Dvor-Legends-battle-0.3.png")
		shutdown()

func actor_for(id: int, enemy: bool=false) -> YardActor:
	var actor: YardActor=Actor.new()
	actor.hero_id=id
	actor.style_id=id
	actor.fighter_name=Data.hero_name(id)
	actor.accent=Color(Data.HEROES[id].color)
	actor.costume=int(data.fighters[id].outfit) if dojo or not enemy else 0
	if actor.costume>0 and actor.costume<4: actor.accent=[Color("3f7158"),Color("76558b"),Color("a38a62")][actor.costume-1]
	actor.accessory=int(data.fighters[id].accessory) if dojo or not enemy else 0
	actor.accessories=data.fighters[id].get("equipped_accessories",[]).duplicate() if not enemy or dojo else []
	if (dojo or not enemy or id==45) and (data.fighters[id].wear or (id==45 and enemy)):actor.accessories.push_front(Data.Dev.MODEL[id])
	actor.training_dummy=dojo
	actor.master_pose=data.collection_complete(id) and int(data.fighters[id].get("stance_mode",1))==1 if not enemy else false
	actor.skin_tint=Color.WHITE if id%3==0 else (Color(0.91,0.88,0.87) if id%3==1 else Color(1,.96,.9))
	actor.facing=-1 if enemy else 1
	add_child(actor)
	return actor

func clear_scene_actors() -> void:
	if is_instance_valid(cinematic):cinematic.queue_free()
	cinematic=null
	if is_instance_valid(arena):
		arena.shots.clear()
		arena.sparks.clear()
		arena.arm.clear()
		arena.freeze=0
	clear_highlight()
	if is_instance_valid(station_scene):station_scene.queue_free()
	station_scene=null
	if is_instance_valid(raid_scene): raid_scene.queue_free()
	raid_scene=null
	clear_runners()
	for actor in bench_actors:
		if is_instance_valid(actor): actor.queue_free()
	bench_actors.clear()
	for retired in retiring:
		if is_instance_valid(retired.actor): retired.actor.queue_free()
	retiring.clear()
	for actor in [a,b,preview_actor]:
		if is_instance_valid(actor): actor.queue_free()
	a=null
	b=null
	preview_actor=null

func show_yard() -> void:
	if mode=="battle": commit_health()
	if dojo:controls.manual=previous_manual
	dojo=false
	demo_index=-1
	data.resume_jobs()
	if battle_kind=="tower" and data.tower_run.get("active",false): data.tower_run.phase="ready"
	mode="yard"
	clear_scene_actors()
	for n in data.team.size():
		var id:int=int(data.team[n])
		var actor:=actor_for(id)
		actor.seated=true
		actor.scale=Vector2.ONE*.82
		actor.position=Vector2(405+n*208,384)
		actor.anchor_y=actor.position.y
		actor.health=float(data.fighters[id].hp)
		actor.real_hp_max=data.max_hp(id)
		bench_actors.append(actor)
	data.save_game()

func open_screen(screen: String) -> void:
	if mode in ["battle","highlight"]: return
	clear_runners()
	try_item=-1
	mode=screen
	if screen!="expeditions":contract_screen=false
	if is_instance_valid(preview_actor): preview_actor.queue_free()
	preview_actor=null
	if screen in ["shop","wardrobe","training","inventory"]:
		preview_actor=actor_for(active_selected)
		preview_actor.position=Vector2(1018,365)
		preview_actor.scale=Vector2.ONE*0.9
		preview_actor.anchor_y=365
		preview_actor.health=float(data.fighters[active_selected].hp)
		preview_actor.real_hp_max=data.max_hp(active_selected)
	if screen=="expeditions": refresh_runners()
	if screen=="garage":setup_garage()

func refresh_preview() -> void:
	var current:=mode
	open_screen(current)

func toast(message: String) -> void:
	notice=message
	notice_time=3.4

func buy(kind: String) -> void:
	var before:=data.coins
	toast(data.purchase(kind,active_selected))
	if data.coins<before: play_sound("coins")
	if mode=="yard": show_yard()
	if is_instance_valid(preview_actor):
		preview_actor.health=float(data.fighters[active_selected].hp)
		preview_actor.real_hp_max=data.max_hp(active_selected)

func market_purchase(kind:String,value:int)->void:
	toast(data.buy_cosmetic(kind,value,active_selected,true))

func buy_clothes(kind: String,value: int) -> void:
	if kind=="accessory" and value not in data.fighters[active_selected].owned_accessories and try_item!=value:
		try_item=value
		if is_instance_valid(preview_actor):
			var slot:=Data.Looks.slot(value)
			preview_actor.accessories=data.fighters[active_selected].equipped_accessories.filter(func(v):return Data.Looks.slot(int(v))!=slot)
			preview_actor.accessories.append(value)
			preview_actor.accessory=value
			preview_actor.queue_redraw()
		return
	try_item=-1
	var before:=data.coins
	toast(data.buy_cosmetic(kind,value,active_selected))
	play_sound("coins" if data.coins<before else "cloth")
	refresh_preview()

func choose_hero(id: int) -> void:
	if not data.is_open(id):
		if id>=11:active_selected=id
		toast("Этот боец нанимается за тугрики" if Data.HEROES[id].get("paid_only",false) else "Откроется после %d-го уровня" % Data.HEROES[id].unlock)
		return
	active_selected=id
	if mode in ["shop","wardrobe","training","inventory"]: refresh_preview()

func put_in_team(slot: int) -> void:
	selected_slot=slot
	toast(data.equip(active_selected,slot))
	refresh_lobby_trio()
	play_sound("swap")

func begin_battle(is_replay: bool=false,tower:bool=false,city_id:int=-1,solo:bool=false) -> bool:
	if not test_mode and not approved and not auto_demo:
		fight_args=[is_replay,tower,city_id,solo]
		mode="fight_choice"
		return true
	controls.reset()
	auto_delay=0
	battle_kind="tower" if tower else ("district" if city_id>=0 else "campaign")
	if solo:battle_kind="tournament"
	district_id=city_id
	if city_id>=0 and (city_id>=City.DISTRICTS.size() or not city.unlocked(city_id)):return false
	district_round=mini(city.progress(city_id)+1,4) if city_id>=0 else 1
	if city_id>=0:is_replay=true
	combo_hits=0
	combo_window=0
	combo_cooldown=0
	combo_buff=0
	replay_frames=[]
	record_clock=0
	var crew:Array=data.tower_run.get("team",data.team) if tower else data.team
	if solo:crew=[int(data.league.hero)]
	if tower and not data.tower_run.get("active",false): return false
	if data.completed>=40: is_replay=true
	var living:=0
	for id in crew:
		if data.fighters[id].hp>0: living+=1
	if living==0 and not tower and not solo:
		toast("Тройка без сил. Лечение в ларьке или бесплатный отдых во дворе.")
		return false
	replay=is_replay
	if is_instance_valid(music_player): music_player.stop()
	if is_instance_valid(ambient_player): ambient_player.stop()
	clear_scene_actors()
	left_team.clear()
	right_team.clear()
	var stage:=data.completed+1
	if replay: stage=maxi(1,stage-3)
	if tower:
		var spec:Dictionary=Data.TOWERS[int(data.tower_run.id)]
		stage=int(spec.difficulty)+int(data.tower_run.floor)
		data.tower_run.phase="battle"
	if city_id>=0:stage=int(City.DISTRICTS[city_id].stage)+district_round*2
	for id in crew:
		var boost: bool=bool(data.tower_run.boosts[crew.find(id)]) if tower else data.fighters[id].boost
		left_team.append({"id":id,"name":Data.hero_name(id),"hp":data.tower_hp(crew.find(id),id) if tower else float(data.fighters[id].hp),"max":data.max_hp(id),"atk":data.attack(id)*(1.15 if boost else 1),"st":data.max_stamina(id)*(.9 if boost else 1),"max_st":data.max_stamina(id)*(.9 if boost else 1),"defense":data.defense(id),"speed":data.speed(id),"boost":boost,"sp":0.0})
		if not tower: data.fighters[id].boost=false
	var enemy_names: Array=["Петруха","Гена","Витёк","Серый","Славик","Лысый","Шрам","Гриня","Дэн"]
	for i in (1 if solo else 3):
		var style:=clampi((stage-1)/4,0,8)
		if i==1: style=3 if stage>3 else 9
		if i==2: style=1 if stage%5==0 else 0
		var hp:=88.0+stage*4.0+i*4
		right_team.append({"id":style,"name":enemy_names[(stage*3+i)%enemy_names.size()],"hp":hp,"max":hp,"atk":7.6+stage*.48,"st":100.0,"speed":float(Data.HEROES[style].speed),"defense":0.0,"sp":0.0})
	if solo:
		left_team[0].hp=left_team[0].max
		var rival:int=int(data.league.rivals[int(data.league.round)])
		var enemy:Dictionary=right_team[0]
		enemy.id=rival
		enemy.name=Data.hero_name(rival)
		enemy.speed=Data.HEROES[rival].speed
		enemy.max=100+int(data.league.round)*26
		enemy.hp=enemy.max
		enemy.atk=10+int(data.league.round)*3
	if city_id>=0:
		var district:Dictionary=City.DISTRICTS[city_id]
		for index in 3:
			right_team[index].name=["Шустрый","Бугор",district.boss][index] if district_round==4 else ["Смотрящий","Крепыш","Заводила"][index]
			if district_round==4 and index==2:
				right_team[index].id=int(district.style)
				right_team[index].hp*=1.4
				right_team[index].max=right_team[index].hp
				right_team[index].atk*=1.18
	if tower:
		var remaining:int=int(Data.TOWERS[int(data.tower_run.id)].floors)-int(data.tower_run.floor)
		if remaining in [0,1]:
			var boss:=45 if remaining==1 else 46
			var boss_hp:float=(180+stage*9)*(1.15 if boss==46 else 1.0)
			right_team.assign([{"id":boss,"name":Data.hero_name(boss),"hp":boss_hp,"max":boss_hp,"atk":16+stage*.85,"st":130,"speed":Data.HEROES[boss].speed,"defense":.27,"sp":60.0}])
	left_slot=first_living(left_team)
	right_slot=0
	battle_time=0
	raid_triggered=false
	tag_cooldown=0
	enemy_tag_cooldown=7
	entry_a=0
	entry_b=0
	dead_a=0
	dead_b=0
	ai_a=.45
	ai_b=.8
	specials_used={}
	total_landed=0
	kick_landed=0
	player_kicks={}
	action_sequence={}
	move_history={}
	mode="battle"
	a=spawn_active(left_team[left_slot],false,Vector2(467,385))
	b=spawn_active(right_team[0],true,Vector2(813,385))
	boss_intro=0
	if tower and b.hero_id in [45,46]:
		boss_intro=1 if b.hero_id==45 else 2
		if boss_intro==2:b.position.x=1360
		var key:="boss"+str(rng.randi_range(0,3) if boss_intro==1 else 4)
		intro_wait=district_audio(key,voice_player,data.effects_volume if data.voices_enabled else 0)
		dialogue={"text":DistrictLines.TEXT[key],"name":b.fighter_name,"life":intro_wait,"left":false,"pos":Vector2(820,260)}
	else:play_sound("bell")
	if boss_intro==0:say("enter0" if randf()<.5 else "enter1",a,true)
	data.pause_jobs([int(left_team[0].id)] if battle_kind=="tournament" else crew)
	commit_health()
	return true

func spawn_active(state: Dictionary,enemy: bool,pos: Vector2) -> YardActor:
	var actor:=actor_for(int(state.id),enemy)
	actor.arena_sprite=true
	actor.scale=Vector2.ONE*1.40*(1.08 if actor.hero_id==45 else 1.0)
	actor.position=Vector2(pos.x,362)
	actor.anchor_y=362-(14 if actor.hero_id==45 else 0)
	actor.position.y=actor.anchor_y
	actor.health=float(state.hp)
	actor.real_hp_max=float(state.max)
	actor.stamina=float(state.st)
	actor.stamina_cap=float(state.get("max_st",100.0))
	actor.fighter_name=state.name
	actor.previous_hands=[actor.hand_global(0),actor.hand_global(1)]
	actor.previous_foot=actor.foot_global(1)
	return actor

func first_living(team: Array) -> int:
	for i in team.size():
		if team[i].hp>0: return i
	return -1

func tag(slot: int,enemy: bool=false,forced: bool=false) -> bool:
	if mode!="battle" or boss_intro>0: return false
	var team: Array=right_team if enemy else left_team
	var current:=right_slot if enemy else left_slot
	if slot<0 or slot>=team.size() or slot==current or team[slot].hp<=0: return false
	if not forced and ((enemy_tag_cooldown>0 if enemy else tag_cooldown>0) or (b.down if enemy else a.down)):
		if not enemy: toast("Смена будет доступна через %.1f сек." % maxf(0,tag_cooldown))
		return false
	var link_name:String=City.combo_name(int(team[current].id),int(team[slot].id)) if not enemy and not forced and combo_hits>=3 and combo_window>0 and combo_cooldown<=0 else ""
	var old: YardActor=b if enemy else a
	team[current].hp=maxf(0,old.health)
	team[current].st=old.stamina
	retiring.append({"actor":old,"time":0.38,"enemy":enemy,"dead":old.down})
	var next_pos:=Vector2(1035 if enemy else 245,385)
	var next:=spawn_active(team[slot],enemy,next_pos)
	if enemy:
		b=next
		right_slot=slot
		entry_b=.45
		dead_b=0
		enemy_tag_cooldown=9
		ai_b=.65
	else:
		a=next
		left_slot=slot
		entry_a=.45
		dead_a=0
		tag_cooldown=1.6
		ai_a=.65
		toast(next.fighter_name+", твой выход!")
		combo_hits=0
		combo_window=0
		combo_buff=0
		if not link_name.is_empty():
			team[slot].sp=minf(100,float(team[slot].sp)+35)
			combo_buff=5.0
			combo_cooldown=12.0
			events.append({"text":link_name,"pos":Vector2(640,260),"life":1.6,"color":Color("e8c278")})
			toast("СВЯЗКА: +35 спецприёма, следующий удар +25%")
	play_sound("swap")
	if not enemy: say("tag0" if rng.randf()<.5 else "tag2",next,true)
	commit_health()
	return true

func commit_health() -> void:
	if dojo or left_team.is_empty(): return
	if is_instance_valid(a):
		left_team[left_slot].hp=maxf(0,a.health)
		left_team[left_slot].st=a.stamina
	if is_instance_valid(b):
		right_team[right_slot].hp=maxf(0,b.health)
		right_team[right_slot].st=b.stamina
	if battle_kind=="tower": data.store_tower_health(left_team)
	if battle_kind not in ["tower","tournament"]:
		for state in left_team: data.fighters[int(state.id)].hp=clampf(float(state.hp),0,data.max_hp(int(state.id)))
	data.save_game()

func consume_battle_pies()->void:
	for state in left_team:
		var fighter:Dictionary=data.fighters[int(state.id)]
		fighter.pie_fights=maxi(0,int(fighter.pie_fights)-1)

func finish_battle(won: bool) -> void:
	if dojo or mode!="battle": return
	consume_battle_pies()
	commit_health()
	data.resume_jobs()
	result=data.tower_reward(won) if battle_kind=="tower" else data.reward(won,replay)
	result.won=won
	if battle_kind=="tournament":settle_league(won)
	if battle_kind=="district":settle_district(won)
	if won and is_instance_valid(a):
		a.victory_pose=data.collection_complete(a.hero_id)
		if a.victory_pose:
			a.position.x=170
			a.walk=0
			a.current_move={}
			a.aim=[null,null]
	result.stage=data.completed if won and not replay else data.completed+1
	result.hits=total_landed
	result.kicks=kick_landed
	mode="result"
	play_sound("win" if won else "loss")
	say("win0" if won else "loss0",a,true)
	if not result.get("levels",[]).is_empty(): play_sound("levelup")
	if data.highlights_enabled and not test_mode:start_highlight()

func pause_battle() -> void:
	if dojo:
		exit_dojo()
		return
	controls.reset()
	if mode=="battle":
		commit_health()
		data.resume_jobs()
		mode="pause"
		if is_instance_valid(voice_player): voice_player.stop()

func retreat() -> void:
	if mode in ["battle","pause"]:
		commit_health()
		if battle_kind=="tower" and data.tower_run.get("active",false): data.tower_run.phase="ready"
		else: data.losses+=1
		data.resume_jobs()
		data.save_game()
	show_yard()

func trigger_action(actor: YardActor,enemy: bool) -> void:
	if actor.down or actor.stunned>0: return
	var state:Dictionary=right_team[right_slot] if enemy else left_team[left_slot]
	var move:Dictionary={}
	var id:int=actor.style_id
	if float(state.get("sp",0))>=100 and actor.special_queue.is_empty():
		state.sp=0.0
		var chosen:Dictionary=Specials.pick(id,rng)
		if (demo_index>=0 or controls.manual) and actor==a and Specials.VARIANTS.has(id):
			var variant=1 if controls.axis.y>.45 else (2 if absf(controls.axis.x)>.35 else 0)
			if demo_index>=0:variant=demo_index
			demo_index=-1
			chosen={"index":variant,"name":Specials.VARIANTS[id][variant].name,"moves":Specials.variant_sequence(id,variant)}
		fighter_voice(actor,"special",true)
		actor.special_queue=chosen.moves
		var level:int=data.fighters[actor.hero_id].levels[int(chosen.index)] if actor==a or dojo else 1
		for step in actor.special_queue:
			step.power*=Data.Dev.factor(level)
			step.fx_level=level
		actor.special_name=chosen.name
		specials_used[id]=int(specials_used.get(id,0))+1
		play_sound("levelup")
		if actor==a: toast("СПЕЦПРИЁМ: "+actor.special_name)
	if not actor.special_queue.is_empty():
		move=actor.special_queue.pop_front()
		actor.special_action=true
	else:
		actor.special_action=false
		actor.special_name=""
		move=Moves.choose(id,actor.stamina,rng)
		var opponent:YardActor=a if enemy else b
		if actor.stamina>18 and rng.randf()<.45:
			var preferred=Tactics.choice(id,absf(actor.position.x-opponent.position.x),Moves.for_style(id))
			if not preferred.is_empty():
				move={"name":preferred[0],"kind":preferred[1],"power":preferred[2],"duration":preferred[3],"cost":preferred[4],"hand":preferred[5]}
		if id in [29,30,31] and absf(actor.position.x-opponent.position.x)>260:
			move={"name":{29:"Огонь душ",30:"Сюрикен",31:"Перегар"}[id],"kind":{29:"energy",30:"star",31:"breath"}[id],"power":1.05,"cost":8,"duration":.68,"hand":1}
		if id==14 and is_instance_valid(opponent) and not opponent.current_move.is_empty() and opponent.move_elapsed/maxf(.01,opponent.move_duration)<.35:
			move={"name":"Опережающий кулак","kind":"intercept","power":1.15,"duration":.39,"cost":6.0,"hand":1}
		var sequence:int=int(action_sequence.get(actor.get_instance_id(),0))+1
		action_sequence[actor.get_instance_id()]=sequence
		if (id==0 and sequence%4==0) or (id==9 and sequence%3==0):
			var pool:Array=Moves.for_style(id).filter(func(row):return row[1] in ["low","middle","front","knee"])
			var row:Array=pool[rng.randi_range(0,pool.size()-1)]
			move={"name":row[0],"kind":row[1],"power":float(row[2]),"duration":float(row[3]),"cost":float(row[4]),"hand":int(row[5])}
	var speed:float=float(state.get("speed",Data.HEROES[id].speed))
	move.duration=float(move.duration)/speed
	actor.start_move(move)
	if not actor.special_action and rng.randf()<.18:fighter_voice(actor,"effort")
	play_sound("whoosh" if move.kind in ["low","middle","high","spin","front","knee"] else "cloth")
	move_history[move.name]=int(move_history.get(move.name,0))+1

func resolve_move(attacker: YardActor,defender: YardActor,state: Dictionary) -> void:
	if attacker.current_move.is_empty() or attacker.move_hit or attacker.down or defender.down or attacker.stunned>0: return
	var phase:=attacker.move_elapsed/attacker.move_duration
	if phase<.38 or phase>.77: return
	var move: Dictionary=attacker.current_move
	var kind: String=move.kind
	var power:float=float(move.power)
	if attacker.has_meta("morph_end"):power*=Data.Dev.factor(int(attacker.get_meta("morph_rank",1)))
	if attacker==a and attacker.special_action and int(data.fighters[attacker.hero_id].pie_fights)>0:power*=1.25
	if kind in ["guard","slip","parry"]: return
	var feet: bool=kind in ["low","middle","high","spin","front","sweep","knee","au","meialua","rasteira","tornado","flyingknee"]
	var origin:=attacker.foot_global(1) if feet else attacker.hand_global(int(move.hand))
	if kind=="shoulder":origin=attacker.body_global()+Vector2(attacker.facing*60,-35)
	if kind in ["knee","flyingknee"]: origin=attacker.to_global(attacker.to_facing(attacker.leg_points(1)[1]))
	var target:=defender.head_global()
	if kind in ["body","middle","front","clinch","throw","knee","flyingknee","shoulder","inch","lowchain","wristthrow"]: target=defender.body_global()
	if kind=="groin":target=defender.to_global(defender.to_facing(Vector2(8,33)))
	if kind in ["low","sweep","rasteira"]: target=defender.to_global(defender.to_facing(Vector2(10,84)))
	if kind=="morph":
		attacker.style_id=defender.style_id
		attacker.visual_identity=defender.hero_id
		attacker.set_meta("base_costume",attacker.costume)
		attacker.set_meta("base_accent",attacker.accent)
		attacker.costume=defender.costume
		attacker.accent=defender.accent
		attacker.textures["head"]=defender.textures["head"]
		attacker.set_meta("morph_end",battle_time+5)
		attacker.set_meta("morph_rank",int(move.get("fx_level",1)))
		attacker.move_hit=true
		return
	if kind=="blink":
		attacker.position.x=clampf(defender.position.x-attacker.facing*132,155,1125)
		attacker.move_hit=true
		for n in 9:particles.append({"pos":attacker.body_global(),"v":Vector2(fx_rng.randf_range(-95,95),-65),"life":.4})
		return
	if kind=="immunity":
		attacker.immunity=1.8
		attacker.move_hit=true
		return
	if kind in ["star","energy","soulfire","breath","pistol","service","knife"]:
		attacker.move_hit=true
		arena.launch(attacker,kind,float(state.atk)*power)
		return
	if kind=="lunge" or (attacker.special_action and kind=="shoulder" and attacker.hero_id in [47,49,51]):
		attacker.position.x=move_toward(attacker.position.x,defender.position.x-attacker.facing*132,85)
	var grab:bool=kind in ["throw","wristthrow","clinch"]
	var low:bool=kind in ["low","sweep","rasteira","groin","lowchain"]
	var reach:float=152 if grab else (210 if feet else 179)
	if absf(defender.position.x-attacker.position.x)>reach or (grab and phase<.46):return
	var altitude:float=defender.position.y-attacker.position.y
	if absf(altitude)>85 or (low and altitude < -35):return
	origin=target-Vector2(attacker.facing*11,0)
	attacker.move_hit=true
	var guard:bool=controls.manual and defender==a and controls.axis.x<-.3 and not grab and defender.current_move.is_empty() and controls.jump<=0
	var dodge:=false
	if not defender.current_move.is_empty():
		guard=defender.current_move.kind in ["guard","parry"] and not grab
		dodge=defender.current_move.kind=="slip" and kind not in ["low","throw","wristthrow","sweep"]
	if not (controls.manual and defender==a) and not grab and not guard and defender.stamina>15:
		guard=rng.randf()<(.19 if defender.style_id in [3,10] else .10)
	if defender.hero_id in [13,22] and not grab and kind not in ["low","sweep"] and not guard and defender.stamina>20:
		dodge=dodge or rng.randf()<.12
	if controls.manual and defender==a and not grab:
		var low_attack=kind in ["low","sweep","rasteira","lowchain"]
		guard=defender.held_guard and (not low_attack or controls.axis.y>.35)
		if controls.axis.y>.55 and kind in ["jab","cross","high"] and defender.current_move.is_empty():dodge=true
	if dojo and defender==b and dojo_behavior!=2:
		guard=dojo_behavior==1 and not grab
		dodge=false
	if dodge:
		if defender.hero_id in [13,22]:
			defender.counter_ready=true
			defender.stamina=maxf(0,defender.stamina-8)
		defender.recoil_speed-=2
		events.append({"text":"УКЛОН","pos":defender.head_global()-Vector2(0,50),"life":.75,"color":Color("a6d7d5")})
		return
	var fatigue:=lerpf(.55,1,clampf(attacker.stamina/25,0,1))
	var damage:=float(state.atk)*power*fatigue*rng.randf_range(.88,1.1)
	var defense_value:float=float((right_team[right_slot] if defender==b else left_team[left_slot]).get("defense",0.0))
	damage*=1.0-defense_value
	if not defender.current_move.is_empty() and not defender.move_hit and defender.move_elapsed>defender.move_duration*.77:
		damage*=1.25
		events.append({"text":"НАКАЗАНИЕ","pos":target-Vector2(0,80),"life":.6,"color":Color.GOLD})
	if attacker==a and combo_buff>0 and not guard:
		damage*=1.25
		combo_buff=0
	if attacker.hero_id in [13,22] and attacker.counter_ready:
		damage*=1.35
		attacker.counter_ready=false
	if guard:
		damage*=.18
		defender.stamina=maxf(0,defender.stamina-6)
	arena.impact(target,attacker.facing,false)
	arena.rank_effect(target,int(move.get("fx_level",1)))
	defender.receive_hit(damage,attacker.facing*damage*(4 if attacker.hero_id==45 else 2.3),kind not in ["body","low","middle","throw","sweep"])
	if attacker.special_action and attacker.hero_id==47 and kind=="cross" and not guard:
		defender.stunned=maxf(defender.stunned,.55)
		defender.stun_length=defender.stunned
	if attacker.special_action and attacker.hero_id==51 and kind=="shoulder" and not guard:defender.velocity_x+=attacker.facing*125
	if grab and not defender.down:
		defender.stunned=1.0 if kind=="throw" else .6
		defender.stun_length=defender.stunned
		defender.current_move={}
		if kind in ["throw","wristthrow"]:
			defender.throw_mode=true
			defender.throw_start_x=defender.position.x
			defender.throw_grip_x=attacker.position.x+attacker.facing*76
			defender.stunned=1.35
			defender.stun_length=1.35
			defender.velocity_x+=attacker.facing*120
	if attacker.hero_id==11 and grab and not defender.down:
		if defender==a:tag_cooldown=maxf(tag_cooldown,4.0)
		else:enemy_tag_cooldown=maxf(enemy_tag_cooldown,4.0)
	if defender.hero_id in [12,20,28] and defender.stunned>0:
		defender.stunned*=.5
		defender.stun_length=defender.stunned
	if attacker.hero_id>=11 and rng.randf()<.22:say("enter1",attacker)
	if kind in ["inch","intercept"] and not guard and not defender.down:
		defender.current_move={}
		defender.stunned=.75 if kind=="inch" else .18
		defender.stun_length=defender.stunned
		defender.velocity_x+=attacker.facing*(170 if kind=="inch" else 12)
	if guard and defender.style_id==17 and not defender.current_move.is_empty() and defender.current_move.kind=="parry":
		attacker.current_move={}
		attacker.stunned=.35
		attacker.stun_length=.35
	var defender_state:Dictionary=right_team[right_slot] if defender==b else left_team[left_slot]
	if not attacker.special_action: state.sp=minf(100,float(state.get("sp",0))+11.0+(3.0 if not guard else 0.0))
	defender_state.sp=minf(100,float(defender_state.get("sp",0))+8.0)
	var label: String="БЛОК" if guard else ("БРОСОК" if kind=="throw" else "−%d" % int(ceil(damage)))
	events.append({"text":label,"pos":target-Vector2(0,50),"life":.75,"color":Color("b9d9df") if guard else Color("f2cf8d")})
	if attacker==a and not guard:
		combo_hits+=1
		combo_window=6.0
	total_landed+=1
	if feet:
		kick_landed+=1
		if attacker==a: player_kicks[attacker.hero_id]=int(player_kicks.get(attacker.hero_id,0))+1
	play_sound("block" if guard else ("kick" if feet else ("body" if kind in ["body","throw","clinch"] else "punch%d" % rng.randi_range(0,2))))
	if defender.health<defender.real_hp_max*.35 and not defender.get_meta("low_spoken",false):
		defender.set_meta("low_spoken",true)
		say("hurt0" if randf()<.5 else "tag1",defender)

func combat_step(dt: float) -> void:
	if mode!="battle": return
	if boss_intro>0:
		intro_wait-=dt
		b.position.x=move_toward(b.position.x,813,dt*340)
		b.aim[1]=Vector2(23,-71) if boss_intro!=3 else Vector2(88,-15)
		b.set_meta("intro",boss_intro)
		b.step(dt)
		if intro_wait<=0:
			if boss_intro==2:
				tossed_phone={"p":b.head_global(),"v":Vector2(175,-96),"t":0.0}
				boss_intro=3
				intro_wait=district_audio("boss5",voice_player,data.effects_volume if data.voices_enabled else 0)
				dialogue={"text":DistrictLines.TEXT.boss5,"name":b.fighter_name,"life":intro_wait,"left":false,"pos":b.head_global()}
			else:
				boss_intro=0
				b.remove_meta("intro")
				b.aim=[null,null]
				play_sound("bell")
		return
	if arena.freeze>0:
		arena.freeze-=dt
		return
	a.held_guard=controls.manual and controls.axis.x<-.3 and a.current_move.is_empty() and controls.jump<=0
	arena.travel(dt)
	combo_window=maxf(0,combo_window-dt)
	combo_cooldown=maxf(0,combo_cooldown-dt)
	combo_buff=maxf(0,combo_buff-dt)
	if combo_window<=0:combo_hits=0
	record_highlight(dt)
	battle_time=minf(BATTLE_LIMIT,battle_time+dt)
	for actor in [a,b]:
		if actor.has_meta("morph_end") and battle_time>=float(actor.get_meta("morph_end")):
			actor.remove_meta("morph_end")
			actor.style_id=actor.hero_id
			actor.visual_identity=-1
			actor.costume=actor.get_meta("base_costume",0)
			actor.accent=actor.get_meta("base_accent",actor.accent)
			actor.textures["head"]=load("res://assets/fighters/face29.png")
	if not dojo and battle_time>=BATTLE_LIMIT:
		if first_living(left_team)<0: finish_battle(false)
		elif first_living(right_team)<0: finish_battle(true)
		else: begin_raid()
		return
	tag_cooldown=maxf(0,tag_cooldown-dt)
	enemy_tag_cooldown=maxf(0,enemy_tag_cooldown-dt)
	var distance:=b.position.x-a.position.x
	a.walk=Tactics.walk(a,distance)
	b.walk=Tactics.walk(b,distance)
	if not controls.manual and a.style_id==30 and a.stamina>14:a.walk=-.85 if distance<250 else (.8 if distance>500 else 0.0)
	if b.style_id==30 and b.stamina>14:b.walk=.85 if distance<250 else (-.8 if distance>500 else 0.0)
	if a.down or b.down:
		a.walk=0
		b.walk=0
	for actor in [a,b]:
		if actor.stunned>0: actor.walk=0
	for actor in [a,b]:
		if not actor.current_move.is_empty() and actor.current_move.kind in ["knee","flyingknee","throw","wristthrow","clinch","elbow","upper","body","hammer"] and actor.stunned<=0 and distance>138:
			actor.walk=actor.facing
		if actor.style_id>=14 and actor.stunned<=0 and not actor.current_move.is_empty() and actor.current_move.kind in ["high","middle","spin","chain","lowchain","au","meialua","tornado","flyingknee"] and distance>155:
			actor.walk=actor.facing
	if controls.manual:
		a.walk=controls.axis.x if not a.down and a.stunned<=0 and a.current_move.is_empty() else 0
	if dojo:
		if dojo_behavior!=2:b.walk=0
		b.held_guard=dojo_behavior==1
		for actor in [a,b]:actor.stamina=actor.stamina_cap
		left_team[0].sp=100
		right_team[0].sp=100
	a.step(dt)
	if controls.manual:controls.step(a,dt)
	b.step(dt)
	if entry_a>0:
		entry_a=maxf(0,entry_a-dt)
		a.position.x=lerpf(245,500,1-entry_a/.45)
	if entry_b>0:
		entry_b=maxf(0,entry_b-dt)
		b.position.x=lerpf(1035,780,1-entry_b/.45)
	if not a.down and not b.down and not a.throw_mode and not b.throw_mode and entry_a<=0 and entry_b<=0:
		if b.position.x-a.position.x<125:
			var mid: float=(a.position.x+b.position.x)/2
			a.position.x=mid-62.5
			b.position.x=mid+62.5
		ai_a-=dt
		ai_b-=dt
		if controls.manual and a.current_move.is_empty():
			if not a.special_queue.is_empty():trigger_action(a,false)
			elif controls.buffered!="":
				var queued=controls.buffered
				controls.buffered=""
				manual_hit(queued)
		if not controls.manual and a.current_move.is_empty() and ai_a<=0:
			trigger_action(a,false)
			ai_a=0.0 if not a.special_queue.is_empty() else rng.randf_range(.12,.31)
		if (not dojo or dojo_behavior==2) and b.current_move.is_empty() and ai_b<=0:
			trigger_action(b,true)
			ai_b=0.0 if not b.special_queue.is_empty() else rng.randf_range(.2,.48)
		resolve_move(a,b,left_team[left_slot])
		resolve_move(b,a,right_team[right_slot])
	left_team[left_slot].hp=maxf(0,a.health)
	left_team[left_slot].st=a.stamina
	right_team[right_slot].hp=maxf(0,b.health)
	right_team[right_slot].st=b.stamina
	for i in left_team.size():
		if i!=left_slot: left_team[i].st=minf(float(left_team[i].get("max_st",100.0)),float(left_team[i].st)+dt*13)
	for i in right_team.size():
		if i!=right_slot: right_team[i].st=minf(100,float(right_team[i].st)+dt*13)
	if a.down:
		if dead_a==0: say("ko0",a)
		dead_a+=dt
		if dead_a>.95:
			var next:=first_living(left_team)
			if next<0: knockout(false)
			else: tag(next,false,true)
	if b.down and mode=="battle":
		if dead_b==0: say("ko0",b)
		dead_b+=dt
		if dead_b>.95:
			var next:=first_living(right_team)
			if next<0: knockout(true)
			else: tag(next,true,true)
	if mode!="battle": return
	if b.health<b.real_hp_max*.22 and enemy_tag_cooldown<=0 and not b.down:
		for i in right_team.size():
			if i!=right_slot and right_team[i].hp>right_team[right_slot].hp+20:
				tag(i,true)
				break
	save_clock+=dt
	if save_clock>3:
		save_clock=0
		commit_health()

func _physics_process(dt: float) -> void:
	if closing: return
	arena.visible=mode in ["battle","pause","finish_prompt","finisher","highlight","result"]
	if arena.visible:arena.effects(dt)
	if mode=="finish_prompt":
		fin_time-=dt
		if fin_time<=0:end_finisher()
	elif mode=="finisher":tick_finisher(dt)
	elif mode in ["result","station"] and battle_kind=="tower" and not controls.manual and not test_mode and data.tower_run.get("active",false) and result.get("won",false):
		auto_delay+=dt
		if auto_delay>2:
			auto_delay=0
			approved=true
			if mode=="station":leave_station(true)
			else:start_tower_floor()
			approved=false
	clock+=dt
	idle_visual_accum+=dt
	var update_idle:bool=not data.battery_saver or idle_visual_accum>=1.0/30.0
	var visual_dt:float=idle_visual_accum if update_idle else 0.0
	if update_idle:idle_visual_accum=0
	voice_cooldown=maxf(0,voice_cooldown-dt)
	seed_sound_clock=maxf(0,seed_sound_clock-dt)
	idle_tick+=dt
	if idle_tick>=1:
		idle_tick=0
		data.accrue_bank()
		data.vault_accrue()
		if mode=="battle" and not dojo:
			var crew:Array=data.tower_run.get("team",data.team) if battle_kind=="tower" else data.team
			data.pause_jobs([int(left_team[0].id)] if battle_kind=="tournament" else crew)
		else: data.resume_jobs()
	if mode in ["roulette","slots"] and data.casino_state.get("phase","")=="spin":
		spin_elapsed+=dt
		if spin_elapsed>=2.4:
			if mode=="roulette":casino.finish_roulette()
			else:casino.finish_spin()
			play_sound("coins" if int(data.casino_state.payout)>0 else "ui")
	if mode=="highlight":tick_highlight(dt)
	if mode=="garage" and update_idle:tick_garage(visual_dt)
	if mode=="battle": combat_step(dt)
	elif mode=="raid" and is_instance_valid(raid_scene): raid_scene.tick(dt)
	elif mode=="station" and is_instance_valid(station_scene):station_scene.tick(dt)
	elif mode=="result" and is_instance_valid(a) and a.victory_pose:a.step(dt)
	for runner in mission_runners:
		if is_instance_valid(runner.actor):
			var job:Dictionary=runner.job
			runner.actor.running_preview=not data.job_ready(job) and float(job.paused)<=0
			if update_idle:runner.actor.step(visual_dt)
	if mode in ["yard","garage"]:
		speech_clock-=dt
		if speech_clock<=0 and not bench_actors.is_empty():
			speech_clock=rng.randf_range(7,11)
			var speaker: YardActor=bench_actors[rng.randi_range(0,bench_actors.size()-1)]
			say("yard%d" % rng.randi_range(0,4),speaker)

	if is_instance_valid(music_player):
		if data.yard_level>=3 and data.sound and data.music_volume>0 and mode in ["yard","roster","shop","wardrobe","upgrades"]:
			if not music_player.playing and not test_mode and data.music_volume>0: music_player.play()
		elif music_player.playing: music_player.stop()
	if is_instance_valid(ambient_player):
		if data.sound and data.effects_volume>0 and mode not in ["battle","raid","station","pause","result","highlight","audio","casino","slots","blackjack","poker","roulette","vault"] and not test_mode:
			if not ambient_player.playing: ambient_player.play()
		elif ambient_player.playing: ambient_player.stop()
	if mode in ["yard","roster","shop","wardrobe","upgrades","training","inventory"]:
		for actor in bench_actors:
			if is_instance_valid(actor):
				actor.visible=true
				if update_idle:actor.step(visual_dt)
				var shed: bool=actor.seed_cycle>0.45
				if shed and not actor.get_meta("shed",false):
					if seed_sound_clock<=0 and mode=="yard":
						play_sound("seeds")
						seed_sound_clock=1.5
					if not data.battery_saver:particles.append({"pos":actor.hand_global(1),"v":Vector2(fx_rng.randf_range(-12,12),22),"life":1.1})
				actor.set_meta("shed",shed)
		if is_instance_valid(preview_actor) and update_idle: preview_actor.step(visual_dt)
		regeneration+=dt
		if regeneration>4:
			regeneration=0
			for id in data.open_ids(): data.fighters[id].hp=minf(data.max_hp(id),float(data.fighters[id].hp)+1)
	for i in range(retiring.size()-1,-1,-1):
		var retired: Dictionary=retiring[i]
		retired.time-=dt
		if is_instance_valid(retired.actor):
			retired.actor.step(dt)
			retired.actor.position.x+=(700 if retired.enemy else -700)*dt
			retired.actor.modulate.a=maxf(0,retired.time/.38)
		if retired.time<=0:
			if is_instance_valid(retired.actor): retired.actor.queue_free()
			retiring.remove_at(i)
	if mode=="battle" and is_instance_valid(a) and is_instance_valid(b):
		step_clock-=dt
		if step_clock<=0 and (absf(a.walk)>.2 or absf(b.walk)>.2):
			play_sound("step%d" % rng.randi_range(0,1))
			step_clock=.34
	if auto_demo:
		demo_elapsed+=dt
		if demo_elapsed>3 and mode=="yard":
			begin_battle()
			for state in left_team: state.sp=100.0
		if demo_elapsed>7 and mode=="battle" and left_slot==0: tag(1)
		if demo_elapsed>12 and mode=="battle" and left_slot==1: tag(2)
		if demo_elapsed>21: shutdown()

func _process(dt: float) -> void:
	if not tossed_phone.is_empty():
		tossed_phone.t+=dt
		tossed_phone.p+=tossed_phone.v*dt
		tossed_phone.v.y+=620*dt
		if tossed_phone.t>1.3:tossed_phone.clear()
	district_tick(dt)
	notice_time=maxf(0,notice_time-dt)
	if not dialogue.is_empty():
		dialogue.life-=dt
		if dialogue.life<=0: dialogue={}
	for i in range(events.size()-1,-1,-1):
		events[i].life-=dt
		events[i].pos.y-=20*dt
		if events[i].life<=0: events.remove_at(i)
	for i in range(particles.size()-1,-1,-1):
		particles[i].life-=dt
		particles[i].pos+=particles[i].v*dt
		particles[i].v.y+=200*dt
		if particles[i].life<=0: particles.remove_at(i)
	menu_redraw_accum+=dt
	var static_menu:bool=mode in ["audio","roster","wardrobe","training","towers","districts","inventory","vault","hub","shop","upgrades"]
	if not data.battery_saver or not static_menu or menu_redraw_accum>=1.0/15:
		menu_redraw_accum=0
		queue_redraw()
		if is_instance_valid(ui):ui.queue_redraw()

func _input(event: InputEvent) -> void:
	if mode=="layout":
		if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT):
			if event.pressed:layout_handle=controls.nearest_handle((event.position-margin))
			elif layout_handle>=0:
				controls.settings.save(controls.FILE)
				layout_handle=-1
				return
			if layout_handle>=0:return
		if layout_handle>=0 and (event is InputEventScreenDrag or event is InputEventMouseMotion):
			controls.shift_handle(layout_handle,(event.position-margin))
			return
	if mode=="battle" and controls.manual:
		if event is InputEventScreenDrag and event.index==controls.finger:
			controls.pad((event.position-margin),event.index,true)
			return
		if event is InputEventScreenTouch and controls.pad((event.position-margin),event.index,event.pressed):return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and controls.pad((event.position-margin),-2,event.pressed):return
		if event is InputEventMouseMotion and controls.finger==-2:
			controls.pad((event.position-margin),-2,true)
			return
	if mode in ["finish_prompt","finisher"] and event is InputEventKey and event.pressed and event.physical_keycode==KEY_ESCAPE:
		end_finisher()
		return
	if event is InputEventScreenTouch and event.pressed:
		ui.handle_click((event.position-margin))
		ui.queue_redraw()
		get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		ui.handle_click((event.position-margin))
		ui.queue_redraw()
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed:
		if event.physical_keycode==KEY_ESCAPE:
			if mode=="battle": pause_battle()
			elif mode=="raid": finish_raid()
			elif mode=="station": leave_station(false)
			elif mode=="pause": resume_battle()
			else: show_yard()
		if mode=="battle":
			if event.physical_keycode==KEY_1: tag(0)
			if event.physical_keycode==KEY_2: tag(1)
			if event.physical_keycode==KEY_3: tag(2)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and not test_mode:suspend_app()
	if what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN] and not test_mode:resume_app()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if mode in ["finisher","finish_prompt"]:end_finisher()
		elif mode=="battle": pause_battle()
		elif mode=="raid": finish_raid()
		elif mode=="station": leave_station(false)
		elif mode=="pause": resume_battle()
		else: show_yard()
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(data):
			if mode in ["battle","pause"]: commit_health()
			data.save_game()
		shutdown()

func toggle_sound() -> void:
	data.sound=not data.sound
	data.save_game()
	apply_audio_settings()
	if not data.sound:
		for player in audio_pool: player.stop()

func upgrade_stat(stat:String) -> void:
	var before:=data.coins
	toast(data.upgrade(active_selected,stat))
	if data.coins<before:
		play_sound("coins")
		say("upgrade0",preview_actor)
		refresh_preview()

func open_audio() -> void:
	if is_instance_valid(voice_player): voice_player.stop()
	last_mode=mode
	mode="audio"

func close_audio() -> void:
	if last_mode in ["shop","wardrobe","training","inventory","expeditions","towers","hub","upgrades","roster","journal_archive","casino","slots","blackjack","poker","roulette","vault"]: open_screen(last_mode)
	elif last_mode=="pause": mode="pause"
	else: show_yard()

func set_volume(kind:String,value:float) -> void:
	if kind=="music": data.music_volume=clampf(value,0,1)
	else: data.effects_volume=clampf(value,0,1)
	apply_audio_settings()
	data.save_game()
	play_sound("ui")

func toggle_voices() -> void:
	data.voices_enabled=not data.voices_enabled
	if not data.voices_enabled: voice_player.stop()
	else:say("enter0",null,true)
	data.save_game()

func apply_audio_settings() -> void:
	if is_instance_valid(music_player): music_player.volume_db=-18+linear_to_db(maxf(.001,data.music_volume))
	if is_instance_valid(ambient_player): ambient_player.volume_db=-10+linear_to_db(maxf(.001,data.effects_volume))
	if is_instance_valid(voice_player): voice_player.volume_db=-1+linear_to_db(maxf(.001,data.effects_volume))

func fighter_voice(actor:YardActor,event:String,force:=false)->void:
	if not is_instance_valid(actor) or (not force and voice_cooldown>0):return
	if actor.hero_id<42:
		if event=="finish":say("win0",actor,force)
		elif event=="special":say("enter1",actor,force)
		return
	var key:="f%d_%s"%[actor.hero_id,event]
	if not DistrictLines.TEXT.has(key):return
	var duration:=district_audio(key,voice_player,data.effects_volume if data.voices_enabled else 0)
	dialogue={"text":DistrictLines.TEXT[key],"name":actor.fighter_name,"life":duration,"pos":actor.head_global(),"left":actor.facing>0}
	voice_cooldown=maxf(1.0,duration+.12)

func say(key:String,actor: YardActor=null,force:bool=false) -> void:
	if is_instance_valid(actor) and actor.hero_id>=42 and mode in ["battle","result","finisher","highlight"]:
		var event:String={"enter0":"intro","enter1":"intro","win0":"win","loss0":"loss","ko0":"loss","hurt0":"hurt","tag1":"hurt","tag0":"attack","tag2":"attack"}.get(key,"effort")
		if data.adult_text and event in ["hurt","attack"] and rng.randf()<.5:event="rough"
		fighter_voice(actor,event,force)
		return
	if not voice_lines.has(key) or (voice_cooldown>0 and not force): return
	voice_cooldown=3.2
	var name_:String=actor.fighter_name if is_instance_valid(actor) else "ПАЦАНЫ"
	var pos_:Vector2=actor.head_global() if is_instance_valid(actor) else Vector2(640,380)
	var spoken:String=voice_lines[key]
	var audio_path:String="res://assets/voice/"+key+".wav"
	if data.adult_text and Banter.ADULT.has(key):
		var options:Array=Banter.ADULT[key]
		var variation:=rng.randi_range(0,options.size()-1)
		spoken=options[variation]
		audio_path="res://assets/voice/adult/%s_%d.wav" % [key,variation]
	if is_instance_valid(actor) and personal_lines.has(str(actor.hero_id)) and key not in ["ko0","loss0","upgrade0"]:
		var content:String="adult" if data.adult_text else "clean"
		var options:Array=personal_lines[str(actor.hero_id)][content]
		var variation:=rng.randi_range(0,options.size()-1)
		spoken=options[variation]
		audio_path="res://assets/voice/personal/%d_%s_%d.wav" % [actor.hero_id,content,variation]
	dialogue={"text":spoken,"name":name_,"life":3.4,"pos":pos_,"left":not is_instance_valid(actor) or actor.facing>0}
	if not test_mode and data.voices_enabled and data.effects_volume>0:
		voice_player.stop()
		voice_player.stream=load(audio_path)
		voice_player.pitch_scale=.96+float(actor.hero_id%4)*.02 if is_instance_valid(actor) else 1.0
		var duration:float=voice_player.stream.get_length()/voice_player.pitch_scale
		voice_cooldown=maxf(3.2,duration+.15)
		dialogue.life=maxf(3.4,duration+.4)
		voice_player.play()

func play_sound(id: String) -> void:
	sound_log[id]=int(sound_log.get(id,0))+1
	if closing or test_mode or not data.sound or data.effects_volume<=0 or audio_pool.is_empty(): return
	var player: AudioStreamPlayer=audio_pool[audio_index%audio_pool.size()]
	audio_index+=1
	player.stop()
	player.stream=sounds[id]
	player.volume_db=-7.0+linear_to_db(maxf(.001,data.effects_volume))
	player.pitch_scale=rng.randf_range(.92,1.06)
	player.play()

func _draw() -> void:
	if mode in ["battle","pause","finish_prompt","finisher","highlight","result"]:return
	var in_tower:bool=battle_kind=="tower" and mode in ["battle","raid","pause","result","highlight"]
	draw_texture_rect(preload("res://assets/art/station.svg") if mode=="station" else (preload("res://assets/art/tower.svg") if in_tower else yard_texture),Rect2(0,0,1280,720),false)
	if mode in ["yard","roster","shop","wardrobe","training","inventory","upgrades","audio","hub","towers","districts","vault","expeditions","journal_archive","encounter"]:
		draw_texture_rect(stair_texture,Rect2(0,0,1280,720),false)
	if mode=="finisher":
		for particle in particles:draw_circle(particle.pos,4,Color(.38,1,.78,clampf(particle.life*2,0,.8)))
		draw_rect(Rect2(0,0,1280,720),Color(.01,.06,.10,.48))
		var victor=a if fin_won else b
		if is_instance_valid(victor) and victor.hero_id==22:
			var stool=Vector2(645,519)
			if victor.current_move.get("kind","")=="au":stool.y-=72*sin(PI*clampf(victor.move_elapsed/victor.move_duration,0,1))
			draw_line(stool+Vector2(-17,0),stool+Vector2(-26,39),Color("795e4a"),8)
			draw_line(stool+Vector2(17,0),stool+Vector2(26,39),Color("795e4a"),8)
			draw_rect(Rect2(stool-Vector2(32,6),Vector2(64,12)),Color("ad8561"))
		if is_instance_valid(soul):draw_line(soul.body_global(),(a if fin_won else b).body_global(),Color(.22,1,.68,.6),5,true)
	if mode=="yard":
		draw_texture_rect(yard_texture,Rect2(-64,-36,1408,792),false)
		for x in [344,614,884]:
			draw_line(Vector2(x,341),Vector2(x-7,454),Color("293430"),10,true)
		for y in [333,356,387]:
			draw_style_box(wood_style(),Rect2(310,y,628,17))
			draw_line(Vector2(316,y+3),Vector2(931,y+3),Color("bf9d71"),2,true)
			for x in [344,614,884]:draw_circle(Vector2(x,y+8),2.5,Color("3e392e"))
		return
	if mode=="garage":
		draw_texture_rect(garage_texture,Rect2(0,0,1280,720),false)
		draw_garage_props()
		return
	if battle_kind=="district" and mode in ["battle","raid","pause","result","highlight"]:
		draw_texture_rect(city_textures[clampi(district_id,0,3)],Rect2(0,0,1280,720),false)
	if in_tower:
		var floor_:int=int(result.get("floor",data.tower_run.get("floor",1))) if mode=="result" else int(data.tower_run.get("floor",1))
		draw_style_box(wood_style(),Rect2(543,151,194,67))
		draw_string(preload("res://assets/bold.ttf"),Vector2(563,194),"ЭТАЖ %02d" % floor_,HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color("eac990"))
		if int(data.tower_run.get("id",0))==4: draw_rect(Rect2(0,0,1280,530),Color(.22,.035,.015,.12))
	if mode in ["battle","raid","pause","result","highlight"]:
		draw_rect(Rect2(0,0,1280,720),Color(.02,.03,.05,.18))
		for actor in [a,b]:
			if is_instance_valid(actor) and actor.visible:
				draw_set_transform(Vector2(actor.position.x,579),0,Vector2(1,.12))
				draw_circle(Vector2.ZERO,95,Color(0,0,0,.35))
		draw_set_transform(Vector2.ZERO)
	for item in particles: draw_circle(item.pos,2,Color("d8c2a0"))

func stop_audio() -> void:
	for player in [voice_player,ambient_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream=null
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.stream=null
	for player in audio_pool:
		if is_instance_valid(player):
			player.stop()
			player.stream=null

func shutdown() -> void:
	if closing: return
	closing=true
	stop_audio()
	await get_tree().create_timer(0.18).timeout
	get_tree().quit()

func _exit_tree() -> void:
	stop_audio()

func wood_style() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color("5c776b") if data.yard_level>=1 else Color("786448")
	s.border_color=Color("b0a077")
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	return s

func radio_style() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color("48483f")
	s.border_color=Color("b4aa88")
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	return s


func clear_runners() -> void:
	for runner in mission_runners:
		if is_instance_valid(runner.actor): runner.actor.queue_free()
	mission_runners.clear()

func refresh_runners() -> void:
	clear_runners()
	for i in data.jobs.size():
		var job:Dictionary=data.jobs[i]
		var actor:=actor_for(int(job.hero))
		actor.reparent(ui)
		actor.position=Vector2(494,191+i*122+68)
		actor.anchor_y=actor.position.y
		actor.scale=Vector2.ONE*.27
		actor.running_preview=not data.job_ready(job)
		mission_runners.append({"actor":actor,"job":job})

func dispatch_selected() -> void:
	var outcome:=data.dispatch(active_selected,expedition_route,expedition_duration,-1,contract_screen)
	toast(outcome.message)
	if outcome.ok:
		contract_screen=false
		play_sound("step0")
		refresh_runners()
		for id in data.open_ids():
			if not data.has_job(id):
				active_selected=id
				break

func claim_expedition(id:int) -> void:
	for job in data.jobs:
		if int(job.id)==id and int(job.get("encounter",-1))>=0 and int(job.get("choice",-1))<0 and data.job_progress(job)>=.5:open_encounter(id);return
	var outcome:=data.claim_job(id)
	if not outcome.ok:
		toast(outcome.message)
		return
	loot_report=outcome
	refresh_runners()
	play_sound("coins")

func recall_expedition(id:int) -> void:
	toast(data.recall_job(id))
	refresh_runners()

func heal_everyone() -> void:
	var report:=data.heal_all()
	if not report.ok and report.need>0:
		modal={"title":"Не хватает пивандрия на всех","message":"Нужно %d бутылок. В инвентаре: %d." % [report.need,report.have]}
	else:
		toast(report.message)
		if report.ok: play_sound("coins")
	refresh_health_preview()

func refresh_health_preview() -> void:
	for actor in bench_actors:
		if is_instance_valid(actor): actor.health=float(data.fighters[actor.hero_id].hp)
	if is_instance_valid(preview_actor):
		preview_actor.health=float(data.fighters[active_selected].hp)
		preview_actor.real_hp_max=data.max_hp(active_selected)

func use_inventory(kind:String) -> void:
	var before:int=int(data.inventory.get(kind,0))
	toast(data.use_item(kind,active_selected))
	if int(data.inventory.get(kind,0))<before: play_sound("seeds" if kind=="seeds" else "coins")
	refresh_health_preview()

func use_costume(variant:int) -> void:
	toast(data.wear_drop(variant,active_selected))
	refresh_preview()

func sell_costume(variant:int) -> void:
	toast(data.sell_drop(variant))
	play_sound("coins")

func collect_idle() -> void:
	var amount:=data.collect_bank()
	toast("Касса: +%d тугриков" % amount)
	if amount>0: play_sound("coins")

func improve_idle() -> void:
	toast(data.improve_bank())

func choose_route(id:int) -> void:
	if contract_screen:return
	expedition_route=id

func choose_duration(seconds:int) -> void:
	expedition_duration=seconds

func enter_tower(id:int) -> void:
	if data.tower_run.get("active",false):
		if int(data.tower_run.id)!=id:
			toast("Сначала заверши или покинь текущую башню")
			return
	else:
		var outcome:=data.start_tower(id)
		if not data.tower_run.get("active",false):
			toast(outcome)
			return
	start_tower_floor()

func start_tower_floor() -> void:
	if data.tower_run.get("active",false): begin_battle(false,true)

func abandon_tower() -> void:
	data.abandon_tower()
	toast("Башня завершена. Полученные награды сохранены.")

func resume_battle() -> void:
	mode="battle"
	var crew:Array=data.tower_run.get("team",data.team) if battle_kind=="tower" else data.team
	data.pause_jobs([int(left_team[0].id)] if battle_kind=="tournament" else crew)

func close_modal() -> void:
	modal={}
	loot_report={}


func open_journal(job_id:int) -> void:
	for job in data.jobs:
		if int(job.id)==job_id:
			journal_report={"hero":int(job.hero),"route":int(job.route),"notes":data.journal_notes(job)}
			return

func open_loot_journal() -> void:
	if not loot_report.is_empty(): journal_report={"hero":loot_report.hero,"route":loot_report.route,"notes":loot_report.get("notes",[])}

func close_journal() -> void:
	journal_report={}

func history_journal(index:int) -> void:
	if index>=0 and index<data.expedition_history.size(): journal_report=data.expedition_history[index].duplicate(true)

func archive_next() -> void:
	archive_page=1-archive_page

func set_text_mode(adult:bool) -> void:
	data.adult_text=adult
	dialogue={}
	if is_instance_valid(voice_player): voice_player.stop()
	data.save_game()
	say("enter0",null,true)
	toast("Жёсткие реплики включены" if adult else "Обычные реплики включены")
func wardrobe_page(step:int) -> void:
	ui.clothes_page=posmod(ui.clothes_page+step,5)
func accessory_page(step:int) -> void:
	ui.accessory_page=posmod(ui.accessory_page+step,maxi(1,ceili(Data.Looks.category_items(ui.accessory_category).size()/4.0)))

func remaining_time() -> float:
	return maxf(0,BATTLE_LIMIT-battle_time)

func begin_raid() -> void:
	if mode!="battle" or raid_triggered:return
	raid_triggered=true
	consume_battle_pies()
	commit_health()
	mode="raid"
	notice_time=0
	dialogue={}
	events.clear()
	voice_player.stop()
	if is_instance_valid(a): a.visible=false
	if is_instance_valid(b): b.visible=false
	for retired in retiring:
		if is_instance_valid(retired.actor): retired.actor.visible=false
	raid_scene=RaidScene.new()
	add_child(raid_scene)
	raid_scene.setup(self)
	var captured_left:Array=left_team.duplicate(true)
	var captured_right:Array=right_team.duplicate(true)
	var left_score:=raid_score(captured_left)
	var right_score:=raid_score(captured_right)
	var won:bool=left_score>right_score
	var draw_:bool=is_equal_approx(left_score,right_score)
	data.resume_jobs()
	if battle_kind=="tower":
		data.store_tower_health(left_team)
		result=data.tower_reward(won)
		if draw_:data.losses=maxi(0,data.losses-1)
	else:result=data.draw_reward() if draw_ else data.reward(won,replay)
	result.won=won
	result.draw=draw_
	if battle_kind=="tournament":settle_league(won)
	if battle_kind=="district":settle_district(won and not draw_)
	result.raid=true
	result.left=captured_left
	result.right=captured_right
	result.left_score=left_score
	result.right_score=right_score
	result.stage=data.completed+1
	result.survivors=raid_scene.victims.size()
	data.pending_station=result.duplicate(true)
	data.save_game()
	play_sound("raid_siren")
	if not test_mode and data.voices_enabled and data.effects_volume>0:
		voice_player.stream=load("res://assets/voice/raid_command.wav")
		voice_player.pitch_scale=1.03
		voice_player.play()

func finish_raid() -> void:
	if mode!="raid":return
	restore_station()

func restore_station() -> void:
	if data.pending_station.is_empty():return
	result=data.pending_station.duplicate(true)
	clear_scene_actors()
	mode="station"
	station_scene=StationScene.new()
	add_child(station_scene)
	station_scene.setup(self)

func raid_score(team:Array) -> float:
	var total:=0.0
	for state in team:total+=roundf(maxf(0,float(state.hp))*10)/10.0
	return roundf(total*10)/10.0

func leave_station(next_floor:bool=false) -> void:
	data.pending_station={}
	data.save_game()
	if next_floor and data.tower_run.get("active",false):start_tower_floor()
	else:show_yard()

func recruit_selected() -> void:
	toast(data.recruit(active_selected))
	play_sound("coins")


func casino_select(game_name:String) -> void:
	var message:String=casino.select_game(game_name)
	if not message.is_empty():toast(message);return
	if casino.active():casino_bet=int(data.casino_state.get("bet",20))
	spin_elapsed=0.0 if data.casino_state.get("phase","")=="spin" else 3.0
	open_screen(game_name)
func casino_set_bet(amount:int) -> void:
	if not casino.active():casino_bet=amount
func casino_action(action:String,index:int=-1) -> void:
	var message:=""
	match action:
		"spin":
			message=casino.spin(casino_bet)
			if message.is_empty():spin_elapsed=0
		"roulette":
			message=casino.roulette_spin(casino_bet,roulette_spot)
			if message.is_empty():
				spin_elapsed=0
				play_sound("wheel")
		"bj_deal":message=casino.blackjack_deal(casino_bet)
		"hit":casino.hit()
		"stand":casino.stand()
		"double":casino.double_down()
		"poker_deal":message=casino.poker_deal(casino_bet)
		"hold":casino.hold(index)
		"draw":casino.poker_draw()
	if not message.is_empty():toast(message)
	play_sound("cloth" if action in ["hit","stand","bj_deal","poker_deal","draw","hold"] else "ui")

func vault_transfer(kind:String,amount:int) -> void:
	if amount<0:amount=data.coins if kind=="deposit" else data.vault_principal
	toast(data.vault_deposit(amount) if kind=="deposit" else data.vault_withdraw(amount))
	play_sound("coins")
func vault_claim(reinvest:bool=false) -> void:
	var amount:int=data.vault_collect(reinvest)
	toast(("Реинвестировано %d тугриков" if reinvest else "Получено %d тугриков дохода") % amount if amount>0 else "Доход пока меньше одного тугрика")
	if amount>0:play_sound("coins")

func choose_stance(collection:bool) -> void:
	toast(data.set_stance(active_selected,collection))
	refresh_preview()


func accessory_category(group:int) -> void:
	ui.accessory_category=group
	ui.accessory_page=0
	ui.queue_redraw()

func remove_accessory_category() -> void:
	var f:Dictionary=data.fighters[active_selected]
	f.equipped_accessories=f.equipped_accessories.filter(func(item):return Data.Looks.category(int(item))!=ui.accessory_category)
	f.accessory=int(f.equipped_accessories.back()) if not f.equipped_accessories.is_empty() else 0
	data.save_game()
	refresh_preview()
	ui.queue_redraw()

func start_district(id:int) -> void:
	if data.tower_run.get("active",false):toast("Сначала заверши или покинь башню");return
	begin_battle(true,false,id)

func settle_district(won:bool) -> void:
	var extra:Dictionary=city.reward(district_id,won,district_round)
	result.merge(extra,true)
	result.money=int(result.get("money",0))+int(extra.get("district_bonus",0))
	result.district_round=district_round

func buy_garage(id:int) -> void:
	toast(city.buy_furniture(id))
	setup_garage()

func setup_garage() -> void:
	clear_scene_actors()
	var crew:Array=data.open_ids().filter(func(id):return not data.has_job(id))
	for n in mini(crew.size(),3):
		var actor:=actor_for(int(crew[n]))
		actor.scale=Vector2.ONE*.67
		actor.seated=n==1 and int(data.garage_levels[1])>0
		actor.position=Vector2(245+n*375,416 if actor.seated else 376)
		actor.anchor_y=actor.position.y
		actor.standby=n==2
		bench_actors.append(actor)

func tick_garage(dt:float) -> void:
	for n in bench_actors.size():
		var actor:YardActor=bench_actors[n]
		actor.step(dt)
		if n==0 and int(data.garage_levels[0])>0 and actor.current_move.is_empty() and fmod(clock,2)<dt:
			actor.start_move({"kind":"jab","hand":1,"power":.5,"duration":.6})

func open_encounter(job_id:int) -> void:
	for job in data.jobs:
		if int(job.id)==job_id and int(job.get("encounter",-1))>=0 and int(job.get("choice",-1))<0 and data.job_progress(job)>=.5:
			encounter_job=job_id
			mode="encounter"
			return
	toast("Событие пока недоступно")

func choose_event(choice:int) -> void:
	toast(data.choose_encounter(encounter_job,choice))
	encounter_job=-1
	open_screen("expeditions")

func toggle_highlights() -> void:
	data.highlights_enabled=not data.highlights_enabled
	data.save_game()

const POSE_KEYS:Array=["position","rotation","scale","facing","arms","legs","lean","fall","down","clock","kick_mode","kick_side","knee_attack","aim","current_move","move_elapsed","move_duration","throw_mode","pose_drop","health","special_action","hit_flash"]
func pose_snapshot(actor:YardActor) -> Dictionary:
	var pose:Dictionary={"hero":actor.hero_id}
	for key in POSE_KEYS:
		var value=actor.get(key)
		pose[key]=value.duplicate(true) if value is Array or value is Dictionary else value
	return pose

func record_highlight(dt:float) -> void:
	record_clock+=dt
	if record_clock<.05 or not is_instance_valid(a) or not is_instance_valid(b):return
	record_clock=0
	replay_frames.append([pose_snapshot(a),pose_snapshot(b)])
	if replay_frames.size()>36:replay_frames.pop_front()

func start_highlight() -> void:
	if replay_frames.size()<4 or not is_instance_valid(a) or not is_instance_valid(b):return
	replay_end=[pose_snapshot(a),pose_snapshot(b)]
	replay_clock=0
	mode="highlight"
	dialogue={}
	events=[]
	for actor in [a,b]:actor.visible=false
	for retired in retiring:
		if is_instance_valid(retired.actor):retired.actor.visible=false
	tick_highlight(0)

func tick_highlight(dt:float) -> void:
	replay_clock+=dt*.4
	var index:int=int(replay_clock/.05)
	if index>=replay_frames.size():end_highlight();return
	var frame:Array=replay_frames[index]
	for side in 2:
		var pose:Dictionary=frame[side]
		if replay_ghosts.size()<=side:replay_ghosts.append(null)
		if not is_instance_valid(replay_ghosts[side]) or replay_ghosts[side].hero_id!=int(pose.hero):
			if is_instance_valid(replay_ghosts[side]):replay_ghosts[side].queue_free()
			replay_ghosts[side]=actor_for(int(pose.hero),side==1)
		var ghost:YardActor=replay_ghosts[side]
		for key in POSE_KEYS:ghost.set(key,pose[key])
		ghost.position=(ghost.position-Vector2(640,565))*1.08+Vector2(640,565)
		ghost.scale*=1.08
		ghost.queue_redraw()

func clear_highlight() -> void:
	for ghost in replay_ghosts:
		if is_instance_valid(ghost):ghost.queue_free()
	replay_ghosts=[]
	replay_end=[]

func end_highlight() -> void:
	if mode!="highlight":return
	clear_highlight()
	for actor in [a,b]:
		if is_instance_valid(actor):actor.visible=true
	mode="result"

func draw_garage_props() -> void:
	draw_string(preload("res://assets/bold.ttf"),Vector2(118,179),"СВОИ ЛЮДИ",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("253b3b"))
	draw_string(preload("res://assets/font.ttf"),Vector2(121,207),"ГАРАЖ №21",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("253b3b"))
	var lv:Array=data.garage_levels
	# Furniture is painted behind the animated characters, never in front of the interface.
	if int(lv[5])>0:
		draw_rect(Rect2(98,245,1090,220),Color(.73,.69,.49,.035*int(lv[5])))
		for x in [350,930]:draw_circle(Vector2(x,175),80+int(lv[5])*15,Color(1,.83,.52,.035))
	if int(lv[0])>0:
		var sway:float=sin(clock*2)*3
		draw_line(Vector2(351,129),Vector2(351+sway,238),Color("baa77b"),5,true)
		draw_style_box(garage_box(Color("78443a")),Rect2(320+sway,236,65,152))
		draw_line(Vector2(325+sway,255),Vector2(380+sway,255),Color("c19a73"),6,true)
		draw_line(Vector2(327+sway,371),Vector2(378+sway,371),Color("301f24"),6,true)
		if int(lv[0])>=2:
			for y in [290,322]:draw_line(Vector2(326+sway,y),Vector2(378+sway,y),Color("8b6650"),2,true)
		if int(lv[0])>=3:draw_circle(Vector2(353+sway,305),16,Color("bb9e64"))
	if int(lv[1])>0:
		var color:=Color("74564b") if int(lv[1])==1 else (Color("67765c") if int(lv[1])==2 else Color("4f7180"))
		draw_style_box(garage_box(color),Rect2(490,395,282,84))
		for x in [488,730]:draw_style_box(garage_box(color.darkened(.2)),Rect2(x,426,45,75))
		for x in [529,701]:draw_line(Vector2(x,478),Vector2(x,503),Color("253739"),8,true)
		if int(lv[1])>=2:
			for x in [541,642]:draw_style_box(garage_box(color.lightened(.15)),Rect2(x,404,90,44))
		if int(lv[1])>=3:draw_style_box(garage_box(Color("b49868")),Rect2(705,401,37,38))
	if int(lv[2])>0:
		draw_style_box(garage_box(Color("675c46")),Rect2(1078,255,115,241))
		for y in [291,359,427]:
			draw_line(Vector2(1085,y),Vector2(1185,y),Color("c1ae7a"),6,true)
			if int(lv[2])>=2:
				for x in [1090,1126,1160]:draw_rect(Rect2(x,y-24,25,22),Color("516b70"))
		if int(lv[2])>=3:
			draw_line(Vector2(1088,375),Vector2(1180,375),Color("d0b77c"),3,true)
			for x in [1101,1138]:draw_style_box(garage_box(Color("314451")),Rect2(x,381,30,47))
	if int(lv[3])>0 or data.city_progress.any(func(value):return int(value)>=4):
		draw_style_box(garage_box(Color("5e513d")),Rect2(838,206,215,21))
		for id in 4:
			var x:int=862+id*49
			if int(data.city_progress[id])>=4:
				var color:=Color("dabf72")
				draw_arc(Vector2(x,182),17,0,PI,16,color,8,true)
				draw_line(Vector2(x,188),Vector2(x,202),color,6,true)
				draw_rect(Rect2(x-13,200,26,5),color)
			elif int(lv[3])>id:draw_circle(Vector2(x,189),8,Color("6d8176"))
		if int(lv[3])>=2:draw_style_box(garage_box(Color("b3a06f")),Rect2(846,255,95,64))
		if int(lv[3])>=3:draw_style_box(garage_box(Color("866e4d")),Rect2(958,255,89,64))
	if int(lv[4])>0:
		draw_style_box(garage_box(Color("765d42")),Rect2(105,427,117,67))
		draw_style_box(radio_style(),Rect2(110,389,107,48))
		for x in [125,202]:draw_circle(Vector2(x,413),13,Color("182b33"));draw_circle(Vector2(x,413),6,Color("80908a"))
		if int(lv[4])>=2:
			for y in [449,465,481]:draw_rect(Rect2(120,y,85,7),Color("bdad7b"))
		if int(lv[4])>=3:
			draw_style_box(garage_box(Color("263b43")),Rect2(85,344,38,71))
			draw_style_box(garage_box(Color("263b43")),Rect2(204,344,38,71))

func garage_box(color:Color) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=color
	box.border_color=color.lightened(.2)
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	return box

func refresh_lobby_trio() -> void:
	for actor in bench_actors:
		if is_instance_valid(actor):actor.queue_free()
	bench_actors=[]
	for n in data.team.size():
		var actor:=actor_for(int(data.team[n]))
		actor.seated=true
		actor.scale=Vector2.ONE*.82
		actor.position=Vector2(405+n*208,384)
		actor.anchor_y=actor.position.y
		bench_actors.append(actor)

func apply_power_settings() -> void:
	Engine.max_fps=30 if data.battery_saver else 60
	idle_visual_accum=0
	menu_redraw_accum=1

func toggle_battery_saver() -> void:
	data.battery_saver=not data.battery_saver
	apply_power_settings()
	data.save_game()
	toast("Battery Saver: 30 FPS, меньше эффектов" if data.battery_saver else "Обычный режим: 60 FPS")
	ui.queue_redraw()

func suspend_app() -> void:
	if app_suspended or closing or data==null:return
	if mode in ["finish_prompt","finisher"]:end_finisher()
	if mode=="battle":pause_battle()
	app_suspended=true
	data.save_game()
	for player in audio_pool+[voice_player,music_player,ambient_player]:
		if is_instance_valid(player):player.stop()
	set_process(false)
	set_physics_process(false)
	Engine.max_fps=5

func resume_app() -> void:
	if not app_suspended:return
	app_suspended=false
	data.accrue_bank()
	data.vault_accrue()
	apply_power_settings()
	set_process(true)
	set_physics_process(true)

func draw_foyer_details() -> void:
	if data.yard_level>=1:
		for n in 3:draw_style_box(wood_style(),Rect2(330+n*239,419-n*35,129,8))
	if data.yard_level>=2:draw_circle(Vector2(585,143),74,Color(1,.81,.42,.055))
	if data.yard_level>=3:
		draw_style_box(radio_style(),Rect2(89,422,85,39))
		for x in [104,157]:draw_circle(Vector2(x,441),10,Color("172a30"));draw_circle(Vector2(x,441),5,Color("82938c"))

func league_fight() -> void:
	if data.league.is_empty():
		if not data.is_open(active_selected):return
		data.season+=1
		var rivals:Array=[]
		for id in Data.HEROES.size():
			if id!=active_selected:rivals.append(id)
		rivals.shuffle()
		var n:int=data.season-1
		var title:String=["Стальной кулак","Корона квартала","Золото ринга","Чёрный барс","Гроза района"][n%5]
		data.league={"hero":active_selected,"round":0,"rivals":rivals.slice(0,3),"title":title+" · "+str(data.season),"serial":data.season}
		data.save_game()
	begin_battle(true,false,-1,true)

func settle_league(won:bool) -> void:
	if data.league.is_empty():return
	result.league_title=data.league.title
	result.champion=false
	if won:data.league.round=int(data.league.round)+1
	if won and int(data.league.round)==3:
		var key:=str(int(data.league.hero))
		if not data.belts.has(key):data.belts[key]=[]
		data.belts[key].append(data.league.duplicate(true))
		result.champion=true
	if not won or result.champion:data.league={}
	data.save_game()

func dojo_state(id:int)->Dictionary:
	return {"id":id,"name":Data.hero_name(id),"hp":data.max_hp(id),"max":data.max_hp(id),"atk":data.attack(id),"st":data.max_stamina(id),"max_st":data.max_stamina(id),"defense":data.defense(id),"speed":data.speed(id),"boost":false,"sp":100.0}

func start_dojo(index:int=-1)->void:
	if not dojo:previous_manual=controls.manual
	dojo=true
	clear_scene_actors()
	controls.reset()
	controls.manual=dojo_manual
	mode="battle"
	battle_kind="dojo"
	left_team.assign([dojo_state(dojo_hero)])
	right_team.assign([dojo_state(dojo_enemy)])
	left_slot=0
	right_slot=0
	boss_intro=0
	entry_a=0
	entry_b=0
	dead_a=0
	dead_b=0
	battle_time=0
	combo_buff=0
	combo_hits=0
	music_player.stop()
	ambient_player.stop()
	a=spawn_active(left_team[0],false,Vector2(552,362))
	b=spawn_active(right_team[0],true,Vector2(700,362))
	if index>=0:dojo_special(index)

func dojo_special(index:int)->void:
	if not dojo or mode!="battle":return
	a.current_move={}
	a.special_queue=[]
	a.stunned=0
	left_team[0].sp=100
	demo_index=index
	trigger_action(a,false)

func dojo_finish()->void:
	mode="finish_prompt"
	fin_won=true
	encore=false
	start_finisher()

func exit_dojo()->void:
	show_yard()
	open_screen("dojo_setup")
