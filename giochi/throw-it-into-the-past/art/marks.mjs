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

