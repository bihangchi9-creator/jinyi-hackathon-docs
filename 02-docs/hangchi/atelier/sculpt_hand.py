"""Author a continuous, riggable substitute for A01. No input model or textures.

The field is sculpted in mm with +z towards the fingertips, reflected to Godot
-Z on output. Pipe the temporary binary into bake_hand.gd. Authoring only.
"""
import sys
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from skimage.measure import marching_cubes

# Metacarpophalangeal pivots, flexion axes, three segment lengths,
# knuckle breadths. Thumb starts at the carpometacarpal joint.
DIGITS = [
    ((-28, -.6, 95), (-.077, -.035, 1.), (34, 23, 20), 10.56),
    ((-7.9, .5, 101), (-.009, -.046, 1.), (38, 25, 20.8), 10.48),
    ((12.3, -.45, 96.7), (.060, -.080, 1.), (35., 23., 20.), 9.91),
    ((30.5, -2.4, 85.7), (.166, -.103, 1.), (28., 18.4, 17.), 8.56),
    ((-24.5, -5.9, 36.5), (-.548, -.157, .840), (34., 28., 23.), 13.68),
]


def unit(a):
    return a / np.maximum(1e-7, np.linalg.norm(a, axis=-1, keepdims=True))


def smooth(a, b, x):
    u = np.clip((x-a)/(b-a), 0.0, 1.0)
    return u*u*(3.0-2.0*u)


def ease_min(a, b, k):
    return np.minimum(a,b) - np.maximum(k-abs(a-b),0)**2/(4*k)


def bump(x, center, extent):
    return np.exp(-np.square((x-center)/extent))


def profile(z, keys, values):
    return np.interp(z, keys, values).astype(np.float32)


def flesh(q):
    x,y,z = q.T
    k = [-33,-14,6,21,37,54,69,80,90,99,108]
    width = profile(z,k,[26,27.8,28.5,30.7,33.8,37.6,40.8,40.7,38.,33.,25.])
    height = profile(z,k,[20.7,20.1,19.3,18.5,17.,16.25,15.28,14.06,12.24,10.9,9.6])
    mid = -1.83 + 2.16*bump(z,71,39)
    # The little-finger side rolls away from the index knuckle.
    curve = (x-mid)/width
    y_center = -.21 - 3.16*curve**2 + 1.72*bump(z,73.,29.)
    power = 2.39+.44*bump(z,82.,42.)
    surface = (np.power(abs(curve)**power+abs((y-y_center)/height)**power,1./power)-1.)*height
    # At the webbing the palm scallops into the four proximal phalanges.
    limit = 95.2-.0081*(x+8.)**2-.0502*(x+8.)+.78*np.cos(.29*x+1.87)
    surface = -ease_min(-surface,limit-z,8.2)
    surface = -ease_min(-surface,z+30.1,6.7)

    def mound(c,r,tilt):
        u = x-c[0]-(z-c[2])*tilt
        return (np.sqrt((u/r[0])**2+((y-c[1])/r[1])**2+((z-c[2])/r[2])**2)-1.)*min(r)

    # Thenar and hypothenar pads sit under the arch of the palm.
    surface = ease_min(surface, mound((-23.,-9.78,46.), (17.,14.3,38.),-.22), 9.4)
    surface = ease_min(surface, mound((20.6,-8.07,43.7), (13.1,11.7,38.),.174), 9.7)
    surface = ease_min(surface, mound((-36.,-6.1,70.8), (16.1,10.4,13.8),.31), 7.1)
    dorsal = smooth(1.,12.,y)
    for j,(a,_,_,_) in enumerate(DIGITS[:4]):
        track = (a[0]+4.)*(.24+.76*z/a[2])-4.
        surface -= dorsal*(.73*bump(x,track,3.4)*bump(z,67.,32.)
                    +1.24*bump(x,a[0],7.2)*bump(z,a[2]-7.,9.))
    return surface


def digit(q, j):
    base, direction, lengths, radius = DIGITS[j]
    axis = unit(np.array(direction,dtype=np.float32))
    top = np.array([-.83,.56,-.51] if j==4 else [0.,1.,0.],dtype=np.float32)
    top = unit(top-axis*top.dot(axis))
    across = np.cross(top,axis)
    delta = q-np.asarray(base,np.float32)
    # Avoid spawning worker threads for small matrix products.
    t = (delta*axis).sum(axis=1)
    lat = (delta*across).sum(axis=1)
    up = (delta*top).sum(axis=1)
    a,b,end = np.cumsum(lengths)
    tip = end-t
    curve = (.046 if j!=4 else .076)*np.maximum(t-a,0.)+.037*np.maximum(t-b,0.)
    up = up+curve
    neck = [-22,0,9,a-7,a-1,a+4,b-7,b,b+5,end-7,end-2,end]
    if j==4:
        profile_x = [.91,1.05,1.,.92,.932,.884,.81,.824,.751,.727,.617,.485]
    else:
        profile_x = [.83,1.,.964,.877,.938,.914,.824,.817,.784,.746,.628,.44]
    breadth = profile(t,neck,profile_x)*radius
    thickness = profile(t,neck,[.95,1.08,1.03,.978,1.,.971,.888,.89,.854,.795,.617,.47])*radius
    # Flatten the plane under the nail. Keep the fingertip pad rounded.
    pad = smooth(10.,3.,tip)
    under = -.123*radius*pad
    power = 2.05+.34*smooth(14.,23.,t)-.31*pad
    radius_xy = abs(lat/breadth)**power+abs((up-under)/thickness)**power
    sec = (radius_xy**(1./power)-1.)*breadth
    cap = end-t
    sec = -ease_min(-sec,cap,radius*.91)
    sec = -ease_min(-sec,t+(9. if j!=4 else 6.),radius*.59)
    nail_y = (tip-8.3)/6.56*(10.2/radius)**.51
    nail_x = lat/(radius*.567)
    groove = np.sqrt(np.abs(nail_x)**2.8+np.abs(nail_y)**2.36)
    sec += .42*bump(groove,1.,.19)*smooth(.0,.5,up)
    sec += .47*bump(t,a+2.,1.1)*smooth(-3.,-7.,up)
    return sec, t, lat, up, nail_x, nail_y, base, axis


