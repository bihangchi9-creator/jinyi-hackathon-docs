extends Node3D
## Outside of the west window. The drop panel, its cords and its shadow
## are a single object. Rewinding moves the ash, never the player's work.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const Fit=preload("res://integration/embers/grounds/furnish.gd")
const OIL=Color("54291c")
const OXIDE=Color("365453")
const GILT=Color("d39756")
const VERMILION=Color("96321e")
const HIT=.368
const STAIN=Vector3(-.130,.082,-.177)
var slider:Node3D
var lift:Node3D
var splinters:Array[Node3D]=[]
var spot:Node3D
var gleam:ShaderMaterial
var lead:Node3D
var wind:Array[MeshInstance3D]=[]
var stain:ShaderMaterial

func assemble() -> void:
	var g:=F.new(self)
	for s in [-1.,1.]:
		var x:float=.363*s
		g.box(F.HARDWOOD,Vector3(x,.457,-.138),Vector3(.067,1.79,.13),OIL)
		g.box(F.BRASS,Vector3(x,.463,-.207),Vector3(.013,1.73,.007),GILT)
		g.box(F.BRASS,Vector3(.322*s,-.392,-.157),Vector3(.147,.047,.156),OXIDE)
		for h in [-.358,.608,1.178]:
			var at:=Vector3(x,h,-.138)
			g.box(F.BRASS,at,Vector3(.081,.046,.141),OXIDE)
			g.rod(F.BRASS,at-Vector3.BACK*.074,at-Vector3.BACK*.087,.013,.01,GILT,9)
		g.box(F.LACQUER,Vector3(.48*s,.92,-.138),Vector3(.211,.064,.146),OIL)
		g.box(F.HARDWOOD,Vector3(.306*s,0.,.092),Vector3(.053,2.59,.041),OIL)
	for h in [1.285,1.221]:
		g.box(F.LACQUER,Vector3(0,h,-.136),Vector3(1.176,.048,.193),OIL)
		g.box(F.BRASS,Vector3(0,h-.012,-.236),Vector3(1.12,.009,.009),GILT)
	g.box(F.POLYCHROME,Vector3(0,.777,-.217),Vector3(.815,.127,.072),OXIDE)
	g.box(F.LACQUER,Vector3(0,.697,-.222),Vector3(.943,.041,.094),VERMILION)
	for i in range(-3,4):
		g.box(F.BRASS,Vector3(i*.113,.776,-.253),Vector3(.052,.052,.009),GILT,Basis(Vector3.BACK,PI*.25))
	g.flush()
	var metal:=K.new()
	metal.ring(Vector3(.52,.855,-.196),.051,.008,GILT)
	metal.rod(Vector3(.52,.883,-.18),Vector3(.52,.94,-.167),.011,.013,GILT)
	metal.ring(Vector3(-.476,.855,-.17),.044,.007,GILT)
	metal.attach(self,"Cleats",K.finish(.029,.56))
	slider=K.pivot(self,"Counterweight")
	_panel()
	# The keeper can pull the same cord from the west bay.
	lift=K.pivot(self,"InsidePull",Vector3(-.458,.217,.154))
	var ring:=K.new()
	ring.ring(Vector3.ZERO,.066,.01,GILT)
	ring.oval(Vector3(0,.071,0),Vector3(.021,.034,.017),OXIDE)
	ring.rod(Vector3.UP*.097,Vector3.UP*1.17,.005,.005,Color("95371e"))
	ring.attach(lift,"Grip",K.finish(.11,.54))
	var pennant:=Fit.sash(lift,Vector3(.001,-.057,0),Vector2(.052,.38),Color("c23921"),-.16,.46)
	wind.append(pennant)
	for i in 2:
		var sh:=-.023 if i==0 else .024
		var strip:=Fit.sash(self,Vector3(.576+sh,.909,-.214),Vector2(.058,.626+i*.132),VERMILION if i==0 else Color("e6b060"),.15,.724)
		strip.get_active_material(0).set_shader_parameter("breeze",Vector2(.92,.18))
		wind.append(strip)
	_ash()

