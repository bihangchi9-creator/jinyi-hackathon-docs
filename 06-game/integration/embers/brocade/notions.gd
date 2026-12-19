extends RefCounted
## Offcuts, dye tools and bobbins left at the end of the morning's work.
## Keep the walking surface clear. The two short pieces have room beneath
## their lower rails, the longer robes hang freely to the stretcher.
const FontBook=preload("res://integration/embers/lettering.gd")
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const RED:=Color("a53223")
const PEACOCK:=Color("16585a")
const SILK:=Color("f1ce90")
const BRONZE:=Color("b07939")
const GREEN:=Color("607755")
const IRON:=Color("453e35")
const WALNUT:=Color("592e1a")
const DARK:=Color("321f19")
const PALE:=Color("e8cca4")
const FLAT:=Basis(Vector3.RIGHT,PI*.5)
const DYES:=[PEACOCK,SILK,RED,Color("85424b"),GREEN,Color("d07926")]

static func fit(house:Node3D) -> void:
	var grain:=F.new(house)
	var skeins:=K.new()
	var metal:=K.new()
	_trestle(house.stands[2],grain,metal,skeins)
	_closet(house.stands[3],grain,skeins)
	grain.local()
	_instruments(grain,metal,skeins)
	grain.flush()
	var thread:=skeins.attach(house,"SpunAndFolded",K.finish(.024))
	var handles:=metal.attach(house,"SnipsAndPulls",K.finish(.03,.46))
	for child in [thread,handles]:
		child.visibility_range_end=17.4
		child.visibility_range_end_margin=2.4

static func _trestle(frame:Node3D,grain:F,metal:K,fibre:K) -> void:
	var offset:=frame.position+frame.basis*Vector3(-.15,.0,.024)
	grain.local(offset,frame.rotation.y)
	# A low two-drawer camphorwood chest. Everything rests between the feet.
	for x in [-.61,.61]:
		for z in [-.135,.135]:
			grain.box(F.HARDWOOD,Vector3(x,.034,z),Vector3(.081,.068,.074),DARK)
	for y in [.078,.308]:
		grain.box(F.HARDWOOD,Vector3(0,y,0),Vector3(1.391,.049,.429),WALNUT)
		grain.box(F.LACQUER,Vector3(0,y+.008,.218),Vector3(1.375,.011,.008),BRONZE)
	grain.box(F.HARDWOOD,Vector3(0,.19,0),Vector3(1.338,.219,.38),DARK)
	for x in [-.332,.332]:
		grain.box(F.HARDWOOD,Vector3(x,.19,.191),Vector3(.641,.176,.031),WALNUT)
		grain.box(F.LACQUER,Vector3(x,.19,.207),Vector3(.565,.132,.012),Color("7b3724"))
		var p:=grain.at(Vector3(x,.2,.218))
		var front:=frame.basis.z
		metal.rod(p,p+front*.009,.049,.043,BRONZE,12)
		metal.rod(p,p+front*.032,.013,.009,IRON,9)
		metal.ring(p+front*.03-Vector3.UP*.026,.034,.0065,Color("d2a050"),frame.basis,16)
	for x in [-.634,.634]:
		grain.box(F.BRASS,Vector3(x,.314,.0),Vector3(.032,.025,.441),BRONZE)
		grain.box(F.BRASS,Vector3(x,.27,.212),Vector3(.032,.083,.015),BRONZE)
	var place:=frame.transform*Vector3(.746,0,.017)
	_basket(fibre,place,.162,2)
	K.shadow(frame,Vector3(-.145,.013,.023),Vector2(1.905,.831))
	K.shadow(frame,Vector3(.746,.014,.017),Vector2(.52,.517))

