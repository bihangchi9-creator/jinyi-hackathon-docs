"""Bake a continuous palm + digits in mm. Run in the project root before hands_bake.gd."""
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter, map_coordinates
from skimage.measure import marching_cubes

STEP = 2.3
ORIGIN = np.array([350., 12., -180.])
DIMS = np.ceil(([870, 228, 310] - ORIGIN) / STEP).astype(int)
X, Y, Z = [np.arange(n, dtype=np.float32)*STEP + o for n, o in zip(DIMS, ORIGIN)]


def blend(a, b, k):
    return np.minimum(a,b) - (np.maximum(k-np.abs(a-b),0)**2)/(4*k)


def gauss(t, w):
    return np.exp(-(t/w)**2)


def sweep(field, profile, base=(0,0), axis=(1,0), fillet=10, palm=False, glove=False):
    # Each section is [distance, lateral offset, lower edge, dorsal edge, half breadth].
    x, y, z = X[:,None,None], Y[None,:,None], Z[None,None,:]
    along = (x-base[0])*axis[0] + (z-base[1])*axis[1]
    cross = -(x-base[0])*axis[1] + (z-base[1])*axis[0]
    table = np.array(profile)
    start, end = table[0,0], table[-1,0]
    center, low, high, width = np.moveaxis(PchipInterpolator(table[:,0],table[:,1:])(
        np.clip(along,start,end)).astype('f'),-1,0)
    if glove:
        width += 1.9
        low -= 1.6
        high += 2.6
    v = (cross-center)/width
    if palm:
        # Slight radial cant, flatter across the metacarpals. Tendons converge at wrist.
        high += np.clip(5*v-6*v*v,-12,3)*gauss(along-572,75)
        for u, side in enumerate([-65,-20,24,67]):
            line = center + side * (1.0-(along-545)*0.0034) + 1.8*np.sin(along/25+u)
            high += gauss(cross-line,7 if not glove else 10)*gauss(along-603,84)*(4 if not glove else 2)
        high += 5*gauss(cross-center+55,21)*gauss(along-671,21)
        if glove:
            high -= 3.4*gauss(along-650+cross*0.28,7)+2.4*gauss(along-627+cross*0.38,5)
    r = (high-low)*0.5
    exponent = 2.48 if palm else 2.17
    d = ((np.abs(v)**exponent + np.abs((y-low)/r-1)**exponent)**(1/exponent)-1)*np.minimum(width,r)
    d = np.maximum(d, np.maximum(start-along,along-end))
    field[:] = blend(field,d,fillet)


def finger(x, z, shift, length, width, arch, base_y):
    # Individual phalanges, padded fingertip, DIP and PIP, then a raised knuckle.
    sections = [(0,-0.1,92,96,0.1),(4,-0.05,82,105,0.47),(12,0,71,111,0.82),
                (21,0,67,114,0.89),(33,0,71,116,0.87),(42,0,77,120,0.90),
                (54,0,79,119,0.86),(73,0,81,126,0.93),(86,0,82,131,0.99),
                (97,0,81,131,0.99),(113,0,79,131,0.96),(143,0,76,140,1.04),
                (166,0,79,151,1.082),(192,0,85,139,0.95),(210,0,105,125,0.38)]
    profile = []
    for t, bow, lo, hi, radius in sections:
        k = t/166
        rise = arch*gauss(t-88,39) + base_y*gauss(t-166,40)
        off = z+shift*k + width*bow + 1.6*np.sin(k*4)
        profile.append([x+length*k,off,lo+rise,hi+rise+(width-24)*0.9,radius*width])
    return profile


