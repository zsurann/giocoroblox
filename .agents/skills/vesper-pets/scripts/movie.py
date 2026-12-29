import bpy as b,os
s=b.context.scene
for c in s.collection.children:
 c.hide_render=c.hide_viewport=c.name.startswith('240')
s.camera.data.ortho_scale=25
s.render.resolution_x=1400;s.render.resolution_y=840
s.render.filepath=os.path.abspath('motion/')+'/'
s.display.render_aa='5';s.render.image_settings.compression=10
s.frame_step=2
b.ops.render.render(animation=True)
