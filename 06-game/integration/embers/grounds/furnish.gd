extends RefCounted
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const Letter=preload("res://integration/embers/lettering.gd")
const BLUE=Color("126269")
const VERMILION=Color("a4271b")
const OIL=Color("613623")

static func sash(holder:Node3D,p:Vector3,size:Vector2,hue:Color,yaw:=0.,amplitude:=1.) -> MeshInstance3D:
	var strip:=K.new()
	var across:=maxi(4,ceili(size.x*36.))
	var rows:=maxi(16,ceili(size.y*14.))
	for j in rows+1:
		for i in across+1:
			var u:=Vector2(float(i)/across,float(j)/rows)
			strip.point(Vector3((u.x-.5)*size.x,-u.y*size.y,0.),Vector3.BACK,Color.WHITE,u)
			if j*i>0:
				var v:=strip.verts.size()-1
				strip.indices(v-1,v,v-1-across,v-2-across)
	var shader:=ShaderMaterial.new()
	shader.shader=preload("res://integration/embers/grounds/sash.gdshader")
	shader.set_shader_parameter("dye",hue)
	shader.set_shader_parameter("cloth_m",size)
	shader.set_shader_parameter("seed",fposmod(p.x*1.74+p.z*.68+p.y*5.76,6.28))
	shader.set_shader_parameter("breeze",Vector2(.81,.586).rotated(yaw))
	shader.set_shader_parameter("gust",amplitude)
	var cloth:=strip.attach(holder,"Selvage",shader)
	cloth.position=p
	cloth.rotation.y=yaw
	cloth.extra_cull_margin=size.y*.45
	cloth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	cloth.visibility_range_end=69.
	return cloth

static func plaque(holder:Node3D,p:Vector3,yaw:float,words:String,span:=1.74,high:=.54) -> void:
	var root:=K.pivot(holder,"Lintel",p)
	root.rotation.y=yaw
	var g:=F.new(root)
	g.box(F.HARDWOOD,Vector3.ZERO,Vector3(span,.99*high,.086),OIL)
	g.box(F.LACQUER,Vector3(0,0,.049),Vector3(span-.076,high-.069,.03),Color("203734"))
	for i in [-1.,1.]:
		g.box(F.BRASS,Vector3(i*(span*.5-.056),0,.067),Vector3(.013,high-.099,.009),F.GOLD)
		g.box(F.BRASS,Vector3(0,i*(high*.5-.056),.067),Vector3(span-.1,.013,.009),F.GOLD)
		for j in [-1.,1.]:
			g.box(F.BRASS,Vector3(i*(span*.5-.105),j*(high*.5-.065),.077),Vector3(.056,.056,.017),F.GOLD,Basis(Vector3.BACK,PI*.25))
	g.flush()
	var sign_text:=Label3D.new()
	sign_text.font=Letter.SONG
	sign_text.font_size=106
	sign_text.modulate=Color("ffe1a4")
	sign_text.outline_size=0
	sign_text.pixel_size=(high-.201)/106.
	sign_text.text=words
	sign_text.position=Vector3(0.,.0,.078)
	sign_text.visibility_range_end=45.
	sign_text.shaded=true
	sign_text.double_sided=false
	root.add_child(sign_text)

static func poles(root:Node3D,p:Vector3,h:float,yaw:float,hue:Color,summer:=false) -> void:
	var g:=F.new(root)
	g.local(p,yaw)
	var tip:=Vector3.UP*h
	g.box(F.STONE,Vector3.UP*.057,Vector3(.462,.114,.462),F.GREY)
	g.rod(F.STONE,Vector3.UP*.113,Vector3.UP*.275,.204,.148,F.WHITE,12)
	g.rod(F.HARDWOOD,Vector3.UP*.246,tip,.061,.043,OIL,12)
	for y in [.28,h-.55,h-.42,h-.076]:
		g.rod(F.BRASS,Vector3.UP*y,Vector3.UP*(y+.068),.067,.067,F.GOLD,12)
	g.rod(F.BRASS,tip,tip+Vector3.UP*.112,.093,.022,F.GOLD,14)
	g.rod(F.HARDWOOD,tip+Vector3(-.18,-.337,0),tip+Vector3(1.13,-.337,0),.036,.032,F.DARK)
	g.rod(F.BRASS,tip+Vector3(1.11,-.337,0),tip+Vector3(1.21,-.337,0),.056,.043,F.GOLD)
	g.beam(F.HARDWOOD,tip+Vector3(0.,-.89,0),tip+Vector3(.49,-.34,0),.045,.04,OIL)
	if root is StaticBody3D:
		g.column_solid(Vector3.ZERO,.199,h)
	g.flush()
	sash(root,g.at(tip+Vector3(.577,-.343,.052)),Vector2(.78,minf(h-.74,3.21)),hue,yaw,.86)
	sash(root,g.at(tip+Vector3(1.074,-.343,.048)),Vector2(.078,1.91 if summer else 2.39),Color("dfa463"),yaw,1.15)
