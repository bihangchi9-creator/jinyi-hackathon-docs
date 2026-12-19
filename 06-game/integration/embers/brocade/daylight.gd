extends RefCounted
## Cloth shades, the open lights above them, and fine dust in the sun.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const THREAD=preload("res://integration/embers/brocade/shade.gdshader")
const WINDOW:=Vector3(4.023,2.645,-.045)
const SUNRISE:=Vector3(1.,.645,.621)
const RAYS=preload("res://integration/embers/brocade/morning.gdshader")
const DUST=preload("res://integration/embers/brocade/motes.gdshader")
const CEDAR:=Color("522f20")
const TAPE:=Color("906337")

static func sunshaft(room:Node3D) -> MeshInstance3D:
	var glass:=BoxMesh.new()
	glass.size=Vector3(4.724,.5,2.43)
	var fleck:=ShaderMaterial.new()
	fleck.shader=RAYS
	var passage:=MeshInstance3D.new()
	passage.name="ThroughTheTransom"
	passage.mesh=glass
	passage.material_override=fleck
	passage.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	passage.transform=Transform3D(Basis(SUNRISE,Vector3.UP,Vector3.BACK),WINDOW-SUNRISE*2.362)
	room.add_child(passage)
	return passage

static func build(room:Node3D) -> MultiMeshInstance3D:
	var g:=F.new(room)
	# These hang from the building. The gap above the shades still casts
	# the window pattern across the working aisle.
	for i in 4:
		var top:float=[2.397,2.297,2.398,2.476][i]
		var bottom:float=[.593,.435,.492,.762][i]
		var shade:Color=[Color("3c3730"),Color("273331"),Color("2a3531"),Color("564633")][i]
		_blind(room,g,Vector3(3.8,top,2.385-i*2.43),-PI*.5,2.49,top-bottom,shade,.721+i*32.)
	_blind(room,g,Vector3(.21,2.56,-5.87),0.,3.24,2.071,Color("263434"),1.23)
	_blind(room,g,Vector3(2.67,2.46,-5.876),0.,1.782,1.853,Color("3b3730"),4.32)
	_blind(room,g,Vector3(2.806,2.515,3.377),PI,2.26,1.808,Color("3e3a32"),1.751)
	g.flush()
	return _dust(room)

static func _blind(host:Node3D,g:F,pos:Vector3,yaw:float,w:float,h:float,tint:Color,seed:float) -> void:
	var mesh:=K.new()
	var span:=108
	var height:=26
	for j in height+1:
		for i in span+1:
			var uv:=Vector2(float(i)/span,float(j)/height)
			var p:=_fold(uv,w,h,seed)
			var du:=_fold(uv+Vector2(.004,0),w,h,seed)-p
			var dv:=_fold(uv+Vector2(0,.007),w,h,seed)-p
			mesh.point(p,dv.cross(du).normalized(),Color.WHITE,uv)
			if i*j>0:
				var n:=mesh.verts.size()-1
				mesh.indices(n-1,n,n-1-span,n-2-span)
	var textile:=ShaderMaterial.new()
	textile.shader=THREAD
	textile.set_shader_parameter("seed",seed)
	textile.set_shader_parameter("mulberry",tint)
	var sheet:=mesh.attach(host,"WovenShade",textile)
	sheet.position=pos
	sheet.rotation.y=yaw
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	g.local(pos,yaw)
	for x in [-w*.403,w*.403]:
		g.rod(F.HARDWOOD,Vector3(x,.024,-.24),Vector3(x,.012,.04),.022,.022,CEDAR)
		for i in 3:
			var p:=Vector3(x+i*.008-.008,0,.0)
			g.rod(F.BRASS,p+Vector3.UP*.044,p-Vector3.UP*.043,.005,.005,TAPE,7)
	g.rod(F.HARDWOOD,Vector3(-w*.51,0,.0),Vector3(w*.51,0,.0),.036,.036,CEDAR,14)
	g.rod(F.HARDWOOD,Vector3(-w*.497,-h,.028),Vector3(w*.497,-h,.028),.025,.025,CEDAR,14)
	for x in [-w*.43,w*.43]:
		g.rod(F.BRASS,Vector3(x-.023,.0,.0),Vector3(x+.023,.0,.0),.037,.037,TAPE,12,true)

static func _fold(uv:Vector2,w:float,h:float,seed:float) -> Vector3:
	var u:=uv.x*w
	var v:=uv.y
	var swell:=sin(v*PI)
	var thread:=u*15.4+seed+.236*sin(4.*v+u*3.)
	var pleat:=.019*sin(thread)+.011*sin(1.92*thread)+.009*cos(u*7.9+v*1.3)
	return Vector3(u-w*.5,-h*v,.029*v+swell*(.036+pleat*1.51))

static func _dust(room:Node3D) -> MultiMeshInstance3D:
	var light:=ShaderMaterial.new()
	light.shader=DUST
	var sheet:=QuadMesh.new()
	sheet.size=Vector2(2.,2.)
	sheet.material=light
	var rays:=MultiMesh.new()
	rays.transform_format=MultiMesh.TRANSFORM_3D
	rays.mesh=sheet
	rays.instance_count=154
	var rng:=RandomNumberGenerator.new()
	rng.seed=16365
	for i in rays.instance_count:
		var t:=rng.randf()
		var spot:=WINDOW-SUNRISE*(.23+3.87*t)
		spot.y+=rng.randfn(.0,.175+t*.19)
		spot.z+=rng.randfn(.0,.613+t*.229)
		rays.set_instance_transform(i,Transform3D(Basis.IDENTITY,spot))
	var flakes:=MultiMeshInstance3D.new()
	flakes.name="InTheWindowLight"
	flakes.multimesh=rays
	flakes.extra_cull_margin=.6
	flakes.visibility_range_end=15.
	flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(flakes)
	return flakes

# A compact projection from the interior edge of the high window, where
# the main shadow map can no longer resolve the fine inner muntins.
static func transom() -> ImageTexture:
	var mask:=Image.create(512,512,false,Image.FORMAT_RGBA8)
	mask.fill(Color.BLACK)
	for col in 12:
		for row in 4:
			var bright:=.6+.156*sin(col*1.243+row*.23)+.093*cos(row*2.33+col)
			var start:=Vector2i(15+col*40,151+row*54)
			var margin:=2 if col%3==0 else 0
			for i in 4:
				var fill:=bright*(.19+.266*i)
				mask.fill_rect(Rect2i(start+Vector2i(margin+i,i),Vector2i(36-2*i-margin,50-2*i)),Color(fill,fill,fill))
	mask.generate_mipmaps()
	return ImageTexture.create_from_image(mask)
