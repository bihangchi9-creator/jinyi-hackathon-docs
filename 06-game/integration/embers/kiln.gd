extends RefCounted
## Each fragment uses a disjoint subset of the intact lamp's textured faces.
## Rewind and fall sample the same pivot, contact instant and rigid trajectories.
const Fittings=preload("res://integration/embers/craft/fittings.gd")
const K = preload("res://world/architecture/study.gd")
const JADE := Color("50968c")
const LINING := Color("a5cfc1")
const GOLD := Color("dab370")
const CLAY := Color("e3c496")
const AXIS := Vector3(.8,0.,-.6)
const POSE := 1.591
const SIZE := .713
const PLACE := Vector3(3.137,.1802,1.006)
const EDGE_TIME := .846
const WICK_TIP := Vector3(.0305,.382,-.0023)
var parts := []

func cast_into(o: Node3D) -> void:
	var batch:=Fittings.make(Fittings.OIL)
	o.lamp=K.pivot(o,"LotusLamp")
	o.lamp.scale=Vector3.ONE*SIZE
	o.shards=K.pivot(o,"LotusPieces",Vector3(PLACE.x,0.,PLACE.z))
	o.shards.scale=Vector3.ONE*SIZE
	o.shards.hide()
	for v:MeshInstance3D in batch.get_children():
		v.owner=null
		batch.remove_child(v)
		if v.name==&"Offering":
			o.lamp.add_child(v)
			continue
		o.shards.add_child(v)
		o.fragments.append(v)
		var center:=v.position
		var mid:=atan2(-center.z,center.x)
		var i:=parts.size()
		var turn:=float(i)*2.399963
		var r:=.152+.434*sqrt(float(i+1)/27.)
		var rest:=Vector3(.094+r*sin(turn),0.,.194+.82*r*cos(turn))
		var rot:=Basis(Vector3.UP,turn+.624)*Basis(Vector3.BACK,PI*.5+.46*sin(i*17.))*Basis(Vector3.UP,-mid)
		for vertex in v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			rest.y=maxf(rest.y,.002-(rot*vertex).y)
		var axis:=Vector3(cos(turn),.15*sin(i),sin(turn)).normalized()
		parts.append({"center":center,"rest":rest,"rot":rot,"axis":axis,"time":.335+.261*(.5+.5*sin(i*643.2))})
	batch.free()

func sample(o: Node3D, t: float, falling: bool, remove: bool) -> void:
	var hit := clampf((t-.715)/.131,0.,1.) if falling else 0.
	var angle := POSE*(.17*hit+.83*hit*hit)
	var contact := Basis(AXIS,angle)
	o.hit = hit
	o.lamp.visible = not remove and hit<1.
	o.shards.visible = not remove and hit>=1.
	var offset := 1.-pow(1.-hit,1.94)
	o.lamp.position = Vector3(lerpf(o.ORIGIN.x,PLACE.x,offset),.96,lerpf(o.ORIGIN.z,PLACE.z,offset))
	o.lamp.position.y -= (.96-PLACE.y*SIZE)*pow(maxf(.0,(hit-.318)/.682),2.)
	o.lamp.position.y += .087*sin(PI*hit)
	o.lamp.basis = contact.scaled(Vector3.ONE*SIZE)
	if not o.shards.visible:
		return
	var duration := maxf(0.,(t-EDGE_TIME)*5.55)
	for i in parts.size():
		var p: Dictionary = parts[i]
		var v: Node3D = o.fragments[i]
		var start: Vector3 = contact*p.center+Vector3.UP*PLACE.y
		var u := clampf(duration/p.time,0.,1.)
		var bounce := clampf((duration-p.time)/.157,0.,1.)
		v.position = start.lerp(p.rest,u*(1.09-.09*u))
		v.position.y = lerpf(start.y,p.rest.y,u)+4.905*p.time*p.time*u*(1.-u)+.031*4.*bounce*(1.-bounce)
		var tumble := TAU*u+.27*sin(PI*bounce)
		v.basis = Basis(p.axis,tumble)*contact.slerp(p.rot,u)
