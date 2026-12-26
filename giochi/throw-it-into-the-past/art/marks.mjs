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
  for(const i of sides){
    slab(g,P,0,0,i*.29,1.5,1.87,.2,.16,.055)
    for(const j of sides){
      const n=node(g,.72,j*.89,i*.39,0,0,j===1?0:-H)
      plate(n,GOLD,[[0,0],[-.38,0],[0,-.38]],0,.07)
      dot(n,W,-.085,-.085,.055*i,.044)
    }
  }
  slab(g,W,.04,0,0,1.32,1.64,.46,.09)
  add(g,cyl(.4,.4,1.84,16),NIGHT,-.59,0,0,0,0,0,.62,1,1)
  for(const y of [-.69,-.51,.51,.69])add(g,cyl(.43,.43,.09,16),GOLD,-.59,y,0,0,0,0,.63,1,1)
  plate(g,R,[[.17,-.74],[.44,-.74],[.44,-1.22],[.305,-1.09],[.17,-1.22]],.07,.06)
  clock(g,.13,0,.45,.49)
  for(const i of sides) flash(g,C,.13,i*.695,.414,.128)
  badge(g,GOLD,.1,0,-.42,.32)
 }),
 icon_trade:icon('trade',g=>{
  for(const i of sides){
    const n=node(g,0,i*.524,i*.13,0,0,i>0?0:PI)
    const p=[[-.97,-.215],[.1,-.24],[.1,-.49],[.22,-.53],[.96,-.08],[.96,.08],[.22,.53],[.1,.49],[.1,.24],[-.97,.215]]
    puff(n,i>0?T:D,p,[[.95,-.24],[1,0]])
    puff(n,i>0?G:Y,p,[[.988,-.03],[.98,.14],[.88,.23]])
    plate(n,W,[[-.78,.065],[-.27,.065],[-.19,.14],[-.75,.14]],.225,.055,0)
  }
 },.1,-.34,.16),
 icon_codes:icon('codes',g=>{
  const p=[[-.94,.52],[-.94,.24],[-.81,.17],[-.75,0],[-.81,-.17],[-.94,-.24],[-.94,-.52],[-.87,-.59],[.87,-.59],[.94,-.52],[.94,-.24],[.81,-.17],[.75,0],[.81,.17],[.94,.24],[.94,.52],[.87,.59],[-.87,.59]]
  plate(g,D,p,-.06,.17,.052)
  plate(g,Y,p,.065,.12,.04)
  slab(g,P,-.23,0,.17,.98,.96,.1,.14)
  badge(g,GOLD,-.23,0,.24,.397,-.17)
  badge(g,W,-.23,0,.312,.285,-.17)
  for(let j=-2;j<=2;j++)block(g,D,.36,j*.223,.17,.072,.135,.07)
  for(const i of sides)flash(g,D,.57,i*.21,.165,.1)
  badge(g,Y,0,0,-.22,.32)
 },.12,-.32,.24),
 icon_missions:icon('missions',g=>{
  slab(g,GOLD,0,0,-.055,1.47,1.72,.2)
  slab(g,W,0,0,.035,1.39,1.65,.12)
  for(const i of sides){
    add(g,cyl(.17,.17,1.52,16),W,0,i*.8,.08,0,0,H)
    for(const j of sides){
      add(g,cyl(.205,.205,.14,12),GOLD,j*.78,i*.8,.08,0,0,H)
      dot(g,R,j*.86,i*.8,.08,.11)
    }
  }
  ;[NIGHT,R,W,R,W,R].forEach((c,i)=>disk(g,c,0,0,.12+i*.046,[.64,.6,.46,.335,.208,.117][i],.085,26))
  const a=node(g,0,0,.35,-.88,1.13)
  add(a,cyl(.062,.062,1,9),NIGHT,0,0,.46,H)
  for(const z of [.13,.72,.98])add(a,cyl(.086,.086,.09,10),GOLD,0,0,z,H)
  for(const i of sides)plate(node(a,0,0,.9,0,H,i>0?0:PI),C,[[.2,0],[.02,.235],[-.31,.235],[-.14,0]],0,.05)
  badge(g,R,0,0,-.16,.37)
 },.14,-.34),
 icon_top:icon('top',root=>{
  const g=node(root,0,0,0,0,.346)
  add(g,lathe([[0,-1],[.56,-1],[.65,-.92],[.65,-.73],[.56,-.65],[0,-.65]],20),P)
  add(g,cyl(.66,.66,.07,20),NIGHT,0,-.93)
  add(g,lathe([[0,-.68],[.5,-.68],[.47,-.55],[.21,-.45],[.14,-.22],[.37,-.1],[.61,.18],[.72,.7],[.79,.76],[.78,.88],[.66,.91],[.6,.8],[.49,.26],[0,.16]],24),GOLD)
  add(g,cyl(.72,.72,.085,24),Y,0,.66)
  for(const i of sides){
    add(g,horn([[i*.61,.61,0],[i*1.04,.63,0],[i*1,.21,0],[i*.51,-.02,0],[i*.366,.089,0]],u=>.087+.03*sin(u*PI),13,7),GOLD)
    const n=node(g,0,.34,.635,i*.21,i>0?0:PI)
    if(i<0)n.position.z=-.635
    disk(n,P,0,0,0,.365,.16)
    badge(n,W,0,0,.11,.295)
  }
  slab(g,GOLD,0,-.8,.62,.62,.195,.11,.08)
  flash(g,C,0,-.8,.69,.097)
  add(g,cyl(.206,.206,.115,16),P,0,-.335)
 }),
 icon_rebirth:icon('rebirth',g=>{
  orbit(g,P,P,.858,.225)
  for(const i of sides){
    const n=node(g,0,0,0,0,0,i>0?0:PI)
    add(n,lathe([[.065,-.027],[.09,.06],[.26,.26],[.28,.38],[0,.38]],16),C)
    add(n,lathe([[0,.34],[.38,.34],[.41,.42],[.35,.49],[0,.49]],16),GOLD)
    add(n,cyl(.045,.045,.74,8),GOLD,.32)
    const grains=node(n,0,0,.067,.59)
    plate(grains,Y,i>0?[[-.19,.269],[.19,.269],[.03,.018],[-.03,.018]]:[[-.159,.328],[.159,.328],[0,.151]],.015,.081,.012)
    if(i<0)block(grains,Y,0,.094,.022,.044,.209,.052)
  }
 },.1,-.3),
 icon_golden:icon('golden',g=>{
  const n=node(g,.16,.14,0,0,0,-.19)
  const p=seq(20,i=>{
    const a=H+Math.floor(i/2)*PI/5+(i%2?.055:-.055),r=i%4<2?.86:.5
    return [r*cos(a),r*sin(a)]
  })
  puff(n,O,p,[[.81,-.24],[1,-.12],[1,.085],[.9,.17]])
  puff(n,Y,p,[[.94,.1],[.91,.217],[.72,.3],[.36,.355]])
  badge(n,Y,0,0,-.275,.49)
  flash(n,W,-.213,.124,.351,.144)
  dot(n,W,-.07,.27,.332,.057)
  for(const i of [-1,0,1]){
    const k=i*.295
    add(g,horn([[-.93+k+.14*Math.abs(i),-.96-k+.14*Math.abs(i),0],[-.55+k,-.51-k,0],[.08+k,.08-k,0]],u=>.018+.165*u,5,7),i?R:O)
  }
  flash(g,LIGHT,-.66,.69,.06,.15)
  flash(g,LIGHT,.82,-.53,.13,.18)
 },.08,-.3),
 icon_reach:icon('reach',g=>{
  const n=node(g,0,0,0,0,0,.62)
  const barrel=(c,x,r,l)=>add(n,cyl(r,r,l,16),c,x,0,0,0,0,-H)
  for(const [x,r,c] of [[-.68,.215,NIGHT],[-.18,.32,C],[.46,.423,B]])barrel(c,x,r,.69)
  for(const [x,r] of [[-1,.29],[-.48,.37],[.114,.46],[.8,.512]]){
    barrel(GOLD,x,r,.13)
    barrel(NIGHT,x+.087,r*.96,.058)
  }
  barrel(GOLD,.669,.45,.047)
  oval(n,LIGHT,.9,0,0,.155,.424,.424,12,8)
  badge(n,W,.41,0,.425,.199)
  for(const x of [-.32,-.05])barrel(B,x,.329,.056)
  for(const i of sides)flash(n,C,.4,i*.36,.24,.091)
 },.12,.42),
 icon_luck:icon('luck',g=>{
  const n=node(g,0,.165,0,0,0,.13)
  add(n,horn([[0,.05,0],[.035,-.67,0],[.49,-1.24,0]],u=>.092+.03*u,10,8),T)
  oval(n,T,.49,-1.24,0,.122,.12,.12,8,5)
  around(4,a=>{
    const l=node(n,0,0,0,0,0,a+PI/4)
    const p=heart.filter((_,i)=>!(i%2)).map(([x,y])=>[x*.46,.49+y*.5])
    puff(l,T,p,[[.9,-.215],[1,-.115],[1,.045]])
    puff(l,G,p,[[.975,0],[.98,.13],[.83,.215]])
    plate(l,W,[[0,.19],[-.03,.37],[0,.604],[.035,.37]],.215,.049,0)
    oval(l,W,.248,.729,.19,.079,.043,.046,7,4,-.6)
  })
  disk(n,GOLD,0,0,.199,.222,.136,14)
  badge(n,Y,0,0,.29,.183)
 },.1,-.3),
 icon_cash:icon('cash',g=>{
  function coin(n,r){
    add(n,lathe([[0,-.112],[r*.9,-.112],[r,-.065],[r,.066],[r*.92,.108],[0,.108]],16),Y)
    add(n,cyl(r*1.01,r*1.01,.062,16),O,0,-.057)
  }
  for(const [x,z,k] of [[-.622,-.12,5],[.582,-.21,2]])
    for(let i=0;i<k;i++)coin(node(g,x+.045*(i%2),-.84+i*.216,z),.556)
  const n=node(g,.433,-.254,.352,-.16,.295,-.14)
  coin(node(n,0,0,0,H),.7)
  disk(n,GOLD,0,0,.118,.595,.085,22)
  disk(n,O,0,0,.16,.533,.084,22)
  sand(n,Y,0,0,.236,.51)
  for(const i of sides)flash(n,W,i*.422,0,.215,.087)
  flash(g,W,-.861,.353,.303,.159)
 },.22,-.3),
 icon_auto:icon('auto',g=>{
  orbit(g,C,B,.748,.32)
  const p=[[-.211,-.32],[.367,-.043],[.367,.043],[-.211,.32],[-.274,.27],[-.274,-.27]]
  plate(g,O,p,0,.29,.045)
  plate(g,Y,p,.18,.08,.03)
  flash(g,W,-.113,.097,.255,.076)
 },.12,-.36),
 icon_gift:icon('gift',g=>{
  for(const [w,h,y,c] of [[1.4,1.1,-.42,R],[1.56,.17,.038,D],[1.62,.332,.242,R]]){
    slab(g,c,0,y,0,w,h,w,Math.min(.13,h*.45),.06)
    for(const i of [0,1])block(node(g,0,0,0,0,i*H),Y,0,y,0,.316+(w-1.4)*.45,h+.043+i*.044,w+.065)
  }
  const bow=node(g,0,.49,0,-.239,.724)
  for(const i of sides){
    const n=node(bow,i*.388,.204,0,0,i*.108,i*.48)
    add(n,torus(.301,.097,18,8),Y,0,0,0,0,0,0,1.27,.858,1.61)
    add(g,horn([[0,.53,.03],[i*.28,.571,.36],[i*.51,.447,.661],[i*.566,.33,.785]],u=>.096+.043*u,8,8),GOLD)
    for(const j of sides)badge(g,W,i*.436,-.452,j*.707,.143,i*.27)
  }
  oval(bow,GOLD,0,.143,.111,.278,.253,.227)
  flash(bow,C,0,.157,.327,.166)
 },.3,-.5),
 icon_friends:icon('friends',g=>{
  for(const i of sides){
    const n=node(g,i*.91,-i*.211,i*.252,-.356,.419,-i*.16,i===1?1:.942)
    face(n,i===1)
    const c=i>0?P:B
    add(n,lathe([[0,-1.24],[.86,-1.24],[.88,-1.11],[.69,-.875],[.43,-.76],[0,-.76]],12),c)
    plate(node(n,0,-1.03,.773,.54),W,[[-.26,.154],[.26,.154],[0,-.128]],0,.088)
  }
  love(g,R,0,1.492,.285,.351)
 },.1,-.16),
 icon_museum:icon('museum',g=>{
  slab(g,B,0,-.91,0,2.04,.17,1.17,.08)
  slab(g,W,0,-.78,0,1.91,.163,1.08,.071)
  block(g,P,0,-.202,-.175,1.52,1.015,.54)
  slab(g,NIGHT,0,-.32,.13,.56,.8,.159,.18)
  block(g,GOLD,0,-.387,.223,.041,.612,.055)
  for(const x of [-.729,-.33,.33,.729]){
    add(g,cyl(.115,.14,.93,12),W,x,-.218,.333)
    for(const y of [-.631,.18])add(g,cyl(.169,.169,.129,12),GOLD,x,y,.333)
  }
  slab(g,GOLD,0,.299,0,1.97,.17,1.12,.075)
  plate(g,B,[[-.975,.423],[.975,.423],[0,1.035]],0,.91,.054)
  plate(g,W,[[-1.043,.452],[0,1.114],[1.043,.452],[.919,.44],[0,1.009],[-.919,.44]],0,1.031)
  clock(g,0,.64,.546,.316)
  for(const i of sides)flash(g,GOLD,i*.494,.548,.514,.097)
  badge(g,GOLD,0,-.233,-.467,.285)
 })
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
  plate(g,B,[[-.64,-.85],[-.57,-.694],[-.288,-.56],[-.232,-.36],[-.49,-.21],[-.75,-.123],[-1.011,.106],[.579,.106],[.536,-.173],[.26,-.373],[.331,-.59],[.647,-.717],[.666,-.85]],0,.652,.064)
  slab(g,NIGHT,0,-.917,0,1.51,.207,.891,.097)
  slab(g,C,-.205,.115,0,1.714,.148,.816,.069)
  slab(g,GOLD,0,-.826,0,1.426,.069,.826,.033,.022)
  flash(g,C,0,-.395,.395,.214)
  const n=node(g,.49,.649,.102,0,0,-.685)
  add(n,cyl(.102,.118,1.37,10),NIGHT,0,-.079)
  for(let i=0;i<4;i++)add(n,cyl(.136,.136,.083,10),GOLD,0,-.685+.152*i)
  slab(n,R,0,.487,0,1.05,.53,.556,.105,.066)
  for(const i of sides){
    slab(n,GOLD,i*.468,.487,0,.216,.621,.626,.092,.054)
    slab(n,NIGHT,i*.338,.487,0,.074,.559,.585,.034,.022)
  }
  flash(n,Y,0,.49,.283,.158)
  badge(g,Y,-.543,.739,.185,.431,.255)
  badge(g,GOLD,-.543,.739,.271,.25,.255)
  for(const [x,y] of [[-1.04,.441],[-.092,1.2],[-.055,.509]])flash(g,Y,x,y,.197,.123)
 },.16,-.3),
 icon_capsule:icon('capsule',g=>{
  const n=node(g,0,.095,0,0,.183,-.19)
  add(n,lathe([[0,-.92],[.55,-.63],[.723,-.32],[.744,0],[.671,.41],[.486,.746],[.28,.921],[0,.99]],20),C)
  for(const [r,y] of [[.69,-.495],[.673,.405],[.32,.893]]){
    add(n,cyl(r,r+.037,.125,20),GOLD,0,y)
    add(n,cyl(r+.017,r+.024,.068,20),B,0,y-.091)
  }
  oval(n,R,0,.966,0,.235,.155,.235)
  disk(n,B,0,-.06,.669,.568,.207)
  disk(n,GOLD,0,-.06,.771,.524,.158)
  disk(n,NIGHT,0,-.06,.847,.419,.085)
  sand(n,GOLD,0,-.06,.922,.371)
  for(const i of sides)dot(n,C,i*.455,-.06,.869,.057)
  badge(n,GOLD,0,-.039,-.752,.312)
  oval(g,G,0,-.996,0,1.21,.411,1.036,14)
  for(const i of sides){
    oval(g,G,i*.871,-.78,.375,.348,.293,.372,9)
    oval(g,G,i*.341,-.756,.776,.312,.229,.317,9)
    for(const j of sides)oval(g,G,i*(.98+j*.099),-.553,.093,.129,.327,.114,7,4,-i*(.5+j*.503))
  }
 },.14,-.32),
 icon_lift:icon('lift',g=>{
  slab(g,GOLD,0,0,0,1.265,1.81,.833,.199,.07)
  slab(g,NIGHT,0,-.049,.396,1.056,1.57,.173,.113)
  for(const i of sides){
    slab(g,W,i*.241,-.106,.467,.404,1.287,.166,.078)
    slab(g,C,i*.244,.136,.544,.278,.574,.091,.099)
    block(g,GOLD,i*.237,-.58,.561,.399,.087,.058)
    slab(g,GOLD,0,i*.876,0,1.524,.224,1.034,.103,.063)
    slab(g,P,0,i*.741,0,1.36,.117,.929,.056)
    const n=node(g,-i*1.162,i*.227,.233,0,0,i>0?0:PI)
    const p=[[-.19,-.481],[.19,-.481],[.19,.034],[.414,.034],[.04,.525],[-.04,.525],[-.414,.034],[-.19,.034]]
    plate(n,NIGHT,p,-.066,.209,.059)
    plate(n,i>0?G:C,p,.104,.121,.049)
    block(n,W,-.079,-.185,.218,.061,.292,.051)
  }
  add(g,cyl(.194,.327,.197,16),GOLD,0,1.066)
  oval(g,C,0,1.144,0,.174,.116,.174)
  disk(g,NIGHT,0,.836,.536,.205,.11)
  flash(g,C,0,.837,.589,.141)
  badge(g,P,0,0,-.442,.396)
 },.12,-.22),
 icon_visitor:icon('visitor',g=>{
  const n=node(g,-.378,-.318,0,-.21,.333,.056,.735)
  face(n)
  const hat=node(n,-.058,.61,-.076,-.163,0,.15)
  add(hat,lathe([[0,-.11],[1.17,-.11],[1.246,-.041],[1.205,.028],[.879,.103],[.777,.49],[.61,.627],[0,.701]],18),P)
  add(hat,cyl(.836,.909,.172,18),W,0,.177)
  badge(hat,Y,-.312,.221,.84,.194,.18)
  add(n,lathe([[0,-1.595],[.82,-1.595],[.956,-1.458],[.865,-1.171],[.584,-.897],[.42,-.812],[0,-.812]],16),B)
  for(const i of sides)add(n,horn([[i*.53,-1.06,.459],[i*.407,-1.149,.731],[i*.244,-1.339,.91]],()=>.068,3,5),Y)
  slab(n,NIGHT,0,-1.342,.928,.719,.469,.237,.1)
  disk(n,P,0,-1.341,1.055,.191,.138,14)
  dot(n,W,-.068,-1.269,1.122,.047)
  const b=node(g,.748,.774,.359,-.109,.265)
  oval(b,W,0,0,0,.67,.567,.216,16,7)
  plate(b,W,[[-.493,-.283],[-.508,-.741],[-.059,-.389]],0,.095)
  love(b,R,0,0,.213,.376)
 },.08,-.2),
 icon_heart:icon('heart',g=>{
  puff(g,D,heart,[[.61,-.374],[.88,-.284],[1.03,-.088],[1.03,.061]])
  const steps=[[1.014,-.018],[1,.163],[.927,.294],[.805,.371],[.615,.413],[.323,.453]]
  shell(g,R,steps.map(([k,z],j)=>heart.map(([x,y],i)=>
    [x*k,y*k+k*Math.min(.4,j*.14)*Math.exp(-(Math.min(i,32-i)**2)/8),z]).reverse()))
  add(g,horn([[-.797,.215,.367],[-.746,.473,.363],[-.581,.608,.376],[-.432,.637,.378]],u=>.098*sin(PI*u)**.51,10,8),W)
  dot(g,W,-.733,.055,.392,.072)
  for(const i of sides){
    flash(g,Y,i*1.015,i*.733,.131,.195)
    flash(g,W,i*1.145,i*.441,.151,.083)
  }
 },.1,-.3),
 icon_companion:icon('companion',g=>{
  const n=node(g,0,.061,0,-.166,.27,-.105)
  oval(n,O,0,0,0,.929,.868,.806,16,10)
  for(const i of sides){
    oval(n,A,i*.87,.089,.16,.306,.642,.391,12,8,i*.333)
    oval(n,W,i*.167,-.249,.716,.328,.25,.245,11)
    oval(n,NIGHT,i*.369,.076,.723,.153,.21,.105)
    dot(n,W,i*.369-.035,.156,.815,.055)
    oval(n,W,i*.366,.391,.657,.113,.053,.054,8,4,-i*.271)
  }
  oval(n,W,0,.497,.613,.163,.366,.143,10).rotation.x=-.679
  oval(n,NIGHT,0,-.096,.963,.189,.133,.103)
  oval(n,W,-.056,-.046,1.05,.057,.028,.023,7,4)
  oval(n,R,0,-.498,.746,.16,.225,.101)
  add(n,lathe([[0,-.94],[.524,-.94],[.644,-.852],[.636,-.692],[.51,-.598],[0,-.601]],16),R)
  disk(n,GOLD,0,-.882,.648,.207,.116,14)
  badge(n,W,0,-.878,.728,.133)
  badge(n,GOLD,-.899,.317,.516,.135,.217)
 },.1,-.3),
 icon_style:icon('style',g=>{
  const p=shape(null,s=>{
    s.moveTo(.306,-.89)
    s.bezierCurveTo(-.33,-1.114,-1.24,-.514,-1.074,.263)
    s.bezierCurveTo(-.897,1.134,.557,1.121,.993,.443)
    s.bezierCurveTo(1.353,-.191,.886,-.298,.689,-.222)
    s.bezierCurveTo(.422,-.132,.761,-.777,.306,-.89)
  })
  const h=shape(null,s=>s.absarc(.194,-.514,.207,0,PI*2,true))
  p.holes.push(h)
  add(g,extrude(p,.094,.052,6),P,0,0,-.098)
  add(g,extrude(p,.113,.051,6),W,0,0,.056)
  for(const [x,y,c] of [[-.418,-.522,P],[-.74,-.076,R],[-.546,.437,Y],[-.012,.611,C],[.551,.416,B]]){
    oval(g,c,x,y,.161,.21,.232,.143,10,6,.374)
    dot(g,W,x-.059,y+.083,.289,.046)
  }
  const b=node(g,.511,.041,.344,.182,.079,-.614)
  add(b,lathe([[0,-.187],[.14,-.187],[.15,.294],[.092,1.331],[.034,1.419],[0,1.431]],12),P)
  add(b,cyl(.161,.193,.363,12),Y,0,-.104)
  add(b,cyl(.166,.166,.065,12),Y,0,.166)
  add(b,horn([[0,-.261,0],[0,-.574,0],[.14,-.899,0]],u=>.166*(1-u**3)+.039*sin(PI*u),9,10),R)
  for(const i of sides)badge(g,Y,i*1.023,-i*.815,.251,.178,.23)
 },.12,-.26),
 icon_tree:icon('tree',g=>{
  add(g,lathe([[0,-1.076],[.446,-1.076],[.298,-.796],[.192,-.45],[.224,.316],[0,.42]],12),A)
  for(const i of sides){
    add(g,horn([[0,-.497,0],[i*.37,-.186,.03],[i*.661,.361,0]],u=>.154-.05*u,6,7),A)
    for(const j of sides)add(g,horn([[0,-.608,0],[i*.198,-.89,j*.147],[i*.516,-1.038,j*.206]],u=>.137*(1-u)+.03,4,6),A)
    oval(g,T,i*.472,.426,-.124,.63,.624,.488,11,7)
    oval(g,G,i*.663,.24,.072,.49,.489,.451,11,7)
    oval(g,G,i*.339,.904,.05,.465,.462,.412,11,7)
    for(const [x,y,z] of [[.756,.299,.531],[.378,1.064,.435],[.934,.552,.319]])flash(g,GOLD,i*x,y,z,.113)
  }
  oval(g,T,0,.608,0,.706,.809,.547,12,8)
  clock(g,0,.451,.548,.505)
  add(g,cyl(.238,.221,.084,12),GOLD,0,-.511)
 },.1,-.26)
}
