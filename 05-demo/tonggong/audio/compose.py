"""归安 · 松间答. Two synchronized 144-second parts in D gong (D E F# A B).
An open-string gesture is answered by the pipe, then returns in a lower register.
"""
from sound import RATE, TAU, clock, noise, np, place, rng, room, save, stereo, sway

PERIOD = 144
# Step 0 = D3. Open strings have a slightly stretched octave.
def hz(step):
    octave, degree = divmod(step,5)
    return 146.832 * 2**octave * (1, 9/8, 5/4, 3/2, 5/3)[degree]


def pluck(step, slide):
    f = hz(step)
    t = clock(5)
    bend = .004*np.exp(-t/.055) + slide*np.exp(-t/.13)
    bend += .0026*np.sin(TAU*4.23*t)*(1-np.exp(-t*2)) + sway(t,5)*.001
    phi = TAU*f*np.cumsum(1+bend)/RATE
    x = np.zeros_like(t)
    nail = rng.uniform(.14,.26)
    for n in range(1,18):
        if n*f>8900:
            break
        a = np.sin(n*np.pi*nail)/n**1.22
        # Unequal string damping and quiet sympathetic beating in the wooden cavity.
        phase = phi * n * np.sqrt(1 + .000048*n*n)
        partial = np.sin(phase) + .20*np.sin(phase*1.00165+.34)
        x += a*partial*np.exp(-t*(.83+.18*n+.00049*f*n))
    x += noise(t,970,3600)*.063*np.exp(-t*101)
    x += noise(t,150,470)*.084*np.exp(-t*24)
    return x*(1-np.exp(-t*670))*np.minimum(1,(5-t)*5)


def pipe(step, dur):
    f = hz(step)
    t = clock(dur)
    u = t/dur
    lift = np.clip((t-.18)*1.9,0,1)
    air = 1+sway(t,6)*.065+sway(t,19)*.025
    vibrato = np.sin(TAU*(4.48*t+.086*np.sin(8*t)))
    pitch = 1-.038*np.exp(-t*18)-.023*u**8+sway(t,11)*.0032+.0049*lift*vibrato
    phi = TAU*f*np.cumsum(pitch)/RATE
    envelope = (1-np.exp(-t*16))*(1-u**4)**1.64*air
    tone = np.sin(phi) + .26*np.sin(phi*2+.31)*air + .13*np.sin(phi*3-.16)
    tone += .046*np.sin(4*phi)+.034*np.sin(5*phi)
    breath = noise(t,680,3600)*.062 + noise(t,f*.86,f*1.17)*.071
    return envelope*(tone+breath*(1+1.7*np.exp(-t*9)))


# Each entry gives onset, natural open-string course and a free-rhythm response.
PHRASES = [
    (4.2, 0, [(0,3),(.61,5),(1.57,6),(3.41,5),(6.8,2),(8.27,3)]),
    (16.5,-2, [(0,4),(.32,5),(1.6,3),(5.62,0),(5.85,3),(8.14,5)]),
    (29,  0, [(0,2),(2.1,3),(3.47,5),(4.02,6),(7.2,8),(9.32,6)]),
    (42, -1, [(0,4),(2,3),(3.41,2),(6.13,0),(6.34,5)]),
    (53,  1, [(0,3),(.38,4),(1.44,6),(3.19,8),(6.1,9),(7.2,8),(8.4,6)]),
    (66, -2, [(0,3),(1.1,5),(1.37,6),(2.62,5),(5.24,2),(6.05,3)]),
    (78,  0, [(0,5),(.25,8),(2.67,6),(4.6,5),(7.36,2)]),
    (89, -3, [(0,2),(2.14,4),(2.92,3),(6.7,0),(7.2,2),(7.68,3)]),
    (102,-2, [(0,3),(1.28,5),(1.98,6),(4.22,8),(6.88,6),(8.75,4)]),
    (115,-1, [(0,4),(.46,6),(2.55,5),(4.31,3),(6.7,2),(7.16,1)]),
    (128, 0, [(0,3),(.57,5),(1.54,6),(3.48,5),(6.21,3),(8.12,0)]),
]
# A breath occupies a phrase break. Each tuple is a pentatonic degree and duration.
ANSWERS = [
    (9.1,[(8,1.35),(6,.52),(5,2.54)]), (19.6,[(3,2.31),(5,1.81)]),
    (34.4,[(5,.67),(6,.78),(8,2.48),(9,1.6)]), (45.5,[(7,1.33),(5,2.35)]),
    (57.4,[(6,1.82),(8,.5),(9,1.35),(8,1.67)]), (71,[(5,1.26),(3,2.67)]),
    (84,[(3,.54),(5,2.38)]), (93.3,[(7,1.24),(6,.64),(5,2.49)]),
    (106,[(8,1.95),(9,.46),(8,1.6),(6,1.84)]), (119,[(5,2.1),(4,1.26),(3,1.87)]),
    (132.3,[(6,1.44),(5,3.72)]),
]


def render():
    qin = stereo(PERIOD)
    for start, bass, melody in PHRASES:
        place(qin,start-.73,pluck(bass,0),.73,-.13)
        for i,(offset,step) in enumerate(melody):
            slide = -.061 if i==2 else 0
            amp = rng.uniform(.47,.74) * (1-.024*i)
            place(qin,start+offset,pluck(step,slide),amp,-.32+.05*i)
    save('qin',room(qin,2.61,.48)[:len(qin)],-14,-31)
    xiao = stereo(PERIOD)
    for start, phrase in ANSWERS:
        for step, dur in phrase:
            place(xiao,start,pipe(step,dur),rng.uniform(.47,.69),.28)
            start += dur*.86
    save('xiao',room(xiao,3.12,.72)[:len(xiao)],-20,-34.5)


if __name__ == '__main__':
    render()
