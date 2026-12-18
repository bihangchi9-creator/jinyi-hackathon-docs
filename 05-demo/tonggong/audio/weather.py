"""Original outdoor loops. Unrelated periods keep separate gusts and drips from locking."""
from sound import (CALLS, RATE, TAU, band, bird, clock, mixloop, noise, np, place,
                   rng, room, save, stereo, sway, water)


def air(sec, rainy):
    out = stereo(sec+1)
    t = clock(sec+1)
    gust = 1 + sway(t,.33)*.18 + sway(t,.12)*.17
    if rainy:
        bands = [(160,710,.45), (430,1800,.69), (1200,4500,.59), (2900,9200,.31)]
    else:
        bands = [(65,260,.68), (130,690,.52), (650,2250,.25), (1100,4200,.1)]
    for low, high, level in bands:
        for pan in (-.94, .94, 0):
            env = 1 + sway(t,.41)*.17 + sway(t,2.4)*.09
            place(out,0,noise(t,low,high)*env*gust,level,pan)
    if not rainy:
        for _ in range(24):
            u = clock(rng.uniform(1,4))
            x = noise(u, 1300, 5300) * np.sin(np.pi*u/u[-1])**2
            place(out,rng.uniform(0,sec),x*(1+sway(u,18)*.45),.19,rng.uniform(-.9,.9))
        save('pines', mixloop(out,sec), -25, -42)
        return
    # Thousands of independent close splats, with intermittent water in carved grooves.
    splashes = []
    for _ in range(64):
        u = clock(.044)
        f = rng.uniform(830,3650)
        x = noise(u, f*.66, f*1.9) * np.exp(-rng.uniform(150,370)*u)
        x += np.sin(TAU * (u + 4*u*u) * f) * np.exp(-u*189) * .45
        splashes.append(x * (1-np.exp(-u*2600)))
    for _ in range(sec*175):
        start = rng.uniform(0,sec+1)
        amp = .65 + 5.7*rng.random()**5
        place(out,start,splashes[rng.integers(64)],amp,rng.uniform(-.97,.97))
    for _ in range(round(sec*1.32)):
        start = rng.uniform(0,sec)
        pan = rng.uniform(-.93,.93)
        x = water(rng.uniform(650,2200),rng.uniform(.6,1.15))
        place(out,start,x,rng.uniform(4,12),pan)
        place(out,start+.061,x,1.5,-pan)
    save('rain', mixloop(out,sec), -15, -32)


def after_rain(sec):
    out = stereo(sec+1)
    t = clock(sec+1)
    for p in (-.9,.9):
        place(out,0,noise(t,360,2800)*(1+sway(t,1)*.25),.019,p)
    for i, start in enumerate([1.8,5.7,12.5,13.9,20,28,31.6,39,43.2,47,53,56,62,69,71,78,83]):
        call = bird(CALLS[(2*i)%3], rng.uniform(.84,1.1))
        p = rng.choice([-.6,.27,.72])
        place(out,start,call,rng.uniform(.32,.83),p)
        if i%4==2:
            place(out,start+.83,call,.23,p)
    for _ in range(42):
        place(out,rng.uniform(0,sec),water(rng.uniform(690,1490)),.31,rng.uniform(-.7,.7))
    save('birds', mixloop(room(out,1.31,.36),sec), -21, -40)


if __name__ == '__main__':
    air(79,False)
    air(97,True)
    after_rain(89)
