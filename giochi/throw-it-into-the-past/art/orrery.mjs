import * as K from './kit.mjs';
const {PI,TAU,sin,cos,abs,sqrt,max,add,node,move,around,ball,cyl,cone,box,lathe,torus,octa,horn,tube,flat,rock,cut,crystal,shape,extrude,paint,glow,GOLD,IVORY,NIGHT,RED,BLUE,LAPIS,TURQ,SNOW,ICE,SUN,CYAN,PINK,LAVA,SILVER,LIME}=K;
const H=PI/2, ink=paint('171732'), wine=paint('661F35'), mint=glow('74FFDC'), sea=paint('06829E'), plum=paint('552395'), sides=[-1,1];
const plate=(p,t,b=.012)=>extrude(shape(p),t,b);
const hoop=(g,r,t,c,y=0,n=32)=>add(g,torus(r,t,n,5),c,0,y,0,H);
const spin=(g,v,y=0)=>move(g,'spin','y',v,0,0,y);
const radial=(g,n,f,b=0)=>around(n,(a,i)=>f(node(g,0,0,0,0,a),i),b);
const disc=(g,r,y,h,c,b=r,n=24)=>add(g,cyl(r,b,h,n),c,0,y,0);
const spark=(g,x,y,z,r,c)=>add(g,octa(r),c,x,y,z,0,0,0,.65,1.55,.65);
function planet(g,x,y,z,r,c,band,tilt=-.36,n=12){
  const p=node(g,x,y,z,0,0,tilt,r);
  add(p,ball(1,n),c);
  if(band) hoop(p,1.38,.116,band,0,18);
  return p;
}
function orbit(g,y,r,t,c,v,roll=0,pitch=0){
  const h=node(g,0,y,0,pitch,0,roll);
  hoop(h,r,t,c); return spin(h,v);
}
function sun(g,r,c,edge,n=8){
  add(g,ball(r,16),c);
  around(n,(a,i)=>add(g,cone(r*.21,r*(i%2?.43:.68),5),edge,-sin(a)*r*1.13,cos(a)*r*1.13,0,0,0,a));
}
function dial(g,r,face,trim,tick){
  disc(g,r,0,.16,trim);disc(g,r*.9,.085,.07,face);
  radial(g,24,(h,i)=>add(h,box(i%3?.028:.06,.03,i%3?.08:.15),tick,0,.134,r*.76));
}
function world(g,r,water,land){
  const p=node(g,0,0,0,0,0,0,r);add(p,ball(1,24),water);
  // Continenti ritagliati sulla sfera, in longitudine e latitudine.
  const map=(x,y,s,pts)=>{
    const v=plate(pts.map(([a,b])=>[a*s,b*s]),.085,0);
    const q=v.attributes.position, pos=[];
    const split=(a,b,c)=>{
      const l=a.distanceToSquared(b),m=b.distanceToSquared(c),n=c.distanceToSquared(a);
      if(max(l,m,n)>.112){
        if(m>l&&m>=n)return split(b,c,a);
        if(n>l&&n>m)return split(c,a,b);
        const mid=a.clone().lerp(b,.5);
        split(a,mid,c);split(mid,b,c);return;
      }
      for(const t of [a,b,c]){
        const u=x+t.x,w=y+t.y,d=1.008+t.z;
        pos.push(d*sin(u)*cos(w),d*sin(w),d*cos(u)*cos(w));
      }
    };
    for(let i=0;i<q.count;i+=3)split(...[0,1,2].map(j=>K.V().fromBufferAttribute(q,i+j)));
    v.setAttribute('position',new q.constructor(new Float32Array(pos),3));
    v.deleteAttribute('normal');v.deleteAttribute('uv');
    v.computeVertexNormals(); add(p,v,land);
  };
  for(const x of [0,3.09]){
    map(x-.64,.58,.8,[[-.75,.22],[-.35,.53],[.06,.35],[.35,.53],[.71,.2],[.34,.04],[.22,-.26],[-.05,-.37],[-.04,-.66],[-.4,-.39],[-.48,-.08]]);
    map(x-.53,-.34,.78,[[-.33,.42],[-.1,.49],[.25,.29],[.45,.1],[.22,-.05],[.19,-.29],[-.08,-.72],[-.15,-.19],[-.38,.03]]);
    map(x+.64,.57,.94,[[-.67,-.22],[-.44,.12],[-.46,.36],[-.18,.21],[.21,.42],[.8,.15],[.53,-.06],[.46,-.36],[.28,-.28],[.07,-.58],[-.15,-.24],[-.36,-.32]]);
    map(x+.37,-.12,.92,[[-.52,.03],[-.38,.35],[.05,.37],[.27,.09],[.48,.08],[.28,-.19],[.24,-.44],[-.04,-.68],[-.14,-.17],[-.44,-.16]]);
    map(x+1.25,-.6,.52,[[-.48,.04],[.12,.42],[.47,.01],[.22,-.31],[-.4,-.26]]);
  }
}
export const orrery={
  base:['Orrery',g=>{
    disc(g,.81,.08,.16,GOLD,.94,16);disc(g,.6,.25,.22,NIGHT,.81,16);
    disc(g,.14,.48,.31,GOLD,.41,12);
    radial(g,8,h=>spark(h,0,.24,.727,.079,CYAN));
    const p=node(g,0,2,0,0,0,-.29);
    add(p,torus(1.42,.084,32,6),GOLD);
    add(p,torus(1.42,.052,32,5),NIGHT,0,0,.061);
    around(8,a=>add(p,octa(.109),CYAN,1.42*cos(a),1.42*sin(a),.095));
    sun(p,.47,SUN,GOLD);
    for(const d of sides)add(p,plate([[0,.276],[.073,.082],[.256,0],[.073,-.082],[0,-.276],[-.073,-.082],[-.256,0],[-.073,.082]],.058,0),IVORY,0,0,d*.472);
    const o=orbit(p,0,1.08,.045,GOLD,.14,.62,.22);
    planet(o,1.08,0,0,.27,BLUE,CYAN,-.45,10);planet(o,-1.08,0,0,.215,RED,null,0,9);
    add(p,octa(.19),GOLD,0,1.551,0,0,0,0,1,1.6,1);
  }],
  grandpa:['Around the Clock',g=>{
    const wood=paint('772F20'), jade=paint('50D79B');
    for(const d of sides)for(const e of sides)add(g,cyl(.15,.21,.19,8),GOLD,d*.93,.095,e*.48);
    add(g,box(2.54,.14,1.46),wood,0,.24);add(g,box(2.42,.08,1.39),GOLD,0,.35);
    add(g,box(2.25,.55,1.23),wood,0,.65);add(g,box(2.43,.12,1.34),GOLD,0,.97);
    for(const d of sides){
      add(g,cyl(.38,.38,1.26,16),wood,d*.73,.89,0,H);
      for(const e of sides){
        const h=node(g,d*.77,.68,e*.647,0,e<0?PI:0);
        add(h,K.gear(.302,10,.055),GOLD);add(h,cyl(.105,.105,.12,10),ink,0,0,0,H);
      }
    }
    const casework=node(g,0,.76,0,H);
    disc(casework,.66,0,1.4,wood);
    for(const e of sides){
      const h=node(g,0,.76,e*.703,e*H);
      dial(h,.535,IVORY,GOLD,ink);
      for(const a of [-.98,.86])add(node(h,0,0,0,0,a),box(.05,.04,.31),ink,0,.17,-.134);
      disc(h,.064,.204,.064,RED);
    }
    disc(g,.19,1.46,.28,GOLD,.28);
    const p=node(g,0,2.82,0,0,0,-.32);
    add(p,torus(1.22,.064,40,6),GOLD);
    disc(p,.043,0,2.65,GOLD);
    for(const d of sides)add(p,ball(.106,8),GOLD,0,1.28*d);
    world(spin(p,-.036),.94,BLUE,jade);
    const o=orbit(p,0,1.733,.027,GOLD,.11,.48,.08);
    const plane=node(o,1.733,0,0,-.1,.638,-.41);
    add(plane,ball(.16,10),RED,0,0,0,0,0,0,1,1,2.76);
    for(const d of sides){
      add(plane,box(1.01,.052,.23),IVORY,0,d*.154,.093);
      add(plane,box(.04,.32,.04),GOLD,d*.39,0,.09);
      add(plane,box(.12,.066,.244),RED,d*.402,.154,.093);
    }
    add(plane,box(.47,.044,.16),RED,0,.02,-.34);add(plane,ball(.13,8),RED,0,.1,-.32,0,0,0,.28,1.16,1);
    add(move(plane,'spin','z',2,0,0,0,.447),box(.06,.56,.043),ink);
    add(plane,ball(.077,8),GOLD,0,0,.49);
    planet(o,-1.733,0,0,.21,SUN);
  }],
  pirate:['Kraken Tide',g=>{
    const coral=paint('EC3150'), oak=paint('8B3821');
    disc(g,1.43,.14,.28,sea,1.54);hoop(g,1.42,.067,TURQ,.26);
    radial(g,12,(h,i)=>add(h,rock(.31,0),i%2?TURQ:sea,0,.3,1.15,0,i,0,1.55,.992,1.2));
    const p=node(g,0,2.18,0);
    add(p,torus(1.49,.132,40,7),oak);add(p,torus(1.46,.045,36,5),GOLD,0,0,.112);
    around(10,a=>{
      const h=node(p,0,0,0,0,0,a);
      add(h,lathe([[.13,1.43],[.13,1.66],[.074,1.71],[.117,1.9],[0,1.96]],9),oak);
      add(h,cyl(.14,.14,.084,9),GOLD,0,1.65);add(h,octa(.091),GOLD,0,1.5,.13);
    });
    for(const d of sides){
      const pts=[[d*.26,.24,.16],[d*1.11,.56,.39],[d*1.67,1.26,.32],[d*1.81,1.94,.34],[d*1.59,2.18,.38],[d*1.46,1.98,.4]];
      const limb=horn(pts,u=>.31*(1-u**1.7),24,10);add(g,limb,coral);
      for(const u of [.22,.33,.435,.531,.617,.699,.779]){
        const v=limb.attributes.position;
        const idx=(1+Math.round(u*24))*11;
        const a=K.V().fromBufferAttribute(v,idx), b=K.V().fromBufferAttribute(v,idx+5);
        const m=a.lerp(b,.5),r=.31*(1-u**1.7);
        add(g,torus(r*.393,.036,8,4),IVORY,m.x,m.y,m.z+r-.018);
      }
    }
    const globe=spin(p,-.055);
    world(globe,.654,mint,GOLD);
    const o=orbit(p,0,1.091,.045,GOLD,.085,-.17,.305);
    planet(o,-1.09,0,0,.206,coral,IVORY);
    const ship=node(o,1.055,0,0,0,.35,.154,.87);
    add(ship,lathe([[0,-.17],[.21,-.15],[.32,.04],[0,.04]],9),oak,0,0,0,0,0,0,1.25,1,.64);
    add(ship,box(.045,.68,.045),oak,0,.32);
    for(let i=0;i<2;i++)add(ship,plate([[-.21,0],[.21,0],[.147,.213],[-.13,.213]],.078),IVORY,0,.095+.249*i,.04,0,0,0,1-.24*i,1,1);
    add(ship,plate([[0,0],[-.29,.095],[0,.14]],.045),coral,0,.6);
    const badge=node(g,0,.732,1.31,0,0,0,.811);
    add(badge,cyl(.585,.585,.24),ink,0,0,0,H);add(badge,torus(.58,.055,22,5),GOLD,0,0,.11);
    K.skull(badge,.87,0,-.048,.198,IVORY,ink);
  }],
  castle:['Roseglass Keep',g=>{
    const stone=paint('554483'),rose=paint('CF155E'),lilac=paint('CEBEFF');
    disc(g,1.34,.12,.24,stone,1.51,10);disc(g,1.35,.27,.086,GOLD,1.39,10);
    disc(g,1.21,.51,.41,lilac,1.3,10);disc(g,1.28,.755,.116,stone,1.25,10);
    radial(g,10,h=>{
      add(h,plate([[-.12,0],[.12,0],[.12,.22],[0,.33],[-.12,.22]],.062),rose,0,.331,1.195);
      spark(h,0,.48,1.25,.073,PINK);add(h,box(.26,.21,.22),lilac,0,.87,1.12);
    },PI/10);
    for(const d of sides)for(const e of sides){
      const h=node(g,d*1.189,0,e*.58,0,0,0,e>0?.79:1.06);
      disc(h,.304,.736,1.472,lilac,.412,8);disc(h,.405,1.46,.22,stone,.316,8);
      disc(h,.451,1.61,.095,GOLD,.45,8);add(h,cone(.445,1.19,8),rose,0,2.24);
      disc(h,.29,2.13,.063,GOLD,.31,8);spark(h,0,2.92,0,.144,SUN);
      radial(h,4,u=>add(u,plate([[-.08,0],[.08,0],[.08,.3],[0,.45],[-.08,.3]],.063),stone,0,.862,.339));
    }
    const p=node(g,0,2.56,0);
    add(p,torus(1.45,.09,40,6),GOLD);
    around(12,(a,i)=>{
      const h=node(p,0,0,0,0,0,a);
      add(h,plate([[0,1.04],[-.365,1.34],[0,1.65],[.365,1.34]],.084),stone);
      for(const d of sides)add(h,octa(.223),i%2?rose:PINK,0,1.34,.085*d,0,0,0,.88,1.14,.35);
      add(h,octa(.098),GOLD,0,1.65);
    });
    disc(g,.14,.936,.296,GOLD,.285);
    const core=move(p,'spin','z',.044,0);
    sun(core,.485,PINK,GOLD,12);
    for(const d of sides)add(core,K.star(.32,.065,6),IVORY,0,0,d*.464);
    const o=orbit(p,0,1.018,.036,GOLD,.13,.4,.29);
    planet(o,1.018,0,0,.238,rose,SUN);planet(o,-1.018,0,0,.187,IVORY);
    const b=node(g,0,.85,1.28);
    add(b,plate([[-.39,.32],[.39,.32],[.32,-.18],[0,-.47],[-.32,-.18]],.15,.036),GOLD);
    add(b,plate([[-.327,.27],[.327,.27],[.266,-.14],[0,-.37],[-.266,-.14]],.08),rose,0,0,.103);
    add(b,K.star(.196,.05,4),IVORY,0,0,.162);
  }],
  pharaoh:['Khepri Sunrise',g=>{
    const jade=paint('06CEBD'),hot=glow('FF7030');
    for(let i=0;i<3;i++){
      const h=node(g,0,i*.245,0,0,PI/4),r=1.69-i*.25;
      disc(h,r-.13,.123,.236,i===1?LAPIS:GOLD,r,4);disc(h,r-.142,.232,.055,i===1?jade:ink,r-.1,4);
      radial(h,4,u=>{for(let k=-2;k<=2;k++)add(u,octa(.081),i===1?GOLD:LAPIS,k*.28,.118,(r-.058)*.707);},PI/4);
    }
    for(const d of sides){
      const w=node(g,0,.85,0);
      const wing=(pts,c,z,t)=>add(w,plate(pts.map(([x,y])=>[x*d,y]),t,.022),c,0,0,z);
      wing([[.22,.26],[.66,.92],[1.41,1.05],[2.21,1.63],[2.01,.92],[1.73,.58],[1.22,.26],[.6,.12]],GOLD,0,.249);
      for(const e of sides){
        wing([[.5,.51],[.74,.825],[1.45,.97],[2.1,1.45],[1.85,1.01],[1.28,.64]],jade,e*.14,.042);
        for(let i=0;i<6;i++){
          const x=.56+i*.226,y=.56+i*i*.017;
          wing([[x,y],[x+.176,y+.062],[x+.44,y-.48],[x+.395,y-.65],[x+.208,y-.52]],i%2?LAPIS:jade,e*.182,.052);
        }
      }
      add(g,horn([[d*.32,1.69,0],[d*.79,2.06,0],[d*.62,2.62,0],[d*.48,2.68,0]],u=>.087-.039*u,10,6),GOLD);
    }
    add(g,ball(.68),GOLD,0,1.385,0,0,0,0,1,1.12,.72);
    for(const d of sides)for(const e of sides)add(g,ball(.39,10),LAPIS,d*.28,1.29,e*.294,0,0,-d*.15,.72,1.39,.56);
    add(g,ball(.414,12),jade,0,1.962,0,0,0,0,1,.76,1);
    for(const e of sides){
      for(const d of sides)add(g,octa(.084),ink,d*.19,2,e*.346);
      spark(g,0,1.4,.529*e,.16,hot);
    }
    const p=node(g,0,3.128,0);
    sun(p,.59,SUN,hot,12);
    for(const e of sides){
      const u=node(p,0,0,e*.578);
      add(u,K.star(.354,.078,8,.52),GOLD);
      add(u,octa(.168),hot,0,0,e*.054,0,0,0,.85,1.28,.558);
    }
    add(p,torus(.881,.047,36,6),GOLD);
    const o=orbit(p,0,1.36,.039,GOLD,.097,.22,.25);
    planet(o,1.36,0,0,.26,LAPIS,jade);planet(o,-1.36,0,0,.214,hot);
    for(const d of sides)add(o,octa(.107),jade,0,0,d*1.36);
  }],
  ice:['Frostmoon Vale',g=>{
    const blue=paint('264AAA'),aurora=glow('70FFEB');
    disc(g,1.42,.21,.42,blue,1.22,12);disc(g,1.49,.442,.143,SNOW,1.412,12);
    radial(g,18,(h,i)=>add(h,cone(.105,.21+i%4*.07,5),ICE,0,.305-i%4*.035,1.419,PI));
    for(const d of sides){
      for(let i=0;i<3;i++){
        const h=node(g,d*(.72+i*.26),.47,.64-i*.5,0,0,0,[.64,1,.78][i]);
        add(h,cyl(.084,.117,.38,6),blue,0,.16);
        for(let j=0;j<3;j++){
          add(h,cone(.43-.085*j,.702,7),blue,0,.52+j*.302);
          add(h,cone(.39-.085*j,.738,7),SNOW,0,.646+j*.302);
        }
      }
    }
    K.crystals(g,9,.175,.89,[ICE,aurora],.65,29,.45);
    const p=node(g,0,2.188,-.57,0,0,.41);
    const cres=(r,s)=>{
      const pts=[];
      for(let i=0;i<=24;i++){const a=.84+(TAU-1.68)*i/24;pts.push([r*cos(a),r*sin(a)]);}
      for(let i=1;i<24;i++){const a=TAU-.84-(TAU-1.68)*i/24;pts.push([r*cos(a)+s*(1-cos(a)/cos(.84)),(r-.24*(1-cos(a)/cos(.84)))*sin(a)]);}
      return pts;
    };
    add(p,plate(cres(1.732,.219),.325,.038),ICE);
    for(const d of sides)add(p,plate(cres(1.68,.16),.034),SNOW,0,0,d*.197);
    for(let i=0;i<7;i++){
      const a=1.24+.55*i;
      for(const d of sides)spark(p,1.49*cos(a),1.49*sin(a),d*.235,.094,blue);
    }
    const h=node(g,.218,2.456,.225);
    const f=move(h,'spin','z',.048,0);
    around(6,a=>{
      const u=node(f,0,0,0,0,0,a);
      add(u,crystal(.091,.81,5),aurora);
      for(const d of sides)add(u,crystal(.064,.315,5),SNOW,0,.37,0,0,0,d*.79);
    });
    add(f,rock(.33),ICE);
    const o=orbit(h,0,1.099,.046,SILVER,.121,-.37,.24);
    planet(o,1.099,0,0,.292,blue,aurora);planet(o,-1.099,0,0,.197,SNOW);
    for(const d of sides)spark(o,0,0,d*1.099,.117,aurora);
    const b=node(g,0,.735,1.031);
    add(b,box(.68,.48,.64),blue);add(b,box(.574,.574,.794),SNOW,0,.348,0,0,0,PI/4);
    add(b,box(.225,.31,.064),SUN,0,-.062,.33);add(b,box(.139,.34,.17),blue, .202,.641,-.125);
    for(const d of sides)add(b,box(.056,.181,.203),SUN,d*.341,0,0);
  }],
  dino:['Jurassic Junior',g=>{
    const grass=paint('118453'),skin=paint('29CDB2'), mango=paint('FF8521'),soil=grass;
    disc(g,1.48,.155,.31,soil,1.33,11);disc(g,1.39,.338,.185,grass,1.55,11);
    radial(g,9,(h,i)=>{
      for(const d of sides)add(h,horn([[0,.31,1.21],[d*.14,.56,1.396],[d*.33,.57+.22*(i%2),1.6]],u=>.155*sin(PI*u),5,4),d>0?LIME:grass);
    });
    for(const d of sides){
      const u=node(g,d*.966,.396,-.695,0,d*.414);
      for(let i=-2;i<=2;i++){
        const k=node(u,0,0,0,0,i*.65,-d*.62);
        add(k,horn([[0,0,0],[0,.59,.066],[0,.845,.478],[0,.713,.814]],v=>.192*sin(v*PI),8,4),i%2?grass:LIME);
      }
    }
    const body=node(g,.06,0,.13);
    add(body,ball(1,16),skin,0,1,0,0,0,0,.979,.67,.67);
    add(body,ball(.68,12),IVORY,0,.904,.141,0,0,0,1.21,.828,.831);
    for(const d of sides)for(const e of sides){
      const l=node(body,d*.49,0,e*.394);
      disc(l,.197,.74,.636,skin,.26,9);
      for(let i=-1;i<=1;i++)add(l,rock(.079,0),IVORY,i*.123,.48,e*(.245-.037*abs(i)));
    }
    add(body,horn([[.59,1.11,0],[1.18,.95,-.13],[1.69,1.212,-.231],[1.82,1.721,-.11]],u=>.436*(1-u),12,8),skin);
    add(body,horn([[-.41,1.021,0],[-.894,1.33,0],[-1.18,1.898,.117],[-1.205,2.318,.17]],u=>.478-.179*u,12,10),skin);
    for(let i=0;i<5;i++)add(body,cone(.158,.41,6),mango,-.86-i*.077,1.68+i*.173,-.207,-.87);
    for(let i=0;i<3;i++)add(body,rock(.103-i*.014),grass,.04+i*.218,1.226,.607-i*.041);
    const h=node(move(body,'swing','z',.097,.36,-1.23,2.374,.18),0,0,0,0,.542,.105,1.1);
    add(h,ball(.599,16),skin,0,.113,0,0,0,0,1,.935,.935);
    add(h,ball(.464,12),skin,0,-.061,.352,0,0,0,1.073,.731,1);
    add(h,ball(.402,12),IVORY,0,-.198,.338,0,0,0,1.094,.588,1.12);
    for(const d of sides){
      const e=node(h,d*.343,.185,.383,0,d*.619);
      add(e,ball(.209,10),ink,0,0,0,0,0,0,.832,1.189,.507);
      add(e,ball(.059,7),IVORY,.032,.074,.106);
      add(h,rock(.047),ink,d*.174,.082,.744);
      add(h,cone(.128,.32,6),mango,d*.229,.641,-.12,-.281,0,-d*.32);
    }
    add(h,tube([[-.178,-.133,.774],[0,-.179,.786],[.178,-.133,.774]],.017,6,4),ink);
    const p=node(body,.679,2.947,-.213);
    disc(p,.154,-1.084,1.12,mango,.294);
    disc(p,.251,-.667,.104,IVORY,.217);
    disc(p,.328,-1.398,.134,IVORY,.381);
    const z=p;
    world(z,.641,SUN,grass);
    const o=orbit(p,0,1.135,.047,IVORY,.116,-.226,.203);
    for(const d of sides){
      const e=planet(o,d*1.135,0,0,.262,d>0?mango:IVORY,d>0?IVORY:null);
      if(d<0){e.scale.y*=1.221;radial(e,5,u=>add(u,rock(.22,0),mango,0,.198,.955));}
      spark(o,0,0,d*1.135,.114,SUN);
    }
  }],
  lava:['Doomrock Rising',g=>{
    const ash=paint('44304B'),coal=paint('211932'),rust=paint('B32A22');
    disc(g,1.499,.088,.176,coal,1.45,11);disc(g,1.471,.212,.118,LAVA,1.47,11);
    disc(g,.647,.692,.869,rust,1.416,10);disc(g,.611,1.127,.146,SUN,.654,10);
    radial(g,10,(h,i)=>{
      const p=node(h,0,.178,1.156,-.489);
      add(p,flat(cyl(.279,.439,1.055,5)),i%2?coal:ash,0,.469);
      add(p,crystal(.26,.68+i%3*.175,5),coal,0,.709,0,.238);
      add(h,rock(.374,0),ash,0,.266,1.41,0,i,0,1,.664,1);
    });
    for(const d of sides){
      add(g,horn([[d*.983,.384,0],[d*1.566,.929,0],[d*1.7,1.78,0],[d*1.446,2.203,0]],u=>.39*(1-u**1.29),11,7),coal);
      for(let i=0;i<3;i++)add(g,octa(.163-i*.024),LAVA,d*(1.47+i*.09),.82+i*.314,.316-i*.049,0,0,-d*(.47-.198*i),.716,1.51,.565);
    }
    for(const a of [1.57,2.246,2.86,3.46,4.13,4.71]){
      const u=node(g,0,0,0,0,a);
      add(u,horn([[0,1.172,.607],[.056,.971,.841],[-.056,.71,1.113],[.067,.476,1.312],[0,.227,1.502]],v=>.058+.037*v,9,5),LAVA);
    }
    const face=node(g,0,.676,1.241,-.39);
    for(const d of sides){
      add(face,rock(.44,0),coal,d*.342,0,0,0,0,d*.384,1.17,.831,.63);
      add(face,octa(.289),SUN,d*.336,.026,.227,0,0,d*.414,1,.426,.296);
      add(face,cone(.094,.332,5),IVORY,d*.213,-.263,.231,PI);
    }
    const p=node(g,0,2.671,0);
    const h=spin(p,.071);
    add(h,ball(.914,22),LAVA);
    // Ogni placca ha un bordo scuro e un dorso sfaccettato.
    const q=rock(1,1).attributes.position;
    for(let i=0;i<q.count;i+=3){
      const v=[0,1,2].map(j=>K.V().fromBufferAttribute(q,i+j)),m=v[0].clone().add(v[1]).add(v[2]).normalize();
      const a=v[0].clone().sub(v[1]).normalize(),b=m.clone().cross(a);
      const s=node(h,m.x*.917,m.y*.917,m.z*.917);
      s.quaternion.setFromUnitVectors(K.V(0,0,1),m);
      a.set(1,0,0).applyQuaternion(s.quaternion);b.crossVectors(m,a);
      add(s,plate(v.map(t=>[t.dot(a)*.693,t.dot(b)*.693]),.116,.01),i%4?coal:ash);
    }
    const o=orbit(p,0,1.365,.051,SUN,-.123,.416,.257);
    planet(o,1.369,0,0,.28,rust,LAVA);planet(o,-1.369,0,0,.231,SUN);
    around(12,(a,i)=>{if(i%6)add(o,rock(.094+i%3*.039,0),i%3?ash:LAVA,1.369*cos(a),0,1.369*sin(a),a,i);});
    const f=move(g,'bob','y',.113,.53);
    around(14,(a,i)=>spark(f,(1.06+i%3*.379)*cos(a),1.39+i*13%9*.287,sin(a)*1.31,.045+i%4*.024,SUN));
  }],
  space:['Midnight Gravity',g=>{
    const violet=paint('803BD6'),black=paint('100D29'),berry=paint('F33496');
    disc(g,1.21,.126,.252,black,1.354);hoop(g,1.286,.047,CYAN,.119);
    disc(g,.68,.427,.385,plum,1.202);
    radial(g,13,(h,i)=>{
      add(h,ball(.315+i%3*.094,9),i%2?plum:violet,0,.426+i%4*.081,.984);
      spark(h,0,.557+i%4*.065,1.38,.066+i%3*.042,i%2?CYAN:IVORY);
    });
    const p=node(g,0,2.524,0,.496,0,.437);
    add(p,ball(.873,22),black);
    add(p,torus(.909,.076,44,6),IVORY);
    add(p,torus(1.047,.072,42,5),PINK);
    const o=orbit(p,0,1.705,.033,CYAN,.074,-.083,-.134);
    for(const [r,c,t] of [[1.134,PINK,.075],[1.299,violet,.116],[1.483,CYAN,.032]])hoop(p,r,t,c);
    planet(o,1.705,0,0,.361,berry,IVORY,.46,16);
    planet(o,-1.705,0,0,.273,CYAN,violet);
    for(const d of sides){
      const h=node(o,0,0,0,0,d*H);
      add(h,K.star(.198,.092,4),IVORY,1.705,0,0);
      add(h,horn([[1.705,0,0],[1.64,0,.54],[1.09,0,1.311]],u=>.093*(1-u),8,5),PINK);
    }
    const f=spin(g,-.083);
    around(3,(a,i)=>{
      const pts=Array.from({length:9},(_,j)=>[sin(a+j*.29)*(.89-j*.067),.479+j*.159,cos(a+j*.29)*(.89-j*.067)]);
      add(f,horn(pts,u=>.151-.102*u,16,6),[PINK,CYAN,CYAN][i]);
    });
    for(const d of sides){
      add(g,K.star(.297,.102,5),IVORY,0,.53,d*1.374);
      for(const [x,y,r] of [[.56,3.938,.121],[1.113,3.82,.074],[-1.44,2.863,.127],[-1.117,3.435,.056],[1.43,1.982,.093]])
        spark(g,x,y,d*.461,r,d>0?IVORY:CYAN);
    }
  }]
};
