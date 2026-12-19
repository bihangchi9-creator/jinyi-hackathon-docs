extends RefCounted
## Working portrait for the provisional Weaver. Local +Z faces the visitor.
## Keep the existing chin pivot, eye ray and hairpin silhouette. Millimetre
## changes to expression are sampled on the memory clock in weaver.gd.
const K = preload("res://world/architecture/study.gd")
const SKIN = preload("res://integration/embers/weaver_head.gdshader")
const EYES := .103
# Height, half breadth, front, nape. Denser cuts along the lips and eyelids.
const PLAN: Array[Vector4] = [
	Vector4(.003,.004,.059,.052),Vector4(.005,.021,.084,.014),
	Vector4(.009,.035,.092,-.004),Vector4(.015,.044,.094,-.028),
	Vector4(.021,.051,.093,-.05),Vector4(.026,.056,.093,-.062),
	Vector4(.029,.06,.094,-.065),Vector4(.032,.062,.096,-.067),
	Vector4(.035,.064,.097,-.068),Vector4(.037,.065,.0974,-.069),
	Vector4(.04,.066,.097,-.071),Vector4(.043,.067,.097,-.072),
	Vector4(.046,.069,.097,-.074),Vector4(.049,.07,.097,-.077),
	Vector4(.054,.072,.098,-.08),Vector4(.057,.074,.098,-.081),
	Vector4(.06,.075,.099,-.082),Vector4(.063,.076,.099,-.084),
	Vector4(.066,.077,.1,-.086),Vector4(.07,.079,.101,-.088),
	Vector4(.074,.081,.101,-.091),Vector4(.078,.082,.102,-.093),
	Vector4(.083,.083,.103,-.095),Vector4(.088,.084,.104,-.096),
	Vector4(.094,.085,.104,-.097),Vector4(.098,.085,.103,-.098),
	Vector4(.103,.085,.102,-.099),Vector4(.107,.085,.102,-.1),
	Vector4(.111,.085,.103,-.101),Vector4(.115,.084,.104,-.102),
	Vector4(.12,.084,.105,-.103),Vector4(.128,.085,.105,-.104),
	Vector4(.14,.086,.104,-.105),Vector4(.153,.086,.101,-.106),
	Vector4(.166,.085,.096,-.105),Vector4(.186,.082,.088,-.097),
	Vector4(.204,.07,.076,-.082),Vector4(.226,.052,.055,-.064),
	Vector4(.239,.029,.028,-.046),Vector4(.244,.002,-.003,-.008)]
const WHEAT := Color("bd8061")
const ROSE := Color("ad5040")
const HAIR := Color(.121,.094,.098,.26)
const OXBLOOD := Color(.57,.134,.1,.23)
const PIN := Color(.836,.624,.338,.08)

static func _weight(t: float) -> float:
	return exp(-t*t)

static func _relief(s: float,y: float) -> float:
	var nose := _weight(s/.0093)*(.016*_weight((y-.069)/.009)+.013*_weight((y-.085)/.029))
	nose += .0076*_weight((s-.011)/.0052)*_weight((y-.065)/.0054)
	var philtrum := .0015*_weight((s-.0037)/.0021)*_weight((y-.053)/.007)
	var lip := .0054*_weight(s/.017)*(_weight((y-.044)/.0046)+.83*_weight((y-.035)/.0042))
	var cheek := .0065*_weight((s-.045)/.023)*_weight((y-.084)/.022)
	var hollow := .0042*_weight((s-.043)/.022)*_weight((y-.049)/.019)
	var orbit := .0051*_weight((s-.034)/.017)*_weight((y-EYES)/.0106)
	var brow := .0037*_weight((s-.031)/.026)*_weight((y-.119)/.012)
	return nose+philtrum+lip+cheek-hollow-orbit+brow

static func _section(r: Vector4, a: float) -> Vector3:
	var x := sin(a)*r.y
	var depth := cos(a)
	if depth>0.:
		depth = pow(maxf(0.,1.-pow(absf(sin(a)),2.47)),1./2.47)
	var z := lerpf(r.w,r.z,.5+.5*depth)
	var jaw := .043*maxf(0.,1.-r.x/.099)*(1.-smoothstep(-.02,.093,z))
	return Vector3(x,r.x+jaw,z+_relief(absf(x),r.x)*smoothstep(.01,.73,depth))

static func _front(x: float,y: float,lift := .0) -> Vector3:
	for i in range(1,PLAN.size()):
		if PLAN[i].x>=y:
			var v := PLAN[i-1].lerp(PLAN[i],inverse_lerp(PLAN[i-1].x,PLAN[i].x,y))
			return _section(v,asin(clampf(x/v.y,-.997,.997)))+Vector3.BACK*lift
	return Vector3.ZERO

