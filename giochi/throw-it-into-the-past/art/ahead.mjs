import * as THREE from 'three'
import {PI,TAU,cos,sin,node,add,around,seeded,ball,box,cyl,torus,lathe,ring,gear,octa,
  shape,extrude,horn,tube,flat,crystal,paint,metal,gem,glow,glass,GOLD,SNOW,NIGHT,CYAN,PINK,LIGHT,SUN} from './kit.mjs'

const H=PI/2, sides=[-1,1], seq=(n,f)=>Array.from({length:n},(_,i)=>f(i))
const pearl=metal('F3FBFF'), aqua=gem('12E5FF'), rose=glow('FF309F'), violet=paint('7044C9'),
  orange=paint('FF7928'), jade=paint('13C99F'), blue=paint('3476E8')
const hoop=(g,c,y,r,t)=>add(g,torus(r,t,24,6),c,0,y,0,H)
const disk=(g,c,r,d,x,y,z=0)=>add(g,cyl(r,r,d,20),c,x,y,z,H)
const rod=(g,c,p,r,n=8)=>add(g,tube(p,r,n,7),c)
function block(g,c,x,y,z,w,h,d,b=.08){
  const u=w/2-b,v=h/2-b
  return add(g,extrude(shape([[-u,-v],[u,-v],[u,v],[-u,v]]),d-2*b,b),c,x,y,z)
}

function frame(g){
  add(g,ring(41.3,36.1,5.6,.24,40),glass('50CCFF'))
  for(const r of [36.2,41.1]) add(g,ring(r+.58,r-.58,6.2,.31,40),pearl)
  around(12,(a,i)=>{
    const p=node(g,0,0,0,0,0,a)
    const w=i%3?2.7:5
    block(p,pearl,38.7,0,0,6.1,w,7.2,.46)
    block(p,CYAN,38.7,0,0,4.8,w*.52,8,.23)
    for(const s of sides) add(p,octa(1),CYAN,38.7,s*(w/2+1.2),0,0,0,0,.82,.67,3.4)
  })
}
function shards(g){
  add(g,ring(33.4,31.8,2,.2,40),blue)
  around(32,(a,i)=>{
    const p=node(g,0,0,0,0,0,a)
    add(p,flat(lathe([[0,-3.05],[2,-.88],[1.8,.72],[0,3.05]],6)),aqua,32.6,0,0,0,0,0,1,1,1.45)
    if(!(i%4)) add(p,octa(1),aqua,32.6,0,0,0,0,0,1.22,1.7,2.95)
  })
}
function arrows(g){
  add(g,ring(29.72,27.68,2.7,.21,40),violet)
  const tip=extrude(shape([[-2,-2.1],[0,-.42],[2,-2.1],[2,.16],[0,2.09],[-2,.16]]),3.55,.12)
  around(12,a=>{
    const p=node(g,0,0,0,0,0,a)
    for(const t of [-.081,.081]) add(node(p,0,0,0,0,0,t),tip,rose,28,0,0,0,0,PI)
  })
}
function disc(g){
  ['091550','133BA2','007CD8','20D7EF'].forEach((c,i)=>{
    const r=27.5-i*6
    add(g,cyl(r,r,1+i*.12,56),paint(c),0,0,0,H)
  })
}
function vortex(g){
  around(3,a=>{
    for(const [c,w,phase,R,z] of [[CYAN,1.75,0,26,.2],[rose,1.32,.81,25,0],[LIGHT,.64,.39,26.4,0]]){
      const points=seq(15,i=>{
        const u=i/14,r=1.4+u*(R-1.4),b=a+phase-4.1*u**.72
        return [r*cos(b),r*sin(b),z*(1-u)]
      })
      add(g,horn(points,u=>w*sin(PI*u)**.64,34,8),c,0,0,0,0,0,0,1,1,c===LIGHT?2.3:1)
    }
  })
  const rnd=seeded(741)
  for(let i=0;i<47;i++){
    const a=rnd()*TAU,r=5+rnd()*20,k=.26+rnd()**3*.65
    add(g,octa(k),LIGHT,r*cos(a),r*sin(a),0,0,0,a,1,1.74,2.5)
  }
}

