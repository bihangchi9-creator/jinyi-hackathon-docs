extends RefCounted
## Loose silk samplers belong to the visitor, not to a particular morning.
## The binding of the story slot and the records of the loom stay independent.
const K=preload("res://world/architecture/study.gd")
const Land=preload("res://world/terrain/land.gd")
const Paths=preload("res://integration/embers/grounds/paths.gd")
const NAMES=preload("res://integration/embers/ledger.gd").EMBLEMS
const PLATE=preload("res://integration/embers/album/brocade.png")
const NEEDLE=preload("res://integration/embers/brocade/fire.svg")
const COVER=preload("res://integration/embers/album/book.gdshader")
const CLOTH=preload("res://integration/embers/album/sampler.gdshader")
const FILE="user://tianyi-roundels-1.json"
# x, z in hall space and height above that patch of land. The order
# is also the identity of existing saved embroideries. Never sort by route.
const SITES:=[
	Vector3(4.47,18.32,1.21),Vector3(-9.4,126.35,1.26),Vector3(.92,-26.52,1.32),
	Vector3(47.94,1.33,1.54),Vector3(30.,73.,1.17),Vector3(-19.56,5.7,4.05),
	Vector3(2.94,-2.79,1.51),Vector3(24.5,58.3,1.28),Vector3(-9.1,-6.59,1.28),
	Vector3(-6.31,82.9,3.99),Vector3(-38.,44.,1.27),Vector3(17.09,10.46,1.27)]
const HIGH:=[5,9]
const WHERE:=[
	"正阶东侧，石栏下的广场","沿神道一直往南，在林间泉水中","穿过北门，在两条山径相接处",
	"北门外沿山道向东，上山找小亭","走到东湖长桥的桥心","西廊下到院子，攀上西门旁的古树",
	"殿内东侧，工匠木案的上方","东湖桥北，走进浅水看水草","西北廊，窗格外靠西的一头",
	"东湖桥西，沿神道往南，攀路西的古树","出西门，沿山径向南走到弯道","东织房门北，窗棂下的小路"]
const READ:=[
	"金乌立在一轮朱日里。","月轮里，玉兔正举杵捣药。","三颗星之间，有金线相连。",
	"山脚云气翻涌，峰顶却安然不动。","龙身盘曲，爪下藏着一缕云。","华虫是锦雉，尾羽用几色丝线织成。",
	"宗彝是宗庙祭器，两尊相对。","水草随波屈伸，叶脉却清晰可辨。","朱红的纬线一折，便生出一枝火。",
	"一粒粒白米，织进了人间的收成。","黼如一柄斧，细看还能辨出斧刃。","两道弓背相对，这是黻纹。"]
var modifier_key:="Option" if OS.has_feature("macos") else "Alt"
var m:Node3D
var hoops:Array[Node3D]=[]
var silks:Array[ShaderMaterial]=[]
var found:=0
var pick_age:=9.
var picked:=-1
var marked:=0
var board:=TextureRect.new()
var token:=TextureRect.new()
var backing:=ColorRect.new()
var write_error:=false
var glint:=-1
var quiet:=false
var recent:Array[int]=[]
var chips:Array[TextureRect]=[]
var elapsed:=0.
var start:=Vector3.ZERO
var browsing:=-1
const SILK=preload("res://integration/embers/album/wish.png")

func _load_file() -> void:
	if not m.ledger.writable or not FileAccess.file_exists(FILE): return
	var list=JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not list is Array: return
	for name_ in list:
		var i:=NAMES.find(name_)
		if i>=0 and not has(i):
			found|=1<<i
			recent.push_front(i)

func _save() -> void:
	if not m.ledger.writable: return
	_load_file()
	var names:=[]
	for j in range(recent.size()-1,-1,-1): names.append(NAMES[recent[j]])
	var tmp:=FILE+".%s.new"%OS.get_process_id()
	var file:=FileAccess.open(tmp,FileAccess.WRITE)
	write_error=not file
	if write_error: return
	file.store_string(JSON.stringify(names))
	file.flush()
	write_error=file.get_error()!=OK
	file.close()
	if not write_error: write_error=DirAccess.rename_absolute(tmp,FILE)!=OK