static func _closet(frame:Node3D,grain:F,fibre:K) -> void:
	# Bundles tied in undyed tape, waiting to be put away.
	grain.local(frame.position,frame.rotation.y)
	grain.box(F.HARDWOOD,Vector3(.302,.046,.033),Vector3(1.114,.072,.398),WALNUT)
	grain.box(F.HARDWOOD,Vector3(.302,.053,.235),Vector3(1.091,.054,.029),BRONZE)
	for i in 5:
		var centre:=Vector3(.04+.479*(i/3)+.017*sin(i*4.),.118+.066*(i%3),.028)
		var rot:=frame.basis*Basis(Vector3.UP,.059*sin(i*2.131))
		var anchor:=grain.at(centre)
		var c:Color=DYES[(i+3)%6]
		fibre.box(anchor,Vector3(.393,.063,.309),c,rot)
		var tone:=c.lerp(SILK,.24)
		for j in 3:
			var a:float=.014*j-.014
			fibre.rod(anchor+rot*Vector3(-.191,a,.155),anchor+rot*Vector3(.191,a,.155),.005,.005,tone,5)
		for side in [-1.,1.]:
			var x:float=.192*side
			fibre.rod(anchor+rot*Vector3(x,0,-.154),anchor+rot*Vector3(x,0,.154),.032,.031,c,12)
			fibre.box(anchor+rot*Vector3(.113*side,0,0),Vector3(.015,.068,.331),PALE,rot)
	var p:=frame.transform*Vector3(-.684,0,.018)
	_basket(fibre,p,.209,5)
	K.shadow(frame,Vector3(-.689,.012,.024),Vector2(.672,.612))
	K.shadow(frame,Vector3(.291,.012,.024),Vector2(1.383,.725))

static func _basket(mesh:K,p:Vector3,r:float,hue:int) -> void:
	var h:=.851*r
	var straw:=Color("bc8248")
	var low:=Color("8f572c")
	mesh.loft([Vector3(.73,0,.73)*r,Vector3(.73,.036,.73)*r,Vector3(.99,.192,.99)*r,
		Vector3(.97,.847,.97)*r,Vector3(.87,.847,.87)*r,Vector3(.88,.482,.88)*r],p,low,Basis.IDENTITY,.009)
	for i in 10:
		var y:float=.10+.077*i
		var c:=straw.darkened(.261 if i in [1,7] else .127*(i%3))
		mesh.ring(p+Vector3.UP*(y*r),r*minf(.998,.69+1.5*y),r*.04,c,FLAT,25)
	for k in 24:
		var a:=float(k)*TAU/24.
		var side:=Vector3(cos(a),.0,sin(a))*r
		mesh.cord([p+side*.73,p+side*1.011+Vector3.UP*r*.203,p+side*.989+Vector3.UP*h],.026*r,low.lightened(.156),5)
	mesh.rod(p+Vector3.UP*h*.51,p+Vector3.UP*h*.57,r*.887,r*.895,DARK,21)
	for k in 6:
		var a:=TAU*k/6.
		var disk:=Vector3(cos(a),0,sin(a))
		var point:=p+disk*.58*r+Vector3.UP*h*.604
		var up:=Vector3.UP.rotated(Vector3(-sin(a),.0,cos(a)),-.113-.161*sin(k*2.3+hue))
		_spool(mesh,point,up,r*.223,r*(.638+.219*sin(k*4.+hue)),DYES[(k+hue)%6])
	_spool(mesh,p+Vector3.UP*h*.59,Vector3.UP,.25*r,r*.824,DYES[hue])

static func _spool(mesh:K,p:Vector3,up:Vector3,r:float,h:float,tint:Color) -> void:
	mesh.rod(p,p+up*(h+r*.21),r*.29,r*.284,WALNUT,8)
	for t in [.0,h-.18*r]:
		mesh.rod(p+up*t,p+up*(t+r*.18),r,r*.968,BRONZE,12)
	for i in 6:
		var u:=r*.18+(h-.36*r)*i/6.
		var col:=tint.darkened((i%3)*.069)
		mesh.rod(p+up*u,p+up*(u+(h-.36*r)*.168),r*.776,r*.83,col,12,false)


