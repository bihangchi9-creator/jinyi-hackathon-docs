extends Node3D

const F=preload("res://code/form.gd")
const Props=preload("res://atelier/props.gd")
const Kit=preload("res://instruments/kit.gd")
const Hands=preload("res://atelier/hands.gd")
const L:Vector3=Vector3(-1.97,.535,.43)
const R:Vector3=Vector3(1.97,.535,.43)
const HOME:Vector3=Vector3(1.64,.164,1.86)
const NEW:Vector3=Vector3(-1.64,.164,1.86)
const A:Vector3=Vector3(-.89,.203,1.64)
const B:Vector3=Vector3(0.,.203,1.64)
const C:Vector3=Vector3(.89,.203,1.64)
const TRAY:Vector3=Vector3(1.86,.128,1.66)
const MOUNT:Vector3=Vector3(.24,1.95,.94)
const P:Vector3=Vector3(0,0,1.)
var dark:StandardMaterial3D=F.paint("201716",.21,.44)
var bronze:StandardMaterial3D=F.paint("c18b4c",.74,.27)
var red:StandardMaterial3D=F.paint("9d2817",.05,.5,.1)
var paper:StandardMaterial3D=F.paint("dec899")
var honey:StandardMaterial3D=F.paint("ffbb58",.31,.26,2.25)
var cold:StandardMaterial3D=F.paint("aefaff",.03,.29,2.5)
var item:Dictionary[String,StaticBody3D]={}
var ancient:Node3D
var glove:Node3D
var hammer:Node3D
var grit:Node3D
var silt:ShaderMaterial=ShaderMaterial.new()
var leak:Node3D
var trace:Node3D
var fitting:Node3D
var clouds:Node3D
var seam:Node3D
var rack:Node3D
var clay:Node3D
var stamp:Node3D
var shelf:Node3D
var home_tray:Node3D
var sample_tray:Node3D
var glass_trace:Node3D

func add_item(id:String,at:Vector3,dims:Vector3,model:Node3D=null)->Node3D:
	var body:StaticBody3D=F.hit(self,id,at,dims)
	item[id]=body
	var a:Node3D=body.get_node("ModelAnchor")
	if model: a.add_child(model)
	return a

func populate()->void:
	add_item("stone",R,Vector3(1.11,.16,.46),Props.make("stone"))
	add_item("pad",R+Vector3.UP*.11,Vector3(.79,.091,.32),Props.make("pad"))
	add_item("lamp",Vector3(-3.1,1.68,1.55),Vector3(.5,.78,.48),Kit.make("lamp"))
	add_item("brush",Vector3(2.66,.082,1.87),Vector3(.65,.14,.24),Kit.make("brush"))
	add_item("left",L,Vector3(1.11,.17,.48))
	add_item("right",R,Vector3(1.11,.17,.48))
	add_item("water",Vector3(0,-.045,6.15),Vector3(14,.021,7.26))
	add_item("home",HOME-Vector3.UP*.11,Vector3(1.41,.128,.76))
	home_tray=Kit.make("tray")
	add_child(home_tray)
	home_tray.position=HOME-Vector3.UP*.109
	hammer=Props.make("mallet")
	add_child(hammer)
	ancient=Hands.make("old")
	glove=Hands.make("new")
	add_child(ancient)
	add_child(glove)
	_seat()
	_glaze()
	_silk()
	_last()

func _seat()->void:
	leak=F.base(self,"LightGap")
	F.box(leak,Vector3.ZERO,Vector3(1.08,.022,.016),cold)
	var wick:OmniLight3D=OmniLight3D.new()
	wick.light_color=Color("7eeaff")
	wick.light_energy=.12
	wick.omni_range=.51
	leak.add_child(wick)
	leak.visible=false
	trace=F.base(self,"Original")
	for i:int in 5:
		F.box(trace,Vector3(2.54+i*.043,.612,.42),Vector3(.007,.002,.135),F.paint("463c34")).rotation.y=-.41
		F.box(trace,Vector3(-2.56-i*.043,.612,.42),Vector3(.007,.002,.135),F.paint("463c34")).rotation.y=.54
	var strip:Node3D=add_item("rule",R+Vector3(0,-.067,.31),Vector3(.94,.067,.29))
	F.box(strip,Vector3.ZERO,Vector3(.90,.033,.22),bronze)
	for i:int in 21:
		F.box(strip,Vector3(-.4+i*.04,.017,.02),Vector3(.006,.002,.09 if i%5==0 else .04),dark)
	var photo:Node3D=add_item("record",Vector3(.47,.055,1.98),Vector3(.78,.082,.52))
	F.box(photo,Vector3.ZERO,Vector3(.78,.036,.52),paper)
	F.box(photo,Vector3(0,.021,-.05),Vector3(.68,.006,.282),dark)
	F.box(photo,Vector3(0,.027,-.05),Vector3(.51,.005,.190),F.paint("b9ac8a"))
	F.disc(photo,Vector3(.257,.032,-.05),.046,.005,dark)
	for i:int in 4:
		F.box(photo,Vector3(.035*i,.032,-.05),Vector3(.008,.004,.088),dark).rotation.y=-.4
	F.ink(photo,Vector3(0,.022,.163),"存  照    ·    阶  右",.067,"342421")
	item.record.rotation.y=-.13
	grit=F.base(item.stone,"Sediment",Vector3(0,.079,0))
	silt.shader=preload("res://shaders/dirt.gdshader")
	silt.set_shader_parameter("dust_map",$Rain.floor_mat.get_shader_parameter("grain"))
	var skin:PlaneMesh=PlaneMesh.new()
	skin.size=Vector2(.96,.406)
	F.mesh(grit,Vector3.ZERO,skin,silt).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grit.visible=false

