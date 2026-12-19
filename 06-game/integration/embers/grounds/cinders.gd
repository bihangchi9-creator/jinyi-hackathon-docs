extends MultiMeshInstance3D
## Flakes leave the coal rather than following it like a glowing string.
## Their birth, arc and cooling are pure functions of the observed time.
const FLECKS:=43
const SMOKE:=16
var seed_data:Array[Vector4]=[]

func assemble() -> void:
	name="Flakes"
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad:=QuadMesh.new()
	quad.size=Vector2(2.,2.)
	var program:=ShaderMaterial.new()
	program.shader=preload("res://integration/embers/grounds/cinders.gdshader")
	quad.material=program
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=quad
	multimesh.instance_count=FLECKS+SMOKE
	multimesh.visible_instance_count=0
	# This node is in the same coordinates as the west bay.
	multimesh.custom_aabb=AABB(Vector3(-13.,-.1,-8.4),Vector3(7.4,4.1,6.6))
	var dice:=RandomNumberGenerator.new()
	dice.seed=1644
	for i in FLECKS+SMOKE:
		seed_data.append(Vector4(dice.randf(),dice.randf(),dice.randf(),dice.randf()))

func sample(bay:Node3D,seconds:float,stop:float) -> void:
	var count:=0
	if seconds>.0 and seconds<stop+1.46:
		for i in seed_data.size():
			var f:=seed_data[i]
			var ash:=i>=FLECKS
			var life:float=.594+.411*f.w if ash else .128+.41*f.w
			var age:=fposmod(seconds+f.x*life,life*(1. if ash else 1.93))
			var born:=seconds-age
			if age>life or born<.0 or born>stop: continue
			var u:=born*.2
			var shift:Vector3=bay.trajectory(u)
			var exit_speed:Vector3=(bay.trajectory(u+.002)-shift)*100.
			var roll:=f.z*TAU+sin(born*12.+f.y*5.)
			var swirl:=Vector3(sin(roll),cos(roll),f.y-.5)
			if ash:
				shift+=age*(.17*exit_speed+Vector3(.207,.359,.17)+.114*swirl)
			else:
				shift+=age*(exit_speed*(.264+.455*f.z)+.651*swirl+Vector3.DOWN*age*1.896)
			if u<.42:
				# Paper and the outer plate also catch detached sparks.
				var z:float=bay.WINDOW.z-(.191 if stop<2. else .017)
				shift.z=minf(shift.z,z)
			var radius:=.0012+.00361*f.x*f.x
			if ash: radius=.036+age*(.146+.087*f.y)
			var heat:=age/life
			var strength:=smoothstep(.0,.087,heat)*(1.-smoothstep(.34,.996,heat))
			multimesh.set_instance_transform(count,Transform3D(Basis.IDENTITY,shift))
			multimesh.set_instance_custom_data(count,Color(radius,heat,roll,-strength if ash else strength))
			count+=1
	multimesh.visible_instance_count=count