static func _instruments(g:F,metal:K,k:K) -> void:
	# The dye counter faces towards the loom. An empty gap along the near
	# edge gives the dyer a place to lay down the shears.
	var top:=Vector3(-2.33,.766,2.802)
	for side in [-1.,1.]:
		g.box(F.LACQUER,top+Vector3(.0,-.157,.278*side),Vector3(1.611,.153,.049),WALNUT)
		g.box(F.BRASS,top+Vector3(.0,-.106,.304*side),Vector3(1.614,.008,.006),BRONZE)
		g.box(F.HARDWOOD,top+Vector3(side*.796,-.48,0),Vector3(.06,.069,.604),DARK)
		for j in [-1.,1.]:
			var x:float=.716*side
			var z:float=.28*j
			g.beam(F.HARDWOOD,top+Vector3(x,-.392,z),top+Vector3(x-side*.183,-.141,z),.047,.043,DARK)
	g.box(F.HARDWOOD,top+Vector3(0,-.516,0),Vector3(1.523,.037,.463),WALNUT)
	for j in 4:
		var c:Color=DYES[(j+2)%6]
		var x:float=.235*j-.568
		var at:=top+Vector3(x,-.426,-.19+.021*sin(j*2.))
		k.rod(at,at+Vector3.BACK*.41,.072,.071,c,19)
		k.rod(at-Vector3.BACK*.017,at+Vector3.BACK*.022,.017,.017,BRONZE,9)
		for z in [.061,.297]:
			k.rod(at+Vector3.BACK*z,at+Vector3.BACK*(z+.016),.074,.074,SILK,17)
	var book:=top+Vector3(-.625,0,-.201)
	var rot:=Basis(Vector3.UP,.105)
	g.box(F.HARDWOOD,book+Vector3.UP*.006,Vector3(.306,.012,.204),DARK,rot)
	for j in 7:
		k.box(book+Vector3.UP*(.014+.004*j),Vector3(.299,.004,.193),PALE.darkened(.088*(j%3)),rot)
	k.box(book+Vector3.UP*.043,Vector3(.306,.006,.204),Color("345160"),rot)
	k.box(book+rot*Vector3(.079,.047,.031),Vector3(.115,.003,.041),PALE,rot)
	var slip:=Label3D.new()
	slip.font=FontBook.SONG
	slip.font_size=64
	slip.pixel_size=.029/64.
	slip.text="织样谱"
	slip.outline_size=0
	slip.shaded=true
	slip.modulate=DARK
	slip.transform=Transform3D(rot*Basis(Vector3.UP,PI)*Basis(Vector3.RIGHT,-PI*.5),book+rot*Vector3(.079,.050,.031))
	slip.double_sided=false
	slip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	slip.visibility_range_end=4.63
	slip.visibility_range_end_margin=.7
	g.body.add_child(slip)
	for j in 5:
		var x:float=-.103+j*.05
		var end:=book+rot*Vector3(x,.046,.094)
		k.cord([end+rot*Vector3(.0,-.034,.01),end+rot*Vector3(.0,.004,.01),end+rot*Vector3(.0,.004,-.016),end+rot*Vector3(.0,-.03,-.016)],.00154,PALE,5)
	for i in 3:
		_spool(k,top+Vector3(-.318+.095*i,0.,-.164+.041*cos(2.*i)),Vector3.UP,.042,.149-.027*i,DYES[i])
	# Loose uncut filament follows the grain of the counter.
	var silk:=PackedVector3Array()
	for j in 55:
		var u:=float(j)/54.
		silk.push_back(top+Vector3(-.127+u*.489+.041*sin(u*TAU*3.),.002+.059*exp(-u*43.),-.181+.068*sin(u*12.-.68)))
	k.cord(silk,.00184,RED,5)
	var pivot:=top+Vector3(.47,.007,-.174)
	for side in [-1.,1.]:
		var axis:=Basis(Vector3.UP,.351+side*.156)
		var ring:=pivot+axis*Vector3(.089,.0,-.017*side)
		metal.ring(ring,.0255,.0043,BRONZE,axis*FLAT,20)
		metal.rod(pivot,ring-(ring-pivot).normalized()*.025,.005,.0048,BRONZE,8)
		var a:=pivot+axis*Vector3(.0,.002*side,.011*side)
		var b:Vector3=pivot-axis.x*.153+axis.y*.002*side
		metal.quad(a,b,b-axis.z*.002*side,a-axis.z*.016*side,Color("918e7e"))
		metal.rod(b,a,.0007,.002,IRON,7)
	metal.rod(pivot-Vector3.UP*.006,pivot+Vector3.UP*.008,.007,.007,BRONZE,9)
	_basket(k,top+Vector3(.557,-.494,0),.127,4)
	_spool(k,top+Vector3(.762,0.,.128),Vector3.UP,.061,.157,PEACOCK)
