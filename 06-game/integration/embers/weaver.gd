extends "res://integration/doorway/figure.gd"
## Tailoring for the working weaver, in the existing Spine frame.
## Rows are sewn once. All movement, including the reverse, comes from the
## same body and shoulders that hold the live textile.
const COAT = preload("res://integration/embers/weaver_coat.gdshader")
# Height, half breadth, depth radius and forward offset in metres.
const CUT: Array[Vector4] = [
	Vector4(-.018,.182,.143,.003),Vector4(.036,.172,.135,.003),
	Vector4(.091,.176,.134,.004),Vector4(.148,.18,.137,.005),
	Vector4(.206,.191,.139,.007),Vector4(.271,.202,.141,.012),
	Vector4(.325,.211,.142,.012),Vector4(.381,.219,.135,.006),
	Vector4(.422,.224,.124,.001),Vector4(.453,.216,.116,-.003),
	Vector4(.481,.194,.107,-.006),Vector4(.504,.152,.10,-.007),
	Vector4(.518,.113,.091,-.007),Vector4(.531,.082,.077,-.008),
	Vector4(.541,.06,.059,-.009),Vector4(.549,.045,.042,-.009)]
# The hidden end begins underneath the top edge. Both sides join at the
# centre back. The outer leaf continues all the way under the belt.
const BINDING: Array[Vector2] = [
	Vector2(.006,.341),Vector2(-.179,.383),Vector2(-.336,.433),
	Vector2(-.49,.478),Vector2(-.812,.5),Vector2(-1.31,.51),
	Vector2(-2.04,.517),Vector2(-2.68,.519),Vector2(-PI,.519),
	Vector2(-3.60,.519),Vector2(-4.24,.517),Vector2(-4.97,.51),
	Vector2(-5.47,.5),Vector2(-5.79,.478),Vector2(-5.938,.434),
	Vector2(-6.09,.391),Vector2(-6.277,.341),Vector2(-6.512,.298),
	Vector2(-6.808,.247),Vector2(-7.082,.21),Vector2(-7.33,.177),
	Vector2(-7.54,.138),Vector2(-7.64,.095),Vector2(-7.66,.035)]
const TAFFETA := Color(0.,.0,.0)
const FACING := Color(.33,.0,.0)
const BELT := Color(.66,.0,.0)

static func _fold(x: float) -> float:
	return exp(-x*x)

static func _section(y: float) -> Vector4:
	for i in range(1,CUT.size()):
		if CUT[i].x>=y:
			# Rows crowd together over the shoulder. Interpolate in metres so
			# the normal carrying the binding doesn't jump between two rows.
			var a := CUT[i-1]
			var b := CUT[i]
			var l := CUT[maxi(0,i-2)]
			var r := CUT[mini(CUT.size()-1,i+1)]
			var t := inverse_lerp(a.x,b.x,y)
			var da := (b-l)*((b.x-a.x)/(b.x-l.x))
			var db := (r-a)*((b.x-a.x)/(r.x-a.x))
			return a.lerp(b,t*t*(3.-2.*t))+(da*(1.-t)-db*t)*(t*(1.-t))
	return CUT.back()

static func _cloth(a: float, y: float, row: Vector4) -> Vector3:
	# Gravity gathers the jacket above the belt. The diagonal drag folds
	# originate under the sleeve and fade before reaching the throat.
	var x := sin(a)
	var z := cos(a)
	var lengthwise := .0031*sin(a*10.-3.4*y+.34*sin(5.*a+3.*y))+.0013*sin(a*17.+6.*y)
	var gathering := .0043*sin(a*15.+1.4*sin(a*3.+7.*y))*_fold((y-.104)/.092)
	var bias := y+.078*x-.088*absf(x)
	var tension := .0051*_fold((bias-.188)/.029)-.0038*_fold((bias-.151)/.019)
	tension += .0035*_fold((bias-.099)/.014)-.0027*_fold((bias-.082)/.016)
	var ripple := (lengthwise+gathering+tension*smoothstep(-.1,.83,z))*(1.-smoothstep(.4,.517,y))
	return Vector3(x*(row.y+ripple),y,row.w+z*(row.z+ripple))

static func _point(uv: Vector2) -> Vector3:
	return _cloth(uv.x,uv.y,_section(uv.y))

# Share both the topology and the edge normals at the seam. For the lapels,
# keep the rolled outer edges separate instead of joining their underside.
static func _finish(k: K, first: int, columns: int, closed: bool) -> void:
	var stride := columns+1
	var rows := (k.verts.size()-first)/stride
	for j in rows:
		for i in stride:
			var here := first+j*stride+i
			var a := here-1 if i else (here+columns-1 if closed else here)
			var b := here+1 if i!=columns else (here-columns+1 if closed else here)
			var below := here-stride if j else here
			var above := here+stride if j<rows-1 else here
			k.normals[here] = (k.verts[b]-k.verts[a]).cross(k.verts[above]-k.verts[below]).normalized()
			if i and j:
				k.indices(here-stride-1,here-stride,here,here-1)

static func _jacket(k: K) -> void:
	const N := 96
	var start := k.verts.size()
	for j in 58:
		var y := lerpf(-.018,.549,1.-pow(1.-j/57.,1.24))
		var r := _section(y)
		for i in N+1:
			var a := TAU*(float(i)/N-.5)
			k.point(_cloth(a,y,r),Vector3.UP,TAFFETA,Vector2(.169*a,y))
	_finish(k,start,N,true)

static func _seam(t: float) -> Vector2:
	var i := clampi(floori(t),0,BINDING.size()-2)
	return BINDING[i].cubic_interpolate(BINDING[i+1],BINDING[maxi(0,i-1)],BINDING[mini(BINDING.size()-1,i+2)],t-i)

