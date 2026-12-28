// Smalti del museo. Ingombri nello spazio del pulsante, dopo la posa.
import {Box3,Vector3,SphereGeometry,BufferGeometry,Float32BufferAttribute,ShapeUtils,Vector2} from 'three'
import {PI,cos,sin,node,add,around,box,cyl,torus,lathe,horn,octa,shape,extrude,star,paint,gem,GOLD,NIGHT,LIGHT} from './kit.mjs'

const H=PI/2, sides=[-1,1], W=paint('FFFAE6'), Y=paint('FFDC36'), O=paint('FF7816'),
  R=paint('FF2657'), P=paint('8C39FF'), B=paint('2755F6'), C=gem('22DCFF'),
  G=paint('48F554'), T=paint('00A96A'), D=paint('BF1148'), A=paint('A34A24')
const frames={
  book:[-0.72,-1.00,-0.60,0.80,0.99,0.68],
  trade:[-0.94,-0.88,-0.57,0.94,0.88,0.57],
  codes:[-0.99,-0.74,-0.44,0.99,0.74,0.44],
  missions:[-0.91,-0.97,-0.73,0.91,0.97,0.79],
  top:[-0.87,-0.93,-0.71,0.87,0.92,0.78],
  rebirth:[-0.91,-0.97,-0.48,0.91,0.97,0.48],
  golden:[-0.94,-0.98,-0.40,0.87,0.84,0.42],
  reach:[-0.93,-0.84,-0.55,0.88,0.83,0.60],
  luck:[-0.83,-0.97,-0.43,0.83,0.88,0.40],
  cash:[-0.87,-0.57,-0.67,0.81,0.57,0.75],
  auto:[-0.92,-0.96,-0.54,0.92,0.96,0.54],
  gift:[-0.91,-0.96,-0.95,0.91,0.84,0.95],
  friends:[-0.90,-0.70,-0.89,0.89,0.76,0.91],
  museum:[-0.99,-0.99,-0.87,0.99,0.94,0.79],
  forge:[-0.96,-0.99,-0.58,0.95,0.97,0.64],
  capsule:[-0.83,-0.89,-0.69,0.84,0.90,0.77],
  lift:[-0.99,-0.65,-0.44,0.99,0.64,0.43],
  visitor:[-0.87,-0.99,-0.72,0.99,0.99,0.69],
  heart:[-0.98,-0.95,-0.48,0.97,0.99,0.55],
  companion:[-0.82,-0.82,-0.61,0.91,0.76,0.76],
  style:[-1.00,-0.82,-0.55,0.94,0.85,0.57],
  tree:[-0.83,-0.99,-0.52,0.83,0.96,0.60],
}
// La scatola precisa esclude gli angoli vuoti delle sfere e dei pezzi obliqui.
function icon(key,draw,rx=.16,ry=-.38,rz=0){
  return ['',g=>{
    const fit=node(g), n=node(fit,0,0,0,rx,ry,rz)
    draw(n)
    const b=new Box3().setFromObject(n,true), f=frames[key]
    const lo=new Vector3().fromArray(f), hi=new Vector3().fromArray(f,3)
    fit.position.addVectors(lo,hi).multiplyScalar(.5)
    fit.scale.subVectors(hi,lo).divide(b.getSize(new Vector3()))
    n.position.copy(b.getCenter(new Vector3())).negate()
  }]
}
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
const heart=seq(32,i=>{
  const a=i*PI/16
  return [.09*sin(a)+.91*sin(a)**3,(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)+2)/16]
})
function love(g,c,x,y,z,s){
  puff(node(g,x,y,z,0,0,0,s),c,heart,[[.8,-.2],[1,-.05],[.99,.09],[.89,.2],[.67,.26]])
}
function face(g,wink=false){
  oval(g,Y,0,0,0,1,.98,.96,16,10)
  for(const i of sides){
    const x=i*.355
    if(wink&&i>0) add(g,horn([[.19,.01,.97],[.36,.13,.91],[.52,.04,.82]],()=>.063,4,6),NIGHT)
    else {
      oval(g,NIGHT,x,.075,.88,.146,.224,.102)
      dot(g,W,x-.032,.16,.97,.057)
    }
    oval(g,R,i*.57,-.16,.77,.148,.078,.075,8,4)
  }
  const m=node(g,0,-.22,.91,.28)
  plate(m,NIGHT,[[-.32,0],[0,-.03],[.32,0],[.27,-.15],[.16,-.26],[0,-.3],[-.16,-.26],[-.27,-.15]],0,.085,.03)
  oval(m,R,0,-.21,.065,.164,.08,.045,8,4)
}
export const icons={
 icon_book:icon('book',g=>{
  // Blue Book 1st: copertina blu, pagine bianche, fibbia dorata e targhetta.
  add(g,extrude(shape([[-.82,-1],[.82,-1],[.82,1],[-.82,1]]),.22,.05),B,0,0,-.1)
  add(g,extrude(shape([[-.68,-.9],[.68,-.9],[.68,.9],[-.68,.9]]),.16,.04),W,0,0,.08)
  block(g,GOLD,0,.55,.2,.95,.22,.06)
  block(g,B,0,.55,.24,.55,.12,.07)
  block(g,Y,-.35,.55,.28,.12,.06,.04)
  add(g,extrude(shape([[-.45,-.62],[.45,-.62],[.45,.62],[-.45,.62]]),.1,.03),C,0,-.2,.2)
  dot(g,W,0,-.2,.28,.09)
  badge(g,GOLD,-.55,.88,.22,.16,.3)
 },.14,-.36),
 icon_trade:icon('trade',g=>{
  // Upgrade/Downgrade: due frecce massive incrociate, verde su, arancio giu'.
  const up=shape([[-.95,-.25],[.15,-.25],[.15,-.55],[.95,0],[.15,.55],[.15,.25],[-.95,.25]])
  add(g,extrude(up,.3,.06),G,0,.42,.1)
  add(g,extrude(up,.3,.06),O,0,-.42,-.1,PI,PI,PI)
  dot(g,W,-.55,.42,.26,.09)
  dot(g,W,.55,-.42,-.26,.09)
 },.1,-.3,.14),
 icon_codes:icon('codes',g=>{
  // Codes 1st: biglietto arancio con tagli e stella dorata.
  const s=shape(null,q=>{q.moveTo(-.92,.58);q.lineTo(-.92,.22);q.absarc(-.92,0,.22,PI/2,-PI/2,true);q.lineTo(-.92,-.58);q.lineTo(.92,-.58);q.lineTo(.92,-.22);q.absarc(.92,0,.22,-PI/2,PI/2,true);q.lineTo(.92,.58)})
  add(g,extrude(s,.2,.05,8),O,0,0,0)
  add(g,extrude(shape([[-.66,-.42],[.66,-.42],[.66,.42],[-.66,.42]]),.26,.03),Y,0,0,.1)
  for(const d of [1,-1])add(g,star(.38,.1),W,-.2,0,d*.18)
  for(let i=0;i<4;i++)block(g,R,.3,.34-i*.22,.22,.08,.14,.3)
  block(g,R,.52,.1,.22,.24,.1,.3)
  for(const y of [.55,-.55])for(const x of [-.5,0,.5])dot(g,W,x,y,.14,.05)
 },.12,-.32,.24),
 icon_missions:icon('missions',g=>{
  // Golden Scroll 1st: pergamena con bersaglio centrato e freccia.
  slab(g,W,0,0,0,1.4,1.5,.12,.04,.02)
  for(const y of [.78,-.78]){add(g,cyl(.17,.17,1.5,14),Y,0,y,.06,0,0,PI/2);for(const x of [.8,-.8])dot(g,GOLD,x,y,.06,.1)}
  disk(g,R,0,0,.12,.55,.1,26);disk(g,W,0,0,.15,.39,.1,24);disk(g,R,0,0,.18,.22,.1,18)
  const a=node(g,.02,.02,.22,-.62,.62)
  add(a,cyl(.045,.045,.85,7),A,0,0,.42,PI/2)
  for(const r of [0,PI/2])block(a,C,0,0,.78,.32,.04,.28,0,0,r+.78)
 },.14,-.34),
 icon_top:icon('top',g=>{
  // Golden Trophy 1st: coppa dorata, maniglie, base viola, stella in vetro.
  add(g,lathe([[0,-.92],[.62,-.92],[.62,-.74],[.5,-.68],[0,-.68]],18),P,0,0,0)
  add(g,lathe([[0,-.7],[.42,-.7],[.4,-.56],[.14,-.46],[.11,-.22],[.3,-.1],[.58,.2],[.68,.84],[.74,.92],[.6,.92],[.52,.3],[0,.3]],22),GOLD,0,0,0)
  for(const d of [1,-1])add(g,torus(.32,.085,14,7,PI*1.25),GOLD,d*.62,.42,0,0,0,d>0?-PI*.62:PI*.37)
  add(g,star(.33,.12),W,0,.5,.34,.2)
  block(g,GOLD,0,-.8,0,.5,.14,.06)
 },.14,-.34),
 icon_rebirth:icon('rebirth',g=>{
  // Rebirth 1st: clessidra con sabbia e due frecce circolari.
  sand(g,Y,0,0,.1,1)
  orbit(g,G,R,.92,.2)
 },.1,-.3),
 icon_golden:icon('golden',g=>{
  // Golden Star 1st: stella dorata con scia di scintille.
  add(g,star(.82,.34,5,.52),GOLD,0,0,0)
  add(g,star(.46,.1,5,.52),Y,0,0,.22)
  add(g,star(.46,.1,5,.52),Y,0,0,-.22)
  for(const [x,y] of [[-.85,.55],[.85,.6],[-.8,-.6],[.85,-.55]])flash(g,W,x,y,.15,.13)
  dot(g,LIGHT,.6,.2,.18,.07)
 },.08,-.3),
 icon_reach:icon('reach',g=>{
  // Magnifying Glass 1st: lente con vetro azzurro e manico.
  add(g,torus(.62,.16,18,10),GOLD,0,.1,.1)
  disk(g,C,0,.1,.02,.6,.08,24)
  dot(g,W,-.22,.32,.08,.09)
  add(g,cyl(.14,.18,.9,12),P,-.62,-.62,.1,0,0,PI/4)
  dot(g,W,-.78,-.78,.1,.09)
 },.12,.42),
 icon_luck:icon('luck',g=>{
  // Clover 1st: quadrifoglio verde con stelo e centro dorato.
  around(4,a=>{
    const n=node(g,0,.14,0,0,0,a+PI/4)
    add(n,extrude(shape([[0,0],[.28,.3],[.42,.62],[.28,.82],[0,.66],[-.28,.82],[-.42,.62],[-.28,.3]]),.22,.07,4),G,0,.02,0)
    dot(n,T,0,.4,.16,.07)
  })
  add(g,horn([[0,-.1,0],[.08,-.65,0],[.38,-1.1,0]],u=>.08+u*.03,8,7),T)
  dot(g,Y,0,.14,.18,.14)
 },.1,-.3),
 icon_cash:icon('cash',g=>{
  // Golden Cash 1st: banconota verde con moneta dorata in primo piano.
  slab(g,G,0,0,-.12,1.9,1.1,.12,.08,.03)
  slab(g,T,0,0,-.05,1.66,.86,.1,.06,.025)
  disk(g,Y,0,0,.08,.42,.12,22)
  dot(g,GOLD,0,0,.16,.16)
  add(g,cyl(.52,.52,.18,22),GOLD,.52,-.42,.34,0,0,0)
  add(g,cyl(.42,.42,.22,20),Y,.52,-.42,.34,0,0,0)
  dot(g,W,-.62,.38,.02,.07)
  for(const [x,y] of [[-.78,-.38],[.78,.38]])dot(g,W,x,y,.02,.07)
 },.2,-.3),
 icon_auto:icon('auto',g=>{
  // Auto Open 1st: due frecce circolari e pulsante play dorato.
  orbit(g,C,B,.78,.28)
  add(g,extrude(shape([[-.24,-.34],[.38,0],[-.24,.34]]),.3,.06),Y,0,0,.1)
  dot(g,W,0,0,.24,.1)
 },.12,-.36),
 icon_gift:icon('gift',g=>{
  // Red Gift 1st: pacco rosso, nastro giallo e fiocco.
  slab(g,R,0,-.42,0,1.36,1.0,1.36,.1)
  slab(g,R,0,.2,0,1.56,.36,1.56,.1)
  block(g,Y,0,-.42,0,.32,1.02,1.38)
  block(g,Y,0,-.42,0,1.38,1.02,.32)
  block(g,Y,0,.2,0,.34,.38,1.58)
  block(g,Y,0,.2,0,1.58,.38,.34)
  for(const d of [1,-1])add(g,torus(.25,.115,14,7),Y,d*.29,.56,0,0,d*.3,d*.5,1.15,.85,1)
  dot(g,O,0,.52,.05,.16)
 },.3,-.5),
 icon_friends:icon('friends',g=>{
  // Friend 1st: due facce sorridenti con cuore in alto.
  const a=node(g,-.52,.02,-.1,0,0,0,.78);face(a)
  const b=node(g,.48,-.14,.18,0,0,0,.78);face(b,true)
  love(g,R,0,.86,.1,.4)
 },.1,-.16),
 icon_museum:icon('museum',g=>{
  // Tempio con orologio nel timpano.
  for(const [w,y] of [[1.92,-.84],[1.7,-.68]])slab(g,W,0,y,0,w,.18,1.1-(1.92-w),.04,.02)
  for(let i=0;i<4;i++){const x=-.63+i*.42;add(g,cyl(.12,.14,.84,10),W,x,-.18,.3);for(const y of [-.55,.2])add(g,cyl(.18,.18,.1,10),GOLD,x,y,.3)}
  slab(g,P,0,-.18,-.15,1.4,.84,.5)
  slab(g,GOLD,0,.34,0,1.76,.2,1.0,.04,.02)
  add(g,extrude(shape([[-.92,0],[.92,0],[0,.52]]),.84,.04),W,0,.46,0)
  clock(g,0,.65,.5,.19)
 },.12,-.34)
}

