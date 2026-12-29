import json,glob
out={}
for path in glob.glob('cache/*.json'):
 for name,parts in json.load(open(path)).items():
  out[name]=[]
  for tint,m,v,f in parts:
   lo=[min(v[i::3]) for i in range(3)];hi=[max(v[i::3]) for i in range(3)]
   out[name].append([tint]+[(a+b)/2 for a,b in zip(lo,hi)]+[max(.05,b-a) for a,b in zip(lo,hi)])
assert len(out)==255
json.dump(out,open('dims.json','w'))
