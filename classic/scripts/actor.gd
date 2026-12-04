class_name YardActor
extends Node2D
const Looks=preload("res://scripts/looks.gd")
const Rig25=preload("res://scripts/rig25.gd")

const ARM_A := 58.0
const ARM_B := 57.0
const LEG_A := 76.0
const LEG_B := 78.0
const ELBOW_MIN := deg_to_rad(8.0)
const ELBOW_MAX := deg_to_rad(150.0)
const KNEE_MIN := deg_to_rad(5.0)
const KNEE_MAX := deg_to_rad(125.0)
const HEAD := Vector2(5, -152)
const BODY := Vector2(0, -62)
const SHOULDER := Vector2(0, -105)

var training_dummy:=false
var arena_sprite := false
var immunity:=0.0
var arm_lost := false
var head_lost := false
var chest_mark := false
var blood_hand := false
var held_guard := false
var visual_identity := -1
var facing := 1.0
var fighter_name := "LEONID"
var accent := Color("e7ae64")
var skin_tint := Color.WHITE
var health := 100.0
var stamina := 100.0
var stamina_cap := 100.0
var score := 0.0
var down := false
var fall := 0.0
var lean := 0.0
var recoil := 0.0
var recoil_speed := 0.0
var velocity_x := 0.0
var walk := 0.0
var clock := 0.0
var kick_clock := 0.0
var kick_high := false
var hit_flash := 0.0
var anchor_y := 397.0
var arms: Array = []
var legs: Array = []
var previous_hands: Array[Vector2] = []
var hand_speeds: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var previous_foot := Vector2.ZERO
var foot_speed := Vector2.ZERO
var damage_cooldowns := {}
var aim: Array = [null, null]
var aim_timeout := [0.0, 0.0]
var textures := {}
var trails: Array = []
var rng := RandomNumberGenerator.new()
var hero_id := 0
var costume := 0
var accessory := 0
var accessories:Array=[]
var is_police:=false
var cuffed:=false
var master_pose:=false
var victory_pose:=false
var counter_ready:=false
var pose_drop:=0.0
var fall_start_y:float=-1.0
var seated := false
var seed_cycle := 0.0
var current_move: Dictionary = {}
var move_elapsed := 0.0
var move_duration := 0.8
var move_hit := false
var style_id := 0
var stunned := 0.0
var stun_length := 1.0
var kick_mode := 0
var kick_side := 1
var knee_attack := false
var standby := false
var special_queue:Array=[]
var special_name:String=""
var special_action:=false
var running_preview:=false
var throw_start_x:=0.0
var throw_grip_x:=0.0
var throw_mode:=false
var real_hp_max := 100.0
var suit_textures := {}
var render_far := false


func _ready() -> void:
	rng.randomize()
	for item in ["head", "torso", "upperarm", "forearm", "thigh", "shin", "foot", "shorts"]:
		textures[item] = load("res://assets/art/" + item + ".svg")
	for part in ["torso","upperarm","forearm","thigh","shin","fist","gi","jacket","pant","cuff","shoe","sleeve","wrist","barefoot"]:
		textures[part]=load("res://assets/fighters/"+part+".png")
	textures["sneaker"] = load("res://assets/art/sneaker.svg")
	load_costume()
	textures["head"]=preload("res://scripts/portrait_bank.gd").texture(hero_id)
	reset_pose()

# Exact two-link solution. Distance is clamped using the angular limits first.
# Every endpoint is rebuilt by forward kinematics, so lengths cannot drift.
static func solve_two_link(target: Vector2, length_a: float, length_b: float, bend_sign: float, min_bend: float, max_bend: float) -> Vector2:
	var near := sqrt(length_a * length_a + length_b * length_b + 2.0 * length_a * length_b * cos(max_bend))
	var far := sqrt(length_a * length_a + length_b * length_b + 2.0 * length_a * length_b * cos(min_bend))
	var distance := clampf(target.length(), near, far)
	var direction := target.angle() if target.length() > 0.001 else PI / 2.0
	var bend := acos(clampf((distance * distance - length_a * length_a - length_b * length_b) / (2.0 * length_a * length_b), -1.0, 1.0))
	var shoulder := direction - atan2(length_b * sin(bend * bend_sign), length_a + length_b * cos(bend))
	return Vector2(shoulder, bend * bend_sign)

func reset_pose() -> void:
	arms.clear()
	legs.clear()
	for i in range(2):
		var pose := solve_two_link(Vector2(48 + i * 18, -45 + i * 20), ARM_A, ARM_B, -1, ELBOW_MIN, ELBOW_MAX)
		arms.append({"angle": pose.x, "bend": pose.y, "av": 0.0, "bv": 0.0})
		var foot_goal := Vector2(36 if i == 0 else -29, 146 + hip_local(i).y * 0.65)
		var leg := solve_two_link(foot_goal - hip_local(i), LEG_A, LEG_B, 1, KNEE_MIN, KNEE_MAX)
		legs.append({"angle": leg.x, "bend": leg.y, "av": 0.0, "bv": 0.0})
	previous_hands = [hand_global(0), hand_global(1)]
	previous_foot = foot_global(1)

func motor(joint: Dictionary, goal: Vector2, dt: float, leg: bool = false) -> void:
	var response := (870.0 if kick_clock>0 else 280.0) if leg else 430.0
	var damping := (47.0 if kick_clock>0 else 31.0) if leg else 35.0
	joint.av = clampf(joint.av + (wrapf(goal.x - joint.angle, -PI, PI) * response - joint.av * damping) * dt, -15.0, 15.0)
	joint.bv = clampf(joint.bv + ((goal.y - joint.bend) * response - joint.bv * damping) * dt, -18.0, 18.0)
	joint.angle = wrapf(joint.angle + joint.av * dt, -PI, PI)
	joint.bend += joint.bv * dt
	var lo := KNEE_MIN if leg else -ELBOW_MAX
	var hi := KNEE_MAX if leg else -ELBOW_MIN
	if joint.bend < lo or joint.bend > hi:
		joint.bend = clampf(joint.bend, lo, hi)
		joint.bv = 0.0
	# Avoid the upper leg folding behind the pelvis during kicks or impacts.
	if leg:
		joint.angle = clampf(joint.angle, deg_to_rad(-100), deg_to_rad(160))
	else:
		joint.angle = clampf(joint.angle, deg_to_rad(-155), deg_to_rad(155))

