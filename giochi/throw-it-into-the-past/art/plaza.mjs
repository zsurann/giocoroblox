// Piazza dei viaggiatori. Le quote dei quadranti sono riferite al centro della cassa.
import { SphereGeometry } from 'three'
import { PI, sin, cos, node, add, move, around, box, ball, cyl, cone, lathe, torus,
  shape, extrude, starShape, star, octa, flat, cut, tube, horn, paint, gem,
  GOLD, IVORY, NIGHT, SUN, CYAN, LIGHT, RUBY, EMERALD } from './kit.mjs'

const ERA='Era:FFFFFF', blue=paint('3455A6'), walnut=paint('914427'), honey=paint('DA8040')
const H=PI/2, sides=[-1,1]
const block=(g,c,x,y,z,w,h,d,rx=0,ry=0,rz=0)=>add(g,box(w,h,d),c,x,y,z,rx,ry,rz)
const plate=(g,c,p,d,x=0,y=0,z=0,b=0)=>add(g,extrude(shape(p),d,b),c,x,y,z)
const disc=(g,c,r,d,x,y,z,n=16)=>add(g,cyl(r,r,d,n),c,x,y,z,H)
const band=(g,c,r,y,h,n=12)=>add(g,cyl(r,r,h,n),c,0,y)
const spark=(g,c,r,x,y,z,n=4)=>add(g,extrude(starShape(n,r,r*(n===4?.34:.49)),r*.32,0),c,x,y,z)
const jewel=(g,c,x,y,z,w,h,d=w)=>add(g,octa(1),c,x,y,z,0,0,0,w,h,d)
const mirror=(g,fn)=>{for(const s of sides){const h=node(g);h.scale.x=s;fn(h)}}
function dial(g,x,y,z,r,detail=true,ink=NIGHT){
  const h=node(g,x,y,z,0,0,0,r), n=detail?20:10
  disc(h,GOLD,1,.34,0,0,0,n)
  disc(h,IVORY,.855,.12,0,0,.155,n)
  if(detail){
    if(r>1.5)add(h,torus(.91,.075,20,4),GOLD,0,0,.18)
    around(12,(a,i)=>block(node(h,0,0,0,0,0,a),NIGHT,0,.69,.225,i%3?.057:.09,i%3?.13:.245,.04))
  }
  for(const [a,l] of [[-.59,.69],[1.04,.53]])
    plate(node(h,0,0,l>.6?.282:.234,0,0,a),ink,[[-.05,-.13],[.05,-.13],[.085,l*.7],[0,l],[-.085,l*.7]],.05)
  disc(h,GOLD,.115,.1,0,0,.303,8)
}
// Ali a tre ordini dietro il quadrante.
function wings(g,x,y,z,r){
  mirror(node(g,x,y,z,0,0,0,r),h=>{
    for(let i=0;i<3;i++){
      const f=node(h,.52,.12-i*.29,0,0,0,.23-i*.15,1-i*.12)
      plate(f,GOLD,[[0,-.27],[1.14,-.27],[1.64,-.12],[2,.34],[1.14,.16],[0,.13]],.22,0,0,-i*.07)
      plate(f,IVORY,[[.28,-.15],[1.14,-.15],[1.63,.12],[.28,.035]],.08,0,0,.115-i*.07)
    }
  })
}
function sandglass(g,c,r,y){
  const h=node(g,0,y,0,0,0,0,r)
  add(h,lathe([[0,-1.32],[.73,-1.32],[.83,-.98],[.73,-.63],[.16,0],[.73,.63],[.83,.98],[.73,1.32],[0,1.32]],10),c)
  for(const d of sides){
    band(h,GOLD,1.08,d*1.37,.23,10)
    band(h,NIGHT,.92,d*1.53,.12,8)
    add(h,cyl(.086,.086,2.61,5),GOLD,d*.95)
  }
  band(h,GOLD,.29,0,.17,8)
}
function stall(g){
  block(g,walnut,0,.46,0,13,.92,8)
  block(g,GOLD,0,.78,0,13.15,.15,8.12)
  block(g,honey,0,2.63,2.67,12.9,3.48,2.53)
  block(g,NIGHT,0,4.51,2.68,13.85,.62,3.47)
  block(g,GOLD,0,4.59,2.68,13.96,.14,3.56)
  block(g,walnut,0,5.35,-3.42,12,9,.55)
  block(g,honey,0,5.33,-2.26,11.9,.4,2.52)
  block(g,GOLD,0,5.33,-.98,12,.16,.17)
  function panel(h,x,w){
    block(h,walnut,x,2.55,0,w,2.71,.18)
    plate(h,GOLD,[[0,1.13],[w*.46,0],[0,-1.13],[-w*.46,0]],.17,x,2.55,.11)
    plate(h,NIGHT,[[0,.92],[w*.37,0],[0,-.92],[-w*.37,0]],.13,x,2.55,.19)
    spark(h,CYAN,.55,x,2.55,.29)
  }
  const front=node(g,0,0,3.96)
  for(let i=-2;i<=2;i++)panel(front,2.4*i,2.19)
  for(const s of sides){
    const side=node(g,6.18*s,0,0,0,s*H)
    block(side,honey,0,2.55,0,6.8,3.27,.44)
    for(let i=-1;i<=1;i++)panel(node(side,0,0,.23),i*2.08,1.92)
    block(side,NIGHT,0,4.28,0,6.9,.34,.65)
    for(const z of [-3.46,3.46]){
      const h=node(g,s*6,0,z)
      band(h,walnut,.395,5.38,9.36,8)
      for(const y of [1.16,4.09,4.98,8.24,9.44])band(h,GOLD,.46,y,.23,8)
    }
    // Piccole lampade ai lati del banco
    const l=node(g,s*5.98,7.63,4.57)
    band(l,GOLD,.075,.85,1.86,5)
    add(l,ball(.46,6),SUN,0,0,0,0,0,0,1,1.35,1)
    add(l,cone(.57,.47,8),GOLD,0,.63)
    jewel(l,GOLD,0,-.56,0,.23,.31)
  }
  for(const a of [0,PI]){
    const h=node(g,0,0,a?-3.73:-3.1,0,a)
    for(let i=-2;i<=2;i++){
      const x=i*2.23
      block(h,honey,x,5.53,0,2.12,7.82,.16)
      block(h,NIGHT,x,5.53,.08,1.84,7.43,.14)
      if(a&&i)spark(h,GOLD,.72,x*1.1,5.66,.22)
    }
    if(a)dial(h,0,6,.39,1.67,false)
  }
  // Teli incurvati e bordo smerlato
  for(let i=-4;i<=4;i++){
    const x=i*1.68,c=i%2?NIGHT:ERA
    const h=node(g,x,0,0,0,H)
    plate(h,c,[[-4.75,10.12],[-2.9,10.49],[-1,11.19],[.9,11.42],[3,10.93],[4.71,10.13],[4.71,9.62],[3,10.42],[.9,10.91],[-1,10.68],[-2.9,9.98],[-4.75,9.61]],1.677)
    const hem=[[-.835,0],[.835,0],[.835,-.72],[.65,-1.16],[0,-1.44],[-.65,-1.16],[-.835,-.72]]
    plate(g,GOLD,hem.map(([x,y])=>[x*.984,y]),.29,x,9.73,4.66)
    plate(g,c,hem,.36,x,10.02,4.67)
    spark(g,i%2?SUN:GOLD,.37,x,9.2,4.87)
    jewel(g,GOLD,x,8.29,4.68,.13,.25)
    if(i!==4)add(g,tube([[x+.84,10.12,4.75],[x+.84,10.49,2.9],[x+.84,11.19,1],[x+.84,11.42,-.9],[x+.84,10.93,-3],[x+.84,10.13,-4.71]],.062,5,3),GOLD)
  }
  block(g,GOLD,0,9.72,-4.54,15.18,.26,.42)
  wings(g,0,11.48,4.13,1.72)
  dial(g,0,11.48,4.48,1.81)
  disc(g,NIGHT,1.54,.24,0,11.48,3.94)
  spark(g,SUN,1.19,0,11.48,3.76,5)
  for(const [x,r,c] of [[-4.44,.91,CYAN],[-2.56,.67,SUN]])sandglass(node(g,x,0,2.96),c,r,4.81+1.59*r)
  block(g,walnut,3.78,5.02,2.7,2.86,.47,1.58)
  dial(node(g,3.78,6.27,2.77,-.14,-.25),0,0,0,1.37)
  add(g,torus(.29,.092,10,4),GOLD,3.78,7.8,2.54)
  for(const [x,z,r,c] of [[-.62,2.5,.85,RUBY],[1.04,2.34,.77,EMERALD],[.26,3.62,.71,CYAN]]){
    add(g,cyl(.56,.68,.34,8),GOLD,x,4.98,z)
    add(g,cut(r),c,x,5.46,z,.22)
  }
  for(let i=0;i<5;i++){
    const h=node(g,(i-2)*1.69,5.51,-1.71,0,0,0,i%2?.78:1)
    add(h,lathe([[0,0],[.43,0],[.64,.39],[.58,.84],[.24,1.18],[.24,1.56],[0,1.56]],7),[RUBY,CYAN,EMERALD,SUN][i%4])
    band(h,GOLD,.34,1.5,.21,6)
    band(h,walnut,.21,1.69,.22,6)
    spark(h,IVORY,.26,0,.59,.61)
  }
}
function lamp(g){
  add(g,lathe([[0,0],[1.47,0],[1.47,.45],[1.12,.69],[.88,1.8],[.47,2.63],[.29,8.67],[.58,9.92],[1.39,11],[0,11]],10),NIGHT)
  for(const [r,y,h] of [[1.52,.36,.21],[1.11,.92,.16],[.76,2.08,.29],[.55,2.7,.15],[.46,7.9,.21],[.62,9.56,.32],[1.53,10.95,.35]])band(g,GOLD,r,y,h,10)
  around(6,a=>{
    const h=node(g,0,0,0,0,a)
    jewel(h,CYAN,0,1.47,.99,.21,.49,.15)
    jewel(h,GOLD,0,10.41,.99,.24,.61,.28)
  })
  mirror(g,h=>{
    add(h,tube([[.35,8.34,0],[1.24,9.07,0],[1.65,10,0],[1.28,10.3,0],[1.04,10,0],[1.25,9.84,0]],.126,10,5),GOLD)
    add(h,tube([[1.12,11,0],[1.7,12.97,0],[1.23,15,0]],.113,6,5),GOLD)
    spark(h,SUN,.28,1.63,12.97,0)
  })
  sandglass(g,CYAN,1.25,13)
  add(g,lathe([[0,14.84],[1.84,14.84],[1.52,15.32],[.86,15.78],[.29,16.59],[0,16.68]],10),NIGHT)
  band(g,GOLD,1.85,15,.19)
  band(g,GOLD,.52,16.37,.2,8)
  jewel(g,SUN,0,16.94,0,.36,.55)
}
function festoon(g){
  const y=x=>.026*x*x-2.6
  add(g,tube(Array.from({length:11},(_,i)=>[i*2-10,y(i*2-10),0]),.084,16,4),NIGHT)
  for(let i=-4;i<=4;i++){
    const x=i*2.225,h=node(g,x,y(x),0)
    if(i%2){
      band(h,GOLD,.145,-.23,.5,6)
      add(h,lathe([[0,-1.36],[.35,-1.07],[.43,-.81],[.31,-.5],[.19,-.41],[0,-.41]],8),SUN)
      band(h,GOLD,.29,-.47,.18,8)
    }else{
      h.rotation.z=Math.atan(.052*x)
      const p=[[-.9,0],[.9,0],[.73,-1.03],[0,-1.71],[-.73,-1.03]]
      plate(h,GOLD,p,.1)
      plate(h,i%4?IVORY:ERA,p,.136,0,.094)
      for(const s of sides)spark(h,i%4?NIGHT:GOLD,.49,0,-.68,s*.09)
      block(h,GOLD,0,0,0,1.84,.14,.19)
    }
  }
}
function tree(g){
  add(g,horn([[0,.12,0],[.49,2.3,.1],[-.39,5.13,0],[.35,8,-.2],[0,12,0]],u=>.42+.74*(1-u)**2,9,8),walnut)
  around(6,a=>{
    const h=node(g,0,0,0,0,a)
    add(h,horn([[0,2.1,.37],[.2,.59,1.28],[.6,.08,2.73]],u=>.68*(1-u)+.054,2,5),walnut)
  })
  // Chioma a palchi sfalsati, con lobi lisci anche nelle nuvole più piccole
  const puff=(x,y,z,w,h,d)=>add(g,new SphereGeometry(1,8,5),ERA,x,y,z,0,0,0,w,h,d)
  puff(0,10.77,0,4.5,3.83,4.36)
  puff(-.43,14.38,-.36,3.18,2.72,3.14)
  puff(2.29,14.23,.6,1.99,1.84,2.15)
  puff(-2.46,13.62,1.5,2.05,1.91,1.83)
  around(6,(a,i)=>{
    const h=node(g,0,0,0,0,a), y=8.84+.53*(i%3)
    add(h,horn([[0,4.1+i%2,0],[.35,6.13,2.36],[0,y,3.56]],u=>.59-.31*u,2,5),walnut)
    puff(4.4*sin(a),y,3.52*cos(a),2.81,2.22,2.41)
    puff(2.96*sin(a+.48),12.27+.58*cos(3*a),2.69*cos(a+.48),2.55,2.32,2.35)
    if(i%2===0){
      const f=node(h,.32*sin(2*a),y-1.22,5.71+.56*sin(a)**2,-.12,0,.14*cos(a))
      block(f,GOLD,0,.95,0,.19,.5,.21)
      dial(f,0,0,0,.94,false,walnut)
    }else if(i===1){
      const f=node(g,4.58,y-.53,4.01,-.13,.38,-.17)
      dial(f,0,0,0,.78,false,walnut)
    }else spark(h,SUN,.86,0,y-1.16,5.46,5)
    const t=node(g,0,0,0,0,a+.48)
    spark(t,SUN,.83,0,12.25+.58*cos(3*a),4.99+.33*sin(a+.48)**2,5)
  })
  g.traverse(m=>{
    if(m.userData.tint!==walnut)return
    const p=m.geometry.attributes.position
    for(let i=0;i<p.count;i++)p.setY(i,Math.max(0,p.getY(i)))
  })
}
function bench(g){
  for(let i=-1;i<=1;i++)block(g,honey,0,1.99,.91*i+.11,7.58,.35,.83)
  block(g,GOLD,0,1.8,1.3,7.61,.18,.24)
  block(g,NIGHT,0,1.65,1.22,7.31,.26,.28)
  const back=node(g,0,2.21,-1.12,-.27)
  block(back,NIGHT,0,1.16,0,7.38,1.98,.31)
  block(back,ERA,0,1.07,0,7.47,.79,.38)
  for(const y of [.19,.65,1.49])block(back,GOLD,0,y,0,7.5,.1,.43)
  const crest=[[-3.77,1.9],[-3.77,2.25],[-2,2.24],[-.84,2.63],[0,2.71],[.84,2.63],[2,2.24],[3.77,2.25],[3.77,1.9]]
  plate(back,honey,crest,.44)
  plate(back,GOLD,crest.map(([x,y])=>[x*1.005,y]),.48,0,-.13)
  for(const s of sides){
    const f=node(back,0,1.16,s*.18,0,s<0?PI:0)
    disc(f,GOLD,.91,.16,0,0,.02)
    disc(f,NIGHT,.76,.12,0,0,.084)
    spark(f,GOLD,.69,0,0,.19)
    for(const x of [-2.68,-1.65,1.65,2.68])jewel(f,GOLD,x,-.09,.06,.2,.32,.09)
    const h=node(g,s*3.31)
    for(const d of sides){
      add(h,tube([[0,.16,1.29*d-.07],[0,1,.91*d],[0,1.78,1.05*d]],.2,3,5),NIGHT)
      add(h,cyl(.27,.33,.26,8),GOLD,0,.13,1.29*d-.07)
    }
    block(h,GOLD,0,1.76,0,.42,.33,2.6)
    add(h,tube([[0,1.73,-.98],[0,3.43,-1.43],[0,4.38,-1.74]],.19,3,5),GOLD)
    add(h,tube([[0,2.08,.57],[0,2.72,1.17],[0,3.39,.8],[0,3.56,-.31],[0,3.37,-1.45]],.18,10,6),GOLD)
    add(h,tube([[0,3.5,.03],[0,2.97,-.35],[0,2.61,.08],[0,2.92,.42],[0,3.03,.19]],.105,8,4),GOLD)
    block(h,honey,0,3.69,-.27,.53,.18,1.87)
  }
}
function board(g){
  block(g,NIGHT,0,8.3,-.4,19,13,.8)
  for(const x of [-7.67,7.67]){
    block(g,GOLD,x,.27,0,2.72,.54,3.4)
    block(g,IVORY,x,.75,0,2.18,.57,2.68)
    block(g,blue,x,1.26,0,1.88,.75,2.4)
  }
  for(const y of [1.7,15.27]){
    block(g,ERA,0,y,0,20.78,1.43,1.69)
    for(const d of sides)block(g,GOLD,0,y+d*.69,0,20.88,.16,1.88)
  }
  mirror(g,h=>{
    block(h,ERA,9.84,8.55,0,1.53,13.87,1.75)
    for(const x of [9.05,10.62])block(h,GOLD,x,8.55,0,.21,13.78,1.92)
    for(const y of [1.84,14.99]){
      block(h,blue,9.84,y,0,1.78,1.79,2.16)
      for(const d of sides){
        disc(h,GOLD,.82,.22,9.84,y,1.13*d,8)
        jewel(h,CYAN,9.84,y,1.26*d,.58,.71,.35)
      }
    }
    add(h,cone(.78,1.1,8),GOLD,9.84,16.32)
    jewel(h,SUN,9.84,17,0,.33,.67)
    for(const s of sides){
      const f=node(h,0,0,0)
      f.scale.z=s
      for(let i=0;i<3;i++){
        const y=4.58+i*3.83
        plate(f,GOLD,[[0,-1.78],[.63,0],[0,1.78],[-.63,0]],.15,9.84,y,.91)
        plate(f,blue,[[0,-1.31],[.46,0],[0,1.31],[-.46,0]],.14,9.84,y,1)
        spark(f,SUN,.41,9.84,y,1.12)
      }
      for(let i=1;i<=6;i++)jewel(f,GOLD,1.38*i,1.7,.89,.48,.42,.16)
      for(let i=0;i<4;i++)spark(f,GOLD,.46,4.83+i*1.13,15.32,.9)
    }
    plate(h,blue,[[1,15.9],[8.98,15.9],[6.2,16.37],[3.4,17.47],[1,17.62]],1.12)
  })
  wings(g,0,16.34,.81,1.91)
  const m=move(g,'spin','z',.06,0,0,16.4,.2)
  around(12,a=>jewel(node(m,0,0,0,0,0,a),GOLD,0,1.68,.79,.34,.29,.26))
  disc(m,GOLD,1.81,.31,0,0,.61,24)
  dial(g,0,16.4,1.05,1.68)
  spark(g,blue,.62,0,1.68,.93)
  disc(g,GOLD,1.85,.34,0,16.4,-.56,20)
  disc(g,blue,1.59,.21,0,16.4,-.79,20)
  spark(g,SUN,1.33,0,16.4,-.99,5)
  const back=node(g,0,8.35,-.84,0,PI)
  add(back,torus(4.48,.12,32,4),GOLD)
  around(12,a=>jewel(node(back,0,0,0,0,0,a),GOLD,0,4.18,0,.18,.48,.18))
  for(const d of sides){
    block(back,GOLD,0,d*2.63,0,4.69,.36,.44)
    plate(back,CYAN,[[-1.83,2.41*d],[1.83,2.41*d],[1.45,1.45*d],[0,.01*d],[-1.45,1.45*d]],.25)
  }
  spark(back,SUN,.76,0,0,.23)
}
function arch(g,c,w,h,z,d,y=0){
  const p=[[-w,y+.032*z],[w,y+.032*z]]
  for(let i=0;i<=6;i++)p.push([w*cos(i*PI/6),y+h+w*sin(i*PI/6)])
  plate(g,c,p,d,0,0,z)
}
function clocktower(g){
  for(const [r,y,c] of [[6.59,.41,IVORY],[6.05,1.17,blue],[5.83,1.82,GOLD],[5.52,2.45,IVORY]])
    add(g,flat(cyl(r,r,.82,8)),c,0,y,0,0,PI/8)
  block(g,IVORY,0,11,0,7.31,16.43,7.31)
  block(g,blue,0,24.64,0,8.61,9.46,8.61)
  // Cornici aggettanti e mensole del balcone
  for(const [w,y,h,c] of [[8.42,3,.53,GOLD],[8.14,9.6,.64,blue],[8.37,10,.21,GOLD],
    [8.44,17.5,.54,GOLD],[9.36,18.1,.72,blue],[11.77,18.71,.59,IVORY],
    [11.98,19,.19,GOLD],[8.72,19.58,1.1,NIGHT],[9.58,20.53,.42,GOLD],[9.58,28.68,.48,IVORY],
    [10.87,29.23,.73,NIGHT],[11.54,29.67,.27,GOLD]])
    block(g,c,0,y,0,w,h,w)
  around(4,(a,i)=>{
    const f=node(g,0,0,0,0,a)
    const pier=node(f,3.62,0,3.62)
    band(pier,blue,.64,10.27,14.6,8)
    for(const y of [3.53,9.69,10.34,17.05])band(pier,GOLD,.76,y,.44,6)
    block(pier,GOLD,.42,13.71,.42,.23,6.56,.23)
    // Portale e bifore
    const door=node(f,0,3.19,3.68)
    arch(door,GOLD,2.26,3.66,0,.42)
    arch(door,NIGHT,1.93,3.66,.21,.23)
    arch(door,i?CYAN:walnut,1.59,3.59,.33,.18)
    block(door,GOLD,0,2.34,.441,.15,4.79,.11)
    block(door,GOLD,0,3.64,.46,3.36,.19,.15)
    spark(door,SUN,.71,0,4.19,.58)
    for(const s of sides){
      if(!i){
        jewel(door,GOLD,s*.42,1.81,.51,.21,.33)
        block(door,GOLD,s*1.39,1.79,.43,.1,3.6,.13)
        for(const y of [.6,2.98])block(door,GOLD,s*1.17,y,.48,.84,.16,.11)
      }
      else block(door,blue,s*.81,1.86,.44,.14,3.64,.12)
      const w=node(f,s*1.19,10.92,3.61)
      arch(w,GOLD,1.06,4.09,0,.42)
      arch(w,blue,.84,4.09,.2,.22)
      arch(w,CYAN,.6,4.09,.32,.17)
      block(w,IVORY,0,3.41,.44,1.29,.17,.16)
      block(w,GOLD,0,.01,.14,2.26,.42,1)
      jewel(w,SUN,0,4.08,.45,.31,.47,.14)
      block(f,GOLD,3.54*s,17.82,4.55,.62,2.58,.58,.91)
    }
    block(f,GOLD,0,20.34,5.62,10.93,.21,.26)
    block(f,blue,5.62,19.76,5.62,.42,1.59,.42)
    jewel(f,SUN,5.62,20.78,5.62,.31,.52)
    for(let j=-4;j<=4;j++){
      block(f,blue,j*1.29,19.68,5.62,.2,1.41,.2)
      jewel(f,GOLD,j*1.29,19.75,5.62,.23,.43)
    }
    dial(f,0,24.59,4.52,3.71)
    const turret=node(f,4.37,0,4.37)
    band(turret,IVORY,.74,25.32,10.27,8)
    for(const y of [20.85,21.44,27.94,29.97])band(turret,GOLD,.87,y,.35,6)
    const fin=node(turret,0,0,0,0,PI/4)
    jewel(fin,blue,0,24.65,.69,.43,2.81,.2)
    spark(fin,SUN,.51,0,24.65,.91)
    add(turret,flat(cone(1.17,3.65,8)),blue,0,32.03)
    band(turret,GOLD,1.19,30.36,.27,8)
    jewel(turret,SUN,0,33.97,0,.39,.68)
    const dormer=node(f,0,31.24,3.34)
    arch(dormer,NIGHT,1.26,1.35,0,2.36)
    arch(dormer,GOLD,.91,1.34,1.16,.25)
    arch(dormer,CYAN,.65,1.34,1.29,.16)
    block(dormer,GOLD,0,.05,1.1,2.67,.29,.86)
    block(dormer,IVORY,0,.93,1.41,.16,1.98,.14)
    jewel(f,GOLD,0,35.16,2.01,.67,1.09,.41)
    jewel(f,CYAN,0,35.16,2.31,.38,.65,.26)
    add(f,tube([[5.6,29.94,5.6],[3.61,31.75,3.61],[2.18,34.54,2.18],[.55,39,.55]],.15,9,5),GOLD)
  })
  add(g,flat(lathe([[8.1,29.78],[5.1,31.74],[3.08,34.54],[.78,39.1],[0,39.1]],4)),ERA,0,0,0,0,PI/4)
  for(const [w,y] of [[6.22,33.18],[3.46,36.29]])block(g,GOLD,0,y,0,w,.23,w)
  band(g,GOLD,.86,39,.6)
  band(g,NIGHT,.46,39.68,1.06)
  add(move(g,'spin','y',.1,0,0,41,0),star(1.63,.64),SUN)
}
function fountain(g){
  const water=gem('21BCFA')
  add(g,flat(lathe([[0,0],[7.24,0],[7.24,.49],[6.76,.87],[6.52,1.93],[7.1,2.19],[7.1,2.63],[5.99,2.63],[5.82,1.5],[0,1.5]],32)),IVORY)
  band(g,blue,6.78,1.4,1.11,32)
  for(const [r,y,h] of [[7.29,.55,.21],[6.89,1.93,.19],[7.17,2.41,.24]])add(g,lathe([[r-.32,y-h/2],[r,y-h/2],[r,y+h/2],[r-.32,y+h/2]],32),GOLD)
  band(g,water,6.02,2.01,.49,32)
  around(16,(a,i)=>{
    const f=node(g,0,0,0,0,a)
    jewel(f,GOLD,0,1.39,6.77,.83,.61,.28)
    jewel(f,CYAN,0,1.39,6.98,.54,.4,.22)
    if(i%2===0){
      add(f,cyl(.47,.52,.26,6),GOLD,0,2.71,6.51)
      add(f,cut(.49,6),water,0,2.96,6.51)
    }
  })
  for(const [r,y,b,n,low,start] of [[3.8,6.48,2.14,8,5.21,.19],[2.16,9.94,6.43,6,3.02,.63]]){
    const h=node(g,0,y,0), dy=y-b
    add(h,lathe([[r*.5,-dy],[r*.24,-dy+.77],[r*.19,-1.71],[r*.34,-1.43],[r*.86,-.93],[r,-.38],[r,0],[r*.85,0],[r*.81,-.4],[0,-.4]],24),IVORY)
    band(h,blue,r*.96,-.56,.46,16)
    band(h,GOLD,r*.91,-.84,.17,16)
    add(h,lathe([[r*.98,-.27],[r*1.024,-.27],[r*1.024,.013],[r*.94,.013]],24),GOLD)
    band(h,GOLD,r*.34,-1.53,.28,8)
    band(h,water,r*.872,-.13,.23,24)
    around(n,a=>{
      const f=node(h,0,0,0,0,a)
      const path=[[0,-.11,r*.74],[0,.21,r],[0,-.11,r*.38+low*.62],[0,-dy*.47,low-.11],[0,-dy,low]]
      add(f,horn(path,u=>r*(.072+.052*cos(PI*u)**2),6,5),water,0,0,0,0,0,0,1.35,1,1)
      add(f,tube(path,r*.027,6,3),CYAN,0,r*.07,r*.075)
      add(f,ball(.43,5),CYAN,0,-dy+.07,low,0,0,0,1.44,.53,1.07)
      jewel(node(f,0,0,0,0,PI/n),SUN,0,-.53,r*.97,.28,.42,.17)
    })
  }
  add(g,cyl(.34,.92,1.1,12),GOLD,0,10.35)
  const h=move(g,'spin','y',.08,0,0,12.6,0)
  add(h,torus(1.67,.17,24,5),GOLD)
  add(h,torus(1.37,.104,20,4),GOLD,0,0,0,0,H)
  jewel(h,CYAN,0,0,0,.94,1.54,.94)
  for(const s of sides)spark(h,GOLD,.57,1.65*s,0,0)
}
function orb(g){
  add(g,ball(.477,16),gem('1575DD'))
  for(const s of sides)spark(g,LIGHT,.39,0,0,s*.44)
  const w=move(g,'spin','z',.3,0)
  add(w,torus(.789,.094,36,7),GOLD)
  around(12,(a,i)=>{
    const f=node(w,0,0,0,0,0,a)
    if(i%3)jewel(f,GOLD,0,.79,0,.081,.145,.147)
    else {
      jewel(f,GOLD,0,.784,0,.172,.229,.141)
      jewel(f,CYAN,0,.79,.117,.087,.128,.055)
    }
  })
  for(const [x,y,v] of [[H-.35,.3,.4],[H+.5,-.4,-.3]]){
    const m=move(node(g,0,0,0,x,0,y),'spin','z',v,0)
    add(m,torus(.62,.044,28,5),CYAN)
    add(m,octa(.12),CYAN,.62)
  }
}

export const plaza={
  stall:['',stall], lamp:['',lamp], festoon:['',festoon],
  tree:['',tree], board:['',board], clocktower:['',clocktower],
  bench:['',bench], fountain:['',fountain], orb:['',orb]
}
