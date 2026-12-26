// Giardino e teatro delle schiuse. Unità in stud, salvo le coordinate sul vetro.
import {BufferGeometry, Float32BufferAttribute} from 'three'
import {PI,TAU,cos,sin,add,node,move,around,seeded,box,cyl,torus,octa,flat,
  lathe,shape,starShape,extrude,horn,paint,glass,glow,gem,GOLD,IVORY,NIGHT,
  LIGHT,CYAN,PINK,SUN,ICE,DEEP,WOOD,ROSE} from './kit.mjs'

const ERA='Era:FFFFFF', H=PI/2, sides=[-1,1], blue=paint('3843CF'), sky=gem('17CDFF'), pink=gem('FF368F')
const seq=(n,f)=>Array.from({length:n},(_,i)=>f(i))
const radial=(g,a,r,y=0)=>node(g,r*sin(a),y,r*cos(a),0,a)
const polar=(g,a)=>node(g,0,0,0,0,0,a)
const jewel=(g,c,x,y,z,w,h,d)=>add(g,octa(1),c,x,y,z,0,0,0,w,h,d)
const disc=(g,c,r,d,y,z,n=24)=>add(g,cyl(r,r,d,n),c,0,y,z,H)
const loop=(g,c,r,w,z,y=0,n=48)=>add(g,torus(r,w,n,6),c,0,y,z)
const plate=(g,c,p,z,d,b=0)=>add(g,extrude(shape(p),d,b),c,0,0,z)
const glint=(g,c,r,x,y,z)=>add(g,extrude(starShape(4,r,r*.32),.06,0),c,x,y,z)
function faces(g,c,t){
  const geo=new BufferGeometry()
  geo.setAttribute('position',new Float32BufferAttribute(t.flat(),3))
  geo.computeVertexNormals()
  add(g,geo,c)
}
// Fasce di un unico solido. Ogni anello può cambiare quota e raggio per vertice.
function bands(g,n,path){
  const groups=new Map(), val=(v,i)=>typeof v==='function'?v(i%n):v
  const at=([r,y],i)=>[val(r,i)*sin(i*TAU/n),val(y,i),val(r,i)*cos(i*TAU/n)]
  for(let j=1;j<path.length;j++) around(n,(_,i)=>{
    const row=path[j], c=val(row[2],i)
    if(!groups.has(c)) groups.set(c,[])
    const t=groups.get(c), a=at(path[j-1],i), b=at(path[j-1],i+1), d=at(row,i), e=at(row,i+1)
    if(path[j-1][0]) t.push(a,b,d)
    if(row[0]) t.push(d,b,e)
  })
  for(const [c,t] of groups) faces(g,c,t)
}
function lawn(g){
  const rnd=seeded(691), tiles=[[],[]], grass=[], flowers=[]
  for(let i=0;i<28;i++) for(let j=i%2;j<28;j+=2){
    const x=i*10-135,z=j*10-135, A=[x-5,0,z-5], B=[x-5,0,z+5], C=[x+5,0,z+5], D=[x+5,0,z-5]
    tiles[+(rnd()<.24)].push(A,B,C,A,C,D)
    // I ciuffi occupano gli scacchi verdi del terreno, tra quelli chiari.
    if(i===27||rnd()>.32) continue
    const u=x+8+rnd()*4,v=z-2+rnd()*4
    for(const k of sides){
      const blade=[[u,0,v],[u+k*1.5,0,v-1.5],[u+k*.22,0,v-1.45]]
      grass.push(...(k>0?blade:blade.reverse()))
    }
    if(rnd()<.31) around(4,a=>{
      const p=(s,t)=>[u+2+s*cos(a)-t*sin(a),0,v+1+t*cos(a)+s*sin(a)]
      flowers.push(p(0,0),p(.35,.29),p(1,0),p(0,0),p(1,0),p(.35,-.29))
    })
  }
  faces(g,paint('90F338'),tiles[0]); faces(g,paint('A0FC42'),tiles[1])
  faces(g,paint('B2FB48'),grass); faces(g,IVORY,flowers)
}
// Crepe con bordi rastremati
function split(g,path,w,y,c){
  const edge=(i,s)=>{
    const [x,z]=path[i], [a,b]=path[Math.max(0,i-1)], [u,v]=path[Math.min(path.length-1,i+1)]
    const k=w*s*(1-i/path.length)/Math.hypot(u-a,v-b)
    return [x-(v-b)*k,z+(u-a)*k]
  }
  const p=seq(path.length-1,i=>edge(i,1))
  add(g,extrude(shape([...p,path.at(-1),...seq(p.length,i=>edge(p.length-i-1,-1))]),.026,0),c,0,y,0,-H)
}
function crater(g){
  const rnd=seeded(23), lilac=paint('B19BEF')
  around(9,(_,i)=>{
    let a=(i+rnd()*.5)/9*TAU, d=4.6
    const p=[[cos(a)*d,sin(a)*d]]
    for(let j=0;j<4+i%3;j++){
      a+=(j%2?1:-1)*(.08+rnd()*.13); d+=1.5+rnd()*1.3
      p.push([cos(a)*d,sin(a)*d])
    }
    const [x,z]=p[2], b=a+(i%2?.7:-.7)
    const q=[p[2],[x+cos(b)*1.7,z+sin(b)*1.7],[x+cos(b+.3)*3.4,z+sin(b+.3)*3.4]]
    for(const [line,w,y] of [[p,.72,.03],[q,.35,.055]]){
      split(g,line,w,y,NIGHT); split(g,line,w*.48,y+.055,LIGHT)
    }
    const h=radial(g,H+(i+.5)*TAU/9,6.6,.365)
    const slab=node(h,0,0,0,-.32-rnd()*.2,i)
    bands(slab,5,[[0,-.31],[1.22,-.28,NIGHT],[1.16,.11,lilac],[.91,.275,IVORY],[0,.275,IVORY]])
    jewel(h,GOLD,0,.04,1.42,.35,.48,.56)
    jewel(h,lilac,.75,-.08,2.12,.48,.36,.68)
    // Il bordo interno si sbriciola in scaglie più piccole.
    const chip=node(h,-1.3,-.18,-.7,.25,i,-.21)
    bands(chip,4,[[0,-.23],[.79,-.23,NIGHT],[.65,.07,lilac],[.5,.23,IVORY],[0,.23,IVORY]])
    jewel(h,IVORY,1.36,-.19,-1.23,.57,.28,.83)
    jewel(h,lilac,1.98,-.28,-.19,.26,.19,.37)
    jewel(h,IVORY,-.45,-.24,2.33,.23,.22,.38)
    jewel(h,lilac,-1.47,-.27,1.72,.34,.19,.28)
  })
}
function arch(g){
  // Fascia ellittica smaltata su entrambi i lati.
  const curve=(r,h)=>seq(25,i=>[cos(i*PI/24)*r,sin(i*PI/24)*h,0])
  for(const [r,h,w,c] of [[24,9,.88,GOLD],[22.7,7.95,.91,NIGHT],[21.55,6.98,.36,GOLD]])
    add(g,horn(curve(r,h),()=>w,48,8),c,0,c===NIGHT?.062:0)
  for(const d of sides){
    const f=node(g); f.scale.x=d
    for(let j=0;j<4;j++){
      const h=node(f,3.2+j*2.55,8.65-j*.44,0,0,0,-j*.095)
      const wing=[[0,0],[1.2,2],[8.3-j*.56,5-j*.42],[6.6-j*.56,2.1],[4.5,.68]]
      plate(h,GOLD,wing,0,1.54-j*.34,.08)
      for(const s of sides) plate(h,IVORY,[[.76,.44],[1.48,1.68],[7.48-j*.56,4.35-j*.42],[6.2-j*.56,2.3],[4.4,1]],s*(.86-j*.17),.15)
    }
    for(let i=0;i<12;i++){
      const a=(i+1.26)*PI/29, h=node(f,22.8*cos(a),8*sin(a),0,0,0,Math.atan2(-8*cos(a),22.8*sin(a)))
      for(const s of sides) {
        if(i%3===0){
          jewel(h,GOLD,0,0,s*.81,1.36,1.52,.59)
          jewel(h,i%2?pink:sky,0,0,s*1.17,.86,1.03,.52)
        }else jewel(h,IVORY,0,0,s*.89,.52,.54,.22)
      }
    }
  }
  const sun=move(g,'spin','z',.04,0,0,9.4,0)
  disc(sun,GOLD,3.56,2.3,0,0,40)
  around(12,(a,i)=>{
    const h=polar(sun,a)
    jewel(h,i%2?SUN:GOLD,0,3.77,0,.94,i%2?1.25:2.23,1.05)
  })
  for(const s of sides){
    const h=node(g,0,9.4,0,0,s<0?PI:0)
    disc(h,NIGHT,3.07,.57,0,1.39,36)
    loop(h,GOLD,3.12,.2,1.64)
    around(12,(a,i)=>jewel(polar(h,a),i%3?SUN:CYAN,0,2.56,1.73,.12,i%3?.26:.43,.14))
    glint(h,GOLD,2.26,0,0,1.693)
    jewel(h,sky,0,0,1.84,.96,1.38,.82)
  }
}
export const places={lawn:['',lawn],crater:['',crater],arch:['',arch]}