func step(dt: float) -> void:
	immunity=maxf(0,immunity-dt)
	clock += dt
	if seated:
		seat_step(dt)
		return
	if running_preview:
		run_step(dt)
		return
	update_action(dt)
	hit_flash = maxf(0, hit_flash - dt)
	for key in damage_cooldowns.keys():
		damage_cooldowns[key] -= dt
		if damage_cooldowns[key] <= 0:
			damage_cooldowns.erase(key)
	recoil_speed += (-recoil * 110.0 - recoil_speed * 16.0) * dt
	recoil += recoil_speed * dt
	if down:
		fall = minf(1.0, fall + dt * 1.25)
		rotation = -facing * smoothstep(0.0, 1.0, fall) * PI * 0.49
		position.y = lerpf(fall_start_y if fall_start_y>=0 else anchor_y, 534.0, smoothstep(.12, .90, fall))
		velocity_x *= exp(-6.0 * dt)
		position.x = clampf(position.x + velocity_x * dt, 190, 1090)
		for i in range(2):
			motor(arms[i], Vector2(0.5 + i * 0.45, -1.2), dt)
			motor(legs[i], Vector2(1.1 + i * 0.3, 0.6), dt, true)
	else:
		var tired := lerpf(0.45, 1.0, clampf(stamina / 24.0, 0.0, 1.0))
		var pace:float=[.79,1.23,1.05,1.15,.76][style_id-47] if style_id in range(47,52) else 1.0
		velocity_x = move_toward(velocity_x, walk * 132.0*pace, dt * 550.0)
		position.x = clampf(position.x + velocity_x * dt, 155, 1125)
		var desired_drop:=12.0 if style_id==15 else (12.0+sin(clock*2.5)*5 if style_id==23 else 0.0)
		if not current_move.is_empty():
			var progress:float=clampf(move_elapsed/maxf(.01,move_duration),0,1)
			if current_move.kind in ["throw","wristthrow"]:desired_drop=29*sin(progress*PI)
			elif current_move.kind=="groin":desired_drop=84.0*sin(progress*PI)
			elif current_move.kind=="lowchain":desired_drop=40.0
			elif current_move.kind=="au":desired_drop=-65*sin(progress*PI)
			elif current_move.kind in ["tornado","flyingknee"]:desired_drop=-38*sin(progress*PI)
			elif current_move.kind=="meialua":desired_drop=22*sin(progress*PI)
		pose_drop=lerpf(pose_drop,desired_drop,1.0-exp(-24.0*dt))
		position.y = anchor_y+pose_drop
		lean = lerpf(lean, walk * facing * 0.055 + recoil, 1.0 - exp(-16.0 * dt))
		stamina = minf(stamina_cap, stamina + dt * (12.0 if aim[0] == null and aim[1] == null else 6.0))
		for i in range(2):
			var target := Vector2(45 + i * 17, -40 + i * 23)
			if style_id == 3 or style_id == 10: target = Vector2(35 + i * 13, -59 + i * 7)
			if style_id == 1: target = Vector2(58 + i * 12, -20 + i * 32)
			if style_id == 4: target = Vector2(55 + i * 18, -9 + i * 16)
			if style_id==11:target=Vector2(65+i*12,-15+i*12)
			if style_id==12:target=Vector2(32+i*15,24+i*10)
			if style_id==13:target=Vector2(50+i*12,-20+sin(clock*2+i)*18)
			if style_id==14:target=Vector2(32,-55) if i==0 else Vector2(83,-43)
			if style_id==15:target=Vector2(66,-35) if i==0 else Vector2(82,-17)
			if style_id==16:target=Vector2(37,-57) if i==0 else Vector2(58,-18)
			if style_id==17:target=Vector2(62,-27) if i==0 else Vector2(77,-7)
			if style_id==18:target=Vector2(76,-46) if i==0 else Vector2(39,-58)
			if style_id==19:target=Vector2(38,-62) if i==0 else Vector2(55,-42)
			if style_id==20:target=Vector2(34,-22) if i==0 else Vector2(46,-8)
			if style_id==21:target=Vector2(39,-56) if i==0 else Vector2(62,-39)
			if style_id==22:target=Vector2(53+sin(clock*2.8+i)*12,-19+sin(clock*2.8+i)*24)
			if style_id==23:target=Vector2(50+sin(clock*3+i*PI)*22,-24+cos(clock*3+i*PI)*20)
			if style_id==24:target=Vector2(30,-54) if i==0 else Vector2(42,-39)
			if style_id==25:target=Vector2(67,-41) if i==0 else Vector2(51,-18)
			if style_id>=32:
				var stance:int=NEW_STANCES.get(style_id,0)
				target=Vector2(35+i*15,-55+i*12) if stance in [3,6,21] else (Vector2(55+i*12,-20+i*12) if stance in [4,20] else Vector2(48+i*16,-38+i*15))
			if style_id==42:target=Vector2(62,-17) if i==0 else Vector2(38,-8)
			if style_id==43:target=Vector2(38,-65) if i==0 else Vector2(58,-48)
			if style_id==44:target=Vector2(72,-42) if i==0 else Vector2(40,-25)
			if style_id==45:target=Vector2(30,-28) if i==0 else Vector2(35,-12)
			if style_id==46:target=Vector2(29,-55) if i==0 else Vector2(48,-32)
			if style_id==47:target=Vector2(52,-38) if i==0 else Vector2(38,-16)
			if style_id==48:target=Vector2(60,-55+sin(clock*6)*11) if i==0 else Vector2(32,-18)
			if style_id==49:target=Vector2(36,-65) if i==0 else Vector2(48,-58)
			if style_id==50:target=Vector2(82,-38) if i==0 else Vector2(30,-15)
			if style_id==51:target=Vector2(30,-22) if i==0 else Vector2(54,-30)
			if master_pose:target+=Vector2(10,-10 if i==0 else 8)
			if victory_pose:target=Vector2(12,-105) if i==1 else Vector2(32,-12)
			if victory_pose and style_id>=47:
				var poses=[[Vector2(35,-8),Vector2(49,-34)],[Vector2(58,-82),Vector2(77,-58)],[Vector2(24,12),Vector2(35,15)],[Vector2(73,-29),Vector2(36,-69)],[Vector2(30,-50),Vector2(43,-50)]]
				target=poses[style_id-47][i]
			if held_guard: target = Vector2(30 + i * 12, -62 + i * 5)
			if aim[i] != null:
				target = aim[i]
				stamina = maxf(0.0, stamina - dt * minf(8, absf(arms[i].av) * 1.6 + absf(arms[i].bv)))
			var goal := solve_two_link(target, ARM_A, ARM_B, -1, ELBOW_MIN, ELBOW_MAX)
			motor(arms[i], goal, dt * tired)
			if aim_timeout[i] > 0:
				aim_timeout[i] -= dt
				if aim_timeout[i] <= 0:
					aim[i] = null
		for i in range(2):
			var phase := clock * 9.0 + i * PI
			var stride := sin(phase) * 24.0 if absf(walk) > 0.1 else 0.0
			var lift := maxf(0, cos(phase)) * 13.0 if absf(walk) > 0.1 else 0.0
			var foot_goal := Vector2((36 if i == 0 else -29) + stride * walk * facing, 146 - lift + hip_local(i).y * 0.65)
			foot_goal.y-=pose_drop/maxf(.1,scale.y)
			if style_id == 1: foot_goal.x *= 1.15
			if style_id==14:foot_goal.x=(43 if i==0 else -43)+stride*walk*facing
			if style_id==15:foot_goal.x=(22 if i==0 else -19)+stride*.7*walk*facing
			if style_id==16:foot_goal.x=(51 if i==0 else -49)+stride*walk*facing
			if style_id==17:foot_goal.x=(46 if i==0 else -40)+stride*.8*walk*facing
			if style_id==18:foot_goal.x=(35 if i==0 else -47)+stride*walk*facing
			if style_id==20:foot_goal.x=(40 if i==0 else -35)+stride*.5*walk*facing
			if style_id==21:foot_goal.x=(48 if i==0 else -43)+stride*walk*facing
			if style_id==22:foot_goal.x+=sin(clock*2.5+i*PI)*12
			if style_id==23:foot_goal.x=(48 if i==0 else -44)+sin(clock*3+i*PI)*16
			if kick_clock > 0.0 and i == kick_side:
				var t:=clampf(1.0-kick_clock/.62,0,1)
				var base:=foot_goal
				var chamber:=Vector2(46,49 if kick_mode==0 else 17)
				var contact:=Vector2(147,72) if kick_mode==0 else (Vector2(139,-60) if kick_mode==1 else Vector2(92,-126))
				if knee_attack:contact=Vector2(81,-45)
				if t<.24:foot_goal=base.lerp(chamber,smoothstep(0,.24,t))
				elif t<.51:foot_goal=chamber.lerp(contact,smoothstep(.24,.51,t))
				elif t<.67:foot_goal=contact
				elif t<.83:foot_goal=contact.lerp(chamber,smoothstep(.67,.83,t))
				else:foot_goal=chamber.lerp(base,smoothstep(.83,1,t))
			elif kick_clock>0:
				foot_goal=Vector2(18 if i==0 else -34,146-pose_drop/maxf(.1,scale.y)+hip_local(i).y*.65)
			if not current_move.is_empty() and current_move.kind=="au":foot_goal=Vector2(-95 if i==1 else 75,110 if i==1 else 130)
			var goal := solve_two_link(foot_goal - hip_local(i), LEG_A, LEG_B, 1, KNEE_MIN, KNEE_MAX)
			if not current_move.is_empty() and current_move.kind=="groin" and i==0 and pose_drop>38:
				goal=Vector2(PI/2,1.9)
			motor(legs[i], goal, dt, true)
		kick_clock = maxf(0.0, kick_clock - dt)
	if not down:
		if stunned > 0:
			stunned = maxf(0.0, stunned - dt)
			var tumble := sin((1.0 - stunned / stun_length) * PI)
			rotation = -facing * tumble * (1.8 if throw_mode else 0.95)
			position.y = anchor_y + tumble * 55
			if throw_mode:
				var t:=clampf(1-stunned/stun_length,0,1)
				var land:=smoothstep(.24,.57,t)
				var recover:=smoothstep(.69,1,t)
				var grip:=lerpf(throw_start_x,throw_grip_x,smoothstep(0,.21,t))
				position.x=clampf(grip-facing*102*smoothstep(.21,.57,t),155,1125)
				rotation=-facing*(1.49*land+.48*sin(PI*minf(t/.57,1)))*(1-recover)
				position.y=anchor_y-42*sin(PI*minf(t/.54,1))+(531-anchor_y)*land*(1-recover)
		else:
			rotation = lerp_angle(rotation, 0, 1.0 - exp(-12.0 * dt))
			throw_mode=false
	if not down and stunned<=0 and not current_move.is_empty():
		var phase_:float=clampf(move_elapsed/maxf(.01,move_duration),0,1)
		if current_move.kind=="au":rotation=-facing*PI*sin(phase_*PI)
		elif current_move.kind=="meialua":rotation=-facing*.33*sin(phase_*PI)
		elif current_move.kind=="tornado":rotation=-facing*.20*sin(phase_*PI)
	for i in range(2):
		var now := hand_global(i)
		hand_speeds[i] = (now - previous_hands[i]) / maxf(0.0001, dt)
		previous_hands[i] = now
	var now_foot := foot_global(1)
	foot_speed = (now_foot - previous_foot) / maxf(0.0001, dt)
	previous_foot = now_foot
	queue_redraw()

func to_facing(p: Vector2) -> Vector2:
	return Vector2(p.x * facing, p.y)

const NEW_PROFILES:Dictionary={47:Vector4(1.09,.2,1.1,.99),48:Vector4(.98,.24,.97,.96),49:Vector4(1.05,.24,1.05,.98),50:Vector4(.97,.25,.99,.98),51:Vector4(1.18,.19,1.18,1.01),32:Vector4(1.24,0.18,1.24,1.04),33:Vector4(1.1,0.2,1.12,1),34:Vector4(0.94,0.23,0.94,1),35:Vector4(1.17,0.18,1.17,1.02),36:Vector4(1.03,0.22,1.05,1),37:Vector4(1.12,0.2,1.13,1),38:Vector4(1.13,0.2,1.1,0.98),39:Vector4(0.94,0.23,0.96,1),40:Vector4(0.88,0.24,0.91,1),41:Vector4(1.01,0.22,1.02,1)}
const NEW_STANCES:Dictionary={32:20,33:4,34:1,35:20,36:21,37:3,38:16,39:6,40:14,41:23,42:4,43:3,44:16,45:20,46:24}
func rig_profile() -> Vector4:
	return NEW_PROFILES.get(hero_id, Rig25.profile(clampi(hero_id,0,29))) if hero_id>=32 else Rig25.profile(hero_id)

func torso_angle() -> float:
	return clampf(lean * 0.25, -0.15, 0.15)

func torso_point(point: Vector2) -> Vector2:
	return Vector2(point.x * rig_profile().x, point.y).rotated(torso_angle())

func shoulder_local(i: int) -> Vector2:
	# Right-facing art exposes the rear (near) shoulder on the left.
	# Socket, garment and head share one rigid torso transform.
	return torso_point(Rig25.project_socket(31.0 if i == 0 else -31.0, SHOULDER.y - 5.0, rig_profile().y))

func hip_local(i: int) -> Vector2:
	var hip := Rig25.project_socket(20.0 if i == 0 else -20.0, 0.0, rig_profile().y)
	return Vector2(hip.x * rig_profile().x, hip.y)

func begin_torso_draw() -> void:
	draw_set_transform(Vector2.ZERO, torso_angle() * facing, Vector2(facing * rig_profile().x, 1.0))

func begin_head_draw(face_dir: float) -> void:
	var head_scale := rig_profile().w * (1.28 if hero_id>=42 else (1.12 if hero_id>=32 else 1.0))
	draw_set_transform(to_facing(torso_point(HEAD)), torso_angle() * facing * 0.35, Vector2(face_dir * head_scale, head_scale))

func depth_tint(color: Color) -> Color:
	return color.darkened(0.20) if render_far else color

func foot_angle(i: int, pts: Array[Vector2]) -> float:
	if kick_clock > 0.0 and i == kick_side or down or seated or running_preview:
		return clampf(wrapf((pts[2] - pts[1]).angle() - PI / 2.0, -PI, PI), -1.45, 1.2) * facing
	return 0.0

func fist_angle(pts: Array[Vector2]) -> float:
	return wrapf((pts[2] - pts[1]).angle() - PI / 2.0, -PI, PI) * facing


func arm_points(i: int) -> Array[Vector2]:
	var start := shoulder_local(i)
	var elbow := start + Vector2.from_angle(arms[i].angle) * ARM_A
	var hand := elbow + Vector2.from_angle(arms[i].angle + arms[i].bend) * ARM_B
	return [start, elbow, hand]

func leg_points(i: int) -> Array[Vector2]:
	var hip := hip_local(i)
	var knee := hip + Vector2.from_angle(legs[i].angle) * LEG_A
	var ankle := knee + Vector2.from_angle(legs[i].angle + legs[i].bend) * LEG_B
	return [hip, knee, ankle]

func hand_global(i: int) -> Vector2:
	return to_global(to_facing(arm_points(i)[2]))

func projectile_origin(kind:String, hand:int) -> Vector2:
	if kind in ["pistol","service","knife","star"]:
		return hand_global(hand)+global_transform.basis_xform(Vector2(facing*(42 if kind in ["pistol","service"] else 12),-13 if kind in ["pistol","service"] else 0))
	if kind=="breath":
		var mouth := Vector2(23*facing,6)*rig_profile().w
		return to_global(to_facing(torso_point(HEAD))+mouth.rotated(torso_angle()*facing*.35))
	var pts := arm_points(hand)
	return to_global(to_facing(pts[2]+(pts[2]-pts[1]).normalized()*22))

func foot_global(i: int) -> Vector2:
	return to_global(to_facing(leg_points(i)[2]))

func head_global() -> Vector2:
	return to_global(to_facing(torso_point(HEAD)))

func body_global() -> Vector2:
	return to_global(to_facing(torso_point(BODY)))

func jab(i: int, high := true) -> void:
	if down or stamina < 6:
		return
	aim[i] = Vector2(110, -62 if high else 20)
	aim_timeout[i] = 0.24
	stamina -= 4

func kick(high: bool) -> void:
	if down or kick_clock > 0 or stamina < 16:
		return
	kick_clock = 0.62
	kick_high = high
	stamina -= 16

func receive_hit(damage: float, impulse: float, head_hit: bool) -> void:
	if immunity>0:damage*=.2
	if not training_dummy:health = maxf(0, health - damage)
	velocity_x += impulse
	recoil_speed += -facing * signf(impulse) * (1.4 if head_hit else 0.6)
	hit_flash = 0.13
	if health <= 0:
		down = true
		fall_start_y=position.y
		fall = 0
		velocity_x = clampf(impulse, -100, 100)
		aim = [null, null]