def sculpt(glove):
    field = np.full(DIMS, 200, dtype='f')
    palm = [(515,42,108,115,13),(521,39,95,126,43),(534,36,81,133,73),
            (545,27,75,143,89),(566,26,74,150,96),(593,31,75,153,93),
            (630,47,80,154,81),(670,63,90,161,75),(697,76,91,171,74),
            (736,96,94,182,80),(806,131,97,189,81),(831,142,123,161,35)]
    sweep(field,palm,palm=True,glove=glove)
    # Little, ring, middle, index. Deliberately vary the hand spans on the two sides.
    fingers = [(437,-109,64,137,19.4,1,-10),(399,-51,48,158,22.1,5,-4),
               (386,9,34,166,23.8,6,2),(403,80,9,146,24.4,2,3)]
    if glove:
        fingers = [(434,-121,76,139,19.2,1,-10),(396,-62,59,161,22.0,3,-4),
                   (386,4,39,165,23.5,4,0),(400,93,-5,150,24.1,5,3)]
    maps = []
    for params in fingers:
        profile = finger(*params)
        sweep(field,profile,fillet=10 if glove else 9,glove=glove)
        maps.append((profile,(0,0),(1,0),params[3]*42/166))
    thenar = [(500,127,96,111,10),(523,128,76,119,27),(556,113,73,131,44),
              (595,94,75,147,51),(630,84,87,148,43),(674,78,99,136,20)]
    sweep(field,thenar,fillet=19,glove=glove)
    thumb = [(0,0,114,133,13),(31,0,83,142,34),(66,4,71,130,35),
             (97,8,70,125,32),(129,10,68,113,27),(154,8,66,116,29),
             (171,6,59,111,29),(187,5,46,103,27),(201,4,44,94,23),
             (214,3,56,82,13),(218,3,68,71,2)]
    base, axis = (625, 99),(-0.691,0.723)
    sweep(field,thumb,base,axis,fillet=16,glove=glove)
    maps.append((thumb,base,axis,57))
    # Contact patch, rolling gently over the stone's front chamfer.
    y, z = Y[None,:,None], Z[None,None,:]
    cut = blend(75-y,220-z,16)
    field = -blend(-field,-cut,6.0)
    field = gaussian_filter(field,0.82 if glove else 0.64)
    v, f, _, _ = marching_cubes(field,0.0,allow_degenerate=False)
    grad = np.array([map_coordinates(d,v.T,order=1) for d in np.gradient(field)]).T
    normals = grad / np.maximum(np.linalg.norm(grad,axis=1,keepdims=True),1e-8)
    v = v*STEP+ORIGIN
    uv, paint = details(v,maps)
    # Mirror only the old hand, preserving the dorsal side and clockwise winding.
    if not glove:
        v[:,0] *= -1
        normals[:,0] *= -1
    tri = v[f]
    if np.mean(np.sum(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])*normals[f[:,0]],axis=1)) > 0:
        f = f[:,::-1]
    name = 'cotton' if glove else 'artisan'
    print(name,len(v),len(f),v.min(0),v.max(0))
    with Path(__file__).with_name('hands_'+name+'.bin').open('wb') as out:
        np.array([len(v),len(f)*3],'<u4').tofile(out)
        for data in [v*.001,normals,uv,paint]:
            data.astype('<f4').tofile(out)
        f.astype('<i4').tofile(out)


def details(vertices,maps):
    x,y,z = vertices.T
    uv = np.zeros((len(x),2))
    color = np.zeros((len(x),4))
    color[:,1] = 0.96
    for i,(profile,base,axis,unit) in enumerate(maps):
        s = (x-base[0])*axis[0] + (z-base[1])*axis[1]
        w = -(x-base[0])*axis[1] + (z-base[1])*axis[0]
        table = np.asarray(profile)
        off,lo,hi,r = PchipInterpolator(table[:,0],table[:,1:])(np.clip(s,*table[[0,-1],0])).T
        t = (s-table[0,0])/unit if i<4 else (218-s)/unit
        side = (w-off)/np.maximum(17,r)
        dorsal = (y-(lo+hi)/2)/np.maximum(8,(hi-lo)/2)
        if i==4:
            side,dorsal = side*.83+dorsal*.55,dorsal*.83-side*.55
        mask = (s>=table[0,0]-4)&(s<=table[-1,0]+4)&(np.abs(w-off)<r+8)
        weight = np.clip((dorsal-0.05)*2.3,0,1)*np.clip((1.39-abs(side))*2.4,0,1)
        weight *= mask*np.clip((4.4-t)*1.8,0,1)
        flush = 0.65*gauss(t-0.4,.58)+0.46*gauss(t-1.03,.31)+0.76*gauss(t-2.15,.49)+0.64*gauss(t-3.92,.49)
        color[:,0] = np.maximum(color[:,0],flush*weight)
        use = (weight>color[:,2]) | (mask & (color[:,2]==0) & (t<4.4))
        uv[use] = np.column_stack((t,side))[use]
        color[:,2] = np.maximum(color[:,2],weight)
        color[:,3] = np.maximum(color[:,3],mask*gauss(dorsal-0.32,0.103)*np.clip((3.8-t)*2.5,0,1))
    color[:,1] *= (0.63+0.37*np.clip((y-75)/52,0,1))*(1-0.26*gauss(x-698,27))
    return uv,np.clip(color,0,1)


if __name__ == '__main__':
    sculpt(False)
    sculpt(True)
