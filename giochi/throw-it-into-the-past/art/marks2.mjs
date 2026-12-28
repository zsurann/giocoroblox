// Smalti del museo. Ingombri nello spazio del pulsante, dopo la posa.
import {TessellateModifier} from 'three/addons/modifiers/TessellateModifier.js'
import {Box3,Vector3,SphereGeometry,BufferGeometry,Float32BufferAttribute,ShapeUtils,Vector2} from 'three'
import {PI,cos,sin,node,add,around,box,cyl,torus,lathe,horn,octa,shape,extrude,star,paint,gem,GOLD,NIGHT,SILVER,tube,flat,metal} from './kit.mjs'

const H=PI/2, sides=[-1,1], W=paint('FFFAE6'), Y=paint('FFDC36'), O=paint('FF7816'),
  R=paint('FF2657'), P=paint('8C39FF'), B=paint('2755F6'), C=gem('22DCFF'),
  G=paint('48F554'), T=paint('00A96A'), D=paint('BF1148'), A=paint('A34A24')
const seq=(n,fn)=>Array.from({length:n},(_,i)=>fn(i))
const oval=(g,c,x,y,z,w,h=w,d=w,s=10,k=6,a=0)=>add(g,new SphereGeometry(1,s,k),c,x,y,z,0,0,a,w,h,d)
const disk=(g,c,x,y,z,r,d,s=20)=>add(g,cyl(r,r,d,s),c,x,y,z,H)
const block=(g,c,x,y,z,w,h,d,a=0)=>add(g,box(w,h,d),c,x,y,z,0,0,a)
const plate=(g,c,p,z,d,b=.025)=>add(g,extrude(shape(p),d,b),c,0,0,z)
const dot=(g,c,x,y,z,r)=>oval(g,c,x,y,z,r,r,r*.7,7,4)
const flash=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,.78,1.32,.57)
const badge=(g,c,x,y,z,r,a=0)=>add(g,star(r,.065,5,.54),c,x,y,z,0,0,a)
function slab(g,c,x,y,z,w,h,d,r=.1,b=.035){
  const p=seq(12,i=>{
    const a=Math.floor(i/3)*H, t=a+i%3*H/2
    return [Math.sign(cos(a+H/2))*(w/2-r)+(r-b)*cos(t),Math.sign(sin(a+H/2))*(h/2-r)+(r-b)*sin(t)]
  })
  return add(g,extrude(shape(p),d-2*b,b),c,x,y,z)
}
// Contorni sovrapposti, con normali continue fra i raccordi.
function shell(g,c,layers){
  const n=layers[0].length, end=(layers.length-1)*n, idx=[]
  for(let i=0;i<end;i++){
    const j=i%n===n-1?i+1-n:i+1
    idx.push(i,j,i+n,j,j+n,i+n)
  }
  for(const [a,b,d] of ShapeUtils.triangulateShape(layers[0].map(([x,y])=>new Vector2(x,y)),[]))
    idx.push(a,d,b,a+end,b+end,d+end)
  const m=new BufferGeometry()
  m.setAttribute('position',new Float32BufferAttribute(layers.flat(2),3))
  m.setIndex(idx); m.computeVertexNormals()
  return add(g,m,c)
}
function puff(g,c,p,levels){
  if(!ShapeUtils.isClockWise(p.map(([x,y])=>new Vector2(x,y))))
    return shell(g,c,levels.map(([s,z])=>p.map(([x,y])=>[x*s,y*s,z])))
  return puff(g,c,[...p].reverse(),levels)
}
function clock(g,x,y,z,r,trim=GOLD){
  const n=node(g,x,y,z,0,0,0,r)
  disk(n,NIGHT,0,0,-.132,1.04,.292,24)
  disk(n,trim,0,0,.04,1,.24,24)
  disk(n,W,0,0,.14,.8,.18,24)
  around(12,(a,i)=>block(n,i%3?trim:NIGHT,-sin(a)*.68,cos(a)*.68,.26,.075,i%3?.105:.18,.08,a))
  for(const [a,l] of [[.48,.61],[-1.06,.46]])
    block(n,NIGHT,-sin(a)*l/2,cos(a)*l/2,a>0?.29:.37,.145,l,.16,a)
  dot(n,trim,0,0,.453,.165)
}
function sand(g,c,x,y,z,s){
  const n=node(g,x,y,z,0,0,0,s)
  plate(n,c,[[-.55,.66],[.55,.66],[.5,.45],[.065,0],[.5,-.45],[.55,-.66],[-.55,-.66],[-.5,-.45],[-.065,0],[-.5,.45]],0,.1,.035)
  for(const i of sides)block(n,c,0,i*.75,.035,1.36,.18,.16)
}