func shoulder_cap(pts:Array[Vector2],tint:Color,part:String="sleeve") -> void:
	# Fill the actual shoulder joint with a continuous silhouette, independent of sleeve alpha.
	var joint:Vector2=to_facing(pts[0])
	var upper:Vector2=to_facing(pts[1])
	var root:Vector2=to_facing(torso_point(Vector2(0,-108)))
	var radius:float=17.5*rig_profile().z
	var shade:Color=depth_tint(Color("bf8765") * tint if part=="upperarm" else tint)
	var direction:Vector2=(upper-joint).normalized()
	draw_line(root.lerp(joint,.35),joint,shade,radius*1.85,true)
	draw_circle(joint,radius,shade,true,-1,true)
	draw_line(joint,joint+direction*19.0,shade,radius*1.85,true)
	draw_set_transform(joint,(upper-joint).angle()-PI/2.0,Vector2.ONE)
	draw_texture_rect(textures[part],Rect2(-radius,-radius,radius*2.0,45.0),false,depth_tint(tint))
	draw_set_transform(Vector2.ZERO)

func bone(tex: Texture2D, start: Vector2, end: Vector2, width: float, length_value: float, tint := Color.WHITE) -> void:
	# Width is a static character trait, not an attack animation parameter.
	var projected_width := width * rig_profile().z * (0.94 if render_far else 1.0)
	draw_set_transform(start, (end - start).angle() - PI / 2, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-projected_width / 2.0, -6, projected_width, length_value + 12), false, depth_tint(tint))
	draw_set_transform(Vector2.ZERO)

func load_costume() -> void:
	var idx := hero_id
	if costume > 0 and costume<4: idx = 10 + costume
	idx = clampi(idx, 0, 13)
	for part in ["torso", "upperarm", "forearm", "thigh", "shin"]:
		suit_textures[part] = load("res://assets/art/suit%d_%s.svg" % [idx,part])

func _draw() -> void:
	var identity := hero_id
	if visual_identity >= 0: hero_id = visual_identity
	draw_fighter()
	if not arms.is_empty():draw_held_item()
	if chest_mark: draw_circle(to_facing(torso_point(BODY)),9,Color("#761924"))
	if blood_hand: draw_circle(to_facing(arm_points(1)[2]),12,Color("#891c2a"))
	hero_id = identity

const Dress=preload("res://scripts/dress_art.gd")

func draw_fighter() -> void:
	if textures.is_empty() or arms.is_empty(): return
	if hero_id==48 and costume in [0,1] and current_move.get("kind","")!="slash":
		draw_set_transform(to_facing(torso_point(Vector2(-10,-55))),-.38*facing,Vector2(facing,1))
		draw_texture_rect(Dress.props[9],Rect2(-9,-97,18,169),false)
		draw_set_transform(Vector2.ZERO)
	if has_accessory(77) or (hero_id==48 and costume in [0,1] and current_move.get("kind","")!="slash"):
		begin_torso_draw()
		draw_set_transform(to_facing(torso_point(Vector2(-10,-59))),.42*facing+torso_angle()*facing,Vector2(facing,1))
		draw_texture_rect(Dress.props[9],Rect2(-12,-99,24,174),false)
		draw_set_transform(Vector2.ZERO)
	if costume>=4 or hero_id>=11:
		draw_style_costume()
		return
	var dressed := true
	for i in range(2):
		if kick_clock<=0.0 or i!=kick_side:draw_classic_leg(i,dressed)
	draw_arm(0)
	render_far = false
	var face_dir:=facing
	if not current_move.is_empty() and current_move.get("kind","")=="spin":
		var phase:float=move_elapsed/move_duration
		
		draw_arc(to_facing(Vector2(30,30)),115,-1.7,1.2,28,Color(1,.78,.28,.35 if special_action else .15),5,true)
	begin_head_draw(face_dir)
	if head_lost: draw_set_transform(Vector2(-10000,-10000))
	draw_film_head()
	if hero_id == 10:
		draw_arc(Vector2(-1,-17),27,PI,TAU,20,Color("aa5e32"),7,true)
	if hero_id == 4:
		draw_line(Vector2(13,13),Vector2(27,15),Color("3b2928"),5,true)
	if has_any_accessory([1,10]):
		draw_colored_polygon(PackedVector2Array([Vector2(-32,-22),Vector2(-27,-43),Vector2(18,-43),Vector2(32,-24)]),Color("a73535") if has_accessory(10) else Color("1d283b"))
		draw_line(Vector2(-30,-23),Vector2(44,-23),Color("263449"),8,true)
		draw_line(Vector2(-12,-37),Vector2(2,-36),Color("c4c6bd"),2,true)
	draw_head_accessory()
	draw_extra_head()
	if health < real_hp_max*0.45: draw_circle(Vector2(20,-2),5,Color(0.45,0.1,0.17,0.45))
	if seated:
		draw_line(Vector2(15,17),Vector2(26,17+sin(clock*7)*1.6),Color("704a38"),2,true)
	draw_set_transform(Vector2.ZERO)
	begin_torso_draw()
	draw_jacket(textures.jacket,accent.lightened(.13))
	if not dressed:
		draw_texture_rect(textures.shorts,Rect2(-45,-12,90,67),false,Color(0.5,0.5,0.53))
	draw_film_torso()
	draw_extra_torso()
	if has_any_accessory([2,11]):
		draw_arc(Vector2(0,-104),22,0.15,PI-0.15,20,Color("bfc7cf") if has_accessory(11) else Color("e4be62"),3,true)
		draw_circle(Vector2(0,-81),4,Color("e4be62"))
	if has_any_accessory([3,8]):
		draw_line(Vector2(-25,-105),Vector2(25,-12),Color("20242c"),6,true)
		draw_style_box(bag_style(),Rect2(8,-28,38,29))
	draw_set_transform(Vector2.ZERO)
	if kick_clock>0.0:
		var i:int=kick_side
		draw_classic_leg(i,dressed)
	draw_arm(1)
	draw_set_transform(Vector2.ZERO)
	draw_cuffs()

func bag_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("382f27")
	box.border_color = Color("74604b")
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	return box

func draw_arm(i: int) -> void:
	if arm_lost and i == 1: return
	render_far = i == 0
	var pts := arm_points(i)
	var dressed := hero_id != 2 or costume > 0
	var tint := accent.lightened(.13) if dressed else skin_tint.darkened(0.1 if i == 0 else 0.0)
	shoulder_cap(pts, tint, "sleeve" if dressed else "upperarm")
	bone(textures.sleeve if dressed else textures.upperarm,to_facing(pts[0]),to_facing(pts[1]),32,ARM_A,tint)
	bone(textures.wrist if dressed else textures.forearm,to_facing(pts[1]),to_facing(pts[2]),27,ARM_B,tint)
	
	if has_accessory(51):draw_circle(to_facing(pts[1]),13,Color("#363b44"))
	if has_accessory(52):draw_arm_ink(to_facing(pts[0]),to_facing(pts[1]),"boyka")
	draw_set_transform(to_facing(pts[2]),fist_angle(pts),Vector2(facing,1))
	draw_texture_rect(textures.fist,Rect2(-14,-7,32,34),false,depth_tint(skin_tint))
	draw_wrist_accessory(i)
	draw_extra_wrist(i)
	if seated and i == 1 and sin(clock*1.65)>0.4:
		draw_circle(Vector2(12,-7),2.3,Color("d9c5a2"))
	draw_set_transform(Vector2.ZERO)
	render_far = false

func joint_cap(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center,radius*0.84,depth_tint(color))

func seat_step(dt: float) -> void:
	seed_cycle = sin(clock*1.65+hero_id)
	for i in range(2):
		var goal := Vector2(.16 if i==0 else -.07, 1.69 if i==0 else 1.49)
		motor(legs[i],goal,dt,true)
		var reach := Vector2(20+i*8,82) if cuffed else (Vector2(30,-64) if i == 1 and seed_cycle>0.3 else Vector2(48,64+i*5))
		motor(arms[i],solve_two_link(reach,ARM_A,ARM_B,-1,ELBOW_MIN,ELBOW_MAX),dt)
	lean = sin(clock*1.2+hero_id)*0.015
	queue_redraw()

func start_move(move: Dictionary) -> void:
	if down or stunned>0: return
	current_move = move.duplicate()
	move_elapsed = 0
	move_duration = float(move.get("duration",0.8))
	move_hit = false
	stamina = maxf(0,stamina-float(move.get("cost",8)))

func update_action(dt: float) -> void:
	if current_move.is_empty() or down or stunned>0:
		if stunned>0: aim=[null,null]
		return
	move_elapsed += dt
	var phase := move_elapsed / move_duration
	var kind: String = current_move.get("kind","jab")
	var hand: int = current_move.get("hand",1)
	if kind in ["low","middle","high","spin","front","knee","tornado","flyingknee","meialua"]:
		kick_mode = 0 if kind=="low" else (2 if kind in ["high","spin","tornado","meialua"] else 1)
		knee_attack=kind in ["knee","flyingknee"]
		kick_clock = maxf(0.001,0.62*(1.0-phase))
		aim=[Vector2(30,-60),Vector2(42,-40)]
	elif kind=="au":
		aim=[Vector2(38,-85),Vector2(45,-85)]
	elif kind in ["throw","wristthrow","sweep","clinch","rasteira"]:
		aim=[Vector2(70,-5),Vector2(98,5)] if phase>0.28 else [Vector2(35,10),Vector2(48,15)]
		if kind in ["sweep","rasteira"]:
			kick_clock = maxf(0.001,0.62*(1.0-phase))
			kick_mode=0
	elif kind=="shoulder":
		aim=[Vector2(12,-32),Vector2(22,-15)]
		recoil=.32*sin(phase*PI)
	elif kind in ["chain","lowchain"]:
		aim[hand]=Vector2(95,12 if kind=="lowchain" else -55) if phase>.18 and phase<.72 else Vector2(57,-20)
		aim[1-hand]=Vector2(60,-25)
	elif kind=="breath":
		aim=[Vector2(22,18),Vector2(30,25)]
		recoil=-.15*sin(phase*PI)
	elif kind in ["energy","soulfire"]:
		aim[hand]=Vector2(110,-29) if phase>.32 else Vector2(62,-29)
		aim[1-hand]=Vector2(53,-14)
	elif kind in ["pistol","service","knife","star"]:
		aim[hand]=Vector2(106,-25) if phase>.2 else Vector2(36,6)
		aim[1-hand]=Vector2(48,-26)
	elif kind=="headbutt":
		recoil=.55*sin(phase*PI)
		aim=[Vector2(18,12),Vector2(25,10)]
	elif kind=="immunity":
		aim=[Vector2(34,-66),Vector2(42,-62)]
	elif kind=="groin":
		aim[hand]=Vector2(22,68) if phase<.25 else Vector2(105,65)
		aim[1-hand]=Vector2(29,-34)
	elif kind=="inch":
		aim[hand]=Vector2(66,35) if phase<.38 else Vector2(92,43)
		aim[1-hand]=Vector2(28,-25)
	elif kind=="intercept":
		aim[hand]=Vector2(108,-55) if phase>.14 else Vector2(77,-43)
		aim[1-hand]=Vector2(26,-54)
	elif kind in ["palm","parry"]:
		aim[hand]=Vector2(102,-39) if kind=="palm" and phase>.23 else Vector2(80,-32)
		aim[1-hand]=Vector2(51,-11)
	elif kind=="guard":
		aim=[Vector2(32,-66),Vector2(43,-58)]
	elif kind=="slip":
		aim=[Vector2(25,-58),Vector2(39,-50)]
		recoil=-0.13*sin(phase*PI)
	else:
		var target := Vector2(-18,-25) if phase<0.24 else Vector2(112,-58)
		if kind in ["slash","silver"]:target=Vector2(16,-79).lerp(Vector2(116,-6),clampf(phase*1.5,0,1))
		if kind=="body": target=Vector2(20,42) if phase<0.24 else Vector2(110,30)
		if kind=="upper": target=Vector2(28,65) if phase<0.24 else Vector2(84,-82)
		if kind=="hook": target=Vector2(-25,-66) if phase<0.24 else Vector2(98,-54)
		if kind=="hammer":target=Vector2(15,-100) if phase<.24 else Vector2(105,-32)
		if kind=="elbow": target=Vector2(5,-58) if phase<0.24 else Vector2(75,-40)
		if phase>0.68: target=Vector2(40,-42)
		aim[hand]=target
		aim[1-hand]=Vector2(32,-52)
	if phase>=1:
		current_move={}
		aim=[null,null]
		kick_clock=0

