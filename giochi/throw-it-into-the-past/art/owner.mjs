// Insegne del creatore. I castoni a rombo riprendono le ore del quadrante.
import { Box3, Vector3 } from 'three'
import { PI, TAU, sin, cos, node, add, move, around, box, ball, cyl, lathe, flat,
  shape, extrude, octa, star, starShape, crystal, torus, paint, gem, GOLD, NIGHT } from './kit.mjs'

const H=PI/2, sides=[-1,1], sky=gem('28E8FF'), pink=gem('FF389E'), iris=gem('9850FF')
const violet=paint('6433CD'), lemon=paint('FFE463'), frost=paint('A1FAFF')
const polar=(g,a)=>node(g,0,0,0,0,a)
const spoke=(g,a)=>node(g,0,0,0,0,0,a)
const jewel=(g,c,x,y,z,w,h,d)=>add(g,octa(1),c,x,y,z,0,0,0,w,h,d)
const plate=(g,c,p,d,z=0,b=0)=>add(g,extrude(shape(p),d,b),c,0,0,z)
const diamond=(w,h)=>[[0,h],[w,0],[0,-h],[-w,0]]
const mirrored=(p,tail=[])=>[...p,...tail,...p.slice(1).reverse().map(([x,y])=>[-x,y])]
const sparkle=(g,c,x,y,z,r,d)=>add(g,extrude(starShape(4,r,r*.33),d,0),c,x,y,z)

function halo(g){
  // Due nastri aperti su corsie concentriche. Le ore restano solidali col bordo esterno.
  for(const s of sides){
    const outer=s>0, n=move(g,'spin','y',s*.035,0), r=outer?1.32:1.014
    const gap=outer?.082:.144, start=(outer?1:7)*PI/12+gap
    const wave=a=>s*.135*sin(3*a)
    const ribbon=(c,w,h,offset)=>{
      const p=[[r-w,-h],[r+w,-h],[r+w,h],[r-w,h],[r-w,-h]]
      const geo=lathe(p,60,start,TAU-2*gap), v=geo.attributes.position
      for(let i=0;i<v.count;i++) v.setY(i,v.getY(i)+offset+wave(start+Math.floor(i/p.length)*(TAU-2*gap)/60))
      add(n,flat(geo),c)
    }
    ribbon(GOLD,outer?.095:.067,.065,0)
    ribbon(outer?lemon:sky,.032,.026,.064)
    for(const a of [start,start-2*gap]){
      const t=polar(n,a)
      add(t,box(.052,.19,outer?.21:.156),GOLD,0,wave(a),r)
      jewel(t,outer?pink:iris,0,wave(a),r,outer?.075:.103,.15,outer?.133:.106)
    }
    if(!outer) continue
    around(12,(a,i)=>{
      const t=node(polar(n,a),0,wave(a),r), big=i%3===0
      const h=big?.31:.205, w=big?.185:.136
      jewel(t,GOLD,0,0,.015,w,h,.182)
      jewel(t,big?pink:sky,0,0,.108,w*.74,h*.73,.116)
      jewel(t,lemon,0,0,.225,.067,.078,.155)
      jewel(t,big?pink:sky,0,0,-.076,w*.66,h*.7,.062)
      for(const d of sides){
        const leaf=node(t,d*w*.78,.041,.031,0,0,-d*.61)
        jewel(leaf,GOLD,0,0,0,.042,h*.61,.067)
      }
    })
  }
}

