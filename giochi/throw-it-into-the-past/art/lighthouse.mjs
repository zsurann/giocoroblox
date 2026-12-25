import * as K from './kit.mjs';
const {PI,TAU,sin,cos,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,horn,tube,extrude,shape,flat,paint,glow,GOLD,IVORY,SUN,CYAN,SNOW,ICE,TURQ,LAPIS,LIGHT}=K;
const ink=paint('17203D'), red=paint('E82342'), sea=paint('087EA2'), wine=paint('632136'), pink=paint('FF548D'), plum=paint('5125A2'), fern=paint('88D929');
const sides=[-1,1], plate=(p,t=.08,b=0)=>extrude(shape(p),t,b);
const hoop=(g,y,r,t,c,n=20)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const turn=(g,a,y=0)=>node(g,0,y,0,0,a);
const drum=(g,y,h,r,c,b=r,n=16)=>add(g,cyl(r,b,h,n),c,0,y+h/2,0);
const oval=(g,c,x,y,z,w,h,d,n=9)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,d);
function disc(g,c,x,y,z,r,t,n=16){add(g,cyl(r,r,t,n),c,x,y,z,PI/2)}
function flag(g,y,c,t,s=1){
  const h=node(g,0,y,0,0,0,0,s); drum(h,0,.65,.035,t,.035,6); add(h,octa(.085),t,0,.66,0);
  const f=move(h,'swing','y',.24,.63,0,.52,0);
  add(f,plate([[0,.09],[-.42,.16],[-.92,.04],[-.68,-.09],[-.84,-.26],[-.41,-.16],[0,-.22]],.055),c);
}
function lamp(g,y,s,c,t,l,n=6){
  const h=node(g,0,y,0,0,0,0,s);
  add(h,lathe([[0,-.24],[.46,-.24],[.78,-.06],[.78,.04],[0,.04]],16),c);
  hoop(h,.03,.76,.043,t,16);
  around(n,a=>{const p=turn(h,a);add(p,box(.055,.88,.065),c,0,.46,.56);add(p,box(.045,.29,.045),t,0,.17,.74)},PI/n);
  hoop(h,.31,.74,.031,t,16); drum(h,.86,.09,.64,t);
  const m=move(h,'spin','y',.145,0,0,.45,0);
  add(m,lathe([[0,-.41],[.26,-.41],[.38,-.24],[.38,.24],[.26,.41],[0,.41]],12),l);
  for(const d of sides){
    const p=turn(m,d*PI/2-.32);
    disc(p,t,0,0,.365,.255,.12,10);disc(p,LIGHT,0,0,.44,.196,.055,10);
    for(let j=-1;j<=1;j++)add(p,octa(1),l,0,.198*j,j?1.16:1.24,-.25*j,0,0,.052,.05,j?.31:.53);
  }
  return h;
}
function cap(g,c,t){
  add(g,lathe([[0,.93],[.75,.93],[.76,1],[.51,1.12],[.17,1.43],[0,1.46]],16),c);
  drum(g,1.38,.14,.13,t,.18,10);
}
function port(g,y,z,r,c,t){
  disc(g,t,0,y,z,r,.12,12);disc(g,c,0,y,z+.07,r*.71,.05,12);
}
function eyes(g,x,y,z,r,c=ink,w=IVORY){
  for(const d of sides){oval(g,c,d*x,y,z,r,r*1.22,r*.63);oval(g,w,d*x-.025,y+.047,z+r*.54,r*.37,r*.42,r*.2,6)}
}
function surf(g,r,c,foam){
  drum(g,0,.18,r,c,r*.93,20);
  around(14,(a,i)=>{const p=turn(g,a);oval(p,i%3?foam:c,0,.18,r-.16,.28,.09+i%3*.045,.17,6)});
}
export const lighthouse={
base:['Lighthouse',g=>{
  drum(g,0,.16,1.08,sea,.96); drum(g,.13,.34,.69,ink,.94,9);
  around(10,(a,i)=>add(turn(g,a),K.rock(.16,0),i%3?IVORY:sea,0,.18,.9,0,0,0,1.7,.72,1));
  for(let i=0;i<4;i++)drum(g,.44+i*.49,.49,.676-i*.075,i%2?IVORY:red,.751-i*.075,14);
  for(let i=0;i<3;i++)port(turn(g,i*1.77+.3),.72+i*.5,.7-i*.075,.165,SUN,ink);
  hoop(g,.44,.743,.036,GOLD,14);
  const h=lamp(g,2.51,1,ink,GOLD,SUN,5);cap(h,red,ink);flag(h,1.48,red,ink,.78);
}],
grandpa:['Ticktock Harbor',g=>{
  const oak=paint('763024'), green=paint('086060');
  K.foot(g,1.21,oak,null); drum(g,.54,.17,.94,green,1.04);hoop(g,.71,.89,.05,GOLD);
  drum(g,.67,1.84,.5,green,.76); drum(g,2.42,.32,.77,oak,.52);
  around(10,a=>{const p=turn(g,a);add(p,box(.067,1.89,.085),GOLD,0,1.59,.63,-.14);add(p,octa(.085),SUN,0,.46,1.02)},PI/10);
  for(const a of [0,PI]){
    const h=node(turn(g,a),0,1.56,.69);
    disc(h,oak,0,0,0,.81,.36,24);disc(h,IVORY,0,0,.2,.71,.075,24);
    add(h,torus(.71,.067,24,6),GOLD,0,0,.23);
    around(12,(b,i)=>add(h,box(i%3?.041:.077,i%3?.103:.16,.04),oak,sin(b)*.565,cos(b)*.565,.26,0,0,-b));
    for(const [speed,len,ang] of [[-.065,.49,-1],[-.006,.34,1]]){
      const m=move(h,'spin','z',speed,0,0,0,len>.4?.34:.29);
      add(m,box(.066,len,.04),green,-sin(ang)*len/2,cos(ang)*len/2,0,0,0,ang);
    }
    disc(h,GOLD,0,0,.38,.107,.075);
  }
  for(const d of sides){
    const h=turn(g,d*1.24);
    add(h,tube([[0,1.72,.53],[0,1.33,1],[0,1.51,1.26],[0,2,1.27]],.133,10,7),GOLD);
    const p=node(h,0,1.89,1.26,.62);
    add(p,lathe([[.11,0],[.17,.29],[.34,.57],[.62,.76],[.64,.83],[.57,.85],[.28,.6],[.11,.33],[0,.3]],14),GOLD);
    add(p,lathe([[0,.42],[.2,.52],[.39,.72],[.55,.825]],14),oak);hoop(p,.83,.62,.04,GOLD,14);
  }
  for(let i=0;i<3;i++)hoop(g,.84+i*.12,.73-i*.014,.035,GOLD,14);
  const h=lamp(g,2.85,1.12,green,GOLD,SUN);cap(h,green,GOLD);
  for(let i=0;i<3;i++)hoop(h,1.07+i*.115,.6-.13*i,.025,GOLD);
  add(h,torus(.18,.045,14,5),GOLD,0,1.66,0);
}],
pirate:['Kraken Rock',g=>{
  const coral=paint('F83364'), peach=paint('FFAC7B');
  surf(g,1.62,sea,IVORY);
  around(9,(a,i)=>add(turn(g,a),K.rock(.47,0),ink,0,.4,.98,0,i,0,1,.75+i%3*.27,1));
  const h=node(g,0,.28,0,0,0,.165);
  for(let i=0;i<5;i++)drum(h,i*.47,.47,.76-.066*i,i%2?IVORY:ink,.826-.066*i,12);
  for(let i=1;i<5;i++)hoop(h,i*.47,.76-.066*(i-1),.043,GOLD,12);
  around(4,a=>port(turn(h,a),2.1,.48,.139,SUN,GOLD));
  const l=lamp(h,2.49,1.08,ink,GOLD,SUN);cap(l,coral,GOLD);flag(l,1.5,ink,GOLD,1.04);
  const k=node(g,.35,1.06,.87,0,.16,-.12);
  oval(k,coral,0,0,0,.77,.74,.57,14);eyes(k,.32,-.04,.505,.148);
  add(k,torus(.115,.049,12,5),peach,0,-.22,.55);
  const tail=Array.from({length:12},(_,i)=>[.89*sin(1.23+i*.36),.34+i*.081,.89*cos(1.23+i*.36)]);
  add(h,horn(tail,u=>.21-.136*u,20,7),coral);
  tail.forEach(([x,y,z],i)=>add(h,octa(.086-i*.003),peach,x*(1.21-i*.013),y,z*(1.21-i*.013)));
  const hat=node(k,0,.53,.07,0,0,.15);
  oval(hat,ink,0,.15,0,.64,.42,.51);
  for(const a of [0,PI]){
    const p=turn(hat,a);
    add(p,plate([[-.95,.28],[-.53,.23],[-.22,.59],[.21,.59],[.53,.23],[.95,.28],[.55,-.09],[-.55,-.09]],.16,.03),ink,0,0,.38);
    add(p,tube([[-.95,.31,.47],[-.54,.27,.47],[-.22,.61,.47],[.22,.61,.47],[.54,.27,.47],[.95,.31,.47]],.033,12,5),GOLD);
  }
  K.skull(hat,.51,0,.26,.53,IVORY,ink);
  for(const d of sides){
    const p=node(g,d*.86,.48,.22);
    const path=[[0,0,0],[d*.58,.32,.03],[d*.83,1.24,0],[d*.52,1.48,.04],[d*.34,1.21,.12],[d*.49,1.09,.2]];
    add(p,horn(path,u=>.27*(1-u)+.027,18,8),coral);
    for(const [x,y,r] of [[.42,.23,.105],[.67,.49,.097],[.77,.78,.088],[.82,1.06,.076],[.77,1.32,.056]])oval(p,peach,d*x,y,r*2,.103,r,.055,6);
    add(k,horn([[0,-.32,0],[d*.54,-.6,.4],[d*.92,-.44,.5],[d*.81,-.25,.47]],u=>.232*(1-u)+.02,10,7),coral);
  }
}],
castle:['Heartlight Tower',g=>{
  const blush=paint('FFB9C3'), rose=glow('FF4989');
  drum(g,0,.14,1.84,plum,1.75,16);drum(g,.14,.066,1.81,TURQ,1.84);
  drum(g,.201,.315,1.46,blush,1.54,10);hoop(g,.48,1.48,.055,GOLD,10);
  around(10,a=>{
    const p=turn(g,a);
    add(p,box(.46,.32,.219),IVORY,0,.58,1.338);
    add(p,octa(.099),pink,0,.577,1.46);
  },PI/10);
  function roof(h,y,r){
    const p=node(h,0,y,0,0,0,0,r);
    for(let i=0;i<3;i++){
      const a=1-i*.29;
      drum(p,i*.45,.53,a-.38,plum,a,10);hoop(p,i*.45,a,.04,GOLD,10);
    }
    add(p,octa(.165),rose,0,1.5,0,0,0,0,1,1.7,1);
  }
  drum(g,.46,2.2,.615,IVORY,.86,10);drum(g,2.49,.24,.95,blush,.62,10);
  around(5,a=>{
    const h=turn(g,a);
    add(h,plate([[-.29,0],[-.29,1.06],[0,1.48],[.29,1.06],[.29,0]],.125,.028),plum,0,.82,.74,-.11);
    add(h,plate([[-.204,0],[-.204,.98],[0,1.28],[.204,.98],[.204,0]],.045),rose,0,.89,.849,-.11);
    add(h,box(.045,1.1,.04),GOLD,0,1.45,.825,-.11);
    add(h,octa(.127),IVORY,0,1.74,.807,0,0,0,1,1.45,.5);
    add(turn(g,a+.63),box(.145,2,.18),blush,0,1.54,.76,-.11);
  });
  for(const d of sides){
    const h=node(g,d*1.223,.365,-.04);
    drum(h,0,1.31,.34,IVORY,.45,10);drum(h,1.27,.27,.49,blush,.33,10);
    around(5,a=>{const p=turn(h,a);add(p,octa(.15),plum,0,1,.36,0,0,0,.72,2,.4);add(p,box(.2,.22,.14),IVORY,0,1.58,.4)});
    roof(h,1.74,.56);
    for(const a of [0,PI]){
      const p=turn(h,a);
      add(p,plate([[-.23,0],[.23,0],[.23,-.58],[0,-.8],[-.23,-.58]],.06),pink,0,1.43,.476);
      add(p,K.star(.135,.04,4),GOLD,0,1.09,.535);
    }
  }
  for(const a of [0,PI]){
    const h=node(turn(g,a),0,1.033,1.031);
    disc(h,blush,0,0,-.203,.526,.409);
    disc(h,plum,0,0,0,.485,.27);add(h,torus(.46,.047,18,5),GOLD,0,0,.15);
    around(8,b=>add(h,octa(.148),pink,.255*sin(b),.255*cos(b),.16,0,0,-b,.65,1,.51));
    add(h,K.heart(.155,.067),LIGHT,0,0,.26);
  }
  const l=lamp(g,2.86,1.16,plum,GOLD,rose,5);roof(l,.966,.84);flag(l,2.28,pink,GOLD,.84);
}],
pharaoh:['Beacon of the Nile',g=>{
  const sand=paint('F5BC61');
  for(let i=0;i<4;i++)add(g,box(2.48-i*.28,.19,2.19-i*.26),i===1?LAPIS:i===3?GOLD:sand,0,.095+i*.19,0);
  for(let i=0;i<5;i++)add(g,box(.77,.14,.29),GOLD,0,.07+i*.14,1.48-i*.137);
  for(const d of sides)for(const e of sides){
    const p=node(g,.917*d,.35,.799*e);
    drum(p,0,.62,.097,LAPIS,.163,4);add(p,cone(.133,.285,4),GOLD,0,.752,0);
    add(p,octa(.071),TURQ,0,.421,e*.121);
  }
  drum(g,.72,1.27,.51,LAPIS,.82,10);
  for(const d of sides){
    const p=node(g,d*.46,1.22,0);
    for(let i=0;i<6;i++){
      const h=node(p,0,i*.058,-i*.065,0,0,-d*(1.86-i*.226));
      const len=1+i*.133;
      add(h,plate([[-.15,0],[.15,0],[.11,len-.21],[0,len],[-.11,len-.21]],.15,.019),GOLD);
      for(const e of sides)add(h,octa(1),i%2?TURQ:LAPIS,0,len*.57,e*.108,0,0,0,.073,len*.39,.037);
    }
    add(g,plate([[-.21,0],[-.28,.88],[0,1.26],[.28,.88],[.21,0]],.68,.03),LAPIS,d*.62,1.04,0,0,0,d*.17);
    for(let i=0;i<5;i++)add(g,box(.48,.079,.74),GOLD,d*(.62-i*.034),1.12+i*.18,0,0,0,d*.17);
  }
  for(const a of [0,PI]){
    const p=turn(g,a);
    add(p,K.cut(.28),TURQ,0,1.04,.78,PI/2);
    for(let i=0;i<3;i++)add(p,tube([[-.59,1.42+i*.12,.46],[0,1.18+i*.12,.74],[.59,1.42+i*.12,.46]],.056,8,6),GOLD);
  }
  const h=node(g,0,2.05,.15);
  oval(h,ink,0,0,0,.77,.685,.68,14);
  for(const d of sides){
    const p=node(h,d*.47,.22,0,0,0,-d*.34);
    add(p,plate([[-.24,0],[-.22,.56],[0,.987],[.26,.51],[.24,0]],.29,.045),ink);
    add(p,plate([[-.15,.15],[0,.915],[.155,.31],[.1,.12]],.055),GOLD,0,0,.2);
    add(h,octa(.19),SUN,d*.349,.04,.589,0,0,d*.34,1,.49,.55);
    add(h,box(.053,.19,.065),GOLD,d*.425,-.106,.55,0,0,-d*.2);
  }
  add(h,flat(cyl(.23,.41,.65,8)),ink,0,-.21,.77,PI/2);oval(h,GOLD,0,-.16,1.096,.195,.116,.085);
  add(h,octa(.18),TURQ,0,.39,.578,0,0,0,1,1.35,.6);
  for(let i=0;i<3;i++)add(h,octa(.132-i*.021),GOLD,0,.246-i*.205,-.648,0,0,0,1,1,.68);
  const l=lamp(g,2.88,.97,LAPIS,GOLD,SUN,5);
  drum(l,.95,.19,.44,GOLD,.73);oval(l,SUN,0,1.448,0,.386,.386,.386,12);
  add(l,torus(.423,.05,20,6),GOLD,0,1.448,0);
  for(const d of sides)add(l,K.star(.229,.046,4),LIGHT,0,1.448,d*.376);
  around(12,a=>add(l,octa(.111),GOLD,sin(a)*.49,1.448+cos(a)*.49,0,0,0,-a,.64,1.5,.55));
}],
ice:['Penguin Passage',g=>{
  const deep=paint('3051AE');
  drum(g,0,.21,1.57,deep,1.43,12);drum(g,.21,.22,1.42,ICE,1.59,12);drum(g,.43,.09,1.45,SNOW,1.45,12);
  drum(g,.51,2.18,.49,deep,.86,12);
  around(8,a=>{const p=turn(g,a);add(p,octa(1),ICE,0,1.56,.69,-.17,0,0,.22,1.22,.08)});
  for(let i=0;i<30;i++){
    const p=turn(g,-.3+i*.28,.54+i*.069),r=1.15-i*.012;
    add(p,box(.42,.16,.54),SNOW,0,0,r-.19,0,0,.21);
    if(i%2)add(p,cone(.085,.26+i%5*.085,5),ICE,0,-.19,r,PI);
  }
  function penguin(p,s){
    const h=node(p,0,0,0,0,0,0,s);
    for(const d of sides){
      oval(h,GOLD,.115*d,.056,.08,.109,.06,.155,6);
      add(h,ball(1,7),ink,d*.244,.313,0,0,0,d*.58,.08,.206,.109);
    }
    oval(h,ink,0,.38,0,.273,.355,.245);oval(h,SNOW,0,.32,.124,.213,.255,.148);
    oval(h,ink,0,.734,.013,.309,.295,.274,10);
    for(const d of sides)oval(h,SNOW,d*.092,.708,.19,.147,.173,.103,7);
    eyes(h,.112,.744,.282,.048,ink,SNOW);
    add(h,octa(.089),GOLD,0,.652,.303,0,0,0,1,.65,1.3);
    hoop(h,.524,.254,.058,red,12);add(h,box(.112,.28,.083),red,.133,.4,.247,0,0,.2);
  }
  for(const i of [3,10,19])penguin(node(turn(g,i*.28-.3),0,.61+i*.069,1.014-i*.012,0,i===19?1.365:-.54),.802);
  for(const d of sides)for(let i=0;i<4;i++)add(g,K.crystal(.198,1.61-i*.351),[ICE,CYAN,deep,ICE][i],d*(.974+i*.085),.445,-.734+i*.298,.094,0,-d*(.321+i*.069));
  const l=lamp(g,2.81,1.13,deep,SNOW,CYAN);
  drum(l,.91,.15,.58,SNOW,.82);K.icicles(l,.702,10,1.01);
  around(7,a=>add(turn(l,a),K.crystal(.178,.72),ICE,0,1,.36,.44));
  add(l,K.crystal(.32,1.014),deep,0,.98,0);
  const f=move(l,'spin','y',.113,0,0,2.026,0);
  around(6,a=>{
    const p=node(f,0,0,0,0,0,a);
    add(p,box(.057,.47,.077),SNOW,0,.235,0);
    for(const d of sides)add(p,box(.049,.172,.067),SNOW,d*.059,.314,0,0,0,-d*.819);
  });
  add(f,octa(.148),CYAN);
}],
dino:['Bronto Bay',g=>{
  const jade=paint('00AE88'),bark=paint('904024');
  drum(g,0,.21,1.67,bark,1.51,14);drum(g,.21,.16,1.59,jade,1.69,14);
  drum(g,.366,.047,1.55,K.SAND,1.598,14);
  around(13,(a,i)=>add(turn(g,a),K.rock(.118,0),i%3?IVORY:jade,0,.325,1.57,0,0,0,1.49,.68,1));
  const h=node(g,-.19,.36,-.06,0,-.24);
  oval(h,jade,0,.81,0,1.08,.71,.845,13);
  for(const d of sides)for(const e of sides){
    const p=node(h,d*.633,0,e*.486);
    drum(p,0,.81,.29,jade,.252,9);
    for(let i=-1;i<=1;i++)oval(p,IVORY,i*.12,.089,e*.211,.066,.097,.064,6);
  }
  add(h,horn([[-.69,.77,0],[-1.41,.56,0],[-1.86,.85,.04],[-1.77,1.31,.12]],u=>.45*(1-u),11,8),jade);
  for(let i=0;i<4;i++)add(h,octa(.16),fern,-.99-i*.22,.984+.044*(i-1)**2,0);
  for(const a of [0,PI])for(let i=-2;i<=2;i++)oval(turn(h,a),fern,i*.305,.94+(i%2)*.095,.817-i*i*.037,.103,.112,.049,6);
  const neck=node(h,.77,.64,.24);
  add(neck,horn([[0,0,0],[.44,.47,0],[.63,1.45,.03],[.54,1.73,.1]],u=>.426-.187*u,12,10),jade);
  add(neck,horn([[0,.04,.31],[.44,.47,.26],[.63,1.45,.21]],u=>.164-.05*u,9,7),IVORY);
  const face=node(neck,.6,1.65,.11,0,.1);
  oval(face,jade,0,0,0,.56,.516,.492,12);oval(face,jade,0,-.167,.355,.482,.31,.415,12);
  eyes(face,.293,.097,.372,.124);
  for(const d of sides){
    oval(face,ink,d*.134,-.102,.746,.039,.05,.035,6);
    oval(face,red,d*.407,-.092,.45,.083,.044,.04,7);
    add(face,octa(.16),fern,d*.273,.393,-.07,0,0,-d*.48,1,1.66,1);
  }
  add(face,tube([[-.238,-.25,.713],[0,-.31,.732],[.238,-.25,.713]],.019,6,4),ink);
  const t=node(h,-.225,1.2,0);
  drum(t,0,1.31,.435,bark,.592,12);
  around(10,a=>add(turn(t,a),box(.094,1.215,.094),GOLD,0,.65,.51,-.12));
  for(const y of [.28,1.09])hoop(t,y,.614-y*.125,.063,red);
  around(4,a=>port(turn(t,a),.705,.517,.17,SUN,bark));
  const l=lamp(t,1.433,1.07,bark,GOLD,SUN);
  drum(l,.945,.17,.46,red,.79);
  around(10,(a,i)=>add(turn(l,a),horn([[0,1.26,0],[0,1.38,.55],[0,i%2?.96:.76,1.03]],u=>.19*sin(PI*u)+.013,7,4),i%2?fern:jade));
  drum(l,1.18,.228,.21,GOLD,.135,8);add(l,K.cut(.3),SUN,0,1.51,0,PI);
  for(const a of [-1.24,-.65,.51,2.15,3.4]){
    const p=node(turn(g,a),0,.36,1.29);
    for(let i=-2;i<=2;i++)add(p,octa(.167),i%2?jade:fern,0,.138,0,.4,0,i*.55,.58,2.32,.63);
  }
  for(let i=-1;i<=1;i++){
    const p=node(g,-.32+i*.267,.543,1.32-.142*i*i,0,0,-.24*i);
    oval(p,IVORY,0,0,0,.177,.258,.177,8);
    for(const d of sides)oval(p,jade,.065*d,.073*d,.144,.047,.059,.025,6);
  }
  for(const d of sides)add(t,box(.049,1.29,.066),bark,d*.172,.621,-.602,.112);
  for(let i=0;i<6;i++)add(t,box(.427,.054,.073),GOLD,0,.134+i*.201,-.665+i*.022);
}],
lava:['Emberfang Light',g=>{
  const ash=paint('36263F'), ruby=paint('F43832'),fire=glow('FF5316');
  drum(g,0,.18,1.49,ash,1.34,10);drum(g,.18,.15,1.43,fire,1.51,10);
  drum(g,.295,1.9,.437,fire,1.03,10);
  around(11,(a,i)=>{
    const h=turn(g,a),y=.44+(i*3%5)*.153;
    add(h,flat(cyl(.234,.33,y,6)),ash,0,.25+y*.5,1.113,-.19);
    add(h,flat(cyl(.126,.31,1.92,5)),ash,0,1.161,.765,-.29);
    add(h,octa(1),fire,0,1.132,.989,-.29,0,0,.046,.65,.046);
    add(h,tube([[0,.283,1.43],[.094,.242+y*.42,1.39],[-.09,.28+y*.684,1.324],[0,.25+y,1.17]],.036,5,4),fire);
    if(i%2)add(h,K.crystal(.148,.59),fire,0,.28,1.39,.42);
  });
  for(const d of sides){
    const w=node(g,.45*d,1.37,-.32,0,d*.244);
    const p=node(w,0,0,0,0,d===1?0:PI);
    add(p,plate([[0,0],[.43,1.3],[1.33,1.91],[1.71,1.77],[1.5,1.26],[1.55,.519],[1.21,.738],[.91,.69],[.68,.248],[.38,.46]],.103,.025),wine);
    add(p,horn([[0,0,0],[.43,1.3,0],[1.33,1.91,0],[1.78,1.81,0]],u=>.151*(1-u)+.039,12,7),ash);
    for(const e of sides){
      const z=e*.089;
      for(const path of [
        [[.16,.36,z],[.477,1.22,z],[1.306,1.837,z],[.719,.436,z],[.426,.627,z]],
        [[1.343,1.758,z],[1.431,1.27,z],[1.472,.717,z],[1.189,.869,z],[.981,.831,z]]
      ])add(p,plate(path.map(([x,y])=>[x,y]),.039),fire,0,0,z);
      add(p,horn([[1.34,1.889,z],[1.086,1.215,z],[.68,.25,z]],u=>.064-.045*u,6,5),SUN);
    }
    add(p,octa(.148),SUN,1.33,1.91,0);
  }
  const h=node(g,0,1.99,.236);
  oval(h,ruby,0,0,0,.914,.656,.81,12);
  for(const d of sides){
    add(h,horn([[d*.55,.18,0],[d*.926,.57,0],[d*1.01,1.28,0],[d*.933,1.395,0]],u=>.252*(1-u),10,7),ash);
    add(h,octa(.284),ash,d*.436,.097,.656,0,0,d*.413,1.23,.765,.53);
    add(h,octa(.21),SUN,d*.45,.08,.758,0,0,d*.413,1.13,.54,.53);
    add(h,octa(.094),ash,d*.456,.08,.875,0,0,0,.27,1,.42);
    for(let i=0;i<3;i++)add(h,octa(.225),i===1?fire:ruby,d*(.812-i*.063),.04-i*.222,.309,0,0,-d*(1.09+i*.33),.79,1.89,.57);
    add(h,cone(.091,.324,7),K.BONE,d*.34,-.571,1.034,PI);
  }
  for(let i=0;i<3;i++)add(h,octa(.159),fire,0,.383-i*.305,-.726,0,0,0,1,1.4,1);
  oval(h,ash,0,-.441,.804,.566,.242,.42);
  oval(h,ruby,0,-.277,.863,.599,.264,.456,12);
  for(const d of sides)oval(h,ash,d*.208,-.208,1.26,.09,.069,.055);
  add(h,octa(.192),fire,0,.368,.668,0,0,0,.76,1.45,.63);
  const l=lamp(g,2.758,1.1,ash,fire,SUN,5);
  drum(l,.945,.149,.54,ruby,.729,9);
  const f=move(l,'swing','z',.111,.77,0,1,0);
  add(f,horn([[0,0,0],[.05,.385,0],[-.135,.824,0],[.139,1.28,0]],u=>.426*(1-u**1.46),12,9),fire);
  around(6,a=>add(turn(f,a),horn([[0,.014,.319],[0,.343,.459],[0,.775,.368]],u=>.163*(1-u),6,6),SUN));
}],
space:['Starlight Station',g=>{
  const blue=paint('332288'),violet=paint('9551F4');
  drum(g,0,.14,1.083,ink,.911);hoop(g,.14,1.061,.046,CYAN);
  oval(g,blue,0,.445,0,1.179,.638,1.179,17);
  const p=node(g,0,.636,0,0,0,-.16);
  add(p,lathe([[1,.045],[1.558,.045],[1.558,-.045],[1,-.045],[1,.045]],32),violet);
  hoop(p,0,1.566,.048,pink,32);hoop(p,0,1.731,.026,CYAN,32);
  const m=move(p,'spin','y',.074,0);
  for(const d of sides){
    oval(m,pink,d*1.713,0,0,.287,.287,.287,10);
    hoop(node(m,d*1.713,0,0,.47,0,.34),0,.389,.031,LIGHT,16);
  }
  around(15,(a,i)=>add(turn(g,a),octa(.045+i%3*.017),LIGHT,0,.668+i%3*.1,1.102-i%3*.098,0,0,0,1,1.55,1));
  drum(g,.881,.345,.63,violet,.91);hoop(g,1.216,.645,.064,CYAN);
  drum(g,1.23,1.46,.441,SNOW,.613);
  around(3,a=>{
    const h=turn(g,a);
    add(h,plate([[-.16,0],[-.142,.865],[0,1.14],[.142,.865],[.16,0]],.11),blue,0,1.308,.561,-.115);
    for(let i=0;i<3;i++)disc(h,i===2?pink:CYAN,0,1.538+i*.253,.61-i*.029,.084,.052,9);
    const f=turn(g,a+PI/3);
    add(f,plate([[.421,.997],[1.24,.723],[1.18,1.169],[.466,2.293]],.194,.034),violet,0,0,0,0,-PI/2);
    add(f,plate([[.652,1.292],[1.119,.906],[1.053,1.164],[.652,1.819]],.291),pink,0,0,0,0,-PI/2);
  });
  const orbit=move(g,'spin','y',-.093,0,0,1.875,0);
  const axis=node(orbit,0,0,0,.243,0,.23);
  hoop(axis,0,1.304,.023,CYAN,32);
  for(const d of sides)add(axis,K.star(.194,.084),CYAN,d*1.304,0,0);
  drum(g,2.346,.228,.899,blue,.451);hoop(g,2.536,.863,.05,pink);
  const l=lamp(g,2.762,1.174,blue,CYAN,K.PINK,5);
  add(l,lathe([[0,.932],[.981,.932],[.953,1.029],[.526,1.189],[0,1.216]],20),SNOW);
  hoop(l,.944,.964,.058,violet);
  around(10,a=>add(turn(l,a),octa(.069),blue,0,1.105,.761));
  oval(l,blue,0,1.141,0,.491,.459,.491,12);hoop(l,1.225,.49,.033,CYAN);
  const s=node(l,0,1.818,0);
  add(s,K.star(.324,.117,4),LIGHT);add(s,octa(.142),pink);
}]
};

