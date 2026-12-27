"""The Tide Court. Generate only this section, in Blender Z-up coordinates."""
import sys,random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from solace import *
# Batch before linking to avoid thousands of Blender objects.
import solace
batches={}
def mesh(name,verts,faces,m,smooth=False):
    chunks=batches.setdefault((m,smooth),[])
    if not chunks or len(chunks[-1][0])+len(verts)>5000:chunks.append(([],[]))
    v,f=chunks[-1]
    offset=len(v)
    v.extend(verts)
    f.extend([tuple(i+offset for i in face) for face in faces])
random.seed(19)
rand=random.uniform
pick=random.choice
V=Vector
Z=V((0,0,1))
def radial(a):
    return V((cos(a),sin(a),0))
def at(r,a,z=0):
    return radial(a)*r+Z*z
floor=mat('Pearl','DEDCD4')
mist=mat('Shell','CFD5D6')
stone=mat('Dove','99B2BF')
teak=mat('Cedar','BA7351')
navy=mat('Marine','244956')
glass=mat('Glazing','428FA3')
water=mat('Tidal','1EBCBF')
glint=mat('Foam','95FFF6')
leaves=[mat('Leaf'+str(i),c) for i,c in enumerate(['126954','23855C','41AE60','91CC51','B6DC52','0E5655'])]
flowers=[mat('Bloom'+str(i),c) for i,c in enumerate(['FF5A35','FFB222','FF6682'])]
bark=mat('Bark','704134')
cloud=mat('Cirrus','F6FAFF')
def surface(label,rows,m,wrap=False,cycle=False,smooth=False,cap=False):
    faces=grid(rows,wrap,cycle)
    n=len(rows[0])
    if cap:faces+=[tuple(reversed(range(n))),tuple(range(n*(len(rows)-1),n*len(rows)))]
    return mesh(label,sum(rows,[]),faces,m,smooth)
def arc(m,ri,ro,z,h,start=0,end=2*pi,N=72,shift=V((0,0,0)),rise=lambda a:0):
    rows=[]
    for j in range(N+1):
        a=start+(end-start)*j/N
        rows.append([shift+at(r,a,z+dz+rise(a)) for r,dz in [(ri,0),(ri,h),(ro,h),(ro,0)]])
    if h<=.03 or (h==.14 and z==-.14) or (m==glint and h<.02):
        return surface('Inlay',[row[1:3] for row in rows],m)
    return surface('Arc',rows,m,True,False,False,True)
def tube(m,points,radii,n=8):
    rows=[]
    for i,p in enumerate(points):
        direction=(points[min(i+1,len(points)-1)]-points[max(i-1,0)]).normalized()
        x=direction.cross(V((1,.05,.03))).normalized()
        y=direction.cross(x)
        rows.append([p+(x*cos(j*2*pi/n)+y*sin(j*2*pi/n))*radii[i] for j in range(n)])
    return surface('Sweep',rows,m,True,False,True,True)
def oval(m,p,s,n=9,h=5):
    rows=[]
    for i in range(h+1):
        a=-1.56+3.12*i/h
        rows.append([p+V((s[0]*cos(a)*cos(j*2*pi/n),s[1]*cos(a)*sin(j*2*pi/n),s[2]*sin(a))) for j in range(n)])
    surface('Crown',rows,m,True,False,True,True)
group('01 | Floating hull and paving')
for m,ri,ro,z,h in [(dark,.01,26,-2.5,2.38),(ivory,23,26.2,-1.79,1.53),(aqua,25.5,26.22,-1.88,.105),(gold,25,26.23,-.26,.13),(navy,.01,24.4,-3.2,.72),(gold,22,24,-3.33,.14),(dark,.01,20,-4.6,1.3),(aqua,19,20.02,-4.5,.13)]:
    arc(m,ri,ro,z,h)
for ri,ro,n in [(9.3,11,32),(11.04,14.8,24),(14.84,18.6,32),(18.64,22.35,40),(22.39,26.1,44)]:
    for j in range(n):
        a=j*2*pi/n
        arc(pick([floor,floor,floor,mist]) if ri>10 else stone,ri,ro,-.14,.14,a+.001,(j+1)*2*pi/n-.001,4)
for r in [10.8,10.94,18.62,25.65]:arc(gold,r,r+.055,0,.02)
for start,end in [(-.33,1.55),(3.55,5.65)]:
    arc(glass,25.5,25.58,.15,2.45,start,end,34)
    arc(dark,25.39,25.7,0,.21,start,end,34)
    arc(gold,25.4,25.69,2.6,.115,start,end,34)
    for j in range(13):
        a=start+(end-start)*j/12
        arc(ivory,25.34,25.71,.2,2.4,a-.003,a+.003,1)
