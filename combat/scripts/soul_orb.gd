extends RefCounted

static func paint(canvas:CanvasItem,center:Vector2,radius:float,time:float)->void:
	var pulse:=1.0+.09*sin(time*13)
	var r:=radius*pulse
	for i in range(4,0,-1):
		canvas.draw_circle(center,r*(.7+i*.19),Color(.04,.98,.4,.09),true,-1,true)
	canvas.draw_circle(center,r*.64,Color("#38d38a"),true,-1,true)
	for i in 3:
		var points:=PackedVector2Array()
		var phase:=time*4+i*TAU/3
		for j in 17:
			var angle:=phase+j*.21
			points.append(center+Vector2(cos(angle)*r,sin(angle)*r*.43).rotated(i*PI/3+time*.75))
		canvas.draw_polyline(points,Color(.57,1,.75,.85),maxf(1.3,r*.12),true)
		canvas.draw_circle(points[-1],maxf(1.2,r*.12),Color("#eaffd4"))
	canvas.draw_circle(center,r*.31,Color("#dcffe4"),true,-1,true)
