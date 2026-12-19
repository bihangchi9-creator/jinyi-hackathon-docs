extends Node3D
## Optional memory. The cup can be kept intact, but the original sound is
## tied to the remembered moment, independently of the current contact.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const WHITE := Color("b9c7b7")
const BLUE := Color("31526e")
const HIT := 4.69
const DROP := .371
const EDGE := .33
const TOP := .676
var table: StaticBody3D
var cup: Node3D
var chips: Array[MeshInstance3D] = []
var pressure: MeshInstance3D
var elapsed := 0.
var moment := 0.
var caught := false
var broken := false
var heard := false
var sound_time := 0.
var repeat := false
var game: Node3D

func build(host: Node3D) -> void:
	game = host
	name = "Tea"
	position = Vector3(-.406,0,1.697)
	table = K.hitbox(self,"Stool",Vector3(0,TOP*.5,0),Vector3(.65,TOP,.392))
	var g := F.new(self)
	g.box(F.HARDWOOD,Vector3(0,TOP-.034,0),Vector3(.66,.068,.402),F.DARK)
	g.box(F.HARDWOOD,Vector3(0,TOP-.088,0),Vector3(.59,.046,.334),F.TIMBER)
	for x in [-.246,.246]:
		for z in [-.137,.137]:
			g.box(F.HARDWOOD,Vector3(x,.307,z),Vector3(.06,.614,.057),F.TIMBER)
		g.box(F.HARDWOOD,Vector3(x,.13,0),Vector3(.045,.042,.262),F.TIMBER)
	g.box(F.HARDWOOD,Vector3(0,.22,0),Vector3(.5,.031,.04),F.DARK)
	g.flush()
	K.shadow(self,Vector3(0,.018,0),Vector2(1.02,.72))
	cup=porcelain(self)
	for i in 9:
		var chip := K.new()
		var a := TAU*i/9.
		var p := Vector3.RIGHT.rotated(Vector3.UP,a)
		var q := p.rotated(Vector3.UP,TAU/9.)
		for j in 2:
			var h := j*.035
			var r := .026+.03*j
			chip.quad(p*r+Vector3.UP*h,q*r+Vector3.UP*h,q*(r+.028)+Vector3.UP*(h+.035),p*(r+.028)+Vector3.UP*(h+.035),WHITE)
		chip.rod(p*.079+Vector3.UP*.062,q*.079+Vector3.UP*.062,.002,.002,BLUE)
		chips.append(chip.attach(self,"Porcelain",K.finish(.24)))
	var ripple := K.new()
	ripple.ring(Vector3.ZERO,.1,.0026,Color("eab767"),Basis(Vector3.RIGHT,PI*.5))
	pressure = ripple.attach(self,"Aftertone",K.finish(1.6))
	pressure.position = Vector3(.594,.035,.158)
	reset(false)
	activate(false)

func activate(on: bool) -> void:
	visible = on
	table.collision_layer = 4 if on else 0

func reset(second: bool) -> void:
	elapsed = 0.
	moment = 0.
	heard = false
	caught = false
	broken = false
	sound_time = 0.
	repeat = second
	model()

func point() -> Vector3:
	return pressure.global_position if broken else cup.global_position+Vector3.UP*.048

func tick(dt: float, rewinding: bool) -> void:
	elapsed += dt
	if rewinding:
		moment = move_toward(moment,HIT-2.5,dt*1.67)
	elif not caught:
		moment = move_toward(moment,HIT+.73,dt)
	if not heard and elapsed>=HIT:
		heard = true
		game.sound(&"porcelain",pressure.global_position,.74)
		if repeat and rewinding and moment<HIT-DROP:
			caught = true
			game.game.resolved.emit(&"teacup",true)
	if heard:
		sound_time += dt
	model()

func model() -> void:
	var slide := smoothstep(HIT-2.54,HIT-DROP,moment)
	var t := clampf(moment-(HIT-DROP),0.,DROP)
	cup.position = Vector3(lerpf(-.194,EDGE,slide)+t*.71,TOP-4.905*t*t,.026+slide*.063+t*.19)
	cup.rotation.z = -.069*sin(slide*PI*6.)-t*4.8
	broken = moment>=HIT
	cup.visible = not broken
	pressure.visible = heard and sound_time<.48
	pressure.scale = Vector3.ONE*(1.+sound_time*3.6) if pressure.visible else Vector3.ONE
	for i in chips.size():
		var chip := chips[i]
		chip.visible = broken
		if broken:
			var f := minf(1.,(moment-HIT)/.58)
			var u := f*(2.-f)
			var d := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/9.)
			chip.position = Vector3(.59,.018,.156)+d*((.15+.071*(i%3))*u)
			chip.position.y += absf(sin(f*PI*2.))*.17*(1.-f)
			chip.rotation = Vector3(u*(i%3-1)*.23,.39*u,u*(i%2-.5)*.33)

static func porcelain(parent:Node3D) -> MeshInstance3D:
	var ceramic := K.new()
	ceramic.loft([Vector3(.032,0,.032),Vector3(.033,.011,.033),Vector3(.052,.021,.052),
		Vector3(.074,.043,.074),Vector3(.084,.077,.084),Vector3(.079,.077,.079),
		Vector3(.065,.042,.065),Vector3(.037,.022,.037),Vector3(.001,.019,.001)],Vector3.ZERO,WHITE)
	for radius in [.081,.079]:
		ceramic.ring(Vector3.UP*(.064 if radius>.08 else .059),radius,.0018,BLUE,Basis(Vector3.RIGHT,PI*.5))
	ceramic.ring(Vector3.UP*.077,.082,.003,WHITE,Basis(Vector3.RIGHT,PI*.5))
	ceramic.ring(Vector3.UP*.008,.032,.002,BLUE,Basis(Vector3.RIGHT,PI*.5))
	return ceramic.attach(parent,"Cup",K.finish(.13,.041))
