extends RefCounted
## A narrow linen forearm. The real seam is sampled from the same parametric
## surface as the cloth underneath. Wrist and gate register share one sign.
const K = preload("res://world/architecture/study.gd")
const CLOTH := Color("213738")
const LINEN := Color("80735e")
const SCARLET := Color("8b2117")
const IVORY := Color("ded0ad")
const ALONG := Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)
const SUTURES := [
	Vector2(-.012,-.011),Vector2(-.0128,.013),
	Vector2(-.001,-.0103),Vector2(.0002,.0047),
	Vector2(.009,-.0106),Vector2(.0149,.0094)]
const SECTIONS := [
	[.0,.075,.069],[.079,.078,.071],[.13,.079,.071],[.186,.076,.072],
	[.293,.072,.066],[.412,.069,.060],[.465,.067,.058],[.55,.065,.055],
	[.637,.064,.054],[.697,.061,.052],[.713,.063,.053],[.758,.056,.049],
	[.794,.049,.043],[.816,.05,.044],[.833,.047,.041],[.852,.046,.04],
	[.875,.045,.038],[.907,.043,.037],[.918,.042,.035],[.925,.042,.035],
	[.942,.041,.034],[.952,.039,.033],[.969,.037,.031],[.985,.033,.029],[1.,.029,.025]]

static func linen(silk := 0.,weather := .25) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://player/hemp.gdshader")
	mat.set_shader_parameter("age",weather)
	mat.set_shader_parameter("yarn",silk)
	return mat

static func _fold(a: float, row: Array) -> Vector3:
	var y: float = row[0]
	var crush := sin(a*5.-y*4.)*.24 + cos(a*9.+y*6.)
	crush += .356*sin(a*14.-y*11.)+.267*sin(a*21.+y*2.)
	var press := .0036*cos(51.*y+a*2.)*(1.-smoothstep(.731,.904,y))
	var r := (.0034-.0018*y)*crush+.71*press
	var side := cos(a)
	var front := sin(a)
	var drift := sin(y*PI)*(.0072*sin(a*3.+.72)+.011*cos(a*2.-.44))
	var flow := y+drift+.015*sin(a*3.+.54)*sin(y*PI)
	return Vector3((row[1]+r)*side,flow,(row[2]+r)*front)

static func sleeve(parent: Node3D,dye: Color) -> MeshInstance3D:
	var cloth := K.new()
	var sides := 72
	for j in SECTIONS.size():
		var row: Array = SECTIONS[j]
		var y: float = row[0]
		for i in sides+1:
			var a := TAU*i/sides
			var p := _fold(a,row)
			var run := _fold(a,SECTIONS[mini(j+1,SECTIONS.size()-1)])-_fold(a,SECTIONS[maxi(j-1,0)])
			var across := _fold(a+.005,row)-_fold(a-.005,row)
			var n := run.cross(across).normalized()
			var color := dye.darkened(.03+.037*cos(a*9.+y*6.))
			if y>.80:
				color = color.darkened(.134)
			# A single folded hem, two dyed strands and the lengthwise join.
			if j in [13,18]:
				color = dye.lightened(.043)
			if i==16:
				color = color.lightened(.051)
			if i==17:
				color = color.darkened(.24)
			var at := cloth.verts.size()
			cloth.point(p,n,color,Vector2(a*.056,y*.301))
			if j and i:
				cloth.indices(at-sides-2,at-1,at,at-sides-1)
	return cloth.attach(parent,"Sleeve",linen())

# The band wraps about the local -Z wrist axis. Positive angle lies to
# the right on the back of the hand. Coordinates stay in metres throughout.
static func band_surface(a: float,z: float,loft := 0.) -> Vector3:
	var seam := sin(8.*a+.33*sin(z*85.))*.00038+.00022*sin(17.*a+z*66.)
	var pinch := .00118*exp(-pow((z+.022)/.005,2.))
	var selvedge := .00098*exp(-pow((z-.027)/.003,2.))
	var pad := seam-pinch+selvedge
	var w := .036+.038*z+pad+loft
	var h := .029+.042*z+pad*.87+loft
	return Vector3(w*sin(a),h*cos(a)-.00145,z)

