// Isole e piccoli racconti delle epoche. Quote in stud.
import * as THREE from 'three'
import {PI,TAU,sin,cos,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,horn,crystal,extrude,shape,star,gear,rock,flat,seeded,paint,glow,
  GOLD,WOOD,OAK,IVORY,NIGHT,LEAF,LIME,SNOW,RED,TEAL,TURQ,DEEP,LAVA,SUN,LIGHT,CYAN,PINK,VIOLET} from './kit.mjs'

const grass='Era:7CCB42', jewel='Era:36E7F9', silk='Era:E33755'
const slate=paint('645983'), cliff=paint('9986AA'), ink=paint('302857'), pink=paint('FF86B6'), blush=paint('FFD1DE'), coral=paint('FA5671')
const H=PI/2, sides=[-1,1], seq=(n,f)=>Array.from({length:n},(_,i)=>f(i))
const orb=(g,c,x,y,z,w,h=w,d=w,n=8)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,d)
const disc=(g,c,x,y,z,r,h,n=16)=>add(g,cyl(r,r,h,n),c,x,y,z)
const hoop=(g,c,y,r,t,n=16)=>add(g,torus(r,t,n,5),c,0,y,0,H)
const path=(g,c,p,r,end=r,n=6,k=6)=>add(g,horn(p,u=>r+(end-r)*u,n,k),c)
const badge=(g,c,x,y,z,r,d=.16,n=16)=>add(g,cyl(r,r,d,n),c,x,y,z,H)
const relief=(g,c,p,d,b,...at)=>add(g,extrude(shape(p),d,b),c,...at)
function block(g,c,x,y,z,w,h,d,b=.07){
  const a=w/2-b,t=h/2-b
  return relief(g,c,[[-a,-t],[a,-t],[a,t],[-a,t]],d-2*b,b,x,y,z)
}
function facets(g,c,v){
  const m=new THREE.BufferGeometry()
  m.setAttribute('position',new THREE.Float32BufferAttribute(v.flat(),3))
  m.computeVertexNormals()
  add(g,m,c)
}

// Anelli condivisi fra le fasce. Un solo ventaglio orizzontale chiude il prato.
function island(r,h,type){
  return ['',g=>{
    const big=type==='main', step=type==='step', shelf=type==='shelf'
    const n=big?128:36, rand=seeded(971)
    const rim=seq(n,i=>big?130+sin(i*.4)+1.6*(rand()-.5):r)
    const layers=[[1,0,0,grass],[1,.035,0,grass],[.99,.09,.095,grass],
      [.958,.198,.045,cliff],[.96,.27,.04,cliff],[.83,.41,.04,slate],
      [.8,.46,.08,cliff],[.65,.57,.05,cliff],[.56,.63,.08,slate],
      [.38,.76,.09,slate],[.19,.89,.045,cliff],[0,1,0,slate]]
    let prev
    layers.forEach(([radius,depth,jitter,color],l)=>{
      const row=seq(n,i=>{
        const a=i*TAU/n, k=radius*(l<3?rim[i]:r*(.96+.075*rand()))
        return [sin(a)*k,-h*(depth+jitter*rand()),cos(a)*k-(shelf?depth*6:0)]
      })
      const v=[]
      row.forEach((p,i)=>{
        const j=(i+1)%n
        if(!l) v.push([0,0,0],p,row[j])
        else {
          v.push(prev[i],p,prev[j])
          if(radius) v.push(p,row[j],prev[j])
        }
      })
      facets(g,color,v)
      prev=row
    })
    if(step) hoop(g,GOLD,-.26,4.18,.103,40)
    if(big){
      around(7,(a,i)=>{
        const b=node(node(g,0,0,0,0,a),0,-24,123,.46)
        add(b,gear(i%2?11:14,14,4.6),GOLD)
        badge(b,ink,0,0,2.35,3.7,1)
        badge(b,SUN,0,0,2.91,2.4)
      })
    }
    around(big?31:step?1:7,(a,i)=>{
      const p=node(g,0,0,shelf?-2.52:0,0,a+.31)
      const size=big?11+rand()*17:h*(.31+.12*rand())
      const q=node(p,0,-h*.42,r*(shelf?.67:big?.732:.76),(big?2.76:2.96),0,.25*sin(i*4))
      add(q,crystal(size*.28,size),big&&i%2?CYAN:jewel)
      if(big){
        add(q,crystal(size*.15,size*.68),SUN,size*.24,0,0,0,0,-.42)
        add(p,flat(rock(1)),i%2?slate:cliff,0,-39,78,0,0,0,10,12+rand()*14,12)
      }
    })
  }]
}

