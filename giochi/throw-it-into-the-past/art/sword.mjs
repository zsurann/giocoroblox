import * as K from './kit.mjs';
const {PI,TAU,sin,cos,add,node,move,around,paint,glow,metal,ball,box,cyl,cone,rock,octa,torus,lathe,flat,shape,extrude,tube,horn,cut,crystal,star,GOLD,SILVER,IVORY,NIGHT,RED,LAPIS,TURQ,ICE,DEEP,SNOW,CYAN,SUN,LIGHT,PINK,LAVA,RUBY,AMETHYST}=K;
const ink=paint('191633'), wine=paint('791F39'), mint=glow('66FFCB'), sea=paint('095678'), plum=paint('8021AA'), jade=paint('008866'), lime=paint('A4E538');
const plate=(p,d=.1,b=.014)=>extrude(shape(p),d,b);
const pair=f=>{for(const s of [-1,1]) f(s)};
const mirror=(g,f)=>pair(s=>{const h=node(g); h.scale.x=s; f(h,s)});
const disk=(g,r,y,t,c,n=24,R=r)=>add(g,cyl(r,R,t,n),c,0,y,0);
const face=(g,r,x,y,z,c,t=.1,n=16)=>add(g,cyl(r,r,t,n),c,x,y,z,PI/2);
const hoop=(g,r,y,t,c)=>add(g,torus(r,t,24,5),c,0,y,0,PI/2);
const jewel=(g,x,y,z,r,c)=>add(g,cut(r),c,x,y,z,PI/2);
const spark=(g,x,y,z,r,c)=>add(g,octa(r),c,x,y,z,0,0,0,.68,1.55,.68);
function glints(g,c,p){
  const h=move(g,'bob','y',.105,.58);
  for(const [x,y,z,r=.08] of p) spark(h,x,y,z,r,c);
}
function grip(g,c,t=GOLD,r=.135){
  disk(g,r,.59,1,c,10);
  for(let i=0;i<5;i++) add(g,cyl(r+.018,r+.018,.045,10),t,0,.34+i*.14,0,0,0,.19);
  for(const y of [.21,1.02]) disk(g,r+.07,y,.11,t,10);
}
function blade(g,p,c,inner,w=.62,d=.15){
  const q=p.concat(p.slice(0,-1).reverse().map(([x,y])=>[-x,y]));
  add(g,plate(q,d,.035),c);
  if(inner) add(g,plate(q.map(([x,y])=>[x*w,y*.916]),d+.112,.01),inner);
}
function fins(g,c,x,y,l,w,a,z=0){
  add(g,plate([[0,0],[.28,.75],[.76,1],[1,1.85],[.87,.45],[.35,-.45],[0,-.52]],.12),c,x,y,z,0,0,a,l,w,1);
}
function dial(g,r,z){
  face(g,r,0,0,z,GOLD,.18,24);face(g,r*.86,0,0,z+.1,IVORY,.08,24);
  around(12,(a,i)=>add(g,box(.037,i%3?.067:.116,.035),ink,-sin(a)*r*.68,cos(a)*r*.68,z+.154,0,0,a));
  for(const [a,l,c] of [[.94,.43,ink],[-.44,.59,wine]]) add(node(g,0,0,z+.18,0,0,a),box(.043,r*l,.048),c,0,r*l/2,0);
  const h=move(g,'spin','z',-.16,0,0,0,z+.225);
  add(h,box(.021,r,.024),wine,0,r*.24,0);face(g,.064,0,0,z+.26,GOLD);
}
function cog(g,x,y,z,r,s){
  const h=s?move(g,'spin','z',s,0,x,y,z):node(g,x,y,z);
  add(h,K.gear(r,10,.09),GOLD);face(g,r*.25,x,y,z,ink,.16,8);jewel(g,x,y,z+.08,r*.16,SUN);
}
export const sword={
base:['Sword',g=>{
  const h=node(g,0,2.72);
  grip(h,NIGHT); blade(h,[[.34,0],[.39,-.52],[.27,-2.17],[0,-2.67]],SILVER,LAPIS);
  mirror(h,f=>{
    fins(f,GOLD,.13,-.1,.98,.28,.08);
    fins(f,GOLD,.14,-.18,.73,.19,-.24,-.037);
    pair(j=>fins(f,LAPIS,.32,-.005,.65,.135,.13,.09*j));
    spark(f,.95,.29,.11,.085,CYAN);
  });
  add(h,flat(lathe([[0,1],[.24,1.13],[.21,1.26],[0,1.44]],8)),GOLD);
  pair(s=>{
    const f=node(h,0,0,0,0,s<0?PI:0);
    add(f,star(.41,.13,5,.65),GOLD,0,0,.14,0,0,PI);
    jewel(f,0,0,.25,.244,K.SAPPHIRE);spark(f,0,0,.403,.12,LIGHT);
    add(f,plate([[-.062,-.54],[0,-.39],[.062,-.54],[0,-2.2]],.04,0),CYAN,0,0,.149);
    spark(f,0,-.33,.19,.085,CYAN);spark(f,0,1.18,.22,.1,LAPIS);
  });
  glints(h,LIGHT,[[-.52,-.9,0],[.47,-1.42,.1,.06]]);
}],
grandpa:['Pendulum Edge',g=>{
  const oak=paint('70342B');
  disk(g,1.37,.1,.2,oak,12);disk(g,1.32,.24,.1,GOLD,12,1.4);disk(g,1.17,.4,.23,wine,12,1.28);hoop(g,1.16,.52,.05,GOLD);
  around(12,a=>spark(g,1.23*sin(a),.39,1.23*cos(a),.072,SUN));
  const h=node(g,0,2.91);grip(h,wine);
  blade(h,[[.41,0],[.33,-.87],[.33,-2.5],[0,-2.77]],GOLD,ink,.77);
  mirror(h,(f,s)=>{
    add(f,tube([[.2,.02,0],[.76,.08,0],[1.17,.43,0],[1.08,.62,0],[.95,.54,0]],.085,12,6),GOLD);
    add(f,plate([[.18,-.47],[.77,-.4],[1.25,.08],[.64,-.07],[.2,.21]],.23),oak);
    cog(f,.79,-.08,.18,.36,s*.12);
    const b=node(g,s*.85,.52,0);
    for(let i=-1;i<=1;i++){
      const y=.843+i*.227,x=s*i*.235;
      add(b,cyl(.108,.108,y,10),GOLD,x,y/2,0);add(b,cyl(.146,.103,.13,10),GOLD,x,y,0);
      add(b,cyl(.105,.105,.025,10),ink,x,y+.071,0);add(b,box(.089,.14,.036),ink,x,.22,.105);
    }
    cog(g,s*.73,.732,.364,.308,0);
  });
  for(const s of [-1,1]){
    const f=node(h,0,0,0,0,s<0?PI:0);
    if(s>0) dial(f,.545,.15);else {face(f,.5,0,0,.15,ink);cog(f,0,0,.26,.48,0)}
    const p=s>0?move(f,'swing','z',.134,.64,0,-.42,.22):node(f,0,-.42,.22);
    add(p,box(.056,1.28,.05),GOLD,0,-.63,0);face(p,.21,0,-1.3,0,GOLD);jewel(p,0,-1.3,.07,.145,SUN);
  }
  for(let i=-5;i<=5;i++){
    const t=node(g,0,0,0,0,i*.118);add(t,box(.118,.077,.284),IVORY,0,.563,.975);
    if(![-5,-2,1,5].includes(i))add(t,box(.068,.09,.17),ink,.056,.614,.901);
  }
  add(h,torus(.209,.064,16,6),GOLD,0,1.29,0);spark(h,0,1.29,0,.102,SUN);
}],
pirate:['Kraken Cutlass',g=>{
  const wood=paint('88382A'), coral=paint('F13460');
  disk(g,1.52,.11,.22,sea,24,1.4);hoop(g,1.43,.205,.04,mint);
  const b=node(g,0,.51);
  add(b,box(1.92,.65,1.19),wood);
  for(const y of [-.25,.28]) add(b,box(2,.105,1.25),GOLD,0,y,0);
  const l=node(b,0,.29,-.56,-1.31);K.lid(l,1.88,.56,wood,GOLD,[-.71,.71]);
  add(l,box(1.78,.072,.98),ink,0,-.025,.56);
  add(b,ball(1,12),GOLD,0,.31,0,0,0,0,.96,.26,.57);
  for(let i=0;i<15;i++) add(b,cyl(.127,.127,.065,8),GOLD,.79*sin(i*2.4),.45+i%3*.048,.43*cos(i*2.4),i*.21,0,.3);
  for(const x of [-.71,.71])add(b,box(.137,.62,1.29),GOLD,x,0,0);
  face(b,.227,0,.055,.672,GOLD);face(b,.078,0,.086,.735,ink);add(b,box(.068,.128,.04),ink,0,0,.77);
  const h=node(g,-.39,2.97,0,0,0,.27);
  grip(h,ink);add(h,rock(.24),GOLD,0,1.15,0);
  add(h,plate([[-.31,0],[-.28,-1],[-.14,-1.62],[.19,-2.14],[.65,-2.49],[.63,-2.02],[.8,-1.55],[.44,-1.69],[.33,-.86],[.33,0]],.19,.045),SILVER);
  add(h,plate([[.12,0],[.12,-1],[.29,-1.87],[.56,-2.22],[.49,-1.88],[.63,-1.71],[.39,-1.78],[.24,-.94],[.24,0]],.32,0),sea);
  add(h,tube([[0,1.12,0],[.52,.95,0],[.77,.39,0],[.66,.04,0],[-.45,-.09,0],[-.68,.12,0]],.105,14,7),GOLD);
  K.skull(h,.82,0,0,.19,IVORY,ink);pair(s=>spark(h,.155*s,.08,.61,.062,mint));
  add(h,ball(.46,10),coral,0,.37,.2,0,0,-.14,1,.36,.97);
  add(h,star(.127,.064,4),GOLD,0,.363,.644);
  add(h,plate([[0,.4],[-.68,.64],[-1.05,.56],[-.81,.41],[-1.08,.25],[-.61,.27]],.085),coral);
  const seal=node(l,0,-.078,.56,PI/2);
  face(seal,.291,0,0,0,GOLD);add(seal,star(.234,.067,4),coral,0,0,.072);
  mirror(g,(f,s)=>{
    const p=move(f,'swing','z',.065,.42,1.02,.21,.22,s);
    const path=[[0,0,0],[.34,.31,.12],[.46,1.02,0],[.21,1.41,-.15],[.01,1.22,-.11],[.13,1.11,0]];
    add(p,horn(path,u=>.25*(1-u)**.78,18,8),coral);
    for(const [x,y,z,r] of [[.31,.31,.34,.105],[.43,.6,.31,.09],[.46,.88,.22,.08],[.43,1.13,.11,.064],[.32,1.32,.018,.05]])add(p,ball(r,7),IVORY,x,y,z-.03,0,0,0,1,1,.66);
    jewel(b,s*.52,.46,.42,.18,s>0?mint:coral);
    for(let i=0;i<4;i++)add(f,cyl(.14,.14,.05,9),GOLD,.38+.19*i,.246+.05*(i%2),.99-i*.085,0,0,.12);
  });
}],
castle:['Roseheart Oath',g=>{
  const blush=paint('FF97BE'),violet=paint('533880');
  disk(g,1.44,.105,.21,violet,10,1.34);disk(g,1.42,.23,.08,GOLD,10);disk(g,1.32,.36,.2,IVORY,10,1.4);
  const h=node(g,0,3.02);
  grip(h,RED);blade(h,[[.42,0],[.5,-.63],[.36,-.91],[.285,-2.33],[0,-2.8]],IVORY,violet,.79);
  for(let i=0;i<4;i++){
    const w=.27-i*.036,y=-.62-i*.46;
    add(h,plate([[0,y+.22],[w,y],[0,y-.22],[-w,y]],.33,0),i%2?blush:RED);pair(s=>spark(h,0,y,s*.18,.093,PINK));
  }
  mirror(h,f=>{
    fins(f,GOLD,.12,-.23,1.17,.32,.17);
    for(let i=0;i<3;i++) fins(f,i%2?blush:IVORY,.29,-.16-i*.087,1.03-i*.11,.24,.27-i*.28,.1+i*.041);
    add(f,star(.16,.09,4),GOLD,.69,.058,.304);
  });
  for(const [r,y] of [[.47,0],[.224,1.23]]){
    add(h,K.heart(r,.3),GOLD,0,y,0);
    add(h,K.heart(r*.77,.43),RED,0,y,0);
    add(h,K.heart(r*.44,.53),PINK,0,y,0);
  }
  around(6,(a,i)=>{
    const f=node(g,.97*sin(a),.42,.97*cos(a),0,a,0,i%3===0?.68:1);
    disk(f,.276,.43,.91,IVORY,8,.323);
    for(const y of [.11,.77,.91])disk(f,.345,y,.077,GOLD,8);
    disk(f,.36,.85,.112,violet,8);
    add(f,cone(.382,.82,8),RED,0,1.34,0);spark(f,0,1.76,0,.091,GOLD);
    around(4,b=>{
      const t=node(f,0,0,0,0,b);add(t,plate([[-.092,.26],[-.092,.56],[0,.68],[.092,.56],[.092,.26]],.06,0),violet,0,0,.287);
      spark(t,0,.461,.33,.071,PINK);
    });
  });
  around(9,(a,i)=>{
    const f=node(g,1.14*sin(a),.49,1.14*cos(a),-.5,a);
    around(5,b=>add(f,rock(.126,0),i%2?blush:RED,.107*cos(b),.107*sin(b),.08,0,0,b,1,1.27,.92));
    jewel(f,0,0,.178,.092,GOLD);
  });
  glints(g,PINK,[[-1.21,2.4,.1],[1.46,2.77,0],[.69,2.15,.4],[-.84,3.73,0]]);
}],
pharaoh:['Blade of Sunrise',g=>{
  const sand=paint('FFCF76');
  const b=node(g,0,0,0,0,PI/4);
  for(let i=0;i<4;i++){
    const r=1.49-i*.212;
    disk(b,r,.095+i*.19,.19,i===1?LAPIS:sand,4,r+.19);
    disk(b,r+.031,.174+i*.19,.045,GOLD,4);
  }
  around(4,a=>{
    const t=node(b,0,0,0,0,a+PI/4);
    for(let i=-3;i<=3;i++)spark(t,i*.241,.282,.983,.062,CYAN);
    add(t,box(.41,.08,.398),LAPIS,0,.78,.417);
  });
  const h=node(g,0,1.96,0,0,0,PI);grip(h,LAPIS);
  disk(h,.29,1.127,.23,GOLD,10,.18);
  const f=node(g,0,1.94);disk(g,.31,.795,.083,LAPIS,8);
  const curve=[[-.21,0],[-.24,.38],[-.76,.87],[-.96,1.4],[-.9,1.86],[-.56,2.27],[.04,2.52],[.85,2.56],[.32,2.29],[-.068,1.87],[-.18,1.43],[-.036,.98],[.25,.55],[.23,0]];
  add(f,plate(curve,.21,.043),GOLD);
  const line=[[0,0],[0,.43],[-.47,.96],[-.59,1.45],[-.45,1.91],[-.13,2.21],[.36,2.43]];
  pair(s=>{
    add(f,tube(line.map(([x,y])=>[x,y,.15*s]),.09,14,6),LAPIS);
    add(f,tube(line.map(([x,y])=>[x,y,.225*s]),.032,14,5),CYAN);
  });
  around(4,a=>{
    const t=node(g,.775*sin(a+PI/4),.383,.775*cos(a+PI/4));
    disk(t,.176,.182,.41,LAPIS,4,.22);add(t,cone(.195,.294,4),GOLD,0,.523,0);
  });
  mirror(f,t=>{
    fins(t,GOLD,.15,-.1,1.34,.305,.067);
    for(let i=0;i<7;i++){
      const x=.34+.156*i;
      add(t,plate([[0,0],[.14,.045],[.043,-.32],[ -.166,-.54+i*.023]],.196,.009),i%2?TURQ:LAPIS,x,x*.267-.04,0);
    }
    add(t,tube([[.15,.088,0],[.91,.32,0],[1.51,.575,0]],.066,6,6),GOLD);
    pair(s=>add(t,rock(.26),TURQ,.166,-.02,s*.17,0,0,.28,.71,1.33,.68));
  });
  face(f,.392,0,0,0,GOLD,.29);pair(s=>spark(f,0,.02,s*.339,.141,CYAN));
  add(f,rock(.156),LAPIS,0,.308,.18);
  const sun=move(f,'spin','z',.054,0,.76,1.384,0);
  add(sun,star(.632,.087,12,.72),GOLD);
  add(sun,ball(.403,12),SUN,0,0,0,0,0,0,1,1,.67);
  around(8,a=>spark(sun,.726*sin(a),.726*cos(a),0,.049,CYAN));
}],
ice:['Snowbell Saber',g=>{
  const indigo=paint('293D97');
  disk(g,1.42,.099,.198,indigo,16,1.29);hoop(g,1.412,.19,.048,CYAN);
  disk(g,1.28,.284,.216,DEEP,16,1.41);disk(g,1.237,.395,.036,indigo,16);
  hoop(g,.791,.427,.021,ICE);hoop(g,.567,.427,.029,CYAN);
  around(10,(a,i)=>{
    const t=node(g,1.14*sin(a),.39,1.14*cos(a),0,a);
    const l=.37+.944*sin(a)**2;
    add(t,crystal(.233,l),i%2?ICE:DEEP,0,0,0,.26);add(t,crystal(.145,l*.63),CYAN,.196,0,0,.52,0,-.16);
    add(t,rock(.21),SNOW,0,.068,.172,0,0,0,1.36,.69,1.24);
  });
  const h=node(move(g,'bob','y',.085,.51,0,1.98,0),0,0,0,0,0,PI);
  grip(h,indigo,SNOW);
  add(h,octa(.252),ICE,0,1.157,0,0,0,0,1,1.29,1);
  blade(h,[[.242,0],[.436,-.71],[.29,-.61],[.421,-1.31],[.266,-1.21],[.333,-1.94],[0,-2.78]],ICE,indigo,.61);
  add(h,plate([[0,-.16],[.085,-.83],[0,-2.29],[-.085,-.83]],.334,0),CYAN);
  mirror(h,t=>{
    add(t,horn([[.14,0,0],[.76,.08,0],[1.19,-.23,0],[1.41,-.87,0]],u=>.197*(1-u),10,6),SNOW);
    for(let i=0;i<3;i++)add(t,crystal(.136,.56-i*.075),i%2?ICE:DEEP,.57+.25*i,.077-i*.076,0,0,0,-.14);
    add(t,crystal(.14,.795),DEEP,.35,0,0,0,0,-2.67);
  });
  face(h,.413,0,0,0,indigo,.425);jewel(h,0,0,-.245,.317,DEEP).rotation.x=-PI/2;
  const flake=move(h,'spin','z',.071,0,0,0,.274);
  around(6,a=>{
    const f=node(flake,0,0,0,0,0,a);
    add(f,box(.078,.58,.071),SNOW,0,.286,0);
    pair(s=>add(f,box(.062,.229,.068),SNOW,.071*s,.395,0,0,0,-s*.79));
    spark(f,0,.602,0,.067,CYAN);
  });
  jewel(h,0,0,.333,.205,DEEP);spark(h,0,0,.465,.092,CYAN);
  for(const [x,y,r] of [[-.62,3.1,.119],[.85,2.91,.08],[.64,3.64,.105],[-.56,3.92,.06]])spark(h,-x,1.98-y,0,r,CYAN);
}],
dino:['Raptor Hatch',g=>{
  const bark=paint('713530'),fern=paint('12BE65');
  disk(g,1.29,.117,.235,bark,12,1.12);hoop(g,1.22,.23,.084,jade);
  around(14,(a,i)=>{
    const t=node(g,.72*sin(a),.18,.72*cos(a),0,a);
    add(t,crystal(.235,.69+.54*sin(a)**2),i%3?fern:lime,0,0,0,.67,0,i%2?.31:-.23,1,1,.47);
    add(t,rock(.188,0),bark,0,.095,.376,0,0,0,1.66,.82,.97);
  });
  const e=node(g,-.375,.76,.218);
  add(e,flat(lathe([[0,-.55],[.55,-.54],[.781,-.24],[.83,.094],[.81,.22],[0,.22]],14)),IVORY);
  around(12,(a,i)=>{
    const f=node(e,.75*sin(a),.13,.75*cos(a),0,a);
    add(f,plate([[-.218,0],[0,.27+i%3*.093],[.218,0]],.119,0),IVORY,0,0,0,.116);
    add(f,rock(.096,0),bark,0,-.181,.059,0,0,a,1,.74,.51);
  });
  const baby=move(e,'swing','z',.085,.47,0,.41,.19);
  add(baby,ball(.64,14),fern,0,.15,.17,0,0,0,1,.891,.83);
  add(baby,ball(.489,12),lime,0,.022,.584,0,0,0,1,.54,.688);
  mirror(baby,t=>{
    add(t,ball(.198,10),ink,.29,.308,.587,0,0,0,.91,1.206,.52);
    add(t,ball(.068,7),IVORY,.255,.393,.68);
    add(t,ball(.048,6),jade,.144,.127,.891);
    add(t,rock(.175),fern,.553,-.098,.455,0,0,0,.88,.75,1.23);
    for(let i=-1;i<=1;i++)add(t,cone(.047,.138,6),IVORY,.55+.076*i,-.155,.61,2.38);
  });
  add(baby,cone(.118,.27,6),SUN,0,.74,.147);
  const h=node(g,.586,3.22,-.361,0,0,-.044);
  add(g,rock(.478),jade,.61,.49,-.298,0,0,.25,1.04,.928,1);
  for(let i=0;i<3;i++)add(g,crystal(.132,.47+i*.169),i===1?SUN:lime,.766+i*.091,.336,.081,.29,0,-.29-i*.084);;
  grip(h,bark,IVORY);
  pair(s=>add(h,rock(.166),IVORY,.11*s,1.153,0));
  blade(h,[[.36,0],[.351,-1.6],[0,-2.62]],jade,fern,.61);
  mirror(h,t=>{
    for(let i=0;i<4;i++)add(t,plate([[.25,-.12],[.563,.138],[.316,.208]],.146),IVORY,0,-.513-i*.327,0);
    add(t,horn([[.17,0,0],[.76,-.061,0],[1.071,.15,0],[1.18,.537,0]],u=>.216*(1-u)**.71,10,7),IVORY);
    for(let i=0;i<3;i++)add(t,crystal(.146,.819-i*.085),[fern,lime,jade][i],.43+i*.156,0,-.06,0,0,-2.68+i*.176);
  });
  face(h,.389,0,0,0,bark,.482);
  pair(s=>{
    jewel(h,0,0,s*.263,.342,SUN).rotation.x=s*PI/2;spark(h,0,0,s*.456,.179,ink);
    for(let i=0;i<4;i++)spark(h,0,-.59-i*.327,.167*s,.113,lime);
  });
}],
lava:['Cinder Cyclops',g=>{
  const coal=paint('382037'),red=paint('C52331');
  disk(g,1.32,.162,.262,LAVA,11,1.18);disk(g,.86,.503,.487,coal,11,1.26);
  disk(g,.754,.761,.071,SUN,11);hoop(g,.807,.77,.097,LAVA);
  around(11,(a,i)=>{
    const f=node(g,1.087*sin(a),.28,1.087*cos(a),0,a);
    add(f,flat(cyl(.327,.407,.551,6)),coal,0,0,0,0,PI/6,0,1.14,1,1.071);
    add(f,rock(.282,0),coal,.124,.227,.031,0,.2,.13,1.078,.786,1.05);
    add(f,crystal(.266,.44+sin(a)**2*(i%2?.99:.62),5),red,0,0,0,.327);
    add(f,crystal(.154,.32+sin(a)**2*.57,5),LAVA,0,0,.144,.5);
    add(f,plate([[-.064,-.191],[.129,.038],[.026,.05],[.105,.203],[-.132,-.049],[-.047,-.041]],.049,0),LAVA,0,0,.354,-.122);
  });
  const h=node(g,0,3.039);
  grip(h,coal,red);
  add(h,flat(horn([[0,1,0],[-.086,1.29,0],[.079,1.53,0],[.037,1.762,0]],u=>.237*sin(PI*(.24+.76*u)),10,7)),LAVA);
  pair(s=>add(h,octa(.156),SUN,-.066,1.276,.216*s,0,0,-.21,1,1.51,.67));
  blade(h,[[.365,0],[.618,-.453],[.44,-.501],[.581,-1.041],[.371,-.96],[.46,-1.589],[.308,-1.487],[.266,-2.326],[0,-2.68]],red,coal,.82,.218);
  const fissure=[[0,-.282],[-.224,-.817],[.014,-.721],[-.107,-1.32],[.088,-1.224],[-.087,-2.276],[.239,-1.049],[.069,-1.121],[.241,-.539],[.05,-.633]];
  add(h,plate(fissure,.386,0),LAVA);add(h,plate(fissure,.439,0),SUN,0,0,0,0,0,0,.44,1,1);
  mirror(h,t=>{
    const p=[[.36,0,0],[.884,.009,0],[1.246,.391,0],[1.108,1.043,0]];
    add(t,flat(horn(p,u=>.268*(1-u)**.72,10,7)),coal);
    add(t,horn([[.44,-.032,.229],[.884,.042,.172],[1.258,.393,.121],[1.144,.964,.026]],u=>.063*(1-u),9,5),LAVA);
    for(let i=0;i<3;i++)add(t,crystal(.163,.57-i*.077),i===0?coal:red,.478+i*.213,0,-.045,0,0,-2.3+i*.24);
  });
  add(h,rock(.614),coal,0,0,0,0,0,0,1,.762,.585);
  pair(s=>{
    const t=node(h,0,0,0,0,s<0?PI:0);
    add(t,octa(.484),LAVA,0,0,.321,0,0,0,1,.634,.34);
    add(t,ball(.27,10),SUN,0,0,.403,0,0,0,1,.796,.47);
    spark(t,0,0,.531,.137,ink);
  });
  glints(g,SUN,[[.91,1.61,.14],[1.35,2.04,0],[-1.24,1.78,0],[-.775,2.105,.3,.056]]);
  glints(h,LAVA,[[-1.44,.81,0],[.637,.616,0],[1.453,.202,0]]);
}],
space:['Nova Eclipse',g=>{
  const violet=paint('5928C8');
  disk(g,1.19,.096,.191,ink,24,.919);hoop(g,1.143,.189,.046,PINK);
  add(g,flat(lathe([[1.189,.214],[.967,.451],[.68,.569],[0,.584]],20)),violet);
  hoop(g,.793,.526,.025,AMETHYST);
  around(8,(a,i)=>add(g,crystal(.106,.21+i%3*.085),i%2?AMETHYST:PINK,.54*sin(a),.54,.54*cos(a),.57*cos(a),0,-.57*sin(a)));
  around(12,(a,i)=>spark(g,1.079*sin(a),.376,1.079*cos(a),i%2?.048:.089,CYAN));
  const orbit=node(g,0,.731,0,.16,0,-.176);
  const o=move(orbit,'spin','y',.086,0);
  hoop(o,1.55,0,.039,CYAN);
  add(o,ball(.271,11),PINK,1.55,0,0);add(o,torus(.362,.049,17,5),GOLD,1.55,0,0,1.24,0,.35);
  add(o,rock(.166),AMETHYST,-1.55,0,0);
  const h=node(g,0,1.784,0,0,0,PI);grip(h,violet,CYAN);
  add(h,star(.268,.173),GOLD,0,1.135,0);
  blade(h,[[.314,0],[.319,-.76],[.476,-1.182],[.336,-1.694],[0,-2.833]],PINK,ink,.797);
  add(h,plate([[0,-.33],[.107,-1.319],[0,-2.48],[-.107,-1.319]],.324,0),CYAN);
  add(h,star(.263,.373,4,.34),GOLD,0,-1.324,0);
  mirror(h,t=>{
    add(t,plate([[.136,.039],[.96,.285],[1.62,-.66],[.826,-.31],[.308,-.664]],.16),violet);
    pair(s=>fins(t,CYAN,.481,-.188,1.056,.173,-.683,.116*s));
    add(t,star(.232,.208,4),GOLD,1.281,-.289,.155);
    add(t,star(.097,.192,4),LIGHT,.956,-.041,.11);
  });
  add(h,ball(.496,14),ink);
  pair(s=>{
    add(h,star(.237,.058,4,.3),LIGHT,0,0,.491*s);
    add(h,star(.107,.045,4),PINK,.241,.183,.411*s);
  });
  add(h,torus(.498,.058,26,6),PINK);
  const r=node(h,0,0,0,1.238,0,.2);
  hoop(r,.694,0,.052,GOLD);hoop(r,.81,0,.024,LIGHT);
  const galaxy=move(h,'spin','y',-.084,0);
  around(9,(a,i)=>add(galaxy,i%3?octa(.075):star(.16,.06,4),i%3?PINK:LIGHT,.874*sin(a),-1.54-.548*sin(2*a),.874*cos(a),0,a));
}]
};