static func back(p: Vector2,loft := 0.) -> Vector3:
	return band_surface(asin(clampf(p.x/(.036+.038*p.y),-.911,.911)),p.y,loft)

static func _panel(g: K,start: float,stop: float,rise: float,dye: Color,rows: int) -> void:
	const SIDES := 84
	for i in rows+1:
		for j in SIDES+1:
			var a := TAU*(float(j)/SIDES-.5)
			var z := lerpf(start,stop,float(i)/rows)+.00036*sin(3.*a+.31)
			var rolled := .00039*sin(i*PI/rows)
			var p := band_surface(a,z,rise+rolled)
			var run := band_surface(a,z+.00018,rise)-band_surface(a,z-.00018,rise)
			var across := band_surface(a+.003,z,rise)-band_surface(a-.003,z,rise)
			var n := run.cross(across).normalized()
			var col := dye if i>0 and i<rows else dye.darkened(.267)
			if i in [1,rows-1]:
				col = col.lightened(.07)
			var at := g.verts.size()
			g.point(p,n,col,Vector2(.033*a,z))
			if j>0 and i>0:
				g.indices(at-SIDES-2,at-1,at,at-SIDES-1)

static func _place(p: Vector2,height: float,surface: Callable) -> Vector3:
	return surface.call(p,height) if surface.is_valid() else back(p,height)

static func _stitch(p: Vector2,q: Vector2,stitches: K,holes: K,surface: Callable) -> void:
	var path := PackedVector3Array()
	var twist := PackedVector3Array()
	var groove := PackedVector3Array()
	for j in 33:
		var u := j/32.
		var edge := smoothstep(.0,.099,u)*smoothstep(.0,.099,1.-u)
		var pt := p.lerp(q,u)
		pt.x+=.00033*sin(u*PI)*cos(pt.y*132.)
		var h := lerpf(-.00068,.00123,edge)+.000071*sin(u*TAU*5.)
		path.append(_place(pt,h,surface))
		twist.append(_place(pt+Vector2(.00039*cos(u*TAU*5.),0.),h+.000391*sin(u*TAU*5.),surface))
		groove.append(_place(pt+Vector2(-.00028,.00005),.000156,surface))
	holes.cord(groove,.0008,Color("594330"),7)
	stitches.cord(path,.00074,IVORY,8)
	stitches.cord(twist,.000388,Color("f6eac5"),6)
	for pt in [p,q]:
		var angle := asin(pt.x/.036)
		var frame := Basis(Vector3.FORWARD,angle)
		if surface.is_valid():
			var x := (_place(pt+Vector2(.0001,0.),.0,surface)-_place(pt-Vector2(.0001,0.),.0,surface)).normalized()
			var z := (_place(pt+Vector2(0.,.0001),.0,surface)-_place(pt-Vector2(0.,.0001),.0,surface)).slide(x).normalized()
			frame = Basis(x,z.cross(x),z)
		var center := _place(pt,.00051,surface)
		holes.oval(center,Vector3(.00147,.00026,.00133),Color("594631"),frame,13)
		holes.oval(center+frame.y*.00014,Vector3(.00096,.00029,.00088),Color("302219"),frame,14)

static func band(parent: Node3D,coat: Color,stitched:=true) -> void:
	var base := K.new()
	_panel(base,-.032,.057,0.,LINEN,44)
	_panel(base,.025,.049,.00137,Color("504739"),18)
	_panel(base,.048,.059,.00064,coat,9)
	base.loft([Vector3(.032,-.084,.026),Vector3(.041,-.073,.036),Vector3(.046,-.056,.04),
		Vector3(.045,-.044,.038),Vector3(.043,-.042,.037),
		Vector3(.0384,-.041,.032)],Vector3.DOWN*.0015,coat,ALONG,.017,48)
	base.loft([Vector3(.0458,-.045,.0386),Vector3(.0456,-.043,.0385),
		Vector3(.044,-.042,.0376)],Vector3.DOWN*.0015,Color("896e4b"),ALONG,.009,48)
	var folds := PackedVector3Array()
	for i in 86:
		var a := -PI+TAU*i/85.
		folds.append(band_surface(a,.019+.004*cos(a+.16),.00069))
	base.cord(folds,.00076,Color("aa906b"),6)
	# Close the inner edge so the cut never exposes a cardboard tube.
	base.loft([Vector3(.0371,.0305,.0294),Vector3(.0359,.0325,.029),
		Vector3(.0318,.0332,.0243),Vector3(.023,.03,.016)],Vector3.DOWN*.0015,LINEN,ALONG,.009,52)
	base.attach(parent,"WristWrap",linen())
	if stitched: mend(parent)