function bounce(g){
  add(g,lathe([[0,0],[3.4,0],[3.65,.13],[3.56,.28],[0,.28]],32),ink)
  hoop(g,GOLD,.2,3.55,.09,32)
  path(g,GOLD,seq(41,i=>[3.09*sin(i*PI/8),.16+i*.026,3.09*cos(i*PI/8)]),.16,.16,80,6)
  disc(g,ink,0,.68,0,2.72,1,32)
  const pad=move(g,'bob','y',.07,.8)
  add(pad,lathe([[0,.97],[3.6,.97],[3.94,1.09],[4,1.32],[3.85,1.49],[3.46,1.56],[0,1.56]],36),silk)
  hoop(pad,IVORY,1.42,3.91,.055,36)
  for(const z of [-.65,1.04]) relief(pad,IVORY,[[-2,-.38],[0,.99],[2,-.38],[2,-1.15],[0,.09],[-2,-1.15]],.04,.02,0,1.56,z,-H)
}
function hands(g,c,r,z){
  for(const [a,l] of [[.98,.68],[-.61,.89]])
    add(node(g,0,0,z,0,0,a),box(r*.095,r*l,.123+l*.037),c,0,r*l*.46,l*.028)
  badge(g,c,0,0,z,r*.16,.21,8)
}
function gate(g){
  for(const i of [0,1]){
    block(g,cliff,0,.32+i*.61,0,12-i*1.4,.64,6-i*2,.14)
    block(g,GOLD,0,.45+i*.61,0,12.08-i*1.4,.11,6.08-i*2,.03)
  }
  const a=node(g,0,7.24)
  badge(a,ink,0,0,0,6.54,1.32,48)
  for(const s of sides) for(const r of [5.02,6.48]) add(a,torus(r,.25,32,5),GOLD,0,0,s*.67)
  for(const s of sides){
    const face=node(a,0,0,s*.69,0,s<0?PI:0)
    badge(face,paint('5040BC'),0,0,0,5,.1,40)
    around(12,(b,i)=>{
      const f=node(face,0,0,0,0,0,b)
      add(f,box(i%3?.23:.46,i%3?.73:1.05,.22),i%3?IVORY:GOLD,0,5.78)
    })
    hands(face,GOLD,4.7,.69)
    badge(face,IVORY,0,0,.83,.38,.16,10)
  }
  badge(a,GOLD,0,0,0,.31,2.72,10)
  const vortex=move(a,'spin','z',-.16,0)
  for(const s of sides) path(vortex,CYAN,seq(30,i=>{
    const r=.1+i*.16,b=i*.43
    return [sin(b)*r,cos(b)*r,s*1.036]
  }),.085,.233,48,5)
}
function shard(g){
  add(g,flat(lathe([[0,-1.1],[.59,-.17],[.53,.34],[0,1.1]],7)),jewel)
  for(const s of sides){
    const m=move(node(g,0,0,0,s*.32,s*.55), 'spin','z',s*.24,0)
    const r=s>0?1.397:1.18
    add(m,torus(r,.066,36,6),GOLD)
    around(12,(a,i)=>{
      const t=node(m,0,0,0,0,0,a)
      add(t,box(.055,.15,.07),GOLD,0,r-.085)
      if(!(i%3)) add(t,octa(.103),GOLD,0,r,0,0,0,0,1.64,1,1)
    })
    add(g,octa(.26),LIGHT,0,0,s*.55,0,0,0,.63,1.65,.56)
    add(g,octa(.094),LIGHT,0,0,s*.64,0,0,0,3.11,.54,.53)
    add(g,flat(cone(.221,.38,7)),GOLD,0,s*.864,0,s>0?0:PI)
  }
}

export const lands={
  land_isle:island(130,75,'main'),land_step:island(4.2,4,'step'),
  land_islet:island(14,16),land_ledge:island(12,10,'shelf'),
  land_bounce:['',bounce],land_gate:['',gate],time_shard:['',shard]
}