function dial(g){
  const rim=node(move(g,'spin','y',.012,0),0,0,0,-H)
  for(const [r,w,c] of [[4.12,.063,GOLD],[3.38,.05,sky],[3.22,.035,GOLD]]){
    add(rim,lathe([[r-w,-.01],[r+w,-.01],[r+w,.01],[r-w,.01],[r-w,-.01]],48),c,0,0,.05,H)
  }
  around(60,(a,i)=>{
    const t=spoke(rim,a)
    if(i%5){
      const long=i%5===2||i%5===3
      add(t,box(.066,long?.32:.23,.062),long?sky:lemon,0,3.97,.05)
      return
    }
    const major=i%15===0
    const h=node(t,0,3.76,0)
    plate(h,GOLD,diamond(major?.33:.23,major?.74:.55),.08,.04)
    plate(h,NIGHT,diamond(major?.24:.15,major?.54:.36),.08,.06)
    jewel(h,major?pink:sky,0,0,.09,major?.17:.1,major?.41:.26,.03)
    const u=spoke(rim,a+PI/12)
    sparkle(u,major?pink:lemon,0,3.21,.059,.28,.08)
  })
  for(const [length,angle,y,c,speed] of [[2.89,-.82,.075,sky,-.075],[2.18,1.04,.015,pink,-.00625]]){
    const t=spoke(node(move(g,'spin','y',speed,0),0,y,0,-H),angle)
    plate(t,GOLD,mirrored([[0,length],[.32,length-.66],[.11,length-.88],[.085,.38],[.14,-.59],[.24,-.77]],[[0,-1.1]]),.03)
    jewel(t,c,0,length-.6,.015,.19,.38,.03)
    jewel(t,c,0,-.76,.015,.135,.215,.03)
  }
  add(g,lathe([[0,.02],[.37,.02],[.37,.086],[.26,.11],[0,.11]],16),GOLD)
  jewel(g,iris,0,.092,0,.34,.028,.34)
}

// Penne sovrapposte con un bordo d'oro su entrambe le facce.
function wings(g,c,dirs=sides){
  for(const s of dirs){
    const wing=node(g)
    wing.scale.x=s
    for(let i=0;i<3;i++){
      const p=node(wing,.17,-.12*i,-.055*i,0,0,-i*.14,1-.115*i)
      const outline=[[0,0],[.13,.168],[.385,.238],[.65,.39],[.52,.117],[.33,.005],[.1,-.081]]
      plate(p,GOLD,outline,.075)
      const inset=outline.map(([x,y])=>[.3+(x-.3)*.79,.118+(y-.118)*.71])
      plate(p,i===1?sky:c,inset,.123)
    }
  }
}

function hourglass(g){
  wings(g,frost)
  for(const s of sides){
    const t=node(g,0,0,0,s<0?PI:0)
    add(t,lathe([[.027,0],[.066,.092],[.172,.24],[.178,.337],[.13,.39],[0,.39]],12),sky)
    add(t,lathe([[0,.354],[.25,.354],[.297,.385],[.297,.437],[.225,.481],[0,.481]],14),GOLD)
    add(t,cyl(.304,.304,.034,14),violet,0,.411)
    jewel(t,pink,0,.477,0,.148,.058,.148)
    add(g,cyl(.036,.036,.76,7),GOLD,s*.23)
    add(g,box(.069,.31,.125),GOLD,s*.23,-.103,-.071)
    jewel(g,pink,s*.23,0,0,.066,.093,.073)
    for(const d of sides) sparkle(t,frost,.055,.266,d*.17,.056,.044)
  }
  add(g,cyl(.079,.079,.072,10),GOLD)
}

function nova(g){
  const n=node(g,0,0,0,.41,-.36)
  add(n,torus(.312,.022,24,6),GOLD)
  around(8,(a,i)=>{
    const t=spoke(g,a), big=i%2===0
    const p=node(t,0,.064,0,0,i*.34)
    add(p,flat(lathe([[0,-.05],[big?.151:.094,.119],[0,big?.468:.353]],5)),big?iris:sky,0,0,0,0,.32)
    if(!big) jewel(t,pink,0,.325,0,.047,.067,.047)
  })
  for(const d of sides){
    const f=node(g,0,0,0,0,d<0?PI:0)
    add(f,star(.268,.057,4,.52),GOLD,0,0,.098)
    add(f,flat(lathe([[0,-.07],[.164,0],[.119,.087],[0,.125]],8)),sky,0,0,.15,H)
    sparkle(f,frost,0,0,.266,.094,.042)
  }
}

