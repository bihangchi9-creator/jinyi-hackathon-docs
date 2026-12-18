extends "res://code/keys.gd"

var sky:float=.68
var lens:CameraAttributesPractical=CameraAttributesPractical.new()
var sun_aim:Vector3=Vector3(.1,.05,.75)
var beam:Vector3=R

func photograph(dt:float)->void:
	var t:Vector3=Vector3(0,1.,0)
	var e:Vector3=Vector3(.2,3.7,10.35)
	var f:float=33.
	var haze:float=.036
	match phase:
		OPEN:
			t=R+Vector3(0,.15,.02)
			e=t+Vector3(.28,1.18,1.61)
			f=32.
			haze=.31
		REVEAL:
			t=Vector3(0,1.48,-.26)
			e=Vector3(.39,3.20,11.39)
			f=32.
		CLEAN:
			t=Vector3(1.57,.195,1.77)
			e=t+Vector3(.26,2.31,2.16)
			f=33.
			haze=.16
		SEAT:
			t=Vector3(0,.35,.94)
			e=Vector3(.12,3.61,6.29)
			f=36.5
		JOIN:
			t=R+Vector3(0,.02,.11)
			e=t+Vector3(.36,1.35,1.84)
			f=33.
			haze=.21
		TILES:
			t=Vector3(-.09,.19,1.41)
			e=t+Vector3(.07,3.51,2.47)
			f=39.5
			haze=.09
		ROBE:
			t=Vector3(0,1.785,.86)
			e=Vector3(.04,2.28,6.94)
			f=39.2
		NEWSTONE:
			t=Vector3(-1.89,.41,1.43)
			e=t+Vector3(-.24,2.72,2.92)
			f=37.5
			haze=.13
		SIGN:
			t=Vector3(.0,.13,1.94)
			e=t+Vector3(.03,2.27,1.24)
			f=36.
			haze=.14
		POND,ECHO,END:
			t=Vector3(0,.0,1.85).lerp(Vector3(0,1.5,0),1.-lamp_down)
			e=Vector3(0,4.10,9.0).lerp(Vector3(.34,3.46,10.),1.-lamp_down)
			f=36.
			haze=.0
	var easing:float=1.-exp(-dt*(2.33 if phase in [REVEAL,POND] else 4.5))
	if clock<.02:easing=1.
	if (hold=="" and not down) or phase==POND:
		focus=focus.lerp(t,easing)
		eye=eye.lerp(e,easing)
		viewing=lerpf(viewing,f,easing)
	var dir:Vector3=(eye-focus).rotated(Vector3.UP,yaw).rotated(Vector3.RIGHT,pitch)
	if not down and hold=="":dir+=Vector3(.007*sin(clock*.56),.006*sin(clock*.82),0.)
	var impact:float=maxf(0.,1.-(clock-ice)*4.3)
	cam.position=focus+dir+Vector3.UP*impact*.01*sin(clock*53.)
	cam.look_at(focus)
	cam.fov=lerpf(cam.fov,viewing*zoom,1.-exp(-12.*dt))
	lens.dof_blur_far_distance=dir.length()*1.22
	lens.dof_blur_far_transition=maxf(dir.length()*.72,.64)
	lens.dof_blur_amount=lerpf(lens.dof_blur_amount,haze,easing)

func light(dt:float)->void:
	var wishes:float=0.
	var aim:Vector3=R
	var lamp:Vector3=lamp_pos
	var strength:float=5.7
	match phase:
		OPEN:
			wishes=1.
			lamp=R+Vector3(-1.14,.89,.47)
			strength=3.6
		REVEAL:
			wishes=1.-lamp_down
			lamp=Vector3(-3.11,2.28-1.78*lamp_down,1.37)
			aim=Vector3(-.46,1.73*(1.-lamp_down),-.71)
			strength=15.
		CLEAN:
			aim=HOME
			strength=2.97
		SEAT:
			aim=Vector3(0,.18,.37) if seated=="" else item.stone.position
			if hold=="stone":aim=item.stone.position
			strength=clampf(lamp.distance_squared_to(aim)*1.06,1.,18.)
		JOIN:
			strength=1.87
		TILES:
			aim=item[selected].position if selected!="" else Vector3(0,.18,1.61)
			strength=clampf(1.13*lamp.distance_squared_to(aim),.75,13.)
		ROBE:
			aim=Vector3(-2.2+4.8*glow,1.9,.9)
			strength=12.
			lamp.z=1.85
		NEWSTONE:
			wishes=(1.-fabric)*(.97 if fitted else .19)
			aim=L if fitted else NEW
			strength=3.37
		SIGN:
			aim=Vector3(0,.15,2.)
			strength=.74
		POND,ECHO,END:
			wishes=1.-lamp_down
			lamp=Vector3(-3.28+.50*lamp_down,1.54-.99*lamp_down,1.4+1.96*lamp_down)
			aim=Vector3(0,.12,lerpf(-.6,3.9,lamp_down))
			strength=9.
	var end:float=1. if phase>=POND else 0.
	var k:float=1.-exp(-dt*4.5)
	ending=lerpf(ending,end,k*.42)
	memory=move_toward(memory,wishes,dt*(.94 if phase!=NEWSTONE else 1.5))
	rain=lerpf(rain,0. if phase==OPEN or phase>=POND else (.17 if phase==ROBE else .86),k*.56)
	sky=lerpf(sky,maxf(.73*memory,ending),k)
	item.lamp.position=lamp
	item.lamp.rotation.z=.034*sin(clock*2.4)+(.11 if pressing=="lamp" else 0.)
	beam=beam.lerp(aim,k)
	$Probe.position=lamp-Vector3.UP*.064
	if $Probe.position.distance_to(beam)>.02:$Probe.look_at(beam)
	$Probe.light_energy=strength*(1.+.038*sin(clock*6.2))
	$Probe.light_color=Color("9adeff").lerp(Color("ffce84"),maxf(sky,.93 if phase in [SIGN,ROBE,JOIN] else .0))
	$Halo.position=$Probe.position
	$Halo.light_energy=.58+.055*sin(clock*5.)+.028*cos(clock*13.)
	$Rim.light_color=Color("91bfea").lerp(Color("ffdda0"),sky)
	$Rim.light_energy=1.04+.18*sky
	$Sun.light_energy=13.+18.*sky
	$Sun.light_color=Color("9dd7ff").lerp(Color("ffd184"),sky)
	$Fill.light_color=Color("a2caec").lerp(Color("ffe0ad"),maxf(sky,.82 if phase in [SIGN,ROBE] else .12))
	$Fill.light_energy=(6.8 if phase!=SIGN else 4.2) if phase!=ROBE else 9.0
	$Stage.set_memory(memory)
	$Rain.climate(rain,sky,.18+.82*maxf(memory,ending),clock)
	sound.set_mix(rain,memory,ending)
	$Mirror.reflect((1.-memory)*ending,rain,cam)
