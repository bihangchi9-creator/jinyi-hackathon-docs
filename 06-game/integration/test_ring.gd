extends StaticBody3D
## Reversible brass gimbal for integration tests. No mission state or win condition.
signal state_changed(id: StringName, value: float)
const F = preload("res://world/architecture/fabric.gd")
const BRONZE := Color("ae723b")
const VERDIGRIS := Color("36584f")
const TRIM := Color("e2ae56")
const SWEEP := PI*.83
const ID := &"sample_ring"
var focused := false
var direction := 1.
var turning := false
var value := 0.0

func _ready() -> void:
	var fixed := F.new(self)
	fixed.band(F.STONE,Vector3.ZERO,PackedVector2Array([
		Vector2(.48,.002),Vector2(.48,.14),Vector2(.42,.18),Vector2(.41,.23),
		Vector2(.33,.25),Vector2(.27,.31),Vector2(.26,.62),Vector2(.32,.65),
		Vector2(.39,.68),Vector2(.39,.74),Vector2(.27,.77),Vector2(.0,.77)]),F.GREY,8)
	fixed.column_solid(Vector3.ZERO,.46,.76)
	fixed.column_solid(Vector3.UP*.76,.38,1.18)
	for y in [.21,.34,.58,.69,.75]:
		var radius := .413 if y <.24 or y>.64 else .274
		fixed.rod(F.BRASS,Vector3.UP*y,Vector3.UP*(y+.024),radius,radius,BRONZE,8)
	fixed.rod(F.BRASS,Vector3.UP*.72,Vector3.UP*1.9,.032,.031,TRIM,16)
	for side in [-1.,1.]:
		var x: float = .403*side
		fixed.rod(F.BRASS,Vector3(x*.61,.75,0),Vector3(x,.98,0),.048,.032,BRONZE,12)
		fixed.rod(F.BRASS,Vector3(x,.98,0),Vector3(side*.52,1.31,0),.032,.047,VERDIGRIS,12)
		fixed.rod(F.BRASS,Vector3(x,1.31,0),Vector3(side*.57,1.31,0),.038,.04,TRIM,14)
	_band(fixed,Vector3.UP*1.31,.51,.031,BRONZE,Basis.IDENTITY)
	fixed.flush()
	var orbit := F.new($Pivot)
	_band(orbit,Vector3.ZERO,.433,.026,TRIM,Basis.IDENTITY)
	_band(orbit,Vector3.ZERO,.335,.023,VERDIGRIS,Basis(Vector3.RIGHT,.93))
	for i in 24:
		var beam := Vector3.UP.rotated(Vector3.BACK,i*TAU/24.)
		orbit.rod(F.BRASS,beam*.419,beam*(.337 if i%3==0 else .395),.009,.009,BRONZE,6)
	orbit.rod(F.BRASS,Vector3(-.337,0,0),Vector3(.48,0,0),.016,.011,TRIM)
	orbit.rod(F.LACQUER,Vector3(-.373,0,0),Vector3(-.29,0,0),.006,.07,Color("c33f24"),12)
	orbit.band(F.BRASS,Vector3.ZERO,PackedVector2Array([
			Vector2(.001,-.115),Vector2(.08,-.086),Vector2(.113,0),
			Vector2(.08,.086),Vector2(.001,.115)]),TRIM,24)
	orbit.flush()
	$Pivot.rotation.y = -.34

func _band(f: F,center: Vector3,r: float,w: float,tint: Color,frame: Basis) -> void:
	for i in 56:
		var a := Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/56.)
		var b := Vector3.RIGHT.rotated(Vector3.BACK,(i+1)*TAU/56.)
		f.rod(F.BRASS,center+frame*a*r,center+frame*b*r,w,w,tint,10)

func contact_position() -> Vector3:
	return $Pivot.global_position

func highlight(selected: bool) -> void:
	focused = selected

func operate(phase: StringName, strength: float, dt: float) -> void:
	match phase:
		&"pressed":
			if value >= 1.:
				direction = -1.
			elif value <= 0.:
				direction = 1.
			turning = true
		&"held":
			if not turning:
				return
			var before := value
			var angle := clampf($Pivot.rotation.y+.34+direction*strength*dt*1.53,0.,SWEEP)
			$Pivot.basis = Basis(Vector3.UP,angle-.34)
			value = clampf(angle/SWEEP,0.,1.)
			if value != before:
				state_changed.emit(ID,value)
			if value >= 1. or value <= 0.:
				turning = false
		&"released",&"canceled":
			turning = false

func _process(dt: float) -> void:
	var target := .11+.44*value+(.31 if focused else .0)+(.35 if turning else .0)
	$Heart.light_energy = lerpf($Heart.light_energy,target,1.-exp(-dt*7.))