function crown(g,icon){
  const body=mirrored([[0,.43],[.325,-.018],[.572,.161],[.42,-.368],[.25,-.405]])
  plate(g,GOLD,body,.205,0,.028)
  plate(g,violet,[[-.454,-.21],[.454,-.21],[.415,-.37],[0,-.41],[-.415,-.37]],.33)
  plate(g,GOLD,[[-.432,-.365],[0,-.411],[.432,-.365],[.427,-.428],[0,-.478],[-.427,-.428]],.346,0,.013)
  for(const s of sides){
    add(g,ball(.099,10),pink,s*.585,.19,0)
    for(const d of sides){
      jewel(g,sky,s*.329,-.292,d*.164,.068,.072,.055)
      jewel(g,icon?violet:pink,s*.433,-.069,d*.129,.051,.102,.047)
    }
  }
  if(icon){
    add(g,star(.204,.125),GOLD,0,.371,.048)
    add(g,star(.128,.072),pink,0,.371,.154)
    add(g,cyl(.266,.266,.102,24),GOLD,0,-.155,.176,H)
    add(g,cyl(.23,.23,.066,24),NIGHT,0,-.155,.228,H)
    plate(node(g,0,-.155,.278),sky,mirrored([[0,.124],[.093,.124],[.093,.083],[.014,0],[.093,-.083],[.093,-.124]]),.054)
    for(const s of sides){
      const t=node(g,0,-.155,.278,0,0,s<0?PI:0)
      add(t,box(.25,.042,.065),GOLD,0,.139,.023)
    }
  }else{
    jewel(g,sky,0,.402,0,.13,.133,.204)
    for(const d of sides){
      const t=node(g,0,-.114,d*.144,0,d<0?PI:0)
      plate(t,GOLD,diamond(.225,.31),.088,0,.014)
      plate(t,NIGHT,diamond(.183,.265),.064,.05)
      jewel(t,pink,0,0,.078,.156,.221,.114)
      sparkle(t,frost,-.035,.058,.16,.055,.05)
    }
  }
}

function torch(g){
  add(g,lathe([[0,0],[.79,0],[.79,.22],[.57,.46],[.43,.89],[.37,2.28],[.6,2.6],[0,2.6]],10),violet)
  for(const [y,r,h] of [[.19,.82,.15],[.64,.56,.14],[2.23,.47,.15],[2.59,.75,.18]])
    add(g,cyl(r,r,h,10),GOLD,0,y)
  around(5,a=>{
    const t=polar(g,a)
    jewel(t,GOLD,0,1.46,.399,.153,.78,.102)
    jewel(t,sky,0,1.46,.468,.094,.5,.077)
    add(t,crystal(.25,1,5),GOLD,0,2.57,.472,.38)
    add(t,crystal(.234,1.29,5),iris,0,2.69,.268,.33)
  })
  add(g,crystal(.495,2.086,7),sky,0,2.595,0,0,.32,-.108)
  jewel(g,frost,0,3.63,.382,.17,.56,.112)
}

