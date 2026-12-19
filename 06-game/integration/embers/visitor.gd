extends RefCounted
## Modern visitor. All geometry lives under the original pivots. The location
## of the ink and the three index bones remain the authority for the pose.
const Kit=preload("res://world/architecture/study.gd")
const PORTRAIT=preload("res://integration/embers/portrait.gdshader")
const Cotton=preload("res://integration/embers/sleeves.gdshader")
const WEIGHT:=.622
const OCHRE:=Color("bc741e")
const CUFF:=Color("855523")
const WELT:=Color("754226")
const CHEEK:=Color("ae7051")
const HAIR:=Color("26191a")
const LIP:=Color("873929")
const RIBBON:=Color("9e2922")
const INNER:=Color("ead3a7")
var arms:Array[ShaderMaterial]=[]
var ends:Array[Node3D]=[]
var lashes:Array[Node3D]=[]

func join(arm: Node3D,tip:Node3D,side:float) -> void:
	ends.append(tip)
	var skin:=Kit.new()
	const ROWS:=36
	const SIDES:=32
	for i in ROWS+1:
		var t:=lerpf(-.174,1.034,i/float(ROWS))
		for j in SIDES+1:
			var u:=j/float(SIDES)
			var n:=Vector3(cos(TAU*u),.0,sin(TAU*u))
			var k:=skin.verts.size()
			skin.point(n*.086+Vector3.DOWN*.54*t,n,Color.WHITE,Vector2(u,t))
			if i and j:skin.indices(k-SIDES-2,k-SIDES-1,k,k-1)
	var cloth:=ShaderMaterial.new()
	cloth.shader=Cotton
	cloth.set_shader_parameter("side",side)
	cloth.set_shader_parameter("jacket",true)
	var sleeve:=skin.attach(arm,"Sleeve",cloth)
	sleeve.scale=Vector3.ONE*WEIGHT
	sleeve.extra_cull_margin=.72
	arms.append(cloth)

func pose(host:Node3D,age:float) -> void:
	for i in 2:
		var material:=arms[i]
		var shoulder:Node3D=host.arms[i]
		var elbow:Vector3=host.elbows[i].position/WEIGHT
		var end:Vector3=host.elbows[i].transform*ends[i].position/WEIGHT
		var axis:=elbow.normalized()
		var wrist:=elbow.direction_to(end)
		var radial:=Vector3(1.,0.,.06).normalized()
		material.set_shader_parameter("elbow",elbow)
		material.set_shader_parameter("cuff",end)
		material.set_shader_parameter("start_axis",radial)
		material.set_shader_parameter("end_axis",Quaternion(axis,wrist)*radial)
		material.set_shader_parameter("bend",clampf(1.-axis.dot(wrist),.0,1.6))
		material.set_shader_parameter("gravity",shoulder.global_basis.inverse().y.normalized())
	var blink:=maxf(exp(-pow(absf(age-1.35)/.083,2.)),exp(-pow(absf(age-4.52)/.067,2.)))
	for lid in lashes:
		lid.scale.y=1.-.922*blink

# Horizontal sections from the chin to the crown. Front faces local +Z.
# Width, front and nape vary separately to keep the jaw clear in profile.
const RINGS: Array[Vector4]=[
	Vector4(-.008,.004,.068,.035),Vector4(-.006,.023,.086,.007),
	Vector4(.001,.039,.094,-.015),Vector4(.008,.054,.096,-.039),
	Vector4(.015,.063,.094,-.054),Vector4(.019,.066,.095,-.061),
	Vector4(.022,.068,.096,-.065),Vector4(.024,.0693,.0966,-.068),
	Vector4(.027,.071,.097,-.0715),Vector4(.030,.073,.097,-.075),
	Vector4(.035,.076,.097,-.079),Vector4(.04,.079,.097,-.082),
	Vector4(.043,.081,.098,-.084),Vector4(.046,.082,.098,-.085),
	Vector4(.05,.083,.098,-.086),Vector4(.054,.084,.098,-.087),
	Vector4(.059,.085,.098,-.089),Vector4(.065,.086,.098,-.091),
	Vector4(.069,.086,.097,-.092),Vector4(.073,.086,.097,-.093),
	Vector4(.077,.086,.097,-.094),Vector4(.081,.085,.098,-.095),
	Vector4(.085,.085,.099,-.096),Vector4(.091,.085,.100,-.097),
	Vector4(.102,.086,.101,-.099),Vector4(.114,.087,.099,-.10),
	Vector4(.128,.085,.094,-.098),Vector4(.147,.079,.085,-.094),
	Vector4(.163,.072,.071,-.086),Vector4(.182,.057,.054,-.069),
	Vector4(.194,.041,.037,-.051),Vector4(.202,.019,.018,-.031),
	Vector4(.204,.001,-.003,-.004)]

