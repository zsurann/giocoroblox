import * as THREE from 'three'
import { PI, TAU, sin, cos, node, add, move, around, seeded, flat, lathe, box, cyl, rock,
  octa, crystal, cut, shape, extrude, starShape, GOLD, NIGHT, IVORY, SAPPHIRE, LIGHT,
  CYAN, SUN, PINK, glow, paint, gem } from './kit.mjs'

const H = PI/2, seq = (n,f) => Array.from({length:n}, (_,i)=>f(i))
const dial = (g,n,fn,offset=0) => around(n,(a,i)=>fn(node(g,0,0,0,0,0,-a),i),offset)
function faces(g,fn) {
  fn(g)
  fn(node(g,0,0,0,0,PI))
}
function band(g,c,R,r,d,z=0,n=80) {
  add(g,lathe([[R,-d/2],[R,d/2],[r,d/2],[r,-d/2],[R,-d/2]],n),c,0,0,z,H)
}
function medal(g,c,r,y,z,d,n=12) {
  add(g,cyl(r,r,d,n),c,0,y,z,H)
}
function kite(g,c,x,y,z,w,h,d,angle=0) {
  add(g,octa(1),c,x,y,z,0,0,angle,w,h,d)
}
function line(g,c,x,y,u,v,w,z,d) {
  add(g,box(w,Math.hypot(u-x,v-y),d),c,(x+u)/2,(y+v)/2,z,0,0,Math.atan2(x-u,v-y))
}

function hours(g) {
  band(g,IVORY,42,35.6,6.5)
  band(g,GOLD,42.54,41.82,7.6)
  band(g,GOLD,35.95,35.14,7.6)
  faces(g,f=>{
    dial(f,12,(h,i)=>{
      const letters = ['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI'][i]
      let x = -[...letters].reduce((s,l)=>s+(l==='I'?1.22:2.92),0)/2
      for (const l of letters) {
        const w = l==='I'?1.22:2.92
        x+=w/2
        if (l==='I') add(h,box(.67,3.62,.55),NIGHT,x,38.87,3.48)
        else for (const s of [-1,1])
          line(h,NIGHT,x+s*1.06,40.67,x-(l==='X'?s*.92:0),37.08,.63,3.49+s*.018,.56)
        x+=w/2
      }
    })
    dial(f,12,(h,i)=>{
      if (i%3===0) {
        medal(h,NIGHT,2.92,38.88,3.44,.45)
        medal(h,GOLD,2.61,38.88,3.73,.52)
        add(h,cut(2.22),gem('1471E9'),0,38.88,4.1,H)
        kite(h,LIGHT,-.54,39.47,5.31,.32,.66,.06)
      } else {
        kite(h,GOLD,0,38.87,3.27,1.38,2.72,.8)
        kite(h,NIGHT,0,38.87,3.99,.54,1.32,.23)
      }
      for (const s of [-1,1]) {
        kite(h,GOLD,3.85*s,38.65,3.28,1.55,.52,.45,-s*.08)
        for(const t of [-1,1]) kite(h,GOLD,s*3.63,38.68+t*1.21,3.26,1.35,.34,.32,s*t*.48)
      }
    },PI/12)
  })
}

function sky(g) {
  band(g,NIGHT,34.79,30.43,4.4)
  faces(g,f=>{
    band(f,GOLD,30.77,30.46,.26,2.3)
    dial(f,60,(h,i)=>{
      const major = i%5===0
      add(h,box(major ? .54 : .26,major?3.28:.94,.44),major?SUN:IVORY,0,major?32.65:34.17,2.38)
    })
    dial(f,12,(h,i)=>{
      if(i%2===0) {
        const phase=[-1,-.5,.18,.47,.18,-.5][i/2]
        const arc=k=>seq(9,j=>[k*sin(PI*j/8),cos(PI*j/8)])
        const p=arc(1).concat(arc(phase).slice(1,-1).reverse())
        add(h,extrude(shape(p),.29,0),IVORY,0,32.21,2.32,0,0,i>6?PI:0,1.17)
        for(const s of [-1,1]) kite(h,SUN,s*3.83,32.05,2.24,.34,.68,.31)
      } else {
        let prev
        for(let j=0;j<5;j++){
          const x=(j-2)*2.93,y=32.25-x*x/65+.61*sin(j*2.23+i)
          if(prev) line(h,GOLD,...prev,x,y,.24,2.26+j*.009,.18)
          kite(h,SUN,x,y,2.35,.39,j===2 ? .72 : .45,.24)
          prev=[x,y]
        }
      }
    },PI/12)
  })
}

