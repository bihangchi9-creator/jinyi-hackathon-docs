extends CanvasLayer
## Minimal, optional engineering cues. Story and gameplay UI are supplied separately.
var hint := Label.new()
var pause_note := Label.new()
var veil := ColorRect.new()
var notice := Label.new()
var life := 0.0
var enabled := true
var near := false
var story := false
var targeting := false
var reticle := true
var dot: Control
var line := Label.new()
var fade: ColorRect
var menu := ""

func _ready() -> void:
	layer = 12
	veil.color = Color(0.014,0.023,0.041,.54)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Songti SC","STSong","PingFang SC","Microsoft YaHei"])
	for label: Label in [hint,pause_note,notice,line]:
		add_child(label)
		label.add_theme_font_override("font",font)
		label.add_theme_color_override("font_color",Color("fff1ce"))
		label.add_theme_color_override("font_outline_color",Color(.03,.02,.01,.78))
		label.add_theme_constant_override("outline_size",5)
		label.add_theme_font_size_override("font_size",26)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.anchor_top = .79
	line.anchor_top = .63
	line.add_theme_font_size_override("font_size",31)
	notice.anchor_bottom = .17
	pause_note.text = "松 风 入 阙\n\n已暂停　　Esc 继续\n\nWASD 行走　　Shift 奔跑　　空格 起跳　　E 操作\n鼠标或方向键环视　　滚轮调距　　V 切换视角　　R 回到起点\n\nF1 清晨　　F2 午后　　F3 黄昏　　F4 画质　　F5 提示"
	pause_note.add_theme_font_size_override("font_size",32)
	pause_note.add_theme_constant_override("line_spacing",12)
	hint.visible = false
	set_paused(false)

func configure_story() -> void:
	story = true
	dot = Control.new()
	fade = ColorRect.new()
	veil.color.a = .71
	pause_note.text = "天 衣 · 昨 日\n\nEsc   继续游戏　　　　　　 F11   切换全屏"
	menu = pause_note.text
	add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.draw.connect(_draw_point)
	add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0.01,0.007,0.009,0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	move_child(fade, 0)

func story_menu(lite: bool, mute: bool, assist: bool, save: String) -> void:
	var options := "4   画质 %s　　 5   提示 %s　　 M   声音 %s　　 G   回梭辅助 %s" % [
		"轻量" if lite else "完整", "开" if enabled else "关",
		"关" if mute else "开", "开" if assist else "关"]
	pause_note.text = menu+"\n暂停时按 R   从头开始\n\n"+save+"\n\n"+options
	pause_note.text += "\n\nWASD   行走　　 鼠标或方向键   环视　　 Shift   快走\n左键或 J   按住回拨　　 空格或右键   举腕、摇铃\nF   循线观察　　　 游戏中按 R   回到本段起点"

func _draw_point() -> void:
	dot.draw_circle(Vector2.ZERO,4,Color(0,0,0,.32))
	dot.draw_circle(Vector2.ZERO,2.35,Color("fff5d1"))
	if targeting:
		for a in [0.,PI]:
			dot.draw_arc(Vector2.ZERO,12,a-1.13,a+1.13,24,Color("ffd384"),2.,true)

func guide(text: String, on: bool, point: bool = true) -> void:
	near = not text.is_empty()
	hint.text = text
	reticle = point
	if targeting != on:
		targeting = on
		dot.queue_redraw()
	hint.visible = enabled and near and not get_tree().paused

func set_paused(paused: bool) -> void:
	veil.visible = paused
	pause_note.visible = paused
	hint.visible = enabled and near and not paused

func focus(target: Node3D) -> void:
	near = target != null
	hint.text = "按住 E　转动铜环" if target and target.has_method("highlight") and target.name=="TestRing" else "按住 E　操作"
	hint.visible = near and enabled and not get_tree().paused

func message(line: String) -> void:
	notice.text = line
	life = 1.65

func _process(dt: float) -> void:
	if story:
		dot.visible = reticle and not get_tree().paused and fade.color.a < .05
		line.visible = not get_tree().paused and fade.color.a < .05
	life = maxf(0.,life-dt)
	notice.visible = enabled and life>0.0 and not get_tree().paused
	notice.modulate.a = smoothstep(0.,.32,life)