function plinth(g){
  bands(g,48,[[0,-9],[6.56,-9,NIGHT],[7.15,-8.56,GOLD],[7.15,-8.08,blue],
    [6.77,-7.84,GOLD],[6.38,-7.65,IVORY],[6,-7.14,blue],[5.58,-5.5,NIGHT],
    [6.1,-3.9,blue],[6.41,-3.6,GOLD],[6.48,-3.37,CYAN],[7.05,-3,GOLD],
    [8.66,-2.22,blue],[9.63,-1.96,GOLD],[9.84,-1.72,GOLD],[9.6,-1.5,NIGHT],
    [9.6,-.56,NIGHT],[9.85,-.44,GOLD],[9.56,-.17,GOLD],[9.22,0,IVORY],
    [8.95,0,GOLD],[7.92,0,blue],[7.67,0,GOLD],[7.52,0,CYAN],[6.6,0,NIGHT],
    [6.46,0,GOLD],[4.1,0,blue],[3.94,0,CYAN],[0,0,NIGHT]])
  around(16,(a,i)=>{
    const h=radial(g,a,9.56,-1.06)
    jewel(h,GOLD,0,0,0,1.3,.92,.52)
    jewel(h,i%2?pink:sky,0,0,.32,.88,.64,.41)
    for(const d of sides) jewel(h,IVORY,d*1.59,0,-.08,.32,.31,.15)
    const f=radial(g,a,5.64,-5.61)
    jewel(f,GOLD,0,0,0,1.02,2.45,.74)
    jewel(f,blue,0,0,.32,.71,1.89,.52)
    jewel(f,i%2?CYAN:IVORY,0,0,.71,.35,1.03,.22)
    const top=radial(g,a,5.36,.04)
    jewel(top,i%2?IVORY:GOLD,0,0,0,.45,.075,1.08)
  })
  around(64,(a,i)=>add(radial(g,a,8.4,.026),box(i%4?.09:.22,.098,i%4?.46:.86),i%4?IVORY:SUN))
}
// Guscio a sedici spicchi. La frattura interpola il raggio dello stesso profilo.
const shell=[[0,0],[1.5,.33],[2.64,1],[3.38,1.83],[3.77,2.57],[4.01,3.43],[4.1,4.38],
  [4.04,5.25],[3.85,6.17],[3.53,7],[3.12,7.82],[2.51,8.62],[1.85,9.27],[1.02,9.78],[0,10]]