function lace(g) {
  band(g,GOLD,30.19,29.63,3.36)
  band(g,GOLD,28.03,27.44,3)
  dial(g,32,(h,i)=>{
    for(const s of [-1,1]) {
      line(h,GOLD,s*2.82,28.42,0,29.78,.39,0,2.14+s*.08)
      line(h,GOLD,s*2.82,28.42,0,27.85,.38,0,1.87+s*.08)
    }
    if(i%4===0) {
      add(h,extrude(starShape(5,2.85,1.46),3.68,.16),GOLD,0,26.48,0,0,0,PI)
      medal(h,NIGHT,1.26,26.48,1.98,.26)
      add(h,cut(1.06,6),i%8?SAPPHIRE:gem('FF286B'),0,26.48,2.02,H)
    } else {
      kite(h,i%2?IVORY:SAPPHIRE,0,28.79,0,.76,1.3,2)
    }
  })
}

// Fusi a sezione romboidale. Il dorso segue la spirale fino alla punta.
function vortex(g) {
  const purple=glow('8046FF'), blue=glow('317AFF'), lilac=glow('E297FF')
  function trail(h,c,a,start,end,width,z,bend,depth) {
    const p=[], idx=[], n=25
    for(let j=0;j<=n;j++){
      const t=j/n, r=start+(end-start)*t, b=a+bend*Math.log(1+r/4)
      const w=width*Math.sin(PI*t)**.83+.008
      const x=r*cos(b),y=r*sin(b),v=z+depth*t
      const q=b+Math.atan(bend*r/(4+r))
      for(const [s,d] of [[1,0],[0,1],[-1,0],[0,-1]])
        p.push(x-s*w*sin(q),y+s*w*cos(q),v+d*w*.27)
      if(j) for(let k=0;k<4;k++) {
        const u=(j-1)*4+k,v=(j-1)*4+(k+1)%4
        idx.push(u,v,u+4,v,v+4,u+4)
      }
    }
    const endIndex=4*n
    idx.push(0,2,1,0,3,2,endIndex,endIndex+1,endIndex+2,endIndex,endIndex+2,endIndex+3)
    const geo=new THREE.BufferGeometry()
    geo.setAttribute('position',new THREE.Float32BufferAttribute(p,3))
    geo.setIndex(idx)
    geo.computeVertexNormals()
    add(h,geo,c)
  }
  dial(g,4,h=>{
    trail(h,purple,0,1,26.7,3.26,-.93,2.32,-.61)
    trail(h,blue,.49,1,26,2.21,-.54,2.2,-.88)
    trail(h,CYAN,.39,2.4,26.1,1.54,.24,2.32,-.7)
    trail(h,LIGHT,.3,2.8,20,.47,.62,2.32,-.56)
    trail(h,PINK,-.32,2,25.4,1.08,.43,2.37,-.61)
    trail(h,lilac,-.56,4,25,.46,.63,2.37,-.56)
  })
  const rand=seeded(102)
  for(let j=0;j<132;j++){
    const r=3+23*rand(),a=TAU*rand(),w=.12+.56*rand()**4
    kite(g,j%3?SUN:LIGHT,r*cos(a),r*sin(a),1.15,w,w*1.72,w*.49)
  }
  add(g,extrude(starShape(4,3.15,.97),.24,0),SUN,0,0,1.03,0,0,.29)
  kite(g,LIGHT,0,0,1.26,.74,1.93,.23,.29)
}
function abyss(g) {
  const colors=['101458','192790','2F37BE','5348DC','8961FF','CDA0FF']
  const radii=[27.5,23.3,18,12.2,7.3,3.7,0]
  colors.forEach((c,i)=>{
    const R=radii[i],r=radii[i+1],d=.5+i*.03
    // Due facce continue per fascia, con il bordo chiuso solo all'esterno.
    if(!i) add(g,new THREE.CylinderGeometry(R,R,2*d,32,1,true),paint(c),0,0,0,H)
    faces(g,f=>{
      const geo=r ? new THREE.RingGeometry(r,R,32) : new THREE.CircleGeometry(R,32)
      const p=geo.attributes.position
      for(let j=0;j<p.count;j++) if(Math.hypot(p.getX(j),p.getY(j))<R-.1) p.setZ(j,.03)
      geo.computeVertexNormals()
      add(f,geo,paint(c),0,0,d)
    })
  })
}