static func _soft(v:float) -> float:
	return exp(-v*v)

static func _feature(x:float,y:float) -> float:
	var nose:=_soft(x/.0097)*(.0147*_soft((y-.05)/.009)+.0073*_soft((y-.065)/.026))
	nose+=.005*_soft((absf(x)-.0094)/.005)*_soft((y-.046)/.0042)
	var cheek:=.0052*_soft((absf(x)-.044)/.022)*_soft((y-.055)/.018)
	var socket:=.0046*_soft((absf(x)-.034)/.018)*_soft((y-.074)/.009)
	var lip:=.0049*_soft(x/.015)*(_soft((y-.028)/.0038)+.65*_soft((y-.022)/.0026))
	return nose+cheek+lip-socket

static func _point(section:Vector4,a:float) -> Vector3:
	var y:=section.x
	var x:=sin(a)*section.y
	var z:=cos(a)
	if z>.0:
		# A flatter face plane, rounder cheeks and a short nose bridge.
		z=pow(maxf(.0,1.-pow(absf(sin(a)),2.53)),1./2.53)
	var depth:=lerpf(section.w,section.z,.5+.5*z)
	var jaw:=.012*(1.-smoothstep(.0,.06,y))*(1.-smoothstep(.0,.09,depth))
	return Vector3(x,y+jaw,depth+_feature(x,y)*smoothstep(.05,.75,z))

static func _front(x:float,y:float,lift:=.0) -> Vector3:
	for i in range(1,RINGS.size()):
		if RINGS[i].x>=y:
			var r:=RINGS[i-1].lerp(RINGS[i],inverse_lerp(RINGS[i-1].x,RINGS[i].x,y))
			return _point(r,asin(clampf(x/r.y,-.999,.999)))+Vector3.BACK*lift
	return Vector3.ZERO

static func _skin(f:Kit) -> void:
	const N:=72
	for i in RINGS.size():
		var r:=RINGS[i]
		var l:=RINGS[maxi(i-1,0)]
		var h:=RINGS[mini(i+1,RINGS.size()-1)]
		for j in N+1:
			var a:=TAU*float(j)/N
			var p:=_point(r,a)
			var dx:=_point(r,a+.004)-_point(r,a-.004)
			var dy:=_point(h,a)-_point(l,a)
			var n:=dx.cross(dy).normalized()
			if p.y<.064:
				# A gradually changing jaw plane beneath the cheek. Keep the
				# steeper lip and nostril normals in the centre of the face.
				var cheek:=Vector3(p.x,(p.y-.058)*.98,p.z-.011).normalized()
				n=n.lerp(cheek,.77*(1.-smoothstep(.036,.064,p.y))*(1.-smoothstep(.068,.096,p.z))).normalized()
			var side:=absf(p.x)
			var tint:=CHEEK.lerp(Color("bf7c56"),.75*smoothstep(.02,.073,p.y))
			if p.z>.04:
				var flush:=_soft((side-.047)/.021)*_soft((p.y-.054)/.014)
				var shade:=_soft((side-.034)/.021)*_soft((p.y-.08)/.01)
				tint=tint.lerp(Color("b95742"),.65*flush).darkened(shade*.18)
				tint=tint.lerp(LIP,.84*_soft(side/.017)*_soft((p.y-.025)/.0041))
				tint=tint.darkened(.18*_soft((p.y-.039)/.004)*_soft(side/.012))
			tint=tint.darkened(.25*smoothstep(.102,.136,p.y))
			var at:=f.verts.size()
			f.point(p,n,tint,Vector2(p.x,p.y))
			if i and j:f.indices(at-N-2,at-N-1,at,at-1)