func invariant_report() -> Dictionary:
	var max_error := 0.0
	var illegal := 0
	for i in range(2):
		var p := arm_points(i)
		max_error = maxf(max_error, absf(p[0].distance_to(p[1]) - ARM_A))
		max_error = maxf(max_error, absf(p[1].distance_to(p[2]) - ARM_B))
		if arms[i].bend > -ELBOW_MIN + 0.0001 or arms[i].bend < -ELBOW_MAX - 0.0001:
			illegal += 1
		p = leg_points(i)
		max_error = maxf(max_error, absf(p[0].distance_to(p[1]) - LEG_A))
		max_error = maxf(max_error, absf(p[1].distance_to(p[2]) - LEG_B))
		if legs[i].bend < KNEE_MIN - 0.0001 or legs[i].bend > KNEE_MAX + 0.0001:
			illegal += 1
	return {"max_bone_error": max_error, "illegal_joints": illegal}


func run_step(dt:float) -> void:
	for i in 2:
		var phase:=clock*9.5+i*PI
		motor(legs[i],Vector2(1.35+sin(phase)*.62,.68+maxf(0,-sin(phase))*.9),dt,true)
		motor(arms[i],Vector2(1.05-sin(phase)*.65,-1.6),dt)
	lean=.08
	queue_redraw()

func cloth_segment(a:Vector2,b:Vector2,width:float,color:Color,trim:Color=Color.TRANSPARENT,part:String="pant") -> void:
	bone(textures[part],a,b,width+4,a.distance_to(b),color.lightened(.12))
	if trim.a>0:
		var n:=(b-a).normalized().orthogonal()*width*.24
		draw_line(a.lerp(b,.12)+n,b.lerp(a,.09)+n*.8,trim.darkened(.15),2,true)

func draw_style_arm(i:int,look:Dictionary) -> void:
	if arm_lost and i == 1: return
	render_far = i == 0
	var pts:=arm_points(i)
	var kind:String=look.kind
	var clothed:bool=kind in ["gi","track","sambo","police","swat","work","overalls","coat","drunk","dragon","kungfugi","changshan","blazer","walker","hakama","leather"]
	var tint:Color=(Color("656b68") if kind=="work" else Color(look.top))
	shoulder_cap(pts,tint.lightened(.12) if clothed else skin_tint,"sleeve" if clothed else "upperarm")
	if clothed:
		cloth_segment(to_facing(pts[0]),to_facing(pts[1]),32,tint,Color(look.trim) if kind=="dragon" or costume>=7 else Color.TRANSPARENT,"sleeve")
		
		cloth_segment(to_facing(pts[1]),to_facing(pts[2]),26,tint,Color(look.trim) if kind=="dragon" or costume>=7 else Color.TRANSPARENT,"wrist")
	else:
		bone(textures.upperarm,to_facing(pts[0]),to_facing(pts[1]),32,ARM_A,skin_tint)
		joint_cap(to_facing(pts[1]),11,Color("cd936f")*skin_tint)
		bone(textures.forearm,to_facing(pts[1]),to_facing(pts[2]),27,ARM_B,skin_tint)
	if look.has("tattoo") and not clothed:draw_arm_ink(to_facing(pts[0]),to_facing(pts[1]),str(look.tattoo))
	var metal_arm:bool=(hero_id==47 and costume==0) or kind=="endo" or (look.get("cyberarm",false) and i==0)
	if metal_arm:
		draw_mech_segment(to_facing(pts[0]),to_facing(pts[1]),23)
		draw_mech_segment(to_facing(pts[1]),to_facing(pts[2]),19)
	elif int(look.get("robot",-1))==1 and i==1:
		draw_mech_segment(to_facing(pts[1]).lerp(to_facing(pts[2]),.25),to_facing(pts[1]).lerp(to_facing(pts[2]),.75),16)
	if has_accessory(51):draw_circle(to_facing(pts[1]),13,Color("#363b44"))
	if has_accessory(52):draw_arm_ink(to_facing(pts[0]),to_facing(pts[1]),"boyka")
	draw_set_transform(to_facing(pts[2]),fist_angle(pts),Vector2(facing,1))
	if metal_arm:
		draw_texture_rect(Dress.props[8],Rect2(-15,-7,33,35),false)
		for y in [-8,0,8]:draw_line(Vector2(-10,y),Vector2(12,y),Color("3a575f"),3,true)
	elif look.get("gloves",false) and not kind in ["boxing","savate","shorts","thai","sambo"]:
		draw_texture_rect(textures.fist,Rect2(-16,-9,36,39),false,Color(look.trim))
		draw_line(Vector2(-14,9),Vector2(14,9),Color(look.pants),7,true)
	elif style_id in [15,17] and (current_move.is_empty() or current_move.get("kind","") in ["palm","parry","clinch","wristthrow"]):
		draw_style_box(colored_box(Color("ce9875")*skin_tint,5),Rect2(-10,-14,23,28))
		for finger in 3:draw_line(Vector2(0+finger*4,-10),Vector2(0+finger*4,-23),Color("ce9875")*skin_tint,3,true)
	else:
		draw_texture_rect(textures.fist,Rect2(-14,-7,32,34),false,depth_tint(skin_tint))
	draw_wrist_accessory(i)
	draw_extra_wrist(i)
	if is_police and i==1:
		var swing:float=sin(clampf(move_elapsed/maxf(.1,move_duration),0,1)*PI) if not current_move.is_empty() else 0
		var tip:=Vector2(0,-69).rotated(-.35+swing*2.0)
		draw_line(Vector2.ZERO,tip,Color("10181e"),10,true)
		draw_line(Vector2(2,0),tip+Vector2(2,0),Color("56616a"),2,true)
		draw_circle(tip,5,Color("151f25"))
	draw_set_transform(Vector2.ZERO)
	render_far = false

func colored_box(color:Color,radius:int=4) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.border_color=color.darkened(.5)
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	return style

func draw_head_accessory() -> void:
	if is_police:
		draw_colored_polygon(PackedVector2Array([Vector2(-33,-25),Vector2(-35,-47),Vector2(24,-50),Vector2(33,-24)]),Color("354a60"))
		draw_line(Vector2(-31,-25),Vector2(32,-25),Color("9c3537"),9,true)
		draw_line(Vector2(-22,-20),Vector2(47,-20),Color("142331"),7,true)
		draw_colored_polygon(PackedVector2Array([Vector2(3,-41),Vector2(13,-41),Vector2(13,-31),Vector2(8,-26),Vector2(3,-31)]),Color("d5b66c"))
	if has_accessory(4):
		draw_line(Vector2(-28,-24),Vector2(29,-24),Color("b63334"),11,true)
		draw_colored_polygon(PackedVector2Array([Vector2(-29,-24),Vector2(-56,-7),Vector2(-39,-29)]),Color("a8292d"))
	if has_accessory(5):
		draw_arc(Vector2(0,-17),27,PI,TAU,20,Color("202127"),18,true)
		draw_line(Vector2(-29,-19),Vector2(28,-19),Color("44464b"),9,true)
	if has_accessory(6):
		draw_style_box(colored_box(Color("202a33")),Rect2(6,-15,26,14))
		draw_line(Vector2(-22,-14),Vector2(10,-9),Color("b6aa76"),3,true)
	if has_any_accessory([1,10]) and costume>=4:
		draw_colored_polygon(PackedVector2Array([Vector2(-32,-22),Vector2(-27,-43),Vector2(18,-43),Vector2(32,-24)]),Color("a73535") if has_accessory(10) else Color("1d283b"))
		draw_line(Vector2(-30,-23),Vector2(44,-23),Color("263449"),8,true)

func draw_wrist_accessory(i:int)->void:
	if i==0:return
	var watch:=equipped_in(55,56)
	if watch>=0 or has_any_accessory([7,40]):
		var metal:=Color("#d7af65") if has_accessory(7) else Color("#b4c6cb")
		var leather:=watch==55
		draw_line(Vector2(-10,-13),Vector2(10,-13),Color("#5d3f30") if leather else metal.darkened(.35),7,true)
		draw_circle(Vector2(1,-13),5.8,metal,true,-1,true)
		draw_circle(Vector2(1,-13),4.4,Color("#242a30"),true,-1,true)
		draw_line(Vector2(1,-16),Vector2(1,-13),Color.IVORY,1,true)
		draw_line(Vector2(1,-13),Vector2(4,-12),Color.IVORY,1,true)
	elif has_any_accessory([9,12,38,39,63,64,66,67]):
		var id:=accessory
		for item in accessories:
			if int(item) in [9,12,38,39,63,64,66,67]:id=int(item)
		var tint:Color={9:Color.IVORY,12:Color.STEEL_BLUE,38:Color.INDIAN_RED,39:Color.SADDLE_BROWN,63:Color.SIENNA,64:Color.PERU,66:Color.MEDIUM_PURPLE,67:Color.SEA_GREEN}.get(id,Color.GRAY)
		for n in 3:draw_line(Vector2(-10,-16+n*3),Vector2(9,-16+n*3),tint.lightened(.15 if n==1 else 0),3,true)

