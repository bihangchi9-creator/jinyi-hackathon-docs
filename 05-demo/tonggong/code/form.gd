extends RefCounted

const FACE: Font = preload("res://art/LXGWWenKai-Regular.ttf")
const INK: Font = preload("res://art/MaShanZheng-Regular.ttf")

static func base(parent:Node3D,id:String,p:Vector3=Vector3.ZERO)->Node3D:
	var node:Node3D=Node3D.new()
	node.name=id
	parent.add_child(node)
	node.position=p
	return node

static func paint(color:String,metal:float=0.0,rough:float=.52,glow:float=0.)->StandardMaterial3D:
	var m:StandardMaterial3D=StandardMaterial3D.new()
	m.albedo_color=Color(color)
	m.metallic=metal
	m.roughness=rough
	if glow>0:
		m.emission_enabled=true
		m.emission=m.albedo_color
		m.emission_energy_multiplier=glow
	if m.albedo_color.a<.99:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

static func mesh(parent:Node3D,pos:Vector3,geo:Mesh,mat:Material)->MeshInstance3D:
	var n:MeshInstance3D=MeshInstance3D.new()
	n.mesh=geo
	n.material_override=mat
	parent.add_child(n)
	n.position=pos
	return n

static func box(parent:Node3D,pos:Vector3,size:Vector3,mat:Material)->MeshInstance3D:
	var b:BoxMesh=BoxMesh.new()
	b.size=size
	return mesh(parent,pos,b,mat)

static func ball(parent:Node3D,pos:Vector3,d:Vector3,mat:Material)->MeshInstance3D:
	var b:SphereMesh=SphereMesh.new()
	b.radius=.5
	b.height=1.
	b.radial_segments=28
	b.rings=16
	var n:MeshInstance3D=mesh(parent,pos,b,mat)
	n.scale=d
	return n

static func disc(parent:Node3D,pos:Vector3,r:float,h:float,mat:Material,top:float=-1.,sides:int=40)->MeshInstance3D:
	var b:CylinderMesh=CylinderMesh.new()
	b.height=h
	b.bottom_radius=r
	b.top_radius=top if top>=0. else r
	b.radial_segments=sides
	b.rings=1
	return mesh(parent,pos,b,mat)

static func stick(parent:Node3D,a:Vector3,b:Vector3,r:float,mat:Material,r2:float=-1.)->MeshInstance3D:
	var n:MeshInstance3D=disc(parent,(a+b)*.5,r,a.distance_to(b),mat,r2,16)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func ring(parent:Node3D,p:Vector3,r:float,t:float,m:Material,up:bool=false)->MeshInstance3D:
	var b:TorusMesh=TorusMesh.new()
	b.inner_radius=r-t
	b.outer_radius=r+t
	b.rings=48
	b.ring_segments=10
	var n:MeshInstance3D=mesh(parent,p,b,m)
	if up: n.rotation.x=PI*.5
	return n

static func ink(parent:Node3D,p:Vector3,s:String,h:float,c:String,flat:bool=true)->Label3D:
	var label:Label3D=Label3D.new()
	label.font=FACE
	label.modulate=Color(c)
	label.font_size=84
	label.outline_size=0
	label.pixel_size=h/84.
	label.text=s
	label.double_sided=false
	label.shaded=true
	label.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
	parent.add_child(label)
	label.position=p
	if flat: label.rotation.x=-PI*.5
	return label

static func hit(parent:Node3D,id:String,at:Vector3,d:Vector3)->StaticBody3D:
	var body:StaticBody3D=StaticBody3D.new()
	body.name=id
	var shape:CollisionShape3D=CollisionShape3D.new()
	var volume:BoxShape3D=BoxShape3D.new()
	volume.size=d
	shape.shape=volume
	body.add_child(shape)
	parent.add_child(body)
	body.position=at
	body.collision_layer=0
	base(body,"ModelAnchor")
	return body