group('02 | Reflecting basin')
for m,ri,ro,z,h in [(ivory,8.56,9.55,0,.48),(gold,8.49,8.62,.43,.09),(aqua,8.35,8.52,.29,.13),(water,.01,8.47,.09,.11)]:
    arc(m,ri,ro,z,h)
# Broken glints follow the waterline, with a hand-cut mosaic under the surface.
for i in range(125):
    r=rand(.6,8.4);a=rand(0,6.28)
    arc(glint,r,r+rand(.015,.055),.219,.006,a,a+rand(.035,.2),3)
for j in range(3):
    r=2.4+j*1.55
    arc(glint,r,r+.045,.211,.008,0,2*pi,64)
# A cantilevered oculus on three sweeping piers, with a timber soffit.
group('03 | Crescent gallery')
lo,hi=1.51,3.77
def rise(a):return 2.5*cos(2.78*(a-lo))+.55*sin(a*3)
for m,ri,ro,z,h in [(ivory,11.9,26.7,13.1,.89),(gold,11.86,12.05,13.22,.22),(dark,12.2,26.45,12.7,.42),(warm,12.3,12.5,12.65,.16),(teak,12.8,25.9,12.66,.1),(gold,26.6,26.8,13.65,.17),(ivory,12.35,26.3,14,.28)]:
    arc(m,ri,ro,z,h,lo,hi,62,rise=rise)
for j in range(59):
    a=lo+.018+j*.038
    arc(dark,12.87,26,12.6,.09,a,a+.006,1,rise=rise)
for a in [1.64,2.62,3.63]:
    for s in [-1,1]:
        rows=[]
        for j in range(15):
            t=j/14
            angle=a+s*(.025+.12*t**2)
            r=21.6-6*t**3
            w=.84+.96*t**4
            z=t*(13.3+rise(angle))
            rows.append([at(r+dr,angle+da,z) for dr,da in [(-w,-.023),(w,-.023),(w,.023),(-w,.023)]])
        surface('Wishbone',rows,ivory,True,False,False,True)
        tube(gold,[row[0]+radial(a)*.045 for row in rows],[.105]*15)
        tube(warm,[(row[0]+row[3])*.5-radial(a)*.04 for row in rows],[.07]*15,6)
for j in range(31):
    a=2.01+j*.043
    arc(glass,24.62,24.82,0,12.91+max(rise(a),rise(a+.042)),a,a+.042,1)
    arc(teak,23.87,24.87,0,12.8+rise(a),a,a+.012,1)
for z in [1.2,8.2]:
    arc(gold,24.1,24.7,z,.12,2.01,3.34,40)
for a in [1.85,2.36,2.9,3.39]:
    p=at(16.5,a)
    h=12.55+rise(a)
    tube(gold,[p+Z*(h-2.6),p+Z*h],[.04,.04])
    ring('Pendant',p+Z*(h-2.6),1.32,1.16,.23,gold,N=24)
    ring('Pendant light',p+Z*(h-2.7),1.28,1.18,.13,warm,N=24)
group('04 | Botanical beds')
def frond(p,a,L,H,D,width,m,split=False):
    d=radial(a);side=radial(a+pi/2)
    def spine(t):return p+d*(L*t)+Z*(H*t-D*t*t)
    if split:
        tube(m,[spine(i/10) for i in range(11)],[.105-.009*i for i in range(11)],5)
        for j in range(11):
            t=.07+j*.08
            w=width*sin(pi*t)**.64
            for s in (-1,1):
                root=spine(t)
                tip=root+side*s*w+d*(.56+.64*t)+Z*(-w*.59)
                mid=(root+tip)*.5+Z*(.22*w)
                mesh('Leaflet',[root,spine(t+.1),mid,tip,mid-d*.36],[(0,1,2),(2,3,4),(0,2,4)],m)
    else:
        rows=[]
        for j in range(5):
            t=j/4;v=spine(t);w=width*(sin(pi*t)**.82+.009)
            rows.append([v-side*w,v+Z*w*.39,v+side*w])
        surface('Leaf',rows,m)
def palm(p,a,h,scale):
    points=[p+at(2.3*t*t,a,h*t) for t in [i/10 for i in range(11)]]
    tube(bark,points,[.54-.28*j/10 for j in range(11)],10)
    for j in range(1,10):
        tube(teak,[points[j],points[j]+Z*.1],[.57-.28*j/10,.54-.28*j/10])
    for j in range(14):
        t=j/14
        frond(points[-1],a+j*2.4,scale*(7-t*3),scale*(5+5*t),scale*(8-3*t),scale*1.24,pick(leaves[0:3] if t<.6 else leaves[1:5]),True)