function orbit(g,c1,c2,r,w){
  for(const i of sides){
    const n=node(g,0,0,0,0,0,i>0?0:PI)
    const at=(s,a)=>[s*cos(a),s*sin(a)],e=2.42
    const p=[...seq(12,k=>at(r+w/2,.22+k*.2)),at(r+w*1.18,e-.077),at(r*1.097,e+.546),at(r-w*1.18,e-.045),...seq(12,k=>at(r-w/2,e-k*.2))]
    plate(n,NIGHT,p,-.065,.19,.044)
    plate(n,i>0?c1:c2,p,.073,.147,.037)
    add(n,horn([.42,.73,1.04,1.35].map(a=>[...at(r+.028,a),.185]),u=>.038*sin(PI*u),7,5),W)
  }
}

export const signs={
 icon_forge:icon('forge',g=>{
  // Hammer 1st: testa arancio, faccia blu, manico inclinato, scintille.
  const h=node(g,-.15,.55,.1,0,0,-.5)
  slab(h,O,0,0,0,1.5,.62,.62,.1)
  slab(h,B,0,0,.36,.62,.5,.08,.06)
  dot(h,W,-.3,0,.42,.07)
  dot(h,W,.28,.12,.42,.07)
  add(g,cyl(.13,.15,1.5,10),A,.35,-.35,.1,0,0,.5)
  flash(g,Y,-.75,.75,.3,.14)
  flash(g,W,.8,.85,.3,.1)
 },.12,-.3),
 icon_capsule:icon('capsule',g=>{
  // Egg 1st: guscio bianco, fasce colorate, crepa nera.
  oval(g,W,0,0,0,.8,1,.72,16,12)
  add(g,cyl(.9,.9,.18,18),GOLD,0,.2,0)
  add(g,cyl(.86,.86,.18,18),B,0,-.5,0)
  plate(g,NIGHT,[[-.2,.55],[.05,.3],[-.15,.05],[.1,-.2],[-.05,-.45]],.68,.06)
  badge(g,Y,.45,.5,.6,.14,.3)
 },.1,-.3),
 icon_lift:icon('lift',g=>{
  // Ascensore: telaio dorato, cabina di vetro, freccia su.
  for(const i of sides)slab(g,GOLD,i*.82,0,0,.24,1.9,1,.1)
  slab(g,GOLD,0,.95,0,1.88,.24,1,.1)
  slab(g,C,0,0,0,1.4,1.4,.7)
  slab(g,NIGHT,0,0,.38,.9,.9,.1)
  add(g,extrude(shape([[-.22,0],[.22,0],[.22,.35],[.5,.35],[0,.8],[-.5,.35],[-.22,.35]]),.12,.03),Y,0,-.1,.42)
  for(const i of sides)disk(g,NIGHT,i*.55,-.85,.2,.12,.1,12)
 },.12,-.3),
 icon_visitor:icon('visitor',g=>{
  // Player 1st: testa sorridente, cappello viola, corpo blu.
  face(g)
  add(g,lathe([[0,-.1],[1.05,-.1],[1.12,-.02],[.95,.12],[.7,.5],[0,.6]],14),P,0,.55,0)
  add(g,cyl(1.02,1.02,.12,16),Y,0,.42,0)
  add(g,lathe([[0,-.95],[.8,-.95],[.95,-.6],[.6,-.2],[0,-.2]],14),B,0,-.05,0)
  badge(g,Y,0,-.55,.28,.16,.2)
 },.1,-.3),
 icon_heart:icon('heart',g=>{
  // Heart 1st: cuore rosso lucido con riflesso.
  love(g,D,0,0,.1,1)
  love(g,R,0,0,.14,.92)
  add(g,horn([[-.55,.35,.45],[-.35,.6,.48],[-.1,.72,.5]],u=>.07*Math.sin(PI*u)**.6,8,6),W)
  flash(g,Y,.8,.6,.2,.14)
  flash(g,W,-.85,.55,.2,.1)
 },.1,-.3),
 icon_companion:icon('companion',g=>{
  // Companion: volto con orecchie, fiocco e cuore.
  for(const i of sides)add(g,extrude(shape([[0,0],[.3,.55],[.55,0]]),.12,.03),P,i*.55,.55,.1)
  oval(g,Y,0,0,0,.95,.9,.85,16,10)
  for(const i of sides){
    oval(g,NIGHT,i*.35,.1,.8,.14,.2,.1)
    dot(g,W,i*.35-.04,.17,.89,.055)
  }
  plate(g,NIGHT,[[-.3,-.25],[0,-.4],[.3,-.25],[.2,-.55],[0,-.6],[-.2,-.55]],.82,.08)
  for(const i of sides)add(g,torus(.22,.09,12,6),R,i*.28,.72,.3,0,0,i*.5)
  dot(g,Y,0,.72,.34,.13)
  love(g,R,0,-.85,.25,.35)
 },.1,-.3),
 icon_style:icon('style',g=>{
  // Blue Pencil 1st: matita inclinata, punta e gomma.
  const n=node(g,0,0,.1,0,0,-.7)
  add(n,extrude(shape([[-.16,-.9],[.16,-.9],[.16,.3],[-.16,.3]]),.3,.04),B,0,0,0)
  add(n,extrude(shape([[-.16,.3],[.16,.3],[0,.95]]),.3,.04),A,0,0,0)
  add(n,extrude(shape([[-.07,.62],[.07,.62],[0,.95]]),.32,.04),NIGHT,0,0,0)
  add(n,extrude(shape([[-.16,-1.15],[.16,-1.15],[.16,-.9],[-.16,-.9]]),.32,.04),R,0,0,0)
  add(n,extrude(shape([[-.16,-1.3],[.16,-1.3],[.16,-1.15],[-.16,-1.15]]),.32,.04),GOLD,0,0,0)
 },.12,-.3),
 icon_tree:icon('tree',g=>{
  // Leaf 1st: foglia verde con vena e gambo.
  add(g,extrude(shape([[0,-.95],[.55,-.5],[.7,.1],[.35,.75],[0,1],[-.35,.75],[-.7,.1],[-.55,-.5]]),.22,.06),G,0,0,.1)
  add(g,extrude(shape([[0,-1.05],[.08,-.3],[0,.75],[0,1.05],[-.08,.75],[-.08,-.3]]),.26,.05),T,0,0,.2)
  add(g,cyl(.08,.11,.5,8),T,0,-1.2,0)
  dot(g,W,-.3,.25,.32,.08)
  dot(g,Y,.3,.55,.32,.08)
  flash(g,Y,.75,.7,.25,.12)
 },.1,-.3)
}