func _panel() -> void:
	var plate:=F.new(slider)
	for i in 5:
		plate.box(F.HARDWOOD,Vector3((i-2)*.123,0.,0.),Vector3(.122,.671,.047),Color("6b3221").darkened(.043*(i%3)))
	for s in [-1.,1.]:
		plate.box(F.LACQUER,Vector3(s*.313,0.,-.003),Vector3(.043,.698,.065),VERMILION)
		plate.box(F.LACQUER,Vector3(0.,s*.33,-.003),Vector3(.651,.041,.065),VERMILION)
		plate.box(F.BRASS,Vector3(0.,s*.277,-.031),Vector3(.642,.043,.021),OXIDE)
		plate.box(F.BRASS,Vector3(0.,s*.293,-.041),Vector3(.64,.004,.006),GILT)
		plate.box(F.BRASS,Vector3(s*.281,0.,-.027),Vector3(.006,.51,.008),GILT)
		for j in range(-2,3):
			plate.rod(F.BRASS,Vector3(.139*j,s*.277,-.041),Vector3(.139*j,s*.277,-.049),.012,.007,GILT,12)
	plate.flush()
	var inlay:=K.new()
	var forward:=Vector3.FORWARD
	inlay.rod(forward*.023,forward*.03,.231,.236,OXIDE,48)
	inlay.ring(forward*.032,.23,.009,GILT,Basis.IDENTITY,48)
	inlay.ring(forward*.034,.208,.003,GILT,Basis.IDENTITY,48)
	inlay.ring(forward*.037,.091,.006,GILT)
	for i in 8:
		var arm:=Vector3.RIGHT.rotated(Vector3.BACK,i*PI*.25)
		var edge:=Vector3.UP.rotated(Vector3.BACK,i*PI*.25)
		var p:=forward*.034+arm*.147
		var curve:=PackedVector3Array()
		for j in 17:
			var a:=j*TAU/16.
			curve.append(p+arm*cos(a)*.05+edge*sin(a)*(.025+.009*cos(a)))
		inlay.cord(curve,.005,GILT,5)
		inlay.oval(p,Vector3(.009,.009,.005),GILT,Basis.IDENTITY,7)
	inlay.oval(forward*.04,Vector3(.064,.064,.023),GILT)
	inlay.ring(forward*.077-Vector3.UP*.073,.069,.01,Color("b47437"))
	inlay.attach(slider,"EightPetals",K.finish(.083,.58))
	var ember:=K.new()
	for i in 29:
		var p:=Vector3(.018*sin(i*2.39),.021*cos(i*2.39),.0)*sqrt(float(i))*.61
		ember.oval(p,Vector3(.021,.011,.004)*(.72+sin(i)*.29),Color("351d11").lightened(.026*(i%5)),Basis(Vector3.BACK,i),6)
	stain=K.finish()
	spot=ember.attach(slider,"Scald",stain)
	spot.position=Vector3(STAIN.x,STAIN.y,-.048)

func _ash() -> void:
	var k:=K.new()
	k.oval(Vector3.ZERO,Vector3(.027,.038,.023),Color("ff994b"),Basis(Vector3.FORWARD,.61),7)
	gleam=K.finish(2.91)
	lead=k.attach(self,"Ricochet",gleam)
	for i in 15:
		var mote:MeshInstance3D=lead.duplicate()
		mote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mote)
		splinters.append(mote)

func play(slide:float,seconds:float,deflected:bool) -> void:
	var y:=smoothstep(.0,1.,slide)
	var rattle:=sin(y*14.)*pow(y,4.)*(1.-y)
	slider.position=Vector3(0.,.865*(1.-y)+rattle*.14,-.133)
	lift.position.y=.07-.341*(1.-y)
	lift.rotation.z=sin(slide*PI)*.235
	var gust:=smoothstep(-9.,-.63,seconds)*(1.-smoothstep(2.63,6.,seconds))
	for i in wind.size():
		var mat:ShaderMaterial=wind[i].get_active_material(0)
		mat.set_shader_parameter("gust",(.58+gust*1.12)*(.38*(1.-y) if i==0 else 1.))
	var t:=seconds-5.*HIT
	spot.visible=deflected and t>=0.
	if spot.visible: stain.set_shader_parameter("glow",maxf(.0,2.2-1.47*t))
	lead.visible=spot.visible and t<4.68
	if lead.visible:
		var p:=minf(t,.653)
		var x:=p*.49
		var h:=p*.39-3.88*p*p
		var z:=-.055-p*.31
		if t>.653:
			var step:=minf(.37,t-.653)
			x+=step*.23
			h=-1.39+step*(.91-2.46*step)
			z-=step*.13
		lead.position=STAIN+Vector3(x,h,z)
		lead.rotation=Vector3(p*17.,p*4.,x*32.)
		lead.scale=Vector3.ONE*(1.-smoothstep(.84,4.68,t))
		gleam.set_shader_parameter("glow",4.2*(1.-smoothstep(.39,3.71,t)))
	for i in splinters.size():
		var f:=splinters[i]
		var a:=t-(i%4)*.013
		f.visible=spot.visible and a>=0. and a<.748
		if not f.visible: continue
		var v:=Vector3(sin(i*7.41)*.86,.45+.98*cos(i*1.681),-.28-.56*absf(cos(i)))
		f.position=STAIN+v*a+Vector3.DOWN*3.72*a*a
		f.rotation=Vector3(i,a*14.,a*9.+i)
		f.scale=Vector3(.24,.47,.18)*(.54+.2*(i%4))*(1.-smoothstep(.18,.75,a))
