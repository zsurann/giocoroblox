import * as K from './kit.mjs';
const {PI,TAU,sin,cos,abs,min,max,add,node,move,around,ball,box,cyl,cone,octa,torus,lathe,horn,tube,shape,extrude,rock,flat,star,crystal,paint,glow,GOLD,IVORY,CYAN,SUN,PANE,RED,NIGHT,LAPIS,TURQ,SNOW,LAVA}=K;
const INK=paint('162041'), SEA=paint('087CA8'), WINE=paint('681E36'), SCARLET=paint('EE2442'), MINT=glow('66FFCB'), P=PI/2, sides=[-1,1];
const line=(g,c,x,y,X,Y,z=0,Z=z,r=.017)=>add(g,tube([[x,y,z],[X,Y,Z]],r,1,4),c);
const plate=(p,d,b=.012)=>extrude(shape(p),d,b);
const oval=(g,c,x,y,z,w,h,d,n=10)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,d);
const band=(g,c,y,r,h,b=r,n=18)=>add(g,cyl(r,b,h,n),c,0,y,0);
const hoop=(g,c,y,r,t=.04,n=20)=>add(g,torus(r,t,n,5),c,0,y,0,P);
const spark=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,.58,1.4,.58);
const curl=(g,c,p,r,n=10,k=6)=>add(g,horn(p,u=>r*(1-u**1.5),n,k),c);
function twinkles(g,c,list){
 const h=move(g,'bob','y',.075,.57);
 for(const p of list) spark(h,c,...p);
}
function hull(g,c,trim,light,high=0){
 const body=(p,w,t)=>{const geo=plate(p,w,.022),a=geo.attributes.position;
 for(let i=0;i<a.count;i++) a.setZ(i,a.getZ(i)*max(.09,1-(abs(a.getX(i))/1.24)**3));
 geo.computeVertexNormals();add(g,geo,t)};
 body([[-1.14,.39+high],[-.9,.31],[-.5,.26],[.34,.26],[.88,.35],[1.22,.52],[1,.14],[.63,-.09],[-.64,-.09],[-1,.09]],.58,c);
 body([[-1.17,.46+high],[-.88,.38],[-.48,.33],[.34,.33],[.87,.42],[1.23,.59],[1.22,.5],[.9,.34],[.34,.25],[-.5,.25],[-.93,.3],[-1.14,.38+high]],.65,trim);
 for(const d of sides){
 line(g,trim,-1.103,.365+high,-.59,.265,d*.091,d*.283,.033);
 line(g,trim,.71,.319,1.174,.504,d*.231,d*.039,.033);
 for(let i=-2;i<=2;i++) add(g,cyl(.058,.058,.052,8),light,i*.31,.137+.014*i*i,d*(.31-.005*abs(i)**3),P);
 }
}
function mast(g,x,h,c,flag){
 add(g,cyl(.026,.043,h-.24,7),c,x,h/2+.12,0);
 if(flag)add(g,plate([[0,0],[-.26,.055],[-.49,0],[-.34,-.09],[-.48,-.18],[-.22,-.115],[0,-.16]],.035,0),flag,x,h,0);
}
// La tela si gonfia fra i pennoni su entrambi i lati.
function sail(g,x,y,w,h,c,trim,slant=0){
 const p=[],f=t=>.13*sin(PI*t)+slant*t;
 for(const d of [-1,1])for(let i=0;i<=5;i++){const t=d<0?i/5:1-i/5;p.push([w*(f(t)+d*(.5-.14*t)),h*t])}
 add(g,plate(p,.078),c,x,y,0);

 line(g,trim,x-w*.487,y,x+w*(slant-.372),y+h,0,0,.016);
 add(g,cyl(.026,.026,w*.88,6),trim,x+w*slant,y+h,0,0,0,P);
}
function jib(g,x,y,w,h,c){
 add(g,plate([[0,0],[w*.91,.1*h],[w,.04*h],[.08*w,h],[.18*w,.43*h]],.052),c,x,y,0);
}
function sea(g,c,r,depth,z=1,n=22){
 add(g,lathe([[0,-depth],[r*.61,-depth*.88],[r*.88,-depth*.47],[r,-.07],[r,0],[0,0]],n),c,0,0,0,0,0,0,1,1,z);
}
function wake(g,c){
 for(const d of sides)for(let i=0;i<3;i++){
 const x=(i-1)*.76,z=d*(.64-.16*abs(i-1));
 curl(g,c,[[x-.32,.005,z],[x,.065,z+.06*d],[x+.31,.012,z]],.064,5,4);
 }
}
function flask(g,p,stop,trim,n=24){
 add(g,lathe(p,n),PANE);
 const [r,y]=p.at(-1),h=node(g,0,y,0);
 band(h,trim,0,r+.095,.145,r+.095,n);hoop(h,trim,-.18,r+.025,.045,n);
 band(h,stop,.18,r+.018,.26,r*.91,12);return h;
}
function bottle(g,c,trim,stop,small=false){
 const b=node(g,0,.57,0,0,0,-P);
 add(b,lathe([[0,-1.62],[1,-1.62],[1.19,-1.49],[1.25,-1.25],[1.25,.95],[1.15,1.24],[.87,1.48],[.45,1.68],[.41,2.07],[0,2.07]],small?14:22),PANE);
 band(b,trim,2,.51,.16);band(b,stop,2.22,.435,.32,.38,12);band(b,trim,1.76,.445,.08);
 hoop(b,trim,-1.49,1.197,.055,small?14:22);
 for(const d of sides){
 curl(g,IVORY,[[-1.21,1.386,d*.966],[-.96,1.472,d*.883],[-.51,1.523,d*.821]],.035,5,4);
 oval(g,IVORY,-1.286,1.282,.998*d,.05,.053,.05,6);
 }
 add(g,lathe([[0,-.64],[.87,-.54],[1.28,-.34],[1.48,-.06],[1.48,0],[0,0]],small?12:22),c,-.135,0,0,0,0,0,1,1,.71);
}
const deck=(g,x,s)=>node(g,x,0,0,0,0,0,s);
const boat=(g,x=0,s=1)=>node(move(g,'swing','z',.053,.36,x,0,0),0,0,0,0,0,0,s);
export const ship={
 base:['Ship in a Bottle',g=>{
 const a=node(g,-.35,.69,0);bottle(a,SEA,GOLD,K.OAK,true);
 const h=boat(a,-.15,1.04);hull(h,INK,GOLD,SUN);mast(h,-.15,1.57,GOLD,SCARLET);
 sail(h,-.46,.42,.95,.92,IVORY,GOLD,.17);jib(h,.01,.45,.99,.91,SCARLET);
 line(h,GOLD,-.15,1.463,1.1,.49);line(h,GOLD,-.15,1.453,-1.064,.415);
 for(const d of sides)curl(a,IVORY,[[-.94,.018,.524*d],[-.438,.057,.635*d],[.075,.018,.616*d]],.049,4,4);
 for(const d of sides)add(h,star(.175,.026,5),SCARLET,-.35,.89,d*.064);
 add(a,cyl(.36,.36,.065,10),SCARLET,2.39,.57,0,0,0,P);
 for(const d of sides)add(a,box(.23,.22,1.16),GOLD,d*.93-.1,-.58,0);
 }],
 grandpa:['Ticktock Belle',g=>{
 const oak=paint('713127'),a=node(g,0,1.23,0);
 band(g,oak,.2,1.54,.33,1.65);band(g,GOLD,.07,1.71,.12);hoop(g,GOLD,.36,1.53,.06);
 band(g,INK,.52,1.37,.3,1.5);hoop(g,GOLD,.68,1.39,.07);
 around(18,t=>add(g,octa(.08),SUN,1.45*cos(t),.52,1.45*sin(t)));
 const top=flask(a,[[0,-.64],[1.32,-.64],[1.52,-.38],[1.52,1.33],[1.46,1.63],[1.26,1.86],[.51,2.12],[.5,2.34]],oak,GOLD);
 band(top,oak,-.35,1.06,.18,1.32);hoop(top,GOLD,-.46,1.3,.055);
 add(top,torus(.37,.075,20,6),GOLD,0,.59,0);
 for(const d of sides){
 add(g,tube([[d*1.32,.33,0],[d*1.65,.91,0],[d*1.65,2.66,0],[d*1.24,3.12,0]],.082,10,6),oak);
 oval(g,GOLD,d*1.63,1.18,0,.14,.15,.14);
 const f=node(g,0,.59,d*1.5,0,d<0?PI:0);
 add(f,cyl(.48,.48,.15,20),GOLD,0,0,0,P);add(f,cyl(.395,.395,.17,20),IVORY,0,0,.02,P);
 around(12,t=>add(f,box(.043,.085,.03),oak,.32*sin(t),.32*cos(t),.122,0,0,-t));
 add(move(f,'spin','z',-.085,0,0,0,.154),box(.048,.32,.04),INK,0,.12,0);
 add(f,box(.19,.06,.04),INK,-.08,.05,.15,0,0,-.59);oval(f,SCARLET,0,0,.18,.066,.066,.04,7);
 }
 sea(a,SEA,1.47,.61);wake(a,IVORY);
 const h=deck(a,0,1.08);hull(h,SCARLET,GOLD,SUN);
 for(let i=0;i<2;i++){
 const w=1.57-i*.68,y=.49+i*.31;
 for(const d of sides)for(const j of sides)add(h,box(.047,.178,.187),INK,-.12+w*d*.5,y,.15*j);
 add(h,box(w,.31,.63),IVORY,-.12,y,0);add(h,box(w+.14,.066,.73),oak,-.12,y+.16,0);
 for(const d of sides)for(let j=-2+i;j<=2-i;j++)add(h,box(.186,.175,.04),INK,j*.29-.12,y,.322*d);
 }
 for(const x of [-.42,.14]){
 add(h,cyl(.118,.14,.41,10),SCARLET,x,1.17,0);add(h,cyl(.155,.145,.12,10),INK,x,1.34,0);
 add(h,cyl(.13,.13,.065,10),GOLD,x,1.22,0);
 }
 line(h,GOLD,.74,1.126,1.13,.537);mast(h,.74,1.19,GOLD,SCARLET);jib(h,.79,.53,.34,.54,IVORY);
 const wheel=move(h,'spin','z',-.23,0,-.33,.26,0);
 for(const d of sides){
 add(wheel,torus(.315,.043,16,5),SCARLET,0,0,d*.44);
 around(8,t=>add(wheel,box(.069,.39,.135),GOLD,.19*sin(t),.19*cos(t),d*.42,0,0,-t));
 add(wheel,cyl(.115,.115,.18,10),SCARLET,0,0,d*.46,P);
 }
 const steam=move(a,'bob','y',.031,.68);
 for(let i=0;i<3;i++)oval(steam,IVORY,-.46-i*.181,1.584+i*.071,0,.09+i*.037,.08+i*.025,.11,8);
 }],
 pirate:['Bottled Kraken',g=>{
 const purple=paint('822AC0'),coral=paint('FF5992'),a=node(g,-.27,1.72,0,0,0,.12);
 bottle(a,TURQ,GOLD,WINE);wake(a,IVORY);
 const h=deck(a,-.13,1.14);hull(h,INK,GOLD,SUN,.31);
 mast(h,.04,1.54,GOLD,INK);mast(h,-.77,1.31,GOLD,SCARLET);
 sail(h,.04,.41,.95,.92,SCARLET,GOLD);sail(h,-.79,.67,.55,.49,INK,GOLD);jib(h,.6,.52,.55,.73,IVORY);
 line(h,GOLD,.04,1.407,1.107,.523);line(h,GOLD,-.77,1.173,.04,1.413);
 for(const d of sides)K.skull(node(h,.15,.84,d*.05,0,d<0?PI:0),.48,0,0,0,IVORY,INK);
 const tentacles=move(g,'swing','y',.079,.36);
 oval(g,purple,0,.78,0,1.52,.81,1.04,16);
 for(const d of sides){
 const f=node(g,0,0,0,0,d<0?PI:0);
 for(const j of sides){
 oval(f,IVORY,j*.39,.74,.95,.33,.35,.17);oval(f,INK,j*.36,.73,1.076,.21,.25,.104);
 oval(f,SUN,j*.32,.8,1.17,.079,.095,.04,7);
 add(f,box(.62,.115,.16),purple,j*.41,1.015,1.04,0,0,.32*j);
 const t=node(tentacles,d*j*.95,.47,d*.49,0,d<0?PI:0);
 curl(t,purple,[[0,0,0],[j*.5,-.17,.47],[j*1.06,.09,.52],[j*1.17,.74,.42],[j*.86,1.12,.39],[j*.7,.85,.51]],.32,15,8);
 for(const [x,y,z,r] of [[.3,-.14,.64,.107],[.62,-.14,.77,.112],[.92,-.035,.77,.09],[1.15,.21,.71,.078],[1.2,.49,.61,.064]])oval(t,coral,x*j,y,z,r,r,r,5);
 }
 curl(f,purple,[[.06,.48,.7],[.38,.22,1.29],[.91,.17,1.43],[1.19,.35,1.29]],.215);
 }
 const cap=node(a,2.42,.57,0,0,1.03);K.skull(cap,.78,0,0,0,IVORY,INK);
 }],
 castle:['Swan Queen',g=>{
 const plum=paint('50216E'),pink=paint('FA4288'),light=glow('FF98D8'),a=node(g,0,1.26,0);
 band(g,plum,.13,1.45,.23,1.59,10);band(g,GOLD,.28,1.46,.1,1.49,10);
 band(g,IVORY,.58,1.32,.55,1.43,10);band(g,GOLD,.85,1.41,.11,1.37,10);
 around(10,t=>{
 const h=node(g,1.31*sin(t),.33,1.31*cos(t),0,t);
 add(h,plate([[-.23,0],[-.2,.28],[0,.48],[.2,.28],[.23,0]],.12),plum);
 spark(h,light,0,.215,.084,.138);
 },PI/10);
 const top=flask(a,[[0,-.54],[1.27,-.54],[1.54,-.02],[1.61,.57],[1.5,1.18],[1.16,1.59],[.47,1.99],[.34,2.26],[.34,2.46]],plum,GOLD);
 around(6,t=>add(top,cone(.14,.42,5),GOLD,.33*sin(t),.25,.33*cos(t),.24*cos(t),0,-.24*sin(t)));
 add(top,K.heart(.33,.2),pink,0,.56,0);add(top,K.heart(.17,.3),light,0,.56,0);
 for(const d of sides){
 const t=node(g,1.68*d,0,-.35);
 band(t,plum,.14,.48,.24,.51,8);band(t,IVORY,.99,.29,1.55,.41,8);
 around(6,b=>add(t,box(.124,.162,.102),GOLD,.351*sin(b),1.907,.351*cos(b),0,b));
 band(t,GOLD,1.69,.425,.17,.31,8);band(t,pink,1.82,.426,.14,.426,8);
 add(t,cone(.5,1.03,8),plum,0,2.39,0);hoop(t,GOLD,1.91,.469,.048,8);
 spark(t,light,0,2.98,0,.158);
 around(4,b=>{const w=node(t,.33*sin(b),1.14,.33*cos(b),0,b);
 add(w,plate([[-.118,-.25],[-.118,.11],[0,.27],[.118,.11],[.118,-.25]],.055),plum);
 spark(w,light,0,.015,.046,.114)});
 }
 sea(a,plum,1.49,.47);wake(a,light);
 const h=boat(a,0,1.08);hull(h,IVORY,GOLD,pink,.21);
 curl(h,IVORY,[[.7,.19,0],[1.03,.54,0],[.92,1.01,0],[1.07,1.17,0],[1.27,1.11,0]],.155,13,8);
 oval(h,IVORY,1.075,1.17,0,.173,.146,.15);
 add(h,cone(.082,.24,7),GOLD,1.29,1.13,0,0,0,-1.84);
 mast(h,-.11,1.79,GOLD,pink);
 sail(h,-.19,.49,1.19,1.04,pink,GOLD,.02);
 for(const d of sides){
 oval(h,plum,1.12,1.19,.134*d,.036,.043,.028,7);
 const wing=move(h,'flap','x',.13,.42,-.07,.2,.33*d,d*1.57);
 for(let i=0;i<3;i++)add(wing,plate([[0,0],[-.51,.035],[-.81,.23],[-1.04,.61],[-.57,.41],[-.19,.35]],.064),IVORY,0,0,i*d*.061,0,0,.09-i*.26,.94-i*.105);
 add(h,K.heart(.239,.04),light,-.07,1.04,.075*d);
 add(h,star(.156,.065),GOLD,-.06,.34,.54*d);
 }
 twinkles(a,light,[[-1.03,1.31,0,.093],[.71,1.58,0,.08],[.85,1.42,.1,.046]]);
 }],
 pharaoh:['Solar Scarab',g=>{
 const jade=paint('00AC9D'),a=node(g,0,1.06,0);
 for(let i=0;i<3;i++){
 const r=1.47-i*.143;
 add(g,cyl(r,r+.16,.225,4),i===1?LAPIS:GOLD,0,.12+i*.22,0,0,PI/4,0,1.37,1,1.12)}
 band(g,LAPIS,.74,1.55,.22,1.17,12);hoop(g,GOLD,.84,1.55,.07,12);
 const top=flask(a,[[0,-.34],[1.48,-.34],[1.76,.13],[1.83,.68],[1.69,1.18],[1.35,1.56],[.62,1.87],[.49,2.06],[.49,2.25]],LAPIS,GOLD);
 band(top,GOLD,.24,.6,.11,.55);
 for(const d of sides){
 const w=node(top,0,.28,0,0,d<0?PI:0);
 for(let i=0;i<5;i++){
 const k=1-i*.124;
 add(w,plate([[.14,0],[.57,.21],[1.89,.62],[1.61,.29],[.71,.012],[.31,-.12]],.105),[GOLD,jade,LAPIS,jade,GOLD][i],0,0,0,0,0,-i*.157,k);
 }
 const f=node(g,0,.465,d*1.161,0,d<0?PI:0,0,1.24);
 oval(f,LAPIS,0,0,0,.325,.359,.19);oval(f,jade,0,-.035,.09,.23,.249,.16);
 add(f,box(.034,.47,.05),GOLD,0,-.036,.24);
 for(const j of sides)for(let i=0;i<3;i++)add(f,box(.45-i*.066,.063,.1),GOLD,j*(.425-i*.039),.131-i*.149,.032,0,0,j*.25);
 }
 around(12,t=>add(top,octa(.063),jade,.548*sin(t),.133,.548*cos(t)));
 add(top,cyl(.413,.413,.225,20),GOLD,0,.55,0,P);add(top,cyl(.339,.339,.27,20),SUN,0,.55,0,P);
 sea(a,jade,1.67,.317);wake(a,IVORY);
 const h=boat(a,0,1.19);
 add(h,plate([[-1.26,.71],[-.98,.395],[-.58,.26],[.58,.26],[.98,.395],[1.26,.71],[1.14,.26],[.63,-.06],[-.63,-.06],[-1.14,.26]],.5,.038),GOLD);
 mast(h,0,1.52,GOLD);sail(h,-.094,.405,1.38,.985,IVORY,GOLD);
 for(const d of sides){
 add(h,torus(.126,.06,12,5),GOLD,d*1.195,.715,0);
 add(h,cyl(.266,.266,.042,16),LAPIS,.061,.921,d*.067,P);add(h,cyl(.19,.19,.05,14),SUN,.061,.921,d*.098,P);
 for(const j of sides)for(let i=0;i<3;i++)add(h,box(.096,.144-i*.026,.036),LAPIS,.06+j*(.31+i*.107),.94+i*.059,d*.071,0,0,-j*.23);
 for(let i=-2;i<=2;i++){
 const x=i*.286;
 add(h,box(.154,.19,.048),LAPIS,x,.134,.28*d,0,0,.38);
 add(h,cyl(.019,.024,.6,5),GOLD,x-.09,.136,d*.489,-.84*d,0,-.49);
 }
 }
 twinkles(a,SUN,[[-1.26,1.18,0,.12],[1.15,1.33,0,.081],[-1,1.42,0,.059]]);
 }],
 ice:['Narwhal Express',g=>{
 const blue=paint('3454C1'),frost=paint('74DFFF'),a=node(g,-.07,1.65,0);
 const fins=move(g,'swing','x',.113,.39);
 oval(g,blue,0,.733,0,1.68,.74,1.21,16);oval(g,SNOW,0,.49,.009,1.59,.48,1.22,14);
 add(g,cone(.185,1.32,9),frost,1.884,1.32,0,0,0,-.86);
 for(let i=0;i<4;i++)add(g,torus(.157-i*.031,.029,9,4),SNOW,1.55+i*.164,1.03+i*.141,0).rotation.set(0,P,.71,'ZXY');
 for(const d of sides){
 const fin=node(fins,-.46,.57,d*.89);
 oval(fin,blue,-.15,0,d*.47,.417,.145,.835).rotation.y=-.47*d;
 oval(g,INK,.84,.75,1.049*d,.19,.216,.09);oval(g,SNOW,.896,.825,1.128*d,.066,.07,.025,7);
 oval(g,frost,.47,.603,1.153*d,.149,.056,.046,8);
 for(let i=0;i<3;i++)oval(g,frost,-.66-i*.208,.89+i*.058,d*(1.081-i*.092),.071,.077,.058,7);
 }
 curl(g,blue,[[-.86,.62,0],[-1.65,.6,0],[-2,1.15,0],[-2,1.51,0]],.56);
 for(const d of sides)curl(g,blue,[[-2,1.31,0],[-2.07,1.53,.43*d],[-2.19,1.87,.85*d]],.26);
 const top=flask(a,[[0,-.45],[1.19,-.45],[1.49,0],[1.57,.69],[1.41,1.34],[.97,1.773],[.41,1.93],[.39,2.16]],blue,frost,16);
 band(top,SNOW,.27,.49,.114,.47);
 const flake=move(top,'spin','z',.052,0,0,.72,0);
 around(6,t=>{const h=node(flake,0,0,0,0,0,t);add(h,box(.083,.59,.095),SNOW,0,.278,0);
 for(const d of sides)add(h,box(.068,.239,.082),SNOW,.082*d,.361,0,0,0,-d*.79)});
 add(flake,octa(.226),CYAN);
 sea(a,blue,1.445,.397);wake(a,CYAN);
 const h=deck(a,0,1.065);hull(h,SCARLET,SNOW,CYAN);mast(h,-.14,1.627,SNOW,SCARLET);
 line(h,blue,-.14,1.496,1.07,.497);line(h,blue,-.14,1.469,-1.036,.442);jib(h,-.055,.435,1.084,1.051,CYAN);sail(h,-.524,.411,.784,.958,SNOW,frost,.27);
 for(const d of sides)add(h,star(.186,.042,4,.345),blue,-.32,.89,d*.066);
 for(const d of sides)for(let i=0;i<5;i++){
 let x=(i-2)*.54,z=d*(.94-.13*abs(i-2)**2);
 add(a,rock(.26,0),SNOW,x,0,z,0,i,0,1,.34,1);
 if(i===0||i===4)add(a,crystal(.18,i?.47:.75),frost,x,.012,z,0,i,.22);
 }
 twinkles(a,CYAN,[[-.92,1.329,.14,.091],[.72,1.29,.16,.12],[.94,1.128,.15,.054]]);
 }],
 dino:['Jurassic Drift',g=>{
 const green=paint('62C638'),leaf=paint('08785D'),amber=paint('FF9823'),a=node(g,.19,1.705,0);
 bottle(a,leaf,amber,K.OAK);wake(a,MINT);
 oval(g,green,0,.766,0,1.67,.692,1.03,14);
 curl(g,green,[[.86,.67,0],[1.88,.47,0],[2.41,.72,0],[2.68,1.15,0]],.51);
 add(g,horn([[-.86,.71,0],[-1.61,1.029,.155],[-2.115,1.8,.55],[-2.28,2.405,.846]],u=>.563-.208*u,12,10),green);
 const face=node(move(g,'swing','z',.071,.4,-2.28,2.365,.846),0,0,0,0,.84,0,1.11);
 oval(face,green,-.11,.136,0,.597,.548,.609,14);oval(face,green,-.471,-.019,0,.521,.343,.536);
 oval(face,IVORY,-.437,-.176,0,.512,.22,.535);
 for(const d of sides){
 oval(face,INK,-.18,.21,.57*d,.164,.206,.088);
 oval(face,IVORY,-.235,.289,.645*d,.057,.066,.033,7);
 oval(face,amber,-.06,-.013,.576*d,.109,.059,.042,8);
 oval(face,leaf,-.837,.138,.26*d,.064,.065,.067,7);
 for(const j of sides){
 oval(g,green,j*.942,.469,d*.684,.425,.472,.414);
 for(let i=-1;i<=1;i++)oval(g,IVORY,j*.942+.162*i,.131,d*(1.015-.04*i*i),.085,.104,.084,6);
 }
 for(let i=-1;i<=1;i++)oval(g,leaf,.275*i,.823-.115*abs(i),1.007*d,.109,.119,.066,7);
 }
 for(let i=0;i<3;i++)add(face,cone(.166,.37-i*.047,6),amber,-.21+i*.274,.768-.052*i,0,0,0,-i*.33);
 const h=deck(a,-.12,1.1);
 for(let i=-2;i<=2;i++){
 add(h,cyl(.127,.127,2.075,8),K.OAK,0,.067,i*.224,0,0,P);
 for(const d of sides)add(h,cyl(.089,.089,.045,7),IVORY,d*1.046,.067,i*.224,0,0,P);
 }
 for(const d of sides)add(h,box(.087,.307,1.096),amber,.698*d,.076,0);
 mast(h,.08,1.601,K.OAK,amber);
 line(h,K.OAK,-.58,1.259,.08,1.498);line(h,K.OAK,.08,1.498,.68,1.156);
 add(h,plate([[-.63,.351],[-.51,1.267],[.078,1.481],[.595,1.186],[.763,.356],[.336,.57],[.289,.321],[-.16,.444],[-.313,.304]],.069),green);
 for(const d of sides){
 oval(h,IVORY,.045,.749,.054*d,.209,.18,.042,8);
 for(let i=-1;i<=1;i++)oval(h,IVORY,.048+.173*i,1.07-.083*abs(i),.049*d,.063,.099,.046,7);
 }
 K.palm(h,-.923,.14,0,.715,green,K.OAK);
 oval(h,IVORY,.79,.432,0,.194,.275,.194,9);
 for(const d of sides)oval(h,amber,.797,.474,.176*d,.063,.078,.035,7);
 twinkles(a,MINT,[[.914,1.031,0,.112],[1.136,.812,0,.063],[-1.29,.736,.2,.067]]);
 }],
 lava:['Cinder Corsair',g=>{
 const coal=paint('292139'),stone=paint('543146'),red=paint('D81529'),a=node(g,0,.96,0);
 band(g,coal,.168,1.861,.336,1.716,12);band(g,LAVA,.37,1.826,.119,1.861,12);
 band(g,stone,.59,1.593,.372,1.867,12);
 around(12,(t,i)=>{
 const b=node(g,1.692*sin(t),.24,1.692*cos(t),0,t,0,i%2?.81:1);
 add(b,crystal(.312,.69,5),coal,0,0,0,.297);
 spark(b,LAVA,0,.286,.37,.149);
 add(b,K.bolt([[-.259,.387,.163],[-.331,.217,.126],[-.266,.1,.172],[-.363,-.062,.097]] , .031),LAVA);
 });
 const top=flask(a,[[0,-.279],[1.574,-.279],[1.831,.07],[1.794,.573],[1.131,1.703],[.52,2.214],[.481,2.49]],red,coal,16);
 band(top,LAVA,.153,.489,.112,.497,12);band(top,coal,.278,.554,.165,.526,12);
 for(const d of sides){
 const p=node(g,1.48*d,.49,0,0,d<0?PI+.36:-.36);
 add(p,plate([[0,0],[.267,1.337],[.961,2.397],[.83,1.647],[1.139,1.283],[.924,1.203],[.811,.774],[.546,.748],[.34,.263]],.116,.031),coal);
 add(p,plate([[.169,.371],[.403,1.295],[.828,1.966],[.704,1.595],[.951,1.331],[.806,1.261],[.714,.902],[.471,.86]],.191),red);
 for(const j of sides) add(p,tube([[.13,.229,.109*j],[.576,1.201,.109*j],[.728,1.567,.109*j]],.029,5,4),LAVA);
 curl(top,coal,[[d*.41,.215,0],[d*.78,.453,0],[d*.866,.946,0]],.178);
 }
 const fire=move(top,'bob','y',.068,.71);
 curl(fire,LAVA,[[0,.351,0],[-.149,.771,0],[.213,1.421,0]],.425);
 for(const d of sides)curl(fire,SUN,[[0,.368,d*.325],[.052,.648,d*.302],[-.047,1.007,d*.186]],.189);
 sea(a,LAVA,1.753,.256);wake(a,SUN);
 const h=deck(a,0,1.182);hull(h,coal,GOLD,SUN,.174);
 line(h,coal,-.144,1.529,-1.029,.534);line(h,coal,.638,1.111,1.139,.531);mast(h,-.144,1.624,coal,red);mast(h,.638,1.174,coal);
 sail(h,-.156,.438,1.121,1.016,red,coal);sail(h,.711,.466,.553,.614,SUN,coal);
 for(const d of sides){
 for(let i=0;i<3;i++)add(h,box(1.173-i*.089,.041,.039),coal,-.038,.618+i*.287,d*.061);
 add(h,plate([[.13,.382],[-.257,-.057],[-.036,-.057],[-.16,-.38],[.263,.097],[.043,.097]],.036),SUN,-.031,.948,d*.106);
 }
 twinkles(a,SUN,[[-1.212,.896,.18,.108],[-1.034,1.234,0,.074],[.76,1.469,0,.094],[1.367,.719,.06,.064]]);
 }],
 space:['Starlight Voyager',g=>{
 const violet=paint('773AE1'),pink=glow('FF67CF'),a=node(g,0,2.435,0);
 band(g,NIGHT,.161,1.469,.29,1.263);hoop(g,CYAN,.206,1.43,.049);band(g,violet,.343,1.061,.136,1.417);
 band(g,NIGHT,.446,.771,.114,1.082);hoop(g,pink,.521,.753,.057);
 const orb=a;
 const top=flask(node(orb,0,0,0,0,0,-.606),[[0,-1.649],[.607,-1.54],[1.135,-1.217],[1.505,-.71],[1.663,0],[1.569,.591],[1.295,1.054],[.796,1.46],[.43,1.611],[.421,1.951]],NIGHT,CYAN);
 band(top,violet,.214,.487,.151);add(top,star(.434,.179),SUN,0,.611,0);
 const rings=node(orb,0,-.484,0,.12,0,.278);
 hoop(rings,violet,0,2.006,.124,34);hoop(rings,pink,.018,2.187,.034,36);
 const planets=move(rings,'spin','y',.065,0);
 around(4,(t,i)=>{
 const f=node(planets,2.048*cos(t),0,2.048*sin(t),0,0,.4,i%2?.61:1);
 oval(f,i%2?CYAN:pink,0,0,0,.292,.292,.292,12);
 hoop(f,NIGHT,0,.32,.052,14);
 });
 add(orb,lathe([[0,-1.61],[.587,-1.502],[1.062,-1.178],[1.417,-.693],[1.456,-.546],[0,-.546]],24),violet);
 const ocean=node(orb,0,-.54,0);wake(ocean,pink);
 const h=deck(ocean,0,1.168);hull(h,NIGHT,CYAN,SUN,.17);
 mast(h,-.146,1.674,GOLD);
 for(const d of sides)line(h,GOLD,-.146,1.576,1.119*d,.57);
 line(h,GOLD,-.83,.473,.947,.511);add(h,star(.193,.076),SUN,-.146,1.658,0);
 add(h,plate([[-1.084,.59],[-.673,.948],[-.255,1.52],[-.286,.935],[-.166,.423],[-.634,.545]],.087),pink);
 add(h,plate([[-.037,.417],[.089,1.008],[-.072,1.466],[.654,.982],[1.012,.584],[.557,.618]],.092),CYAN);
 for(const d of sides){
 add(h,star(.186,.042,4,.345),IVORY,.327,.901,d*.077);
 add(h,star(.113,.041,4,.345),SUN,-.526,.867,d*.077);
 }
 twinkles(orb,IVORY,[[-1.104,.733,0,.119],[-.831,1.04,0,.067],[.979,.957,0,.118],[1.257,.66,0,.07],[.136,1.203,.62,.08]]);
 around(14,t=>spark(g,SUN,1.25*sin(t),.313,1.25*cos(t),.059));
 }]
};