function pedestal(g,c){
  add(g,lathe([[0,0],[2.55,0],[2.55,.45],[1.87,.82],[1.25,1.49],[0,1.49]],16),pearl)
  hoop(g,c,.55,2.31,.17)
  hoop(g,c,1.29,1.5,.15)
}
function lamps(g){
  pedestal(g,rose)
  add(g,cyl(.61,1,9,12),violet,0,5.45)
  around(6,(a,i)=>{
    const p=node(g,0,0,0,0,a+.34),r=i%2?3.4:4.34,y=i%2?10.4:7.41,c=i%2?rose:CYAN
    rod(p,c,[[0,1,.9],[0,y-4,.91],[0,y-2.7,1.23],[0,y-1,r-.38],[0,y,r]],.36,14)
    lamp(node(p,0,y,r),c)
  })
  lamp(node(g,0,11.6,0,0,0,0,1.27),CYAN)
  for(const y of [2,4.24,9.63]) hoop(g,pearl,y,y>8?.69:1.18,.17)
  add(g,cyl(.32,.53,2.3),rose,0,10.43)
}
function lamp(g,c){
  add(g,lathe([[0,-.39],[.61,-.39],[1,.1],[.85,.31],[0,.31]],12),pearl)
  add(g,cyl(.63,.82,1.42,12),c,0,.92)
  hoop(g,LIGHT,.39,.8,.084)
  add(g,cyl(.43,.91,.43,12),violet,0,1.72)
  add(g,octa(.42),LIGHT,0,2,0,0,0,0,1,1.65,1)
}
function cog(g,r,c){
  add(g,gear(r,12,.54),c)
  disk(g,pearl,r*.31,.78,0,0)
  disk(g,blue,r*.19,.94,0,0)
}
function machine(g){
  pedestal(g,blue)
  add(g,cyl(.51,.78,10,12),blue,0,6.1)
  rod(g,GOLD,seq(81,i=>[cos(i*PI/5)*1.03,1.26+i*.108,sin(i*PI/5)*1.03]),.23,120)
  for(const [a,y,r,k] of [[-1.32,7,3.82,1.87],[1.24,6,3.63,1.72],[.13,8.77,3.71,1.25],[3.66,7.71,3.3,1.42],[1.88,10,3.64,1.41]]){
    const p=node(g,0,0,0,0,a)
    rod(p,pearl,[[0,y-3,0],[0,y-2.6,r*.68],[0,y-1.93,r],[0,y,r]],.39)
    rod(p,blue,seq(31,i=>[.57*sin(i*PI/5),y-2.21+i*.067,r+.57*cos(i*PI/5)]),.14,48)
    cog(node(p,0,y,r,0,Math.cos(a)<0?PI-a*.7:-a*.7),k,y>8?orange:GOLD)
  }
  cog(node(g,0,11.69,0,0,-.21),2.17,GOLD)
}
function terrarium(g){
  add(g,lathe([[0,0],[3.63,0],[4.45,1],[4.45,1.72],[0,1.72]],24),orange)
  hoop(g,pearl,1.62,4.4,.28)
  hoop(g,CYAN,.68,4.21,.15)
  add(g,new THREE.SphereGeometry(1,32,14,0,TAU,0,H),glass('91E8FF'),0,1.69,0,0,0,0,4.47,11,4.47)
  add(g,cyl(.51,.81,.47),pearl,0,12.68)
  add(g,ball(.35),CYAN,0,13)
  for(const a of [.84,2.3,4,5.44]) rod(node(g,0,0,0,0,a),pearl,seq(12,i=>[0,1.72+10.99*sin(i*H/11),4.47*cos(i*H/11)]),.096,22)
  const bud=(p,r,y,k)=>{
    const n=node(p,0,y,r,0,0,0,k)
    add(n,ball(1.1),jade)
    around(6,a=>{
      const b=node(n,0,0,0,0,a)
      add(b,crystal(.2,.7,5),SUN,0,0,1.01,H)
      add(b,octa(.55),rose,0,1.16,.49,.61,0,0,.7,1.55,.69)
    })
    add(n,ball(.49),SUN,0,1.46)
  }
  add(g,cyl(.94,1.18,7.65),jade,0,5.44)
  bud(g,0,9.24,1)
  around(4,(a,i)=>{
    const p=node(g,0,0,0,0,a+.16),y=[4.26,6.9,5.29,5.88][i]
    rod(p,jade,[[0,y-2,.38],[0,y-1.86,2.18],[0,y-1.41,2.55],[0,y,2.55]],.59)
    bud(p,2.55,y,.69)
  })
  around(7,a=>{for(let j=0;j<5;j++) add(g,octa(.24),SUN,sin(a)*(1.16-j*.04),2.3+1.29*j,cos(a)*(1.16-j*.04))})
}
function eternity(g){
  pedestal(g,GOLD)
  add(g,crystal(1.03,12.58,8),pearl,0,.69)
  around(8,(a,i)=>{
    const y=5.53+i*.77,r=4.21-i*.23,p=node(g,0,0,0,0,i*2.4+.89)
    add(p,horn([[0,y-3,0],[0,y-1.8,r*.78],[0,y,r]],u=>.57-.32*u,6,6),GOLD)
    const n=node(p,0,y,r,.41)
    for(const [angle,len] of [[0,3.61],[-.98,2.51],[.98,2.75]]){
      const b=node(n,0,0,0,0,0,angle)
      add(b,octa(1),SNOW,0,len*.49,0,0,0,0,.84,len*.56,.33)
      add(b,octa(1),GOLD,0,len*.36,0,0,0,0,.174,len*.58,.451)
    }
    add(n,ball(.48,10),GOLD)
    add(n,octa(.36),aqua,0,-.97,0,0,0,0,1,1.74,1)
  })
  hoop(g,GOLD,12.23,1.41,.14)
  add(g,octa(1),GOLD,0,13.51,0,0,0,0,.72,1.66,.72)
}