// Come in marks, la cornice viene applicata alla posa finita.
function icon(draw,rx=.13,ry=-.27,rz=0){
  return ['',g=>{
    const fit=node(g), n=node(fit,0,0,0,rx,ry,rz)
    draw(n)
    const b=new Box3().setFromObject(n,true)
    const size=b.getSize(new Vector3())
    fit.scale.setScalar(1.96/Math.max(size.x,size.y,size.z))
    n.position.copy(b.getCenter(new Vector3())).negate()
  }]
}
const spin=(g,c,p,s=18)=>add(g,lathe(p,s),c)
const band=(g,c,y,r,h,s=16)=>add(g,cyl(r,r,h,s),c,0,y)
const arc=(g,c,p,r,s=9,k=7)=>add(g,tube(p,r,s,k),c)
const shine=(g,p,r=.05)=>add(g,horn(p,u=>r*sin(PI*u)**.55,8,6),W)
function enamel(g,p,base,top,d=.3){
  puff(g,base,p,[[.87,-d],[1,-d*.61],[1,.05]])
  puff(g,top,p,[[.99,0],[.985,d*.56],[.9,d*.89],[.74,d]])
}
function nova(g,x,y,z,r,a=0){
  const n=node(g,x,y,z,0,0,a,r)
  const p=seq(20,i=>{
    const t=H+Math.floor(i/2)*PI/5+(i%2?.057:-.057),k=i%4<2?1:.55
    return [cos(t)*k,sin(t)*k]
  })
  enamel(n,p,O,Y,.36)
  flash(n,W,-.26,.14,.365,.16)
  dot(n,W,-.105,.31,.36,.064)
  badge(n,GOLD,0,0,-.36,.48)
}
function coin(g,x,y,z,r){
  const n=node(g,x,y,z,0,0,0,r)
  disk(n,O,0,0,-.065,1,.25)
  disk(n,Y,0,0,.055,.98,.19)
  disk(n,GOLD,0,0,.14,.8,.12)
  sand(n,Y,0,0,.24,.69)
  for(const i of sides)flash(n,W,i*.66,0,.202,.124)
}
function bow(g){
  for(const i of sides)
    add(g,torus(.29,.104,14,6),Y,i*.38,.15,i*.031,0,0,i*.51,1.32,.82,1.42)
  oval(g,GOLD,0,.09,.05,.25,.22,.206)
  flash(g,W,0,.11,.25,.134)
}

