extends RefCounted
## Counterpart of the actor under the existing blocking rig. All calculations
## below are in metres (+Z forward). The scene retains its own bind, bone
## names and twist chains. No clip player or accumulated deltas on rewind.
const SOURCE := "res://integration/embers/cast/rigs/%s.tscn"
const Sounding = preload("res://integration/embers/cast/diction.gd")
const FEATURES := {
	"Carpenter": ["f",Vector4(-.039,1.574,.025,1.574),Vector2(-.007,1.509),Color("ac805e"),Vector3(1.,1.,.984),Vector3(1.18,1.56,1.94)],
	"Visitor": ["c",Vector4(-.04,1.196,.025,1.196),Vector2(-.007,1.135),Color("efb57e"),Vector3(.978,.972,.96),Vector3(2.18,2.64,2.67)],
	"Weaver": ["w",Vector4(-.030,1.427,.042,1.427),Vector2(.008,1.366),Color("eeb089"),Vector3(.924,.881,.864),Vector3(2.478,3.16,3.79)]
}
var garment := ShaderMaterial.new()
var speaker: String
var actor: Node3D
var model: Node3D
var rig: Skeleton3D
var unit: float
var index := {}
var neutral: Array[Transform3D] = []
var to_rig: Transform3D
var from_rig: Transform3D
var trunk: Transform3D
var offset: Vector3
var arms: Array[Vector3i] = []
var legs: Array[Vector3i] = []

func dress(root: Node3D,role: String,contacts: Array) -> bool:
	var path := SOURCE % role
	if not ResourceLoader.exists(path): return false
	var scene := load(path) as PackedScene
	if scene==null: return false
	var candidate := scene.instantiate() as Node3D
	if candidate==null: return false
	rig = candidate.get_node_or_null("Visual/Rig/Body/Armature/Skeleton3D")
	if not rig:
		candidate.free()
		return false
	for i in rig.get_bone_count(): index[String(rig.get_bone_name(i))] = i
	var required := ["Hip","Waist","NeckTwist01","Head"]
	for p in ["R_","L_"]:
		for k in ["Upperarm","Forearm","Hand","Thigh","Calf","Foot"]:
			required.append(p+k)
	for k in required:
		if not index.has(k):
			candidate.free()
			return false
	for p in ["R_","L_"]:
		arms.append(Vector3i(index[p+"Upperarm"],index[p+"Forearm"],index[p+"Hand"]))
		legs.append(Vector3i(index[p+"Thigh"],index[p+"Calf"],index[p+"Foot"]))
	actor = root
	unit = actor.scale.x
	# Keep the same grip nodes and their articulated fingers. Never disturb
	# triggers, sound emitters, contact shadows, targets or the actor itself.
	for surface in actor.find_children("*","GeometryInstance3D",true,false):
		if surface.name.begins_with("FootShadow"): continue
		var keep := false
		for part in contacts:
			if part.is_ancestor_of(surface): keep=true
		if not keep:
			surface.hide()
	model = candidate
	model.name = "Shuran"+role
	model.rotation.y = PI
	model.scale = Vector3.ONE/unit
	actor.add_child(model)
	var cursor: Node3D = rig
	from_rig = Transform3D.IDENTITY
	while cursor!=actor:
		from_rig = cursor.transform * from_rig
		cursor = cursor.get_parent() as Node3D
	from_rig = from_rig.scaled(Vector3.ONE*unit)
	to_rig = from_rig.affine_inverse()
	for i in rig.get_bone_count(): neutral.append(from_rig*rig.get_bone_global_pose(i))
	var features: Array=FEATURES[role]
	speaker=features[0]
	garment.shader=preload("res://integration/embers/cast/actor.gdshader")
	garment.set_shader_parameter("sight",features[1])
	garment.set_shader_parameter("lip",features[2])
	garment.set_shader_parameter("lid",features[3])
	garment.set_shader_parameter("grade",features[4])
	for part in contacts:
		part.form.pigment.set_shader_parameter("complexion",features[5])
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.extra_cull_margin = .9
		var cloth: BaseMaterial3D = mesh.mesh.surface_get_material(0)
		garment.set_shader_parameter("dye",cloth.albedo_texture)
		if role=="Carpenter":
			# The original rig blended the fingertips into the tool pouch.
			# Same source vertices, UVs, bindings and LODs, with the two
			# disconnected surfaces weighted independently below the elbow.
			mesh.mesh=preload("res://integration/embers/cast/WorkSleeve.res")
		mesh.material_override=garment
	return true

