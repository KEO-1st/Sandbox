"""Build an editable lamp and a separate studio lighting rig. Run in factory startup."""
import bpy as b, math, os, sys
from math import sin,cos,pi
from mathutils import Vector,Matrix
from pathlib import Path
root=Path(__file__).resolve().parent
b.ops.wm.read_factory_settings(use_empty=True)
scene=b.context.scene
scene.unit_settings.system='NONE'
scene.render.engine='CYCLES'
scene.cycles.samples=12
scene.cycles.use_denoising=True
scene.render.resolution_x=840
scene.render.resolution_y=1024
scene.render.resolution_percentage=100
scene.world=b.data.worlds.new('Skylight')
scene.world.color=(.25,.32,.48)
b.context.preferences.filepaths.save_version=0
def group(name):
    global collection
    collection=b.data.collections.new(name)
    scene.collection.children.link(collection)
def mat(name,hexcode,metal=0,rough=.36,power=0):
    m=b.data.materials.new(name)
    rgb=tuple((v/255)**2.2 for v in bytes.fromhex(hexcode))+(1,)
    m.diffuse_color=rgb
    m.use_nodes=True
    n=m.node_tree.nodes.get('Principled BSDF')
    for k,v in [('Base Color',rgb),('Metallic',metal),('Roughness',rough),('Emission Color',rgb),('Emission Strength',power)]:
        n.inputs[k].default_value=v
    return m
def mesh(name,verts,faces,m,smooth=False):
    data=b.data.meshes.new(name)
    data.from_pydata(verts,[],faces)
    data.materials.append(m)
    obj=b.data.objects.new(name,data)
    collection.objects.link(obj)
    if smooth:
        for p in data.polygons:p.use_smooth=True
    return obj
def grid(rows,wrap=True,cycle=False):
    n=len(rows[0]);h=len(rows)
    return [ (i*n+j,i*n+(j+1)%n,((i+1)%h)*n+(j+1)%n,((i+1)%h)*n+j)
        for i in range(h if cycle else h-1) for j in range(n if wrap else n-1)]
def ring(name,c,r,inner,h,m,edge=.02,tilt=0,N=40):
    e=min(edge,h*.39,(r-inner)*.39)
    profile=[(inner,-h/2+e),(inner+e,-h/2),(r-e,-h/2),(r,-h/2+e),(r,h/2-e),(r-e,h/2),(inner+e,h/2),(inner,h/2-e)]
    R=Matrix.Rotation(tilt,3,'Y')
    rows=[[Vector(c)+R@Vector((a*cos(t*2*pi/N),a*sin(t*2*pi/N),z)) for t in range(N)] for a,z in profile]
    o=mesh(name,sum(rows,[]),grid(rows,True,True),m,True)
    o.modifiers.new('Polished edges','WEIGHTED_NORMAL').keep_sharp=True
    return o
ivory=mat('Porcelain','F2F2E9',.21,.23)
gold=mat('Champagne','DAA765',.78,.24)
dark=mat('Basalt','223246',.58,.28)
aqua=mat('Lagoon','54F7ED',0,.25,2.4)
warm=mat('Opal','FFEDBA',0,.27,4)
def export(name):
    b.ops.export_scene.gltf(filepath=str(root/(name+'.glb')),export_format='GLB',export_apply=True,export_animations=False,export_yup=True)
def lamp():
    group('01   •   Plinth')
    for z,r,h,m in [(.09,.94,.18,dark),(.195,.88,.048,gold),(.267,.82,.09,dark),(.335,.79,.046,aqua),(.427,.77,.14,ivory),(.52,.64,.055,gold),(.59,.56,.1,dark)]:
        ring('Foot', (0,0,z),r,.006,h,m,.029,N=20)
    group('02   •   Sail')
    # Spine follows a continuous cubic. Superellipse sections keep the broad sides flat.
    def sail(name,m,start,end,ox,oy,w,d,power=.53):
        rows=[]
        for i in range(17):
            t=start+(end-start)*i/16
            x=-.08-3.9*t*t+2.68*t**3+.25*sin(2*pi*t)
            z=.5+8.31*t
            a=math.atan2(-7.8*t+8.04*t*t+.5*pi*cos(2*pi*t),8.31)
            width=.47-.25*t+.14*t**9
            depth=.38-.19*t+.075*t**9
            def sp(x):return math.copysign(abs(x)**power,x)
            row=[]
            for j in range(12):
                k=j*pi/6
                dx=width*(ox+w*sp(cos(k)))
                row.append((x+cos(a)*dx,depth*(oy+d*sp(sin(k))),z-sin(a)*dx))
            rows.append(row)
        mesh(name,sum(rows,[]),grid(rows)+[tuple(reversed(range(12))),tuple(range(192,204))],m,True)
    sail('Chassis',dark,0,1,0,0,.94,.96)
    sail('Porcelain wrap',ivory,.012,.987,-.37,0,.73,1.04)
    sail('Inner rail',gold,.022,.99,.9,0,.115,.83)
    for sign in (-1,1):
        sail('Inlay',gold,.045,.954,.27,sign*1.021,.072,.034)
        sail('Light guide',aqua,.085,.936,.61,sign*.953,.118,.036)
    group('03   •   Oculus')
    tilt=-.24
    C=Vector((.22,0,8.94))
    for label,z,r,ri,h,m in [
        ('Lower lip',-.228,1.56,1.43,.07,gold),('Diffuser',-.207,1.434,.96,.108,warm),
        ('Baffle',-.135,.991,.878,.18,dark),('Inner trim',-.035,.92,.865,.062,gold),
        ('Shell',-.025,1.605,1.02,.337,ivory),('Cove',.106,1.018,.918,.19,aqua),
        ('Seal',.156,1.552,1.035,.051,dark),('Crown',.211,1.484,1.04,.067,gold),
        ('Top light',.249,1.31,1.15,.034,warm)]:
        ring(label,C+Matrix.Rotation(tilt,3,'Y')@Vector((0,0,z)),r,ri,h,m,.024,tilt,32)
    export('solace')
    group('Render only   •   excluded from export')
    stage=mat('Stage','23344C',.1,.44)
    rows=[[ (x,y,z) for x in (-100,100)] for y,z in [(-100,0),(6,0),(9,.3),(12,2),(14,5),(15,9),(15,60)]]
    mesh('Cyclorama',sum(rows,[]),grid(rows,False),stage,True)
    def aim(o,loc,target):
        collection.objects.link(o);o.location=loc
        o.rotation_euler=(Vector(target)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    cam=b.data.objects.new('Portrait',b.data.cameras.new('Portrait'))
    aim(cam,(8,-19,-.0+1.85),(0,0,4.95));cam.data.lens=61;scene.camera=cam
    for loc,color,energy,size in [((5,-6,11),(1,.84,.65),1300,6),((-5,3,9),(.36,.72,1),1900,5),((-4,-4,5),(.62,.83,1),600,4),((.55,0,8.56),(1,.81,.55),320,2)]:
        light=b.data.lights.new('Softbox','AREA');light.energy=energy;light.size=size;light.color=color
        aim(b.data.objects.new('Softbox',light),loc,(0,0,3))
    collection.hide_viewport=True
    for screen in b.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                v=area.spaces.active
                v.region_3d.view_location=(0,0,4.8);v.region_3d.view_distance=15
                v.shading.color_type='MATERIAL'
    scene.render.filepath=str(root.parent/'review'/'solace.png')
    b.ops.wm.save_as_mainfile(filepath=str(root/'solace.blend'))
    b.ops.render.render(write_still=True)
if __name__=='__main__':lamp()
