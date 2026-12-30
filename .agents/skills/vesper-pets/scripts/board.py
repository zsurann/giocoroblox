import json,subprocess
from pathlib import Path
pets,items=json.load(open('catalog.json'))
W=5200; H=6000
cmd=['magick','-size',f'{W}x{H}','xc:#0a1026','(','heroes.png','-resize','2150x1290',')','-geometry','+1500+40','-composite','grid.png','-geometry','+360+1460','-composite']
def label(x,y,msg,size,color='#f2f5ff',bold=True):
 cmd.extend(['-font','DejaVu-Sans'+('-Bold' if bold else ''),'-pointsize',str(size),'-fill',color,'-annotate',f'+{x}+{y}',msg])
label(100,185,'TIME MUSEUM    /    CREATURE STUDIES     01',44,'#55e7d0')
label(90,438,'VESPER',242,'#ffb251')
label(100,584,'BESTIARIO',142)
label(104,765,'15 SPECIE',83,'#55e7d0')
label(104,878,'16 REPERTI',83)
label(104,988,'240 FORME',83)
label(104,1230,'THROW    /    ANTEPRIMA 3D',52,'#b2bdda')
for i,p in enumerate(pets):
 label(3770,139+77*i,f'{i+1:02}',40,'#55e7d0')
 label(3872,139+77*i,p['name'],41)
 label(4450,139+77*i,p['species'].upper(),39,'#b2bdda',False)
 label(30,1592+300*i,f'{i+1:02}',45,'#55e7d0')
 label(30,1654+300*i,p['species'].upper(),36)
for j,id in enumerate(items):
 label(395+300*j,1426,id.upper(),32,'#ffb251')
for i in range(16):
 y=1460+i*300
 cmd.extend(['-stroke','#43516e','-strokewidth','2','-draw',f'line 36,{y} 5160,{y}'])
for j in range(17):
 x=360+300*j
 cmd.extend(['-draw',f'line {x},1460 {x},5960'])
subprocess.run(cmd+['-sampling-factor','4:4:4','-quality','94','Bestiario.jpg'],check=True)