function crown(g){
  // Fascia curva, punte e castoni sullo stesso raggio.
  const pts=seq(60,i=>{
    const t=i*PI/30, h=i%10
    return [sin(t),cos(t),.112+.669*(1-Math.min(h,10-h)/5)**2]
  })
  const layers=[[.722,-.61],[.844,-.61],[.881,-.523],[.956,0],[.907,.042],[.801,0],[.722,-.61]]
  const v=[],idx=[]
  for(const [j,[r,y]] of layers.entries())pts.forEach(([x,z,h],i)=>{
    const k=j*60+i,l=j*60+(i+1)%60
    v.push(x*r,j>=3&&j<=5?h+y:y,z*r)
    if(j)idx.push(k-60,l-60,k,k,l-60,l)
  })
  const m=new BufferGeometry()
  m.setAttribute('position',new Float32BufferAttribute(v,3))
  m.setIndex(idx);m.computeVertexNormals()
  add(g,m,Y)
  band(g,R,-.427,.908,.242,24)
  for(const y of [-.584,-.284])band(g,GOLD,y,.944,.106,24)
  around(6,a=>{
    const n=node(g,0,0,0,0,a)
    oval(n,GOLD,0,.769,.886,.147,.147,.147,9,5)
    flash(n,GOLD,0,.057,.939,.266)
    flash(n,C,0,.071,1.009,.195)
    flash(n,W,-.047,.145,1.096,.052)
  })
}
function diamond(g,royal=false){
  const colors=royal?[P,C,R,W]:[C,gem('7DFAFF'),B,gem('1986FF')]
  const parts=colors.map(()=>[])
  const tri=(c,...p)=>parts[c].push(...p.flat())
  const ring=(r,y,t)=>seq(10,i=>[sin(i*PI/5+t)*r,y,cos(i*PI/5+t)*r])
  const a=ring(1.102,.206,PI/10),b=ring(.658,.671,0),d=ring(1.089,.112,PI/10)
  for(let i=0;i<10;i++){
    const j=(i+1)%10
    tri(i%2?1:0,b[i],a[i],b[j])
    tri(i%2?0:3,a[i],a[j],b[j])
    tri(1,b[i],b[j],[0,.692,0])
    tri(2,d[i],d[j],a[i])
    tri(2,a[i],d[j],a[j])
    tri(i%2?0:3,d[i],[0,-.96,0],d[j])
  }
  parts.forEach((p,i)=>{
    const m=new BufferGeometry()
    m.setAttribute('position',new Float32BufferAttribute(p,3))
    m.computeVertexNormals()
    add(g,m,colors[i])
  })
  flash(g,W,-.483,.397,.72,.227)
  dot(g,W,-.271,.507,.714,.069)
}
function clover(g){
  arc(g,T,[[0,0,0],[.047,-.51,0],[.361,-.897,0]],.079,6)
  around(4,a=>{
    const n=node(g,0,0,0,0,0,a+PI/4)
    enamel(n,[[-.035,.075],[-.362,.434],[-.402,.628],[-.328,.775],[-.153,.801],[0,.684],[.153,.801],[.328,.775],[.402,.628],[.362,.434],[.035,.075]],T,G,.154)
    plate(n,W,[[0,.119],[-.045,.317],[0,.524],[.045,.317]],.153,.064,0)
  })
  dot(g,Y,0,0,.164,.171)
}
function potion(g,cash){
  const c=cash?G:P,trim=T
  spin(g,c,[[0,-1],[.507,-1],[.753,-.804],[.911,-.44],[.887,-.079],[.71,.229],[.352,.465],[.352,.741],[0,.741]],20)
  band(g,trim,.541,.396,.134)
  spin(g,GOLD,[[0,.591],[.464,.591],[.512,.683],[.492,.848],[.443,.889],[0,.889]],16)
  add(g,cyl(.366,.319,.316,12),cash?O:GOLD,0,.973)
  band(g,Y,1.098,.372,.077,12)
  shine(g,[[-.701,-.169,.541],[-.585,.058,.556],[-.387,.195,.612]],.073)
  dot(g,W,-.747,-.348,.516,.069)
  disk(g,trim,0,-.347,.831,.599,.201)
  if(cash)coin(g,0,-.347,.942,.529)
  else clover(node(g,0,-.289,.963,0,0,.018,.668))
  for(const i of sides)flash(g,Y,i*.687,-.679,.446,.124)
}
function medal(g,k){
  const bronze=metal('FF8939'),rim=[GOLD,SILVER,bronze][k-1],ribbon=[R,B,P][k-1]
  for(const i of sides){
    const n=node(g,i*.337,.855,-.015+i*.021,0,0,-i*.43)
    slab(n,ribbon,0,0,0,.486,1.023,.138,.067)
    block(n,W,0,.006,.064,.12,.986,.079)
  }
  slab(g,rim,0,.546,.061,.732,.221,.396,.093)
  const n=node(g,0,-.317,.164)
  const p=k===1?seq(32,i=>[cos(i*PI/16),sin(i*PI/16)]):
    k===2?seq(6,i=>[cos(i*PI/3),sin(i*PI/3)]):
    [[-.899,.797],[.899,.797],[.836,-.218],[.651,-.593],[0,-1.052],[-.651,-.593],[-.836,-.218]]
  plate(n,rim,p,0,.243,.076)
  plate(node(n,0,0,0,0,0,0,.838),NIGHT,p,.201,.103,.042)
  if(k===1){
    badge(n,Y,0,0,.304,.619)
    flash(n,W,-.138,.137,.406,.105)
    around(10,a=>dot(n,Y,.932*sin(a),.932*cos(a),.193,.059))
  }else if(k===2){
    for(const i of sides)badge(n,SILVER,i*.339,0,.336,.287,i*-.126)
    for(const i of sides)flash(n,C,0,i*.462,.281,.131)
  }else{
    for(const i of sides)badge(n,bronze,i*.337,.242,.341,.269,i*-.145)
    badge(n,bronze,0,-.306,.34,.318)
  }
  badge(n,ribbon,0,0,-.211,.426)
}

