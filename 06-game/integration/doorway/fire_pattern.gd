extends RefCounted
## A single two-tipped outline shared by the sample, shoulder patch and today's crayon.
const K = preload("res://world/architecture/study.gd")
const KNOTS := [
	Vector2(-.03,-.34),Vector2(-.28,-.27),Vector2(-.39,-.09),Vector2(-.35,.11),
	Vector2(-.27,.04),Vector2(-.23,.23),Vector2(-.30,.42),Vector2(-.09,.31),
	Vector2(.018,.115),Vector2(-.028,-.008),Vector2(.124,.091),Vector2(.194,.298),
	Vector2(.23,.16),Vector2(.19,.016),Vector2(.33,.099),Vector2(.36,-.091),
	Vector2(.259,-.236),Vector2(.071,-.343),Vector2(.165,-.189),Vector2(.119,-.03),
	Vector2(.026,-.152),Vector2(-.117,.022),Vector2(-.204,-.151),Vector2(-.03,-.34)]
const STEPS := 72

static func pos(progress: float) -> Vector2:
	var t := clampf(progress,0.,1.)*(KNOTS.size()-1)
	var i := mini(floori(t),KNOTS.size()-2)
	return KNOTS[i].cubic_interpolate(KNOTS[i+1],KNOTS[maxi(i-1,0)],KNOTS[mini(i+2,KNOTS.size()-1)],t-i)

static func outline(parent: Node3D, size: float, tint: Color, weight: float, luminosity := .12) -> MeshInstance3D:
	var k := K.new()
	var points := PackedVector3Array()
	for i in STEPS+1:
		var p := pos(float(i)/STEPS)*size
		points.append(Vector3(p.x,p.y,0))
	k.cord(points,weight,tint,8)
	return k.attach(parent,"TwinFlame",K.finish(luminosity))

# Horizontal runs stop at the outline. The warp is left intact. Each run
# turns around the last warp thread before leaving the red part of the sample.
static func stitch(parent: Node3D, width: float, right: bool) -> MeshInstance3D:
	var points := PackedVector2Array()
	for i in STEPS+1:
		points.append(pos(float(i)/STEPS))
	var g := K.new()
	for row in 77:
		var y := -.348+row*.0102
		var cuts := PackedFloat32Array()
		for j in STEPS:
			var a := points[j]
			var b := points[j+1]
			if (a.y>y)!=(b.y>y):
				cuts.append(lerpf(a.x,b.x,(y-a.y)/(b.y-a.y)))
		cuts.sort()
		for j in range(1,cuts.size(),2):
			var x0 := maxf(cuts[j-1],.001) if right else cuts[j-1]
			var x1 := cuts[j] if right else minf(.001,cuts[j])
			if x1-x0<.001:
				continue
			var a := Vector3(x0,y,0.)*width
			var b := Vector3(x1,y,0.)*width
			var red := Color("a92214") if row%3 else Color("cf3a19")
			g.rod(a,b,width*.0048,width*.0048,red,6)
			var end := b if row%2 else a
			g.rod(end,end+Vector3.UP*.011*width,.0055*width,.005*width,Color("df451a"),6)
	return g.attach(parent,"RedWeft",K.finish(.24))