static func _suture(face: Kit,path: PackedVector3Array, radius: float,colour: Color) -> void:
	for i in range(1,path.size()):
		var t:=float(i-1)/(path.size()-1)
		var u:=float(i)/(path.size()-1)
		var taper:=.16+.84*pow(maxf(.0,sin(PI*t)),.49)
		var end:=.16+.84*pow(maxf(.0,sin(PI*u)),.49)
		face.rod(path[i-1],path[i],radius*taper,radius*end,colour,8,false)

const EYE := .073

func portrait(pivot: Node3D) -> void:
	var face:=Kit.new()
	_skin(face)
	var eyes:=Kit.pivot(pivot,"Lids",Vector3.UP*EYE)
	lashes.append(eyes)
	var lids:=Kit.new()
	var lips:=PackedVector3Array()
	for i in 15:
		var u:=(i-7.)/7.
		lips.append(_front(.019*u,.0246+.0032*u*u+.0006*u,.00065))
	_suture(face,lips,.00123,Color("532321"))
	for side in [-1.,1.]:
		_eye(lids,side)
		var brow:=PackedVector3Array()
		for i in 10:
			var u:=i/9.
			brow.append(_front(side*(.015+.036*u),.087+.0047*sin(u*2.8)+.0004*u,.00054))
		_suture(face,brow,.00212,Color("4a2520"))
		face.oval(_front(.0076*side,.044,.00032),Vector3(.00245,.0011,.00128),Color("793c30"))
		var base:=Vector3(.084*side,.060,.0001)
		var tilt:=Basis(Vector3.BACK,-.223*side)
		face.oval(base,Vector3(.0123,.0201,.0146),CHEEK,tilt)
		face.oval(base+Vector3(.0085*side,.001,.003),Vector3(.0042,.0123,.0085),Color("995139"),tilt)
		face.oval(base+Vector3(.0067*side,-.004,.009),Vector3(.0042,.005,.0046),CHEEK)
	var skin:=ShaderMaterial.new()
	skin.shader=PORTRAIT
	face.attach(pivot,"Portrait",skin)
	lids.attach(eyes,"Glance",skin)
	_hair(pivot)

# Both corners and the upper lid meet the face. Keep the glint tucked
# below the lid when the visitor glances from the rope to the paper.
static func _eye(f:Kit,side:float) -> void:
	const S:=22
	var arc:=PackedVector3Array()
	for i in 9:
		for j in S+1:
			var u:=2.*j/S-1.
			var v:=i*.25-1.
			var x:=.033*side+.013*u
			var corner:=.0014*u*side
			var width:=sqrt(maxf(.0,1.-u*u))
			var y:=EYE+corner+(.001+v*.00514)*width
			var p:=_front(x,y,.00114+.00214*width*(1.-v*v))-Vector3.UP*EYE
			var iris:=Vector2(u*2.02,(p.y-.0018)/.0066)
			var ink:=Color("261719").lerp(Color("58291d"),smoothstep(.19,.87,iris.length()))
			var c:=ink.lerp(Color("d4ae90"),smoothstep(.87,1.1,iris.length()))
			c=c.darkened(maxf(.0,v)*.36)
			c=c.lerp(Color("fbe6c0"),.92*_soft(iris.distance_to(Vector2(-.29,.26))/.199))
			var k:=f.verts.size()
			f.point(p,Vector3(x*4.7,v*.3,1.).normalized(),c,Vector2(x,y))
			if i and j:f.indices(k-S-2,k-S-1,k,k-1)
			if i==8:arc.append(p)
	_suture(f,arc,.00126,HAIR)

# A swept fringe with a low nape. Tie the two twists at the roots
# instead of intersecting the crown with a separate sphere.
static func _strand(a:float,t:float) -> Vector3:
	var nape:=smoothstep(.96,2.94,absf(a))
	var part:=.018*_soft((a-.57)/.21)
	var wisps:=.0032*sin(13.*a)+.0018*sin(23.*a)
	var fringe:=.103+part-.011*cos(a*3.6-1.3)+wisps
	var edge:=lerpf(fringe,.012,nape)
	var b:=lerpf(asin((edge-.101)/.131),1.569,t)
	var sweep:=a-(.197+.11*sin(a))*sin(t*PI)
	var lock:=.0013*sin(a*17.+.96*sin(t*3.))+.0011*cos(a*29.-t*3.)
	var r:=cos(b)*(.982+.018*smoothstep(.0,.089,t)+lock)
	return Vector3(.099*r*sin(sweep),.101+.131*sin(b),-.004+.117*r*cos(sweep))

