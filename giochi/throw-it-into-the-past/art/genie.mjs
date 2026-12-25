import * as K from './kit.mjs';
const {add,node,move,PI,TAU,sin,cos,around,paint,glow,ball,rock,octa,cyl,cone,lathe,torus,horn,extrude,shape,flat,GOLD,IVORY,CYAN,SUN,PINK,SNOW,SILVER,RED,TURQ,LIME,LAVA}=K;
const ink=paint('191735'), plum=paint('612B46'), mint=glow('69FFCF'), violet=paint('8435CF'), coral=paint('FF6068'), sky=paint('51CFFF'), sides=[-1,1];
const oval=(g,c,x,y,z,w,h=w,b=w,r=0,n=12)=>add(g,ball(1,n),c,x,y,z,0,0,r,w,h,b);
const spike=(g,c,x,y,z,w,h=w,b=w,r=0)=>add(g,octa(1),c,x,y,z,0,0,r,w,h,b);
const rim=(g,c,y,r,t=.045,n=20)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const turn=(g,c,p,n=20)=>add(g,lathe(p,n),c);
const curl=(g,c,p,r,n=12,k=7)=>add(g,horn(p,typeof r==='number'?()=>r:r,n,k),c);
const slab=(g,c,p,z=0,t=.09,b=.02)=>add(g,extrude(shape(p),t,b),c,0,0,z);
// Due tinte sulla stessa curva, con una sola cucitura.
function tipped(g,c,t,p,r,n,k,split){
 const a=horn(p,r,n,k), b=a.clone(), ix=a.index.array, end=split*k*6;
 a.setIndex(Array.from(ix.slice(0,end))); b.setIndex(Array.from(ix.slice(end)));
 add(g,a,c);add(g,b,t);
}
function eyes(g,x,y,z,r,shine=IVORY,iris=sky){
 for(const d of sides){
  const h=node(g,d*x,y,z,0,d*.35,0,r);
  oval(h,ink,0,0,0,1,1.19,.58,0,10); oval(h,iris,0,-.61,.39,.64,.37,.15,0,8);
  oval(h,shine,-.27,.43,.5,.31,.36,.14,0,7); spike(h,shine,.37,-.26,.57,.13,.17,.06);
 }
}
function ears(g,c,p,x=.58,y=.47,z=0,h=.8){
 for(const d of sides){
  const a=node(g,x*d,y,z,0,d*.24,-d*.38);
  a.scale.y=h; slab(a,c,[[-.38,-.1],[-.22,.55],[0,1],[.22,.55],[.36,-.1]],0,.23,.06);
  slab(a,p,[[-.24,.06],[0,.81],[.24,.06]],.18,.045);
 }
}
function paw(g,c,x,y,z,r,claw){
 oval(g,c,x,y,z,r,r*1.18,r,.18*x,10);
 if(claw) for(let i=-1;i<=1;i++)spike(g,claw,x+i*r*.44,y-r*.59,z+r*(.81-.12*i*i),r*.18,r*.34,r*.18);
}
function nozzle(g,c,light,x=1.94,y=1.37,a=-.39,s=1){
 const h=node(g,x,y,0,0,0,a,s);
 turn(h,c,[[.13,-.37],[.18,-.18],[.32,-.04],[.33,.03],[.22,.03]],14);
 add(h,cyl(.24,.23,.07,14),light,0,.007,0);
}
function handle(g,c,y=0,s=1){
 const h=node(g,0,y,0,0,0,0,s);
 curl(h,c,[[-.79,.77,0],[-1.36,.6,0],[-1.78,1.02,0],[-1.77,1.48,0],[-1.39,1.63,0],[-.91,1.18,0]],u=>.085+.075*u,16);
}
function bowl(g,c,t,j,facets=20){
 turn(g,c,[[.34,.34],[.81,.52],[1.09,.79],[1.13,.91],[.98,1.1],[.56,1.28],[0,1.28]],facets);
 rim(g,t,.9,1.12,.064,facets); rim(g,t,1.28,.57);
 turn(g,t,[[.61,1.28],[.49,1.4],[.22,1.5],[.13,1.62],[0,1.62]],16);
 spike(g,j,0,1.65,0,.16,.23,.16);
}
function spout(g,c,t,j){
 curl(g,c,[[.72,.8,0],[1.29,.76,0],[1.64,.95,0],[1.9,1.32,0]],u=>.15+.29*(1-u)**2,12,10);
 nozzle(g,t,j);
}
function studs(g,c,j,r=1.15,y=.9,n=10){
 around(n,a=>{const h=node(g,r*sin(a),y,r*cos(a),0,a);
 spike(h,c,0,0,0,.155,.21,.105);spike(h,j,0,0,.062,.1,.145,.085)});
}
// La scia si assottiglia nel becco, che resta il fulcro del dondolio.
function spirit(g,c,l,y=3.4,x=1.94,b=1.37){
 const h=move(g,'swing','z',.043,.39,x,b,0), a=node(h,-x,-b);
 curl(a,c,[[x,b,0],[x+.07,b+.44,0],[1.41,b+.82,0],[.46,y-.96,0],[0,y-.4,0]],u=>.07+.51*u,20,10);
 for(const d of sides)curl(a,l,[[x,b,0],[x-.04,b+.42,d*.19],[1.33,b+.68,d*.24],[.46,y-1.08,d*.42],[.01,y-.57,d*.45]],u=>.125*sin(PI*u),14,5);
 for(const [i,j,r] of [[-1.84,2.14,.1],[-1.48,2.51,.065],[2.42,2.54,.095],[2.03,2.88,.065],[1.56,1.8,.05]])spike(a,l,i,j,.16,r,r*2,r);
 return node(a,0,y,0);
}
export const genie={
 base:['Genie Lamp',g=>{
 const purple=paint('5724AC');
 turn(g,GOLD,[[0,0],[.81,0],[.86,.11],[.66,.23],[.34,.31],[.34,.41]],16);
 rim(g,purple,.16,.77,.046,16); bowl(g,GOLD,purple,CYAN,16);rim(g,GOLD,1.317,.56,.045,12); handle(g,GOLD); spout(g,GOLD,GOLD,CYAN); studs(g,GOLD,CYAN,1.16,.9,6);
 const h=move(g,'swing','z',.12,.53,1.94,1.37,0);
 curl(h,CYAN,[[0,0,0],[.09,.41,0],[-.46,.89,0],[-.43,1.28,0],[-.04,1.41,0],[.09,1.19,0],[-.1,1.1,0]],u=>.21*sin(PI*u)+.025,18,6);
 for(const [x,y,r] of [[-.85,.64,.1],[.44,.85,.07],[-.72,1.57,.06]])spike(h,CYAN,x,y,0,r,r*2,r);
 }],
 grandpa:['Midnight Hoot',g=>{
 const wood=paint('913D28'), honey=paint('EE8D39');
 K.foot(node(g,0,0,0,0,0,0,.77),1.23,wood,SUN); bowl(g,wood,GOLD,SUN); handle(g,GOLD);
 curl(g,GOLD,[[.76,.83,0],[1.38,.78,0],[1.75,1.04,0],[1.94,1.37,0]],u=>.17+.21*(1-u)**3);
 const bell=node(g,1.94,1.37,0,0,0,-.42);
 turn(bell,GOLD,[[.16,-.36],[.26,-.13],[.56,.13],[.57,.21],[.49,.21],[.14,-.15]],12); add(bell,cyl(.34,.23,.08,12),SUN);
 for(const d of sides){
 const a=node(g,0,.85,1.04*d,0,d<0?PI:0);
 add(a,K.gear(.63,12),GOLD);add(a,cyl(.47,.47,.09,24),IVORY,0,0,.08,PI/2);
 around(12,t=>add(a,K.box(.035,.098,.04),ink,.375*sin(t),.375*cos(t),.14,0,0,-t));
 const m=move(a,'spin','z',-.16,0,0,0,.18);
 spike(m,wood,0,.13,0,.044,.19,.03);spike(m,wood,.09,0,0,.15,.045,.03);oval(m,wood,0,0,0,.068,.068,.06,0,7);
 }
 const h=spirit(g,honey,SUN,3.55);
 oval(h,wood,0,-.63,0,.74,.76,.64);oval(h,IVORY,0,-.71,.29,.54,.61,.43);
 oval(h,honey,0,0,0,1.06,.86,.79,0,16);
 for(const d of sides){
 const w=node(h,.6*d,-.52,0,0,0,d*.49);
 for(let i=0;i<3;i++)oval(w,i===1?honey:wood,d*(.28+i*.276),-.28+i*.048,0,.25,.72-i*.07,.24,-d*(.32+i*.025),10);
 oval(h,IVORY,.413*d,.03,.53,.52,.55,.28);add(h,torus(.4,.05,18,5),GOLD,d*.426,.04,.762,0,d*.27);
 spike(h,RED,.18*d,-.59,.762,.24,.18,.09);for(let i=0;i<3;i++)spike(h,wood,d*(.21+.253*i),.18-.103*i,-.765+.074*i,.1,.174,.061,d*.26);
 }
 eyes(h,.42,.04,.788,.258,IVORY,honey);spike(h,GOLD,0,-.19,.91,.17,.24,.16);
 const hat=node(h,-.12,.76,0,0,0,.17);
 add(hat,cyl(.84,.83,.1,20),ink);add(hat,cyl(.61,.52,.61),ink,0,.32,0);add(hat,cyl(.57,.56,.16),RED,0,.16,0);
 rim(hat,GOLD,.63,.6);add(hat,K.star(.209,.106,6,.67),GOLD,0,.23,.58);spike(hat,SUN,0,.23,.67,.1,.14,.08);
 }],
 pirate:['Captain Inky',g=>{
 const sea=paint('087987'), pink=paint('FF82C0');
 turn(g,sea,[[0,0],[1.18,0],[1.3,.12],[1.14,.3],[.54,.49]],18);
 around(10,(a,i)=>add(g,rock(1,0),i%2?TURQ:sea,1.09*sin(a),.234,1.09*cos(a),0,a,0,.49,.228,.39));
 const hull=node(g);hull.scale.set(1.28,1,.89);
 bowl(hull,plum,GOLD,SUN,14);rim(hull,GOLD,.6,.91,.036,14);
 handle(g,GOLD,.04,1.08);spout(g,plum,GOLD,SUN);
 for(const d of sides){
 for(let i=-2;i<=2;i++){const a=node(g,.49*i,.89,d*(1.01-.065*i*i),0,(d<0?PI:0)+d*i*.31);
 add(a,cyl(.17,.17,.11,10),GOLD,0,0,0,PI/2);add(a,cyl(.115,.115,.13,10),TURQ,0,0,.025,PI/2)}
 }
 const h=spirit(g,violet,pink,3.43);
 oval(h,violet,0,0,0,.99,.98,.85,0,16);
 for(const d of sides)for(let i=0;i<4;i++){
 const a=node(h,d*.32,-.46,.49-i*.32);
 const x=[.72,1.39,1.16,.88][i],y=[- .94,.44,.88,-.91][i],z=[.56,.18,-.42,-.65][i];
 const p=[[0,0,0],[d*x*.68,-.46,z*.6],[d*(x+.25),y*.55,z],[d*x,y,z],[d*(x-.22),y-.16,z]];
 curl(a,violet,p,u=>.267*(1-u)+.048,12,6);
 for(let j=1;j<=3;j+=2){const [X,Y,Z]=p[j];add(a,rock(1,0),pink,X,Y,Z+.245-j*.046,0,0,0,.101,.1,.066)}
 }
 eyes(h,.394,-.08,.742,.228,IVORY,pink);
 add(h,torus(.115,.055,12,5),pink,0,-.362,.794);
 const hat=node(h,0,.54,0,0,0,-.105);
 oval(hat,RED,0,0,0,1.04,.26,.92);
 oval(hat,ink,0,.26,0,1.02,.62,.85);
 for(const d of sides){
 const a=node(hat,0,0,d*.65,0,d<0?PI:0);
 const p=[[-1.35,.49],[-.84,.41],[-.41,.89],[0,1.01],[.41,.89],[.84,.41],[1.35,.49],[.92,.03],[0,-.08],[-.92,.03]];
 slab(a,ink,p,0,.19,.045);curl(a,GOLD,p.slice(0,7).map(([x,y])=>[x,y,.117]),.049,18,5);
 if(d<0){add(a,K.star(.398,.13),GOLD,0,.445,.17);continue}
 oval(a,IVORY,0,.486,.233,.33,.296,.26,0,10);add(a,K.box(.345,.195,.19),IVORY,0,.185,.318);
 for(const s of sides){oval(a,ink,s*.126,.45,.463,.095,.109,.066,0,7);add(a,K.box(.032,.106,.04),ink,s*.063,.138,.416)}
 }
 }],
 castle:['Rosewing Keep',g=>{
 const rose=paint('FD4D88'),berry=paint('A61D52');
 add(g,cyl(.86,1.06,.24,8),berry,0,.12,0);add(g,cyl(.7,.89,.23,8),GOLD,0,.315,0);
 bowl(g,IVORY,GOLD,PINK,12);handle(g,berry);spout(g,IVORY,GOLD,PINK);
 around(12,a=>{
 const h=node(g,0,0,0,0,a+PI/12);
 spike(h,berry,0,.79,1.04,.181,.34,.084);spike(h,PINK,0,.79,1.09,.105,.22,.09);
 add(h,K.box(.25,.18,.18),GOLD,0,1.025,1);
 });
 for(const d of sides){
 const t=node(g,d*.68,1,.37);
 add(t,cyl(.205,.23,.58,8),IVORY,0,.24,0);rim(t,GOLD,.51,.23,.039,8);add(t,cone(.28,.56,8),berry,0,.82,0);spike(t,GOLD,0,1.11,0,.072,.14,.072);
 spike(t,berry,0,.299,.207,.076,.155,.04);
 }
 const h=spirit(g,rose,PINK,3.53);
 for(const d of sides){
 const w=node(move(h,'flap','y',d*.29,.58,d*.53,-.73,-.21),0,0,0,0,0,0);
 const p=[[0,0],[.36,1.08],[1.57,1.51],[1.33,1.07],[1.31,.75],[1.44,.48],[1.03,.41],[.82,.1],[.47,.14],[.22,-.14]].map(([x,y])=>[d*x,y]);
 slab(w,berry,p,0,.105,.025);
 for(const z of [-.074,.074])for(const i of [2,5,7])curl(w,rose,[[0,0,z],[d*.41,.969,z],[...p[i],z]],.06,8,5);
 curl(h,GOLD,[[d*.55,.44,-.1],[d*.81,.83,-.18],[d*.77,1.25,-.31]],u=>.22*(1-u));
 oval(h,rose,d*.94,.19,0,.43,.18,.23,d*.45);
 }
 oval(h,rose,0,-.69,0,.66,.72,.54);oval(h,IVORY,0,-.76,.27,.47,.59,.38);
 oval(h,rose,0,0,0,1.02,.86,.84,0,16);eyes(h,.468,.05,.726,.238,IVORY,PINK);
 oval(h,IVORY,0,-.302,.8,.57,.33,.39);
 for(const d of sides){oval(h,berry,d*.202,-.24,1.15,.06,.085,.046,-d*.31,8);paw(h,rose,.569*d,-.865,.49,.237,IVORY)}
 for(let i=-1;i<=1;i++)spike(h,berry,i*.275,.536-.112*i*i,.655,.096,.152,.075);
 const crown=node(h,0,.765,0);
 add(crown,cyl(.44,.345,.23,12),GOLD,0,.085,0);around(6,a=>spike(crown,GOLD,.39*sin(a),.254,.39*cos(a),.16,.29,.137));
 spike(crown,PINK,0,.21,.495,.133,.183,.091);
 }],
 pharaoh:['Anubis Sunrise',g=>{
 const blue=paint('1845C2');
 for(let i=0;i<3;i++)add(g,cyl(1.23-i*.18,1.33-i*.18,.155,4),i===1?blue:GOLD,0,.079+i*.151,0,0,PI/4);
 bowl(g,blue,GOLD,SUN);handle(g,GOLD);spout(g,GOLD,blue,SUN);
 for(const d of sides){
 const a=node(g,0,.9,1.15*d,0,d<0?PI:0);
 for(const s of sides)for(let i=0;i<5;i++)spike(a,i%2?TURQ:GOLD,s*(.35+.14*i),-.092+.056*i,-.125*i,.13,.31,.079,-s*.87);
 oval(a,GOLD,0,0,0,.287,.335,.123);oval(a,TURQ,0,0,.094,.206,.259,.107);oval(a,SUN,0,.338,.055,.12);
 }
 const h=spirit(g,TURQ,SUN,3.37);
 oval(h,ink,0,-.65,0,.63,.689,.58);
 oval(h,blue,0,.017,-.14,1.114,.979,.834,0,16);
 for(const d of sides){
 const a=node(h,d*.827,-.344,-.103,0,0,d*.205);
 for(let i=0;i<7;i++)add(a,cyl(.31+i*.011,.322+i*.011,.201,10),i%2?GOLD:blue,0,.634-i*.19,0);
 paw(h,ink,d*.455,-1,.384,.201,GOLD);
 }
 ears(h,ink,GOLD,.651,.528,0,1.15);
 oval(h,ink,0,0,.175,.912,.822,.759,0,16);
 eyes(h,.412,0,.853,.217,IVORY,GOLD);
 for(const d of sides)spike(h,GOLD,d*.434,.326,.853,.189,.059,.049,-d*.235);
 oval(h,ink,0,-.274,.898,.429,.283,.385);spike(h,GOLD,0,-.214,1.249,.149,.109,.072);
 const collar=node(h,0,-.78,0);turn(collar,GOLD,[[.793,-.15],[.86,.017],[.62,.27]],18);rim(collar,blue,0,.855,.069);
 spike(collar,TURQ,0,0,.932,.174,.229,.1);
 rim(h,GOLD,.586,.876,.095);for(const [y,r] of [[.321,1.074],[-.039,1.095],[-.369,.918]])add(h,lathe([[r,y-.06],[r+.022,y],[r,y+.06]],16,PI/2,PI),GOLD,0,0,-.14,0,0,0,1,1,.766);
 const sun=move(h,'spin','z',.075,0,0,.863,.846);
 add(sun,cyl(.255,.255,.096,20),SUN,0,0,0,PI/2);add(sun,torus(.269,.047,20,5),GOLD);
 around(8,a=>spike(sun,GOLD,.361*sin(a),.361*cos(a),0,.045,.105,.04,-a));
 }],
 ice:['Frosttail Wish',g=>{
 const navy=paint('2644AD');
 turn(g,navy,[[0,0],[1.02,0],[1.09,.15],[.76,.29],[.43,.56]],12);
 K.crystals(g,16,.151,.61,[sky,SNOW,CYAN],1,7,.09,.82);
 bowl(g,sky,SNOW,CYAN,12);handle(g,SNOW);spout(g,sky,SNOW,CYAN);K.icicles(g,1.089,18,.925,SNOW);
 for(const d of sides){
 const a=node(g,0,.87,1.19*d,0,d<0?PI:0);
 add(a,cyl(.404,.404,.1,6),navy,0,0,0,PI/2);
 around(6,t=>{const b=node(a,0,0,.078,0,0,t);
 spike(b,CYAN,0,.218,0,.046,.25,.043);for(const s of sides)spike(b,CYAN,s*.071,.263,0,.033,.117,.034,-s*.83)});
 }
 const h=spirit(g,sky,mint,3.44);
 for(const d of sides)for(let i=0;i<3;i++){
 const a=node(h,0,-.899,-.41,0,d*(.09+i*.18));
 const x=d*(2.01-i*.233),y=.911+i*.761;
 const p=[[0,0,0],[x*.66,.21,0],[x,y*.55,0],[x*.969,y,0],[x*.792,y+.504,0]];
 tipped(a,[navy,sky,mint][i],SNOW,p,u=>.365*sin(PI*u)**.69,17,8,14);
 }
 oval(h,SNOW,0,-.71,0,.69,.74,.585);
 ears(h,SNOW,sky,.572,.494,.024,.98);
 oval(h,SNOW,0,0,0,.992,.835,.782,0,16);
 for(const d of sides){
 for(let i=0;i<2;i++)curl(h,SNOW,[[d*.45,-.13,.19],[d*.87,-.177-i*.17,.19],[d*(1.29-i*.138),.025-i*.276,.15]],u=>.322*(1-u),7);
 paw(h,SNOW,d*.48,-.85,.487,.21,sky);
 }
 eyes(h,.406,.014,.711,.214,SNOW,sky);
 oval(h,SNOW,0,-.273,.742,.354,.231,.285);oval(h,ink,0,-.21,1,.117,.081,.074);
 spike(h,navy,0,.452,.642,.169,.284,.091);spike(h,mint,0,.45,.7,.108,.19,.079);
 rim(h,navy,-.691,.652,.119);add(h,K.star(.265,.1,6),mint,0,-.757,.761);
 }],
 dino:['Amber Hatchling',g=>{
 const jade=paint('097953'), mango=paint('FF9726');
 turn(g,plum,[[0,0],[1.07,0],[1.17,.198],[.89,.39],[.42,.55]],11);
 K.petals(g,9,1.23,.62,1.04,jade,0,.13,.42);
 turn(g,mango,[[.36,.324],[.926,.576],[1.135,.87],[1.039,1.236],[.685,1.472],[0,1.522]],16);
 rim(g,jade,.895,1.129,.086);rim(g,IVORY,1.32,.934,.059);
 around(10,a=>{const t=node(g,0,0,0,0,a);spike(t,IVORY,0,1.349,.899,.297,.233,.121);});
 spike(g,SUN,0,1.554,0,.158,.204,.152);spout(g,mango,IVORY,SUN);handle(g,jade);
 around(10,(a,i)=>{
 const t=node(g,0,0,0,0,a);
 spike(t,IVORY,0,.857,1.11,.237,i%2?.371:.292,.147);spike(t,jade,0,.87,1.228,.116,.139,.058);
 });
 for(let i=0;i<4;i++)spike(g,LIME,-1.71+i*.19,1.605+.16*sin(i),0,.114,.268,.127,.71-i*.4);
 const h=spirit(g,LIME,SUN,3.52);
 oval(h,LIME,0,-.71,0,.691,.766,.611);oval(h,IVORY,0,-.834,.33,.514,.574,.381);
 const fan=node(h,0,.228,-.269,-.22);
 oval(fan,jade,0,0,0,1.343,1.082,.321,0,16);
 around(12,(a,i)=>{
 const t=node(fan,1.14*sin(a),.935*cos(a),0,0,0,-a);
 oval(t,jade,0,0,0,.364,.341,.243,0,9);
 spike(t,i%2?mango:LIME,0,0,.241,.168,.212,.079);spike(t,LIME,0,0,-.233,.114,.186,.059);
 if(cos(a)>-.22)add(t,cone(.132,.341,7),IVORY,0,.401,0);
 });
 oval(h,LIME,0,0,.149,1.01,.865,.841,0,16);
 eyes(h,.512,.03,.871,.239,IVORY,mango);
 oval(h,LIME,0,-.322,1,.691,.371,.419);oval(h,IVORY,0,-.499,.964,.577,.26,.387);
 for(const d of sides){
 curl(h,IVORY,[[.477*d,.462,.707],[.572*d,.852,.997],[.716*d,1.217,1.103]],u=>.196*(1-u));
 oval(h,jade,.286*d,-.266,1.378,.071,.091,.038,0,8);paw(h,LIME,.567*d,-.929,.453,.256,IVORY);
 for(let i=0;i<3;i++)spike(h,jade,d*(.777+i*.066),-.208+i*.074,.754-.105*i,.053);
 }
 add(h,cone(.14,.379,8),IVORY,0,-.017,1.311,.601);
 }],
 lava:['Phoenix Spark',g=>{
 const coal=paint('382244'),fire=paint('FC3825');
 turn(g,LAVA,[[0,0],[1.07,0],[1.16,.15],[.89,.314],[.49,.537]],10);
 around(10,(a,i)=>{const t=node(g,0,0,0,0,a);
 add(t,flat(cyl(.25,.379,.28+i%3*.085,5)),coal,0,.148+i%3*.0425,.981,.224);
 });
 bowl(g,LAVA,coal,SUN,10);handle(g,coal);spout(g,coal,GOLD,SUN);
 around(10,a=>{const h=node(g,0,0,0,0,a);
 slab(h,coal,[[-.325,.87],[-.18,1.17],[0,1.352],[.18,1.17],[.325,.87],[.166,.587],[0,.526],[-.166,.587]],.974,.201,.012);
 spike(h,fire,0,.913,1.104,.163,.26,.069);spike(h,SUN,0,.93,1.156,.081,.164,.039);
 });
 const h=spirit(g,fire,SUN,3.394);
 const sparks=move(g,'spin','y',.091,0,0,.7,0);around(9,(a,i)=>spike(sparks,SUN,1.36*sin(a),.25+.318*(i%3),1.36*cos(a),.045,.11,.045));
 for(const d of sides){
 const w=node(h,d*.451,-.43,-.395,0,d*.254);
 for(let i=0;i<5;i++){
 const x=d*(1.61+.093*i-.055*i*i),y=1.89-.397*i;
 const p=[[0,0,0],[d*.815,.696-.176*i,.008*i],[x*.868,y-.344,.07*i],[x,y,.083*i]];
 tipped(w,i%2?LAVA:fire,SUN,p,u=>.218*sin(PI*(u*.84+.16))**.74,14,7,13);
 }
 for(let i=0;i<3;i++)spike(w,GOLD,d*(1.072-.112*i),.827-.248*i,.268,.143,.471,.126,-d*.748);
 }
 oval(h,fire,0,-.579,0,.644,.756,.574);
 for(let i=0;i<3;i++)spike(h,i===1?SUN:GOLD,0,-.899+.182*i,.551+i*.052,.375,.384,.114);
 oval(h,fire,0,0,0,.882,.817,.736,0,16);
 for(let i=-1;i<=1;i++)curl(h,i?LAVA:SUN,[[i*.23,.494,0],[i*.35-.147,.949,-.116],[i*.494+.151,1.401-.296*i*i,-.22]],u=>.251*(1-u*u));
 for(const d of sides){
 oval(h,GOLD,.432*d,.046,.481,.379,.416,.227);
 curl(h,GOLD,[[d*.361,.18,.524],[d*.786,.312,.421],[d*1.181,.598,.205]],u=>.198*(1-u));
 }
 eyes(h,.409,.049,.693,.222,IVORY,LAVA);
 spike(h,GOLD,0,-.185,.814,.244,.252,.317);spike(h,SUN,0,.373,.711,.13,.202,.08);
 }],
 space:['Purrnova',g=>{
 const blue=paint('4324AB'),pink=PINK;
 turn(g,blue,[[0,0],[.96,0],[1.05,.138],[.852,.29],[.379,.473]],18);rim(g,CYAN,.129,1.035);
 oval(g,blue,0,.899,0,1.177,.634,1.177,0,18);
 rim(g,pink,1.361,.814,.065);rim(g,CYAN,1.51,.422);spike(g,PINK,0,1.58,0,.189,.257,.189);
 handle(g,pink);spout(g,blue,SILVER,CYAN);
 const orbit=move(node(g,0,.392,0,.126,0,0),'spin','y',.089,0);
 rim(orbit,CYAN,0,1.515,.047,32);rim(orbit,PINK,0,1.723,.026,32);
 around(5,(a,i)=>oval(orbit,i%2?CYAN:PINK,1.607*sin(a),0,1.607*cos(a),i?.109:.199,undefined,undefined,0,9));
 around(8,a=>add(node(g,0,.959,0,0,a),K.star(.149,.049,4),CYAN,0,0,1.181));
 const h=spirit(g,blue,CYAN,3.59);
 curl(h,pink,[[-.255,-.851,-.21],[-1.297,-.948,-.415],[-1.859,-.33,-.205],[-1.755,.297,-.084],[-1.467,.406,.024]],u=>.128+.067*u);
 add(h,K.star(.354,.154),SUN,-1.464,.406,.114);
 oval(h,SILVER,0,-.698,0,.686,.735,.592);rim(h,pink,-.757,.643,.095);
 for(const d of sides)paw(h,blue,d*.544,-.924,.464,.242,PINK);
 oval(h,SILVER,0,0,0,1.18,1.071,.989,0,18);
 ears(h,blue,PINK,.693,.547,0,.834);
 oval(h,ink,0,.02,.381,1.068,.885,.827,0,18);
 for(const d of sides){
 oval(h,pink,d*1.122,-.054,0,.198,.467,.443);
 for(let i=0;i<2;i++)spike(h,CYAN,d*.761,-.199-i*.113,.977-i*.04,.176,.033,.048,d*(.085-i*.259));
 }
 eyes(h,.432,.074,1.11,.222,SILVER,CYAN);
 add(h,cyl(.382,.382,.1,16),blue,0,0,-.969,PI/2);add(h,K.star(.291,.071),SUN,0,0,-1.039);
 spike(h,PINK,0,-.114,1.217,.104,.073,.054);
 for(const d of sides)curl(h,SILVER,[[0,-.161,1.206],[d*.121,-.249,1.19],[d*.237,-.176,1.177]],.028,6,5);
 add(h,K.star(.188,.07,4),SUN,0,.561,1.055);
 const sat=move(h,'bob','y',.122,.472,0,.19,0);
 oval(sat,pink,1.679,.668,0,.326);add(node(sat,1.679,.668,0,0,0,.43),torus(.48,.052,20,5),SUN,0,0,0,1.182);
 }]
};