func draw_style_costume() -> void:
	var look:Dictionary=Looks.POLICE if is_police else (Looks.character_look(hero_id,costume) if hero_id>=11 else Looks.look(hero_id,costume))
	var kind:String=look.kind
	var top:=Color(look.top)
	var pants:=Color(look.pants)
	var trim:=Color(look.trim)
	var shorts:bool=kind in ["shorts","thai","boxing","sambo"]
	var boots:bool=kind in ["boxing","savate","vest","track","police","swat","work","overalls","coat","drunk","telnyashka"]
	for i in range(2):
		if kick_clock<=0.0 or i!=kick_side:draw_costume_leg(i,look)
	draw_style_arm(0,look)
	render_far = false
	var face_dir:=facing
	if not current_move.is_empty() and current_move.get("kind","")=="spin":
		var phase:float=move_elapsed/move_duration
		
		draw_arc(to_facing(Vector2(30,30)),115,-1.7,1.2,28,Color(1,.78,.28,.35),5,true)
	begin_head_draw(face_dir)
	if head_lost: draw_set_transform(Vector2(-10000,-10000))
	draw_film_head()
	if not str(look.band).is_empty():
		draw_line(Vector2(-28,-24),Vector2(29,-24),Color(look.band),9,true)
		draw_line(Vector2(-25,-24),Vector2(-55,-5+sin(clock*5)*5),Color(look.band),7,true)
	if hero_id==5 and costume in [4,5]: draw_arc(Vector2(-1,-17),27,PI,TAU,20,Color("a65e35"),7,true)
	draw_character_hat(look)
	draw_head_accessory()
	draw_extra_head()
	if health<real_hp_max*.45: draw_circle(Vector2(20,-2),5,Color(.45,.1,.17,.45))
	draw_set_transform(Vector2.ZERO)
	begin_torso_draw()
	if kind in ["shorts","thai","boxing","capoeira","vest","gi","sambo","dobok","kungfugi","hakama"]:
		draw_texture_rect(textures.torso,Rect2(-34,-121,68,135),false,skin_tint)
	if kind not in ["shorts","thai","boxing","capoeira"]:
		
		if hero_id>=47 and costume<7:
			var garment:Texture2D=Looks.crew_texture(hero_id,costume) if costume<3 else Dress.jackets[costume-3]
			draw_texture_rect(garment,Rect2(-38,-124,77,137),false)
		elif costume>=7:
			draw_texture_rect(Dress.jackets[(costume-7)%10],Rect2(-38,-124,77,137),false,Color.WHITE if costume<17 else top.lightened(.4))
		else:draw_jacket(textures.gi if kind in ["gi","sambo","dobok","kungfugi","hakama"] else textures.jacket,top.lightened(.12))
		
		if kind in ["gi","sambo","dobok","kungfugi","hakama"]:
			draw_colored_polygon(PackedVector2Array([Vector2(-17,-123),Vector2(12,-121),Vector2(3,-76)]),Color("cb9472")*skin_tint)
			draw_line(Vector2(-19,-122),Vector2(27,-24),trim,7,true)
			draw_line(Vector2(14,-121),Vector2(-6,-77),trim,7,true)
			draw_line(Vector2(-34,-15),Vector2(32,-15),Color("22242a"),12,true)
			draw_line(Vector2(4,-15),Vector2(15,16),Color("22242a"),10,true)
			draw_line(Vector2(7,-15),Vector2(-1,13),Color("30323a"),9,true)
		elif kind=="vest" and hero_id<47:
			draw_colored_polygon(PackedVector2Array([Vector2(-16,-123),Vector2(11,-122),Vector2(20,9),Vector2(-11,9)]),Color("bc866a")*skin_tint)
			for y in 3: draw_circle(Vector2(26,-65+y*21),3,trim)
		elif costume<7 and kind not in ["tank","dragon","changshan","blazer","walker","leather"]:
			draw_line(Vector2(1,-116),Vector2(1,9),trim,3,true)
			draw_line(Vector2(-29,-95),Vector2(25,-95),trim,7,true)
	else:
		draw_hem(pants,25,36)
		draw_line(Vector2(-37,-4),Vector2(37,-4),trim,10,true)
		draw_line(Vector2(-10,6),Vector2(-15,19),trim,2,true)
		draw_line(Vector2(-10,6),Vector2(-4,19),trim,2,true)
	if kind=="tank":
		draw_line(Vector2(-11,-114),Vector2(9,-114),Color("c89472"),12,true)
		draw_line(Vector2(-23,-88),Vector2(-20,2),top.darkened(.2),2,true)
	if hero_id==45:
		for x in [-28,-23,-18,18,23,28]:draw_line(Vector2(x,-118),Vector2(x,-85),Color("e2e3df"),2,true)
	if kind=="dragon":
		for x in [-31,27]:draw_line(Vector2(x,-107),Vector2(x,10),trim,7,true)
		draw_line(Vector2(0,-113),Vector2(0,-24),trim,2,true)
	if kind=="changshan":
		draw_style_box(colored_box(top),Rect2(-12,-126,25,18))
		for y in [-100,-77,-54,-31]:
			draw_line(Vector2(13,y),Vector2(28,y),trim,3,true)
			draw_circle(Vector2(28,y),3,trim)
	if kind=="blazer":
		draw_colored_polygon(PackedVector2Array([Vector2(-13,-120),Vector2(11,-118),Vector2(18,9),Vector2(-13,9)]),trim)
		draw_colored_polygon(PackedVector2Array([Vector2(-30,-109),Vector2(-13,-122),Vector2(6,-64),Vector2(-8,-49)]),top.lightened(.15))
		draw_colored_polygon(PackedVector2Array([Vector2(15,-121),Vector2(33,-102),Vector2(8,-47),Vector2(1,-66)]),top.lightened(.10))
		for y in [-35,-9]:draw_circle(Vector2(21,y),3,trim)
	if kind=="walker":
		for x in [-22,15]:draw_style_box(colored_box(top.darkened(.13)),Rect2(x,-84,20,21))
		draw_line(Vector2(-36,-3),Vector2(33,-3),Color("413931"),8,true)
		draw_style_box(colored_box(Color("bcaa72")),Rect2(-4,-10,14,15))
	if kind=="leather":
		draw_line(Vector2(-18,-119),Vector2(-5,-43),Color("74786f"),6,true)
		draw_line(Vector2(19,-117),Vector2(6,-43),Color("74786f"),6,true)
	if kind=="hakama":
		draw_hem(pants,96,44)
		for x in [-26,-9,9,25]:draw_line(Vector2(x,-1),Vector2(x*1.4,86),pants.lightened(.15),2,true)
	if is_police or kind=="police":
		draw_line(Vector2(-35,-104),Vector2(-20,-107),Color("b53736"),7,true)
		draw_line(Vector2(22,-107),Vector2(37,-101),Color("b53736"),7,true)
		draw_colored_polygon(PackedVector2Array([Vector2(-4,-109),Vector2(5,-109),Vector2(10,-61),Vector2(2,-52),Vector2(-4,-62)]),Color("162632"))
		draw_colored_polygon(PackedVector2Array([Vector2(20,-81),Vector2(31,-81),Vector2(31,-67),Vector2(25,-61),Vector2(20,-67)]),Color("d5b66c"))
	if kind=="work":
		for x in [-23,34]:draw_line(Vector2(x,-100),Vector2(x,7),Color("d3d7cd"),9,true)
		draw_line(Vector2(-34,-35),Vector2(33,-35),Color("e4e6da"),9,true)
	if kind=="overalls":
		draw_style_box(colored_box(top.darkened(.18)),Rect2(-19,-78,43,67))
		for x in [-20,20]:draw_line(Vector2(x,-111),Vector2(x,-54),trim,6,true)
	if kind=="coat":
		draw_hem(top,68,42)
		for y in [-65,-35,-5,26]:draw_circle(Vector2(13,y),3,trim)
	if kind=="telnyashka":
		for y in range(-99,4,13):draw_line(Vector2(-31,y),Vector2(30,y),Color("31527b"),6,true)
		for hole in [Vector2(-13,-58),Vector2(20,-25)]:draw_circle(hole,6,Color("c28c70"))
	if kind=="drunk":
		for patch in [Vector2(-24,-34),Vector2(20,-72),Vector2(8,-10)]:draw_circle(patch,8,top.darkened(.25))
		draw_line(Vector2(-16,-117),Vector2(-6,-34),Color("b1a998"),5,true)
	if kind=="swat":
		draw_style_box(colored_box(Color("18232b")),Rect2(-33,-104,63,85))
		for y in [-85,-62,-39]:draw_line(Vector2(-27,y),Vector2(25,y),Color("43505b"),5,true)
	draw_film_torso()
	draw_extra_torso()
	if has_any_accessory([2,11]):
		draw_arc(Vector2(0,-104),22,.15,PI-.15,20,Color("bfc7cf") if has_accessory(11) else Color("e4be62"),3,true)
		draw_circle(Vector2(0,-81),4,Color("e4be62"))
	if has_any_accessory([3,8]):
		draw_line(Vector2(-25,-105),Vector2(25,-12),Color("20242c"),6,true)
		draw_style_box(bag_style(),Rect2(8,-28,48 if has_accessory(8) else 38,34 if has_accessory(8) else 29))
	draw_set_transform(Vector2.ZERO)
	if kick_clock>0.0:
		var i:int=kick_side
		draw_costume_leg(i,look)
	draw_style_arm(1,look)
	draw_cuffs()

func has_accessory(value:int) -> bool:
	return value in accessories or accessory==value
func has_any_accessory(values:Array) -> bool:
	return values.any(func(value):return has_accessory(int(value)))

func draw_cuffs() -> void:
	if not cuffed:return
	var p:=to_facing(arm_points(0)[2])
	var q:=to_facing(arm_points(1)[2])
	for wrist in [p,q]:
		draw_arc(wrist,10,0,TAU,20,Color("172028"),6,true)
		draw_arc(wrist,10,0,TAU,20,Color("a6b7bc"),3,true)
	draw_line(p,q,Color("a6b7bc"),4,true)
	draw_circle(p.lerp(q,.5),4,Color("e1e6df"))

func draw_character_hat(look:Dictionary) -> void:
	var hat:String=look.get("hat","")
	if hat in ["helmet","whitehelmet"]:
		var color:=Color("deb733") if hat=="helmet" else Color("d9ddd8")
		draw_colored_polygon(PackedVector2Array([Vector2(-31,-21),Vector2(-28,-40),Vector2(-18,-53),Vector2(0,-57),Vector2(18,-53),Vector2(28,-40),Vector2(31,-21)]),color)
		draw_arc(Vector2(-1,-22),30,PI,TAU,24,color,22,true)
		draw_line(Vector2(-32,-20),Vector2(40,-20),color,9,true)
		draw_line(Vector2(-2,-49),Vector2(-2,-27),color.lightened(.2),5,true)
	if hat in ["police","uscap"]:
		draw_colored_polygon(PackedVector2Array([Vector2(-33,-25),Vector2(-35,-47),Vector2(24,-50),Vector2(33,-24)]),Color(look.top))
		draw_line(Vector2(-31,-25),Vector2(32,-25),Color(look.trim),8,true)
		draw_line(Vector2(-22,-20),Vector2(47,-20),Color("142331"),7,true)
		draw_circle(Vector2(9,-35),6,Color("d1b564"))
	if hat=="swat":
		draw_arc(Vector2(0,-18),29,PI,TAU,24,Color("24313c"),22,true)
		draw_line(Vector2(-28,-20),Vector2(36,-20),Color("53626a"),8,true)
		draw_style_box(colored_box(Color("26313b")),Rect2(-5,3,36,18))
	if hat in ["knit","furcap","beret"]:
		var color:=Color("3d403b") if hat=="knit" else (Color("292825") if hat=="furcap" else Color("3b78b2"))
		draw_arc(Vector2(-1,-17),28,PI,TAU,24,color,22,true)
		draw_line(Vector2(-29,-19),Vector2(30,-19),color.lightened(.12),11,true)
		if hat=="beret":draw_circle(Vector2(15,-32),5,Color("d7c36e"))
		if hat=="furcap":
			draw_style_box(colored_box(color,8),Rect2(-32,-50,64,33))
			for x in range(-25,25,8):draw_line(Vector2(x,-43),Vector2(x+3,-23),Color("45423a"),3,true)

# Cosmetic overlays follow the same rigid bones as the original body.
func equipped_in(first:int,last:int) -> int:
	for id in range(first,last+1):
		if has_accessory(id):return id
	return -1