static func _hair(parent:Node3D) -> void:
	var hair:=Kit.new()
	const N:=96
	const ROWS:=18
	for i in range(-1,ROWS+1):
		var t:=maxf(.0,i/float(ROWS))
		for j in N+1:
			var a:=TAU*(j/float(N)-.5)
			var p:=_strand(a,t)
			var tangent:=_strand(a+.002,t)-_strand(a-.002,t)
			var stem:=_strand(a,t+.00041)-_strand(a,t-.00041)
			var normal:=tangent.cross(stem).normalized()
			if i==-1:p=p.lerp(Vector3(0.,.102,-.005),.295)
			var tint:=HAIR.lerp(Color("372525"),.23+.136*sin(17.*a)+.091*cos(29.*a-t*3.))
			tint=tint.darkened(.42*(1.-smoothstep(.0,.22,t)))
			var k:=hair.verts.size()
			hair.point(p,normal,tint,Vector2(a,t))
			if i>=0 and j:hair.indices(k-N-2,k-N-1,k,k-1)
	for side in [-1.,1.]:
		var temple:=Vector3(.079*side,.094,.043)
		hair.loft([Vector3(.001,-.036,.001),Vector3(.008,-.018,.012),
			Vector3(.014,.011,.018),Vector3(.018,.021,.024),Vector3(.002,.054,.002)],
			temple,HAIR,Basis(Vector3.RIGHT,-.121),.043,18)
		var tie:=Vector3(.071*side,.135,-.072)
		var axis:=Vector3(.75*side,.31,-.573).normalized()
		var ring:=Basis(Quaternion(Vector3.BACK,axis))
		var center:=tie+axis*.019
		hair.oval(center,Vector3(.032,.038,.031),HAIR,ring,24)
		for i in 5:
			hair.oval(center+ring*Vector3(.016*cos(i*TAU/5.),.017*sin(i*TAU/5.),.0),
				Vector3(.018,.021,.025),Color("2d1e1c"),ring*Basis(Vector3.BACK,i*.95),16)
		hair.ring(tie,.029,.0043,RIBBON,ring)
		hair.ring(tie+axis*.0056,.031,.003,Color("c74a2e"),ring)
		var pin:=tie+Vector3(.022*side,-.014,.008)
		hair.oval(pin,Vector3(.007,.009,.007),RIBBON)
		for i in 2:
			var tail:=pin+Vector3(side*(.008-.013*i),-.044+i*.012,-.02-i*.012)
			hair.rod(pin,tail,.0043,.0025,RIBBON,8)
			hair.oval(tail,Vector3.ONE*.0037,Color("c79047"))
	hair.attach(parent,"Buns",Kit.finish(.061))

# An ordinary ochre field jacket. The flattened hood opens into a lined
# collar. Both edges meet the zip. Reuse the sleeve dye at the hem.
const JACKET: Array[Vector3]=[
	Vector3(.125,-.049,.093),Vector3(.153,-.048,.123),Vector3(.156,-.028,.125),
	Vector3(.162,-.021,.128),Vector3(.166,.004,.129),Vector3(.166,.023,.128),
	Vector3(.155,.071,.124),Vector3(.15,.089,.125),Vector3(.149,.123,.119),
	Vector3(.148,.16,.121),Vector3(.15,.195,.12),Vector3(.157,.248,.117),
	Vector3(.159,.271,.113),Vector3(.152,.292,.108),Vector3(.14,.306,.104),
	Vector3(.112,.319,.093),Vector3(.08,.333,.081),Vector3(.055,.341,.068),
	Vector3(.042,.34,.039)]

static func _coat(row:Vector3,a:float) -> Vector3:
	var y:=row.y
	var fold:=sin(8.*a+15.*y)+.48*sin(13.*a-5.*y)
	var tuck:=.0035*(sin(a*4.+y*131.)+.76*sin(a*3.-y*91.))*_soft((y-.066)/.061)
	var ripple:=.00346*fold+tuck
	return Vector3((row.x+ripple)*sin(a),y,(row.z+ripple)*cos(a))

