extends RefCounted
## Draped studies, cut in metres. CUSTOM0 keeps the original coordinates
## of each warp and weft through the curved sleeve, seam and facing.
## Bake all five meshes off line, including the reverse of the doublet.
const GROUND := .002
# Shoulder span, underarm, back edge, hem. Measurements are for the
# artistic studies on this table. They are not relic dimensions.
const CUTS:=[Vector4(1.106,.367,-.648,.648),Vector4(1.033,.359,-.689,.656),
	Vector4(1.124,.249,-.399,.358),Vector4(1.062,.325,-.42,.411)]
const JOINS:=[-.26,-.288,-.051,.012]
const FLARES:=[.24,.153,.063,.143]
const DIPS:=[.079,.072,.06,.093]
const NAMES:=["spread","crimson","pine","rabbit"]
var cut_no:=0
var back:=-.648
var join_z:=-.26
var leave:=.367
var reach:=1.106
var hem:=.648
var neck:=-.592
var split:=false
var _s := SurfaceTool.new()
var _count := 0
var inner:=PackedVector3Array()

func cut(index:=0,reverse:=false) -> ArrayMesh:
	cut_no=index
	var roll:Vector4=CUTS[index]
	reach=roll.x
	leave=roll.y
	back=roll.z
	hem=roll.w
	join_z=JOINS[index]
	neck=back+(.069 if index<2 else .044)
	split=index>1 and not reverse
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	_s.set_custom_format(0,SurfaceTool.CUSTOM_RG_FLOAT)
	_cut()
	if reverse:
		_stand()
	elif split:
		_stand()
		_placket()
	else:
		_collar()
		_fasteners()
	_s.generate_normals()
	var raw:=_s.commit_to_arrays()
	_s.clear()
	_count=0
	var woven:=ImporterMesh.new()
	woven.add_surface(Mesh.PRIMITIVE_TRIANGLES,raw,[],{},null,"Silk",Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	woven.generate_lods(24.,58.,[])
	return woven.get_mesh()

static func _sq(x: float) -> float:
	return x*x

static func _crest(s: float) -> float:
	var h := .5+.5*cos(s)
	return h*h*h

# Fullness is taken up in long folds below the armpits. The two flaps
# use the same function at the shoulder for a continuous armhole.
func _pleat(x:float,u:float) -> float:
	var ax:=absf(x)
	var a:=x/(.76+.49*u)+.014*sin(u*5.+x*8.6)+.007*sin(u*9.7-x*6.41+float(cut_no))
	var b:=a*33.9+.461*sin(9.2*a+u*1.8+.44*cut_no)+.198
	var ridge:=.5+.5*sin(b)
	var soft:=smoothstep(.19,.81,u)*(.28+.72*smoothstep(.072,.233,ax))
	return soft*(.057*ridge+.023*_crest(b+.91)+.023*_crest(b*1.97-.94*u)-.013*_crest(b+3.97))

func _height(x:float,z:float) -> float:
	var u:=clampf((z-back)/(hem-back),.0,1.)
	var ax:=absf(x)
	var low:=smoothstep(join_z-.052,join_z+.309,z)
	var underarm:=exp(-_sq((ax-leave)/.287)-_sq((z-join_z)/.27))
	var wrist:=clampf((ax-leave)/(reach-leave),.0,1.)
	var arm:=smoothstep(leave-.166,leave+.088,ax)*(1.-smoothstep(join_z,join_z+.232,z))
	var zeta:=z+.016*sin(x*8.26)+.023*sin(wrist*3.74)+.013*cos(12.8*x+.91*float(cut_no))
	var cross:=zeta-.128*smoothstep(.06,.75,wrist)
	var tether:=.021*_crest(cross*37.12+ax*9.31)+.008*_crest(zeta*56.2-ax*4.8)
	tether+=.027*_crest(29.6*ax+cross*16.9+1.1*sin(8.1*cross))*(.21+.79*pow(wrist,1.6))
	var slide:=ax+.283*(z-join_z)+.052*low+.012*sin(10.1*z+ax*2.8)
	var fold:=.041*_crest(slide*43.+.6)+.02*_crest(slide*69.-z*4.2)
	var yoke:=.014*_crest(32.3*x+7.6*z)+.008*_crest(z*29.22-2.33*x)
	var centre:=yoke+.003*cos(x*10.+11.*z)+_pleat(x,u)
	centre+=underarm*fold+.004*sin(z*21.47+2.12*x)
	var armhole:=.014*exp(-_sq((ax-leave-.036*sin(6.*z))/.024))
	var r:=Vector2(x,z-neck).length()
	if cut_no==3: r=maxf(ax,absf(z-neck-.022))
	var crimp:=.0051*sin(39.9*x+21.*z+sin(13.2*x))+.0033*sin(73.7*x-13.4*z)
	return .009+maxf(-.003,lerpf(centre,tether,arm)+crimp+armhole*arm)*smoothstep(.063,.154,r)

func _sleeve(x:float,z:float) -> Vector3:
	var arm:=clampf((absf(x)-leave)/(reach-leave),.0,1.)
	var f:=clampf((z-_head(x))/maxf(.12,_axilla(arm)-_head(x)),0.,1.)
	var opening:=pow(maxf(.0,4.*f*(1.-f)),.54)
	return Vector3(arm,f,opening)

func _loft(x:float,z:float) -> float:
	var u:=clampf((z-back)/(hem-back),.0,1.)
	var ax:=absf(x)
	var roll:=_sleeve(x,z)
	var arm:=smoothstep(leave-.091,leave+.126,ax)*(1.-smoothstep(join_z+.01,join_z+.222,z))
	var rib:=clampf(ax/_width(z),.0,1.)
	var rolloff:=sqrt(maxf(.0,1.-pow(rib,3.1)))
	var chest:=exp(-_sq((u-.223)/.29))
	var waist:=.113+.077*chest-.036*exp(-_sq((u-.499)/.136))
	var shoulders:=.052*exp(-_sq((ax-.179)/.157)-_sq((u-.088)/.118))
	var body:=.022+waist*rolloff+shoulders
	body+=.007*sin(x*14.3+4.6*u+.79*cut_no)+.021*smoothstep(.09,.67,u)*sin(13.41*x-.86*u)
	# The broad sleeve bends forward just above the elbow. The hollow at
	# its mouth stays open, with a compressed underside behind the cuff.
	var sleeve:=.015+roll.z*(.128-.035*sin(3.7*roll.x))+.029*exp(-_sq((roll.y-.15)/.175))
	sleeve+=.074*roll.x*roll.x*smoothstep(.0,.324,roll.y)
	var throat:=exp(-_sq(ax/.39)-_sq((z-back)/.058))
	var return_fold:=.038*smoothstep(.353,.926,u)
	body-=.058*throat
	var bulk:float=[1.,1.07,.91,.98][cut_no]
	return bulk*lerpf(body+return_fold,sleeve,arm)

func _back_y(p:Vector3) -> float:
	var roll:=_sleeve(p.x,p.z)
	var drop:=smoothstep(.0,.3,p.z-join_z)
	var wave:=.006*sin(p.z*8.8+p.x*6.4)+.004*sin(p.x*17.-p.z*3.)
	var back_face:=.009+.026*drop+.52*_pleat(p.x,(p.z-back)/(hem-back))+wave
	var lining:=.009+.064*roll.x*roll.x*smoothstep(.0,.324,roll.y)-.016*roll.z
	return lerpf(back_face,lining,smoothstep(leave-.083,leave+.15,absf(p.x))*(1.-smoothstep(join_z,join_z+.249,p.z)))

# Map the flat cut onto a hanging garment. Pull both wrists inwards,
# turn the outside edge of each cuff towards us and let the underlayer
# show past the hem. This affects the silhouette as well as the normals.
func _hang(p:Vector3) -> Vector3:
	var ax:=absf(p.x)
	var roll:=_sleeve(p.x,p.z)
	var u:=clampf((p.z-back)/(hem-back),0.,1.)
	var shoulder:=smoothstep(.067,leave+.076,ax)
	var crossing:=1.-smoothstep(join_z+.042,join_z+.264,p.z)
	var low:=smoothstep(.32,.802,u)
	var drape:=sin(PI*roll.x)
	var flat:=p
	var sink:=.045*shoulder+.089*roll.x+.051*drape+.03*roll.y*roll.x
	sink+=.012*sin(8.154*p.x+.37*cut_no)*shoulder
	p.z+=sink*crossing+.017*low*sin(17.54*p.x+u*3.99)
	p.x*=1.-.052*roll.x-.012*drape-.049*shoulder*low
	p.x-=signf(p.x)*(.048*roll.y*roll.x+.037*roll.x*roll.x*clampf(p.y/.21,.0,1.))
	p.z-=.056*smoothstep(.32,.844,u)*_sq(ax/.73)
	p.y+=.022*sin(5.6*flat.x+1.9*u)*low+.008*sin(flat.z*13.2-31.*flat.x)*shoulder
	return p

func _lining(cols:int,rows:int,reverse:bool) -> void:
	# Under the embroidered face a coarser silk lining closes the cuffs,
	# split and hem. The perimeter is returned by the rolled binding.
	var span:=ceili(float(cols)/4.)+1
	for i in ceili(float(rows)/4.)+1:
		for j in span:
			var q:=inner[mini(i*4,rows)*(cols+1)+mini(j*4,cols)]
			q.y=_back_y(q)
			_v(q,q.x,q.z,8.,.73)
			if i and j: _join(span,not reverse)
	inner.clear()

func _v(p: Vector3, edge: float, along: float, part := 0., shade := 1.) -> void:
	_s.set_custom(0,Color(p.x,p.z,0.,1.))
	if part<1.5:
		inner.append(p)
		var ao:=smoothstep(.005,.055,p.y)
		var outer:=smoothstep(.132,.346,absf(p.x))
		var valley:=.69+.34*ao
		var pit:=exp(-_sq((absf(p.x)-leave)/.145)-_sq((p.z-join_z)/.13))
		shade*=lerpf(.91+.15*ao,valley,outer)*(1.-.31*pit)
	if part<7.5:
		var padding:=_loft(p.x,p.z)
		if part==2.:
			p.y+=padding*(1.-edge)
		else:
			p.y+=padding
			if part==3.: p.y+=maxf(.0,p.y-padding-.018)*.82
			if part==4.: p.y+=.0031
	_s.set_uv(Vector2(edge,along))
	_s.set_uv2(Vector2(part,shade))
	_s.add_vertex(_hang(p))
	_count+=1

func _join(cols: int, reverse := false) -> void:
	var a := _count-cols-2
	var b := _count-cols-1
	var c := _count-2
	var d := _count-1
	_s.add_index(a)
	_s.add_index(c if reverse else b)
	_s.add_index(b if reverse else c)
	_s.add_index(b)
	_s.add_index(c if reverse else d)
	_s.add_index(d if reverse else c)

func _width(z:float) -> float:
	var q:=clampf((z-join_z)/(hem-join_z),0.,1.)
	return leave+FLARES[cut_no]*pow(q,.959 if cut_no!=1 else 1.43)+.007*sin(12.*q+cut_no)*smoothstep(0.,.19,q)

func _head(x:float) -> float:
	return back+.013*absf(x)+.005*sin(6.*x+.811*cut_no)+.005*sin(17.*x+.63)

func _front(u:float) -> float:
	return hem-DIPS[cut_no]*pow(absf(u),1.66)+.005*sin(14.*u+.51*cut_no)+.006*cos(26.*u)

func _axilla(u:float) -> float:
	var curl:=u*u*u*u
	match cut_no:
		0:return join_z+.128*smoothstep(.0,.67,u)-.02*curl-.060*pow(smoothstep(.80,1.,u),2.)+.003*sin(u*12.)
		1:return join_z+.164*smoothstep(.016,.81,u)-.109*pow(smoothstep(.78,1.,u),2.)+.007*sin(u*9.)
		2:return join_z+.198*(1.-pow(1.-u,4.2))-.047*curl-.042*pow(smoothstep(.854,1.,u),2.)
		_:return join_z+.103*smoothstep(.015,.869,u)-.042*pow(smoothstep(.78,1.,u),2.)+.011*sin(u*4.9)

func _cut() -> void:
	# The two leaves of the short garments are separate pieces right
	# through the hem. The two imperial samples have an unbroken front.
	if split:
		_panel(-1.)
		_panel(1.)
	else:
		_panel(0.)
	for side:float in [-1.,1.]:
		_arm(side)

func _opening(z:float) -> float:
	return (.0027+.014*smoothstep(.091,hem,z)+.0019*sin(z*24.)) if split else .0

func _panel(side:float) -> void:
	const ARMS:=86
	var w:=91 if split else 185
	var rows:=94 if split else 158
	var outline := [PackedVector3Array(),PackedVector3Array(),PackedVector3Array(),PackedVector3Array()]
	for i in rows+ARMS+1:
		for j in w+1:
			var u:=float(j)/w
			var t:=u*2.-1. if not split else side*u
			var x:=t*leave
			var z:=lerpf(_head(x),join_z,float(i)/ARMS) if i<=ARMS else lerpf(join_z,_front(t),float(i-ARMS)/rows)
			var radius:=_width(z)
			x=t*radius+side*_opening(z)*(1.-u)
			var distance:=Vector2(radius-absf(x),maxf(join_z-z,0.)).length()
			if split: distance=minf(distance,absf(x)-_opening(z))
			var vert:=minf(z-_head(x),_front(t)-z)
			var border:=minf(distance,vert)
			var along:=x if vert<distance else z
			var p:=Vector3(x,_height(x,z)*(.66+.34*smoothstep(0.,.045,border)),z)
			_v(p,border,along)
			if i>0 and j>0: _join(w+1,side<.0)
			if i==0: outline[0].append(p)
			if i==rows+ARMS: outline[1].append(p)
			if j==0 and (split or i>=ARMS): outline[2].append(p)
			if j==w and i>=ARMS: outline[3].append(p)
	_lining(w,rows+ARMS,side<.0)
	for points in outline: _binding(points)
	_returned_hem(outline[1])

func _returned_hem(edge:PackedVector3Array) -> void:
	for i in edge.size():
		var p:=edge[i]
		var peak:=_loft(p.x,p.z)+p.y
		var inner_y:=_back_y(p)
		var ease:=.52+.48*sin(14.9*p.x+3.1+cut_no)
		for j in 9:
			var t:=j/8.
			var q:=p
			q.z+=sin(PI*t)*(.023+.019*ease)-.008
			q.x*=.982+.01*ease
			q.y=lerpf(peak,inner_y,.52+.471*t)-.01+.005*sin(t*TAU)
			_v(q,t,p.x,10.,.66+.18*sin(PI*t))
			if i and j: _join(9)

func _arm(sign_x: float) -> void:
	const H := 86
	const W := 102
	var outline := [PackedVector3Array(),PackedVector3Array(),PackedVector3Array()]
	for i in H+1:
		var t := float(i)/H
		var end := reach+.007*sin(6.75*t+sign_x)+.008*sin(13.2*t)+.003*sign_x
		var curve:float=[.066,.091,.031,.023][cut_no]
		end-=curve*pow(smoothstep(.61,1.,t),3.)+.012*pow(1.-smoothstep(.0,.21,t),2.)
		if cut_no==3: end-=.051*t
		for j in W+1:
			var u := float(j)/W
			var x := lerpf(leave,end,u)*sign_x
			var z := lerpf(_head(x),_axilla(u),t)
			var side := end-absf(x)
			var vert := minf(t,1.-t)*(_axilla(u)-_head(x))
			var border := minf(side,vert)
			var along := x if vert<side else z
			var y := _height(x,z)*(.66+.34*smoothstep(.0,.045,border))
			var p := Vector3(x,y,z)
			_v(p,border,along,1.)
			if i>0 and j>0:
				_join(W+1,sign_x<0.)
			if i==0: outline[0].append(p)
			if i==H: outline[1].append(p)
			if j==W: outline[2].append(p)
	_lining(W,H,sign_x<0.)
	_binding(outline[0])
	_binding(outline[1])
	_cuff(outline[2],sign_x)

func _cuff(edge:PackedVector3Array,side:float) -> void:
	# Each side of the armhole turns into a short lining. At the far end
	# the shadow joins them inside the tube, well behind the facing.
	for i in edge.size():
		var p:=edge[i]
		var fraction:=i/float(edge.size()-1)
		var crescent:=sin(PI*fraction)
		var high:=p.y+_loft(p.x,p.z)
		var low:=_back_y(p)
		var section:=[Vector2(.0,.0),Vector2(.004,.028),Vector2(.005,.059),Vector2(.001,.107),
			Vector2(-.012,.124),Vector2(-.042,.179),Vector2(-.157,.342),Vector2(-.159,.688),
			Vector2(-.054,.872),Vector2(-.013,.891),Vector2(.002,.912),Vector2(.005,.951),
			Vector2(.004,.982),Vector2(.0,1.)]
		for j in section.size():
			var t:Vector2=section[j]
			var q:=Vector3(p.x+side*t.x*crescent,lerpf(high,low,t.y),p.z+.009*sin(t.y*PI)*cos(PI*fraction))
			_v(q,t.y,fraction*.47,9.,.28+.65*pow(absf(t.y*2.-1.),1.62))
			if i and j: _join(section.size(),side<.0)

# Roll both faces into a bound hem. A second ply of silk peeks out under it.
func _binding(points: PackedVector3Array) -> void:
	var arc := 0.
	for j in points.size():
		var p := points[j]
		var prev := points[maxi(0,j-1)]
		var nxt := points[mini(points.size()-1,j+1)]
		arc+=p.distance_to(prev)
		var inward := (nxt-prev).cross(Vector3.UP).normalized()
		if inward.dot(p)>0.: inward=-inward
		for i in 6:
			var t := i/5.
			var q := p-inward*(.0098+.0053*sin(arc*14.))*sin(t*PI)
			q.y=lerpf(p.y,_back_y(q),t)
			_v(q,t,arc,2.,1.-.53*t)
			if j>0 and i>0:
				_join(6)

func _collar() -> void:
	# A dark return under the round opening, folded over a padded facing.
	var radii := [.0001,.025,.055,.075,.088,.091,.094,.105,.116,.124,.128,.136,.139]
	var levels := [.012,.013,.014,.016,.018,.039,.052,.056,.048,.037,.027,.023,.013]
	for i in 97:
		var a := TAU*i/96.
		for j in radii.size():
			var r: float=radii[j]
			var x := cos(a)*r*.759
			var z := neck+sin(a)*r*(.827 if cut_no==0 else .992)
			var y: float=levels[j]+(.003*cos(3.*a)+.001*sin(7.*a))*smoothstep(.01,.072,r)
			if j<=4:
				y+=.0035*sin(123.*x+sin(47.*z))*smoothstep(.0,.051,r)
			var width:=maxf(0.,float(j-3)/9.)
			_v(Vector3(x,y,z),width,a*.111,3.,.75+.25*smoothstep(.0,.05,y))
			if j>0 and i>0:
				_join(radii.size())
	# Top right overlap bends towards the wearer's right side seam.
	for i in 105:
		var t := float(i)/104.
		var x := -.084-.241*pow(t,.77)
		var z := neck+.025+.306*pow(t,1.56)
		var slope := Vector2(-.186*pow(t+.0005,-.23),.4774*pow(t,.56)).normalized()
		for j in 7:
			var u := float(j)/6.
			var p := Vector2(x,z)+slope.orthogonal()*.016*(2.*u-1.)
			var offset := .0018+.004*sin(PI*u)
			_v(Vector3(p.x,_height(p.x,p.y)+offset,p.y),u,t*.53,4.)
			if i>0 and j>0:
				_join(7)

func _fasteners() -> void:
	for t: float in [.15,.47,.75,.939]:
		var p := Vector2(-.084-.241*pow(t,.77),neck+.025+.306*pow(t,1.56))
		var slope := Vector2(-.186*pow(t+.0005,-.23),.4774*pow(t,.56)).normalized()
		var c := Vector3(p.x,_height(p.x,p.y)+.012,p.y)
		for side:float in [-1.,1.]:
			_frog(p,slope,side)
		for i in 15:
			var a := PI*(i/14.-.5)
			for j in 25:
				var theta := j*TAU/24.
				var petal:=1.+.072*cos(6.*theta)*cos(a)
				var q := c+Vector3(cos(theta)*cos(a)*petal,sin(a)*.67,sin(theta)*cos(a)*petal)*.009
				_v(q,a,theta,5.)
				if i>0 and j>0:
					_join(25)

# A pair of raised cords is looped under each fastening. Every stitch
# follows the height of the overlap instead of hovering above the seam.
func _frog(p: Vector2, axis: Vector2, side: float) -> void:
	var last := Vector3.ZERO
	var run := 0.
	var spine := PackedVector3Array()
	for i in 33:
		var t := float(i)/32.
		var across := .029*sin(PI*t)
		var along := .0063*sin(TAU*t)*(1.2-.4*cos(TAU*t))
		var q := p+axis*along+axis.orthogonal()*side*across
		var offset:= .003+.006*(1.-smoothstep(.004,.021,across))
		spine.append(Vector3(q.x,_height(q.x,q.y)+offset,q.y))
	for i in spine.size():
		var pos := spine[i]
		var slope := (spine[mini(spine.size()-1,i+1)]-spine[maxi(0,i-1)]).normalized()
		var u := slope.cross(Vector3.UP).normalized()
		var v := slope.cross(u).normalized()
		if i>0: run+=last.distance_to(pos)
		for j in 9:
			var a := TAU*j/8.
			var q := pos+.00225*(cos(a)*u+sin(a)*v)
			_v(q,a,run,6.)
			if i>0 and j>0:
				_join(9)
		last=pos

func _stand() -> void:
	# A straight square neck for the rabbit jacket, a low standing
	# collar on the green. The lining goes behind both turned edges.
	var square:=cut_no==3
	var steps:=10 if square else 64
	var span:=Vector2(.072,.087) if square else Vector2(.057,.061)
	var centre:=Vector2(0.,back+(.052 if square else .03))
	var path:=PackedVector2Array()
	if square:
		for a in [Vector2(1.,1.),Vector2(1.,-1.),Vector2(-1.,-1.),Vector2(-1.,1.),Vector2(1.,1.)]:
			path.append(a)
	else:
		for i in steps+1:
			var theta:=TAU*i/steps
			path.append(Vector2(cos(theta),sin(theta)))
	var divs:=0
	for i in path.size()-1:
		for j in steps if square else 1:
			var a:=path[i].lerp(path[i+1],float(j)/steps)
			_neck_band(centre,a*span,divs,square)
			divs+=1
	_neck_band(centre,path[0]*span,divs,square)

func _neck_band(centre:Vector2,a:Vector2,i:int,square:bool) -> void:
	var running:=float(i)*(.0148 if square else .0062)
	var radii:=[.0001,.42,.76,.814,.869,.94,1.,1.09,1.18,1.236]
	var levels:=[.016,.016,.018,.023,.048,.058,.054,.041,.023,.018]
	for j in radii.size():
		var p:=centre+a*float(radii[j])
		var rise:float=float(levels[j])
		var facing:=smoothstep(.0,.046,-a.y)
		if j>=4: rise+=facing*(.015 if square else .028)
		if square and j>=4: rise*=.69
		var y:=maxf(_height(p.x,p.y)+.003,rise)+.0023*sin(79.*p.x+26.*p.y)
		_v(Vector3(p.x,y,p.y),j/9.,running,3.,.91)
		if i*j>0: _join(radii.size(),square)

func _placket() -> void:
	var start:=back+(.128 if cut_no==3 else .083)
	for side:float in [-1.,1.]:
		for i in 149:
			var t:=i/148.
			var z:=lerpf(start,_front(0.)-.004,t)
			var open:=_opening(z)
			for j in 9:
				var u:=j/8.
				var x:=side*(open+u*(.019 if cut_no==3 else .023))
				var d:=_height(x,z)*(.55+.45*smoothstep(.0,.036,absf(x)-open))
				var y:=d*(1.-.375*smoothstep(.937,1.,t))+.005+.0043*sin(u*PI)
				_v(Vector3(x,y,z),u,z,4.)
				if i*j>0: _join(9,side<.0)
		for i in 4:
			var z:=start+.033+i*.098
			var p:=Vector2(.0,z)
			_frog(p,Vector2.DOWN,side)
