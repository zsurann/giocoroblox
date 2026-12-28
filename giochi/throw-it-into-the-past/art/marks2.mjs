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
export const icons2={
 icon_shop:icon(g=>{
  // Golden Shopping Cart 1st: cestino dorato, manico e ruote.
  plate(g,GOLD,[[-.9,.5],[.9,.5],[.7,-.45],[-.7,-.45]],.18,.1)
  plate(g,Y,[[-.85,.35],[.85,.35],[.68,-.3],[-.68,-.3]],.24,.1)
  block(g,GOLD,-.95,.55,.1,.2,.14,.2)
  add(g,cyl(.09,.09,1.1,8),GOLD,-.5,.7,.1,0,0,PI/2)
  for(const i of sides)disk(g,NIGHT,i*.5,-.62,.1,.22,.12,14)
  dot(g,Y,0,-.1,.3,.12)
 },.12,-.3),
 icon_menu:icon(g=>{
  // Menu: tre barre blu con punto dorato.
  for(let i=0;i<3;i++){
    slab(g,B,0,.6-i*.6,-.05,1.9,.32,.3,.08)
    slab(g,C,0,.6-i*.6,.1,1.5,.22,.12,.05)
    dot(g,Y,.85,.6-i*.6,.18,.09)
  }
 },.12,-.3),
 icon_pets:icon(g=>{
  // Pets: volto sorridente con orecchie e stella.
  for(const i of sides)add(g,extrude(shape([[0,0],[.28,.5],[.5,0]]),.12,.03),C,i*.55,.5,.1)
  oval(g,P,0,0,0,.95,.9,.85,16,10)
  for(const i of sides){
    oval(g,NIGHT,i*.35,.1,.8,.14,.2,.1)
    dot(g,W,i*.35-.04,.17,.89,.055)
    oval(g,R,i*.58,-.15,.77,.13,.07,.07)
  }
  plate(g,NIGHT,[[-.3,-.25],[0,-.4],[.3,-.25],[.2,-.55],[0,-.6],[-.2,-.55]],.82,.08)
  badge(g,Y,0,-.85,.25,.18,.2)
 },.1,-.3),
 icon_season:icon(g=>{
  // Golden Calendar 1st: calendario dorato con date colorate.
  slab(g,GOLD,0,-.15,0,1.8,1.5,.4,.1)
  slab(g,W,0,-.2,.2,1.6,1.1,.15,.05)
  slab(g,R,0,.72,0,1.8,.3,.42,.08)
  for(const i of sides)add(g,cyl(.09,.09,.4,10),NIGHT,i*.5,.85,.15)
  for(let r=0;r<3;r++)for(let c=0;c<4;c++)dot(g,r%2?C:B,-.55+c*.37,-.05-r*.28,.3,.07)
  badge(g,Y,.55,.5,.32,.13,.3)
 },.12,-.3),
 icon_train:icon(g=>{
  // Train: fronte con caldaia, cabina e ruote.
  spin(g,R,[[0,-.85],[.55,-.85],[.6,-.3],[.45,.35],[.2,.75],[0,.75]],18)
  spin(g,GOLD,[[0,.75],[.62,.75],[.62,1.05],[0,1.05]],14)
  add(g,cyl(.12,.16,.35,10),NIGHT,0,1.15,0)
  for(const i of sides){
    disk(g,NIGHT,i*.55,-.85,.3,.26,.14,14)
    disk(g,GOLD,i*.55,-.85,.4,.13,.1,12)
  }
  disk(g,W,0,.1,.62,.3,.1,16)
  flash(g,Y,-.4,.45,.35,.1)
  dot(g,W,.4,.45,.35,.08)
 },.12,-.3),
 icon_bag:icon(g=>{
  // Golden Backpack 1st: pannello frontale, flap, tasca e cinghie.
  slab(g,Y,0,0,0,1.5,1.7,.7,.12)
  slab(g,O,0,0,-.42,1.3,1.5,.25,.1)
  slab(g,GOLD,0,.58,.42,1.3,.45,.16,.08)
  slab(g,O,0,-.32,.44,.95,.85,.18,.08)
  for(const i of sides)add(g,cyl(.07,.07,1.3,8),B,i*.45,-.1,.5)
  badge(g,W,0,-.32,.56,.14,.2)
 },.12,-.3),
 icon_settings:icon(g=>{
  // Settings 1 1st: ingranaggio dorato.
  const p=seq(32,i=>{const a=i*PI/16, r=i%2?1.05:.8; return [cos(a)*r, sin(a)*r]})
  add(g,extrude(shape(p),.3,.05),GOLD,0,0,.1)
  disk(g,NIGHT,0,0,.28,.55,.16,20)
  disk(g,Y,0,0,.36,.3,.1,16)
  for(const i of sides)dot(g,W,i*.55,.55,.28,.09)
 },.12,-.3),
 icon_lock:icon(g=>{
  // Lock 1st: lucchetto dorato con serratura.
  arc(g,GOLD,[[-.55,0,0],[-.55,.5,0],[0,.85,0],[.55,.5,0],[.55,0,0]],.16,16,8)
  slab(g,GOLD,0,-.45,0,1.8,1.2,.6,.12)
  slab(g,Y,0,-.45,.35,1.6,1,.12,.08)
  dot(g,NIGHT,0,-.35,.44,.14)
  block(g,NIGHT,0,-.6,.44,.16,.3,.08)
  flash(g,W,-.6,-.3,.42,.1)
 },.12,-.3),
 icon_check:icon(g=>{
  // Checkmark Button 1st: cerchio verde con spunta.
  disk(g,G,0,0,-.05,1,.25,26)
  disk(g,T,0,0,.08,1,.18,26)
  plate(g,W,[[-.62,-.02],[-.3,-.38],[-.05,-.62],[.65,.55],[.42,.72],[-.08,-.22],[-.35,.12]],.2,.12)
  dot(g,Y,-.7,.6,.2,.09)
 },.12,-.3),
 icon_fire:icon(g=>{
  // Fire 1st: tre lingue di fiamma.
  spin(g,R,[[0,-1],[.55,-1],[.7,-.4],[.45,.3],[.15,.9],[0,1.25]],12)
  spin(g,O,[[0,-1],[.4,-1],[.5,-.35],[.3,.35],[0,.85]],12)
  spin(g,Y,[[0,-1],[.25,-1],[.32,-.3],[.12,.3],[0,.7]],12)
  flash(g,W,-.3,.4,.15,.1)
 },.12,-.3),
 icon_rocket:icon(g=>{
  // Rocket 1st: razzo con pinne, oblò e fiamma.
  spin(g,W,[[0,-.7],[.45,-.7],[.5,.3],[.3,.8],[0,1.05]],16)
  spin(g,R,[[0,.8],[.45,.8],[.3,1.05],[0,1.25]],12)
  for(const i of sides)plate(g,R,[[.2,.2],[.6,-.1],[.6,-.7],[.2,-.5]],i*.28,.14)
  disk(g,C,0,.25,.52,.24,.08,16)
  dot(g,W,-.1,.35,.58,.07)
  spin(g,O,[[0,-1.3],[.3,-.9],[0,-.7]],10)
 },.12,-.3),
 icon_gem:icon(g=>{
  // Blue Diamond 1st: diamante blu lucido.
  add(g,octa(1),C,0,0,0,.85,1.2,.85)
  add(g,octa(1),gem('7DFAFF'),0,0,.25,.6,.8,.6)
  flash(g,W,-.4,.35,.45,.13)
 },.12,-.3),
 icon_star:icon(g=>{
  // Golden Star 1st: stella dorata con scintille.
  add(g,star(.9,.35,5,.5),GOLD,0,0,0)
  add(g,star(.55,.12,5,.5),Y,0,0,.2)
  for(const [x,y] of [[-.8,.6],[.8,.55],[-.75,-.55],[.8,-.5]])flash(g,W,x,y,.15,.12)
 },.1,-.3),
 icon_crown:icon(g=>{
  // Crown 1st: corona dorata con punte e gemme.
  slab(g,GOLD,0,-.55,0,1.8,.5,.7,.1)
  for(const [x,h] of [[-.7,1.1],[0,1.35],[.7,1.1]])add(g,extrude(shape([[-.22,0],[.22,0],[0,h]]),.3,.04),Y,x,-.3,.1)
  for(const i of sides)add(g,octa(.18),C,i*.7,.55,.35)
  add(g,octa(.2),R,0,.8,.35)
  dot(g,W,-.3,-.55,.38,.07)
  dot(g,W,.3,-.55,.38,.07)
 },.12,-.3),
 icon_power:icon(g=>{
  // Power: fulmine in cerchio con raggi.
  disk(g,GOLD,0,0,-.05,1,.2,24)
  disk(g,O,0,0,.06,1,.16,24)
  add(g,extrude(shape([[-.15,1.05],[.55,1.05],[.1,.25],[.6,.25],[.45,-1.05],[-.35,-1.05],[.05,-.15],[-.45,-.15]]),.3,.05),Y,0,0,.15)
  flash(g,W,-.65,.6,.25,.1)
 },.12,-.3),
 icon_bolt:icon(g=>{
  // Bolt 1st: fulmine giallo con contorno arancio.
  add(g,extrude(shape([[-.25,1.15],[.65,1.15],[.05,.3],[.7,.3],[.5,-1.15],[-.4,-1.15],[.1,-.2],[-.5,-.2]]),.3,.05),O,0,0,-.05)
  add(g,extrude(shape([[-.15,1.05],[.55,1.05],[.05,.3],[.6,.3],[.4,-1.05],[-.3,-1.05],[.1,-.2],[-.4,-.2]]),.32,.05),Y,0,0,.08)
  dot(g,W,-.2,.7,.25,.08)
 },.12,-.3),
 icon_infinity:icon(g=>{
  // Infinity: nastro dorato a infinito.
  const path=seq(40,i=>{const a=i*PI/20; return [1.2*sin(a), .6*sin(2*a), .25*cos(a)]})
  add(g,tube(path,.22,80,10,true),GOLD)
  flash(g,Y,-1.1,0,.25,.12)
 },.1,-.3),
 icon_paradox:icon(g=>{
  // Paradox: infinito viola con anello dorato.
  const path=seq(40,i=>{const a=i*PI/20; return [1.2*sin(a), .6*sin(2*a), .25*cos(a)]})
  add(g,tube(path,.22,80,10,true),P)
  add(g,torus(.45,.08,20,7),GOLD,0,0,.3)
  dot(g,C,0,0,.42,.12)
 },.1,-.3),
 icon_potion_cash:icon(g=>{
  // Blue Potion with coin: fiasco blu con moneta.
  spin(g,B,[[0,-1],[.6,-1],[.8,-.5],[.7,.1],[.35,.5],[.35,.8],[0,.8]],16)
  add(g,cyl(.14,.14,.3,10),A,0,.95,0)
  disk(g,GOLD,0,-.35,.82,.42,.12,16)
  dot(g,W,-.2,-.3,.9,.08)
 },.12,-.3),
 icon_potion_luck:icon(g=>{
  // Green Potion with clover: fiasco verde con quadrifoglio.
  spin(g,G,[[0,-1],[.6,-1],[.8,-.5],[.7,.1],[.35,.5],[.35,.8],[0,.8]],16)
  add(g,cyl(.14,.14,.3,10),A,0,.95,0)
  for(let i=0;i<4;i++){const a=i*PI/2+PI/4; dot(g,T,cos(a)*.3,-.35+sin(a)*.3,.82,.13)}
  dot(g,Y,0,-.35,.88,.12)
 },.12,-.3),
 icon_world_luck:icon(g=>{
  // Planet 1st: globo con anello e quadrifoglio.
  oval(g,B,0,0,0,1,1,1,18,12)
  for(const i of sides)oval(g,G,i*.55,.25,.85,.3,.4,.25,10,7)
  dot(g,GOLD,0,-.4,.9,.12)
  add(g,torus(1.2,.07,24,6),GOLD,0,0,0,-.6,0,0)
  flash(g,W,-.7,.7,.2,.1)
 },.1,-.3),
 icon_trail:icon(g=>{
  // Blue Trail 1st: scia di scintille blu.
  for(const [x,y,s] of [[-1,-.7,.35],[-.5,-.3,.5],[0,.1,.65],[.5,.5,.5],[1,.85,.35]])
    flash(g,s>.5?C:B,x,y,.1,s*.45)
  add(g,horn([[-1,-.7,0],[-.3,-.2,.05],[.4,.4,.08],[1,.85,.1]],u=>.08*(1-u*.6),10,6),C)
  dot(g,Y,.85,.95,.15,.09)
 },.12,-.3),
 icon_cash_1:icon(g=>{
  // Golden Cash: tre banconote verdi.
  for(let i=0;i<3;i++){const n=node(g,0,0,i*.16,0,0,(i-1)*.07); slab(n,G,0,0,0,1.9,1.1,.18,.08); slab(n,T,0,0,.1,1.6,.8,.1,.05)}
  disk(g,Y,0,0,.32,.4,.1,18)
  dot(g,GOLD,0,0,.4,.18)
 },.12,-.3),
 icon_cash_2:icon(g=>{
  // Golden Coin 1st: moneta grande e piccola.
  disk(g,GOLD,0,0,-.05,1,.25,24)
  disk(g,Y,0,0,.08,1,.18,24)
  disk(g,GOLD,0,0,.17,.7,.12,20)
  add(g,cyl(.55,.55,.2,18),GOLD,.55,-.55,.3,0,0,0)
  add(g,cyl(.45,.45,.24,18),Y,.55,-.55,.3,0,0,0)
  dot(g,W,-.35,.3,.24,.09)
 },.12,-.3),
 icon_cash_3:icon(g=>{
  // Chest 1st: forziere dorato.
  slab(g,O,0,-.4,0,1.9,1,.9,.1)
  slab(g,GOLD,0,-.4,0,1.9,.25,.92,.08)
  add(g,extrude(shape([[-.95,0],[.95,0],[.75,.55],[-.75,.55]]),.7,.05),O,0,.45,0)
  for(const i of sides)slab(g,GOLD,i*.6,-.4,0,.25,1.55,.94,.06)
  block(g,GOLD,0,-.4,.5,.35,.45,.1)
  dot(g,NIGHT,0,-.4,.56,.08)
 },.12,-.3),
 icon_medal_1:icon(g=>{
  // Golden Medal 1st: medaglia circolare dorata.
  for(const i of sides)slab(g,R,i*.35,.6,0,.35,.9,.15,.05)
  add(g,extrude(shape(seq(32,i=>[cos(i*PI/16), sin(i*PI/16)])),.25,.05),GOLD,0,-.35,.1)
  badge(g,Y,0,-.35,.25,.35,.2)
 },.12,-.3),
 icon_medal_2:icon(g=>{
  // Silver Medal 1st: medaglia esagonale argentata.
  for(const i of sides)slab(g,B,i*.35,.6,0,.35,.9,.15,.05)
  add(g,extrude(shape(seq(6,i=>[cos(i*PI/3), sin(i*PI/3)])),.25,.05),SILVER,0,-.35,.1)
  badge(g,C,0,-.35,.25,.3,.2)
 },.12,-.3),
 icon_medal_3:icon(g=>{
  // Bronze Medal 1st: medaglia a stella bronzea.
  for(const i of sides)slab(g,P,i*.35,.6,0,.35,.9,.15,.05)
  add(g,star(.85,.25,5,.5),metal('FF8939'),0,-.35,.1)
  dot(g,W,0,-.35,.25,.15)
 },.12,-.3),
 icon_comet:icon(g=>{
  // Comet: testa blu e coda conica a strisce.
  oval(g,B,.55,-.45,0,.75,.75,.7,14,10)
  oval(g,C,.55,-.45,.2,.55,.55,.5,12,8)
  dot(g,W,.4,-.4,.42,.12)
  add(g,horn([[.3,-.3,0],[-.2,.1,.05],[-.85,.6,.08]],u=>.24*(1-u*.75),10,7),C)
  flash(g,W,-.45,.25,.12,.12)
  flash(g,Y,-.75,.5,.12,.1)
 },.12,-.3),
 icon_statue:icon(g=>{
  // Statue: busto su piedistallo.
  slab(g,paint('9CB8EF'),0,-.8,0,1.4,.5,1,.1)
  add(g,lathe([[0,-.55],[.6,-.55],[.75,-.3],[.5,-.05],[0,-.05]],14),paint('9CB8EF'),0,-.25,0)
  oval(g,paint('9CB8EF'),0,.55,0,.5,.55,.45,12,9)
  for(const i of sides){
    oval(g,NIGHT,i*.18,.6,.42,.07,.1,.06)
    oval(g,R,i*.3,.45,.4,.08,.05,.05)
  }
  add(g,cyl(.12,.12,.4,10),GOLD,0,1.15,0)
 },.12,-.3),
 icon_clock:icon(g=>{
  // Golden Clock 1st: orologio dorato.
  clock(g,0,0,0,1)
  add(g,torus(1.05,.09,24,6),GOLD,0,0,0)
 },.12,-.3),
 icon_vase:icon(g=>{
  // Vase: vaso blu con bordo e maniglie dorate.
  spin(g,B,[[0,-1],[.55,-1],[.7,-.5],[.6,.2],[.3,.7],[.3,.95],[0,.95]],18)
  add(g,torus(.32,.08,16,6),GOLD,0,.95,0,H)
  for(const i of sides)add(g,torus(.35,.07,14,6,PI),GOLD,i*.55,.1,0,0,0,0)
  dot(g,W,-.3,-.4,.35,.08)
 },.12,-.3),
 icon_train_car:icon(g=>{
  // Train car: fianco con finestrini e ruote.
  slab(g,R,0,.1,0,2.2,1,.8,.1)
  slab(g,B,0,.65,0,2.2,.3,.84,.08)
  for(let i=0;i<3;i++)slab(g,C,-.7+i*.7,.15,.42,.4,.5,.1,.05)
  for(const i of sides)disk(g,NIGHT,i*.75,-.6,.3,.28,.14,14)
  block(g,GOLD,0,-.6,.42,1.4,.1,.12)
 },.12,-.3),
 icon_stop:icon(g=>{
  // Stop: ottagono rosso con barra bianca.
  add(g,extrude(shape(seq(8,i=>{const a=i*PI/4+PI/8; return [cos(a)*1.05, sin(a)*1.05]})),.3,.05),R,0,0,.05)
  slab(g,W,0,0,.22,1.2,.3,.12,.05)
  block(g,GOLD,0,-.85,0,.2,.35,.2)
 },.12,-.3),
 icon_sprout:icon(g=>{
  // Sprout: vaso con foglia e fusto.
  add(g,lathe([[0,-1],[.7,-1],[.8,-.7],[.6,-.3],[0,-.3]],14),B,0,0,0)
  slab(g,GOLD,0,-.3,0,1.5,.2,.9,.08)
  add(g,extrude(shape([[0,0],[.4,.4],[.55,.9],[0,1.15],[-.55,.9],[-.4,.4]]),.18,.05),G,0,-.2,.1)
  add(g,cyl(.06,.09,.7,8),T,0,-.6,0)
  dot(g,Y,0,.3,.2,.09)
 },.12,-.3),
 icon_target:icon(g=>{
  // Golden Target 1st: bersaglio con freccia.
  disk(g,NIGHT,0,0,-.1,1,.3,26)
  disk(g,GOLD,0,0,.02,1,.16,26)
  disk(g,R,0,0,.1,.75,.12,24)
  disk(g,W,0,0,.16,.5,.1,22)
  disk(g,R,0,0,.2,.28,.1,18)
  const a=node(g,.45,.45,.35,-.6,.6)
  add(a,cyl(.06,.06,.9,8),B,0,0,.4,H)
  plate(a,W,[[-.25,0],[.25,0],[0,.35]],.1,.1)
 },.12,-.3),
 icon_vip:icon(g=>{
  // VIP 1st: corona e diamante.
  slab(g,GOLD,0,.35,0,1.6,.45,.6,.1)
  for(const [x,h] of [[-.6,.8],[0,1.05],[.6,.8]])add(g,extrude(shape([[-.2,0],[.2,0],[0,h]]),.28,.04),Y,x,.55,.05)
  add(g,octa(.45),C,0,-.7,.1,.9,1.1,.9)
  dot(g,W,-.15,-.7,.3,.08)
 },.12,-.3)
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

