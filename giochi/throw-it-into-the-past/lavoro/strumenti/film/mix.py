import sys,json,os,numpy as np
from PIL import Image
d,ui=sys.argv[1:3]; G=json.load(open(d+'/grade.json'))
for i,g in enumerate(G):
    s=np.asarray(Image.open(f'{d}/s{i:04d}.jpg').convert('RGB')).astype(np.float32)/255
    _,sat,con,bri,r,gg,b=g
    s=s*np.array([r,gg,b],np.float32); l=(s*[.299,.587,.114]).sum(2,keepdims=True); s=l+(s-l)*(1+sat); s=(s-.5)*(1+con)+.5+bri; s=np.clip(s,0,1)
    if os.path.exists(f'{ui}/w{i:04d}.png'): k=i
    B=np.asarray(Image.open(f'{ui}/b{k:04d}.png').convert('RGB')).astype(np.float32)/255; W=np.asarray(Image.open(f'{ui}/w{k:04d}.png').convert('RGB')).astype(np.float32)/255
    Image.fromarray((np.clip(B+s*np.clip(W-B,0,1),0,1)*255).astype(np.uint8)).save(f'{d}/f{i:04d}.jpg',quality=93)
