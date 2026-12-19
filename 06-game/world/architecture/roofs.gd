extends RefCounted
## A continuous hipped shell. Each face is parameterised ridgewards so corner rafters meet.
const F = preload("res://world/architecture/fabric.gd")
const Kit = preload("res://world/mesh_kit.gd")
const COPING := Color("ab6e2e")
const GLAZE := Color("c37921")
const DARK_GLAZE := Color("b46c1e")

static func hip(g: F, base: float, x: float, z: float, rise: float, end_x: float, end_z := 0.0) -> void:
	var cornice := clampf(z*.066, .135, .636)
	var size := clampf(z*.17,.61,1.0)
	for i in 4:
		var along_x := i%2 == 0
		g.local(Vector3.UP*base,PI*.5*i)
		_face(g,x if along_x else z,z if along_x else x,end_x if along_x else end_z,end_z if along_x else end_x,rise,cornice,size)
		# The hip overhang carries a high curved ridge and a sequence of small silhouettes.
		var sx := 1.0 if i == 0 or i == 1 else -1.0
		var sz := 1.0 if i == 0 or i == 3 else -1.0
		g.local(Vector3.UP*base)
		var last := Vector3.ZERO
		for j in range(0,11):
			var t := j*.1
			var p := Vector3(lerpf(x,end_x,t)*sx,_lift(1.0,t,rise,cornice)+.10*size,lerpf(z,end_z,t)*sz)
			if j > 0:
				g.beam(F.TILE,last,p,.33*size,.32*size,DARK_GLAZE)
				g.rod(F.BRASS,last+Vector3.UP*.13*size,p+Vector3.UP*.13*size,.122*size,.122*size,F.GOLD,7)
			last = p
		var outward := Vector3(sx*(x-end_x),0,sz*(z-end_z)).normalized()
		var n := 5 if x > 10.0 else 3
		for j in n:
			var t := .016 + j*.045
			var p := Vector3(lerpf(x,end_x,t)*sx,_lift(1.0,t,rise,cornice)+.31*size,lerpf(z,end_z,t)*sz)
			var h := size*(.55 if j == n-1 else .248 + .026*j)
			g.rod(F.BRASS,p,p+Vector3.UP*h*.63,.142*size,.119*size,F.GOLD,7)
			g.rod(F.BRASS,p+Vector3.UP*h*.62,p+outward*.123*size+Vector3.UP*h,.121*size,.079*size,F.GOLD,6)
			g.rod(F.BRASS,p+Vector3.UP*h*.91+outward*.106*size,p+outward*.203*size+Vector3.UP*h*.898,.066*size,.031*size,F.GOLD,6)
			g.rod(F.BRASS,p+Vector3.UP*h*.37,p-outward*.146*size+Vector3.UP*h*.82,.093*size,.027*size,F.GOLD,6)
		var tip := Vector3(x*sx,cornice-.32*size,z*sz)
		g.rod(F.BRASS,tip,tip-Vector3.UP*.46*size,.019,.019,F.GOLD,5,true)
		g.rod(F.BRASS,tip-Vector3.UP*.46*size,tip-Vector3.UP*.65*size,.055*size,.123*size,F.GOLD,10,true)
		g.rod(F.BRASS,tip-Vector3.UP*.65*size,tip-Vector3.UP*.87*size,.03,.018,F.TIMBER,6,true)

	if end_z <= .001:
		g.local(Vector3.UP*(base+rise))
		g.box(F.BRASS,Vector3(0,.15*size,0),Vector3(2*end_x+.25,.36*size,.43*size),F.GOLD)
		g.rod(F.BRASS,Vector3(-end_x,.35*size,0),Vector3(end_x,.35*size,0),.135*size,.135*size,F.GOLD,9)
		for sx in [-1.0,1.0]:
			var foot := Vector3(sx*(end_x-.12),.29*size,0)
			var last := foot
			for point in [Vector2(.12,.24),Vector2(.46,.46),Vector2(.64,.84),Vector2(.61,1.19),Vector2(.45,1.47),Vector2(.16,1.70)]:
				var p := foot+Vector3(point.x*sx,point.y,0)*size
				var radius: float = (.36-.19*point.y)*size
				g.rod(F.BRASS,last,p,radius+.08*size,radius,F.GOLD,8)
				last = p
			g.rod(F.BRASS,foot-Vector3(sx*.55*size,0,0),foot+Vector3(sx*.18,.51,0)*size,.11*size,.29*size,F.GOLD,8)
			g.rod(F.BRASS,foot+Vector3(sx*.37,.54,0)*size,foot+Vector3(sx*.97,1.22,0)*size,.126*size,.017*size,F.GOLD,7)
	g.local()