func speak(voice: Node,t: float,strain: float) -> void:
	if not rig or not actor.visible: return
	var syllable:=.0
	if speaker==voice.role and voice.rest>.0 and voice.speaker.playing:
		syllable=Sounding.syllable(voice.phrase,voice.pulse)
	var phase:=fposmod(t+(.43 if speaker=="w" else 1.83),8.24)
	var blink:=absf(phase-2.44)
	blink=minf(blink,absf(phase-6.99))
	if speaker=="c": blink=minf(blink,absf(phase-3.01))
	garment.set_shader_parameter("expression",Vector2(syllable,1.-smoothstep(.017,.102,blink)))
	garment.set_shader_parameter("effort",strain)

func _write(id: int,delta: Basis,pos: Vector3) -> void:
	rig.set_bone_global_pose(id,to_rig*Transform3D(delta*neutral[id].basis,pos))

func spine(body: Node3D,head: Node3D,hip: float) -> void:
	var pivot := neutral[index.Hip].origin
	offset = (body.position-Vector3.UP*hip)*unit
	var tilt := body.basis.orthonormalized()
	trunk = Transform3D(tilt,pivot+offset-tilt*pivot)
	_write(index.Hip,Basis.IDENTITY,pivot+offset)
	_write(index.Waist,tilt,trunk*neutral[index.Waist].origin)
	# Turn at both ends of the neck, even when looking behind.
	var glance := head.basis.orthonormalized()
	var neck := trunk*neutral[index.NeckTwist01].origin
	var nod := tilt*Basis.IDENTITY.slerp(glance,.53)
	_write(index.NeckTwist01,nod,neck)
	var pos:=neck+nod*(neutral[index.Head].origin-neutral[index.NeckTwist01].origin)
	_write(index.Head,tilt*glance,pos)
	var normal:Basis=(tilt*glance).transposed()
	var retarget:=Transform3D(normal,neutral[index.Head].origin-normal*pos)
	garment.set_shader_parameter("bind_face",retarget*from_rig)

func _chain(ids: Vector3i,start: Vector3,goal: Vector3,pole: Vector3,end_basis: Basis,arm: bool) -> void:
	var proximal := neutral[ids.y].origin-neutral[ids.x].origin
	var distal := neutral[ids.z].origin-neutral[ids.y].origin
	var a := proximal.length()
	var b := distal.length()
	var d := maxf(start.distance_to(goal),.001)
	var ray := (goal-start)/d
	# Protract the shoulder before asking a shorter sleeve to span the last
	# centimetres. Neither the player's mark nor the contact point is moved.
	if arm:
		var slide := clampf((d-a-b+.012)*.73,.0,.057)
		start += ray*slide
		d -= slide
	var plane := pole.slide(ray).normalized()
	var along := clampf((d*d+a*a-b*b)/(2.*d),.26*d,.74*d) if d<a+b else d*a/(a+b)
	var rise := sqrt(maxf(.00007,a*a-along*along))
	var hinge := start+ray*along+plane*rise
	var upper := Basis(Quaternion(proximal.normalized(),start.direction_to(hinge)))
	var fore := Basis(Quaternion(distal.normalized(),hinge.direction_to(goal)))
	_write(ids.x,upper,start)
	_write(ids.y,fore,hinge)
	# No finger bones on these three source meshes. Tuck only the rigid
	# terminal, under the existing moving cuff. An unused hand stays native.
	_write(ids.z,fore*end_basis if arm else end_basis,goal)

