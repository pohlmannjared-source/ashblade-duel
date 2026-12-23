# a look at bare bodies: blender -b -P tools/tryhuman.py
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from human import *
import bpy
from people import PEOPLE
H=[(n,Human(**p)) for n,p in PEOPLE.items()]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc=bpy.context.scene
for i,(n,h) in enumerate(H):
    F=h.faces('helper-tights')+h.faces('body',(h.W['head']+h.W['neck']+h.W['jaw']+h.W['hand.L']+h.W['hand.R']+sum(h.W[k] for k in h.W if 'fing' in k or 'thumb' in k)>.5))+h.faces('helper-l-eye')+h.faces('helper-r-eye');me=bpy.data.meshes.new(n);me.from_pydata(B(h.v+V(i*1.5,0,0)).tolist(),[],[tuple(c[0] for c in f) for f in F])
    u=me.uv_layers.new();u.data.foreach_set('uv',np.array([h.vt[c[1]] for f in F for c in f]).ravel());me.polygons.foreach_set('use_smooth',[True]*len(F));o=bpy.data.objects.new(n,me);sc.collection.objects.link(o)
    m=bpy.data.materials.new(n);m.use_nodes=True;t=m.node_tree;im=t.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(glob.glob(os.path.join(MH,'skins',SKIN[n],'*.png'))[0]) if 0 else None
    me.materials.append(m);x=o.modifiers.new('s','SUBSURF');x.levels=x.render_levels=1;print(n,{k:np.round(p,3).tolist() for k,p in h.j.items() if k[0]!='f'},'height %.3f'%(h.v[:13380,1].max()))
sc.render.engine='BLENDER_WORKBENCH';sc.display.shading.light='STUDIO';sc.display.shading.show_cavity=True
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));sc.collection.objects.link(cam);sc.camera=cam;cam.data.type='ORTHO'
from mathutils import Matrix
def shot(x,y,w,h_,a,f,W,H_):
    cam.data.ortho_scale=max(w,h_);r=math.radians(a);cam.location=(x+math.sin(r)*9,-math.cos(r)*9,y);cam.rotation_euler=(math.pi/2,0,r);sc.render.resolution_x=W;sc.render.resolution_y=H_;sc.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True)
shot(3.75,.95,9.2,2.1,0,'shots/h_full.png',2000,460)
for i,(n,h) in enumerate(H): 
    for a in(0,35): shot(i*1.5+(0 if a==0 else 0),h.j['head'][1]+.05,.42,.42,a,f'shots/h_{i}_{a}.png',500,500)
