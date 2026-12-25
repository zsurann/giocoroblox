// Galleria del tempo. Coordinate in stud, fronte verso +Z.
import {BufferGeometry, Float32BufferAttribute} from 'three'
import {PI,TAU,sin,cos,add,node,move,around,box,cyl,torus,octa,rock,
  shape,extrude,paint,gem,glow,glass,metal,GOLD,IVORY,SILVER,ICE,DEEP,CYAN,SUN,LIGHT,PINK} from './kit.mjs'

const H=PI/2, signs=[-1,1], ink=paint('303071'), sky=gem('28CFFF')
const radial=(g,a,r=0,y=0)=>node(g,r*sin(a),y,r*cos(a),0,a)
const point=(r,y,a)=>[r*sin(a),y,r*cos(a)]
function facets(g,c,tri){
  const geo=new BufferGeometry()
  geo.setAttribute('position',new Float32BufferAttribute(tri.flat(),3))
  geo.computeVertexNormals()
  return add(g,geo,c)
}
// Un solo contorno continuo, anche sugli intarsi orizzontali.
// Il colore di ogni vertice del profilo indica la fascia che vi termina.
function turn(g,n,path){
  const bands=new Map()
  for(let i=1;i<path.length;i++){
    const [r,y]=path[i-1], [R,Y,c]=path[i]
    if(!bands.has(c)) bands.set(c,[])
    const t=bands.get(c)
    const v=(k,h,j)=>point(typeof k==='function'?k(j%n):k,h,j*TAU/n)
    around(n,(_,j)=>{
      const A=v(r,y,j), B=v(r,y,j+1), C=v(R,Y,j+1), D=v(R,Y,j)
      if(r)t.push(A,B,C)
      if(R)t.push(A,C,D)
    })
  }
  for(const [c,t] of bands)facets(g,c,t)
}
function spark(g,c,x,y,z,r,n=4,depth=.22*r,inner=.36){
  const t=[], h=node(g,x,y,z)
  const tip=i=>{const a=i*PI/n,k=i%2?r*inner:r;return [sin(a)*k,cos(a)*k,0]}
  for(let i=0;i<n*2;i++)t.push(tip(i+1),tip(i),[0,0,depth],tip(i),tip(i+1),[0,0,-depth])
  facets(h,c,t)
  return h
}
const jewel=(g,c,x,y,z,w,h,d)=>add(g,octa(1),c,x,y,z,0,0,0,w,h,d)
function plain(g){
  turn(g,24,[[0,0],[3.55,0,GOLD],[3.77,.105,GOLD],[3.77,.21,IVORY],[3.6,.32,IVORY],
    [3.57,.41,GOLD],[3.13,.48,IVORY],[2.96,.64,GOLD],[2.96,1.08,ink],
    [3.32,1.22,GOLD],[3.6,1.26,IVORY],[3.76,1.38,GOLD],[3.79,1.51,IVORY],
    [3.68,1.63,GOLD],[3.5,1.7,GOLD],[3.36,1.7,IVORY],[3.27,1.7,ink],
    [j=>j%3?3.21:2.79,1.7,GOLD],[0,1.7,IVORY]])
  around(4,a=>{
    const h=radial(g,a,3.34,.86)
    add(h,cyl(.59,.59,.34,12),GOLD,0,0,0,H)
    add(h,cyl(.473,.473,.09,12),IVORY,0,0,.182,H)
    for(const s of signs){
      const hand=node(h,0,0,.245,0,0,s*.81)
      jewel(hand,ink,0,.16,0,.067,s>0?.175:.24,.042)
      for(let j=0;j<2;j++)jewel(h,GOLD,s*(.74+j*.25),.1-j*.16,-.21,.33-j*.05,.095,.18).rotation.z=s*.23
    }
    jewel(h,GOLD,0,0,.26,.1,.1,.08)
    spark(radial(g,a+PI/4),IVORY,0,.86,3.015,.346)
  })
}
function amber(g){
  const honey=gem('FF7615'), maple=paint('B63A19'), lemon=glow('FFF47A')
  turn(g,24,[[0,0],[3.55,0,maple],[3.83,.12,GOLD],[3.83,.26,GOLD],[3.65,.34,maple],
    [3.31,.48,honey],[3.26,.58,GOLD],[3.26,1.52,honey],[3.68,1.64,maple],
    [3.8,1.86,honey],[3.82,2,GOLD],[3.66,2.1,GOLD],[3.48,2.1,maple],
    [j=>j%2?3.39:3.09,2.1,lemon],[0,2.1,honey]])
  // Gocce di resina e coppie di foglie fossili a nervatura chiara.
  around(12,(a,i)=>{
    const l=.48+(i*5%7)*.137,h=radial(g,a,3.62,1.86)
    turn(h,5,[[0,-l],[.17,-l+.07,honey],[.2,-l+.24,honey],[.137,-l*.56,honey],
      [.31,-.14,honey],[.28,0,honey],[0,0,honey]])
    jewel(h,lemon,-.056,-l+.18,.185,.065,.115,.065)
    const f=radial(g,a+PI/12,3.23,1.04)
    for(const s of signs){
      const leaf=node(f,-.12,-.3,.012,0,0,-s*.73,s>0?1:.75)
      jewel(leaf,maple,0,.42,0,.208,.52,.13)
      jewel(leaf,lemon,0,.36,.115,.024,.35,.022)
    }
    add(f,octa(.099),lemon,.46,-.24,.021)
    jewel(f,lemon,-.48,.27,.022,.09,.09,.09)
    jewel(f,lemon,.52,.13,.029,.047,.058,.06)
  })
}
function geode(g){
  const blue=paint('3443B4')
  turn(g,24,[[0,0],[3.1,0,blue],[3.51,.16,SILVER],[3.48,.35,SILVER],[2.8,.52,DEEP],
    [2.58,1.64,blue],[3.5,1.97,DEEP],[3.65,2.12,SILVER],[3.65,2.24,blue],
    [3.56,2.4,SILVER],[3.28,2.4,ICE],[3.16,2.4,DEEP],[3.09,2.4,LIGHT],[j=>j%2?2.99:2.23,2.4,ICE],[j=>j%2?2.89:2.11,2.4,LIGHT],[0,2.4,ICE]])
  around(12,(a,i)=>{
    const h=radial(g,a,2.85-.08*sin(a)**3,.17)
    for(const [x,r,l,t,c] of [[0,.53,i%2?2.34:2.17,.46-.12*sin(a)**3-.05*sin(a)**2,DEEP],[-.49,.32,1.45,.69,ICE],[.46,.29,1.13,.78,DEEP]]){
      const f=node(h,x,0,0,t,0,-x*.54)
      around(5,(b,j)=>{
        const p=k=>point(r*.72,0,k), q=k=>point(r,l*.69,k), d=b+TAU/5
        facets(f,j===1?ICE:c,[p(b),p(d),q(b),q(b),p(d),q(d),p(d),p(b),[0,0,0]])
        facets(f,j%2?ICE:LIGHT,[q(b),q(d),[0,l,0]])
      },.27)
    }
    jewel(h,DEEP,0,2.04,.76,.22,.29,.16)
    spark(h,LIGHT,0,2.06,.885,.124,4,.05)
  })
}
function cosmic(g){
  const night=paint('272065'), nebula=paint('7641DA')
  turn(g,28,[[0,0],[3.36,0,night],[3.79,.14,nebula],[3.8,.25,CYAN],[3.54,.43,night],
    [2.86,.49,nebula],[2,.53,night],[.65,.56,nebula],[.4,1.39,PINK],[.65,2.24,CYAN],
    [2.64,2.27,night],[3.4,2.44,nebula],[3.7,2.57,night],[3.7,2.7,PINK],[3.55,2.8,nebula]])
  // Tre bracci a spirale tassellano il piatto, senza decalcomanie sovrapposte.
  const cell=(i,k)=>point(.31+k*.36,2.8,i*TAU/28+(9-k)*.26)
  around(28,(_,i)=>{
    const t=[]
    for(let k=0;k<9;k++) t.push(cell(i,k),cell(i+1,k),cell(i+1,k+1),cell(i,k),cell(i+1,k+1),cell(i,k+1))
    facets(g,[CYAN,nebula,nebula,night,night,night,PINK,nebula,night,night][i%10],t.reverse())
    facets(g,CYAN,[[0,2.8,0],cell(i,0),cell(i+1,0)])
  })
  for(const [y,r,p,c] of [[1,2.46,0,CYAN],[1.79,2.15,2,PINK]]){
    const b=move(g,'bob','y',.1,.3,0,y,0,p)
    const tone=p?nebula:CYAN
    turn(b,13,[[0,-.26],[r*.77,-.21,tone],[r,-.07,tone],[r,.045,c],[r*.73,.19,tone],[0,.22,tone]])
    around(6,(a,i)=>spark(radial(b,a+p),c,0,.01,r+.35,i%2?.16:.32))
  }
  for(const [rate,tilt,r,c,m] of [[.22,.16,4.08,CYAN,PINK],[-.15,-.2,4.39,PINK,CYAN]]){
    const h=move(g,'spin','y',rate,0,0,1.4)
    h.rotation.z=tilt
    add(h,torus(r,.047,32,3),c,0,0,0,H)
    const planet=radial(h,rate>0?1.19:0,r)
    add(planet,rock(.37,0),m)
    add(planet,torus(.46,.054,12,3),c,0,0,0,H+.22,0,.4)
    add(radial(h,rate>0?-H:PI,r),rock(.24,0),m)
    around(3,a=>spark(radial(h,a+.56),m,0,0,r,.19))
  }
}
function paradox(g){
  const black=paint('191430'), magenta=glow('FF2295')
  const lo=move(g,'spin','y',-.05,0), hi=move(g,'spin','y',.06,0,0,2.95)
  turn(lo,4,[[0,.005],[3.85,.005,black],[4.23,.13,magenta],[4.01,.34,black],[3.57,.37,magenta],
    [3.29,.49,black],[2.9,.49,CYAN],[2.64,.55,black],[0,.55,magenta]])
  turn(hi,4,[[0,-.28],[2.86,-.28,magenta],[3.67,-.18,black],[3.93,-.13,CYAN],
    [4.3,.12,black],[4.3,.23,CYAN],[4.15,.335,black],[3.84,.335,magenta],[3.64,.335,black],
    [3.48,.335,CYAN],[2.79,.335,black],[2.71,.335,magenta],[1.54,.335,black],[1.33,.335,CYAN],[1.13,.335,black],[.58,.335,magenta],[.45,.335,black],[0,.335,CYAN]])
  // Due scale controrotanti su raggi distinti, con schegge sospese.
  for(const k of [0,1]){
    const h=move(g,'spin','y',k?.16:-.16,0), c=k?CYAN:magenta
    const count=k?16:10, r=k?2.97:1.43, w=k?.94:.74
    around(count,(a,i)=>{
      const u=(i%(count/2))/(count/2-1), f=radial(h,a,r,1+u*1.18)
      const step=node(f,0,0,0,0,-a)
      if(i%4===2)step.rotation.z=.38
      step.rotation.y+=.12*sin(i*2.4)
      add(step,box(w,.57,w),black)
      add(step,box(w+.04,.108,w+.04),c,0,.324)
      if(k)add(step,box(w*.74,.09,w*.74),c,0,-.31)
      else jewel(step,c,0,0,w/2,.21,.21,.05)
      if(k && i%4!==1){
        const shard=node(f,0,1.27-2.5*u,.73,.68,a,.78)
        add(shard,box(.51,.51,.51),c)
        add(shard,box(.24,.24,.24),black,.38,.36,0)
      }
    },k?0:.31)
  }
  around(4,a=>{
    const f=radial(hi,a+PI/4,2.93)
    for(let i=-1;i<=1;i++)jewel(f,magenta,i*.61,.014,.02,.25,.21,.16)
  })
}
function flute(g,n,y,Y,r,R){
  around(n,a=>{
    const v=(k,l)=>point((l?R:r)*(k===2?.84:1),l?Y:y,a+[0,.24,.62,1][k]*TAU/n)
    for(let k=0;k<3;k++)facets(g,IVORY,[v(k,0),v(k+1,0),v(k,1),v(k,1),v(k+1,0),v(k+1,1)])
  })
}
function column(g){
  add(g,box(4.24,.57,4.24),IVORY,0,.285)
  add(g,box(4.39,.17,4.39),GOLD,0,.57)
  turn(g,12,[[2.01,.61],[1.99,.88,IVORY],[1.62,1.2,IVORY],[1.77,1.34,GOLD],
    [1.7,1.54,GOLD],[1.33,1.68,IVORY],[1.47,1.97,GOLD],[1.06,1.97,GOLD]])
  flute(g,12,1.89,13.22,1.43,1.2)
  turn(g,12,[[.98,12.81],[1.35,12.81,GOLD],[1.4,13.03,GOLD],[1.26,13.12,IVORY],
    [1.52,13.51,IVORY],[1.88,13.98,GOLD],[1.8,14.89,IVORY]])
  add(g,box(4.38,.24,4.38),GOLD,0,14.95)
  add(g,box(4.4,.66,4.4),IVORY,0,15.37)
  around(4,a=>{
    const f=radial(g,a)
    for(let i=-1;i<=1;i++)jewel(f,GOLD,i*1.12,.29,2.12,.29,.21,.08)
    spark(f,GOLD,0,14.25,1.86,.67)
    const h=radial(g,a+PI/4,1.99,14.12)
    add(h,cyl(.76,.76,.56,10),GOLD,0,0,0,H)
    const spiral=(i,d)=>{
      const u=i/16,b=TAU*1.27*u,r=.098+.55*u+d*.082
      return [r*cos(b),r*sin(b),.299]
    }
    const t=[]
    for(let i=0;i<16;i++){
      const p=spiral(i,1),q=spiral(i+1,1),r=spiral(i+1,-1),v=spiral(i,-1)
      t.push(p,q,r,p,r,v)
    }
    facets(h,IVORY,t)
  })
}
function banner(g){
  const era='Era:FFFFFF'
  add(g,cyl(.128,.128,6.45,8),GOLD,0,0,0,0,0,H)
  for(const s of signs){
    jewel(g,GOLD,s*3.16,0,0,.4,.34,.34)
    add(g,cyl(.23,.23,.16,6),ink,s*2.86,0,0,0,0,H)
  }
  const xs=[-2.6,-2.4,-2,-1.63,-1.19,-.7,0,.7,1.19,1.63,2,2.4,2.6]
  const fold=[-.09,.02,.23,-.26,.064,-.04,.05,-.04,.064,-.25,.22,.04,-.09]
  function vertex(i,j,s){
    const x=xs[i], hem=-9.06+Math.abs(x)*.78
    const y=[0,-.59-.14*cos(x*4),-4.1,hem+.46,hem+.21,hem][j]
    return [x,y,fold[i]*[.24,.94,.36,1,1,1][j]+.05*s]
  }
  for(const s of signs){
    const quad=(c,a,b,d,e)=>facets(g,c,s>0?[a,b,d,a,d,e]:[a,d,b,a,e,d])
    for(let i=0;i<12;i++){
      const v=(j,k=0)=>vertex(i+k,j,s)
      for(let j=0;j<5;j++)quad(!i||i===11||j===4?GOLD:j===3?ink:era,v(j),v(j+1),v(j+1,1),v(j,1))
      if(s===1)quad(GOLD,v(5),vertex(i,5,-s),vertex(i+1,5,-s),v(5,1))
    }
    const edge=s>0?12:0
    for(let j=0;j<5;j++){
      const v=(k,d)=>vertex(edge,k,d)
      quad(GOLD,v(j,1),v(j+1,1),v(j+1,-1),v(j,-1))
    }
    const f=radial(g,s>0?0:PI)
    jewel(f,ink,0,-3.71,.182,1.87,2.49,.093)
    spark(f,GOLD,0,-3.64,.28,1.56,5,.087,.49)
    spark(f,SUN,0,-3.64,.346,.66,4,.026)
    for(const y of [-1.04,-6.48,-7.37])spark(f,GOLD,0,y,.079,.35,4,.112)
    for(let i=1;i<8;i++){
      const x=i*.307
      jewel(g,GOLD,s*x,-9.11+x*.78,0,.13,.45,.116)
    }
  }
  jewel(g,GOLD,0,-9.28,0,.23,.46,.21)
}
function finial(g){
  turn(g,14,[[0,0],[1.49,0,GOLD],[1.5,.22,GOLD],[1.32,.37,GOLD],[.91,.46,GOLD],
    [.57,.78,GOLD],[.4,1.29,GOLD],[.64,1.48,GOLD],[.69,1.63,GOLD],[.37,1.88,GOLD],[0,2.61,GOLD]])
  around(8,a=>jewel(radial(g,a),GOLD,0,1.88,.51,.175,.52,.16).rotation.x=.42)
  const h=move(g,'spin','y',.12,0,0,3.6)
  spark(h,metal('FFE171'),0,0,0,2,5,.78,.48)
  add(g,torus(1.23,.08,18,4),GOLD,0,3.58)
}
function beam(g){
  for(const [w,y,h,c] of [[3.86,.77,1.54,IVORY],[4.28,.21,.27,GOLD],[4.14,.46,.26,ink],
    [4.36,1.51,.17,GOLD],[4.7,1.87,.58,IVORY],[5.1,2.31,.38,GOLD]])
    add(g,box(13-.024*(5.1-w),h,w),c,0,y)
  for(const s of signs){
    const f=radial(g,s===1?0:PI)
    for(let i=-4;i<=4;i++){
      if(!i)continue
      const h=node(f,i*1.435,0,0,0,H)
      add(h,extrude(shape([[-1.88,.52],[-2.05,.52],[-2.24,1.04],[-2.43,1.21],[-2.43,1.63],[-1.88,1.63]]),.57,0),IVORY)
      jewel(f,GOLD,i*1.435,1.32,2.43,.2,.23,.086)
      if(Math.abs(i)>1)spark(f,GOLD,i*1.435-Math.sign(i)*.72,1,1.955,.38)
    }
    for(const d of signs)jewel(f,GOLD,d*1.17,1.91,2.35,.18,.24,.067)
    jewel(f,GOLD,0,1.24,2.24,1.22,1.21,.26)
    jewel(f,ink,0,1.24,2.39,.95,.94,.12)
    jewel(f,sky,0,1.24,2.47,.67,.74,.085)
  }
}
function rotunda(g){
  const pane=glass('84EDFF')
  turn(g,40,[[0,0],[10.58,0,IVORY],[10.7,.15,GOLD],[10.7,.49,IVORY],[10.59,.7,GOLD],
    [9.62,.7,IVORY],[9.6,1.19,IVORY],[9.54,1.4,GOLD],[8.63,1.4,IVORY],[8.63,1.9,ink],
    [8.6,2.1,GOLD],[6.13,2.1,IVORY],[5.92,2.1,GOLD],[5.51,2.1,ink],[5.37,2.1,GOLD]])
  // Rosone a filo pavimento.
  around(40,(a,i)=>{
    const b=a+TAU/40, v=(j,u)=>point(j%5===0?5.12:j%5===2||j%5===3?2.49:2.16,2.1,u)
    const p=v(i,a),q=v(i+1,b),x=point(5.37,2.1,a),y=point(5.37,2.1,b)
    facets(g,IVORY,[p,x,y,p,y,q])
    facets(g,[GOLD,sky,ink,sky,ink][i%5],[[0,2.1,0],p,q])
  })
  around(8,a=>{
    const h=radial(g,a,7.4,2.1)
    add(h,box(1.9,.49,1.9),IVORY,0,.24)
    turn(h,8,[[.92,.47],[.96,.64,GOLD],[.74,.84,ink],[.7,1.08,GOLD],[.51,1.08,GOLD]])
    flute(h,8,.96,9.48,.645,.56)
    turn(h,8,[[.45,9.25],[.71,9.25,GOLD],[.71,9.46,GOLD],[.62,9.56,ink],
      [1.03,10.19,IVORY],[1.08,10.47,GOLD],[1.06,10.85,ink]])
    jewel(h,sky,0,9.98,.91,.29,.49,.18)
    // Arco tra i capitelli sopra il passaggio.
    const f=radial(g,a+PI/8,7.4*cos(PI/8))
    const p=i=>[2.78*cos(i*PI/6),11.95+1.27*sin(i*PI/6),0]
    for(let i=0;i<6;i++){
      const [x,y]=p(i),[X,Y]=p(i+1)
      add(f,box(Math.hypot(X-x,Y-y)+.05,.26,.52+.014*i),GOLD,(x+X)/2,(y+Y)/2,0,0,0,Math.atan2(Y-y,X-x))
    }
  })
  turn(g,32,[[6.31,12.97],[8.68,12.97,GOLD],[8.79,13.23,GOLD],[8.68,13.42,IVORY],
    [8.68,14.13,ink],[9.18,14.24,GOLD],[9.3,14.53,IVORY],[9.3,14.76,GOLD],
    [7.62,14.87,IVORY],[6.31,14.87,ink],[6.31,12.97,IVORY]])
  around(16,(a,i)=>{
    const h=radial(g,a)
    jewel(h,GOLD,0,13.78,8.8,.75,.79,.3)
    jewel(h,sky,0,13.78,9.04,.45,.54,.18)
    for(const s of signs)spark(h,IVORY,s*1.12,13.79,8.61,.31)
    if(i%2===0){
      turn(radial(g,a,8.45,14.8),6,[[.46,0],[.26,.6,GOLD],[0,1.58,GOLD]])
      jewel(h,sky,0,15.55,8.45,.26,.45,.26)
    }
  })
  const roof=[[7.68,14.8],[7.42,16.03],[6.84,17.21],[5.93,18.36],[4.72,19.36],[3.31,20.07],[2.28,20.37]]
  turn(g,32,roof.map(([r,y],i)=>[r,y,i<3?ink:sky]))
  turn(g,32,roof.map(([r,y])=>[r-.13,y,sky]).reverse())
  around(16,a=>{
    const h=radial(g,a)
    for(let j=1;j<roof.length;j++){
      const [r,y]=roof[j-1],[R,Y]=roof[j]
      add(h,box(.28-.012*j,Math.hypot(r-R,Y-y)+.06,.32),GOLD,0,(y+Y)/2,(r+R)/2,Math.atan2(R-r,Y-y))
    }
    const f=radial(g,a+PI/16)
    spark(f,GOLD,0,16.16,7.36,.93,4,.21).rotation.x=-.39
    jewel(f,IVORY,0,16.16,7.55,.23,.36,.12)
  })
  turn(g,32,[[6.91,17.11],[7.04,17.21,GOLD],[6.88,17.36,GOLD],[6.66,17.36,GOLD]])
  turn(g,16,[[2,20.21],[2.53,20.21,GOLD],[2.61,20.53,GOLD],[2.24,20.72,ink],
    [2.24,21.41,pane],[2.39,21.43,GOLD],[2.34,21.62,GOLD],[1.46,22.03,sky],
    [.59,22.24,ink],[.45,22.63,GOLD],[0,22.96,GOLD]])
  around(8,a=>add(radial(g,a,2.23,21.06),box(.19,.78,.22),GOLD))
  const top=move(g,'spin','y',.1,0,0,24)
  spark(top,SUN,0,0,0,1.86,5,.53,.48)
  turn(g,16,[[1.94,2.07],[1.94,2.33,GOLD],[1.45,2.59,IVORY],[.93,3.04,ink],
    [.88,3.91,IVORY],[1.56,4.23,GOLD],[1.54,4.49,ink],[0,4.49,sky]])
  const m=move(g,'spin','y',-.08,0,0,7.5), ruby=glow('FF539A')
  add(m,torus(2.97,.155,28,3),GOLD)
  add(m,torus(2.48,.115,24,3),GOLD,0,0,0,H+.31,0,.39)
  around(8,(a,i)=>{
    const h=node(m,0,0,0,0,0,a)
    jewel(h,GOLD,0,2.97,0,.32,.64,.3)
    if(i%2===0)jewel(h,ruby,0,2.98,.22,.19,.31,.16)
  })
  turn(m,8,[[0,-1.92],[1.26,.21,ruby],[1.28,.32,GOLD],[.72,1.32,ruby],[0,1.92,ruby]])
  around(4,a=>spark(radial(m,a),GOLD,0,.31,1.3,.47))
}

export const hall={
  pedestal_plain:['',plain],pedestal_amber:['',amber],pedestal_crystal:['',geode],
  pedestal_cosmic:['',cosmic],pedestal_paradox:['',paradox],
  column:['',column],banner:['',banner],finial:['',finial],beam:['',beam],rotunda:['',rotunda]
}
