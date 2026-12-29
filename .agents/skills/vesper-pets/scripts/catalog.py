import re,json,sys,pathlib
s=pathlib.Path(sys.argv[1]+'/src/shared/Config.luau').read_text()
def block(k):return s.split('Config.'+k+' = {')[1].split('\n}')[0]
pals=[dict(re.findall(r'(\w+) = "([^"]+)"',p)) for p in re.findall(r'\{\s+id = .*?\n\s*}',block('pals'),re.S)]
objects=re.findall(r'id = "(\w+)"',block('objects'))
assert len(pals)==15 and len(objects)==16
json.dump([pals,objects],open('catalog.json','w'))
