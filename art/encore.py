"""Blender -b -t 4 -P art/encore.py from Sandbox. Z up, faces -Y."""
import bpy as b, math as m, json, pathlib
root=pathlib.Path(__file__).resolve().parents[1]
b.ops.wm.read_factory_settings(use_empty=True)
colors=dict(ink='201936',shell='fff1d5',pink='ff4775',berry='a42a58',brass='ffb44b',sea='1f9faa',mint='59ffec',light='fff9a0',armor='405495',lime='c1f94e',grape='7658da')
mats={}
for name,c in colors.items():
    mat=b.data.materials.new(name)
    mat.diffuse_color=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
    mats[name]=mat
def group(name,x):
    global col,shift
    col=b.data.collections.new(name)
    b.context.scene.collection.children.link(col)
    shift=x
def shape(name,c,p,d,r=0,a=0,kind='box'):
    if kind=='ball': b.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=7)
    elif kind=='drum': b.ops.mesh.primitive_cylinder_add(vertices=12)
    else: b.ops.mesh.primitive_cube_add()
    o=b.context.object
    o.name=name
    for k in list(o.users_collection):k.objects.unlink(o)
    col.objects.link(o)
    o.data.materials.append(mats[c])
    o.dimensions=d
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if r:
        mod=o.modifiers.new("Edge roll","BEVEL")
        mod.width=r
        mod.segments=2 if r>.21 else 1
        b.ops.object.modifier_apply(modifier=mod.name)
    o.rotation_euler=(0,a,0)
    o.location=(p[0]+shift,-p[2],p[1])
    return o
def ball(c,p,d):return shape('Sculpt',c,p,d,kind='ball')
def drum(c,p,d):return shape('Barrel',c,p,d,kind='drum')
group('Tempo',0)
ball('pink',(0,0,0),(5,3.95,3.9))
shape('Visor rim','brass',(0,-.12,1.19),(4.46,1.66,2.99),.79)
shape('Visor','ink',(0,-.12,1.34),(4.26,1.68,2.78),.79)
for s in [-1,1]:
    for c,z,w,h,y in [('berry',0,1.27,3.27,2.36),('shell',.2,1.23,3.3,2.45),('pink',.55,.7,2.41,2.51)]:
        shape('Ear',c,(s*1.2,y,z),(w,.76,h),.34,s*.26)
    for c,x,h in [('ink',2.35,2.35),('brass',2.62,2.13),('pink',2.78,1.76),('mint',2.94,.96)]:
        drum(c,(s*x,0,0),(h,h,.39)).rotation_euler.y=m.pi/2
    shape('LED','mint',(s*.94,.07,2.21),(.39,.18,.96),.088,s*.1)
    for j in [0,1]:shape('Blush','pink',(s*(1.21+j*.28),-.48,2.12),(.14,.18,.31),.04,.39)
    shape('Smile','light',(s*.17,-.41,2.21),(.49,.14,.14),.04,-s*.5)
    ball('shell',(s*1.48,-1.78,1.29),(1.26,1.2,1.25))
    for j in range(3):shape('Glove','pink',(s*1.49+.32*(j-1),-1.83,1.87),(.29,.26,.58),.11)
group('Husk',10)
ball('ink',(0,0,0),(2.75,1.97,2.7))
shape('Carapace','armor',(0,1,0),(2.76,2.22,1.94),.56)
shape('Mask','ink',(0,1.04,.9),(2.31,.71,1.24),.3)
shape('Core','lime',(0,-.22,1),(.76,.28,.76),.08,.785)
for s in [-1,1]:
    shape('Eye','lime',(.56*s,1.13,1.28),(.68,.16,.27),.065,-s*.34)
    shape('Fang','shell',(s*.61,.52,1.2),(.23,.24,.58),.06,s*.14)
    shape('Frond','sea',(.66*s,2.15,0),(.58,.51,1.32),.19,s*.49)
    ball('grape',(1.38*s,.23,0),(1.15,1.4,1.35))
    shape('Gauntlet','armor',(s*1.53,-.39,.86),(1.26,1.59,1.26),.35,-s*.22)
    shape('Boot','ink',(s*.76,-1.5,.22),(1.26,1.56,1.12),.32)
    for j in range(3):shape('Knuckle','sea',(s*1.53+.29*(j-1),-.4,1.64),(.26,.21,.63),.07)
group('Comet',17)
shape('Grip','ink',(0,0,0),(.53,.75,1.47),.1)
shape('Housing','pink',(0,.8,.74),(.82,2.42,.92),.2)
shape('Sight','brass',(0,1.36,.3),(.31,1.26,.29),.07)
for c,z,r,l in [('ink',2,.77,1),('brass',2.35,.94,.48),('sea',2.65,.71,.26),('mint',2.8,.53,.14)]:
    drum(c,(0,.8,z),(r,r,l)).rotation_euler.x=m.pi/2
for i in range(3):shape('Heat sink','shell',(0,.76,.06+.31*i),(.88,.18,.51),.045)
group('Fin',21)
drum('ink',(0,0,0),(.42,.42,1.55))
for j in range(5):drum('brass',(0,j*.24-.5,0),(.47,.47,.09))
shape('Guard','brass',(0,.75,0),(.53,1.59,.3),.1)
for c,x in [('sea',0),('mint',.01)]:
    o=shape('Swept blade',c,(x,2,0),(.26 if not x else .09,.91,2.62))
    for v in o.data.vertices:
        if v.co.z>0: v.co.y=v.co.y*.05-.75;v.co.x*=.16
        elif x: v.co.y=v.co.y*.36-.39
group('visor',25)
shape('Frame','ink',(0,.02,.57),(1.62,.28,.54),.11)
for s in [-1,1]:
    shape('Lens','shell',(.37*s,.04,.73),(.68,.09,.35),.04,-s*.13)
    shape('Wing','brass',(.77*s,.03,.23),(.11,.77,.13),.04)
group('crown',29)
for s in [-1,1]:
    for x,c,r in [(.77,'ink',.73),(.88,'shell',.63),(.97,'mint',.34)]:
        drum(c,(x*s,0,0),(r,r,.16)).rotation_euler.y=m.pi/2
    shape('Antenna','shell',(.68*s,.55,0),(.14,.35,1.08),.048,s*.32)
shape('Band','ink',(0,.94,0),(1.31,.32,.2),.064)
group('jacket',33)
shape('Vest','shell',(0,0,0),(2.12,1.28,1.58),.19)
shape('Belt','ink',(0,-.62,0),(2.16,1.32,.28),.06)
for s in [-1,1]:
    shape('Lapel','ink',(s*.32,.31,.66),(.23,.09,1.15),.04,s*.49)
    shape('Flash','mint',(s*.7,-.31,.66),(.53,.08,.12),.02)
b.context.view_layer.update()
data={}
for c,x in zip(b.context.scene.collection.children,[0,10,17,21,25,29,33]):
    groupdata=[]
    for o in c.objects:
        me=o.data
        pts=[]
        for v in me.vertices:
            p=o.matrix_world@v.co
            pts.extend(round(a*1000) for a in (p.x-x,p.z,-p.y))
        key=me.materials[0].name
        groupdata.append([('!' if key in ['light','mint','lime'] else '')+colors[key],pts,[[i+1 for i in f.vertices] for f in me.polygons]])
    data[c.name]=groupdata
(root/'src/shared/EncoreData.luau').write_text('-- Generated by art/encore.py\nreturn [=['+json.dumps(data,separators=(',',':'))+']=]\n')
b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(root/'art/encore.blend'),compress=True)