def sculpt(step):
    origin = np.array([-85.,-36.,-38.],np.float32)
    counts = np.ceil((np.array([58.,30.,195.])-origin)/step).astype(int)
    pts = (np.indices(tuple(counts),dtype=np.float32).reshape(3,-1).T*step+origin)
    sdf = flesh(pts)
    for j in range(5):
        d,t,*_ = digit(pts,j)
        softness = np.where(t<5.,5.84,2.03) if j!=4 else np.where(t<37.,8.57,3.77)
        sdf = ease_min(sdf,d,softness).astype(np.float32)
    field = gaussian_filter(sdf.reshape(tuple(counts)),.59)
    p,tri,_,_ = marching_cubes(field,0.,allow_degenerate=False)
    norm = unit(np.array([map_coordinates(g,p.T,order=1) for g in np.gradient(field)]).T)
    return p*step+origin, norm, tri.astype(np.int32)


def dress(p,n):
    x,y,z = p.T
    masses = np.zeros((len(p),16),dtype=np.float32)
    targets = [[0.,0.,0.]]
    tips = []
    uv = np.full((len(p),2),2.71,np.float32)
    red = .194+.065*np.cos(z*.27+x*.07)
    crease = .0*x
    soot = .14*bump(z,23.,21.)
    back = smooth(3.,14.,y)
    nail = np.zeros(len(p))
    scores = [flesh(p)]
    digits = [digit(p,j) for j in range(5)]
    for j,values in enumerate(digits):
        scores.append(values[0])
    mixing = np.exp(-np.clip(np.stack(scores,axis=1)*.65,-7.,28.))
    weights = mixing / mixing.sum(axis=1,keepdims=True)
    masses[:,0] = weights[:,0]
    for j,(_,t,lat,up,nx,ny,base,axis) in enumerate(digits):
        a,b,end = np.cumsum(DIGITS[j][2])
        targets.extend([base,base+axis*a,base+axis*b])
        tips.append(base+axis*end)
        start = smooth(-11.,14.,t) if j!=4 else smooth(-5.,26.,t)
        hinge = smooth(a-8.1,a+8.1,t)
        tip = smooth(b-7.2,b+7.2,t)
        m = weights[:,j+1]
        masses[:,0] += m*(1.-start)
        masses[:,3*j+1] = m*(start-hinge)
        masses[:,3*j+2] = m*(hinge-tip)
        masses[:,3*j+3] = m*tip
        last = (m>.48) & (t>end-29.)
        uv[last] = np.stack([nx[last],ny[last]],axis=1)
        nail += m*smooth(1.2,4.2,up)*smooth(end-25.,end-20.,t)
        knuckle = bump(t,a,6.5)+.67*bump(t,b,4.4)+.74*bump(t,2.,8.)
        red += m*(.48*knuckle+.386*bump(t,end-5.7,7.7))
        soot += m*(.19*knuckle+.25*smooth(3.,-6.,up)*bump(t,11.,16.))
        for joint in [a,b]:
            for s in [-2.5,.0,2.1]:
                arc = t-joint-s-(.015 if s>0 else .009)*lat**2
                crease += m*(.16 if s else .38)*bump(arc,0.,.93)
        crease += m*.3*bump(t,4.,2.1)*smooth(.0,-6.,up)
        if j<4:
            soot += .126*bump(x,base[0]+9.,3.6)*bump(z,base[2]-8,18.)
            red += .27*bump(x,base[0],8.5)*bump(z,base[2]-6.,10.5)*back
    # Preserve the dark part of each web at maximum flexion.
    pigment = np.clip(np.column_stack([red,crease,soot,nail]),.0,1.)
    uv2 = np.column_stack([x+.13*y,z+.26*y])*.001
    bones = np.argsort(-masses,axis=1)[:,:4].copy()
    influence = np.take_along_axis(masses,bones,axis=-1).clip(0.,1.)
    influence /= influence.sum(axis=1,keepdims=True)
    return np.array(targets),np.array(tips),bones,influence,pigment,uv,uv2


def main(out):
    p,n,tri = sculpt(1.31)
    pivots,tips,bones,weights,col,uv,uv2 = dress(p,n)
    p[:,2]*=-1.
    n[:,2]*=-1.
    pivots[:,2]*=-1.
    tips[:,2]*=-1.
    a,b,c = p[tri].transpose(1,0,2)
    if np.mean(np.einsum('ij,ij->i',np.cross(b-a,c-a),n[tri[:,0]]))>0.:
        tri = tri[:,::-1].copy()
    with open(out,'wb') as stream:
        for arr,kind in [
            ([len(p),tri.size],'<i4'),(pivots*.001,'<f4'),(tips*.001,'<f4'),
            (p*.001,'<f4'),(n,'<f4'),(col,'<f4'),(uv,'<f4'),(uv2,'<f4'),
            (bones,'<i4'),(weights,'<f4'),(tri,'<i4')
        ]:
            assert np.isfinite(arr).all()
            np.asarray(arr,dtype=kind).tofile(stream)
    print(f'{len(p)} vertices, {len(tri)} faces, maximum weight error {abs(weights.sum(axis=1)-1).max():.7f}')


if __name__ == "__main__":
    main(sys.argv[1])