func arm(i: int,wrist: Vector3,elbow: Vector3,gripping:=true) -> void:
	var a := trunk*neutral[arms[i].x].origin
	var b := wrist*unit
	var guide := (elbow*unit-a).slide(a.direction_to(b))
	var side := 2.*i-1.
	var bend := trunk.basis*Vector3(.56*side,-.44,-.783)
	var facing := Basis.from_scale(Vector3.ONE*.012) if gripping else Basis.IDENTITY
	_chain(arms[i],a,b,guide+bend*.067,facing,true)

func leg(i: int,foot: Vector3,angle: Basis,knee: Vector3) -> void:
	var ids := legs[i]
	var a := neutral[ids.x].origin+offset
	_chain(ids,a,foot,knee,angle,false)

func carpenter(worker: Node3D,weight: float,ground_slope: float,overlap:=.0) -> void:
	if not rig or not actor.visible: return
	spine(worker.body,worker.head,.919)
	arm(0,worker.right.position-worker.right.basis.z*overlap,worker.lower.position)
	var free: Transform3D = worker.body.transform*worker.left.transform
	arm(1,free*Vector3(.039,-.496,.119),free*Vector3(.068,-.262,.0),false)
	for i in 2:
		var side := 2.*i-1.
		var p: float = fposmod(worker.stride+i*PI,TAU)/PI
		var up := maxf(.0,sin(PI*p))*weight
		var stride := (.593*smoothstep(.0,1.,p) if p<=1. else .593*(2.-p))-.2965
		var q := neutral[legs[i].z].origin
		q.x -= side*.045*weight
		q.z += stride*weight
		q.y += .006 + .107*up*up + q.z*ground_slope - .026*smoothstep(16.96,17.39,actor.position.z)
		leg(i,q,Basis(Vector3.RIGHT,.236*sin(TAU*p)*up),Vector3(.22*side,.0,1.))


func visitor(scene: Node3D) -> void:
	if not rig: return
	spine(scene.body,scene.head,scene.Step.HIP-.004)
	speak(scene.host.cast,scene.living,.0)
	for i in 2:
		var fore: Transform3D=scene.body.transform*scene.arms[i].transform*scene.elbows[i].transform
		arm(i,fore*scene.visitor.ends[i].position,fore.origin,i==0)
		# Reuse each planted contact in world space, including the heading
		# through the last half turn. Only the height of the ankle changes.
		var shoe: Node3D=scene.steps[i].shoe
		var q:=shoe.position*unit
		q.y+=neutral[legs[i].z].origin.y-scene.Step.ANKLE*unit+.003
		var toe:=shoe.basis*Vector3.BACK
		leg(i,q,shoe.basis,Vector3(.11*(2.*i-1.),.0,.79)+toe*.19)

func weaver(stage: Node3D) -> void:
	if not rig or not actor.visible: return
	spine(actor.body,actor.head,.919)
	for i in 2:
		var wrist: Node3D = stage.sleeves.wrists[i]
		arm(i,wrist.position,stage.sleeves.elbows[i])
		var shoe: Node3D=stage.stance.boots[i]
		var q:=shoe.position*unit
		var angle:=shoe.basis.orthonormalized()
		# The slipper pivot on the rig is near the sole, not the ankle.
		# Retain the actual step phase and counter the pitch at the toe.
		q.y+=neutral[legs[i].z].origin.y-stage.stance.ANKLE*unit+.007
		q.y+=maxf(.0,.118*angle.get_euler().x)
		var slope:float=-.49 if actor.position.z>10.94 and actor.position.z<17.43 else .0
		q.y+=q.z*slope*cos(actor.rotation.y)-.026*smoothstep(16.96,17.39,actor.position.z)
		var side:=2.*i-1.
		leg(i,q,angle,Vector3(side*.29,.0,1.))