func has(i:int) -> bool:
	return found & (1<<i) != 0

func tally() -> String:
	var n:=0
	for i in 12:
		if has(i): n+=1
	return "十二章　已集齐 12 / 12" if n==12 else "十二章　已拾 %d　还差 %d"%[n,12-n]

static func key(i:int) -> String:
	return "seal_"+str(i)

static func label(k:String) -> String:
	return NAMES[int(k.substr(5))]+"章"

func _sheet(rect:TextureRect) -> void:
	rect.texture=PLATE
	rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rect.material=ShaderMaterial.new()
	rect.material.shader=COVER
	rect.material.set_shader_parameter("weft",NEEDLE)
	rect.hide()

func mount(host:Node3D) -> void:
	m=host
	_load_file()
	_sheet(board)
	_sheet(token)
	backing.color=Color("03060a")
	backing.show_behind_parent=true
	backing.mouse_filter=Control.MOUSE_FILTER_IGNORE
	m.hud.add_child(backing)
	backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backing.add_child(board)
	backing.hide()
	m.hud.add_child(token)
	for j in 3:
		var stitch:=TextureRect.new()
		_sheet(stitch)
		chips.append(stitch)
		m.hud.add_child(stitch)
	var sampler:=QuadMesh.new()
	sampler.size=Vector2.ONE*.545
	for i in 12:
		var p:Vector3=SITES[i]
		var y:=Paths.height(Vector2(p.x,p.y))
		if i in [1,7]: y=Land.WATER-m.global_position.y+.64-p.z
		var root:=K.pivot(m,"Roundel_"+str(i),Vector3(p.x,y+p.z,p.y))
		root.hide()
		hoops.append(root)
		var material:=ShaderMaterial.new()
		material.shader=CLOTH
		material.set_shader_parameter("sheet",PLATE)
		material.set_shader_parameter("weft",NEEDLE)
		material.set_shader_parameter("id",i)
		silks.append(material)
		_mesh(root,sampler).material_override=material
		m.inquiry.spots[key(i)]=root.position

static func _mesh(parent:Node3D,mesh:Mesh) -> MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=mesh
	parent.add_child(item)
	return item

func available() -> bool:
	return m.state=="day" and (m.touring or m.day.time<119. or m.ledger.data.n==5)

func can_track(k:String) -> bool:
	return available() and not has(int(k.substr(5)))

func hint(k:String) -> String:
	var i:=int(k.substr(5))
	var diff:Vector3=m.inquiry.spots[k]-m.to_local(m.player.global_position)
	var f:=Vector2(diff.x,diff.z).rotated(m.orbit.yaw)
	if f.length()<=3.1 and i in HIGH and diff.y>2.56:
		return "靠近树干，望向树身按 E 爬上去"
	if f.length()<=4.6 and absf(diff.y)<2.27:
		if f.y>.18: return "转过身，"+label(k)+"就在身后"
		return "朝"+("左" if f.x<-.68 else ("右" if f.x>.68 else "前"))+"走近，"+label(k)+"会自己飞入册中"
	return label(k)+"　·　"+WHERE[i]

func _take(i:int) -> void:
	found|=1<<i
	recent.push_front(i)
	picked=i
	start=hoops[i].position
	pick_age=.0
	if m.hud.field.chosen==key(i):
		m.hud.field.chosen=""
		m.hud.field.followed=.0
		m.tip=""
	m.cue(&"silk",.41)
	m.sound(&"bell",m.to_global(start),.32)
	_save()
	token.material.set_shader_parameter("single",i)