function egg(g){
  const amber=paint('FFAC30'), enamel=paint('5733C9')
  bands(g,16,shell.map(([r,y],j)=>[r,y,[null,GOLD,enamel,GOLD,amber,IVORY,enamel,enamel,enamel,IVORY,amber,GOLD,enamel,GOLD,amber][j]]))
  around(8,(a,i)=>{
    const h=radial(g,a,4.015,4.75)
    jewel(h,GOLD,0,0,-.03,1.09,1.41,.163)
    windowGem(h,amber,0,.059,.73,1,.106)
    jewel(h,IVORY,0,0,.135,.44,.78,.05)
    const f=radial(g,a+PI/8,4.04,4.65)
    jewel(f,IVORY,0,0,0,.34,.74,.15)
    jewel(node(radial(g,a,2.22,9),0,0,0,-.79),IVORY,0,0,0,.32,.44,.17)
    jewel(node(radial(g,a+PI/8,3.38,7.35),0,0,0,-.46),enamel,0,0,0,.29,.4,.12)
  })
}
function eggCracks(g){
  const rnd=seeded(189)
  function trace(p,w){
    const line=[]
    for(let j=1;j<p.length;j++){
      const [a,y]=p[j-1], [b,v]=p[j], n=Math.ceil(Math.max(Math.abs(b-a)*8,Math.abs(v-y)*2.2))
      for(let k=0;k<n;k++) line.push([a+(b-a)*k/n,y+(v-y)*k/n])
    }
    line.push(p.at(-1))
    const points=line.map(([a,y])=>{
      const j=shell.findIndex(q=>q[1]>=y), [r,h]=shell[j-1], [R,Y]=shell[j]
      const d=(r+(R-r)*(y-h)/(Y-h))*cos(PI/16)/cos((a+TAU*2+PI/16)%(PI/8)-PI/16)+.115
      return [d*sin(a),y,d*cos(a)]
    })
    add(g,horn(points,u=>w*(1-.94*u),line.length+1,3),glow('FFF3A0'))
  }
  const seams=seq(8,()=>4.58+(rnd()-.5)*1.32)
  around(8,(a,i)=>{
    const y=seams[i], d=i%2?-1:1
    const p=[[a,y],[a+.24,y+.58*d],[a+.34,y+.21*d],[a+.58,y+.84*d],[a+PI/4,seams[(i+1)%8]]]
    trace(p,.139)
    trace([p[1],[a+.17,y+1.23*d],[a+.35,y+1.59*d],[a+.26,d>0?8.34-rnd()*.29:1.98+rnd()*.14]],.12)
    trace([p[3],[a+.66,y+1.35*d],[a+.85,y+1.54*d]],.074)
  })
}
function drop(g){
  const honey=glass('FF9216')
  add(g,lathe([[0,-5.6],[1.43,-5.42],[2.7,-4.91],[3.67,-4.06],[4.37,-3.02],[4.78,-1.93],
    [4.89,-.82],[4.82,.18],[4.49,1.16],[3.92,2.22],[3.2,3.2],[2.27,4.13],[1.36,4.84],[.66,5.27],[0,5.6]],32),honey)
  // Riflessi sul vetro e bolle sospese nel miele.
  for(const a of [-.48,2.66]){
    const h=radial(g,a,0)
    add(h,horn([[0,.22,4.82],[-.12,1.22,4.5],[.03,2.35,3.92],[.46,3.19,3.18]],u=>.32*sin(PI*u)**.68,10,6),glow('FFF5B2'))
    jewel(h,IVORY,.05,-.57,4.9,.25,.37,.14)
    glint(h,IVORY,.54,1.45,1.49,4.04)
  }
  const rnd=seeded(30)
  around(13,(a,i)=>{
    const y=rnd()*6.4-3.6, r=.12+rnd()*.38
    const h=radial(g,a,3.74-y*y*.11,y)
    add(h,flat(lathe([[0,-r],[r*.86,-r*.53],[r,0],[r*.8,r*.56],[0,r]],8)),gem('FFCD35'))
    jewel(h,IVORY,-r*.37,r*.44,r*.73,r*.18,r*.26,r*.19)
  })
}
function thread(g){
  bands(g,7,[[0,0],[i=>i===3||i===4?.49:.45,0,glass('FFB040')],[.26,2,glass('FFB040')],[.16,13,glass('FFB040')],
    [.22,21,glass('FFB040')],[.35,24,glass('FFB040')],[0,24,glass('FFB040')]])
  jewel(g,SUN,0,9,.18,.066,7,.045)
}
function prism(g,deep){
  const body=deep?DEEP:ICE, shade=deep?blue:DEEP, lit=deep?CYAN:LIGHT
  bands(g,6,[[0,0],[.73,0,shade],[1.05,.56,body],[1.2,i=>i%2?2.42:2.94,i=>i%3?body:shade],
    [.73,i=>i%2?3.23:3.56,i=>i%2?body:lit],[0,4,body]])
  for(const d of sides) jewel(g,lit,0,1.9,d*1.135,.12,.78,.075)
}
function shard(g){
  const a=[-.58,-.58,.22], b=[.58,-.31,-.28], c=[-.22,.58,-.13], f=[.13,-.1,.58], r=[-.17,-.18,-.58]
  faces(g,ERA,[a,b,f,b,c,f,c,a,f,b,a,r,c,b,r,a,c,r])
}
function chunk(g){
  bands(g,8,[[0,-.85],[i=>i%2?.7:.85,i=>-.42+.13*sin(i*3),ERA],
    [i=>i%2?.87:.85,i=>.32+.13*cos(i*2),ERA],[0,.85,ERA]])
}
function kite(g){
  const rhomb=(w,y,h)=>[[0,y],[w,1.9],[0,h],[-w,1.9]]
  plate(g,ERA,rhomb(1.04,-.04,3.43),0,.13,.07)
  for(const d of sides){
    jewel(g,GOLD,0,1.86,.126*d,.8,1.36,.08)
    jewel(g,NIGHT,0,1.86,.165*d,.62,1.09,.067)
    jewel(g,LIGHT,0,1.86,.206*d,.33,.81,.044)
  }
}
function star(g){
  const points=seq(10,i=>{const r=i%2?.56:1.14;return [-sin(i*PI/5)*r,cos(i*PI/5)*r]})
  const t=[]
  for(const d of sides) around(10,(_,i)=>{
    const [x,y]=points[i], [u,v]=points[(i+d+10)%10]
    t.push([x,y,0],[u,v,0],[u*.83,v*.83,.116*d],[x,y,0],[u*.83,v*.83,.116*d],[x*.83,y*.83,.116*d],
      [x*.83,y*.83,.116*d],[u*.83,v*.83,.116*d],[0,0,.216*d])
  })
  faces(g,ERA,t)
  for(const d of sides) {
    jewel(g,GOLD,0,.04,.188*d,.52,.62,.05)
    jewel(g,CYAN,0,.04,.225*d,.24,.35,.025)
  }
}
function spark(g){
  const t=[]
  for(const d of sides) around(8,(a,i)=>{
    const v=j=>[sin(j*PI/4)*(j%2?.39:1),cos(j*PI/4)*(j%2?.39:1),0]
    t.push(v(i+d),v(i),[0,0,d])
  })
  faces(g,ERA,t)
}