static func jacket(body:Node3D) -> void:
	var k:=Kit.new()
	const SIDES:=48
	var zip:=PackedVector3Array()
	for i in JACKET.size():
		var ring:=JACKET[i]
		if i>0 and i<17:zip.append(_coat(ring,.0)+Vector3.BACK*.002)
		for j in SIDES+1:
			var a:=TAU*j/SIDES
			var u:=_coat(ring,a+.002)-_coat(ring,a-.002)
			var v:=_coat(JACKET[mini(i+1,JACKET.size()-1)],a)-_coat(JACKET[maxi(0,i-1)],a)
			var c:=CUFF if i<=2 else OCHRE
			c=c.darkened(.24*_soft((ring.y-.314)/.056)+.18*_soft((ring.y-.089)/.013))
			var first:=k.verts.size()
			k.point(_coat(ring,a),u.cross(v).normalized(),c,Vector2(a,ring.y))
			if i and j:k.indices(first-SIDES-2,first-SIDES-1,first,first-1)
	k.cord(zip,.0055,WELT)
	k.cord(_offset(zip,Vector3(.002,.0,.0043)),.0017,INNER)
	k.rod(zip[12],zip[12]+Vector3(.0,-.032,.012),.0055,.0047,Color("4d3629"),10)
	k.ring(zip[12]+Vector3(.0,-.035,.012),.0054,.0022,Color("ad804a"))
	k.rod(Vector3(0,.3,0),Vector3(0,.421,-.008),.05,.045,Color("925638"),22)
	k.loft([Vector3(.087,.294,.077),Vector3(.079,.327,.077),Vector3(.065,.349,.063),
		Vector3(.06,.36,.059),Vector3(.058,.362,.052),Vector3(.044,.355,.039)],
		Vector3.ZERO,INNER,Basis.IDENTITY,.044,32)
	_hood(k)
	for side in [-1.,1.]:
		var pocket:=PackedVector3Array()
		for i in range(4,11):
			var a:float=side*(.324+.086*(i-4))
			var p:=_coat(JACKET[i],a)
			pocket.append(p+Vector3(sin(a),0,cos(a))*.0014)
		k.cord(pocket,.0048,CUFF)
		k.cord(_offset(pocket,Vector3(.005*side,.0,.0022)),.002,Color("d89442"))
		var tie:=Vector3(side*.072,.295,.097)
		k.rod(tie+Vector3(.0,.0,-.018),tie,.0064,.006,Color("856748"))
		var tip:=tie+Vector3(.009*side,-.057,.012)
		k.cord([tie,tie+Vector3(side*.002,-.024,.014),tip],.0026,INNER)
		k.rod(tip,tip+Vector3.DOWN*.013,.0039,.0036,Color("563429"))
	k.attach(body,"Cotton",Kit.finish(.081))

static func _offset(p:PackedVector3Array,d:Vector3) -> PackedVector3Array:
	var result:=PackedVector3Array()
	for v in p:result.append(v+d)
	return result

static func _hood(k:Kit) -> void:
	const SPAN:=40
	# A hanging crescent, folded upwards twice along the neck.
	var seam:=PackedVector3Array()
	var edge:=PackedVector3Array()
	var middle:=PackedVector3Array()
	for i in 14:
		var b:=TAU*i/13.
		for j in SPAN+1:
			var a:=lerpf(.417,TAU-.417,float(j)/SPAN)
			var rear:=(1.-cos(a))*.5
			var r:=.093+.011*rear+(.014+.046*rear)*cos(b)
			var h:=.311+.018*sin(b)-.046*rear+sin(b)*(.01+.055*rear)
			var p:=Vector3(r*sin(a),h,(r+.048*rear)*cos(a))
			var n:=Vector3(sin(a)*cos(b),sin(b),cos(a)*cos(b)).normalized()
			if i==2:seam.append(p)
			if i==4:edge.append(p)
			if j==SPAN/2 and i<6:middle.append(p)
			var tint:=OCHRE.lerp(INNER,.28*smoothstep(.3,.93,sin(b)))
			if i>4 and i<9:tint=tint.darkened(.44)
			var first:=k.verts.size()
			k.point(p,n,tint,Vector2(a,b))
			if i and j:k.indices(first-SPAN-2,first-SPAN-1,first,first-1)
	k.cord(seam,.0027,CUFF)
	k.cord(edge,.0044,INNER)
	k.cord(middle,.0021,CUFF)