static func _lift(u: float,t: float,rise: float,cornice: float) -> float:
	var edge := maxf((absf(u)-.56)/.44,0.0)
	return rise*(.46*t+.54*t*t)+cornice*edge*edge*edge*(1.0-t)*(1.0-t)

static func _face(g: F,w: float,d: float,ridge: float,end: float,rise: float,cornice: float,size: float) -> void:
	var pitch := .293*size
	var columns := ceili(2.0*w/pitch)
	pitch = 2.0*w/columns
	var tiles: Kit = g.parts[F.TILE]
	var wood: Kit = g.parts[F.LACQUER]
	var run := d-end
	var span := ceili(w*1.52)
	var strips := ceili(run*1.62)
	for j in strips+1:
		var t := float(j)/strips
		var width := lerpf(w,ridge,t)
		for i in span+1:
			var u := 2.0*i/span-1.0
			var y := _lift(u,t,rise,cornice)
			var p := Vector3(u*width,y,d-t*run)
			var du := (_lift(u+.002,t,rise,cornice)-y)/(.002*maxf(width,.005))
			var dt := (_lift(u,t+.002,rise,cornice)-y)/.002
			var n := Vector3(-du,1.0,(dt+du*u*(w-ridge))/run).normalized()
			var index := tiles.verts.size()
			var bot := wood.verts.size()
			tiles.point(g.at(p),g.frame*n,GLAZE,Vector2((p.x+w)/pitch+.5,t*run/(.33*size)))
			wood.point(g.at(p-Vector3.UP*.24*size),g.frame*-n,F.DARK,Vector2(p.x,p.z))
			if i < span and j < strips:
				tiles.indices(index,index+1,index+span+2,index+span+1)
				wood.indices(bot,bot+span+1,bot+span+2,bot+1)
	for i in span:
		var u := 2.0*i/span - 1.0
		var v := 2.0*(i+1)/span - 1.0
		var a := Vector3(u*w,_lift(u,0,rise,cornice),d)
		var b := Vector3(v*w,_lift(v,0,rise,cornice),d)
		g.beam(F.LACQUER,a-Vector3.UP*.27*size,b-Vector3.UP*.27*size,.22*size,.32*size,F.RED)
		g.beam(F.BRASS,a-Vector3.UP*.08*size,b-Vector3.UP*.08*size,.265*size,.17*size,COPING)
		g.beam(F.POLYCHROME,a-Vector3.UP*.4*size,b-Vector3.UP*.4*size,.261*size,.071*size,F.TEAL)
	for i in columns:
		var u := 2.0*(i+.5)/columns - 1.0
		var a := Vector3(u*w,_lift(u,0.0,rise,cornice),d)
		var b := Vector3(u*(w-.86*size),_lift(u,.86*size/run,rise,cornice),d-.86*size)
		_pantile(g,a+Vector3(0,-.018,.186)*size,b,.101*size)
		var front := a+Vector3(.5*pitch,-.053,.139*size)
		var right := Vector3.RIGHT*pitch*.28
		var tip := front-Vector3.UP*.095*size
		var shoulder := front+Vector3.UP*.061*size
		g.detail[F.BRASS].quad(g.at(front-right),g.at(tip),g.at(front+right),g.at(shoulder),COPING)
		g.beam(F.POLYCHROME,a+Vector3(0,-.43,-.18)*size,b+Vector3(0,-.44,-.11)*size,.115*size,.18*size,F.TEAL,true)
		g.parts[F.POLYCHROME].quad(g.at(a+Vector3(-.06,-.50,-.143)*size),g.at(a+Vector3(.06,-.50,-.143)*size),g.at(a+Vector3(.06,-.375,-.143)*size),g.at(a+Vector3(-.06,-.375,-.143)*size),F.PALE)

static func _pantile(g: F,a: Vector3,b: Vector3,radius: float) -> void:
	var caps: Kit = g.detail[F.END_TILE]
	var tube: Kit = g.detail[F.BRASS]
	var centre := caps.verts.size()
	var axis := g.frame.z
	caps.point(g.at(a),axis,GLAZE,Vector2(.5,.5))
	for j in 11:
		var angle := j*TAU/10.
		var dir := Vector2(cos(angle),sin(angle))
		var radial := Vector3(dir.x,dir.y,0)
		var p := g.at(a+radial*radius)
		caps.point(p,axis,GLAZE,Vector2(.5,.5)+dir*.5)
		if j < 10:
			caps.faces.append(centre)
			caps.faces.append(centre+j+2)
			caps.faces.append(centre+j+1)
		if j <= 5:
			var k := tube.verts.size()
			tube.point(p,g.frame*radial,GLAZE,Vector2.ZERO)
			tube.point(g.at(b+radial*radius),g.frame*radial,GLAZE,Vector2.ONE)
			if j<5:
				tube.indices(k,k+1,k+3,k+2)