func draw_extra_head() -> void:
	if has_any_accessory([59,60]):
		var rim:=Color("#ab7955") if has_accessory(60) else Color("#42464c")
		draw_line(Vector2(-19,-9),Vector2(8,-9),rim,3,true)
		for x in [11,25]:
			draw_circle(Vector2(x,-8),8,rim,true,-1,true)
			draw_circle(Vector2(x,-8),6.4,Color("#28343a"),true,-1,true)
	if has_any_accessory([61,62]):
		var cap:=Color("#753951") if has_accessory(61) else Color("#4b627e")
		draw_arc(Vector2(-1,-22),23,PI,TAU,24,cap,16,true)
		draw_line(Vector2(-23,-25),Vector2(37,-21),cap.lightened(.12),6,true)
	if hero_id==42 and costume in [5,6]:
		var prop:Texture2D=preload("res://assets/district/helmet.png") if costume==5 else preload("res://assets/district/wolf.png")
		draw_texture_rect(prop,Rect2(-36,-51,77,58 if costume==5 else 85),false)
	if has_accessory(50):draw_arc(Vector2(-11,2),5,0,TAU,12,Color("#dfbe61"),2,true)
	if hero_id==45:
		draw_circle(Vector2(-13,0),4,Color("#282b2e"))
		draw_arc(Vector2(-16,9),7,-PI/2,PI/2,12,Color("#777b78"),2,true)
	var hat:=equipped_in(13,17)
	if hat==13:
		draw_line(Vector2(-28,-24),Vector2(29,-24),Color("e9e3cf"),10,true)
		draw_circle(Vector2(8,-24),5,Color("be3637"))
		draw_line(Vector2(-28,-23),Vector2(-51,-6),Color("e9e3cf"),7,true)
	elif hat==14:
		draw_style_box(colored_box(Color("354c49"),14),Rect2(-35,-48,66,27))
		draw_line(Vector2(-27,-22),Vector2(28,-22),Color("192b2c"),7,true)
		draw_circle(Vector2(12,-35),5,Color("c9ad61"))
	elif hat==15:
		draw_line(Vector2(-28,-24),Vector2(31,-24),Color("246c88"),10,true)
		draw_line(Vector2(14,-22),Vector2(47,-22),Color("1a4c64"),8,true)
	elif hat==16:
		draw_style_box(colored_box(Color("514942"),11),Rect2(-33,-49,66,35))
		draw_style_box(colored_box(Color("978a72"),8),Rect2(-38,-29,20,49))
		draw_style_box(colored_box(Color("978a72"),8),Rect2(22,-29,17,42))
		draw_line(Vector2(-23,-36),Vector2(24,-36),Color("b5a78e"),14,true)
	elif hat==17:
		draw_arc(Vector2(0,-21),29,PI,TAU,24,Color("b5c5cd"),23,true)
		draw_line(Vector2(-33,-20),Vector2(40,-20),Color("70858e"),8,true)
		draw_line(Vector2(0,-44),Vector2(0,-24),Color("e4e8dc"),4,true)
	if has_any_accessory([43,44]):
		var rim:=Color("dfbf68") if has_accessory(44) else Color("5e929d")
		draw_style_box(colored_box(rim,5),Rect2(-5,-17,38,18))
		draw_style_box(colored_box(Color("152c37"),3),Rect2(-2,-14,15,11))
		draw_style_box(colored_box(Color("152c37"),3),Rect2(17,-14,13,11))
		draw_line(Vector2(-25,-13),Vector2(-4,-11),rim,3,true)

func draw_extra_torso() -> void:
	if has_any_accessory([53,54]):
		var hue:=Color("#cba25c") if has_accessory(53) else Color("#bfcbd1")
		for i in 19:
			var a:=.15+i*.155
			draw_arc(Vector2(cos(a)*24,-108+sin(a)*34),2.7,0,TAU,8,hue,1.8,true)
	if has_accessory(65):
		draw_line(Vector2(-32,-1),Vector2(33,0),Color("#473426"),7,true)
		draw_arc(Vector2(5,-1),6,0,TAU,18,Color("#d8be87"),2.5,true)
	if has_accessory(45):
		draw_texture_rect(textures.jacket,Rect2(-36,-126,74,144),false,Color("#922449"))
	if has_any_accessory([47,48]) or hero_id==46:
		var gold:=has_accessory(47) or hero_id==46
		for i in 14:
			var a:=.23+i*.2
			draw_arc(Vector2(cos(a)*24,-109+sin(a)*29),3,0,TAU,8,Color("#dbb65b") if gold else Color("#bfccd2"),1.8,true)
	var vest:=equipped_in(18,22)
	if vest>=18:
		var color:Color=[Color("2b2629"),Color("426780"),Color("e49c35"),Color("763a43"),Color("e7e3ce")][vest-18]
		if vest==22:
			draw_style_box(colored_box(color,8),Rect2(-37,-114,74,117))
			for row in 10:draw_line(Vector2(-36,-103+row*10),Vector2(36,-103+row*10),Color("294b68"),4,true)
		else:
			for side in [-1,1]:
				var x:float=-39 if side==-1 else 8
				draw_style_box(colored_box(color,7),Rect2(x,-113,31,116))
				draw_line(Vector2(x+4,-106),Vector2(x+4,-6),color.lightened(.25),2,true)
				draw_style_box(colored_box(color.darkened(.22),3),Rect2(x+4,-51,23,23))
				draw_line(Vector2(x+4,-48),Vector2(x+27,-48),Color("b9a87b"),2,true)
			if vest==20:
				for y in [-84,-34]:draw_line(Vector2(-38,y),Vector2(38,y),Color("dedfc7"),9,true)
			elif vest==21:
				for y in [-88,-63,-38]:draw_line(Vector2(-37,y),Vector2(36,y),color.darkened(.3),3,true)
			elif vest==19:
				draw_circle(Vector2(23,-78),6,Color("d9ba67"))
	if has_accessory(23):
		draw_style_box(colored_box(Color("a24b3a"),4),Rect2(-30,-122,59,19))
		draw_style_box(colored_box(Color("a24b3a"),4),Rect2(14,-110,20,66))
		for y in range(-109,-43,12):draw_line(Vector2(14,y),Vector2(34,y),Color("d2b17b"),3,true)
	if has_any_accessory([24,25]):
		draw_arc(Vector2(0,-108),25,.15,PI-.15,24,Color("c8b372"),2,true)
		if has_accessory(24):
			draw_line(Vector2(0,-85),Vector2(0,-61),Color("e0c175"),6,true)
			draw_line(Vector2(-8,-78),Vector2(8,-78),Color("e0c175"),5,true)
		else:
			draw_style_box(colored_box(Color("b4bfc3"),4),Rect2(-7,-84,15,23))
			draw_line(Vector2(-3,-78),Vector2(4,-78),Color("4a646b"),2,true)
	if has_any_accessory([41,42]):
		var color:=Color("202c37") if has_accessory(41) else Color("72503b")
		draw_line(Vector2(-28,-112),Vector2(29,-25),color.lightened(.25),9,true)
		if has_accessory(41):
			draw_style_box(colored_box(color,9),Rect2(-47,-101,26,82))
			draw_style_box(colored_box(color.lightened(.12),4),Rect2(-48,-61,28,30))
		else:
			draw_style_box(colored_box(color,5),Rect2(10,-34,48,43))
			draw_line(Vector2(13,-17),Vector2(54,-17),Color("bd9869"),3,true)
	var belt:=equipped_in(26,30)
	if belt>=26:
		var color:=Color("ae3335") if belt==26 else (Color("ba955f") if belt==30 else Color("222d32"))
		draw_style_box(colored_box(color,3),Rect2(-43,-4,86,14))
		draw_style_box(colored_box(Color("c4a45e"),2),Rect2(-6,-6,17,18))
		if belt==28:
			draw_style_box(colored_box(Color("3a4c5b"),6),Rect2(-13,5,49,26))
			draw_line(Vector2(-7,13),Vector2(29,13),Color("bca374"),2,true)
		elif belt==29:
			draw_line(Vector2(2,3),Vector2(-6,40),Color("172126"),9,true)
			draw_line(Vector2(4,3),Vector2(22,32),Color("172126"),9,true)
		elif belt==30:
			for x in [-37,17]:
				draw_style_box(colored_box(Color("8c6b44"),4),Rect2(x,7,25,31))
				draw_circle(Vector2(x+12,14),2,Color("d3bc81"))

func draw_extra_legs(p0:Vector2,p1:Vector2,p2:Vector2) -> void:
	if has_accessory(46):
		cloth_segment(p0,p1,39,Color("#30313a"))
		cloth_segment(p1,p2,31,Color("#30313a"),Color.TRANSPARENT,"cuff")
	var knee:=equipped_in(31,32)
	if knee==31:
		draw_circle(p1,19,Color("1b2b36"))
		draw_circle(p1,13,Color("506474"))
		draw_line(p1+Vector2(-9,-5),p1+Vector2(9,-5),Color("9cabad"),3,true)
	var shin:=equipped_in(33,36)
	if knee==32 or shin>=33:
		var angle:float=(p2-p1).angle()-PI/2
		draw_set_transform(p1,angle)
		var length_:float=p1.distance_to(p2)
		var color:Color=Color("7d3035") if knee==32 else ([Color("e9e4d5"),Color("a93639"),Color("c4bda4"),Color("293d53")][shin-33])
		var y:float=10 if knee==32 else (length_*.28 if shin!=36 else length_*.75)
		var height:float=length_*.70 if knee==32 else (length_*.65 if shin!=36 else 15)
		draw_style_box(colored_box(color,6),Rect2(-17,y,34,height))
		if knee==32:draw_line(Vector2(0,y+5),Vector2(0,y+height-5),color.lightened(.25),5,true)
		else:
			for line_ in 3:draw_line(Vector2(-15,y+4+line_*7),Vector2(15,y+4+line_*7),color.darkened(.25),2,true)
		draw_set_transform(Vector2.ZERO)

func draw_extra_wrist(i:int)->void:
	if has_accessory(37):draw_texture_rect(textures.fist,Rect2(-15,-8,34,36),false,Color("#353239"))
	if has_any_accessory([49,57,58]) or hero_id==46:
		draw_arc(Vector2(3,12),4,0,TAU,10,Color("#e8c46b"),2,true)
		draw_circle(Vector2(5,12),2,Color("#19171e") if has_accessory(57) else Color("#dca46b"))
	var item:=equipped_in(68,113)
	if item<0 or item==77:return
	if current_move.get("kind","") in ["slash","silver","pistol","service","knife","star","energy","soulfire"]:return
	if i==0 and item not in [68,79,80,81,83,89,95,107,108,110]:return
	if item==68 or item>=78:
		draw_arsenal(item)
		return
	var rect:Rect2=[Rect2(-14,2,92,26),Rect2(-25,-67,48,82),Rect2(-18,-17,40,50),Rect2(-36,-42,74,79),Rect2(-14,-58,29,68),Rect2(-15,0,64,30),Rect2(-16,-44,33,49),Rect2(-7,3,99,16),Rect2(-19,-14,42,50)][item-68]
	draw_texture_rect(Dress.props[item-68],rect,false)

# Local hand coordinates: +Y follows the forearm and knuckles. The grip
# is centred at (0,10), inside the same fist used by the base animation.
func arsenal_stroke(a:Vector2,b:Vector2,width_:float,tint:Color)->void:
	draw_line(a,b,Color("202830"),width_+3,true)
	draw_line(a,b,tint,width_,true)
	var normal:Vector2=(b-a).normalized().orthogonal()*width_*.24
	draw_line(a+normal,b+normal,tint.lightened(.42),maxf(1,width_*.18),true)

func arsenal_poly(points:Array,tint:Color)->void:
	var p:=PackedVector2Array(points)
	draw_colored_polygon(p,tint)
	p.append(p[0])
	draw_polyline(p,Color("263039"),2,true)

func arsenal_grip(length_:float=20.0)->void:
	arsenal_stroke(Vector2(-length_,10),Vector2(-12,10),8,Color("594537"))
	arsenal_stroke(Vector2(12,10),Vector2(19,10),8,Color("594537"))
	draw_line(Vector2(19,0),Vector2(19,20),Color("b29a67"),4,true)