func _glaze()->void:
	rack=F.base(self,"Platform")
	F.box(rack,Vector3(0,.047,1.76),Vector3(2.76,.094,1.47),dark)
	for x:float in [-1.36,-.44,.44,1.36]:
		F.box(rack,Vector3(x,.105,1.76),Vector3(.022,.027,1.435),bronze)
	for i:int in 3:
		var id:String=["tile_a","tile_b","tile_c"][i]
		var pos:Vector3=[A,B,C][i]
		add_item(id,pos,Vector3(.64,.225,.90),Props.make(id))
		F.ink(rack,Vector3(pos.x,.099,2.255),["甲   旧 瓦","乙   旧 瓦","丙   新 样"][i],.116,"f8cd86")
	add_item("store",TRAY,Vector3(.83,.15,1.18))
	F.box(rack,TRAY-Vector3.UP*.073,Vector3(.85,.11,1.25),dark)
	F.box(rack,TRAY-Vector3.UP*.016,Vector3(.73,.008,1.10),F.paint("763526"))
	F.ink(rack,TRAY,"收\n样",.16,"f3cd93")
	var plate:Node3D=add_item("glass",Vector3(-1.94,.094,1.68),Vector3(.77,.12,1.02))
	F.box(plate,Vector3.ZERO,Vector3(.72,.014,.999),F.paint("47838647",.12,.61))
	for i:int in [-1,1]:
		F.box(plate,Vector3(.36*i,0,0),Vector3(.028,.046,1.06),bronze)
		F.box(plate,Vector3(0,0,.513*i),Vector3(.75,.046,.028),bronze)
	F.ink(plate,Vector3(0,.012,-.376),"勘 察 透 片",.087,"d4f9fc")
	glass_trace=F.base(plate,"Readout")
	for j:int in 3:
		F.box(glass_trace,Vector3(0,.018,-.15+j*.16),Vector3(.58,.007,.01),cold)
	clay=F.base(plate,"Crack")
	var points:Array[Vector3]=[Vector3(-.11,.023,-.27),Vector3(0,.023,-.12),Vector3(-.048,.023,.066),Vector3(.111,.023,.25)]
	for j:int in 3: F.stick(clay,points[j],points[j+1],.013,honey)
	for id:String in ["keep","check"]:
		var tag:Node3D=add_item(id,Vector3(-1.94 if id=="keep" else 1.91,.055,.74),Vector3(.64,.092,.27))
		F.box(tag,Vector3.ZERO,Vector3(.64,.071,.27),paper if id=="keep" else red)
		F.ink(tag,Vector3(0,.04,0),"留  用" if id=="keep" else "复  核",.142,"202022" if id=="keep" else "ffe8b5")

func _silk()->void:
	add_item("portrait",Vector3(-2.1,2.34,.90),Vector3(1.18,1.,.08))
	add_item("hunt",Vector3(-2.1,1.245,.90),Vector3(1.18,1.,.08))
	add_item("robe",MOUNT,Vector3(2.58,2.59,.14))
	add_item("bar",Vector3(1.6,1.95,.985),Vector3(.32,2.72,.23))
	add_item("visitor",MOUNT,Vector3(1.26,2.5,.14))
	shelf=add_item("rail",Vector3(-.94,1.12,.68),Vector3(.23,1.12,.22))
	F.disc(shelf,Vector3.ZERO,.038,1.11,bronze)
	F.disc(shelf,Vector3.ZERO,.057,.45,F.paint("246566",.51,.29))
	for i:int in [-1,1]:
		F.ring(shelf,Vector3.UP*.21*i,.06,.01,bronze)
		F.ball(shelf,Vector3.UP*.55*i,Vector3.ONE*.12,bronze)
	F.ring(shelf,Vector3(0,-.3,.05),.104,.017,honey,true)
	F.stick(shelf,Vector3(0,-.39,.06),Vector3(0,-.62,.06),.032,red,.019)
	F.box(shelf,Vector3(-.82,0,-.055),Vector3(1.59,1.,.011),F.paint("ebcc8c15"))
	F.ink(shelf,Vector3(-.226,.018,0),"推\n想",.165,"ffe5ac",false)

func _last()->void:
	add_item("sample",NEW,Vector3(1.11,.16,.46),Props.make("sample"))
	add_item("return",NEW-Vector3.UP*.11,Vector3(1.42,.125,.79))
	sample_tray=Kit.make("tray")
	add_child(sample_tray)
	sample_tray.position=NEW-Vector3.UP*.109
	add_item("archive",Vector3(-2.94,.058,1.89),Vector3(.73,.11,.39))
	var tag:Node3D=item.archive.get_node("ModelAnchor")
	F.box(tag,Vector3.ZERO,Vector3(.73,.084,.39),red)
	F.ink(tag,Vector3(0,.046,0),"封  存",.178,"ffe4ac")
	add_item("book",Vector3(0,.072,2.),Vector3(1.47,.11,.94),Kit.make("book"))
	add_item("seal",Vector3(1.08,.174,1.98),Vector3(.25,.36,.25),Kit.make("seal"))
	stamp=F.base(item.book,"Red")
	F.box(stamp,Vector3(-.51,.037,.273),Vector3(.21,.003,.21),red)
	F.ink(stamp,Vector3(-.51,.041,.273),"审讫",.086,"ffefc9")
	stamp.visible=false
	fitting=F.base(self,"Conjecture",L)
	clouds=F.base(fitting,"LightOnStone")
	var motif:Mesh=preload("res://atelier/inlay.gd").new().cloud()
	F.mesh(clouds,Vector3.UP*.005,motif,honey)
	seam=F.base(fitting,"SurvivingEdge")
	F.mesh(seam,Vector3(-.81,0,0),motif,bronze).scale=Vector3(.50,1.04,1.)