function noodles(g){
  block(g,violet,0,1.05,0,7.1,2.1,3.4,.24)
  block(g,CYAN,0,.48,0,7.21,.21,3.49)
  block(g,rose,0,2.12,0,7.75,.43,3.97,.17)
  block(g,pearl,0,2.34,0,7.59,.18,3.85)
  for(const s of sides){
    add(g,cyl(.19,.19,3.1),CYAN,3*s,3.89,-1.19)
    const p=node(g,s*3,4.49,1.26)
    add(p,cyl(.29,.29,1.63),GOLD)
    add(p,ball(.49),rose,0,-.21,0,0,0,0,1,1.39,1)
    hoop(p,SUN,-.21,.47,.052)
    const b=node(g,s*1.66,2.4,.6)
    add(b,cyl(.69,.3,.56),violet,0,.28)
    add(b,cyl(.62,.62,.09),SUN,0,.56)
    hoop(b,SNOW,.55,.67,.064)
    for(const x of [.23,.41]) add(b,cyl(.053,.039,1.09,6),orange,x,.89,0,.14,0,-.43)
    for(let i=-1;i<=1;i++) add(g,octa(.39),i?PINK:SUN,i*.99,1.27,s*1.72,0,0,0,1,1.22,.37)
  }
  block(g,violet,0,5.34,0,8.18,.65,4.26,.24)
  block(g,rose,0,5.23,0,8.27,.16,4.32,.06)
  for(let i=-3;i<=3;i++) block(g,i%2?CYAN:PINK,1.06*i,4.92,1.89,1,.81,.24)
  disk(g,CYAN,1.49,.38,0,6.46)
  disk(g,NIGHT,1.32,.46,0,6.46)
  for(const s of sides){
    const p=node(g,0,6.46,s*.26,0,s<0?PI:0)
    add(p,extrude(shape([[-.93,-.06],[.93,-.06],[.69,-.54],[.32,-.79],[-.32,-.79],[-.69,-.54]]),.13,.04),rose)
    for(const x of [-.44,-.11,.22]) rod(p,SUN,[[x,0,0],[x+.08,.29,0],[x,.63,0]],.068)
    for(const y of [.54,.78]) block(p,SNOW,.22,y,.1,1.42,.115,.11,.03).rotation.z=.21
  }
}
function workshop(g){
  for(const s of sides){
    block(g,blue,s*2.79,1,0,1.6,2,3,.18)
    for(const d of sides) for(const y of [.61,1.43]){
      block(g,pearl,s*2.79,y,d*1.52,1.32,.69,.13,.05)
      block(g,orange,s*2.79,y,d*1.61,.77,.18,.13,.04)
    }
  }
  block(g,GOLD,0,2.12,0,7.94,.46,3.68,.16)
  const p=node(g,-.51,2.35,0,0,.16)
  add(p,cyl(.86,.69,1.43),orange,0,.97)
  hoop(p,blue,.39,.82,.14)
  block(p,pearl,0,2.37,0,3.03,1.99,1.89,.4)
  block(p,NIGHT,0,2.37,.92,2.49,1.46,.39,.18)
  for(const s of sides){
    add(p,ball(.21,10),CYAN,s*.53,2.44,1.11,0,0,0,1,1.69,.59)
    add(p,cyl(.48,.48,.45),orange,s*1.53,2.4,0,0,0,H)
    rod(p,blue,[[s*.61,1.23,0],[s*1.32,.63,0],[s*1.91,1.13+s*.53,.44]],.22)
    add(p,ball(.39,10),pearl,s*1.91,1.13+s*.53,.44)
    block(p,blue,0,2.32+s*.23,-.96,1.63,.17,.14,.04)
    add(p,ball(.43,10),blue,s*.61,.33,.67,0,0,0,1,.79,1.43)
  }
  rod(p,CYAN,[[-.23,2.14,1.13],[0,2.02,1.13],[.23,2.14,1.13]],.055)
  add(p,cyl(.082,.1,.7),blue,0,3.61)
  add(p,ball(.25),rose,0,4.01)
  const tool=node(p,1.91,1.72,.44,0,0,-.36)
  block(tool,pearl,0,.46,0,.31,1.92,.27)
  add(tool,torus(.47,.19,16,7,4.77),pearl,0,1.68,0,0,0,2.32)
  cog(node(g,2.69,2.64,.61,H,0,0,.57),1.24,blue)
  cog(node(g,-3.12,2.61,-.26,H,0,0,.55),1.18,orange)
}
function rover(g){
  block(g,orange,0,1.68,0,3.95,1.39,4.64,.34)
  block(g,pearl,0,2.43,0,4.26,.55,4.91,.21)
  for(const s of sides){
    for(const z of [-2,0,2]){
      const p=node(g,s*2.24,.93,z,0,s*H)
      disk(p,NIGHT,.93,1.01,0,0)
      disk(p,pearl,.65,.24,0,0,.49)
      disk(p,orange,.42,.16,0,0,.64)
      around(8,a=>add(p,box(.21,.19,.89),blue,.87*cos(a),.87*sin(a),.09,0,0,a))
    }
    for(const d of sides) disk(g,d>0?CYAN:rose,.34,.28,s*1.16,1.77,d*2.34)
    const p=node(g,s*3.24,2.84,-.21,.22,0,s*.14)
    block(p,GOLD,0,0,0,3.67,.21,3.72)
    for(let i=-1;i<=1;i++) for(let j=-1;j<=1;j++) block(p,blue,i*1.16,.11,j*1.17,1.04,.12,1.04,.035)
  }
  add(g,cyl(.29,.49,2.13),orange,0,3.62,.71)
  const p=node(g,0,4.56,.71,0,-.22,.09)
  block(p,pearl,0,0,0,2.75,1.41,1.61,.26)
  for(const s of sides){
    disk(p,blue,.56,.49,s*.64,0,.82)
    disk(p,CYAN,.39,.17,s*.64,0,1.07)
    disk(p,orange,.33,.2,s*.64,0,-.78)
  }
  add(g,cyl(.09,.12,3.25),pearl,-1.18,4.14,-1.49)
  add(g,ball(.26),rose,-1.18,5.8,-1.49)
}
function bench(g){
  for(const s of sides){
    const p=node(g,s*2.77,0,0)
    add(p,cyl(.41,.64,1.64,8),pearl,0,.82)
    hoop(p,GOLD,.32,.57,.09)
    hoop(p,GOLD,1.31,.49,.11)
    add(p,torus(.91,.149,18,6,PI),GOLD,0,1.82,.15,0,H)
  }
  block(g,SNOW,0,1.64,0,7.93,.55,2.65,.19)
  block(g,GOLD,0,1.49,0,7.96,.17,2.68,.07)
  block(g,SNOW,0,2.47,-1,7.38,1.75,.49,.19).rotation.x=-.19
  for(const s of sides) for(let i=-2;i<=2;i++) add(g,octa(.34),GOLD,i*1.29,2.66,-1.04+s*.23,0,0,0,1,1.39,.41)
  const clock=node(g,0,6.14,-.94,0,0,-.13)
  around(12,(a,i)=>{
    const p=node(clock,0,0,0,0,0,a)
    const r=i===2||i===7?2.42:2.02
    block(p,pearl,r,0,0,.69,.74,.41,.11)
    block(p,GOLD,r,0,0,.48,.2,.5,.066)
    if(i%3===0) add(p,octa(.31),aqua,2.74,0,0,0,0,0,1.52,1,1)
  })
  for(const [a,r,z] of [[1.02,1.31,.11],[-.91,1.81,-.11]]){
    const p=node(clock,0,0,z,0,0,a)
    add(p,extrude(shape([[-.09,0],[-.17,r*.72],[0,r],[.17,r*.72],[.09,0]]),.17,.023),GOLD)
  }
  disk(clock,pearl,.39,.54,0,0)
  disk(clock,aqua,.26,.68,0,0)
}
function way(g){
  const fit=node(g),p=node(fit,0,0,0,.13,-.31,.14)
  const arrow=shape([[.16,-.19],[.61,-.19],[.61,-.48],[1.18,0],[.61,.48],[.61,.19],[.16,.19]])
  disk(p,NIGHT,.57,.53,0,0)
  for(const z of [-.24,.24]) add(p,torus(.548,.053),GOLD,0,0,z)
  for(const s of sides){
    const a=node(p,0,0,0,0,0,s<0?PI:0)
    add(a,extrude(arrow,.19,.067),GOLD)
    add(a,extrude(arrow,.4,.037),pearl,.094,0,0,0,0,0,.86,.8,1)
    const b=node(p,0,0,s*.335)
    add(b,extrude(shape([[-.21,.26],[.21,.26],[.035,0],[.21,-.26],[-.21,-.26],[-.035,0]]),.088,.021),SUN)
    for(const y of [-.332,.332]) block(b,pearl,0,y,0,.58,.109,.16,.034)
  }
  const bounds=new THREE.Box3().setFromObject(p),size=bounds.getSize(new THREE.Vector3())
  fit.scale.setScalar(2/Math.max(size.x,size.y,size.z))
  p.position.copy(bounds.getCenter(new THREE.Vector3())).negate()
}
// PAST / FUTURE: due punte verso sinistra; il gioco le gira di 180 gradi per il futuro
function turn(g){
  // Blue Magical Teleport: anello portale con doppia freccia.
  add(g,ring(1,.82,.22,.04,28),CYAN)
  add(g,ring(1.28,1.22,.18,.03,28),GOLD)
  const arrow=(x,c)=>add(g,extrude(shape([[x,0],[x+.55,.75],[x+.95,.75],[x+.35,0],[x+.95,-.75],[x+.55,-.75]]),.25,.05),c,0,0,.1)
  arrow(-.95,GOLD)
  arrow(-.35,SUN)
}
export const ahead={
  ahead_a:['',frame],ahead_b:['',shards],ahead_c:['',arrows],ahead_disc:['',disc],ahead_swirl:['',vortex],
  grow_neon:['',lamps],grow_robot:['',machine],grow_mars:['',terrarium],grow_end:['',eternity],
  nook_neon:['',noodles],nook_robot:['',workshop],nook_mars:['',rover],nook_end:['',bench],
  icon_way:['',turn]
}