static func _skin(k: K) -> void:
	const N := 112
	for i in PLAN.size():
		var row := PLAN[i]
		var low := PLAN[maxi(0,i-1)]
		var high := PLAN[mini(PLAN.size()-1,i+1)]
		for j in N+1:
			var a := float(j)*TAU/N
			var p := _section(row,a)
			var dx := _section(row,a+.001)-_section(row,a-.001)
			var dy := _section(high,a)-_section(low,a)
			var n := dx.cross(dy).normalized()
			# Smooth the jaw's gradual turn toward the ears. The profile
			# sections at the lips must not leave lines across the cheeks.
			var lower := (1.-smoothstep(.052,.094,p.y))*smoothstep(.019,.052,absf(p.x))
			var round_jaw := Vector3(p.x,(p.y-.084)*.76,p.z-.005).normalized()
			n = n.lerp(round_jaw,lower*.93).normalized()
			var s := absf(p.x)
			var y := p.y
			var tint := WHEAT.lerp(Color("d4946a"),.67*smoothstep(.026,.118,y))
			if p.z>.006:
				var cheek := _weight((s-.048)/.027)*_weight((y-.081)/.017)
				tint = tint.lerp(Color("bc5547"),.26*cheek)
				var socket := _weight((s-.035)/.022)*_weight((y-.111)/.009)
				tint = tint.lerp(Color("8f4d44"),.51*socket)
				tint = tint.darkened(.19*_weight((y-.061)/.003)*_weight(s/.013))
				tint = tint.darkened(.115*_weight((y-.03)/.003)*_weight(s/.016))
				var cupid := .042+.002*_weight((s-.006)/.004)-.0015*_weight(s/.0035)
				tint = tint.lerp(ROSE,.89*_weight(s/.018)*_weight((y-cupid)/.006))
			tint = tint.darkened(.32*smoothstep(.148,.192,y)+.15*(1.-smoothstep(.008,.033,y)))
			var index := k.verts.size()
			k.point(p,n,tint,Vector2(p.x,y))
			if i and j:
				k.indices(index-N-2,index-N-1,index,index-1)

# An eye is a convex patch set into the socket, dark at the upper lash.
# Move its lid in the shader, leaving its two corners on the cheekbone.
static func _eye(k: K, side: float) -> void:
	const N := 26
	for j in 11:
		var v := j/10.
		for i in N+1:
			var u := 2.*i/N-1.
			var ease := pow(maxf(.002,1.-u*u),.68)
			var x := .033*side+.0153*u
			var y := EYES+.00118*u*side+(.0097*v-.0044)*ease
			var p := _front(x,y,.00106+.00213*ease*4.*v*(1.-v))
			var n := Vector3(.21*side+.61*u,(v-.5)*.71,1.).normalized()
			var at := k.verts.size()
			k.point(p,n,Color(.9,.76,.64,.51),Vector2(u+2.*side,v))
			if i and j:
				k.indices(at-N-2,at-N-1,at,at-1)
	# A tapered stroke, fitted to the same front as the eyelid.
	for j in 4:
		var v := j/3.
		for i in 23:
			var u := i/22.
			var spread := maxf(.023,sin(PI*pow(u,.71)))
			var x := .014+.044*u
			var y := .12+.0049*sin(u*2.94)-.00073*u+.0041*spread*(v-.5)
			var p := _front(x*side,y,.00091)
			var at := k.verts.size()
			var pigment := Color(.24,.14,.102,.63).lightened(.094*absf(v-.5))
			k.point(p,Vector3(x*5.*side,.1,1.).normalized(),pigment,Vector2(u,v))
			if i and j:
				if side>0.:
					k.indices(at-24,at-23,at,at-1)
				else:
					k.indices(at-24,at-1,at,at-23)

static func _mouth(k: K) -> void:
	const N := 36
	for j in 9:
		var v := j/8.
		for i in N+1:
			var u := 2.*i/N-1.
			var w := maxf(.014,1.-u*u)
			var y := .0393+.0015*u*u+.00045*u-.00057*_weight(u/.18)
			y += (v-.5)*w*.0087
			var p := _front(u*.021,y,.00104)
			var at := k.verts.size()
			k.point(p,Vector3(.48*u,.4-v,1.).normalized(),Color(.594,.203,.15,.8),Vector2(u,v))
			if i and j:
				k.indices(at-N-2,at-N-1,at,at-1)