func _within(i:int,p:Vector3) -> bool:
	if m.day.backward or m.day.frozen or m.day.key!="" or pick_age<.46: return false
	var point:Vector3=m.inquiry.spots[key(i)]
	var diff:=point-p
	if absf(diff.y)>2.11 or Vector2(diff.x,diff.z).length_squared()>4.4: return false
	if i in HIGH: return m.grove.active
	var source:Vector3=m.player.global_position+Vector3.UP*1.29
	var to:=m.to_global(point)
	var hit:Dictionary=m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(source,to,5))
	return hit.is_empty() or to.distance_to(hit.position)<.19

func tick(dt:float) -> void:
	elapsed+=dt
	var before:=pick_age
	if m.state!="day": pick_age=9.
	pick_age+=dt
	var here:=available()
	if quiet!=m.hud.reduce:
		quiet=m.hud.reduce
		for silk in silks: silk.set_shader_parameter("motion",0. if quiet else 1.)
	var at:Vector3=m.to_local(m.player.global_position)
	var active:=-1
	var distance:=INF
	var eye:Vector3=m.to_local(m.eye.global_position)
	for i in 12:
		var node:=hoops[i]
		var lifting:bool=picked==i and pick_age<.44
		node.visible=here and (not has(i) or lifting)
		if not node.visible: continue
		if lifting:
			var s:=smoothstep(.03,.44,pick_age)
			var target:Vector3=eye-m.eye.global_basis.z*.54-m.eye.global_basis.y*.11
			if m.touring and m.orbit.arm>.8: target=at+Vector3.UP*1.26
			node.position=start if quiet else start.lerp(target,s)+Vector3.UP*.19*sin(PI*s)
			node.scale=Vector3.ONE*(1.-.985*s)
		else:
			node.position=m.inquiry.spots[key(i)]
			if not quiet: node.position.y+=.079*sin(elapsed*2.+i*.77)
			var d:=node.position.distance_squared_to(at)
			if d<distance:
				distance=d
				active=i
			if d<10. and _within(i,at): _take(i)
		var rel:=eye-node.position
		if rel.length_squared()>.003:
			node.rotation=Vector3(-atan2(rel.y,Vector2(rel.x,rel.z).length()),atan2(rel.x,rel.z),.0)
	if active!=glint:
		if glint>=0: silks[glint].set_shader_parameter("focus",0.)
		glint=active
		if active>=0: silks[active].set_shader_parameter("focus",1.)
	if before<.43 and pick_age>=.43 and here: m.cue(&"qing",.29)
	if not here or pick_age>=5.55 or m.minimal: token.hide()
	if not rack(): _hide_mini()

func rack() -> bool:
	return available() and m.modal=="" and not m.minimal and not m.day.backward and not m.day.frozen and not recent.is_empty() and (m.touring or pick_age<5.55 or m.reading)

func _hide_mini() -> void:
	for chip in chips: chip.hide()

func open_card(i:int) -> void:
	if not has(i): return
	browsing=i
	m.act("album")

func click(pos:Vector2) -> bool:
	if not rack(): return false
	for j in chips.size():
		if chips[j].visible and chips[j].get_rect().has_point(pos):
			open_card(recent[j])
			return true
	if token.visible and token.get_rect().has_point(pos):
		open_card(picked)
		return true
	return false

