import bpy as b,json,math,os
from math import *
from mathutils import Vector
b.ops.wm.read_factory_settings(use_empty=True)
S=b.context.scene; R=S.render
R.engine='BLENDER_WORKBENCH'
h=S.display.shading;h.light='STUDIO';h.studio_light='paint.sl';h.color_type='MATERIAL';h.show_cavity=True;h.cavity_type='WORLD';h.curvature_ridge_factor=1.6
S.display.render_aa='5';S.view_settings.view_transform='Standard'
S.world=b.data.worlds.new('Midnight');S.world.color=(.008,.014,.046)
R.resolution_percentage=100;R.fps=24;S.frame_end=96
mats={}
def mat(t):
 if t in mats:return mats[t]
 typ,v=t.split(':');m=mats[t]=b.data.materials.new(t)
 m.diffuse_color=tuple((int(v[k:k+2],16)/255)**2.2 for k in (0,2,4))+(1,)
 m.metallic=.6 if typ=='Metal' else .12;m.roughness=.34
 return m
def obj(name,data,col,parent=None):
 o=b.data.objects.new(name,data);col.objects.link(o);o.parent=parent
 if data==None:o.empty_display_size=.06
 return o
def vec(v):return Vector((v['x'],-v['z'],v['y']))
def build(k,chunks,col):
 root=obj(k,None,col);lo=1e5;hi=-1e5;wide=0
 for n,(t,motions,v,f) in enumerate(chunks):
  p=root;off=Vector()
  for a in motions:
   pivot=vec(a['pivot']);q=obj(a['kind'],None,col,p);q.location=pivot-off;rest=q.location.copy();off=pivot;p=q
   axis=vec(a['axis']);ax=max(range(3),key=lambda j:abs(axis[j]))
   for frame in range(1,99,3):
    u=tau*(frame-1)/24*a['speed']+a['phase']
    prop='location' if a['kind']=='bob' else 'rotation_euler'
    if prop=='location':q.location[ax]=rest[ax]+a['amount']*sin(u)
    else:q.rotation_euler[ax]=axis[ax]*(u if a['kind']=='spin' else a['amount']*sin(u))
    q.keyframe_insert(data_path=prop,index=ax,frame=frame)
  pts=[(x-off.x,-z-off.y,y-off.z) for x,y,z in zip(v[::3],v[1::3],v[2::3])]
  lo=min(lo,min(v[1::3]));hi=max(hi,max(v[1::3]));wide=max(wide,2*max(abs(.868*x-.497*z) for x,z in zip(v[::3],v[2::3])))
  me=b.data.meshes.new(k);me.from_pydata(pts,[],list(zip(f[::3],f[1::3],f[2::3])));me.materials.append(mat(t))
  me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
  o=obj(k+'_'+str(n+1),me,col,p)
 return root,lo,hi,max(wide,.1)
def instance(k,col,base,x,z):
 a=obj(k,None,col);a.location=(x,0,z);a.rotation_euler=(.19,0,-.52)
 o=obj('Look',None,col,a);o.instance_type='COLLECTION';o.instance_collection=base
 return a
pals,objects=json.load(open('catalog.json'))
grid=b.data.collections.new('240 • THROW');S.collection.children.link(grid)
show=b.data.collections.new('15 • SPECIES');S.collection.children.link(show)
for i,p in enumerate(pals):
 print(p['id'],flush=True)
 a=json.load(open('cache/'+p['id']+'.json'))
 k='pal_'+p['id'];base=b.data.collections.new(k);base.use_fake_user=True
 root,lo,hi,w=build(k,a[k],base)
 zoom=min(3.22/(hi-lo),4.31/w)
 root.location.z=-lo
 hero=instance(k,show,base,((i%5)-2)*5,(1-i//5)*5-1.6);hero.scale=(zoom,)*3
 line=b.data.collections.new(p['name']);grid.children.link(line)
 for j,id in enumerate(objects):
  k=id+'_'+p['era'];r=instance(k,line,base,(j-7.5)*5,(7-i)*5-2.22)
  r.scale=(min(zoom,2.69/(hi-lo)),)*3
  relic,y0,y1,rw=build(k,a[k],line)
  size=min((hi-lo)*.43/(y1-y0),(hi-lo)*.52/rw)
  mount=obj('Held • '+k,None,line,r);mount.location.z=hi-lo+.18
  relic.parent=mount;relic.scale=(size,)*3;relic.location.z=-y0*size
  for fr in range(1,98,3):
   u=tau*(fr-1)/96
   mount.rotation_euler.z=.18*sin((1+j%4)*u+i*.27)+.031*j*sin(u)
   mount.rotation_euler.y=.09*cos((1+j//4)*u+j)
   mount.keyframe_insert(data_path='rotation_euler',frame=fr)
  r['Held']=k;r['Look']='pal_'+p['id'];r['HeldScale']=size
cam=obj('Gallery',b.data.cameras.new('Gallery'),S.collection);S.camera=cam;cam.location=(0,-55,0);cam.rotation_euler.x=pi/2;cam.data.type='ORTHO'
def setup(full):
 grid.hide_render=grid.hide_viewport=not full;show.hide_render=show.hide_viewport=full
 cam.data.ortho_scale=80 if full else 25
 R.resolution_x,R.resolution_y=(4800,4500) if full else (2000,1200)
 S.frame_set(7)
setup(True)
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('Throw.blend'),compress=True)
for full,path in [(False,'heroes'),(True,'grid')]:
 setup(full);R.filepath=os.path.abspath(path+'.png');b.ops.render.render(write_still=True)