# From the widow's peak to the back of the head. The two sweeps join the
# same bun. Keep the pin seated in the twist at both ends.
static func _lock(a: float, t: float) -> Vector3:
	var turn := smoothstep(.64,2.64,absf(a))
	var side := smoothstep(.4,1.48,absf(a))
	var edge := .177-.009*_weight(a/.211)+.002*sin(3.9*a)-.045*side
	edge -= .015*_weight((absf(a)-1.21)/.17)
	edge = lerpf(edge,.038,turn)+.0012*sin(13.*a)
	var b := lerpf(asin((edge-.121)/.15),1.565,t)
	var sweep := a+.39*sin(a)*sin(PI*t)+.052*cos(a*2.+t)
	var w := sin(23.*a+t*2.)+.67*cos(a*42.-t*3.)
	var r := cos(b)*(.933+.072*smoothstep(.0,.212,t)+.011*w)
	var tuck := turn*.021*(1.-smoothstep(.0,.41,t))
	return Vector3(.105*r*sin(sweep),.121+.15*sin(b),-.008+.129*r*cos(sweep)-.039*t*t+tuck)

static func _hair(k: K) -> void:
	const N := 128
	for j in range(-1,30):
		var t := maxf(0.,j/29.)
		for i in N+1:
			var a := (float(i)/N-.5)*TAU
			var p := _lock(a,t)
			var across := _lock(a+.001,t)-_lock(a-.001,t)
			var up := _lock(a,t+.0003)-_lock(a,t-.0003)
			var n := across.cross(up).normalized()
			var pigment := HAIR.lightened(.029+.016*sin(17.*a)+.01*sin(a*33.+t))
			if j==-1:
				p = p.lerp(Vector3(0.,.119,-.009),.175)
				pigment = HAIR.darkened(.3)
			var at := k.verts.size()
			k.point(p,n,pigment,Vector2(a,t))
			if j>=0 and i:
				k.indices(at-N-2,at-N-1,at,at-1)
	const TOP := Vector3(.0,.239,-.11)
	var sweep := Basis(Vector3.RIGHT,-.49)
	# Compress the coil of hair just above the narrow ribbon.
	var knot: Array[Vector3] = []
	for i in 24:
		var phi := (i/23.-.5)*3.13
		var radius := .076*cos(phi)*(1.-.096*_weight((phi+.42)/.23))
		knot.append(Vector3(radius,.068*sin(phi),radius*.989))
	k.loft(knot,TOP,HAIR.lightened(.019),sweep,.044,76)
	var tie := Basis(Vector3.RIGHT,PI*.5-.49)
	k.ring(TOP+sweep*Vector3(0,-.027,0),.067,.0069,OXBLOOD,tie,50)
	k.ring(TOP+sweep*Vector3(0,-.033,0),.062,.0024,OXBLOOD.darkened(.27),tie,48)
	var end := TOP+Vector3(-.123,.022,.018)
	k.rod(end,TOP+Vector3(.106,-.009,.017),.0037,.0021,PIN,14)
	k.oval(end,Vector3(.0085,.0085,.0085),PIN)
	k.oval(end+Vector3(-.009,.001,0),Vector3(.0054,.0063,.0063),Color(.355,.555,.457,.08))

static func install(pivot: Node3D) -> ShaderMaterial:
	var face := K.new()
	_skin(face)
	_mouth(face)
	for side in [-1.,1.]:
		_eye(face,side)
		var ear := Vector3(.084*side,.094,.0)
		var tilt := Basis(Vector3.BACK,-.178*side)
		face.oval(ear,Vector3(.013,.025,.014),WHEAT,tilt)
		face.oval(ear+Vector3(.0065*side,.002,.004),Vector3(.009,.014,.009),Color("9f5940"),tilt)
		face.oval(ear+Vector3(.0078*side,-.005,.0085),Vector3(.005,.006,.005),WHEAT)
		face.oval(_front(.0084*side,.063,.00034),Vector3(.0028,.00115,.0015),Color("6c3728"),tilt)
		face.loft([Vector3(.0005,-.032,.0006),Vector3(.004,-.008,.008),Vector3(.009,.022,.017),
			Vector3(.008,.052,.019),Vector3(.003,.069,.007)],Vector3(.081*side,.126,.034),
			HAIR,Basis(Vector3.RIGHT,-.139)*Basis(Vector3.BACK,.084*side),.03)
	_hair(face)
	var mat := ShaderMaterial.new()
	mat.shader = SKIN
	face.attach(pivot,"Profile",mat)
	return mat