func draw_arsenal(id:int)->void:
	var steel:=Color("b7c8d2")
	var tint:Color={80:Color("e3d8b7"),81:Color("78e5f6"),86:Color("9de5f5"),87:Color("f49a4e"),88:Color("a7f9fd"),89:Color("d4a2fa"),107:Color("a2e8fa"),108:Color("8bbaff"),109:Color("91a5b6"),106:Color("9a3348"),111:Color("83e0fa")}.get(id,steel)
	if id in [68,79,80,81]:
		var length_:float=75.0 if id==68 else 111.0
		for x in [-10.0,0.0,10.0]:
			arsenal_poly([Vector2(x-3,13),Vector2(x+4,13),Vector2(x+4,length_-12),Vector2(x-1,length_),Vector2(x-3,length_-18)],tint)
			draw_line(Vector2(x,21),Vector2(x,length_-14),tint.lightened(.45),1.5,true)
		return
	if id==78:
		arsenal_poly([Vector2(-13,-41),Vector2(12,-41),Vector2(15,14),Vector2(9,53),Vector2(0,113),Vector2(-10,62),Vector2(-16,17)],steel)
		arsenal_poly([Vector2(-8,-37),Vector2(0,-42),Vector2(8,16),Vector2(0,105),Vector2(-3,26)],Color("e2ecf1"))
		draw_line(Vector2(-8,-33),Vector2(-8,41),Color("627d8d"),3,true)
		return
	if id in [82,83,84,85,86,87,88,89,94,95,104]:
		arsenal_grip()
		var length_:float=58.0 if id in [94,95] else (92.0 if id==104 else 126.0)
		if id in [88,89]:
			draw_line(Vector2(20,10),Vector2(length_,10),Color(tint,.26),16,true)
			draw_line(Vector2(20,10),Vector2(length_,10),tint,8,true)
			draw_line(Vector2(20,10),Vector2(length_,10),Color.WHITE,3,true)
		else:
			var width_:float=13.0 if id in [84,85,86,87,104] else 7.0
			arsenal_poly([Vector2(20,10-width_),Vector2(length_-14,10-width_),Vector2(length_,8-width_),Vector2(length_-8,10+width_),Vector2(20,10+width_)],tint)
			draw_line(Vector2(24,10),Vector2(length_-11,10),tint.lightened(.42),2,true)
		return
	if id in [90,91,92,93,96,97,98,99,100,101,102,103]:
		var shaft:Color=steel if id in [99,100,102] else Color("8c6c46")
		arsenal_stroke(Vector2(-72 if id==97 else -28,10),Vector2(-12,10),9,shaft)
		arsenal_stroke(Vector2(12,10),Vector2(85 if id!=97 else 112,10),9,shaft)
		match id:
			90,91:
				arsenal_poly([Vector2(64,-9),Vector2(106,-35),Vector2(121,-17),Vector2(120,33),Vector2(101,47),Vector2(64,23)],steel)
				draw_line(Vector2(116,-15),Vector2(115,33),Color("eef4f5"),3,true)
			92:
				draw_style_box(colored_box(Color("687a83"),5),Rect2(62,-24,49,67))
				draw_line(Vector2(69,-18),Vector2(104,-18),steel,3,true)
			93:
				draw_circle(Vector2(91,10),25,Color("29343c"),true,-1,true)
				draw_circle(Vector2(91,10),21,steel,true,-1,true)
				for n in 8:
					var p:=Vector2.from_angle(n*TAU/8.0)
					arsenal_poly([Vector2(91,10)+p*15+p.orthogonal()*6,Vector2(91,10)+p*33,Vector2(91,10)+p*15-p.orthogonal()*6],steel)
			96:
				for n in 4:draw_arc(Vector2(85+n*5,10+n*4),5,0,TAU,12,steel,2,true)
				arsenal_stroke(Vector2(102,25),Vector2(73,76),10,shaft)
			98:
				arsenal_stroke(Vector2(18,10),Vector2(105,10),5,steel)
				for y in [-1,21]:
					arsenal_stroke(Vector2(31,10),Vector2(43,y),4,steel)
					arsenal_stroke(Vector2(43,y),Vector2(61,y),4,steel)
			99:arsenal_stroke(Vector2(24,10),Vector2(24,-25),8,steel)
			100:draw_arc(Vector2(85,10),6,-PI/2,PI/2,12,steel,5,true)
			101:arsenal_stroke(Vector2(52,10),Vector2(106,10),17,Color("b78a55"))
			102:draw_arc(Vector2(85,-2),12,0,PI/2,12,steel,8,true)
			103:
				arsenal_poly([Vector2(72,6),Vector2(85,-35),Vector2(58,-53),Vector2(20,-46),Vector2(54,-34),Vector2(66,6)],steel)
		return
	if id in [105,111]:
		var shield_color:Color=Color("52677b") if id==105 else tint
		if id==105:
			arsenal_poly([Vector2(-30,-35),Vector2(35,-35),Vector2(32,22),Vector2(0,59),Vector2(-30,22)],shield_color)
			draw_line(Vector2(0,-29),Vector2(0,45),steel,5,true)
		else:
			draw_circle(Vector2(0,3),38,Color(tint,.19),true,-1,true)
			draw_arc(Vector2(0,3),38,0,TAU,48,tint,4,true)
			draw_arc(Vector2(0,3),24,0,TAU,40,tint,2,true)
		return
	if id in [112,113]:
		draw_texture_rect(preload("res://assets/district/gun.png"),Rect2(3,-10,58,28),false,tint)
		if id==113:draw_line(Vector2(22,-2),Vector2(57,-2),Color("63e7ff"),3,true)
		return
	# Fitted gauntlets and bracers, with rounded ends instead of box gloves.
	var shade:Color=tint.darkened(.28)
	arsenal_stroke(Vector2(0,-28),Vector2(0,12),24,shade)
	for y in [-23,-12,-1,10]:
		draw_arc(Vector2(0,y),12,PI,TAU,16,tint,3,true)
	if id==110:
		for x in [-9,-3,3,9]:draw_arc(Vector2(x,17),4,0,TAU,12,Color("c4ab70"),2,true)
	elif id==106:
		for x in [-8,0,8]:arsenal_poly([Vector2(x-3,13),Vector2(x+3,13),Vector2(x,37)],Color("c24a5c"))
	elif id==107:
		for x in [-7,7]:arsenal_poly([Vector2(x-4,10),Vector2(x+5,10),Vector2(x+3,34)],tint)
	elif id==108:
		draw_polyline(PackedVector2Array([Vector2(-13,-20),Vector2(9,-10),Vector2(-6,0),Vector2(13,19)]),tint,3,true)


func draw_jacket(tex:Texture2D,tint:Color)->void:
	var uv:=PackedVector2Array([Vector2(.05,0),Vector2(.95,0),Vector2(1,.65),Vector2(.98,.82),Vector2(.95,.93),Vector2(.86,.96),Vector2(.65,.98),Vector2(.43,.975),Vector2(.21,.97),Vector2(.08,.945),Vector2(.03,.90),Vector2(0,.64)])
	var points:=PackedVector2Array()
	for v in uv:points.append(Vector2(-36,-125)+v*Vector2(74,141))
	draw_polygon(points,PackedColorArray([tint]),uv,tex)

func draw_hem(tint:Color,length:float,width:float)->void:
	var uv:=PackedVector2Array([Vector2(.10,0),Vector2(.89,0),Vector2(.94,.28),Vector2(1,.86),Vector2(.96,.92),Vector2(.77,.99),Vector2(.56,.96),Vector2(.49,.90),Vector2(.41,.98),Vector2(.22,1),Vector2(.06,.94),Vector2(0,.86),Vector2(.06,.30)])
	var points:=PackedVector2Array()
	for v in uv:points.append(Vector2((v.x-.5)*width*2,-9+v.y*length))
	draw_polygon(points,PackedColorArray([tint.lightened(.18)]),uv,textures.pant)

func film_look() -> Dictionary:
	if hero_id>=11:return Looks.character_look(hero_id,costume)
	if costume>=4:return Looks.look(hero_id,costume)
	return {}

func draw_film_head() -> void:
	if hero_id>=47:
		var tex:Texture2D=preload("res://assets/crew19/human.webp") if hero_id==47 and costume!=0 else textures.head
		draw_texture_rect(tex,Rect2(-27,-43,59,74),false)
		return
	var look:=film_look()
	if int(look.get("robot",-1))==2:
		draw_texture_rect(preload("res://assets/art/metalhead10.svg"),Rect2(-31,-42,69,86),false)
		return
	var covered:bool=not look.get("kind","") in ["shorts","thai","boxing","capoeira"] and not (hero_id==2 and costume==0)
	if covered:
		# Retain the chin and central neck. The two lower corners of the
		# photographic cutout are bare shoulder and must stay under the jacket.
		var uv=PackedVector2Array([Vector2(0,0),Vector2(1,0),Vector2(1,.68),Vector2(.83,.74),Vector2(.69,.77),Vector2(.62,.81),Vector2(.60,.89),Vector2(.57,.94),Vector2(.44,.94),Vector2(.40,.90),Vector2(.38,.81),Vector2(.30,.76),Vector2(.15,.72),Vector2(0,.68)])
		var polygon=PackedVector2Array()
		for point in uv:polygon.append(Vector2(-31,-42)+point*Vector2(69,86))
		draw_polygon(polygon,PackedColorArray([skin_tint]),uv,textures.head)
	else:draw_texture_rect(textures.head,Rect2(-31,-42,69,86),false,skin_tint)
	if look.get("longhair",false):
		draw_colored_polygon(PackedVector2Array([Vector2(-26,-28),Vector2(-20,-39),Vector2(-16,-8),Vector2(-19,47),Vector2(-31,35)]),Color("222b2d"))
	if look.get("shades",false):
		draw_style_box(colored_box(Color("101d23"),3),Rect2(2,-10,31,12))
		draw_line(Vector2(5,-8),Vector2(14,-6),Color("698088"),2,true)
		draw_line(Vector2(-19,-9),Vector2(3,-5),Color("15272d"),3,true)
	if int(look.get("robot",-1))==1:
		draw_colored_polygon(PackedVector2Array([Vector2(9,-34),Vector2(28,-27),Vector2(27,-10),Vector2(37,4),Vector2(25,14),Vector2(28,29),Vector2(13,32),Vector2(6,16),Vector2(12,0)]),Color("9aafb0"))
		draw_polyline(PackedVector2Array([Vector2(9,-33),Vector2(11,-12),Vector2(7,3),Vector2(12,17),Vector2(13,31)]),Color("533b35"),4,true)
		draw_style_box(colored_box(Color("293e45")),Rect2(14,-8,15,12))
		draw_circle(Vector2(22,-2),5,Color("dc3c37"))
		draw_circle(Vector2(22,-2),2,Color("ffe6b1"))
		draw_line(Vector2(16,20),Vector2(26,19),Color("344f58"),4,true)
		draw_line(Vector2(14,-24),Vector2(24,-21),Color("d9dfce"),2,true)
		draw_circle(Vector2(2,-1),3,Color("ede4d0"))
		draw_circle(Vector2(3,-1),1.5,Color("283a3e"))

