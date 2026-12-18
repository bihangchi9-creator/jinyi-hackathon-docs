extends "res://code/objects.gd"

enum {OPEN,REVEAL,CLEAN,SEAT,JOIN,TILES,ROBE,NEWSTONE,SIGN,POND,ECHO,END}
const ORIGIN:Dictionary[String,Vector3]={
	"brush":Vector3(2.66,.082,1.87),"glass":Vector3(-1.94,.094,1.68),
	"keep":Vector3(-1.94,.071,.71),"check":Vector3(1.91,.071,.71),
	"seal":Vector3(1.08,.174,1.98),"tile_c":C,"tile_a":A,"tile_b":B}
const MOVABLE:Array[String]=["brush","glass","keep","check","tile_c","tile_a","tile_b","stone","sample","seal"]
var phase:int=OPEN
var elapsed:float=0.
var clock:float=0.
var idle:float=0.
var lock:float=0.
var next_phase:int=-1
var hint:String=""
var hint_time:float=0.
var knocks:Array[float]=[]
var hit_at:float=-9.
var trace_times:Array[float]=[]
var water_taps:int=0
var echoes:int=0
var tapped_at:float=-1.
var lamp_down:float=0.
var lamp_shift:float=0.
var glow:float=0.
var memory:float=1.
var rain:float=0.
var ending:float=0.
var lamp_pos:Vector3=Vector3(-3.1,1.68,1.55)
var dust:float=1.
var record_seen:bool=false
var turned:bool=false
var seated:String=""
var pulled:float=0.
var diagnosed:int=0
var kept:bool=false
var checked:bool=false
var stored:bool=false
var selected:String=""
var portrait:int=0
var album:int=0
var fabric:float=0.
var compared:bool=false
var fitted:bool=false
var returned:bool=false
var inspected:bool=false
var inspector:float=0.
var sealed:bool=false
var errors:int=0
var hand:float=0.
var mouse:Vector2=Vector2(800,450)
var hovered:String=""
var hold:String=""
var over:String=""
var down:bool=false
var start:Vector2
var start_value:float
var grab:Vector3
var pressing:String=""
var show_help:bool=false
var ui_off:bool=false
var muted:bool=false
var zoom:float=1.
var yaw:float=0.
var pitch:float=0.
var ice:float=-5.
var focus:Vector3=Vector3(1.97,.69,.43)
var eye:Vector3=Vector3(2.22,1.85,2.03)
var viewing:float=32.
var checkpoint:String="user://rain.save"
@onready var cam:Camera3D=$Camera
@onready var sound:Node=$Sound

func tell(text:String,seconds:float=3.2,cue:String="")->void:
	hint=text
	hint_time=seconds
	if cue!="": sound.cue(cue)
	if cue=="bad": errors+=1

func after(to:int,delay:float)->void:
	next_phase=to
	lock=delay
	hold=""
	pressing=""
	down=false

func activate(ids:Array,show_only:Array=[])->void:
	for k:String in item:
		var b:StaticBody3D=item[k]
		b.visible=k in ids or k in show_only
		b.collision_layer=1 if k in ids else 0

func enter(to:int)->void:
	phase=to
	elapsed=0.
	idle=0.
	hint_time=0.
	lock=.7 if to in [CLEAN,SEAT,JOIN,TILES,ROBE,NEWSTONE,SIGN,POND] else 0.
	next_phase=-1
	hold=""
	down=false
	pressing=""
	zoom=1.
	yaw=0.
	pitch=0.
	hovered=""
	lamp_shift=0.
	leak.visible=false
	home_tray.visible=phase==CLEAN or phase==SEAT
	sample_tray.visible=phase==NEWSTONE
	fitting.visible=phase==NEWSTONE
	rack.visible=phase==TILES
	grit.visible=phase==CLEAN
	hammer.visible=phase==OPEN
	$Silk.visible=phase==ROBE
	if phase>=TILES: item.stone.position=R
	if phase>=CLEAN and phase<=JOIN: lamp_pos=Vector3(-2.88,.86,1.6)
	match phase:
		OPEN: activate(["pad"],["stone"])
		REVEAL:
			activate(["lamp"],["stone"])
			sound.cue("drop")
			lock=1.47
		CLEAN:
			activate(["stone","lamp","brush","record"])
			seated=""
			item.stone.rotation.y=PI
			item.stone.position=HOME
			lamp_pos=Vector3(.19,.79,1.29)
		SEAT:
			activate(["stone","left","right","record","home","lamp"])
			lamp_pos=Vector3(-2.96,.71,1.44)
		JOIN:
			activate(["rule","stone"],["lamp"])
			lamp_pos=Vector3(.93,.79,1.17)
			item.stone.position=R+Vector3.UP*.046
			sound.cue("bell")
		TILES:
			activate(["glass","tile_a","tile_b","tile_c","store","keep","check","lamp"],["stone"])
			lamp_pos=Vector3(-2.55,.91,1.13)
			glass_trace.visible=false
			clay.visible=false
		ROBE:
			activate(["portrait","hunt","bar","robe","lamp"],["stone"])
			lamp_pos=Vector3(-2.96,1.65,1.34)
			sound.cue("cloth")
		NEWSTONE:
			activate(["sample","return","archive","rail","left","lamp"],["stone"])
			fabric=0.
			compared=false
			lamp_pos=Vector3(-3.39,.97,.97)
			sound.cue("wood")
		SIGN:
			activate(["seal","book"],["stone","lamp"])
			lamp_pos=Vector3(-1.3,.62,1.73)
		POND:
			activate(["lamp","water"],["stone"])
			lamp_down=0.
			lamp_pos=Vector3(-3.28,1.14,1.41)
			sound.cue("dawn")
		ECHO,END: activate(["water"],["stone"])
	if phase in [CLEAN,TILES,ROBE,NEWSTONE,SIGN,POND] and knocks.size()==3:
		var cfg:ConfigFile=ConfigFile.new()
		cfg.set_value("one","phase",phase)
		cfg.set_value("one","intervals",knocks)
		cfg.save(checkpoint)
	if phase==END and FileAccess.file_exists(checkpoint):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(checkpoint))

func resume()->void:
	var cfg:ConfigFile=ConfigFile.new()
	if phase!=OPEN or cfg.load(checkpoint)!=OK: return
	var to:int=cfg.get_value("one","phase",0)
	if to not in [CLEAN,TILES,ROBE,NEWSTONE,SIGN,POND]:return
	knocks.assign(cfg.get_value("one","intervals",[]))
	if knocks.size()!=3:
		knocks.clear()
		return
	memory=0.
	kept=to>TILES
	checked=kept
	stored=kept
	returned=to>=SIGN
	inspected=returned
	sealed=to==POND
	seated="right" if to>CLEAN else ""
	enter(to)