function accretion(g){
  const violet=glow('763AFF'), peach=glow('FF9D35')
  // Quattro code di cometa con una seconda corrente più stretta.
  around(4,(a,i)=>{
    for(const [off,w,c] of [[0,.68,i%2?PINK:violet],[.76,.22,i%2?peach:CYAN],[1.11,.08,LIGHT]]){
      const path=seq(29,j=>{
        const u=j/28, b=a+4.06*u, r=2.45+(5.53-off)*u+off
        return [sin(b)*r,.02*sin(b*2),cos(b)*r]
      })
      add(g,horn(path,u=>w*sin(PI*u)**.74,33,6),c,0,0,0,0,0,0,1,.30,1)
    }
  })
  for(const [r,w,c] of [[2.47,.33,LIGHT],[2.88,.12,SUN],[7.63,.044,PINK]])
    add(g,torus(r,w,64,6),c,0,0,0,H,0,0,1,1,.47)
  around(44,(a,i)=>{
    const h=radial(g,a,6.7+sin(i*4)*.79), r=i%4?.092:.32
    add(h,extrude(starShape(4,r,r*.31),.052,0),i%3?LIGHT:SUN,0,.155,0,-H)
  })
}
function dial(g){
  const violet=paint('7227CD')
  bands(node(g,0,0,0,H),72,[[0,-.38,NIGHT],[8.52,-.38,NIGHT],[8.85,-.55,blue],[9.24,-.55,GOLD],[9.68,-.24,GOLD],
    [9.53,.07,GOLD],[9.03,.07,IVORY],[8.9,.07,GOLD],[8.86,-.07,blue],
    [6.86,-.07,blue],[6.74,-.07,CYAN],[6.56,-.07,GOLD],[5.86,-.07,NIGHT],
    [5.8,-.07,IVORY],[3.9,-.07,violet],[3.74,-.07,GOLD],[0,-.07,NIGHT]])
  loop(g,GOLD,9.36,.35,.117,0,72)
  around(60,(a,i)=>{
    if(i%5) add(polar(g,a),box(.106,.41,.16),IVORY,0,8.56,0)
  })
  around(12,(a,i)=>{
    const h=polar(g,a)
    // Le dodici sedi dei reperti hanno centro a 7.85.
    disc(h,GOLD,1.06,.29,7.85,.04,20)
    disc(h,NIGHT,.897,.12,7.85,.17,20)
    jewel(h,i%3?blue:violet,0,7.85,.235,.65,.7,.045)
    jewel(h,GOLD,0,4.92,.012,.54,1.71,.15)
    jewel(h,i%3?IVORY:CYAN,0,5.19,.104,.26,1.06,.086)
    const f=polar(h,PI/12)
    glint(f,IVORY,.34,0,6.19,-.046)
    jewel(f,i%2?PINK:CYAN,0,7.59,.045,.26,.56,.15)
    jewel(f,IVORY,0,4.54,.01,.115,.41,.11)
    jewel(h,i%2?blue:GOLD,0,1.96,.021,.52,1.59,.14)
    jewel(h,i%2?CYAN:IVORY,0,2.45,.128,.21,.72,.066)
  })
  loop(g,GOLD,1.17,.14,.09)
  disc(g,blue,1.11,.21,0,.063)
  glint(g,IVORY,.91,0,0,.18)
  // Rosone sul fondello
  loop(g,GOLD,8.23,.106,-.46)
  around(12,(a,i)=>{
    const h=polar(g,a)
    jewel(h,GOLD,0,4.6,-.382,.89,3.22,.122)
    jewel(h,i%2?blue:CYAN,0,4.6,-.455,.52,1.92,.096)
    glint(polar(h,PI/12),IVORY,.36,0,6.21,-.395)
  })
  glint(g,GOLD,1.68,0,0,-.399)
}
function hand(g,long){
  const w=long?.56:.67, h=long?7.08:4.98, y=long?5.51:3.52, c=long?GOLD:ROSE
  const p=[[0,-1.06],[.33,-.57],[.16,y-1.11],[w,y],[0,h],[-w,y],[-.16,y-1.11],[-.33,-.57]]
  plate(g,c,p,0,.12)
  jewel(g,NIGHT,0,y,.069,w*.77,1.04,.036)
  jewel(g,long?CYAN:PINK,0,y,.101,w*.46,.74,.039)
  jewel(g,IVORY,0,(y-1)/2,.06,.087,(y-1.26)/2,.041)
  if(long){
    disc(g,GOLD,.55,.36,0,-.02,12)
    disc(g,NIGHT,.412,.11,0,.131,12)
    jewel(g,CYAN,0,0,.18,.32,.34,.02)
  }else jewel(g,ROSE,0,0,-.03,.64,.68,.11)
}
// Un solo reticolo per la lente e i tre lampi. Ciascun bordo si accende una volta.
const hit=[.08,.05], radii=[0,.17,.42,.8,1.4,2.5]
const net=(()=>{
  const rnd=seeded(77), angles=seq(10,i=>(i+(rnd()-.5)*.6)*TAU/10)
  return radii.map((r,k)=>angles.map((a,i)=>{
    const d=r*(.84+rnd()*.32), b=a+k%2*.12
    return [hit[0]+d*cos(b),hit[1]+d*sin(b)]
  }))
})()
function cells(fn){
  for(let k=0;k<5;k++) around(10,(_,i)=>{
    const j=(i+1)%10
    fn(k,net[k][i],net[k+1][i],net[k+1][j],net[k][j])
  })
}
function pane(g){
  cells((k,a,b,c,d)=>{
    const p=k?[a,b,c,d]:[a,b,c], n=p.length
    const mid=[0,1].map(j=>p.reduce((s,q)=>s+q[j]/n,0))
    const edge=p.map(q=>[...q,0]), t=[]
    for(const sign of sides){
      const inset=p.map(([x,y])=>[x*.972+mid[0]*.028,y*.972+mid[1]*.028,sign*.01])
      for(let i=0;i<n;i++){
        const j=(i+sign+n)%n
        t.push(edge[i],edge[j],inset[i],inset[i],edge[j],inset[j])
      }
      for(let j=1;j<n-1;j++) t.push(inset[0],inset[sign>0?j:j+1],inset[sign>0?j+1:j])
    }
    faces(move(g,'still','y',0,0),ERA,t)
  })
}
const cracks=(from,to)=>['',g=>{
  cells((k,a,b,c)=>{
    if(k<from||k>=to)return
    for(const [p,q,scale] of [[a,b,1],[b,c,.62]]){
      const [x,y]=p, [u,v]=q, len=Math.hypot(u-x,v-y), w=(.005+k*.001)*scale
      const h=node(g,x,y,0,0,0,Math.atan2(v-y,u-x))
      const z=.004+k*.001
      // Profilo continuo con un riflesso freddo sul bordo.
      const t=[], cold=[]
      for(const s of sides){
        const A=[0,0,s*z], B=[len,0,s*z]
        const C=[0,w*(s>0?.81:-1.6),0], D=[len,w*(s>0?.56:-1.1),0]
        const E=[0,w*(s>0?-1.6:.81),0], F=[len,w*(s>0?-1.1:.56),0]
        t.push(A,B,C,B,D,C)
        const bevel=s>0&&scale===1?cold:t
        bevel.push(A,E,B,E,F,B)
      }
      faces(h,LIGHT,t)
      if(cold.length) faces(h,CYAN,cold)
    }
  })
}]
// Finestre incastonate nella parete, con una sola cuspide verso l’esterno.
function windowGem(g,c,y,z,w,h,d){
  const t=[]
  around(4,a=>t.push([w*cos(a),y+h*sin(a),z],[w*cos(a+H),y+h*sin(a+H),z],[0,y,z+d]))
  faces(g,c,t)
}
function house(g){
  const h=node(g,0,0,0,0,PI/4)
  const sq=(r,y,c)=>[r*Math.SQRT2,y,c]
  bands(h,4,[[0,0],sq(.84,0,WOOD),sq(.84,.19,WOOD),sq(.75,.29,GOLD),sq(.75,1.76,IVORY),
    sq(1.03,1.86,GOLD),sq(.61,2.32,ERA),sq(.16,2.96,ERA),[0,3.15,GOLD]])
  for(const d of sides){
    const f=node(g,0,0,0,0,d<0?PI:0)
    plate(f,WOOD,[[-.24,.14],[.24,.14],[.24,.78],[0,1],[-.24,.78]],.76,.11)
    windowGem(node(g,0,0,0,0,d*H),SUN,1.06,.75,.32,.47,.074)
    for(const x of sides) windowGem(node(f,x*.41),SUN,1.32,.75,.23,.34,.094)
  }
}
function tower(g){
  const h=node(g); h.scale.x=.955
  bands(h,8,[[0,0],[.89,0,GOLD],[.72,.32,GOLD],[.66,2.22,IVORY],
    [.87,2.51,GOLD],[.87,2.93,blue],[1.1,3.09,GOLD],[.5,3.63,ERA],[0,4.6,ERA]])
  around(4,a=>{
    const f=radial(h,a,0)
    windowGem(f,SUN,1.61,.645,.27,.58,.17)
    windowGem(f,IVORY,2.72,.84,.21,.19,.095)
  })
}
function pine(g){
  const mint=paint('39EC85'), jade=paint('00B481'), lime=paint('B7FF40')
  add(g,cyl(.12,.21,.66,5),WOOD,0,.33)
  around(7,a=>windowGem(radial(g,a,0),IVORY,1.65,.338,.105,.135,.136))
  bands(g,7,[[0,.46],[.78,i=>.5+.11*(i%2),jade],[.46,1.02,jade],[.63,1,mint],
    [.28,1.59,mint],[.48,1.5,lime],[0,2.55,lime]])
}
function town(g){
  const grass=paint('70ED43'), lime=paint('A6FA42'), sand=paint('FFCD69')
  bands(g,36,[[0,-1.02],[45,-1.02,grass],[46,-.58,grass],[46,-.02,lime],[39,-.02,lime],[0,-.02,grass]])
  bands(g,18,[[0,-.08],[10.6,-.08,sand],[10.6,.07,sand],[9.85,.07,IVORY],[0,.07,sand]])
  around(6,a=>{
    const h=radial(g,a,0)
    plate(node(h,0,.001,0,-H),sand,[[-2,-10.22],[2,-10.22],[2,-38],[0,-40],[-2,-38]],0,.082)
    for(const d of sides) add(h,box(.37,.084,27),IVORY,d*2.18,.002,24)
    for(let j=0;j<4;j++) jewel(h,IVORY,0,.026,15+6*j,.68,.044,1.37)
    jewel(h,lime,14,-.046,23,8,.102,11)
  })
}
function fissures(g){
  around(11,(a,i)=>{
    const L=11+i*7%5*2, s=i%2?1:-1, h=node(g,0,0,0,0,a)
    const p=[[4,-.4],[6,.28],[4+L*.36,-.79*s],[4+L*.53,.74*s],[4+L*.74,-.37*s],[4+L,0]]
    // I due lembi scendono fino al piano del terreno.
    const v=(j,s)=>[p[j][0],s?.06:.14,-p[j][1]+s*(5-j)*.114]
    for(const side of sides){
      const t=[]
      for(let j=0;j<5;j++){
        const A=v(j,side),B=v(j,0),C=v(j+1,side),D=v(j+1,0)
        t.push(A,C,B)
        if(j<4)t.push(C,D,B)
      }
      faces(h,side>0?glow('FF9316'):SUN,side>0?t:t.reverse())
    }
    const [x,z]=p[3]
    const fork=[[x,.111,-z],[x+1.4,.113,-z-1.59*s],[x+.47,.111,-z],[x+1.85,.082,-z-3*s]]
    const [u,b,c,d]=fork
    faces(h,glow('FF9316'),s>0?[u,c,b,c,d,b]:[b,c,u,b,d,c])
  })
}
export const stage={
  plinth:['',plinth],egg:['',egg],egg_cracks:['',eggCracks],drop:['',drop],thread:['',thread],
  crystal:['',g=>prism(g,false)],crystal_deep:['',g=>prism(g,true)],shard:['',shard],chunk:['',chunk],
  kite:['',kite],star:['',star],spark:['',spark],accretion:['',accretion],dial:['',dial],
  hand_long:['',g=>hand(g,true)],hand_short:['',g=>hand(g,false)],pane:['',pane],
  cracks_1:cracks(0,1),cracks_2:cracks(1,3),cracks_3:cracks(3,5),
  house:['',house],tower:['',tower],pine:['',pine],town:['',town],fissures:['',fissures]
}
