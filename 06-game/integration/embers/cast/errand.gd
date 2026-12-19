extends Node3D
## Second instance of Shuran's fully skinned craftsman. Only the pose
## targets are local. The two actors have independent rigs and dyes.
const K=preload("res://world/architecture/study.gd")
const Wrist=preload("res://player/wrist.gd")
const Palm=preload("res://player/shuran_v11/fit.gd")
const Pail=preload("res://integration/embers/craft/WaterPail.scn")
var costume:=preload("res://integration/embers/cast/ensemble.gd").new()
var stride:=.0
var body:Node3D
var head:Node3D
var right:=Wrist.new()
var lower:Node3D
var left:Node3D
var bucket:Node3D

func build() -> void:
	name="WaterCarrier"
	body=K.pivot(self,"Spine",Vector3(0.,.919,0.))
	head=K.pivot(body,"Gaze",Vector3(0.,.555,0.))
	left=K.pivot(body,"FreeShoulder",Vector3(.192,.419,0.))
	lower=K.pivot(self,"Elbow")
	K.shadow(self,Vector3(.0,.024,.02),Vector2(.91,.68))
	add_child(right)
	right.build(false,true)
	if not costume.dress(self,"Carpenter",[right]):
		push_error("Missing the water carrier's skinned mesh")
		return
	# The close hand on the moving handle uses Shuran's detailed
	# palm with the wrist rig. No duplicate arm, hand or sleeve.
	if "--classic-palms" not in OS.get_cmdline_user_args():
		var finish:ShaderMaterial=right.form.pigment
		finish.shader=preload("res://integration/embers/cast/waterhand.gdshader")
		for layer in [&"dermis",&"detail",&"horn"]:
			finish.set_shader_parameter(layer,Palm.PALM.get_meta(layer))
		right.form.palm.mesh=Palm.PALM
	costume.model.name="ShuranBearer"
	costume.speaker="b"
	costume.garment.set_shader_parameter("bearer",true)
	scale=Vector3(.957,.961,.957)
	bucket=Pail.instantiate()
	add_child(bucket)

func carry(t:float,w:float,heat:float,call:float,voice:Node) -> void:
	if not bucket: return
	var swing:=sin(stride)*w
	var rise:=absf(swing)*(.024+.01*heat)
	body.position.y=.919+.004*sin(t*2.)+rise
	body.rotation=Vector3(.056*w+.151*heat,.054*swing,.05+.012*cos(t*2.))
	head.rotation=Vector3(.072+.021*sin(t*1.8),sin(.918*t)*(.136+.37*heat),.133*call)
	var beckon:=call*(.5+.5*sin(t*4.6))
	left.rotation=Vector3(.364*swing-.164-.85*heat-.23*call-.208*beckon,-.084*call,.087+.197*call+.116*beckon)
	var hook:=body.transform*Vector3(-.396,.018+.073*heat+.026*cos(stride)*w,.08+.148*heat-.087*swing)
	# The bail runs along local X. Keep it across the knuckles as
	# the pail rocks, with the back of the hand facing outwards.
	var yaw:=PI*.5-.157-.043*swing
	var knuckles:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var dorsal:=Vector3(-1.,-.096,.0).slide(knuckles).normalized()
	var pose:=Basis(knuckles,dorsal,knuckles.cross(dorsal))
	right.basis=pose
	right.position=hook-pose*Wrist.GRIP
	right.pose(.28,.985,5.)
	lower.position=body.transform*Vector3(-.303,.191,-.15+.11*heat-.053*swing)
	bucket.position=hook
	bucket.rotation=Vector3(.134*swing+.028*sin(t*2.18),yaw,-.107-.027*heat)
	var slope:=(-.49*cos(rotation.y)) if position.z>10.94 and position.z<17.43 and absf(absf(position.x)-8.33)<1.65 else .0
	costume.carpenter(self,w,slope,.011)
	costume.speak(voice,t,heat*.77)