func draw_film_torso() -> void:
	var look:=film_look()
	if look.is_empty():return
	var kind:String=look.kind
	if look.get("tie",false):
		draw_colored_polygon(PackedVector2Array([Vector2(-2,-112),Vector2(5,-112),Vector2(12,-58),Vector2(5,-48),Vector2(0,-58)]),Color("782f32") if hero_id==19 else Color("263b42"))
	if look.get("pinstripe",false):
		for x in [-30,-20,20,30]:draw_line(Vector2(x,-105),Vector2(x,0),Color("78828a"),1,true)
	if look.get("prison",false):
		draw_rect(Rect2(12,-91,25,17),Color("e0dbc5"))
		for x in [17,22,27,32]:draw_line(Vector2(x,-87),Vector2(x,-78),Color("485b58"),2,true)
	if look.get("sash",false) or look.get("capoeira",false):
		var color:=Color("b54a39") if look.get("sash",false) else Color("419968")
		draw_line(Vector2(-37,-8),Vector2(36,-8),color,7,true)
		draw_line(Vector2(15,-7),Vector2(26,36),color,5,true)
		draw_line(Vector2(18,-7),Vector2(5,26),Color("d5bc68"),4,true)
	if look.has("tattoo"):
		var ink:=Color("39433c")
		match str(look.tattoo):
			"grigor":
				draw_arc(Vector2(0,-72),22,0,TAU,20,ink,3,true)
				for side in [-1,1]:
					draw_circle(Vector2(side*10,-79),4,ink)
					draw_line(Vector2(side*7,-95),Vector2(side*14,-106),ink,4,true)
				draw_colored_polygon(PackedVector2Array([Vector2(-15,-63),Vector2(0,-51),Vector2(15,-63),Vector2(0,-69)]),ink)
				draw_arc(Vector2(0,-29),13,0,TAU,12,ink,2,true)
			"boyka":
				draw_line(Vector2(0,-106),Vector2(0,-54),ink,5,true)
				draw_line(Vector2(-20,-91),Vector2(20,-91),ink,5,true)
				for x in [-25,25]:
					draw_arc(Vector2(x,-72),11,.2,PI*1.8,12,ink,3,true)
					draw_line(Vector2(x,-57),Vector2(x*.6,-41),ink,3,true)
			"trejo":
				draw_circle(Vector2(0,-92),6,ink)
				draw_colored_polygon(PackedVector2Array([Vector2(-3,-85),Vector2(4,-85),Vector2(13,-58),Vector2(-12,-58)]),ink)
				for angle in range(8):
					var vector:=Vector2.from_angle(angle*TAU/8)
					draw_line(Vector2(0,-76)+vector*20,Vector2(0,-76)+vector*28,ink,2,true)
				for x in [-24,22]:
					draw_arc(Vector2(x,-39),9,0,PI*1.7,13,ink,2,true)
			"silver":
				draw_colored_polygon(PackedVector2Array([Vector2(-18,-99),Vector2(-8,-77),Vector2(-28,-77)]),Color("ae3e37"))
	if kind=="endo":
		draw_style_box(colored_box(Color("304b54"),10),Rect2(-33,-113,67,115))
		for y in [-95,-77,-59,-41]:
			for side in [-1,1]:
				draw_line(Vector2(side*5,y),Vector2(side*28,y+7),Color("b7cac5"),6,true)
		draw_line(Vector2(0,-111),Vector2(0,1),Color("95b2b5"),12,true)
		for y in [-100,-82,-64,-46,-28,-10]:draw_circle(Vector2(0,y),5,Color("d5ded0"))
		draw_circle(Vector2(0,-109),12,Color("b9c9c4"))
		draw_line(Vector2(-30,-110),Vector2(30,-110),Color("d5ded0"),6,true)
		draw_style_box(colored_box(Color("8aa5aa")),Rect2(-34,-3,69,27))
		for x in [-22,22]:draw_circle(Vector2(x,11),10,Color("344e56"));draw_circle(Vector2(x,11),4,Color("ccd8d0"))
	elif int(look.get("robot",-1))==1:
		draw_colored_polygon(PackedVector2Array([Vector2(6,-101),Vector2(29,-95),Vector2(19,-82),Vector2(31,-69),Vector2(15,-57),Vector2(4,-76)]),Color("324b52"))
		for y in [-91,-80,-69]:draw_line(Vector2(10,y),Vector2(24,y+4),Color("bdc9bd"),5,true)
		if health<real_hp_max*.6:
			draw_style_box(colored_box(Color("94aeb2")),Rect2(-29,-42,20,28))
			for y in [-35,-25]:draw_line(Vector2(-25,y),Vector2(-12,y),Color("324c55"),3,true)

func draw_mech_segment(start:Vector2,end:Vector2,width:float) -> void:
	draw_line(start,end,Color("273d45"),width+4,true)
	draw_line(start,end,Color("9bb3b5"),width,true)
	var normal:Vector2=(end-start).normalized().orthogonal()*width*.23
	draw_line(start+normal,end+normal,Color("d1dacf"),width*.17,true)
	draw_line(start-normal,end-normal,Color("405c66"),width*.2,true)
	for point in [start,end]:
		draw_circle(point,width*.46,Color("314d57"))
		draw_circle(point,width*.28,Color("bacac5"))
		draw_circle(point,width*.12,Color("4a6267"))

func draw_arm_ink(start:Vector2,end:Vector2,pattern:String) -> void:
	var direction:Vector2=(end-start).normalized()
	var normal:Vector2=direction.orthogonal()
	var color:=Color("3b473d")
	for n in 4:
		var point:Vector2=start.lerp(end,.23+n*.15)
		draw_line(point-normal*(9 if n%2==0 else 6),point+normal*9+direction*6,color,3,true)
		if pattern in ["boyka","grigor"]:draw_line(point-normal*7,point+direction*10,color,2,true)

func draw_classic_leg(i:int,dressed:bool) -> void:
	render_far = i == 0
	var pts := leg_points(i)
	var p0 := to_facing(pts[0])
	var p1 := to_facing(pts[1])
	var p2 := to_facing(pts[2])
	bone(textures.pant if dressed else textures.thigh,p0,p1,38,LEG_A,accent.lightened(.13) if dressed else skin_tint)
	bone(textures.cuff if dressed else textures.shin,p1,p2,30,LEG_B,accent.lightened(.13) if dressed else skin_tint)
	
	draw_set_transform(p2,foot_angle(i, pts),Vector2(facing,1))
	draw_texture_rect(textures.shoe,Rect2(-15,-6,52,26),false,depth_tint(Color.WHITE))
	draw_set_transform(Vector2.ZERO)
	draw_extra_legs(p0,p1,p2)

func draw_costume_leg(i:int,look:Dictionary) -> void:
	var kind:String=look.kind
	var pants:=Color(look.pants)
	var trim:=Color(look.trim)
	var shorts:bool=kind in ["shorts","thai","boxing","sambo"]
	var boots:bool=kind in ["boxing","savate","vest","track","police","swat","work","overalls","coat","drunk","telnyashka"]
	render_far = i == 0
	var pts:=leg_points(i)
	var p0:=to_facing(pts[0])
	var p1:=to_facing(pts[1])
	var p2:=to_facing(pts[2])
	if shorts:
		bone(textures.thigh,p0,p1,38,LEG_A,skin_tint)
		joint_cap(p1,13,Color("cd936f")*skin_tint)
		bone(textures.shin,p1,p2,30,LEG_B,skin_tint)
		cloth_segment(p0,p0.lerp(p1,.55 if kind!="shorts" else .72),43,pants,trim)
	else:
		cloth_segment(p0,p1,40,pants,trim)
		
		cloth_segment(p1,p2,33,pants,trim,"cuff")
	if hero_id==45:
		var side:Vector2=(p1-p0).normalized().orthogonal()
		var shin_side:Vector2=(p2-p1).normalized().orthogonal()
		for stripe in [-10.0,-5.0,0.0]:
			draw_line(p0+side*stripe,p1+side*stripe,Color("e2e3df"),2,true)
			draw_line(p1+shin_side*stripe,p2+shin_side*stripe,Color("e2e3df"),2,true)
	if kind=="endo" or (hero_id==47 and costume==0):
		draw_mech_segment(p0,p1,28)
		draw_mech_segment(p1,p2,23)
	if look.get("capoeira",false):
		draw_line(p0.lerp(p1,.1)+Vector2(12,0),p1+Vector2(12,0),Color("4b9c66"),4,true)
	if look.get("prison",false):
		draw_line(p0,p1,Color("c4c7b2"),4,true)
	draw_set_transform(p2,foot_angle(i, pts),Vector2(facing,1))
	if look.has("shoe") and str(look.shoe)!="bare":
		var shoe:String=look.shoe
		var shoe_color:Color={"kungfu":Color("171e25"),"yellow":Color("e6c32c"),"white":Color("e3e2d5"),"brown":Color("594338"),"black":Color("19232a")}[shoe]
		draw_texture_rect(textures.shoe,Rect2(-16,-9,54,28),false,depth_tint(shoe_color.lightened(.4)))
		draw_line(Vector2(-13,13),Vector2(34,13),Color("c9c8b6") if shoe!="yellow" else Color("161f27"),4,true)
		if shoe=="yellow":draw_line(Vector2(-5,-3),Vector2(25,8),Color("172029"),5,true)
		elif shoe in ["white","kungfu"]:draw_line(Vector2(-4,-3),Vector2(15,-1),shoe_color.lightened(.2),3,true)
	elif boots and kind in ["police","swat","work","overalls","coat","drunk","telnyashka"]:
		draw_style_box(colored_box(Color("17242e")),Rect2(-14,-23,28,38))
		draw_style_box(colored_box(Color("111a22"),7),Rect2(-15,-6,52,26))
		draw_line(Vector2(-13,16),Vector2(35,16),Color("3a464f"),4,true)
	elif boots:
		if kind!="track": draw_style_box(colored_box(trim),Rect2(-14,-23,28,38))
		draw_texture_rect(textures.shoe,Rect2(-15,-6,52,26),false,depth_tint(trim))
	else:
		draw_texture_rect(textures.barefoot,Rect2(-14,-11,50,28),false,depth_tint(skin_tint))
		
	if kind=="endo":
		draw_style_box(colored_box(Color("9eb7b9"),4),Rect2(-14,-7,48,23))
		for x in [0,10,20]:draw_line(Vector2(x,4),Vector2(x,13),Color("3d5960"),2,true)
	draw_set_transform(Vector2.ZERO)
	draw_extra_legs(p0,p1,p2)

func draw_held_item()->void:
	var kind:String=current_move.get("kind","")
	var hand:int=int(current_move.get("hand",1))
	var at:=to_local(hand_global(hand))
	if int(get_meta("intro",0))==2:
		draw_set_transform(to_local(head_global())+Vector2(-12*facing,3),-.14*facing,Vector2(facing,1))
		draw_texture_rect(preload("res://assets/district/brick.png"),Rect2(-11,-34,22,42),false)
	elif kind in ["energy","soulfire"] and not move_hit:
		var t:=clampf(move_elapsed/maxf(.01,move_duration)/.38,0,1)
		var other:=to_local(hand_global(1-hand))
		preload("res://scripts/soul_orb.gd").paint(self,other.lerp(at,.5+.5*t),3+12*t,clock)
	elif kind in ["slash","silver"] or (hero_id==28 and special_action and current_move.get("name","")=="ЖИДКИЙ КЛИНОК"):
		var both:=hero_id==48
		for i in 2:
			if not both and i!=hand:continue
			var grip:=to_local(hand_global(i))
			var angle:float=lerpf(-1.2,.65,clampf(move_elapsed/move_duration,0,1))*(1 if i==hand else -.65)
			draw_set_transform(grip,angle*facing,Vector2(facing,1))
			var length:=82 if both else 51
			draw_colored_polygon(PackedVector2Array([Vector2(0,-3),Vector2(length-9,-4),Vector2(length,-8),Vector2(length-5,1),Vector2(0,4)]),Color("c5d3d7"))
			if hero_id!=28:
				draw_line(Vector2(-10,0),Vector2(5,0),Color("453b34"),5,true)
				draw_line(Vector2(4,-7),Vector2(4,7),Color("968769"),3,true)
	elif kind in ["pistol","service"]:
		if hero_id==48:
			draw_set_transform(to_local(hand_global(1-hand)),0,Vector2(facing,1))
			draw_texture_rect(preload("res://assets/district/gun.png"),Rect2(-7,-18,49,23),false)
		draw_set_transform(at,0,Vector2(facing,1))
		draw_texture_rect(preload("res://assets/district/gun.png"),Rect2(-7,-18,49,23),false)
		if move_hit and move_elapsed/move_duration<.46:
			draw_circle(Vector2(42,-13),7,Color("#ffe39c"))
	elif kind in ["star","knife"] and not move_hit:
		draw_set_transform(at,0,Vector2(facing,1))
		if kind=="star":draw_texture_rect(preload("res://assets/district/star.png"),Rect2(0,-12,25,25),false)
		else:draw_texture_rect(preload("res://assets/district/knife.png"),Rect2(-4,-5,42,10),false)
	draw_set_transform(Vector2.ZERO)
