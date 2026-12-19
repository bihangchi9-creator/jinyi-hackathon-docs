extends RefCounted
## An old cypress grows several leaders instead of one tapered, straight top.
## Every spray attaches to a particular limb. Only the terminal scales are cutouts.
const BranchMesh = preload("res://world/flora/branch_mesh.gd")
const UP := Vector3.UP
const GOLDEN_ANGLE := 2.39996323
var _rng := RandomNumberGenerator.new()
var _wood := BranchMesh.new()
var _green := BranchMesh.new()
var _amber := false
var _twist := 0.0
var _crown_width := 1.0
var _height := 14.0
var _sprout := RandomNumberGenerator.new()
var _trunk := PackedVector3Array()
var _base_radius := .58
var _profile := PackedFloat32Array()
var _grain := 0.
var _spine:=PackedVector4Array()

func build(index: int, bark: ShaderMaterial, leaves: ShaderMaterial) -> ArrayMesh:
	var overhang := 0
	if index == 7 or index == 8:
		overhang = 1 if index == 7 else -1
		index = 0 if index == 7 else 2
	_rng.seed = 6630 + index*487
	_sprout.seed = 1800 + index*74
	_amber = index >= 5
	_height = 14.3 + _f(-2.1, 2.8)
	_base_radius = .42 if _amber else .60
	_twist = _f(.12, .30) * (-1.0 if index % 2 else 1.0)
	_crown_width = 1.14 if _amber else _f(.84, 1.18)
	_stem()
	_toes()
	_leader(_trunk[6], 0., 1., 10, true)
	var offset := _f(0., TAU)
	for side in 2:
		var start := _trunk[_rng.randi_range(4, 6)]
		var az := offset + PI * side + _f(-.6, .6)
		_leader(start, az, _f(.55, .85), _rng.randi_range(4, 6), false)
	if overhang:
		_bough(overhang)
	var result := ArrayMesh.new()
	result.set_meta(&"leader",_spine)
	_wood.add_surface(result, bark)
	_green.add_surface(result, leaves)
	return result

func _f(a: float, b: float) -> float:
	return _rng.randf_range(a,b)

func _horiz(dir: float) -> Vector3:
	return Vector3(cos(dir),0.,sin(dir))

func _stem() -> void:
	var lean := _horiz(_f(0,TAU)) * _f(.18,.61)
	var twist := _horiz(_f(0,TAU)) * .085
	var top := _f(3.95,5.15)
	for y: float in [-.94, -.05, .38, 1.13, 2.21, 3.12, top]:
		var f := maxf(0.0, y/top)
		_trunk.append(UP * y + lean*f*f + twist*sin(TAU*f))
	var ratios := PackedFloat32Array([1.38, 1.33, 1.12, .95, .85, .78, .65])
	for k in ratios.size():
		ratios[k] *= _base_radius
	_grain = _f(0.,TAU)
	_profile = ratios
	# Exposed storm stubs below the first living branches.
	for i in _rng.randi_range(2,4):
		var p := _trunk[4].lerp(_trunk[5],_f(.47,1.0))
		var n := _horiz(i*GOLDEN_ANGLE+_f(-.41,.41))
		var q := p + n*_f(.46,.81) + UP*_f(.28,.76)
		var t := q + (n+UP*_f(-.56,.78))*_f(.16,.38)
		if i > 1:
			continue
		var fin := t+n*.18 + UP*.05
		_wood.wood([p,p.lerp(q,.61)+UP*.045,q,t,fin],[.128,.091,.046,.015,.002],8,.15,.15,1.,2)
		var v := n.rotated(UP,.64)
		_wood.wood([q, q+v*.28+UP*.13, q+v*.42+UP*.39], [.037,.018,.002],6,.14,.13,1.,2)

func _toes() -> void:
	for i in 10:
		var angle := (i + _f(-.34,.34)) * TAU / 10.
		var dir := _horiz(angle)
		var perp := _horiz(angle+PI*.5)
		var toe := _f(1.29,2.17)
		var heel := _trunk[3] + dir * _base_radius*.55 + UP*_f(-.48,.33)
		var foot := dir * _base_radius*1.18 + perp * _f(-.21,.21) + UP*.15
		var tip := dir * toe + perp * _f(-.43,.43)
		var p := foot.lerp(tip,.54) + UP*_f(-.14,.016)
		_wood.wood([heel,foot,p,tip-UP*.175,tip+dir*.22-UP*.42],[.27,.235,.124,.063,.012],8,.64,.34,angle,2)
		var branch := p + perp * _f(-.69,.69) + dir*.42 - UP*.115
		_wood.wood([p,branch,branch+dir*.52-UP*.54],[.088,.047,.01],6,.53,.00,angle,2)

