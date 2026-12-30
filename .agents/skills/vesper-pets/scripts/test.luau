local r=require('@lune/roblox')
local fs=require('@lune/fs')
local lu=require('@lune/luau')
local serde=require('@lune/serde')
local cf,V,C=r.CFrame,r.Vector3,r.Color3
local base=require('@lune/process').args[1]..'/src/'
local models=serde.decode('json',fs.readFile('dims.json'))
local cfg=lu.load(fs.readFile(base..'shared/Config.luau'))()
local function noop() end
local dummy=setmetatable({},{__index=function()return noop end})
local e={TweenService={GetValue=function(_,t)return t end},CFrame=cf,Vector3=V,Color3=C,Enum=r.Enum,UserInputService={},Effects=dummy,Lens=dummy,Sound=dummy,Builder=dummy,Overlay=dummy,Meshes={models=models},Config=cfg}
local function load(module,start)
local s=fs.readFile(base..'client/'..module..'.luau')
return lu.load(s:sub((s:find(start,1,true))),{environment=e})()
end
local k=load('StageKit','export type View')
e.Kit=k
local function part()
return {Size=V.one,CFrame=cf.identity,Transparency=0,Color=C.new(1,1,1),Reflectance=0,Material=r.Enum.Material.Plastic}
end
function k.prop(s) return {parts={part()},rests={cf.identity},sizes={V.one},stage=s,shown=false} end
k.lump=k.prop
k.wave=noop
function k.swarm(s,n)
local a={}
for j=1,n do a[j]=k.prop(s) end
return a
end
local B=load('Births','type Prop =')
local count=0
for _,pal in cfg.pals do
for _,ob in cfg.objects do
local key=ob.id..'_'..pal.era
local s={origin=cf.identity,key=key,paint=noop,color=C.new(1,1,1)}
local function actor(name)
 local model={}
 for i,row in models[name] do
 local p=part()
 p.Size=V.new(row[5],row[6],row[7])
 p.CFrame=cf.new(row[2],row[3],row[4])
 model[name..'_'..i]=p
 end
 function model:FindFirstChild(n)return self[n]end
 return B.actor(s,model,name)
end
local function twin()return actor('pal_'..pal.id)end
for n,birth in B.scenes do
local body=twin()
assert(table.find(body.eyes,true))
local len=cfg.show.hatch[n]
local cast={body=body,plain=twin(),twin=twin,scale=1,tall=4,wide=3,relicTall=2,color=s.color,giant=false,length=len,cue=noop,say=noop,relic=actor(key)}
local fn=birth(s,cast)
for j=0,10 do fn(len*j/10) end
for _,p in body.prop.parts do assert(p.Size.X>0 and p.CFrame.Position.Magnitude<1e6) end
count+=1
if n>=5 then
 local t=cfg.show.twist.length
 cast.length=len+t
 local twist=B.twist(s,cast,birth)
 for j=0,20 do twist((len+t)*j/20) end
 count+=1
 end
end
end
end
print(count,'scenes')