// Foglie con nervatura rialzata e ventre chiuso
function leaf(g,c,len,w,rise,drop){
  const rows=seq(10,i=>{
    const u=i/9, y=rise*u-drop*u*u,b=.02+w*sin(PI*u)**.74*(i===6?.68:1)
    return [[-b,y,u*len],[0,y+b*.33,u*len],[b,y,u*len],[0,y-b*.22,u*len]]
  })
  const v=[]
  for(let i=1;i<rows.length;i++) for(let j=0;j<4;j++){
    const k=(j+1)%4,a=rows[i-1],b=rows[i]
    v.push(a[j],b[j],a[k],b[j],b[k],a[k])
  }
  for(const [a,b,c,d] of [rows[0],rows.at(-1).slice().reverse()]) v.push(a,b,c,a,c,d)
  facets(g,c,v)
}
function roots(g,c){
  around(5,a=>path(node(g,0,0,0,0,a),c,[[0,1.6,0],[0,.56,1],[.25,.075,2.24]],.79,.1,4))
}
function palm(g,royal){
  const bark=royal?GOLD:OAK
  roots(g,bark)
  for(let i=0;i<12;i++){
    const x=i=>sin(i*.29)*1.28
    const a=node(g,x(i+.5),.79+i*.81,0,0,0,-Math.atan((x(i+1)-x(i))/.84))
    add(a,cyl(.9-i*.02,.72-i*.02,1.16,10),bark)
    if(royal&&i%3===1) hoop(a,TEAL,.23,.84-i*.02,.09,10)
  }
  const crown=node(g,-.44,10)
  around(13,(a,i)=>{
    const hi=i%2
    leaf(node(crown,0,0,0,0,a),royal?hi?TURQ:TEAL:hi?LIME:LEAF,hi?4:5.8,1.04,hi?7:4,hi?4.4:6.5)
  })
  around(5,a=>orb(crown,royal?SUN:WOOD,sin(a)*.97,-.38,cos(a)*.97,.69,.86,.69))
}
function love(g,c,x,y,z,r,a=0){
  const p=[[0,-1],[.81,-.1],[.86,.36],[.58,.7],[.27,.7],[0,.42],[-.27,.7],[-.58,.7],[-.86,.36],[-.81,-.1]]
  relief(g,c,p.map(([x,y])=>[x*r,y*r]),r*.33,r*.07,x,y,z,0,a)
}
function orchard(g,era){
  const zen=era==='samurai', old=era==='grandpa'
  const bark=zen?ink:WOOD
  roots(g,bark)
  path(g,bark,[[0,.4,0],[-.74,3.7,0],[zen?1.7:.6,6,0],[0,10.6,0]],1.24,.45,12,9)
  const pads=zen?[[4,6.1,.3],[-3.8,8,1],[2.4,9,-2],[-.8,11.46,0]]:
    [[-3.3,7.7,1],[3.5,8.4,.3],[-.4,8,-2.6],[0,10.7,.47]]
  pads.forEach(([x,y,z],i)=>{
    const p=node(g,x,y,z)
    path(g,bark,[[y<8?-.65:zen?1.5:.55,y<8?4:6,0],[x*.8,y-1.5,z*.78],[x,y,z]],.67,.31)
    const h=zen?1:2.23
    orb(p,old?LEAF:pink,0,0,0,3.27,h,2.6,9)
    around(4,(a,j)=>orb(p,old?LIME:blush,sin(a+i)*1.89,h*.43,cos(a+i)*1.42,1.65,h*.74,1.49,6))
    if(zen){
      around(5,a=>{
        const blossom=node(p,2.62*cos(a+i),.1,2.06*sin(a+i),0,H-a-i)
        add(blossom,octa(.4),IVORY,0,0,.24,0,0,0,1,1,.92)
        add(blossom,octa(.19),RED,0,0,.53)
      })
      around(3,a=>orb(p,pink,cos(a)*2.34,.16,sin(a)*1.84,.71,.64,.71,6))
    }else if(old){
      const clock=node(p,0,-.4,i===2?-2.48:2.48,0,i===2?PI:0)
      badge(clock,GOLD,0,0,0,1.18,.56,9)
      badge(clock,SUN,0,0,.3,.97,.16,9)
      hands(clock,WOOD,.95,.45)
      for(const s of sides){
        disc(p,GOLD,s*1.85,-1.9,.7,.09,2,5)
        orb(p,SUN,s*1.85,-3,.7,.43,.59,.43,6)
      }
    }else{
      love(p,RED,0,-.4,i===2?-2.5:2.5,1.46)
      for(const s of sides){
        disc(p,GOLD,s*1.91,-1.87,0,.055,1.89,5)
        love(p,GOLD,s*1.91,-2.94,0,.66,s*.48)
      }
    }
  })
}
function fir(g,ice){
  const base=ice?DEEP:WOOD
  roots(g,base)
  add(g,cyl(.5,1,9,10),base,0,4.5)
  for(let i=0;i<4;i++){
    const p=node(g,0,2.47+i*2.03,0,0,i*.41),r=4.62-i*.77
    add(p,flat(lathe([[0,.3],[r,0],[r*.76,1.04],[0,4.42]],12)),ice?DEEP:paint('087969'))
    add(p,flat(lathe([[0,1.35],[r*.8,1.12],[r*.41,2.85],[0,4.74]],12)),ice?jewel:SNOW)
    around(9,(a,j)=>{
      const b=node(p,0,0,0,0,a)
      if(ice) add(b,crystal(.51,1.32+j%2*.47,5),j%2?CYAN:SNOW,0,.27,r*.95,2.34)
      else add(b,octa(.43),j%3?GOLD:silk,0,.28,r*.93,0,0,0,1,1.84,1)
    })
    if(!ice) hoop(p,silk,.55,r*.89,.23,24)
  }
  if(ice) add(g,star(.69,.22),SNOW,0,12.9,0)
  if(!ice) for(const s of sides){
    path(g,SNOW,[[s*1.5,7,1],[s*3.6,7,1],[s*4.8,8.1,.76],[s*4.7,10.8,.5]],.97,.02,10,9)
    add(g,cyl(1,1,.59,12),GOLD,s*2.84,7,1,0,0,H)
  }
}
function garden(g,era){
  const fire=era==='lava', sea=era==='atlantis'
  const stem=fire?paint('554069'):sea?coral:paint('6E5AD0')
  roots(g,stem)
  path(g,stem,[[0,.5,0],[.32,4,0],[-1,7,0],[0,10.2,0]],1.21,.47,9,8)
  for(let i=0;i<7;i++){
    const a=i*2.4+.9,r=i?3.7+i%2:0,y=i?4.15+i*.87:10.24
    const b=node(g,0,0,0,0,a)
    if(i) path(b,stem,[[0,y*.46,0],[.35,y*.65,r*.82],[0,y,r]],.68,.34,fire?3:5)
    const tip=node(b,0,y,r)
    if(sea){
      for(const s of sides) path(tip,stem,[[0,-1,0],[s*1.22,-.46,0],[s*1.47,.93,0]],.41,.23,3,5)
      around(5,a=>path(node(tip,0,0,0,0,a),pink,[[0,0,0],[0,.68,.65],[0,1.52,1.22]],.26,.07,2,4))
      orb(tip,CYAN,0,.88,0,.75,.96,.75)
    }else if(fire){
      around(4,(a,j)=>{
        const bud=node(tip,0,0,0,0,a)
        path(bud,j%2?RED:LAVA,[[0,0,0],[0,.87,.82],[0,1.62,1.19],[.3,2.52,1.13]],.61,.01,4,5)
      })
      path(tip,SUN,[[0,0,0],[-.41,1.35,0],[.33,3.33,0]],.8,.01,5,5)
    }else{
      orb(tip,i%2?PINK:CYAN,0,.77,0,1.23,1.53,1.23,8)
      hoop(tip,IVORY,.55,1.43,.109,10).rotation.x+=.47
      around(2,a=>leaf(node(tip,0,-.4,0,0,a+.021*a),TURQ,2.43,.73,1.77,2.18))
    }
  }
}
function mushroom(g){
  roots(g,IVORY)
  path(g,IVORY,[[0,.54,0],[1,4,0],[-.54,9,0]],1.48,.89,10,10)
  around(9,(a,i)=>leaf(node(g,.74,3.35,0,0,a),i%2?LEAF:LIME,5,.91,8,8.31))
  const p=node(g,-.54,8.73,0,0,0,.14)
  add(p,lathe([[0,-.52],[4.4,-.22],[5.34,.33],[5,1],[3,1.49],[0,1.67]],28),IVORY)
  add(p,lathe([[0,.23],[5.53,.42],[5.21,1.43],[3.74,2.68],[1.34,3.45],[0,3.55]],30),RED)
  around(8,a=>{
    const b=node(p,0,0,0,0,a)
    orb(b,IVORY,0,1.91,4.56,.74,.23,.93).rotation.x=.7
    path(b,IVORY,[[0,-.35,.92],[0,-.42,3],[0,.36,5.18]],.16,.09,4)
  })
  around(5,a=>orb(p,SUN,2*cos(a),3.15,2*sin(a),.58,.31,.58))
}
for(const e of ['grandpa','castle','samurai']) lands['grow_'+e]=['',g=>orchard(g,e)]
for(const e of ['atlantis','lava','space']) lands['grow_'+e]=['',g=>garden(g,e)]
lands.grow_pirate=['',g=>palm(g,false)]
lands.grow_pharaoh=['',g=>palm(g,true)]
lands.grow_viking=['',g=>fir(g,false)]
lands.grow_ice=['',g=>fir(g,true)]
lands.grow_dino=['',mushroom]

