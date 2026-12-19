extends RefCounted
## A loose swatch in the gate register. The standard wrist cut is flattened
## on the paper. Enlarged here as an evidence insert, not a museum facsimile.
const K = preload("res://world/architecture/study.gd")
const Tailor = preload("res://player/tailor.gd")
const SCALE := 2.57
const HALF := Vector2(.042,.032)
const COTTON := Color("c3aa85")
const TEAL := Tailor.CLOTH

static func build(leaf: Node3D) -> Node3D:
	var paper := K.pivot(leaf,"MendedScrap",Vector3(-.18,.0076,.016))
	paper.rotation.y = -.096
	paper.scale = Vector3.ONE*SCALE
	K.shadow(leaf,Vector3(-.179,.0027,.017),Vector2(.349,.26))
	_cut(paper)
	_edge(paper)
	Tailor.mend(paper,surface)
	return paper

static func surface(p: Vector2,level: float) -> Vector3:
	var u := p.x/HALF.x
	var v := p.y/HALF.y
	var rip := smoothstep(.71,1.,absf(v))
	var corner := smoothstep(1.36,1.96,v-u)
	var h := .00039*sin(p.x*240.+p.y*61.)+.00028*sin(p.y*206.-p.x*49.)
	h += .00012*sin(570.*p.x+cos(p.y*163.))
	h += .0042*corner+.00131*rip+.00106*smoothstep(.86,.915,absf(u))
	var x := p.x+.00053*pow(absf(u),6.)*sin(483.*p.y)
	var z := p.y+rip*(.00093*sin(127.*p.x)+.00038*sin(1137.*p.x))
	for hole: Vector2 in Tailor.SUTURES:
		var d := p-hole
		h -= .00049*exp(-d.length_squared()*245000.)
	return Vector3(x,h+level,z)

static func _cut(parent: Node3D) -> void:
	const M := 76
	const N := 64
	var g := K.new()
	for j in N+1:
		for i in M+1:
			var uv := Vector2(2.*i/M-1.,2.*j/N-1.)
			var p := uv*HALF
			var across := surface(p+Vector2(.00017,0.),0.)-surface(p-Vector2(.00017,0.),0.)
			var along := surface(p+Vector2(0.,.00017),0.)-surface(p-Vector2(0.,.00017),0.)
			var normal := along.cross(across).normalized()
			var distance := minf(HALF.x-absf(p.x),HALF.y-absf(p.y))
			var dye := COTTON if distance>.006 else TEAL
			if distance<.0013:
				dye = dye.lightened(.086)
			if distance>.006 and distance<.0081:
				dye = Tailor.LINEN.darkened(.18)
			var worn := .065+.021*sin(i*131.)+.016*sin(j*87.1)+.011*cos(i+j)
			for hole: Vector2 in Tailor.SUTURES:
				worn+=.37*exp(-p.distance_squared_to(hole)*177000.)
			var idx := g.verts.size()
			g.point(surface(p,0.),normal,dye.darkened(worn),p*.985)
			if i and j:
				g.indices(idx-M-2,idx-1,idx,idx-M-1)
	g.attach(parent,"WashedLinen",Tailor.linen(.0,.54))

static func _edge(parent: Node3D) -> void:
	var binding := K.new()
	var loose := K.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 911
	for row in 4:
		var side := Vector2.RIGHT.rotated(PI*.5*row)
		var along := side.orthogonal()
		var a := side*HALF
		var b := along*HALF
		var runs := 58 if row%2 else 45
		var edge := PackedVector3Array()
		var underside := PackedVector3Array()
		for j in runs+1:
			var p := a+b*(2.*j/runs-1.)
			var q := p-side*.00457
			edge.append(surface(p,-.00019))
			underside.append(surface(p,-.00102))
			if j<runs-1:
				var end := q+along*(.00091+.00021*sin(j))
				if j%19!=3:
					binding.rod(surface(q,.00016),surface(end,.00021),.000176,.000185,Color("b09260"),5,false)
			for i in 2:
				var t := p+along*(i*.00063+rng.randf_range(-.00016,.00016))
				var d: float = rng.randf_range(.00039,.00193)*[.75,1.93,.79,1.04][row]
				if j%13==4:
					d+=.00281
				var start := surface(t,-.00017)
				var tip := start+Vector3(side.x,-.061,side.y)*d
				tip+=Vector3(along.x,0.,along.y)*rng.randf_range(-.00089,.00089)
				var c := TEAL.lightened(rng.randf_range(0.,.169))
				loose.cord([start,start.lerp(tip,.52)+Vector3.UP*.00031,tip],.000114,c,4)
		binding.cord(edge,.00057,TEAL,7)
		binding.cord(underside,.00061,TEAL.darkened(.46),7)
	binding.attach(parent,"FoldedEdges",Tailor.linen(.13))
	loose.attach(parent,"RawEnds",Tailor.linen(.27,.62))