static func _lapels(k: K) -> void:
	const EDGE := [-1.,-.98,-.926,-.817,-.66,-.4,-.16,.1,.35,.62,.818,.926,.98,1.]
	var start := k.verts.size()
	var distance := .0
	var previous := _point(BINDING[0])
	for j in (BINDING.size()-1)*6+1:
		var t := j/6.
		var uv := _seam(t)
		var centre := _point(uv)
		distance += centre.distance_to(previous)
		previous = centre
		# Convert a physical strip width to angular and vertical offsets.
		# Using both derivatives keeps the band flat on the sloping shoulder.
		var dx := (_point(uv+Vector2(.002,0))-_point(uv-Vector2(.002,0)))/.004
		var dy := (_point(uv+Vector2(0,.0005))-_point(uv-Vector2(0,.0005)))/.001
		var normal := dx.cross(dy).normalized()
		var along := _point(_seam(t+.01))-_point(_seam(t-.01))
		var across := along.cross(normal).normalized()
		var offset := Vector2(across.cross(dy).dot(normal),dx.cross(across).dot(normal))/dx.cross(dy).length()
		var folded := smoothstep(13.,16.,t)*(1.-smoothstep(16.,18.,t))
		var width := .0218-.003*smoothstep(.443,.516,uv.y)
		for edge: float in EDGE:
			var p := _point(uv+offset*edge*width)
			var roll := .0023*sqrt(maxf(0.,1.-edge*edge))-.0047*smoothstep(.926,1.,absf(edge))
			var lift := .0037+folded*.0067+roll+.00058*cos(63.*distance-1.77*edge)
			k.point(p+normal*lift,normal,FACING,Vector2(.5+.5*edge,distance))
	_finish(k,start,EDGE.size()-1,false)

static func _sash(k: K) -> void:
	const N := 96
	const ROW := [-.021,-.019,-.016,-.008,.005,.018,.031,.046,.058,.067,.071,.073]
	var start := k.verts.size()
	for y: float in ROW:
		var v := inverse_lerp(-.021,.073,y)
		for i in N+1:
			var a := TAU*(float(i)/N-.5)
			var lip := -.0022*smoothstep(.903,1.,absf(v*2.-1.))
			var ridge := .0019*sin(12.*v+.76*cos(3.*a))+.001*sin(7.*a-2.1*v)+lip
			var h := y+.0042*sin(a+.19)+.0017*sin(3.*a-4.*v)
			var p := Vector3((.21-.016*v+ridge)*sin(a),h,(.174-.017*v+ridge)*cos(a))
			k.point(p,Vector3.UP,BELT,Vector2(v,.188*a))
	_finish(k,start,N,true)

func _dress(_woman: bool, _split: bool, _coat: Color, _sash_color: Color, _skin: Color) -> void:
	var k := K.new()
	_jacket(k)
	_lapels(k)
	_sash(k)
	k.loft([Vector3(.076,.48,.07),Vector3(.059,.531,.058),Vector3(.053,.566,.054),
		Vector3(.058,.597,.058),Vector3(.063,.636,.061)],Vector3(.0,.0,-.008),Color.WHITE,Basis.IDENTITY,0.,36)
	var dye := ShaderMaterial.new()
	dye.shader = COAT
	k.attach(body,"Robe",dye)

const Portrait = preload("res://integration/embers/weaver_head.gd")
var expression: ShaderMaterial

func _profile(_woman: bool, _guard: bool, _coat: Color, _band: Color, _face: Color, _hair: Color) -> void:
	expression = Portrait.install(head)

static func _lid(time: float, close: float) -> float:
	return smoothstep(close-.063,close,time)*(1.-smoothstep(close+.014,close+.128,time))

func attend(scene: String, seconds: float, remembered: bool, folded: float, visitor: Vector3) -> void:
	var lids := .0
	var speech := .0
	var worry := .0
	var iris := Vector2.ZERO
	if scene=="wake":
		# Her greeting falls between the first breath and the cup sound.
		var greet := smoothstep(.07,.61,seconds)*(1.-smoothstep(1.56,2.58,seconds))
		var part := smoothstep(1.56,2.61,seconds)*(1.-smoothstep(2.71,3.38,seconds))
		head.rotation.x += -.15*greet+.049*part
		head.rotation.y += .254*greet-.373*part
		iris = Vector2(.193*greet-.284*part,.091*greet-.104*part)
		lids = _lid(seconds,.305)+_lid(seconds,1.889)
		for beat: float in [.69,.906,1.268,1.52,1.733,2.017,2.239]:
			speech += _fold((seconds-beat)/.088)
	elif remembered:
		worry = smoothstep(.59,1.88,seconds)*(1.-folded)
		lids = _lid(seconds,1.04)+_lid(seconds,3.65)
		var press := smoothstep(2.486,3.739,seconds)
		iris = Vector2(-.21*worry,-.123*worry-.312*press)
	elif scene=="search":
		# Turn towards the listener only while they're in front of her.
		var d := to_local(visitor)-Vector3(0.,1.556,.081)
		var look := smoothstep(.0,.67,d.normalized().z)*(1.-smoothstep(1.39,3.26,d.length()))
		var yaw := clampf(atan2(d.x,d.z),-.519,.519)*look
		var pitch := clampf(atan2(d.y,Vector2(d.x,d.z).length()),-.127,.295)*look
		head.rotation.x -= .086*look+pitch*.78
		head.rotation.y += yaw*.894
		iris = Vector2(yaw*.4,pitch*.69)
		lids = _lid(fposmod(seconds,3.923),2.81)
	expression.set_shader_parameter("glance",iris)
	expression.set_shader_parameter("blink",lids)
	expression.set_shader_parameter("speak",speech)
	expression.set_shader_parameter("worry",worry)