function plinth(g) {
  for(let i=0;i<5;i++){
    const r=30-i*3.6,y=i*2
    add(g,lathe([[r,y],[r,y+1.64],[r-.23,y+2],[i===4?11.9:r-3.6,y+2]],48),IVORY)
    add(g,lathe([[r+.08,y+.32],[r+.08,y+1.28]],48),NIGHT)
    add(g,lathe([[r,y+1.19],[r+.26,y+1.54],[r,y+1.97],[r-.45,y+2.08]],48),GOLD)
    around(24,a=>{
      const h=node(g,0,y,0,0,a+i*.09)
      kite(h,i%2?GOLD:SAPPHIRE,0,.79,r+.07,.85,.44,.16)
    })
  }
  add(g,new THREE.CircleGeometry(30,48),IVORY,0,0,0,H)
  // Sigilli zodiacali sul terzo gradino
  const floor=node(g,0,6.045,0,-H)
  band(floor,NIGHT,22.15,19.77,.07)
  dial(floor,12,(h,i)=>{
    const s=i%2?1:-1
    for(const t of [-1,1]){
      line(h,GOLD,0,20.91+s*.55,t*1.14,20.91-s*.68,.25,.07+t*.011,.1)
      line(h,GOLD,t*1.14,20.91-s*.68,t*(1.14+.67*cos(i)),20.85+s*.73*sin(i),.24,.092,.12)
      kite(h,IVORY,t*3.52,20.6,.06,.73,.32,.09)
    }
    kite(h,SAPPHIRE,0,20.89,.13,.36,.87,.13)
  })
  add(g,lathe([[12,10],[11,12],[7.5,14],[6,18],[6.6,22],[10,25],[12.5,27],[12.5,29],[0,29]],36),IVORY)
  for(const [r,y] of [[11,12],[6.1,18],[12.6,28]])
    add(g,lathe([[r-.4,y-.84],[r+.54,y-.51],[r+.54,y+.46],[r-.29,y+.85]],36),GOLD)
  around(12,a=>{
    const h=node(g,0,0,0,0,a)
    kite(h,SAPPHIRE,0,28,13.08,1.18,.91,.65)
    kite(h,NIGHT,0,18.3,6.4,1.16,4,.74)
  })
  const top=node(g,0,29.025,0,-H)
  band(top,NIGHT,11.85,7.7,.04)
  dial(top,16,(h,i)=>kite(h,GOLD,0,9.8,.03,i%2 ? .57 : 1.36,1.92,.08))
  add(top,extrude(starShape(8,7.58,2.74),.07,0),GOLD)
  add(top,extrude(starShape(4,5.68,1.31),.08,0),NIGHT,0,0,.056)
  medal(top,SAPPHIRE,1.36,0,.11,.08)
  // Due ruote solari contrapposte
  for(const i of [1,4]){
    const h=node(g,0,12.5,0,0,i*TAU/6+PI/6)
    const m=move(h,'spin','z',i%2 ? .05 : -.05,0,0,0,17.5)
    band(m,GOLD,7,5.75,1.46,0,32)
    dial(m,14,(u,j)=>{
      add(u,box(1.58,1.82,1.29),GOLD,0,7.46)
      if(j%2===0) add(u,box(.77,5.47,.96),GOLD,0,3.34)
    })
    medal(m,GOLD,1.74,0,0,2.31)
  }
  around(6,a=>{
    const h=node(g,36*cos(a),0,36*sin(a),0,-a+PI/4)
    add(h,box(6.5,3,6.5),IVORY,0,1.5)
    add(h,box(6.8,.5,6.8),GOLD,0,3.1)
    const tower=node(h,0,0,0,0,PI/4)
    add(tower,flat(cyl(2.42,3.64,9,4)),NIGHT,0,7.8)
    around(4,b=>{
      const side=node(tower,0,0,0,0,b)
      add(side,box(.52,9.13,.5),GOLD,0,7.81,3.02,-.136)
      add(side,cyl(.24,.29,8,5),GOLD,0,16,2.55)
      const f=node(side,0,0,0,0,PI/4)
      add(f,octa(1),SAPPHIRE,0,7.68,2.16,-.095,0,0,.88,3.4,.42)
    })
    for(const y of [12,20]) {
      add(h,cyl(3.12,3.12,.81,8),GOLD,0,y)
      add(h,cyl(2.89,2.89,.86,8),IVORY,0,y+(y-16)*.16)
    }
    add(h,lathe([[1.95,12.37],[1.71,13.91],[.31,16],[1.71,18.09],[1.95,19.63]],10),SAPPHIRE)
    add(h,cyl(.6,.6,.63,10),GOLD,0,16)
    add(h,flat(cyl(.48,2.78,4.2,8)),NIGHT,0,22.77)
    add(h,flat(cyl(.21,1.66,2.47,8)),GOLD,0,24.12)
    const b=move(h,'bob','y',.8,.25,0,28,0,a)
    kite(b,SAPPHIRE,0,0,0,1.92,2.46,1.92)
  })
  for(const [r,n,s,y] of [[52,9,.012,66],[58,7,-.009,82]]){
    const m=move(g,'spin','y',s,0,0,y,0)
    around(n,(a,i)=>{
      const k=1.6+i*5%4*.8,h=node(m,r*cos(a),9*sin(i*2.3),r*sin(a))
      const c=n===9?gem('359CFF'):gem('A46BFF')
      add(h,flat(rock(k,0)),c,0,0,0,0,0,0,1,.82,1)
      add(h,crystal(k*.39,k*1.53,5),c,0,k*.42,0,0,a,.16)
      add(h,crystal(k*.29,k*1.05,5),c,k*.39,k*.31,0,0,a,-.48)
    })
  }
}
export const gate={
  portal_base:['',plinth], portal_a:['',hours], portal_b:['',sky],
  portal_c:['',lace], portal_swirl:['',vortex], portal_disc:['',abyss]
}