func _bough(sign_x: int) -> void:
	# The two old leaders flanking the entry have open-grown, lateral limbs.
	var right := sign_x < 0
	var p := _trunk[5]
	var reach := 3.27 if right else 1.97
	var out := Vector3(sign_x, .0, -.10 if right else -.33)
	var arm := out * reach
	var q := p + arm*.19 + UP*.48
	var r := p + arm*.42 + UP*(.61 if right else .53) + Vector3.BACK*.27
	var s := p + arm*.71 + UP*(1.04 if right else .69) - Vector3.BACK*.18
	var tip := p + arm + UP*(1.75 if right else .99)
	_wood.wood([p,q,r,s,tip], [.205,.154,.136,.091,.027],16,.24,.61,.2,1)
	var nodes := PackedVector3Array([p,q,r,s,tip])
	for i in range(2,14,2):
		var t := float(i)/14.
		var start := nodes[int(t*4.)].lerp(nodes[int(t*4.)+1],fmod(t*4.,1.))
		var cross := Vector3.BACK * _f(.59,1.53) * (1.0 if i%4 else -1.0)
		var flank := start + out*_f(.21,.85) + cross + UP*_f(.02,.39)
		var bend := start.lerp(flank,.65) - UP*.165 + out*.23
		_wood.wood([start,bend,flank], [.068,.037,.010],8,.11,.11,1.,2)
		_whorl(start,bend,flank)
		for j in 3:
			var v := bend.lerp(flank,j*.29)
			var spray := out*_f(.22,1.11) + UP*_f(.06,.87) + cross*_f(-.5,.74)
			_fan(v,spray,.99,0)
		_green.spray(bend, out*_f(.57,1.06) - UP*_f(.18,.48), cross.normalized()*.63+UP*.43, UP*.14, Color(.73,.76,.65), 2, 1)
	for j in 5:
		var d := out*_f(.33,.89)+UP*_f(.39,1.18) + Vector3.BACK*_f(-1.,1.)
		_fan(tip,d,.91,0)

func _whorl(base: Vector3, bend: Vector3, tip: Vector3) -> void:
	var along := (tip-base).normalized()
	var across := along.cross(UP).normalized()
	var elbow := base.lerp(bend,.76)
	for i in 4:
		var p := elbow.lerp(tip,i*.25)
		var side := across * _sprout.randf_range(.11,.31) * (1. if i%2 else -1.)
		var turn := p + side + along*.16 - UP*.14
		var q := turn + side*.62 + along*_sprout.randf_range(-.09,.15) - UP*.12
		var end := q + (side+along)*.095 - UP*_sprout.randf_range(.08,.23)
		_wood.wood([p,turn,q,end],[.013,.008,.006,.001],6,.18,.0,.09,2)
		_wood.wood([turn,turn+along*.12-UP*.11,turn+along*.14-UP*.23],[.006,.003,.001],6,.0,.0,.09,2)
		if i % 2:
			var small := along*.21 + side*1.33 - UP*.21
			_green.spray(turn,small,across*.16+UP*.31,UP*.044,Color(.68,.73,.68),2,1)

func _leader(start: Vector3, angle: float, fraction: float, count: int, primary: bool) -> void:
	var path := PackedVector3Array()
	var thick := PackedFloat32Array()
	var radius := _base_radius * (.65 if primary else _f(.36,.51))
	var vertical := (_height-start.y)*fraction
	var reach := _f(.7,1.85) if primary else _f(1.55,2.82)
	var dir := _horiz(angle) * reach
	var wobble := _horiz(angle+PI*.5)
	var phase := _f(0.,TAU)
	var rot := angle if not primary else _f(0.,TAU)
	for i in count+1:
		var t := float(i) / count
		var arm := dir * pow(t,.74) + wobble * (sin(phase+7.*t)-sin(phase))*.34
		var p := start + UP*vertical*t + arm
		if i > 0:
			p += _horiz(_f(0.,TAU))*_f(.05,.24)
		path.append(p if i > 0 or primary else p - UP*.11)
		thick.append(radius*pow(1.-t,.84)+.026)
	if primary:
		# One continuous spline from the roots to the top. A separate open
		# cylinder here would leave a hard horizontal seam at eye level.
		var entire := _trunk.duplicate()
		var profile := _profile.duplicate()
		entire.append_array(path.slice(1))
		profile.append_array(thick.slice(1))
		# Reuse the exact bends and radii of this trunk for the ascent.
		# These samples are shared by every occurrence of the mesh.
		for k in entire.size():
			var point:=entire[k]
			_spine.append(Vector4(point.x,point.y,point.z,profile[k]))
		_wood.wood(entire,profile,32,_twist,.82,_grain,0)
	else:
		thick[0] *= .60
		_wood.wood(path,thick,8,_twist,.44,phase,0)
	for i in count:
		var t := float(i) / count
		var width := (1.62 + 2.29 * sin((t+.25)*PI*.74)) * _crown_width
		if not primary:
			width = (1.62 + .85*sin(t*PI)) * _crown_width
		var azimuth := rot + i*GOLDEN_ANGLE + _f(-.6,.6)
		if not primary:
			azimuth = rot + 1.48*sin(i*GOLDEN_ANGLE+.8)
		var length := width * _f(.67,1.13)
		var rise := _f(.14,1.42) + t*.77 + (1.25 if _amber else 0.)
		var where := path[i].lerp(path[i+1], _f(.0,.52))
		_limb(where, azimuth, length, rise, minf(.18, thick[i]*.63), t)
	for j in 3:
		_fan(path[-2], UP * _f(1.6,2.4) + _horiz(j*2.1)*_f(.64,1.55), 1.0, 0)