func reward(b:Control) -> void:
	if not rack(): return
	var short:bool=pick_age<5.55 and picked>=0
	var t:=smoothstep(.24,.63,pick_age)
	var a:=t*(1.-smoothstep(4.79,5.55,pick_age))
	if short:
		var side:=104. if b.reduce else lerpf(151.,104.,t)
		var pos:=Vector2(1437.,774.)
		if not b.reduce: pos=Vector2(966.,694.).lerp(pos,t)
		token.size=Vector2.ONE*side*b.zoom
		token.position=b.origin+(pos-Vector2.ONE*.5*side)*b.zoom
		token.modulate.a=maxf(.01,a)
		token.material.set_shader_parameter("reveal",clampf((pick_age-.23)*1.2,0.,1.) if not b.reduce else 1.)
		token.show()
		b.draw_texture_rect(SILK,Rect2(1394.,685.,504.,168.),false,Color(1.,1.,1.,a))
		b.write(label(key(picked))+"入册　·　"+str(recent.size())+" / 12",1504.,765.,29,Color(b.GLOW,a))
		var hint:="左键查看　·　C 集章册" if m.focus=="" else "C 查看刚入册的纹样"
		if t>0. and pick_age>2.82 and recent.size() in [1,2,3]: hint="按住 %s 点选近章"%modifier_key
		b.write(hint,1504.,801.,23,Color(b.PEARL,a),b.HEI)
		if write_error: b.mid("绣章暂存在本次游戏中，未能写入磁盘",960,882,25,b.PEARL)
	var count:=mini(recent.size(),3)
	for j in count:
		var chip:=chips[j]
		var q:=Vector2(1821.-80.*j,325.)
		var over:bool=m.reading and (b.get_viewport().get_mouse_position()-b.origin).distance_to(q*b.zoom)<35.*b.zoom
		var r:=36. if over else 30.
		chip.position=b.origin+(q-Vector2.ONE*r)*b.zoom
		chip.size=Vector2.ONE*(2.*r)*b.zoom
		chip.material.set_shader_parameter("single",recent[j])
		chip.modulate.a=1. if over else (.84 if j>0 else t)
		chip.show()
		if over: b.mid(label(key(recent[j])),q.x,285.,22,b.GLOW)
	if m.reading: b.right("点击纹样，翻到这一章",1855.,525.,23,b.GLOW)

func turn(b:Control) -> void:
	_hide_mini()
	token.hide()
	backing.visible=m.modal=="album"
	if not backing.visible: return
	marked=maxi(0,picked)
	if b.field.chosen.begins_with("seal_"): marked=int(b.field.chosen.substr(5))
	if browsing>=0:
		marked=browsing
		browsing=-1
	pick_age=9.
	b.focused=key(marked)
	board.material.set_shader_parameter("found",found)
	board.material.set_shader_parameter("motion",0. if b.reduce else 1.)
	board.show()

func select(k:String) -> void:
	marked=int(k.substr(5))
	if has(marked):
		m.hud.rustle(&"weft",-18.)
	elif m.hud.field.chosen==k:
		m.hud.field.choose("")
	elif can_track(k):
		m.hud.field.choose(k)
		m.tell(hint(k),3.2)

func page(b:Control) -> void:
	board.size=Vector2(1920,1080)*b.zoom
	board.position=b.origin
	b.mid("十 二 章 集 章 册",960.,69.,42,b.GLOW)
	b.mid(tally().trim_prefix("十二章　"),960.,114.,27,b.PEARL)
	var current:String=b.hover if b.hover.begins_with("seal_") else b.focused
	if current.begins_with("seal_"): marked=int(current.substr(5))
	board.material.set_shader_parameter("selected",marked)
	for i in 12:
		var pos:=Vector2(400.+290.*(i%4),231.+228.5*floori(i/4.))*float(1920.)/1672.
		b.hit(key(i),Rect2(pos-Vector2(121.,117.),Vector2(242.,253.)),true)
		var tint:Color=b.GLOW if marked==i else (b.GOLD if has(i) else Color("c2c9ca"))
		b.mid(NAMES[i],pos.x,pos.y+140.,25,tint)
	var text:String=READ[marked] if has(marked) else WHERE[marked]
	b.mid(NAMES[marked]+"章　·　"+text,960.,980.,30,b.GLOW)
	b.prompt("plan","Tab","方位图",359.,1033.,25)
	var action:String="已拾取" if has(marked) else ("点选未拾的纹样，可在舆图上标路" if available() else "回到清晨可循路拾取")
	if b.field.chosen==key(marked) and not has(marked): action="正在标路，再点一次即可取消"
	b.mid(action,960.,1042.,24,b.MUTE,b.HEI)
	b.prompt("back","Esc","收起",1566.,1033.,25)
