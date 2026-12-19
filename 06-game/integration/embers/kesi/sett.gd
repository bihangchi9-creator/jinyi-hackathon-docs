extends Node3D
## Distant representation of the very same heddles, reed and warp runs.
## Normal walking can project one end to less than a quarter pixel. Sample
## continuous coverage there. At the bench the moving physical strands take over.
const Frame = preload("res://integration/embers/kesi/frame.gd")
const K = preload("res://world/architecture/study.gd")

func build() -> void:
	name = "DistantSilk"
	for j in 2:
		var z := Frame.REED+.026-j*.113
		var y := Frame.BED+Frame.RISE*(1.-j*1.74)
		var loom_eye := Vector2(z,y)
		var heights := [Vector2(Frame.REAR,Frame.BED),loom_eye,Vector2(Frame.FELL,Frame.BED)]
		_layer("Shed",heights,Frame.HALF,137,.201 if j==0 else .199,.5*j,.0,Color("ceb48b") if j==0 else Color("775c3f"))
		var rods := [Vector2(z-.009,1.205-j*.033),loom_eye,Vector2(z,.746-j*.027)]
		_layer("Harness",rods,Frame.HALF,137,.24,.5*j,.291,Color("957047") if j else Color("765038"))
	_layer("Reed",[Vector2(-.206,1.011),Vector2(-.206,.741)],.39,182,.183,.0,.0,Color("9b693d"))

func _layer(label: String,profile: Array,half: float,count: int,width: float,offset: float,twist: float,silk: Color) -> void:
	var g := K.new()
	for row in range(1,profile.size()):
		var a: Vector2 = profile[row-1]
		var b: Vector2 = profile[row]
		g.quad(Vector3(-half,a.y,a.x),Vector3(half,a.y,a.x),Vector3(half,b.y,b.x),Vector3(-half,b.y,b.x),Color.WHITE,Vector2(count,1.))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://integration/embers/kesi/sett.gdshader")
	mat.set_shader_parameter("silk",silk)
	mat.set_shader_parameter("width",width)
	mat.set_shader_parameter("twist",twist)
	mat.set_shader_parameter("offset",offset)
	var panel := g.attach(self,label,mat)
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
