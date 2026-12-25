import * as K from './kit.mjs';
const {PI,TAU,sin,cos,abs,add,node,move,around,paint,metal,glow,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,rock,crystal,cut,star,GOLD,IVORY,SILVER,NIGHT,RED,LAPIS,TURQ,SNOW,ICE,CYAN,PINK,SUN,LAVA,LIME,BONE}=K;
const ink=paint('191432'), wine=paint('721534'), plum=paint('7921CA'), jade=paint('008279'), mint=glow('69FFCA'), oak=paint('79371F'), scarlet=paint('F12934'), sides=[-1,1];
const slab=(p,d=.1,b=.018)=>extrude(shape(p),d,b);
const disc=(g,c,r,x,y,z,d=.1,n=20)=>add(g,cyl(r,r,d,n),c,x,y,z,PI/2);
const hoop=(g,c,r,y,t=.05)=>add(g,torus(r,t,24,5),c,0,y,0,PI/2);
const jewel=(g,c,x,y,z,r,a=0,w=.76)=>add(g,octa(r),c,x,y,z,0,0,a,w,1,.55);
const bead=(g,c,x,y,z,r)=>add(g,rock(r,0),c,x,y,z);
const line=(g,c,p,r,n=10)=>add(g,tube(p,r,n,5),c);
const side=(g,d)=>{const h=node(g); h.scale.x=d; return h};
const Z=x=>.44-.31*x*x;
const eye=[[1.01,.17],[.86,.21],[.69,.23],[.54,.21],[.41,.16],[.3,.08],[.21,-.03],[.29,-.12],[.42,-.18],[.57,-.2],[.72,-.17],[.85,-.1],[.94,.01]];
// Ogni fascia dell'anello segue la curvatura della guancia, dall'occhio fino al bordo esterno.
function face(g,c,t,light,top=[1.44,.77],chin=-.67,tilt=0){
 for(const d of sides){
  const h=side(g,d), edge=[top,[.97,.57],[.71,.64],[.45,.64],[.23,.54],[0,.43],[0,-.23],[.24,-.42],[.48,chin],[.81,-.56],[1.08,-.37],[1.24,-.09],[1.32,.27]];
  const path=(u,z)=>eye.map(([x,y],i)=>{const [a,b]=edge[i],X=x+(a-x)*u;return [X,y+(b-y)*u+tilt*(x-.6)*(1-u),Z(X)+z]});
  function band(rows,col){
   const p=lathe(rows.map((_,i)=>[1,i]),eye.length),v=p.attributes.position;
   const paths=rows.reverse().map(a=>path(...a));
   for(let i=0;i<v.count;i++)v.setXYZ(i,...paths[i%rows.length][Math.floor(i/rows.length)%eye.length]);
   p.computeVertexNormals();add(h,p,col);
  }
  band([[0,-.11],[0,.08],[.2,.12],[.65,.1],[1,.02],[1,-.09],[.55,-.05],[0,-.11]],Array.isArray(c)?c[d===1?1:0]:c);
  add(h,tube(path(.06,.101),.04,17,5,true),t);
  line(h,t,path(1,.034).slice(0,6),.036,9);
  line(h,t,[...path(1,.034).slice(6),path(1,.034)[0]],.035,10);
  if(light){
   const e=node(h,.6,0,Z(.6)-.05,0,.35,tilt+.21);
   add(e,ball(1,10),ink,0,0,0,0,0,0,.53,.32,.105);
   add(e,slab([[-.32,0],[-.15,.09],[.06,.115],[.32,.045],[.09,-.09],[-.08,-.1]],.04,.01),light,0,0,.115);
   if(c===IVORY||c===LIME||c===RED){
    disc(e,ink,.12,0,0,.151,.052,10);
    bead(e,IVORY,-.037,.046,.182,.04);
   }else if(Array.isArray(c)||c===SNOW||light===CYAN&&c!==ink)add(e,star(.103,.043,4,.44),ink,0,.009,.157);
   else jewel(e,ink,0,.01,.15,.134,-.23,.34);
  }
 }
}
function ribbon(g,c,t){
 for(const d of sides){
  const h=side(g,d);
  line(h,c,[[1.17,.04,0],[1.16,0,-.49],[.83,.03,-.88],[0,.07,-1.04]],.074);
  add(h,slab([[0,0],[.58,.29],[.67,.02],[.57,-.23]],.14,.04),c,0,.07,-1.05,0,.24);
  add(h,slab([[0,0],[.23,0],[.48,-.65],[.28,-.55],[.16,-.69]],.085),c,0,.07,-1.03,0,.38);
 }
 bead(g,t,0,.07,-1.11,.18);
}
function feather(g,x,y,z,a,s,c,t,l){
 const f=node(g,x,y,z,0,0,a,s);
 add(f,slab([[0,0],[-.25,.5],[-.12,.48],[-.29,.68],[-.31,.98],[-.23,1.19],[0,1.45],[.26,1.19],[.31,.87],[.15,.73],[.29,.76],[.21,.48]],.096,.012),c);
 jewel(f,t,0,.85,.065,.42,0,.55);jewel(f,l,0,.87,.252,.24,0,.62);
 add(f,cone(.042,.81,5),t,0,.39,.11);
}
function drop(g,x,y,z,c,t,s=1){
 const h=node(g,x,y,z,0,0,0,s);
 add(h,torus(.092,.028,10,4),t,0,-.07,0);
 jewel(h,c,0,-.36,0,.24);bead(h,t,0,-.59,0,.052);
}
function bell(g,x,y,z){
 add(g,ball(.14,9),GOLD,x,y,z);hoop(node(g,x,y,z),GOLD,.142,0,.019);bead(g,ink,x,y-.13,z,.04);
}
export const mask={
 base:['Venice Velvet',g=>{
  face(g,plum,GOLD,null,[1.55,.84],-.57);
  const f=move(g,'swing','z',.1,.66,0,.38,0);
  for(let i=-2;i<=2;i++)feather(f,0,0,-abs(i)*.07,i*.52,1-.12*abs(i),i%2?RED:plum,GOLD,PINK);
  jewel(g,GOLD,0,.41,.56,.35);jewel(g,PINK,0,.41,.68,.22);
  for(const d of sides){jewel(g,PINK,d*1.14,.21,.16,.13,-d*.47);jewel(g,GOLD,d*.62,-.41,.42,.105)}
  ribbon(g,RED,GOLD);
 }],
 grandpa:['Tick Tock Tux',g=>{
  K.foot(g,1.11,oak,SUN);
  for(const d of sides){
   add(g,cyl(.115,.15,1.17,10),oak,d*.59,1.05,0);
   for(const y of [.67,1.39])add(g,cyl(.175,.175,.093,10),GOLD,d*.59,y,0);
  }
  const p=move(g,'swing','z',.43,.75,0,1.73,.15);
  add(p,box(.066,.82,.08),GOLD,0,-.4,0);disc(p,GOLD,.24,0,-.81,0);disc(p,SUN,.164,0,-.81,.063);
  const h=node(g,0,2.13,0);
  face(h,IVORY,GOLD,SUN,[1.26,.46],-.76,-.17);
  ribbon(h,wine,GOLD);
  for(const d of sides){
   const q=node(h,.6*d,0,.48,0,d*.34);
   add(q,torus(.438,.068,22,6),GOLD);
   for(let i=-2;i<=2;i++)bead(q,oak,.35*sin(i*.54),.35*cos(i*.54),.025,.04);
   add(h,horn([[0,-.39,.72],[.33*d,-.4,.78],[.75*d,-.55,.59],[1.05*d,-.47,.39],[1.16*d,-.26,.25]],u=>.19*(1-u)**.6,12,8),ink);
  }
  jewel(h,GOLD,0,-.21,.66,.28);
  const hat=node(h,0,.57,-.1,0,0,-.14);
  add(hat,lathe([[0,0],[1.41,0],[1.43,.11],[.87,.14],[.84,.37],[.99,1.12],[.93,1.19],[0,1.19]],24),ink);
  add(hat,cyl(.9,.9,.32,24),wine,0,.31,0);hoop(hat,GOLD,.98,1.115,.035);
  disc(hat,GOLD,.42,0,.61,.93);disc(hat,IVORY,.35,0,.61,1);
  around(12,a=>add(hat,box(.035,.075,.026),ink,.28*sin(a),.61+.28*cos(a),1.062,0,0,-a));
  for(const d of sides){
   const q=side(h,d);
   line(q,GOLD,[[1.027,-.03,.314],[1.19,-.36,.25],[1.26,-.78,.18],[1.07,-.95,.14],[.976,-.82,.14]],.024);
   bead(q,SUN,1.07,-.95,.14,.073);
  }
  const m=move(hat,'spin','z',-.13,0,0,.61,1.096);
  add(m,box(.043,.275,.04),wine,0,.1,0);add(m,box(.19,.05,.04),wine,.081,0,.009);bead(m,GOLD,0,0,.04,.055);
  for(const d of sides){
   const q=side(hat,d);
   line(q,GOLD,[[.12,.33,-.92],[.56,.11,-.77],[.84,.35,-.34]],.024);
   add(g,box(.31,.146,.49),oak,d*.59,1.507,.17);
  }
  add(hat,star(.17,.064),GOLD,0,.31,-.92);
  for(const d of sides)add(hat,K.gear(.245,8,.06),GOLD,d*.55,.38,.735,0,d*.65);
 }],
 pirate:['Captain Calamari',g=>{
  const sea=paint('075873'),coral=paint('FF8060');
  add(g,cyl(1.31,1.22,.21,16),sea,0,.105,0);
  add(g,box(1.92,.55,1.21),oak,0,.45,0);
  K.lid(node(g,0,.73,-.6),1.92,.6,oak,GOLD,[-.74,.74]);
  for(const d of sides){
   add(g,box(.17,.58,1.26),GOLD,d*.74,.45,0);
   for(let i=0;i<5;i++){
    const b=node(g,d*(.48+.16*i),.218,.97-.133*i,0,i*.65);
    add(b,cyl(.152,.152,.065,10),GOLD,0,.045*(i%2),0);
   }
   for(let i=0;i<3;i++)add(g,crystal(.14,.47+.14*i),i%2?mint:coral,d*1.035,.17,-.5+i*.18,0,0,-d*(.24+.19*i));
   for(const y of [.36,.6])bead(g,oak,d*.74,y,.638,.047);
  }
  add(g,box(.46,.43,.13),GOLD,0,.64,.63);jewel(g,mint,0,.65,.73,.18);
  const h=node(g,0,2.2,0);
  face(h,RED,GOLD,mint,[1.35,.52],-.76,.07);
  for(const d of sides){
   const a=side(h,d);
   for(let i=0;i<3;i++){
    const p=[[[1,-.15,-.14],[1.48,-.58,-.19],[1.67,-.25,-.17],[1.52,.09,-.08],[1.43,-.09,0]],[[.82,-.36,.1],[1.14,-.98,.34],[1.47,-1.06,.56],[1.54,-.79,.6],[1.38,-.79,.61]],[[.18,-.35,.44],[.42,-.81,.65],[.35,-1.26,.89],[.66,-1.36,.98],[.78,-1.17,.98]]][i];
    const f=i===2?move(a,'swing','z',.15,.52,...p[0]):node(a,...p[0]);
    const local=p.map(q=>q.map((x,j)=>x-p[0][j]));
    add(f,horn(local,u=>.24*(1-u)**.68,15,8),RED);
    for(let k=1;k<4;k++){const [x,y,z]=local[k];bead(f,coral,x,y,z+.21-.046*k,.094-k*.012)}
   }
   jewel(a,coral,.92,-.27,.32,.105,.6);
  }
  const hat=node(h,0,.36,-.12,0,0,.09);
  add(hat,ball(1,14),ink,0,.25,-.22,0,0,0,1.22,.86,.84);
  feather(hat,.88,.33,0,-.69,.99,RED,GOLD,mint);
  add(hat,cyl(1.16,1.15,.19,22),RED,0,.27,-.276,0,0,0,1,1,.68);
  const rim=node(hat,0,.41,-.276);rim.scale.z=.68;hoop(rim,GOLD,1.17,0,.045);
  for(let i=-3;i<=3;i++)jewel(hat,GOLD,i*.24,.254,-1.065+.02*i*i,.087);
  for(const d of sides){
   const b=side(hat,d);
   add(b,slab([[0,0],[1.26,-.03],[1.63,.68],[1.04,.55],[.41,1.05],[0,1.1]],.15,.017),ink,0,0,.75,0,.48);
   jewel(b,mint,.86,.26,.447,.142);
   line(b,GOLD,[[0,1.1,.89],[.39,1.05,.68],[.94,.55,.39],[1.44,.68,.13],[1.1,0,.31],[0,0,.89]],.045,20);
  }
  K.skull(hat,.77,0,.54,.921,BONE,ink);
  for(const d of sides){
   const b=side(h,d);
   line(b,coral,[[.67,-.32,.011],[.94,-.71,-.36],[.64,-.96,-.48],[.39,-1.03,-.33]],.139);
  }
 }],
 castle:['Royal Riddle',g=>{
  const blue=paint('4224B2');
  for(const y of [.1,.73])add(g,box(1.86,.17,1.56),GOLD,0,y,0);
  add(g,box(1.74,.6,1.46),blue,0,.4,0);
  for(const d of sides)for(let i=-2;i<=2;i++)jewel(g,i%2?RED:IVORY,i*.34,.41,d*.75,.24);
  for(const d of sides)for(let i=-1;i<=1;i++)jewel(g,SUN,d*.88,.41,i*.42,.23);
  add(g,cyl(.43,.29,.86,12),GOLD,0,1.16,0);
  for(let i=0;i<3;i++)hoop(g,RED,.33+i*.027,.91+i*.113,.047);
  const h=move(g,'swing','y',.22,.29,0,2.14,0);
  around(12,(a,i)=>{
   const b=node(h,0,-.77,0,0,a);
   add(b,slab([[-.28,0],[0,.92],[.28,0]],.12),i%2?RED:blue,0,0,.38,1.78);
   bead(b,GOLD,0,-.20,1.28,.086);
  });
  face(h,[IVORY,blue],GOLD,SUN,[1.35,.59],-.79,-.06);
  ribbon(h,RED,GOLD);
  for(const d of sides){
   jewel(h,RED,d*.62,-.45,.45,.202);jewel(h,RED,d*.62,.41,.45,.193);
   const a=side(h,d);
   add(a,horn([[.1,.65,0],[.52,1.08,-.08],[1.04,1.29,-.13],[1.47,1.02,-.11],[1.62,.45,.12]],u=>.48*(1-u)**.75,17,10),d===1?RED:blue);
   line(a,GOLD,[[.12,.76,.435],[.64,1.19,.27],[1.12,1.29,.095],[1.48,1,.016],[1.62,.45,.12]],.032);
   bell(a,1.62,.4,.12);
  }
  add(h,horn([[0,.61,-.29],[-.22,1.46,-.36],[.15,1.82,-.28],[.52,1.69,-.1]],u=>.44*(1-u),14,9),IVORY);
  bell(h,.54,1.65,-.08);
  line(h,GOLD,[[-1.12,.49,-.04],[-.59,.68,.32],[0,.54,.54],[.59,.68,.32],[1.12,.49,-.04]],.085);
  add(h,K.heart(.245),RED,0,.52,.65);jewel(h,SUN,0,.5,.76,.109);
  add(h,slab([[-.49,-.49],[0,-.21],[.49,-.49],[.22,-.81],[0,-.88],[-.22,-.81]],.18,.03),IVORY,0,0,.35);
  jewel(h,RED,0,-.304,.55,.168,0,.94);
  add(h,horn([[-.49,-.47,.52],[0,-.715,.56],[.49,-.47,.52]],u=>.115*sin(PI*u)**.61,14,7),ink);
  line(h,IVORY,[[-.326,-.593,.608],[0,-.674,.664],[.326,-.593,.608]],.035);
 }],
 pharaoh:['Sunset Jackal',g=>{
  const gold=metal('FFC344');
  for(let i=0;i<4;i++)add(g,box(2.44-.32*i,.19,1.73-.22*i),i%2?LAPIS:gold,0,.095+i*.19,0);
  for(let i=-3;i<=3;i++)jewel(g,TURQ,i*.26,.28,.77,.081);
  const h=node(g,0,2,0);
  add(g,box(2.82,.138,1.24),gold,0,.641,-.29);
  for(const d of sides)add(g,box(.79,.16,.96),LAPIS,d*1.248,.657,-.29);
  add(h,ball(1,16),LAPIS,0,.02,-.42,0,0,0,1.41,1.12,.74);
  for(const d of sides){
   const a=side(h,d);
   const ear=node(a,.61,.42,-.27,0,0,-.27);
   const p=[[0,0],[-.28,.49],[-.22,1.04],[0,1.77],[.27,1.12],[.32,.49]];
   add(ear,slab(p,.29,.05),gold);
   add(ear,slab(p,.13),ink,0,.11,.165,0,0,0,.83);
   jewel(ear,TURQ,0,.81,.26,.52,0,.24);
   const q=node(a,1.04,.36,-.29,0,0,.13);
   for(let i=0;i<10;i++)add(q,box(.62+.016*i,.17,.72),i%2?gold:LAPIS,0,-i*.17,0);
   add(q,box(.86,.19,.81),gold,0,-1.692,0);
   jewel(q,TURQ,0,-1.687,.43,.143);
  }
  face(h,ink,gold,CYAN,[1.32,.53],-.84,.16);
  for(const d of sides){
   const b=side(h,d);
   line(b,TURQ,[[.34,.31,.53],[.67,.44,.44],[1.24,.36,.09]],.052);
   line(b,gold,[[.81,-.19,.365],[.84,-.42,.32],[.71,-.62,.33]],.048);
   add(b,ball(.37,10),ink,.189,-.59,.62,0,0,.32,.9,1.21,1.48);
   line(b,gold,[[0,-.68,1.14],[.24,-.83,1.01],[.46,-.77,.69]],.035);
  }
  jewel(h,gold,0,-.51,1.12,.23,0,1.26);
  add(h,cyl(.17,.12,.52,8),gold,0,-1.03,.51);
  for(let i=0;i<3;i++)add(h,cyl(.17-i*.012,.17-i*.012,.057,8),LAPIS,0,-.93-i*.126,.51);
  const s=move(h,'spin','z',.055,0,0,1.27,.02);
  around(12,a=>jewel(s,gold,.553*sin(a),.553*cos(a),0,.142,-a));
  disc(h,gold,.525,0,1.27,.02);disc(h,SUN,.44,0,1.27,.08);
  add(h,star(.305,.055,8,.51),gold,0,1.27,.16);
  disc(h,CYAN,.131,0,1.27,.22);
  for(const d of sides){
   const a=side(h,d);
   for(let i=0;i<4;i++)line(a,gold,[[0,.59-.27*i,-1.045-.05*i],[.71,.46-.27*i,-.99],[1.24,.31-.27*i,-.69]],.055);
   for(let i=0;i<3;i++)jewel(a,gold,.26+.163*i,.59+.092*i,.495-.05*i,.236-.028*i,-1.13,.44);
  }
  disc(h,gold,.4,0,.04,-1.16);disc(h,TURQ,.32,0,.04,-1.225);
  jewel(h,CYAN,0,.04,-1.31,.233);
  for(const d of sides)line(h,gold,[[0,.46,.48],[d*.32,.69,.4],[d*.57,.94,.22],[d*.55,1.42,.16]],.06);
  add(h,ball(.258,10),TURQ,0,.59,.55,0,0,0,.84,1.18,.67);
  jewel(h,CYAN,0,.61,.725,.159);bead(h,gold,0,.9,.49,.109);
 }],
 ice:['Aurora Masquerade',g=>{
  const blue=paint('2356C7');
  add(g,K.flat(lathe([[0,0],[1.15,0],[1.36,.27],[1.15,.42],[0,.42]],9)),blue);
  add(g,cyl(1.21,1.32,.11,9),SNOW,0,.39,0);
  around(12,(a,i)=>{
   const f=node(g,0,.42,0,0,a);
   add(f,crystal(.203,i%2?.44:.73),i%2?SNOW:ICE,0,0,.91,.54);
   jewel(f,CYAN,0,-.22,1.242,.125);
  });
  add(g,crystal(.394,1.22),blue,0,.46,0);
  for(let j=0;j<2;j++){
   const p=Array.from({length:16},(_,i)=>{const a=i*.34+j*PI,r=.88-.036*i;return [r*sin(a),.46+i*.064,r*cos(a)]});
   add(g,horn(p,u=>.101*(1-u*.75),24,6),CYAN);
   for(let k=0;k<5;k++)bead(g,SNOW,...p[2+k*3],.099-k*.008);
  }
  const h=move(g,'bob','y',.098,.47,0,2.13,0);
  face(h,SNOW,blue,CYAN,[1.54,.94],-.78,.12);
  ribbon(h,blue,ICE);
  for(const d of sides){
   const b=side(h,d);
   for(let i=0;i<5;i++){
    const f=node(b,.65,.01,-.21-.085*i,0,0,-.33-i*.34);
    const l=[1.8,1.78,1.58,1.26,1.1][i];
    add(f,slab([[-.2,.14],[-.18,l*.71],[.1,l],[.18,l*.57],[.15,0]],.16,.03),i%2?blue:ICE);
    jewel(f,i%2?ICE:blue,0,l*.54,.119,l*.31,0,.215);
    jewel(f,CYAN,0,l*.55,.198,l*.23,0,.145);
   }
   drop(b,1.06,-.32,.07,ICE,blue);
   for(let i=0;i<3;i++)jewel(b,blue,.46+.18*i,-.46+.026*i,Z(.46+.18*i)+.13,.16-.025*i,.22);
  }
  add(h,crystal(.26,1.67),ICE,0,.28,-.16);
  disc(h,blue,.462,0,.939,.19,.45,8);
  for(const d of sides)line(h,blue,[[0,.64,.46],[.45*d,.69,.339],[.89*d,.61,.171],[1.376*d,.84,-.09]],.046);
  const f=move(h,'spin','z',.068,0,0,.91,.49);
  around(6,a=>{
   const q=node(f,0,0,0,0,0,a);
   add(q,box(.064,.56,.075),blue,0,.28,0);
   for(const d of sides)add(q,box(.059,.21,.07),CYAN,d*.069,.38,.037,0,0,-d*.82);
   jewel(q,SNOW,0,.59,0,.108);
  });
  disc(f,blue,.21,0,0,.04);jewel(f,CYAN,0,0,.147,.18,0,.95);
 }],
 dino:['Amber Tricera',g=>{
  const green=paint('08734D'),orange=paint('FF7718');
  add(g,lathe([[0,0],[1.02,0],[1.39,.39],[1.18,.51],[0,.51]],12),oak);
  for(let i=0;i<3;i++)hoop(g,oak,1.07+i*.115,.124*i+.1,.091);
  around(13,(a,i)=>{
   const q=node(g,0,.31,0,0,a);
   for(const p of K.petal(.76,.49,.31,.21))add(q,p,i%2?LIME:green,0,0,1,.85);
  });
  for(const x of [-.81,0,.81]){
   add(g,ball(.313,9),BONE,x,.628,.85-abs(x)*.22,0,0,-x*.43,1,1.31,1);
   for(let i=0;i<3;i++)bead(g,orange,x+.15*(i-1),.701+.11*(i%2),1.126-abs(x)*.22,.063);
  }
  const h=move(g,'swing','y',.21,.3,0,2.02,0);
  around(12,(a,i)=>{
   const q=node(h,0,.24,-.42,0,0,a);
   add(q,ball(.56,9),green,0,1.01,0,0,0,0,.82,1.24,.48);
   add(q,cone(.17,.54,7),BONE,0,1.82,0);
   for(const d of sides){
    jewel(q,orange,0,1.25,d*.22,.36,0,.78);
    jewel(q,SUN,0,1.28,d*.397,.18);
   }
  });
  disc(h,green,1.04,0,.19,-.39,.29);
  add(h,torus(.646,.055,18,5),LIME,0,.24,-.614);
  add(h,star(.455,.23,6,.53),orange,0,.24,-.609);
  face(h,LIME,green,SUN,[1.28,.72],-.88,.12);
  for(const d of sides){
   const q=side(h,d);
   add(q,horn([[.66,.43,.32],[.83,.82,.74],[1.04,1.38,1.04]],u=>.25*(1-u)**.75,9,8),BONE);
   for(let i=0;i<3;i++)jewel(q,orange,1.12-i*.14,-.1-i*.125,Z(1.12-i*.14)+.119,.121,.8);
  }
  add(h,ball(.8,12),green,0,-.76,.44,0,0,0,1,.47,.79);
  add(h,ball(.76,12),LIME,0,-.59,.6,0,0,0,1,.44,.78);
  add(h,horn([[0,-.55,1.06],[0,-.31,1.38],[0,.01,1.61]],u=>.198*(1-u),8,7),BONE);
  for(const d of sides){
   add(h,ball(.085,7),ink,d*.33,-.525,1.12);
   for(let i=0;i<2;i++)add(h,cone(.09,.22,6),BONE,d*(.32+i*.234),-.865,1.018-i*.135,PI);
  }
  jewel(h,green,0,.66,.33,.4);jewel(h,SUN,0,.66,.49,.257);
 }],
 lava:['Ember Grin',g=>{
  const coal=paint('352339'),hot=glow('FF4111');
  add(g,cyl(1.26,1.34,.16,10),coal,0,.08,0);add(g,cyl(1.27,1.25,.11,10),LAVA,0,.2,0);
  around(10,(a,i)=>{
   const h=node(g,0,.18,0,0,a);
   add(h,cyl(.38,.46,.44+i%3*.14,5),coal,0,.15+.07*(i%3),.99);
   line(h,LAVA,[[0,.316+i%3*.14,1.389],[.086,.23,1.371],[-.064,.11,1.398],[0,.016,1.44]],.032,5);
  });
  add(g,cyl(.94,1,.29,14),hot,0,.49,0);
  const fire=(h,x,y,z,s,a)=>{
   const q=node(h,x,y,z,0,0,a,s);
   for(let i=0;i<3;i++){
    const f=node(q,0,.02,i*.151,0,0,0,1-i*.19);
    add(f,horn([[0,0,0],[-.08,.51,0],[.127,1.1,0],[.021,1.61,0]],u=>.4*(1-u)**.79,9,6),[scarlet,LAVA,SUN][i]);
   }
  };
  const h=move(g,'bob','y',.084,.57,0,2.11,0);
  for(let i=-2;i<=2;i++)fire(h,i*.381,.23,-.39-abs(i)*.11,1.09-abs(i)*.18,-i*.27);
  face(h,scarlet,coal,SUN,[1.46,.53],-.89,.29);
  for(const d of sides){
   const q=side(h,d);
   const path=[[1,.31,.01],[1.52,.68,-.21],[1.63,1.21,-.14],[1.36,1.83,.14]];
   add(q,horn(path,u=>.34*(1-u)**.76,16,9),coal);
   line(q,LAVA,[[1,.42,.297],[1.52,.68,.066],[1.63,1.21,.016],[1.4,1.76,.126]],.044);
   line(q,GOLD,[[.96,.13,.14],[1.22,.39,.28],[1.31,.64,.19],[1.23,.73,-.16],[1,.62,-.41]],.063);
   add(q,slab([[.92,-.34],[1.24,.02],[1.85,.15],[1.53,-.31],[1.22,-.55]],.23,.04),scarlet,0,0,-.24);
   add(q,torus(.188,.049,14,6),GOLD,1.38,-.58,-.21);
   line(q,SUN,[[.21,.25,.57],[.61,.48,.46],[1.23,.51,.063]],.064);
  }
  add(h,ball(.94,14),coal,0,-.71,.24,0,0,0,1,.58,.52);
  line(h,scarlet,[[-.87,-.6,.39],[-.6,-1,.57],[0,-1.21,.57],[.6,-1,.57],[.87,-.6,.39]],.116);
  for(const d of sides){
   const q=side(h,d);
   add(q,horn([[.63,-.98,.67],[.83,-.69,.79],[.88,-.31,.76]],u=>.154*(1-u),8,7),IVORY);
   for(let i=0;i<2;i++)add(q,cone(.125,.25,5),SUN,.125+i*.24,-.604-.04*i,.748-i*.04,PI);
  }
  jewel(h,coal,0,-.26,.658,.285,0,1.13);jewel(h,GOLD,0,.45,.55,.296);jewel(h,SUN,0,.45,.668,.178);
  for(const d of sides)line(h,hot,[[d*.91,-.147,.287],[d*1.044,-.217,.228],[d*.861,-.39,.317]],.032);
  const sparks=move(g,'spin','y',.105,0,0,0,0);
  around(11,(a,i)=>jewel(sparks,i%2?SUN:hot,1.58*sin(a),.63+i%4*.32,1.58*cos(a),.066+i%3*.029));
 }],
 space:['Nebula Flutter',g=>{
  const violet=paint('6434DA'),blue=paint('21216D');
  add(g,lathe([[0,0],[.83,0],[1.02,.18],[1.08,.45],[.96,.76],[.61,1.02],[0,1.13]],22),violet);
  hoop(g,blue,1.046,.33,.095);hoop(g,PINK,1.065,.55,.041);
  const orbit=node(g,0,.57,0,.07,0,.19);
  hoop(orbit,CYAN,1.45,0,.044);
  add(move(orbit,'spin','y',.092,0),ball(.162,10),SUN,0,0,1.45);
  around(6,(a,i)=>{
   const r=node(g,0,0,0,0,a);
   add(r,star(.096,.04,4),i%2?CYAN:SUN,0,.745,.975,-.49);
   bead(r,PINK,.19,.632,1.053,.046);
  });
  const h=move(g,'bob','y',.11,.33,0,2.27,0);
  face(h,blue,PINK,CYAN,[1.48,.94],-.71,.1);ribbon(h,violet,SUN);
  for(const d of sides){
   const q=side(h,d);
   const w=node(q,.97,.09,-.05,0,.24);
   for(let i=0;i<2;i++){
    const a=node(w,0,0,-.21*i,0,0,i?-2.24:-.62,i?.77:1);
    const p=[[0,0],[-.38,.61],[-.39,1.13],[-.24,1.46],[.34,1.96],[.49,1.19],[.35,.91],[.46,.79],[.29,.38]];
    add(a,slab(p,.146,.032),violet);
    for(const s of sides){
     add(a,slab(p,.045,.012),i?PINK:CYAN,.013,.163,s*.113,0,0,0,.793);
     add(a,slab(p,.04,.012),blue,.013,.33,s*.154,0,0,0,.61);
     add(a,star(.194,.05,4,.36),SUN,.059,1.13,s*.204);
     for(let j=0;j<3;j++)bead(a,PINK,.35,.61+j*.17,s*.094,.047);
    }
   }
   drop(q,.79,-.48,.24,SUN,PINK);
   for(let i=0;i<3;i++)jewel(q,CYAN,.43+i*.161,-.35-i*.043,Z(.43+i*.161)+.121,.056);
   line(q,PINK,[[.22,.39,.21],[.34,.77,.23],[.62,1.09,.16],[.76,1.06,.16]],.037);
   bead(q,SUN,.76,1.06,.16,.097);
  }
  add(h,K.moon(.52,.104),SUN,0,.76,.432,0,0,1.57);
  add(move(h,'spin','z',.105,0,0,1.212,.54),star(.237,.12),CYAN);
  jewel(h,PINK,0,.14,.58,.26);
  for(const d of sides){
   const t=node(h,d*1.677,-.23,.028,.38,0,d*.45);
   add(t,ball(.228,10),violet);hoop(t,CYAN,.322,0,.029);
   for(let i=0;i<2;i++)add(h,star(.075,.04,4),i===1?PINK:SUN,d*(1.43+.24*i),.35-.123*i,0);
  }
 }]
};
export const maskAngles=Object.fromEntries(Object.entries(mask).flatMap(([k,[n,d]])=>[1.07,2.56].map((a,i)=>[k+i,[n,g=>d(node(g,0,0,0,0,a))]])));