function sun(g){
  for(const [r,w,c,z] of [[5.73,.412,GOLD,0],[5.73,.285,violet,0],[5.09,.082,lemon,0]]){
    add(g,torus(r,w,48,6),c,0,0,z,0,0,0,1,1,c===violet?1.72:1)
  }
  around(24,(a,i)=>{
    const t=spoke(g,a), major=i%2===0
    if(i!==0&&(i<9||i>15)){
      const ray=node(t,0,5.94,0)
      add(ray,flat(lathe([[0,-.27],[major?.46:.23,.297],[0,major?1.41:.85]],4)),GOLD,0,0,0,0,0)
      if(major) jewel(ray,lemon,0,.52,0,.21,.78,.433)
    }
    if(!i)return
    jewel(t,GOLD,0,5.58,0,major?.428:.228,major?.81:.623,.687)
    for(const d of sides) jewel(t,major?sky:pink,0,5.726,d*.579,major?.303:.165,major?.43:.26,.213)
  })
  for(const d of sides){
    const seal=node(g,0,5.84,d*.51,0,d<0?PI:0)
    add(seal,star(.91,.18,5,.52),GOLD)
    add(seal,star(.57,.12,5,.53),pink,0,0,.19)
    sparkle(seal,lemon,0,.02,.299,.312,.061)
  }
  for(const s of sides){
    const wing=node(g,s*5.42,-1.54,-.18,0,0,s*.12,4.92)
    wing.scale.x*=s*.91
    // Un ventaglio per lato
    const fan=node(wing,-.22,0,0)
    wings(fan,lemon,[1])
  }
}

function plinth(g){
  add(g,lathe([[0,0],[6.47,0],[6.47,.32],[6.15,.56],[5.85,.56],[5.85,.88],[5.55,1.02],[5.55,1.98],[5.82,2.15],[5.82,2.38],[5.54,2.6],[0,2.6]],40),NIGHT)
  for(const [y,r,h,c] of [[.24,6.5,.154,GOLD],[.69,5.9,.14,violet],[.94,5.79,.156,GOLD],[1.49,5.59,.76,violet],[2.066,5.807,.143,GOLD],[2.345,5.88,.15,GOLD]])
    add(g,cyl(r,r,h,40),c,0,y)
  add(g,torus(6.266,.054,40,4),sky,0,.487,0,H)
  around(24,(a,i)=>{
    if(i<3||i>21)return
    const t=node(polar(g,a),0,1.49,5.588)
    jewel(t,GOLD,0,0,0,.506,.555,.213)
    jewel(t,i%2?sky:pink,0,0,.142,.338,.397,.192)
    if(i<21)sparkle(node(polar(g,a+PI/24),0,1.49,5.6),lemon,0,0,0,.25,.13)
  })
  for(const r of [3.48,4.72,5.39]) add(g,torus(r,.066,40,4),r===4.72?sky:GOLD,0,2.592,0,H)
  around(16,a=>jewel(polar(g,a),lemon,0,2.598,4.1,.163,.063,.5))
  const plaque=node(g,0,1.429,5.85)
  add(plaque,box(6.43,1.57,.75),violet)
  add(plaque,box(6.26,1.434,.298),NIGHT,0,0,.344)
  add(plaque,box(6,1.2,.232),GOLD,0,0,.469)
  for(const s of sides){
    add(plaque,box(6.26,.055,.092),lemon,0,s*.68,.49)
    jewel(plaque,GOLD,s*3.215,0,.217,.397,.785,.365)
    jewel(plaque,sky,s*3.233,0,.45,.233,.482,.192)
    torch(node(g,s*4.65,2.52,1.12))
  }
  sun(node(g,0,7.94,-4.24))
}

export const owner={
  owner_halo:['',halo], owner_dial:['',dial], owner_shard_1:['',hourglass],
  owner_shard_2:['',nova], owner_shard_3:['',g=>crown(node(g,0,-.022),false)], owner_plinth:['',plinth],
  icon_owner:['',g=>{
    // Crown 1st con alone: corona dorata, anello inclinato e scintille.
    const fit=node(g), n=node(fit,0,0,0,.1,-.13)
    crown(n,true)
    add(n,torus(.82,.07,28,6),GOLD,0,.05,-.35,0,0,-.5)
    sparkle(n,lemon,-.85,.55,.3,.15,.08)
    sparkle(n,sky,.85,.5,.3,.13,.07)
    const bounds=new Box3().setFromObject(n,true), size=bounds.getSize(new Vector3())
    fit.scale.setScalar(2/Math.max(size.x,size.y,size.z))
    n.position.copy(bounds.getCenter(new Vector3())).negate()
  }]
}