func _limb(p: Vector3, angle: float, length: float, rise: float, radius: float, level: float) -> void:
	var arm := _horiz(angle)*length
	var sway := _horiz(angle+PI*.5)
	var axis := UP*rise+arm
	var q := p+arm*.26 + UP*_f(.21,.64)
	var r := p+arm*.54 + sway*_f(-.46,.46)+ UP*(rise*.51+_f(-.44,.27))
	var s := p+axis*.78 + sway*_f(-.35,.35) - UP*_f(.06,.39)
	var tip := p+axis
	var chain := PackedVector3Array([p,q,r,s,tip])
	_wood.wood(chain, [radius,radius*.81,radius*.57,radius*.38,.031],8,_twist,.31,angle,1)
	var tint := .79 + .17*level
	var spread := _f(.78,1.21)
	for j in 4:
		var fork_angle := angle + (1.0 if j%2 else -1.0)*_f(.62,1.42)
		var joint := 1 + (j >> 1)
		var base := chain[joint].lerp(chain[joint+1],_f(.09,.98))
		var reach := _horiz(fork_angle)*_f(.72,1.52)*spread
		var leaf := base+reach+UP*_f(.14,1.27)
		var elbow := base.lerp(leaf,.58) + sway * _f(-.17,.17) - UP*_f(.08,.43)
		_wood.wood([base,elbow,leaf],[radius*.36,.046,.016],6,_twist,.0,angle,2)
		var fan := reach.normalized()*_f(.92,1.77)*spread + UP*_f(.65,1.74)
		_fan(elbow,fan,tint,0)
		var lateral := _horiz(fork_angle+_f(-1.0,1.0))
		_fan(leaf- (leaf-elbow)*.15, lateral*_f(.77,1.59) + UP*_f(-.74,.86), tint*.96, 1)
		if j % 2 == 0 or _amber:
			var down := _horiz(fork_angle+1.67) * _sprout.randf_range(1.15,1.78)
			var side_axis := down + UP*_sprout.randf_range(-.33,1.13)
			_extra_fan(base, side_axis, tint*.82)
	_fan(s, (tip-s).normalized()*1.77 + UP*.91, tint, 0)
	_fan(tip, _horiz(angle)*_f(.82,1.72) + UP*_f(.0,1.33), tint, 0)
	_fan(r, UP*_f(1.32,2.14) + _horiz(angle+1.1)*.71, tint, 1)

	if level < .51 and not _amber:
		_withered(q, tip, tint)

# Strands of weathered wood hang below the oldest horizontal fans.
func _withered(p: Vector3, tip: Vector3, tint: float) -> void:
	var dir := (tip-p).normalized()
	var perp := dir.cross(UP).normalized()
	var end := p + dir*_sprout.randf_range(.69,1.28) + perp*_sprout.randf_range(-.79,.79) - UP*.23
	var bend := p.lerp(end,.43) - UP*.14
	_wood.wood([p,bend,end], [.032,.012,.002], 6, .09, 0., tint, 2)
	for j in 3:
		var a := bend.lerp(end,float(j)*.41)
		var b := a + perp*_sprout.randf_range(-.23,.23) + dir*.31 - UP*_sprout.randf_range(.13,.39)
		var c := b + dir*_sprout.randf_range(.1,.39) - UP*.16
		_wood.wood([a,b,c], [.012,.006,.001], 6, .0, .0, tint, 2)

func _extra_fan(p: Vector3, side: Vector3, tint: float) -> void:
	var width := side.cross(UP).normalized().rotated(side.normalized(), _sprout.randf_range(-1.4,1.4))
	var cell := 3 if _amber else 1
	_green.spray(p, side*1.18, width*side.length(), UP*.24, Color(.89,.94,.86)*tint, cell, 1)

func _fan(origin: Vector3, span: Vector3, tint: float, rank: int) -> void:
	var w := span.cross(UP).normalized().rotated(span.normalized(), _f(-1.42,1.42))
	if _rng.randf() < .5:
		w = -w
	span *= 1.23 if _amber else 1.18
	var breadth := w*span.length()*_f(.84,1.14)
	var bend := (UP + span.normalized().cross(w)*.53)*_f(.12,.34)
	var tone := Color(_f(.73,.95),_f(.81,.99),_f(.77,.99)) * tint
	if _amber:
		tone = Color(1., _f(.66,1.), .76) * tint
	var tile := 3 if _amber else _rng.randi_range(0,2)
	_green.spray(origin,span,breadth,bend,tone,tile,rank)