# A flat scrap and the curved cuff share one cut, twist and puncture pattern.
static func mend(parent: Node3D,surface := Callable()) -> void:
	var stitches := K.new()
	var holes := K.new()
	for i in 3:
		_stitch(SUTURES[i*2],SUTURES[i*2+1],stitches,holes,surface)
	stitches.attach(parent,"ThreeStitches",linen(.6))
	holes.attach(parent,"Piercings",linen())

static func knots(parent: Node3D) -> Node3D:
	var cord := K.new()
	for j in 3:
		var path := PackedVector3Array()
		for i in 150:
			var a := -PI+TAU*i/149.
			var z := -.02543+j*.00356+.0011*sin(a+.53)+.00039*sin(a*24.+j)
			path.append(band_surface(a,z,.00187))
		cord.cord(path,.00193,SCARLET.darkened(.087*j),7)
	var knot := Vector3(-.035,.007,-.02)
	cord.cord([knot,knot+Vector3(-.005,.003,.011),Vector3(-.042,.006,.003),Vector3(-.046,.005,.01)],.00257,SCARLET)
	for j in 3:
		var a := Basis.from_euler(Vector3(.16*j+.32,.74+.24*j,.21*j))
		cord.ring(knot+Vector3(-.004,.0,.003*j),.0053,.0019,SCARLET.lightened(.057*j),a,19)
	cord.attach(parent,"RedKnots",linen(.74))
	var thread := K.pivot(parent,"Thread",Vector3(-.045,.006,.006))
	var free := K.new()
	for i in 2:
		var a := PackedVector3Array()
		var length := .057-i*.018
		for j in 19:
			var t := j/18.
			a.append(Vector3(-length*(.27*t+.108*sin(t*PI)),.006*t-.005*sin(t*4.8),-.008*sin(t*3.)-(.045+i*.008)*t))
		free.cord(a,.00141,SCARLET,7)
		for k in 6:
			var fray := Vector3(-.003*cos(k*5.9),.0017*sin(k*4.),-.004-.00063*k)
			free.rod(a[-1],a[-1]+fray,.00046,.00011,SCARLET.lightened(.11*sin(k)),4)
	free.attach(thread,"RedSilk",linen(.69))
	return thread

# Bind a flexible sleeve to a moving wrist. Rotation at the elbow remains
# independent while the last centimetres are cut normal to the cuff axis.
static func fasten(part: MeshInstance3D,elbow: Vector3,wrist: Node3D,bare := false) -> void:
	var end := wrist.transform
	var z := end.basis.z.normalized()
	var offset := .004 if bare else .054
	K.stretch(part,elbow,end.origin+z*offset)
	var axis := part.basis.y.normalized()
	# Prevent a turned palm from folding the sleeve back through itself.
	# The collar on the wrist covers the last few millimetres.
	var align := Quaternion(axis,-z)
	var turn:=align.get_angle()
	if turn>1.01: align=Quaternion.IDENTITY.slerp(align,1.01/turn)
	var finish := part.basis.inverse()*Basis(align)*part.basis
	var cloth := part.mesh.surface_get_material(0) as ShaderMaterial
	cloth.set_shader_parameter("fit",finish)
	cloth.set_shader_parameter("normal_fit",finish.inverse().transposed())
	cloth.set_shader_parameter("tailored",true)