def plant(p,size):
    for j in range(8):
        frond(p,j*2.4+size,rand(.6,1.8)*size,rand(1.6,3.7)*size,1.28*size,.36*size,pick(leaves))
    if random.random()<.79:
        for j in range(3):
            q=p+at(.38,j*2.1,rand(1.32,2.05)*size)
            tube(leaves[1],[p,q],[.039,.026],4)
            for k in range(3):
                frond(q,j*2.1+k*.4,.52-k*.13,.5+k*.14,.16,.155,flowers[(k+j)%3])
for a0,a1,inner,outer,trees in [(-.37,1.22,16.4,25,[(.09,11),(.38,8),(.96,12)]),(1.79,3.47,18.9,23.6,[]),(3.79,4.32,14,24.7,[(4.06,10)]),(5.09,5.72,16.2,25,[(5.54,9)])]:
    for m,ri,ro,z,h in [(ivory,inner,outer,0,1.43),(gold,inner-.03,outer+.03,.35,.095),(navy,inner+.35,outer-.35,1.43,.12),(leaves[1],inner+.4,outer-.4,1.54,.075)]:
        arc(m,ri,ro,z,h,a0,a1,32)
    for a,h in trees:palm(at((inner+outer)/2,a,1.59),a+1,h,rand(.88,1.1))
    for j in range(int((a1-a0)*20)):
        p=at(rand(inner+1,outer-1),rand(a0+.04,a1-.04),1.6)
        plant(p,rand(.76,1.56))
    for j in range(int((a1-a0)*24)):
        p=at(inner+rand(.4,1.8),rand(a0+.01,a1-.01),1.6)
        oval(pick(leaves[:4]),p,(rand(.75,1.35),1,rand(.5,1.25)),7,4)
    for m,ri,ro,z,h in [(dark,inner-1.5,inner,1.05,.27),(teak,inner-1.63,inner,1.32,.18),(warm,inner-1.48,inner-1.42,1,.065)]:
        arc(m,ri,ro,z,h,a0+.05,a1-.05,32)
    for k in range(1,5):
        r=inner-1.63+k*.315
        arc(bark,r,r+.028,1.509,.012,a0+.05,a1-.05,32)
group('05 | Low cloud bank')
# A continuous sea of billows. Fade the distant ridges into atmospheric haze.
from mathutils import noise
noise.seed_set(24)
rows=[]
for i in range(53):
    r=.1+3.6*i+.0014*i**3
    row=[]
    for j in range(160):
        a=j*2*pi/160
        x,y,_=at(r,a)
        q=V((x*.029,y*.029,1.73))
        waves=noise.fractal(q,1.25,2,3)
        crests=noise.ridged_multi_fractal(q*.79,1.1,2,3,1,1.5)
        z=-24+min(1,(r-31)/95)*16+waves*9+crests*3.8
        row.append(V((x,y,z)))
    rows.append(row)
# Wind faces upward (azimuth crossed with inward radial direction).
surface('Cloud sea',rows[::-1],cloud,True,False,True)
# Thin radial jets and two stepped spillways set into the basin.
group('06 | Pool')
spray=mat('Spray','76F4F5')
for m,ri,ro,z,h in [(navy,.01,2.45,.18,.32),(gold,2.23,2.46,.48,.09),(water,.01,2.28,.51,.11),
                     (ivory,.01,1.24,.58,.81),(gold,1.15,1.32,1.36,.13),(glint,.01,1.23,1.48,.06)]:
    arc(m,ri,ro,z,h,N=44)
for j in range(23):
    a=j*2*pi/23
    h=rand(1,1.7)
    pts=[at(.35+1.58*t,a,1.51+h*4*t*(1-t)-.91*t*t) for t in [i/14 for i in range(15)]]
    tube(spray,pts,[.038]*15,5)
    for k in range(2):
        oval(glint,pts[9+k]+at(.14,k*3,.19),(.036,.036,.063),4,2)
for j in range(16):
    a=j*2*pi/16
    tube(spray,[at(2.37+t*.9,a,.56+.25*t-.62*t*t) for t in [i/6 for i in range(7)]],[.067]*7,5)
    arc(glint,.22,.29,.23,.014,0,6.28,14,at(3.26,a))
for (m,smooth),chunks in batches.items():
    for v,f in chunks:solace.mesh(m.name,v,f,m,smooth)
export('terrace')
