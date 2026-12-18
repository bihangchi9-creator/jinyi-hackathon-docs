"""Original modal impacts, friction and water for all 13 public cue IDs."""
from sound import (CALLS, TAU, band, bird, clock, noise, np, place, rng, room,
                   save, stereo, sway, water)


def hit(modes, attack=.0007, grit=.22, tone=1.0, length=.84):
    t = clock(length)
    x = np.zeros_like(t)
    for freq, amplitude, decay in modes:
        q = TAU * freq * tone * (t + .00023 * (1-np.exp(-128*t)))
        x += amplitude * np.exp(-t/decay) * np.sin(q + rng.uniform(-.6,.6))
    x += grit*noise(t,1100,4950)*np.exp(-t/.006)
    x += .27*noise(t,180,1040)*np.exp(-t/.014)
    return x * (1-np.exp(-t/attack))


def drag(length, low, high, pace=65):
    t = clock(length)
    grains = noise(t,low,high) * (.72 + .49*sway(t,pace))
    grains += .46*noise(t,low*.6,high*.54) * (.86 + .62*sway(t,pace*.25))
    return grains * np.sin(np.pi*t/length)**1.35 * (1+sway(t,7)*.49)


def mallet():
    pad = [(108,.51,.082),(156,.86,.072),(247,.55,.056),(383,.69,.046),
           (478,.25,.034),(703,.4,.021),(884,.28,.03),(1257,.22,.013),
           (1661,.17,.009),(2020,.13,.014),(2630,.11,.009)]
    strike = hit(pad,grit=.47)
    # Secondary vibration transmitted to the plank and the step under the pad.
    t = clock(.84)
    strike += .23*noise(t,100,330)*np.exp(-t/.062)*(1-np.exp(-t/.013))
    strike += .17*noise(t,470,1710)*np.exp(-t/.024)*(1-np.exp(-t/.003))
    save('knock',room(strike,1.85,.46,-.06),-7.5)
    distant = band(strike,115,1680)
    save('echo',room(distant,2.16,1.18,.2),-13.1)
    tray = stereo(.69)
    place(tray,0,hit(pad,tone=1.55,grit=.36),.53,.14)
    place(tray,.106,hit(pad,tone=1.81),.21,.19)
    place(tray,.057,drag(.23,310,1690),.06,.18)
    save('wood',room(tray,1.09,.34),-13.5)


def stonework():
    rock = [(73,1,.105),(117,.68,.081),(192,.48,.072),(336,.31,.058),
            (565,.38,.041),(874,.33,.055),(1270,.32,.025),(1940,.2,.024)]
    block = stereo(1.15)
    place(block,0,drag(.19,164,2470),.22,-.25)
    place(block,.076,hit(rock,grit=.54),1,-.09)
    place(block,.115,hit(rock,tone=.78),.55,.19)
    place(block,.18,drag(.27,70,470),.17,.17)
    place(block,.58,water(938),.54,.34)
    save('stone',room(block,1.47,.41),-8.6)
    # A poor fit grinds and rocks back. A good one settles into a low open fifth.
    grind = stereo(.72)
    place(grind,0,drag(.33,130,1750,39),.44,.23)
    place(grind,.014,hit(rock,tone=1.7),.48,.1)
    place(grind,.188,hit(rock,tone=1.22),.37,-.12)
    save('bad',room(grind,.73,.24),-13.1)
    fit = stereo(1.4)
    place(fit,0,hit(rock,grit=.16),.69)
    t = clock(1.27)
    for f in [146.83,220,293.66,440.2,588.3,882]:
        x = np.sin(TAU*f*t)*np.exp(-t*(2.6+f*.004))*(1-np.exp(-54*t))
        place(fit,.025,x,.32*(150/f)**.7,rng.uniform(-.42,.42))
    save('good',room(fit,1.51,.48),-12.5)
    frame = stereo(.58)
    place(frame,0,hit(rock,grit=.36,tone=1.32),.9)
    place(frame,.015,drag(.15,540,4400),.18)
    place(frame,.068,hit([(1190,.57,.067),(1890,.21,.036)]),.38,.13)
    save('seal',room(frame,.88,.25),-10.8)


def textures():
    for name, low, high, length, peak in [('cloth',230,2250,.51,-17),('brush',920,6800,.32,-17)]:
        out = stereo(length)
        for i in range(6):
            frac = i/5
            place(out,frac*length*.49,drag(length*.51,low,high,135),1-frac*.44,frac-.5)
        save(name,room(out,.58,.19),peak)
    out = stereo(.7)
    place(out,0,water(922),1,.08)
    place(out,.032,water(1488),.49,-.16)
    place(out,.153,water(1740),.24,.31)
    save('drop',room(out,1.47,.63),-11.8)
    out = stereo(1.23)
    for _ in range(54):
        start = rng.uniform(0,.81)**1.4
        place(out,start,water(rng.uniform(450,1690),.55),.74-start,rng.uniform(-.87,.87))
    place(out,0,drag(.51,360,4300,36),.14)
    save('ripple',room(out,1.21,.39),-15)
    out = stereo(2.65)
    place(out,.19,bird(CALLS[0],.92),.63,-.47)
    place(out,1.36,bird(CALLS[1],.85),.29,.46)
    place(out,0,drag(2.51,170,1380,4),.06,.25)
    save('dawn',room(out,1.62,.49),-20)
    bell = [(146.8,.72,.92),(216,.22,.66),(294,.48,.89),(295,.28,.91),
            (353,.29,.68),(437.7,.19,.52),(601,.29,.58),(784,.09,.41),
            (984,.15,.38),(1214,.08,.18),(1421,.04,.21)]
    save('bell',room(hit(bell,.012,.055,length=4.8),2.63,.69,-.17),-18.4)


if __name__ == '__main__':
    mallet()
    stonework()
    textures()
