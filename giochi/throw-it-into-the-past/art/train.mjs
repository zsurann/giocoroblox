import * as K from './kit.mjs';
const {PI,sin,cos,abs,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,rock,paint,glow,star,crystal,GOLD,IVORY,RED,SUN,CYAN,ICE,SNOW,LAVA,TURQ,LAPIS,NIGHT,PINK}=K;
const H=PI/2, D=[-1,1], ink=paint('19203E'), cherry=paint('CA1836'), mint=glow('80FFE4');
const plate=(p,t=.09,b=.014)=>extrude(shape(p),t,b);
const disc=(g,c,r,z,y=1.57,h=.1,x=0,n=16)=>add(g,cyl(r,r,h,n),c,x,y,z,H);
const bead=(g,c,x,y,z,w,h=w,l=w,n=10)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,l);
const pose=(g,y=0,a=-.268)=>node(g,0,y,0,0,a);
function wheels(g,c,t,light,dark=ink,small=false,layout=[[-1.14,.61],[.04,.52],[1.13,.42]]){
  add(g,box(1.46,.29,3.74),dark,0,.84,0);
  add(g,box(1.79,.13,3.88),t,0,1.01,0);
  for(const d of D){
    const w=node(g,d*.85,0,0,0,d*H);
    for(const [z,r] of layout){
      const a=node(w,-z*d,r,0,0,0,0,r);
      disc(a,dark,1,0,0,.37,0,small?10:12); disc(a,c,.84,.18,0,.11,0,small?9:12);
      if(!small){
        disc(a,dark,.67,.24,0,.06,0,12);
        around(4,b=>add(a,box(.109,1.46,.06),t,0,0,.29,0,0,b/2));
      }
      disc(a,t,.335,.32,0,.18,0,small?6:8);
      if(!small) disc(a,light,.18,.425,0,.06,0,8);
    }
    const [[a,r],[b,s]]=layout;
    add(w,box(b-a,.105,.075),t,-d*(a+b)/2,(r+s)/2-.139,.304,0,0,d*(r-s)/(b-a));
    for(const [z,R] of layout.slice(0,2)) disc(w,c,.075,.309,R-.139,.19,-z*d,7);
  }
}
function tank(g,c,t,dark=ink,r=.655,n=16){
  disc(g,c,r,.51,1.57,2.34,0,n);
  for(const z of [-.37,.45,1.46]) disc(g,t,r+.035,z,1.57,.083,0,n);
  disc(g,dark,r+.025,1.65,1.57,.25,0,n); disc(g,t,r*.89,1.79,1.57,.1,0,n);
  disc(g,dark,r*.755,1.85,1.57,.1,0,n);
}
function cab(g,c,t,l,dark=ink,y=2.67){
  add(g,box(1.61,1.68,1.34),c,0,1.86,-1.12);
  add(g,box(1.68,.09,1.42),t,0,1.66,-1.12);
  add(g,box(1.48,.182,.21),dark,0,1.294,-1.854);
  for(const d of D){
    disc(g,t,.136,-1.954,1.303,.113,d*.579,9);
    disc(g,l,.082,-2.026,1.303,.064,d*.579,8);
    for(const z of [-1.74,-.5])add(g,box(.105,y-1.1,.12),t,d*.8,(y+1.1)/2,z);
    for(const h of [node(g,d*.81,2.15,-1.12,0,d*H),node(g,0,2.15,-1.8,0,PI),node(g,0,2.15,-.44)]){
      if(d===1 && !h.position.x)continue;
      add(h,box(.96,.83,.07),dark);
      for(const i of D){
        add(h,plate([[-.175,-.33],[.175,-.33],[.175,.17],[0,.34],[-.175,.17]],.045),l,i*.218,0,.054);
        add(h,box(.38,.05,.04),t,i*.218,.05,.1);
      }
    }
    add(g,octa(.13),t,d*.825,1.38,-1.11,0,0,0,.5,1,1.6);
  }
  add(g,box(1.94,.13,1.64),t,0,y,-1.12);
}
function roof(g,c,t,y=2.77){
  add(g,plate([[-1,0],[-.87,.18],[-.48,.3],[.48,.3],[.87,.18],[1,0]],1.72,.035),c,0,y,-1.12);
  for(const d of D)add(g,box(.085,.085,1.77),t,d*.97,y+.04,-1.12);
}
function stack(g,c,t,l,z=1.11,s=1){
  const h=node(g,0,2.12,z,0,0,0,s);
  add(h,lathe([[.35,0],[.34,.14],[.215,.23],[.215,.61],[.43,1.03],[.43,1.13],[0,1.13]],12),c);
  for(const [r,y] of [[.28,.21],[.25,.58],[.47,1.09]])add(h,cyl(r,r,.09,12),t,0,y);
  add(h,cyl(.35,.35,.04,12),l,0,1.156);return h;
}
function pilot(g,c,t,l){
  add(g,box(2,.24,.29),c,0,.91,1.89);
  for(let i=-4;i<=4;i++) add(g,box(.109,.13,.75),t,i*.195,.54,2.16-abs(i)*.016,.88);
  add(g,box(1.85,.1,.205),c,0,.27,2.36);
  for(const d of D){disc(g,t,.156,2.04,.91,.19,.79*d,10);disc(g,l,.101,2.15,.91,.06,.79*d,8)}
}
function rail(g,c,t){
  for(let i=-4;i<=4;i++)add(g,box(2.45,.12,.31),c,0,.06,i*.51);
  for(const d of D)add(g,box(.155,.118,4.58),t,d*.85,.177,0);
  return node(g,0,.23,0);
}
function puff(g,c,y,z,s=1){
  const h=move(g,'bob','y',.105,.58,0,y,z);
  for(const [x,a,b,r] of [[0,0,0,.16],[.06,.25,-.17,.235],[-.08,.42,-.45,.28],[.02,.51,-.75,.19],[0,.56,-1.07,.094]])
    bead(h,c,x*s,a*s,b*s,r*s,r*s,r*s,8);
}
function bell(g,c,t,z=0){
  add(g,lathe([[.27,0],[.28,.21],[.21,.36],[.1,.42],[0,.42]],12),c,0,2.13,z);
  add(g,cyl(.31,.31,.07,12),t,0,2.26,z);
}
export const train={
base:['Steam Train',g=>{
  g=pose(g); wheels(g,cherry,GOLD,SUN,ink,true);tank(g,RED,GOLD,ink,.655,10);
  add(g,box(1.57,1.65,1.32),LAPIS,0,1.84,-1.12);
  for(const d of D){
    add(g,box(.08,.68,.91),SUN,.79*d,2.13,-1.12);
    add(g,box(.12,.74,.08),GOLD,.81*d,2.13,-1.12);
    add(g,box(.47,.61,.09),SUN,d*.35,2.13,-1.79);
  }
  add(g,box(1.64,.107,1.416),GOLD,0,1.595,-1.12);
  add(g,box(1.52,.186,.171),cherry,0,1.275,-1.814);
  for(const d of D)disc(g,GOLD,.099,-1.931,1.275,.104,d*.56,7);
  add(g,box(1.95,.11,1.6),GOLD,0,2.68,-1.12);
  roof(g,cherry,GOLD);stack(g,ink,GOLD,SUN);bell(g,GOLD,cherry);
  disc(g,GOLD,.37,1.94,1.57,.1,0,10);disc(g,SUN,.286,2.02,1.57,.1,0,10);
  pilot(g,cherry,GOLD,SUN);
  add(move(g,"spin","z",.24,0,0,1.57,2.11),extrude(K.starShape(5,.213,.11),.05,0),cherry);
}],
grandpa:['Tick Tock Limited',g=>{
  const green=paint('007161'),oak=paint('773032');
  g=rail(pose(g),oak,GOLD);wheels(g,oak,GOLD,SUN);tank(g,green,GOLD);
  cab(g,green,GOLD,SUN);roof(g,oak,GOLD);pilot(g,oak,GOLD,SUN);
  stack(g,ink,GOLD,SUN,1.12,1.08);puff(g,IVORY,3.58,1.12);
  bell(g,GOLD,oak,.01);
  for(const d of D){
    add(g,tube([[d*.58,1.36,1.59],[d*.78,1.43,1.21],[d*.78,1.43,.13],[d*.79,1.64,-.42]],.055,9,6),GOLD);
    for(const z of [-.17,.31,.85,1.32])bead(g,GOLD,d*.651,1.78,z,.063);
    add(g,cyl(.105,.16,.39,8),GOLD,d*.8,1.29,1.85);bead(g,SUN,d*.8,1.54,1.85,.135);
  }
  disc(g,GOLD,.735,1.92);disc(g,IVORY,.62,1.987);
  around(12,(a,i)=>add(g,box(.057,i%3?.093:.16,.055),oak,-sin(a)*.504,1.57+cos(a)*.504,2.056,0,0,a));
  for(const [s,l] of [[-.1,.413],[-.014,.305]]){
    const h=move(g,'spin','z',s,0,0,1.57,s===-.1?2.116:2.18);
    add(node(h,0,0,0,0,0,s===-.1?-.98:1.04),box(.077,l+.09,.048),ink,0,l/2-.044);
  }
  disc(g,GOLD,.11,2.24);disc(g,SUN,.07,2.301);
  const k=move(g,'spin','y',.16,0,0,3,-1.12);
  add(k,cyl(.095,.11,.56,10),GOLD,0,.245);
  for(const d of D)add(k,torus(.262,.075,16,6),GOLD,d*.247,.61,0);
}],
pirate:['Kraken Cannonball',g=>{
  const sea=paint('087A98'),oak=paint('802D29'),coral=paint('FF5353');
  g=pose(g,.24);
  add(g,lathe([[0,0],[1.24,0],[1.39,.145],[1.26,.265],[0,.27]],24),sea,0,-.24,0,0,0,0,1,1,1.78);
  wheels(g,sea,GOLD,mint);tank(g,oak,GOLD);cab(g,oak,GOLD,mint);roof(g,ink,GOLD);
  stack(g,ink,GOLD,mint,1.16,.84);
  add(g,plate([[-.56,0],[-.58,.12],[-.242,.184],[0,.324],[.242,.184],[.58,.12],[.56,0]],.282),ink,0,1.949,2.176);
  add(g,box(1.135,.06,.31),GOLD,0,1.953,2.176);
  add(g,octa(.091),mint,0,2.099,2.345);
  K.skull(g,1.03,0,1.5,1.995,IVORY,ink);
  for(const d of D){
    bead(g,mint,d*.198,1.61,2.502,.066);
    const h=move(g,'swing','z',.084,.46,d*1.056,0,1.25);
    const p=[[0,.03,0],[d*.43,.42,.17],[d*.53,1.15,.09],[d*.39,1.64,-.13],[d*.24,1.98,-.26],[d*.54,2.12,-.26],[d*.68,1.92,-.22],[d*.54,1.84,-.18]];
    const arm=horn(p,u=>.245*(1-u)**.73,24,8),v=arm.attributes.position;
    add(h,arm,coral);
    for(let i=2;i<=16;i+=2){
      let k=9*(i+1);
      for(let j=k+1;j<9*(i+2);j++)if(v.getZ(j)>v.getZ(k))k=j;
      const r=.121-i*.004;
      bead(h,IVORY,v.getX(k),v.getY(k),v.getZ(k),r,r,.055,7);
    }
    add(g,horn([[d*.31,.08,2.2],[d*.92,.25,1.84],[d*1.21,.24,.67],[d*1.28,.16,-.64],[d*1.58,.66,-1.84]],u=>.188*sin(PI*u),12,6),mint);
    add(g,tube([[0,.31,2.44],[d*.54,.49,2.26],[d*.98,1.07,1.88]],.094,6,6),GOLD);
  }
  for(const d of D){
    add(g,tube([[0,.31,2.44],[d*.244,.485,2.372],[d*.49,.831,2.05]],.044,5,5),GOLD);
    add(g,tube([[d*.99,3.128,-.868],[d*.799,3.486,-.867],[0,4.149,-.867]],.037,5,5),GOLD);
  }
  add(g,box(1.96,.21,.29),oak,0,.94,1.91);
  add(g,cyl(.06,.098,1.82,9),GOLD,0,3.79,-.902);
  for(let i=-3;i<=3;i++)add(g,plate([[0,0],[.18,.43],[.15,.72],[0,1.04],[-.08,1.04],[.044,.56],[-.08,0]],.308,0),i%2?coral:IVORY,i*.308,3.11,-.82,0,-H);
  for(const y of [3.11,4.15])add(g,cyl(.055,.055,2.39,9),GOLD,0,y,-.85,0,0,H);
  add(g,plate([[0,0],[-.91,.06],[-.64,.22],[-.97,.41],[0,.36]],.066),ink,0,4.29,-.902);
  add(g,star(.129,.1),GOLD,-.363,4.49,-.902);
}],
castle:['Rosebell Express',g=>{
  const violet=paint('6326AD'),rose=paint('F52A76');
  g=pose(g,.25);
  add(g,box(2.28,.25,4.3),violet,0,-.125,0);add(g,box(2.35,.07,4.36),GOLD,0,-.134,0);
  wheels(g,rose,GOLD,PINK,violet);tank(g,IVORY,GOLD,violet);cab(g,IVORY,GOLD,PINK,violet);
  function tower(x,y,z,r,h){
    const a=node(g,x,y,z,0,0,0,r);
    add(a,cyl(.81,.81,1.38,10),IVORY,0,.54);
    add(a,cyl(1,.85,.23,10),GOLD,0,1.18);
    around(5,u=>{const b=node(a,0,0,0,0,u);add(b,plate([[-.18,.22],[.18,.22],[.18,.76],[0,.95],[-.18,.76]],.1),violet,0,0,.78)});
    add(a,lathe([[0,1.3],[1.19,1.3],[.79,1.7],[.39,1.35+h*.6],[0,1.35+h]],10),violet);
    add(a,cyl(.84,.94,.15,10),rose,0,1.61);
    bead(a,GOLD,0,1.32+h,0,.164);
  }
  tower(0,2.66,-1.13,.532,2.23);
  for(const d of D){
    tower(d*.85,2.27,-.87,.347,2.64);
    for(let i=0;i<4;i++){
      const h=node(g,d*.695,1.79,i*.417-.19,0,d*H);
      add(h,plate([[-.19,0],[.19,0],[.19,-.46],[0,-.64],[-.19,-.46]],.08),i%2?violet:rose);
      add(h,octa(.103),GOLD,0,-.27,.076);
    }
    add(g,cyl(.158,.17,1.04,9),IVORY,d*.82,.8,1.91);
    add(g,cone(.24,.52,9),rose,d*.82,1.57,1.91);
    bead(g,GOLD,d*.82,1.84,1.91,.07);
  }
  const f=move(g,'swing','y',.4,.63,0,4.54,-1.13);
  add(f,cyl(.035,.035,.56,7),GOLD,0,.22);
  add(f,plate([[0,.12],[-.89,.13],[-.58,.29],[-.94,.49],[0,.45]],.06),rose);
  stack(g,violet,GOLD,PINK,1.14,1.07);bell(g,rose,GOLD);
  for(let i=0;i<3;i++)add(move(g,'bob','y',.084,.68,0,3.57+.239*i,1.13-.227*i,i),K.heart(.155-i*.027,.071),PINK,0,0,0,0,-.34,i*.27);
  for(let i=-2;i<=2;i++)add(g,octa(.099),i?GOLD:PINK,i*.265,.821,2.063);
  add(g,box(1.82,.44,.32),rose,0,.8,1.89);
  for(let i=-3;i<=3;i++)add(g,box(.098,.56,.136),GOLD,i*.189,.495,1.955);
  add(g,box(1.67,.091,.18),GOLD,0,.237,1.955);
  around(8,a=>bead(g,rose,.48*cos(a),1.57+.48*sin(a),1.932,.208,.208,.107,8));
  add(g,K.heart(.378,.125),GOLD,0,1.63,2.05);add(g,K.heart(.29,.122),PINK,0,1.63,2.14);
}],
pharaoh:['Sphinx Sunliner',g=>{
  g=pose(g,.31,-.113);
  for(let i=0;i<3;i++)add(g,box(2.64-i*.19,.11,4.49-i*.18),i===1?LAPIS:GOLD,0,-.255+i*.11,0);
  wheels(g,TURQ,GOLD,SUN,LAPIS);tank(g,LAPIS,GOLD);cab(g,GOLD,LAPIS,CYAN);
  for(let i=0;i<4;i++)add(g,cyl(1.125-i*.282,1.39-i*.282,.257,4),i===2?TURQ:GOLD,0,2.86+i*.257,-1.12,0,PI/4);
  add(g,cone(.32,.37,4),SUN,0,3.96,-1.12,0,PI/4);
  stack(g,GOLD,LAPIS,CYAN,1.01,.91);
  add(g,box(2.05,.26,.32),GOLD,0,.86,1.89);
  for(const d of D){
    const a=node(g,0,0,0);a.scale.x=d;
    const wing=node(a,.544,1.467,1.075,0,.51);
    add(wing,plate([[0,0],[.49,-.047],[.95,.104],[1.291,.382],[1.57,.731],[1.76,1.185],[1.86,1.72],[1.39,1.303],[.886,1.02],[.43,.883],[0,.849]],.134),GOLD);
    for(let i=0;i<6;i++){
      const u=i/6,v=(i+1)/6;
      const tip=t=>[.14+1.623*t, .788+.73*t**3];
      const root=t=>[.131+1.13*t,.056+.391*t*t];
      add(wing,plate([root(u+.014),root(v-.014),tip(v-.014),tip(u+.014)],.062,0),i%2?TURQ:LAPIS,0,0,.117);
    }
    add(wing,tube([[0,.055,0],[.522,.027,0],[1.188,.387,0],[1.638,.973,0],[1.852,1.72,0]],.079,12,6),GOLD);
    add(wing,octa(.15),CYAN,.268,.426,.181,0,0,0,.79,1.69,.55);
    add(a,plate([[.21,2],[.85,2.68],[.79,1.81],[.96,.88],[.48,.87],[.44,1.51]],.29),LAPIS,.0,0,1.963);
    for(let i=0;i<5;i++)add(a,box(.36,.084,.08),GOLD,.722+.015*i,1.67-i*.17,2.127);
    add(a,plate([[.33,2.05],[.768,2.55],[.68,2.01]],.09),TURQ,0,0,2.15);
  }
  bead(g,GOLD,0,1.619,2.07,.679,.696,.39,16);
  for(const d of D){
    const e=node(g,d*.306,1.64,2.413,0,d*.31,d*.214);
    bead(e,ink,0,0,0,.219,.143,.063);bead(e,CYAN,0,0,.047,.141,.098,.04);
    bead(e,ink,0,0,.075,.039,.09,.02);
    bead(g,IVORY,d*.111,1.39,2.453,.148,.112,.085);
    add(g,box(.33,.047,.08),LAPIS,d*.29,1.877,2.4,0,d*.374,d*.18);
  }
  add(g,octa(.105),ink,0,1.48,2.54,0,0,0,1,.79,.64);
  add(g,octa(.164),TURQ,0,2.059,2.393);
  for(let i=-3;i<=3;i++)add(g,box(.102,.526,.14),i%2?TURQ:GOLD,i*.221,.549,1.927,.371);
  add(g,box(1.624,.112,.157),LAPIS,0,.292,2.025);
  const s=move(g,'bob','y',.115,.48,0,3.807,1.037);
  disc(s,SUN,.374,0,0,.14);add(s,octa(.237),TURQ,0,0,.09,0,0,0,.75,1,.41);add(s,torus(.408,.044,20,5),GOLD);
  around(10,a=>add(s,octa(.108),GOLD,.56*cos(a),.56*sin(a),0,0,0,a,1.43,.51,.58));
}],
ice:['Polar Tusk',g=>{
  const blue=paint('3166BC'),fur=paint('9B62BC');
  g=pose(g,.173);wheels(g,ICE,SNOW,CYAN,blue);tank(g,blue,ICE);cab(g,blue,SNOW,mint);roof(g,ICE,SNOW);
  for(const d of D){
    add(g,tube([[d*.844,-.084,-2.09],[d*.844,-.084,1.64],[d*.844,.044,2.21],[d*.844,.417,2.41]],.089,14,6),ICE);
    for(let i=0;i<6;i++){
      const z=-1.91+.309*i;
      bead(g,SNOW,d*.885,2.864,z,.243,.164,.247,6);
      add(g,cone(.104,.363+i%3*.137,5),ICE,d*1,2.62,z,PI);
    }
    bead(g,blue,d*.777,1.616,1.743,.518,.641,.244);
    bead(g,fur,d*.825,1.616,1.893,.354,.473,.153,8);
    add(g,horn([[d*.385,1.22,2.15],[d*.665,.858,2.42],[d*1.069,.984,2.52],[d*1.247,1.491,2.48]],u=>.166*(1-u*u),12,8),IVORY);
  }
  bead(g,blue,0,1.597,1.952,.802,.748,.48,16);
  for(const d of D){
    bead(g,ink,d*.355,1.663,2.383,.148,.182,.077);bead(g,SNOW,d*.319,1.728,2.45,.053);
    bead(g,fur,d*.536,1.441,2.277,.117,.056,.049);
    for(let i=0;i<3;i++)bead(g,SNOW,d*(.133+.21*i),2.209-i*.065,2.127,.229,.195,.216,6);
  }
  const h=move(g,'swing','z',.174,.62,0,1.53,2.303);
  add(h,horn([[0,0,0],[0,-.45,.245],[0,-.78,.366],[0,-.822,.635],[0,-.59,.801]],u=>.231-.114*sin(u*2.57),15,10),blue);
  add(h,cyl(.147,.144,.095,10),ICE,0,-.59,.8,.34);
  stack(g,ICE,SNOW,CYAN,1.122,.85);
  const a=move(g,'spin','z',.088,0,0,3.739,1.126);
  around(6,u=>{
    const b=node(a,0,0,0,0,0,u);add(b,crystal(.094,.633,5),CYAN);
    for(const d of D)add(b,crystal(.058,.237,5),CYAN,0,.299,0,0,0,d*.83);
  });
  for(const d of D)for(let i=0;i<3;i++)add(g,octa(.097),mint,d*.668,1.607,i*.354-.119,0,0,0,.55,1.62,1);
  for(let i=-1;i<2;i++)K.tree(g,i*.506,2.991,-1.12,i? .769:1.257,mint,blue);
}],
dino:['Hatchling Choo Choo',g=>{
  const leaf=paint('269649'),lime=paint('A5E336'),orange=paint('FF812A'),wood=paint('74362B');
  g=pose(g,0,-.215);
  add(g,box(2.213,.127,4.25),leaf,0,.065,0);
  for(const d of D){
    add(g,box(.186,.12,4.413),wood,d*.85,.172,0);
    for(let i=-3;i<=3;i++)add(g,rock(.191,0),i%2?lime:leaf,d*1.125,.13,i*.505,0,i,0,1,.654,1.565);
  }
  g=node(g,0,.232,0);
  wheels(g,orange,IVORY,SUN,wood);tank(g,lime,leaf,wood);cab(g,leaf,wood,SUN,wood);
  add(g,horn([[0,1.23,-1.72],[0,1.47,-2.22],[0,2.07,-2.65],[0,2.36,-2.51]],u=>.426*(1-u),10,8),lime);
  for(let i=0;i<3;i++)add(g,cone(.146,.334,6),orange,0,1.788+i*.212,-1.971-i*.219,-.45);
  for(const d of D)for(let i=0;i<3;i++)add(g,crystal(.168,.638,5),i%2?leaf:lime,d*.31,2.696,-1.581+i*.443,0,0,-d*(.68+i*.148));
  const egg=move(g,'bob','y',.074,.63,0,3.529,-1.12);
  bead(egg,orange,0,.066,0,.531,.468,.46,10);
  bead(egg,lime,0,-.059,.316,.389,.222,.264,8);
  for(const d of D){
    bead(egg,ink,d*.246,.154,.393,.096,.122,.059);bead(egg,IVORY,d*.225,.192,.449,.033);
    bead(egg,wood,d*.129,-.008,.555,.039);
    add(egg,cone(.093,.232,6),IVORY,d*.273,.516,0,0,0,-d*.39);
  }
  add(g,lathe([[.47,0],[.672,.223],[.732,.492],[0,.492]],12),IVORY,0,2.712,-1.12);
  around(9,a=>{
    const h=node(g,0,3.177,-1.12,0,a);
    add(h,plate([[-.245,0],[.245,0],[0,.255]],.1,0),IVORY,0,0,.663);
    add(h,octa(.079),orange,0,-.173,.718);
  });
  stack(g,wood,orange,SUN,.542,.968);
  for(let i=-4;i<=4;i++){
    const h=node(g,0,1.59,1.668,0,0,i*.413);
    bead(h,leaf,0,.789,0,.368,.462,.211,8);
    bead(h,orange,0,.947,.132,.18,.209,.116,6);
    add(h,cone(.119,.295,6),IVORY,0,1.324,0);
  }
  bead(g,lime,0,1.526,2,.817,.73,.529,14);
  bead(g,lime,0,1.29,2.414,.676,.367,.391,12);
  for(const d of D){
    bead(g,ink,d*.379,1.717,2.435,.155,.21,.083);
    bead(g,IVORY,d*.342,1.798,2.513,.062);
    bead(g,leaf,d*.234,1.366,2.771,.076,.059,.036);
    add(g,horn([[d*.419,1.976,2.259],[d*.541,2.235,2.444],[d*.628,2.605,2.507]],u=>.167*(1-u),7,7),IVORY);
    for(let i=0;i<3;i++)add(g,cone(.148,.375,6),orange,d*.553,1.985,.131+i*.43,0,0,-d*.88);
  }
  add(g,cone(.153,.364,7),IVORY,0,1.751,2.629,.396);
  add(g,tube([[-.364,1.211,2.734],[0,1.123,2.762],[.364,1.211,2.734]],.026,8,5),wood);
  add(g,box(1.86,.24,.38),wood,0,.847,1.875);
}],
lava:['Magma Mole',g=>{
  const coal=paint('352843'),steel=K.metal('706584'),red=paint('F63B21');
  g=pose(g,.3,-.32);
  add(g,box(2.29,.171,4.151),LAVA,0,-.144,0);
  for(let i=-3;i<=3;i++)add(g,cyl(1.268,1.296,.304,7),coal,0,-.15,i*.602,0,0,0,1,1,.255);
  wheels(g,red,steel,SUN,coal);tank(g,LAVA,steel,coal);cab(g,red,coal,SUN,coal);roof(g,coal,LAVA);
  for(let i=0;i<4;i++){
    disc(g,coal,.701,-.141+i*.449,1.57,.319,0,10);
    for(const d of D){
      add(g,crystal(.162,.579-i*.054,5),steel,d*.565,1.846,-.141+i*.449,0,0,-d*.938);
      add(g,octa(.098),SUN,d*.69,1.576,-.141+i*.449);
    }
  }
  for(const d of D){
    const h=node(g,d*1.014,1.68,-1.149,0,0,-d*.169);
    add(h,cyl(.204,.256,1.894,8),steel,0,.651);
    for(const y of [.211,1.176,1.509])add(h,cyl(.253,.253,.124,8),LAVA,0,y);
    add(g,box(.42,.218,.556),coal,d*.915,1.372,-1.149);
    K.flame(move(h,'bob','y',.085,.86,0,1.516,0,d),.57,0,0,0,SUN);
    add(g,plate([[-.36,-.27],[.239,-.27],[.381,.342],[0,.117],[-.261,.445]],.387),red,d*.915,.719,1.875,0,d*.187);
  }
  for(let i=-3;i<=3;i++){
    add(g,box(.176,.193,.827),coal,i*.229,.613,2.088-abs(i)*.064,.79);
    add(g,box(.104,.203,.351),LAVA,i*.229,.466,2.233-abs(i)*.064,.79);
  }
  for(const d of D)add(g,box(.107,.079,2.05),LAVA,.913*d,.979,.499);
  stack(g,coal,LAVA,SUN,.866,.94);
  const f=move(g,'bob','y',.09,.668,0,3.121,.866);
  for(let i=-2;i<=2;i++)add(f,horn([[i*.086,0,0],[i*.15,.372,-.141],[i*.216,1.176-abs(i)*.29,-.452]],u=>(i?.13:.23)*(1-u*u),7,6),i%2?SUN:LAVA);
  for(let i=0;i<7;i++)add(f,octa(.045+i%3*.023),SUN,.707*sin(i*4),.764+i*.09,.29*cos(i*4));
  disc(g,LAVA,.728,1.934,1.57,.158);
  const a=move(g,'spin','z',-.36,0,0,1.57,2.006);
  add(a,cone(.621,1.261,14),steel,0,0,.628,H);
  for(const d of D)add(a,horn(Array.from({length:23},(_,i)=>[d*(.616-i*.026)*cos(i*.49),d*(.616-i*.026)*sin(i*.49),i*.054]),u=>.071-.036*u,36,6),SUN);
  around(10,u=>disc(a,coal,.051,.046,.665*sin(u),.069,.665*cos(u),7));
}],
space:['Milky Way Flyer',g=>{
  const plum=paint('4920AC'),pink=paint('F72A93');
  g=pose(g,.593,-.242);
  add(g,lathe([[0,0],[1.39,0],[1.49,.117],[1.32,.224],[0,.224]],24),NIGHT,0,-.593,0,0,0,0,1,1,1.66);
  for(const d of D){
    add(g,tube([[d*.85,-.438,-2.015],[d*.85,-.322,-1.18],[d*.85,-.319,1.047],[d*.85,-.438,2.014]],.056,9,6),CYAN);
    for(let i=-2;i<=2;i++)add(g,octa(.068),PINK,d*1.349,-.451,i*.475);
  }
  g=move(g,'bob','y',.091,.48);
  wheels(g,pink,CYAN,SNOW,plum,[[-1.071,.584],[.214,.445],[1.265,.351]]);
  tank(g,SNOW,pink,plum);stack(g,plum,CYAN,PINK,1.093,.823);
  add(g,cyl(.938,.692,.963,12),plum,0,1.535,-1.099);
  add(g,cyl(.998,.987,.16,14),pink,0,2.031,-1.099);
  add(g,torus(.913,.049,20,5),CYAN,0,2.143,-1.099,H);
  add(g,torus(.92,.041,20,5,PI),SNOW,0,2.115,-1.099,0,0,0,1,1.175,1);
  for(let i=-2;i<=2;i++)disc(g,CYAN,.084,-1.91+.032*i*i,1.56,.269,i*.269,8);
  bead(g,K.glass('76DAFF'),0,2.093,-1.099,.913,1.086,.913,16);
  bead(g,TURQ,0,2.537,-1.085,.617,.49,.56,14);
  for(const d of D){
    bead(g,plum,d*.279,2.55,-.608,.145,.191,.089);
    bead(g,SNOW,d*.248,2.62,-.529,.052);
    add(g,tube([[d*.22,2.871,-1.124],[d*.384,3.048,-1.146]],.035,3,5),TURQ);
    bead(g,PINK,d*.384,3.048,-1.146,.086);
    const a=node(g,d*.939,1.552,-.668,0,d*H);
    add(a,plate([[-1*d,0],[1.662*d,.07],[2.01*d,1.548],[.57*d,.582]],.159),pink);
    disc(g,plum,.331,-.909,1.522,2.284,d*1.071);
    disc(g,CYAN,.35,-2.017,1.522,.184,d*1.071);
    add(g,cone(.302,.473,10),SNOW,d*1.071,1.522,.454,H);
    add(g,cone(.263,.89,9),PINK,d*1.071,1.522,-2.527,-H);
    add(a,star(.206,.081),SNOW,d*1.485,.781,.105);
  }
  for(const d of D){
    for(let i=0;i<3;i++)add(g,box(.06,.276,.064),CYAN,d*1.401,1.516,-1.581+i*.206,.38);
    add(g,torus(.278,.047,14,5),pink,d*1.071,1.522,-.372);
  }
  disc(g,CYAN,.59,1.953);disc(g,plum,.514,2.014);
  add(g,star(.451,.156),SUN,0,1.57,2.139);
  for(const d of D){
    disc(g,plum,.218,1.994,.871,.243,d*.788);
    disc(g,CYAN,.151,2.139,.871,.092,d*.788);
    add(g,torus(.328,.057,14,5),pink,d*1.071,1.522,-.097);
  }
  add(g,box(1.936,.184,.38),pink,0,.861,1.873);
  const p=move(g,'spin','y',.127,0,0,3.663,1.044);
  bead(p,pink,0,0,0,.47,.47,.47,14);
  add(p,torus(.664,.067,24,6),CYAN,0,0,0,1.22,0,.45);
  for(const d of D)add(p,star(.134,.07,4),SUN,d*.792,d*.37,0);
}]
};