// Arredi a terra
function parlour(g){
  const a=node(g,-1.85,0,0,0,.2)
  block(a,WOOD,0,.35,0,3.8,.7,3.32,.18)
  block(a,silk,0,2.63,-1.32,4.14,4.31,1.22,.39).rotation.x=-.13
  for(const s of sides) block(a,WOOD,s*1.49,2.21,-1.95,.21,4.13,.22).rotation.x=-.13
  block(a,silk,0,1.13,.19,3.31,1.02,3.14,.33)
  for(const s of sides){
    block(a,silk,s*1.79,1.46,.1,1.03,1.98,3.72,.36)
    badge(a,GOLD,s*1.79,1.85,1.95,.23)
    for(const y of [2.55,3.67]) badge(a,GOLD,s*.7,y,-.67-(y-2.6)*.13,.12)
  }
  const b=node(g,2.35,0,.2,0,-.17)
  for(let i=0;i<2;i++){
    const p=node(b,0,.59+i*1.16,0,0,i*.33)
    block(p,i?WOOD:TEAL,0,0,0,3.55,1.18,2.36,.16)
    for(const s of sides) block(p,GOLD,s*1.16,0,0,.22,1.21,2.4)
    block(p,IVORY,0,0,1.21,.88,.19,.21)
  }
  const radio=node(b,0,2.31)
  block(radio,TEAL,0,.88,0,2.68,1.78,1.49,.18)
  badge(radio,GOLD,-.5,.9,.76,.67)
  for(let j=-2;j<=2;j++) add(radio,box(1.08-.1*Math.abs(j),.088,.09),WOOD,-.5,.91+.2*j,.86)
  for(let i=0;i<5;i++) block(radio,WOOD,0,.51+.18*i,-.751,1.52,.09,.082,.023)
  block(radio,IVORY,.71,1.21,.75,.89,.5,.13,.04)
  for(const x of [.45,.97]) badge(radio,GOLD,x,.54,.81,.19)
  path(radio,GOLD,[[.81,1.54,-.36],[1.62,3.22,-.36]],.06,.04,2)
  orb(radio,IVORY,1.62,3.22,-.36,.12)
}
function treasure(g){
  for(let i=0;i<2;i++){
    const p=node(g,-2.41,0,i?1.64:-1,0,i?.41:-.2,0,i?.76:1.19)
    block(p,WOOD,0,.82,0,3.34,1.64,2.08,.13)
    block(p,GOLD,0,1.49,0,3.39,.24,2.14)
    const lid=node(p,0,1.63,-1, i?0:-.71)
    block(lid,OAK,0,.41,1,3.38,.91,2.06,.36)
    for(const s of sides){
      block(lid,GOLD,s*1.07,.41,1,.32,.97,2.13,.14)
      block(p,GOLD,s*1.07,.8,0,.29,1.61,2.11)
    }
    block(p,GOLD,0,1.29,1.09,.62,.68,.15)
    badge(p,ink,0,1.35,1.17,.135)
    if(!i) around(9,(a,j)=>add(p,octa(.38),j%2?GOLD:CYAN,sin(a)*1.03,1.72,cos(a)*.55))
  }
  const gun=node(g,2,0,.14,0,-.37)
  block(gun,OAK,0,.96,0,2.53,1.26,3.4,.17)
  for(const s of sides){
    const w=node(gun,s*1.36,1.08,.2,0,s*H)
    badge(w,ink,0,0,0,1.08,.48)
    badge(w,OAK,0,0,.23,.85,.13)
    badge(w,GOLD,0,0,.32,.35,.23)
  }
  const barrel=node(gun,0,2.31,0,1.14)
  add(barrel,lathe([[0,-2],[.84,-1.8],[1,-1.19],[.76,1.91],[.94,2],[.94,2.42],[.57,2.42],[.55,.81],[0,.81]],22),ink)
  for(const y of [-1.24,1.99]) hoop(barrel,GOLD,y,.92,.094,22)
}
function shield(g,viking){
  if(viking){
    badge(g,GOLD,0,0,0,1.65,.29,24)
    badge(g,silk,0,0,.14,1.43,.13,24)
    for(const s of sides) add(g,box(.21,2.79,.11),GOLD,0,0,.23+.013*s,0,0,s*.79)
    orb(g,GOLD,0,0,.28,.49,.49,.28)
  }else{
    const p=[[-1.47,1.42],[0,1.83],[1.47,1.42],[1.22,-.66],[0,-1.88],[-1.22,-.66]]
    relief(g,GOLD,p,.23,.067)
    relief(g,paint('2B4FD6'),p.map(([x,y])=>[x*.84,y*.84]),.11,.05,0,0,.19)
    love(g,silk,0,.24,.32,.97)
  }
}
function banquet(g){
  for(const [x,z,k] of [[-2.25,-.43,1],[.71,-.4,1.18],[2.95,1,.71]]){
    const b=node(g,x,0,z,0,0,0,k)
    add(b,flat(lathe([[0,0],[1.06,0],[1.25,1.3],[1.06,2.61],[0,2.61]],14)),OAK)
    for(const y of [.36,2.25]) hoop(b,GOLD,y,1.129,.114)
  }
  for(const s of sides) shield(node(g,s*1.71-1,1.935,1.67,-.24,s*.26))
  const cake=node(g,.71,3.075,-.4)
  for(let i=0;i<2;i++){
    disc(cake,IVORY,0,.42+i*.81,0,1.2-i*.44,.85,24)
    hoop(cake,silk,.32+i*.81,1.19-i*.44,.1,22)
    around(7,a=>orb(cake,silk,(1-i*.44)*sin(a),.88+i*.81,(1-i*.44)*cos(a),.18))
  }
  love(cake,GOLD,0,1.99,0,.49)
}
function hearth(g){
  const stone=paint('6078A0'),mint=glow('47FFAB')
  for(const [x,k] of [[-2.66,1],[-.08,.76]]){
    const p=node(g,x,0,-.78,0,x< -1?.14:-.21,0,k)
    relief(p,stone,[[-1.42,.14],[1.42,.14],[1.07,4.81],[.23,5.41],[-1.12,4.78]],1.62,.14,0,0,0)
    for(const s of sides){
      add(p,box(.16,3.6,.095),mint,0,2.95,s*.96)
      for(const d of sides) add(p,box(.15,1.44,.1),mint,.49*d,3.44,s*(.95+.008*d),0,0,-d*.74)
    }
  }
  shield(node(g,-2.16,1.62,1,-.25,-.22),true)
  shield(node(g,.2,1.31,.79,-.31,.4,0,.83),true)
  const b=node(g,2.75,0,.36)
  add(b,lathe([[0,0],[1.47,0],[.82,.56],[.63,1.48],[1.66,2.45],[0,2.45]],16),stone)
  for(const y of [.35,1.48,2.41]) hoop(b,GOLD,y,y===2.41?1.62:y<1?1.07:.75,.16)
  around(6,(a,i)=>path(node(b,0,2.33,0,0,a),i%2?SUN:silk,[[0,0,.67],[.28,1,.82],[0,2.55-i*.23,.31]],.71,.01))
}
function dojo(g){
  for(const s of sides){
    const p=node(g,s*3.42,0,0,0,s*.25,0,s>0?.86:1)
    add(p,lathe([[0,0],[1,0],[.6,.5],[.31,.61],[.31,2.52],[1,2.89],[0,2.89]],8),ink)
    disc(p,SUN,0,3.64,0,.84,1.56,8)
    around(8,a=>disc(p,ink,sin(a)*.85,3.61,cos(a)*.85,.066,1.6,5))
    add(p,lathe([[0,4.29],[1.32,4.29],[.63,4.69],[.27,5.16],[0,5.16]],8),silk)
    orb(p,GOLD,0,5.28,0,.25)
  }
  const drum=node(g,0,2.38,-.5)
  badge(drum,silk,0,0,0,1.94,2,24)
  for(const s of sides){
    block(g,ink,s*1.08,.77,-.5,.51,1.54,1.89)
    badge(drum,IVORY,0,0,s,1.79,.15,24)
    badge(drum,silk,0,0,s*1.09,.81,.09)
    around(12,a=>badge(drum,GOLD,1.64*cos(a),1.64*sin(a),s*1.1,.099,.11,6))
    block(g,ink,s*1.45,.97,1.43,.29,1.94,.72)
  }
  for(const i of [0,1]){
    for(const s of sides) {
      block(g,GOLD,s*1.45,.621+i*.82,1.77,.31,.13,.73,.035)
      block(g,GOLD,s*1.45,.76+i*.82,2.09,.29,.31,.15,.04)
    }
    const k=node(g,0,.73+i*.82,1.81,0,i?PI:0)
    path(k,IVORY,[[-1.6,0,0],[.4,.07,0],[2.87,.57,0]],.14,.056)
    add(k,cyl(.39,.39,.13,12),GOLD,-1.6,0,0,0,0,H)
    add(k,cyl(.16,.16,1.34,8),silk,-2.28,0,0,0,0,H)
    for(let j=0;j<4;j++) add(k,cyl(.18,.18,.11,8),GOLD,-1.94-j*.31,0,0,0,0,H)
  }
}

