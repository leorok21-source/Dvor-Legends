extends RefCounted
const NAVY=preload("res://assets/fight/navy.webp")
const RED=preload("res://assets/fight/scarlet.webp")
const CELL=Vector2(320,384)
const KICKS=["high","middle","front","spin","tornado","au","meialua","flyingknee","knee"]
const LOW=["low","sweep","rasteira"]
const BODY=["body","lowchain","groin","inch","clinch","throw","wristthrow"]
static func atlas(id:int)->Texture2D:
	return RED if id in [1,3,4,6,7,10,12,13,16,18,20,21,24,26,27,28,31] else NAVY

static func frame(a)->int:
	if a.arm_lost:return 8
	if a.down or a.stunned>.03:return 6
	var m:Dictionary=a.current_move
	if m.is_empty():return 5 if a.held_guard or a.victory_pose else 0
	var t:float=a.move_elapsed/maxf(.01,a.move_duration)
	if m.kind in ["guard","parry","slip"]:return 5
	if t<.17:return 5
	if t>.83:return 0
	if m.kind in KICKS:return 3
	if m.kind in LOW:return 4
	if m.kind in BODY:return 2
	if m.kind in ["hammer","elbow","upper"]:return 7
	return 1

static func region(index:int)->Rect2:
	return Rect2(Vector2(index%4,index/4)*CELL,CELL)

static func render(a)->void:
	var index=frame(a)
	var id:int=a.visual_identity if a.visual_identity>=0 else a.hero_id
	var phase:float=0 if a.current_move.is_empty() else clampf(a.move_elapsed/maxf(.01,a.move_duration),0,1)
	var weight:float=sin(phase*PI)
	var bob:float=absf(sin(a.clock*8))*absf(a.walk)*4
	var lunge:float=15*weight if index in [1,2,3,4,7] else 0
	var tint=Color.WHITE if id<2 and a.costume==0 else Color.WHITE.lerp(a.accent,.28+.035*mini(a.costume,6))
	if a.hit_flash>.06:tint=tint.lightened(.3)
	a.draw_set_transform(Vector2(a.facing*lunge,-bob),a.facing*(-.032*weight+.016*sin(a.clock*5)*absf(a.walk)),Vector2(a.facing,1))
	a.draw_texture_rect_region(atlas(id),Rect2(-145,-191,290,348),region(index),tint)
	a.draw_set_transform(Vector2.ZERO)