function vase(p,c,trim){
  add(p,lathe([[0,0],[.78,0],[.76,.23],[.46,.47],[1.09,1.74],[1.16,2.44],[.58,3.16],[.55,3.65],[.76,3.75],[.76,3.95],[.46,3.95],[.42,3],[0,2.66]],13),c)
  for(const y of [.27,1.85,2.41,3.84]) hoop(p,trim,y,y>3?.75:y<1?.68:1.13,.106,12)
  for(const s of sides) path(p,trim,[[s*.5,3.53,0],[s*1.51,3.27,0],[s*1.13,2.26,0]],.15)
}
function bast(g){
  vase(node(g,-2.54,0,-.61,0,.25,0,1.22),TURQ,GOLD)
  vase(node(g,-1.46,0,1.48,0,-.3,0,.61),IVORY,GOLD)
  const p=node(g,1.64,0,0,0,-.24)
  block(p,TEAL,0,.34,0,3.66,.68,3.05,.18)
  block(p,GOLD,0,.56,0,3.72,.17,3.11)
  orb(p,GOLD,0,1.99,-.21,1.14,1.65,1.06,12)
  path(p,GOLD,[[.4,1,-.74],[1.44,.94,-.91],[2.04,1.57,-.71],[1.86,2.6,-.28]],.33,.15,10)
  hoop(p,TURQ,2.91,1,.23,20)
  orb(p,GOLD,0,3.86,0,1.47,1.19,1.17,14)
  for(const s of sides){
    orb(p,GOLD,s*.61,1.46,.81,.39,.99,.49)
    orb(p,GOLD,s*.61,.93,1.06,.52,.34,.48)
    add(p,flat(cone(.77,1.87,5)),GOLD,s*.86,4.84,0,0,0,-s*.14)
    add(p,octa(.32),ink,s*.59,3.99,1.057,0,0,s*.21,1.18,.68,.5)
    orb(p,TURQ,s*.59,4,1.15,.105,.18,.088)
  }
  add(p,octa(.23),ink,0,3.58,1.14)
  add(p,octa(.39),TURQ,0,4.62,.92,0,0,0,.71,1,.52)
}
function reef(g){
  vase(node(g,-2.29,0,-1,0,.34,0,1.35),TURQ,GOLD)
  vase(node(g,-2.62,0,1.39,0,-.26,0,.64),coral,GOLD)
  const p=node(g,1.59,.58,0,0,-.21)
  for(const a of [.1,1.23]){
    const shell=node(p,0,0,-1.34,-a)
    for(let i=-4;i<=4;i++){
      const rib=node(shell,0,0,0,0,i*.29)
      orb(rib,i%2?coral:blush,0,0,1.94,.67,.5,2.12,7)
    }
  }
  orb(p,glow('FFF9CF'),0,1.72,.77,1.25,1.25,1.25,12)
}
function snowHouse(g){
  const p=node(g,-.97,0,-.6)
  add(p,lathe([[0,.038],[3.49,.038],[3.26,1.68],[2.74,2.71],[1.79,3.54],[0,3.99]],24),DEEP)
  for(let i=0;i<5;i++){
    const r=y=>3.67*Math.sqrt(1-(y/4.34)**2)
    const n=16-i*2,y=i*.81
    around(n,a=>add(p,lathe([[r(y)-.53,y],[r(y),y],[r(y+.77),y+.77],[r(y+.77)-.54,y+.77]],3,a+i*.25,TAU/n-.021),SNOW))
  }
  orb(p,SNOW,0,4.04,0,1.38,.29,1.38,14)
  const door=node(p,0,0,3.39)
  block(door,ink,0,.72,0,2.48,1.38,2.34)
  badge(door,ink,0,1.36,0,1.25,2.37)
  for(const s of sides) block(door,SNOW,s*1.46,.74,0,.51,1.45,2.53)
  add(door,torus(1.46,.28,20,7,PI),SNOW,0,1.38,1.14)
  add(door,new THREE.CylinderGeometry(1.68,1.68,2.22,18,1,true,-H,PI),SNOW,0,1.39,0,-H)
  const bird=node(g,3.04,0,2.05,0,-.41)
  orb(bird,ink,0,1.26,0,1,1.21,.86,12)
  orb(bird,SNOW,0,1.23,.39,.82,1.02,.65)
  orb(bird,ink,0,2.64,0,1.03,.96,.94,12)
  for(const s of sides){
    orb(bird,GOLD,s*.5,.19,.37,.49,.19,.66)
    orb(bird,ink,s*1.06,1.55,0,.31,.86,.39).rotation.z=s*.58
    orb(bird,SNOW,s*.35,2.64,.73,.44,.52,.25)
    orb(bird,ink,s*.36,2.69,.97,.115)
  }
  add(bird,cone(.26,.66,8),GOLD,0,2.42,1.12,H)
  hoop(bird,silk,2.07,.85,.18)
}
function nest(g){
  add(g,lathe([[0,0],[2.91,0],[4.11,1.35],[0,1.35]],20),WOOD)
  for(let i=0;i<3;i++) hoop(g,i%2?WOOD:OAK,.39+i*.56,3.22+i*.38,.43,22)
  around(10,a=>leaf(node(g,0,1,0,0,a+.012*cos(a)),LIME,4.81,.85,2.44,2.83))
  for(const s of sides){
    const egg=node(g,s*2.22,2.44,0,0,0,-s*.29)
    orb(egg,IVORY,0,0,0,1.09,1.61,1.09,12)
    around(5,a=>orb(egg,LIME,.97*sin(a),.32,.97*cos(a),.25,.33,.25,6))
  }
  const p=node(g,0,0,.72)
  disc(p,IVORY,0,1.84,0,1.39,1.05)
  around(9,(a,i)=>add(node(p,0,0,0,0,a),cone(.58,1.14,4),IVORY,0,2.56+i*.007,1.11))
  orb(p,LIME,0,3.1,0,1.04,1.39,.91)
  orb(p,LIME,0,4.16,0,1.32,1.17,1.09,12)
  orb(p,LIME,0,3.89,.83,1.1,.68,.78)
  for(const s of sides){
    orb(p,NIGHT,s*.69,4.52,.89,.22,.32,.21)
    orb(p,IVORY,s*.72,4.63,1.05,.078)
    orb(p,NIGHT,s*.39,4.09,1.54,.096)
  }
  add(p,cyl(.61,1.04,.54,9),IVORY,0,5.18,0,0,0,-.21)
}
function cauldron(g){
  const p=node(g,-1.23,0,0)
  around(3,a=>orb(p,slate,sin(a)*1.65,.54,cos(a)*1.65,.54,.54,.54))
  add(p,lathe([[0,.49],[1.84,.49],[2.57,1.29],[2.87,2.35],[2.37,3.69],[2.16,3.69],[2,3],[0,3]],24),slate)
  hoop(p,GOLD,3.64,2.38,.23,24)
  hoop(p,GOLD,1.38,2.59,.11,24)
  for(const s of sides) add(p,torus(.71,.19,14,6),GOLD,s*2.81,2.59,0)
  disc(p,LAVA,0,3.43,0,2.32,.47,24)
  around(7,(a,i)=>orb(p,i%2?SUN:LAVA,sin(a)*1.53,3.62,cos(a)*1.53,.41+i*.03))
  path(p,LAVA,[[0,3.46,1.91],[0,3.89,2.51],[0,3.51,2.77],[0,2.16,2.89]],.42,.17)
  const imp=node(g,3.04,0,1.47,0,-.38)
  orb(imp,LAVA,0,1.68,0,1.31,1.48,1.23,12)
  for(const s of sides){
    orb(imp,slate,s*.61,.37,.29,.64,.37,.82)
    path(imp,GOLD,[[s*.71,2.41,0],[s*1.26,3,0],[s*1.11,3.94,0]],.41,.02)
    orb(imp,NIGHT,s*.48,1.83,1.07,.32,.46,.23)
    orb(imp,SUN,s*.47,1.96,1.26,.128)
  }
  path(imp,NIGHT,[[-.28,1.32,1.15],[0,1.21,1.19],[.28,1.32,1.15]],.053)
  path(imp,SUN,[[0,2.66,0],[-.34,3.58,0],[.46,4.72,0]],.72,.01)
}
function outpost(g){
  const p=node(g,-1.66,0,-.29,0,.14)
  block(p,NIGHT,0,1.49,0,4.19,2.94,3.57,.32)
  for(const y of [.29,2.66]) block(p,IVORY,0,y,0,4.39,.52,3.74,.14)
  for(const s of sides){
    block(p,IVORY,s*1.53,1.57,0,.39,3.14,3.81,.14)
    block(p,TURQ,0,1.48,s*1.79,2.44,1.43,.17)
    for(let i=-1;i<2;i++) block(p,NIGHT,.61*i,1.5,s*1.89,.34,.8,.12,.04).rotation.z=-.28
  }
  disc(p,IVORY,-1.29,4.35,-.42,.096,2.99,10)
  relief(p,silk,[[0,0],[2.74,-.23],[2.11,-.82],[2.74,-1.57],[0,-1.41]],.11,.04,-1.29,5.76,-.42)
  add(p,star(.51),IVORY,-.26,5,-.42)
  const a=node(g,2.47,0,.64,0,-.34)
  orb(a,TURQ,0,1.44,0,.98,1.24,.83,11)
  orb(a,TURQ,0,3.06,0,1.64,1.31,1.14,14)
  path(a,NIGHT,[[-.28,2.81,1.09],[0,2.69,1.09],[.28,2.81,1.09]],.052)
  hoop(a,IVORY,2.09,1,.23)
  for(const s of sides){
    orb(a,NIGHT,s*.74,3.08,.94,.45,.66,.27,10).rotation.z=-s*.37
    orb(a,IVORY,s*.66,3.31,1.19,.16)
    orb(a,IVORY,s*.54,.34,.24,.61,.34,.74)
    path(a,TURQ,[[s*.62,3.93,0],[s*1.17,4.92,0]],.13,.072)
    orb(a,CYAN,s*1.17,4.92,0,.29)
    path(a,TURQ,[[s*.67,1.81,0],[s*1.31,1.28,0],[s*1.83,1.86+s*.65,0]],.24,.19)
    orb(a,IVORY,s*1.83,1.86+s*.65,0,.34)
  }
}
for(const [era,draw] of Object.entries({
  grandpa:parlour,pirate:treasure,castle:banquet,viking:hearth,samurai:dojo,
  pharaoh:bast,atlantis:reef,ice:snowHouse,dino:nest,lava:cauldron,space:outpost
})) lands['nook_'+era]=['',draw]
