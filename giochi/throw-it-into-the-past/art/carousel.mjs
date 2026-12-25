import * as K from './kit.mjs';
const {PI,TAU,sin,cos,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,flat,paint,glow,GOLD,IVORY,NIGHT,TURQ,CYAN,SUN,SNOW,ICE,LAPIS,LAVA}=K;
const ink=paint('201731'), red=paint('CD153E'), wine=paint('621435'), sea=paint('084765'), mint=glow('77FFDC'), pink=paint('FF71AE'), plum=paint('6323AF');
const crag=(r,h)=>K.crystal(r,h,5);
const plate=(p,t,b=0)=>extrude(shape(p),t,b);
const oval=(g,c,x,y,z,w,h,d,n=8)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,d);
const band=(g,c,y,r,h,b=r,n=24)=>add(g,cyl(r,b,h,n),c,0,y,0);
const rim=(g,c,y,r,t=.045,n=24)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const radial=(g,n,r,y,fn,start=0)=>around(n,(a,i)=>fn(node(g,sin(a)*r,y,cos(a)*r,0,a),i,a),start);
const spark=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,1,1.65,.7);
const star=(r,n=5)=>extrude(K.starShape(n,r,.46*r),.085,0);
function crescent(r){
  const p=[];for(let i=0;i<=12;i++){const a=.82+i*(TAU-1.64)/12;p.push([r*cos(a),r*sin(a)]);}
  for(let i=1;i<9;i++){const a=-PI/2-i*PI/9;p.push([r*(.68+.93*cos(a)),r*.73*sin(a)]);}
  return plate(p,r*.48);
}
function tent(g,p,n,a,b){
  around(n,(u,i)=>add(g,lathe(p,3,u,TAU/n),i%2?a:b));
}
function deck(g,c,t,j,r=1.6,n=16){
  add(g,lathe([[0,0],[r-.13,0],[r,.12],[r-.08,.3],[r,.37],[0,.37]],n*2),c);
  band(g,t,.095,r+.01,.055,r-.035,n*2);band(g,t,.345,r+.02,.065,r-.02,n*2);
  radial(g,n,r-.03,.215,h=>spark(h,j,0,0,0,.068));
}
function ride(g,c,pole,fn,r=1.23,y=1.39,top=2.43,rate=.078){
  const h=move(g,'spin','y',rate,0);
  band(h,c,(top+.36)/2,.165,top-.34,.23,12);
  for(const k of [.47,top-.11])band(h,pole,k,.29,.16,.31,12);
  radial(h,4,r,y,(q,i)=>{
    add(q,cyl(.034,.034,top-.32,6),pole,0,(top+.36)/2-y,0);
    fn(node(q,0,i%2?.025:-.04,0,0,i%2?-.53:.51),i);
  },-.34);
  return h;
}
function eyes(g,c,d,x,y,z,r){
  for(const s of [-1,1]){
    oval(g,c,s*x,y,z,r,1.23*r,r*.59,6);
    add(g,octa(.38*r),d,s*x+.02,y+.04,z+.56*r);
  }
}
function pony(g,c,m,t,d,wings){
  add(g,plate([[-.45,.08],[-.38,.2],[.1,.18],[.19,.46],[.14,.64],[.31,.53],[.45,.5],[.64,.28],[.59,.18],[.36,.23],[.32,-.06],[.19,-.16],[-.27,-.15],[-.43,-.05]],.24,.035),c);
  add(g,plate([[-.39,.09],[-.55,.01],[-.61,-.18],[-.86,-.26],[-.74,-.07],[-.72,.1],[-.57,.21],[-.4,.18]],.14,.018),m);
  add(g,plate([[.29,.49],[.11,.55],[-.04,.43],[-.14,.14],[.14,.17]],.32,.015),m);
  for(const s of [-1,1]){
    add(g,plate([[-.32,0],[-.21,-.07],[-.42,-.39],[-.55,-.41],[-.4,-.21]],.09,.012),c,.045*s,0,s*.087);
    add(g,plate([[.16,-.06],[.24,.03],[.5,-.09],[.46,-.34],[.36,-.34],[.36,-.17]],.09,.01),c,.055*s,.04*s,s*.09,0,0,.18*s);
    oval(g,d,.37,.395,s*.16,.044,.05,.023,5);
    add(g,box(.047,.19,.035),t,.51,.29,.161*s,0,0,-.58);
    add(g,plate([[-.23,.2],[.08,.2],[.04,.015],[-.09,-.06],[-.21,.02]],.05),m,0,0,.164*s);
    spark(g,t,-.085,.08,.2*s,.052);
    if(wings)add(g,plate([[0,0],[-.15,.27],[-.61,.5],[-.5,.28],[-.59,.27],[-.44,.12],[-.5,.1],[-.33,-.01]],.06,.012),t,0,.09,.24*s,0,.36*s);
  }
  if(wings)add(g,cone(.067,.35,6),t,.49,.63,0,0,0,-.58);
}
export const carousel={
base:['Moon Carousel',g=>{
  band(g,NIGHT,.16,1.52,.32,1.37);band(g,GOLD,.312,1.55,.09);band(g,NIGHT,.37,1.48,.04);
  radial(g,12,1.47,.155,h=>spark(h,SUN,0,0,0,.071));
  const h=ride(g,TURQ,GOLD,(q,i)=>{
    add(q,i%2?star(.52):crescent(.5),i%2?IVORY:SUN,i%2?0:.198,0,0,0,0,i%2?0:.27);
    if(!(i%2))add(q,star(.19),IVORY,.38,.13,0);
  },1.15,1.24,2.12);
  tent(h,[[0,2.08],[1.61,2.08],[1.65,2.24],[.48,2.69],[0,3]],12,IVORY,TURQ);
  band(h,GOLD,2.1,1.67,.078,1.65);
  radial(h,12,1.61,2.18,q=>spark(q,pink,0,0,0,.125));
  rim(h,IVORY,2.266,1.591,.032);add(h,crescent(.41),GOLD,0,3.21,0,0,0,.48);add(h,star(.19),SUN,.17,3.32,0);
}],
grandpa:['Tick Tock Trot',g=>{
  deck(g,wine,GOLD,SUN);band(g,red,.39,1.5,.05);rim(g,GOLD,.414,1.392,.023);
  radial(g,12,1.044,.415,q=>add(q,star(.109,4),wine,0,0,0,-PI/2));
  const h=ride(g,wine,GOLD,q=>pony(q,IVORY,red,GOLD,ink,false),1.28,1.26);
  tent(h,[[0,2.39],[1.74,2.39],[1.74,2.55],[.86,2.86],[.48,3.2],[0,3.2]],16,red,IVORY);
  radial(h,16,1.68,2.43,q=>{
    add(q,plate([[-.33,.09],[.33,.09],[.24,-.1],[0,-.21],[-.24,-.1]],.12,.014),wine);
    add(q,star(.102),SUN,0,-.035,.09);
  },PI/16);
  rim(h,GOLD,2.54,1.75,.055,32);band(h,GOLD,3.17,.49,.09);
  const f=node(g,0,3.64,0,0,.37);
  add(f,cyl(.5,.5,.32,24),GOLD,0,0,0,PI/2);
  radial(f,2,0,0,q=>{
    add(q,cyl(.414,.414,.05,24),IVORY,0,0,.173,PI/2);
    around(12,a=>add(q,box(.032,.076,.03),wine,.34*sin(a),.34*cos(a),.21,0,0,-a));
    for(const a of [-.96,.65])add(q,box(.05,.29,.034),ink,.12*sin(a),.12*cos(a),.23,0,0,-a);
    spark(q,red,0,0,.261,.066);
    oval(q,GOLD,.39,.38,0,.217,.14,.17).rotation.z=-.65;
  });
  band(g,GOLD,4.18,.085,.19);oval(g,red,0,4.3,0,.13,.13,.13);
}],
pirate:['Reef Carousel',g=>{
  deck(g,sea,GOLD,mint,1.68,12);band(g,sea,.38,1.56,.056);
  radial(g,12,1.48,.39,(q,i)=>{
    add(q,horn([[-.44,0,0],[0,.05,.11],[.29,.21,.1],[.19,.26,.1]],u=>.15*(1-u),6,5),i%2?TURQ:mint);
  });
  const h=ride(g,sea,GOLD,q=>{
    add(q,plate([[-.69,.03],[-.36,-.09],[.32,-.09],[.71,.09],[.5,-.27],[.28,-.36],[-.4,-.36]],.36,.025),red);
    add(q,plate([[-.7,.09],[-.32,-.035],[.32,-.035],[.72,.15],[.68,.025],[.3,-.14],[-.38,-.14],[-.69,0]],.43),GOLD);
    for(const x of [-.26,0,.26])add(q,cyl(.062,.062,.435,8),mint,x,-.23,0,PI/2);
    add(q,plate([[-.065,.62],[-.08,.05],[-.57,.05],[-.37,.21]],.065,.014),IVORY);
    add(q,plate([[.07,.56],[.53,.05],[.07,.05]],.075,.014),IVORY);
    add(q,plate([[0,.65],[.36,.56],[0,.47]],.055),red);
  },1.33,1.219,2.39);
  band(h,sea,2.44,1.45,.16,1.59);rim(h,GOLD,2.39,1.57);
  radial(h,8,0,2.43,q=>{
    add(q,horn([[0,.35,.22],[0,.26,.87],[0,.14,1.48],[0,-.13,1.78],[0,.03,1.96],[0,.18,1.88]],u=>.26*(1-u)**.65,12,7),red);
    for(let i=0;i<3;i++)add(q,octa(.073),IVORY,.139-i*.021,.18-i*.12,1.44+.135*i);
  });
  const f=node(g,0,3.2,0,0,.39);
  oval(f,red,0,0,0,.85,.74,.81,16);
  eyes(f,ink,IVORY,.32,-.02,.726,.16);
  add(f,torus(.112,.049,12,5),GOLD,0,-.158,.8);
  band(f,GOLD,.39,.94,.11,.86);band(f,ink,.49,1.06,.16,1.13);
  radial(f,2,0,0,q=>{
    const p=[[-1.14,.76],[-.72,.69],[-.32,1.02],[0,1.09],[.32,1.02],[.72,.69],[1.14,.76],[.89,.38],[-.89,.38]];
    add(q,plate(p,.14,.025),ink,0,0,.47);
    add(q,tube(p.slice(0,7).map(([x,y])=>[x,y,.56]),.04,14,5),GOLD);
    K.skull(q,.46,0,.761,.63,IVORY,ink);
  });
  band(f,ink,.659,.67,.46,.82);
  for(const s of [-1,1])for(let k=0;k<3;k++)oval(f,IVORY,s*(.58-.115*k),.146-.091*k,-.54-.079*k,.064,.065,.064,5);
}],
castle:['Rosewing Palace',g=>{
  deck(g,plum,GOLD,pink,1.69,10);band(g,plum,.38,1.62,.058);rim(g,pink,.41,1.51,.026);
  radial(g,10,.857,.4,q=>add(q,octa(.19),pink,0,0,0,0,0,0,.36,.185,1.62));
  radial(g,10,1.65,.2,q=>add(q,star(.12,4),IVORY,0,0,.025));
  const h=ride(g,plum,GOLD,q=>pony(q,IVORY,pink,GOLD,NIGHT,true),1.32,1.26,2.47);
  band(h,NIGHT,2.5,1.67,.21,1.64,16);
  rim(h,GOLD,2.43,1.65);
  tent(h,[[0,2.57],[1.68,2.57],[.68,2.94],[.38,3.57],[0,3.7]],16,plum,pink);
  radial(h,8,1.57,2.45,(q,i)=>{
    add(q,plate([[-.34,.15],[.34,.15],[.21,-.05],[0,-.24],[-.21,-.05]],.1,.018),GOLD,0,0,.13);
    add(q,plate([[-.25,.12],[.25,.12],[0,-.16]],.06),plum,0,0,.21);
    spark(q,K.PINK,0,.02,.26,.084);
    if(i%2)return;
    band(q,IVORY,.28,.21,.55,.25,8);
    add(q,plate([[-.076,.13],[.076,.13],[.076,.36],[0,.45],[-.076,.36]],.07),NIGHT,0,0,.212);
    spark(q,K.PINK,0,.28,.26,.044);
    band(q,GOLD,.55,.31,.07,.28,8);add(q,cone(.31,.69,8),plum,0,.91,0);
    spark(q,GOLD,0,1.25,0,.085);
  });
  rim(h,GOLD,3.43,.46);
  band(h,GOLD,3.62,.54,.22,.39,10);
  radial(h,5,.48,3.69,q=>{
    add(q,plate([[-.3,0],[0,.46],[.3,0]],.09,.01),GOLD,0,0,0,.29);
    spark(q,pink,0,.13,.102,.08);spark(q,K.PINK,0,.45,.133,.067);
  });
  add(move(g,'bob','y',.075,.65,0,4.21,0),K.heart(.32,.22),K.PINK,0,0,0,0,.38);
}],
pharaoh:['Sun Cat Parade',g=>{
  band(g,LAPIS,.18,1.68,.36,1.96,8);
  band(g,GOLD,.056,1.94,.11,2,8);band(g,GOLD,.35,1.77,.09,1.78,8);band(g,LAPIS,.404,1.69,.05,1.69,8);
  radial(g,8,1.69,.205,q=>{
    for(let i=-2;i<=2;i++)add(q,box(.135,.175,.072),i?TURQ:SUN,i*.247,0,0,0,0,.3);
  },PI/8);
  const h=ride(g,LAPIS,GOLD,q=>{
    const f=q;
    oval(f,GOLD,0,-.18,0,.37,.4,.31);
    for(const s of [-1,1]){
      oval(f,IVORY,s*.17,-.49,.18,.147,.11,.2);
      add(f,cone(.193,.43,5),GOLD,s*.29,.53,0,0,0,-s*.25);
      add(f,plate([[-.09,0],[.09,0],[0,.23]],.035),LAPIS,s*.28,.436,.137,0,0,-s*.25);
    }
    add(f,horn([[.25,-.4,-.1],[.55,-.26,-.14],[.6,.09,-.16],[.48,.11,-.12]],u=>.089-.045*u,7,6),GOLD);
    band(f,LAPIS,-.08,.33,.17,.41,10);spark(f,mint,0,-.107,.39,.09);
    oval(f,GOLD,0,.248,0,.446,.367,.363,10);
    eyes(f,ink,IVORY,.175,.245,.326,.087);add(f,octa(.052),ink,0,.14,.367);
    spark(f,LAPIS,0,.47,.29,.087);
  },1.3,1.236,2.38);
  band(h,GOLD,2.453,1.89,.21,1.81,8);
  radial(h,8,1.72,2.456,q=>{
    for(let i=-3;i<=3;i++)add(q,box(.137,.158,.08),i%2?LAPIS:TURQ,.19*i,0,0);
    add(q,K.cut(.165),mint,0,0,.068,PI/2);
  },PI/8);
  tent(h,[[0,2.55],[1.89,2.55],[.45,3.38],[0,3.59]],8,LAPIS,LAPIS);
  radial(h,8,0,0,q=>add(q,box(.085,.075,1.6),GOLD,0,2.967,1.195,.523));
  band(h,GOLD,3.43,.37,.297,.715,8);
  radial(h,8,1.311,2.912,q=>{
    const p=node(q,0,0,0,-1.044);
    add(p,plate([[0,.315],[.194,0],[0,-.293],[-.194,0]],.052),GOLD);
    add(p,octa(.121),TURQ,0,0,.043,0,0,0,1,1.64,.53);
  },PI/8);
  const f=node(g,0,3.866,0,0,.4);
  add(f,torus(.435,.063,24,6),GOLD);oval(f,SUN,0,0,0,.391,.391,.21,14);
  for(const s of [-1,1]){
    const w=node(f);w.scale.x=s;
    for(let i=0;i<3;i++){
      const p=[[.3,-.28],[.36,.02],[1.08,.21],[1.61,.52],[1.3,.08],[.91,-.12]];
      add(w,plate(p,.13,.012),[LAPIS,TURQ,GOLD][i],0,.13*i-.15,0,0,0,.14*i-.16,.81+.115*i);
    }
  }
}],
ice:['Penguin Peaks',g=>{
  const blue=paint('2664C4');
  deck(g,blue,ICE,CYAN,1.63,12);
  band(g,SNOW,.39,1.68,.1,1.73,12);
  radial(g,12,1.64,.192,q=>add(q,crag(.16,.36),ICE,0,-.15,0,.29));
  const h=ride(g,blue,ICE,q=>{
    const f=q;
    oval(f,NIGHT,0,-.09,0,.352,.438,.31,10);
    oval(f,SNOW,0,-.126,.157,.297,.36,.19);
    for(const s of [-1,1]){
      oval(f,NIGHT,s*.406,-.055,0,.113,.294,.11,6).rotation.z=s*.68;
      oval(f,GOLD,s*.165,-.49,.09,.15,.084,.21,6);
    }
    band(f,red,.11,.38,.124,.365,12);
    add(f,box(.14,.3,.077),red,.24,-.016,.31,0,0,.37);
    oval(f,NIGHT,0,.335,0,.354,.325,.308,10);
    for(const s of [-1,1])oval(f,SNOW,s*.11,.332,.208,.174,.18,.111,7);
    eyes(f,NIGHT,SNOW,.137,.35,.307,.054);
    add(f,octa(.105),GOLD,0,.274,.347,0,0,0,1,.69,1.12);
    band(f,red,.594,.229,.116,.277,10);oval(f,SNOW,0,.71,0,.106,.106,.106,6);
  },1.34,1.298,2.52);
  add(h,flat(lathe([[0,2.5],[1.74,2.5],[1.55,2.8],[.93,3.06],[0,3.2]],16)),blue);
  radial(h,16,1.61,2.63,(q,i)=>{
    add(q,cone(.129,i%2?.31:.49,5),i%2?CYAN:ICE,0,-.162,0,PI);
    oval(q,SNOW,0,.04,0,.343,.133,.248,6);
    add(q,crag(.209,i%2?.57:.83),i%2?ICE:CYAN,0,.06,-.36,.48);
  });
  radial(h,7,.51,2.94,q=>add(q,crag(.295,1.04),ICE,0,0,0,.42));
  add(h,crag(.392,1.45),CYAN,0,3,0);
  const f=move(g,'spin','y',-.065,0,0,3.53,0);
  radial(f,6,1.29,0,(q,i)=>add(q,star(i%2?.139:.224,6),SNOW,0,i%2?-.07:.18,0));
}],
dino:['Hatchling Grove',g=>{
  const leaf=paint('098151'),lime=paint('92DA33'),bark=paint('773127'),egg=paint('FFF1BC'),peach=paint('FF8143');
  deck(g,bark,leaf,SUN,1.62,14);
  radial(g,14,1.58,.24,q=>{
    for(const s of [-1,1])add(q,octa(.155),lime,s*.13,0,.01,0,0,-s*.76,.52,1.36,.5);
  });
  const h=ride(g,bark,egg,(q,i)=>{
    const c=i%2?peach:TURQ;
    oval(q,c,-.055,-.077,0,.455,.312,.286);
    add(q,horn([[-.29,-.08,0],[-.65,-.08,0],[-.88,.15,0]],u=>.197*(1-u),6,6),c);
    add(q,horn([[.21,-.126,0],[.378,.095,0],[.36,.43,0]],u=>.196-u*.063,5,7),c);
    oval(q,c,.465,.425,0,.289,.231,.23);
    oval(q,egg,.611,.353,.021,.209,.12,.213);
    for(const s of [-1,1]){
      for(const x of [-.258,.174])add(q,cyl(.119,.134,.278,7),c,x,-.34,.14*s);
      oval(q,bark,.47,.477,.213*s,.055,.07,.027,6);
      for(let k=0;k<3;k++)add(q,octa(.064),egg,-.248+k*.155,.003,.275*s);
    }
    for(let k=0;k<4;k++)add(q,cone(.095,.19,5),SUN,-.51+k*.148,.094+.13*sin(k*.76),0,0,0,.33);
  },1.295,1.246,2.46);
  band(h,leaf,2.55,1.39,.24,1.49);
  radial(h,14,0,2.47,(q,i)=>{
    const a=node(q,0,i%2?.11:0,0,0,0,0,i%2?.83:1);
    add(a,horn([[0,.42,0],[0,.52,.84],[0,.29,1.51],[0,.015,1.931]],u=>.54*sin(PI*u)**.76,9,6),i%2?lime:leaf,0,0,0,0,0,0,1,.55,1);
    if(!(i%2))add(a,horn([[0,.603,.49],[0,.653,.882],[0,.574,1.229],[0,.39,1.525],[0,.08,1.866]],u=>.048*(1-u*.77),8,4),lime);
    if(!(i%2))spark(q,SUN,0,-.005,1.52,.117);
  });
  const f=node(g,0,3.1,0,0,.32);
  oval(f,peach,0,.415,0,.53,.597,.532,12);
  oval(f,egg,0,.332,.39,.43,.225,.325);
  eyes(f,bark,egg,.24,.591,.429,.105);
  for(const s of [-1,1]){
    oval(f,bark,s*.145,.391,.69,.042,.047,.024);
    add(f,cone(.122,.4,6),SUN,s*.336,.902,0,0,0,-.47*s);
    oval(f,peach,s*.595,.237,.313,.19,.145,.17);
  }
  band(f,egg,.013,.695,.455,.422,12);
  radial(f,12,.582,.077,q=>spark(q,peach,0,0,0,.074),PI/12);
  radial(f,12,.664,.217,q=>add(q,plate([[-.189,0],[.189,0],[0,.23]],.086),egg,0,0,0,-.25),PI/12);
}],
lava:['Ember Imp Inferno',g=>{
  const coal=paint('281D35'),rust=paint('98233A');
  band(g,LAVA,.2,1.59,.4,1.75,12);
  radial(g,12,1.564,.207,(q,i)=>{
    add(q,box(.757,.391,.39),coal,0,0,0,.196);
    spark(q,i%2?LAVA:SUN,0,0,.21,.102);
  },PI/12);
  band(g,coal,.413,1.6,.075,1.63,12);rim(g,LAVA,.448,1.481,.033,12);
  radial(g,12,.85,.45,q=>add(q,octa(.097),LAVA,0,0,0,0,0,0,1,.312,3.37));
  const h=ride(g,rust,LAVA,q=>{
    const f=q;
    for(const s of [-1,1]){
      const w=node(f);w.scale.x=s;
      add(w,plate([[.2,0],[.46,.262],[.8,.362],[.704,.123],[.749,-.109],[.57,-.085],[.443,-.23]],.08,.016),rust);
      add(w,plate([[.321,0],[.517,.207],[.732,.307],[.599,.07],[.515,.089],[.461,-.103]],.105),LAVA);
      add(w,horn([[.226,.275,0],[.405,.435,0],[.424,.664,0]],u=>.12*(1-u),6,5),coal);
      oval(w,coal,.17,-.376,.097,.128,.113,.175,6);
    }
    oval(f,LAVA,0,.007,0,.402,.429,.34,10);
    oval(f,coal,0,.058,.226,.341,.258,.14,10);
    for(const s of [-1,1])add(f,octa(.113),SUN,s*.146,.073,.355,0,0,.35*s,.97,1.18,.45);
    spark(f,SUN,0,-.241,.281,.072);
    add(f,crag(.134,.37),SUN,0,.324,0,0,0,-.17);
  },1.34,1.247,2.46);
  add(h,lathe([[0,2.36],[1.68,2.36],[1.72,2.52],[.96,2.89],[.69,3.39],[0,3.39]],24),LAVA);
  radial(h,12,0,0,(q,i)=>{
    add(q,flat(lathe([[1.41,2.32],[1.86,2.355],[1.78,2.58],[1.046,2.96],[.77,3.39+i%3*.06],[.51,3.38],[.61,2.89]],3,-.226,.452)),coal);
    spark(q,LAVA,0,2.47,1.82,.078);
    if(i%2)add(q,horn([[0,2.6,1.445],[0,2.894,1.903],[0,3.36,2.026]],u=>.202*(1-u),8,6),rust);
  });
  const f=move(g,'spin','y',-.21,0,0,3.37,0);
  radial(f,6,.36,0,(q,i)=>{
    add(q,horn([[0,0,0],[.221,.411,.163],[.088,.77,-.17],[-.255,1.16,-.206]],u=>.24*(1-u),9,6),i%2?SUN:LAVA);
    spark(q,SUN,0,.65+i%3*.176,.5,.065);
  });
  add(f,crag(.38,.98),SUN);
}],
space:['Saturn Starliners',g=>{
  deck(g,NIGHT,CYAN,K.PINK,1.57,18);band(g,NIGHT,.38,1.49,.06);
  radial(g,10,.838,.41,q=>add(q,star(.097,4),CYAN,0,0,0,PI/2));
  rim(g,plum,.2,1.731,.06);
  const h=ride(g,plum,CYAN,(q,i)=>{
    const f=node(q,0,0,0,0,0,-.82);
    add(f,lathe([[0,-.375],[.213,-.375],[.292,-.05],[.255,.226],[.188,.411],[0,.63]],12),IVORY);
    add(f,cone(.232,.339,12),pink,0,.488,0);
    for(const s of [-1,1]){
      add(f,plate([[0,-.09],[.275,-.034],[.48,-.26],[.49,-.493],[.261,-.35],[0,-.32]],.121,.014),plum,0,0,0,0,s<0?PI:0);
      add(f,cyl(.169,.169,.095,12),NIGHT,0,.053,s*.268,PI/2);
      add(f,cyl(.115,.115,.122,12),CYAN,0,.053,s*.276,PI/2);
    }
    band(f,NIGHT,-.38,.19,.123,.245,10);
    add(f,cone(.148,.384,8),SUN,0,-.62,0,PI);
  },1.311,1.196,2.37);
  band(h,NIGHT,2.47,1.776,.206,1.657,32);
  rim(h,CYAN,2.39,1.69);rim(h,pink,2.57,1.774);
  radial(h,12,1.74,2.493,(q,i)=>{
    if(i%2)add(q,star(.16,4),SUN,0,0,.052);
    else add(q,crescent(.161),IVORY,0,0,.061,0,0,.39);
  });
  add(h,lathe([[0,2.54],[1.766,2.54],[1.12,2.779],[0,2.83]],32),plum);
  const f=node(g,0,3.132,0,0,.425,-.292);
  add(f,lathe([[0,-.96],[.707,-.78],[1.055,-.39],[1.141,0],[1.063,.377],[.84,.665],[.476,.874],[0,.97]],32),NIGHT);
  for(const [y,r,c] of [[.09,1.139,plum],[.44,1.029,pink],[.55,.951,K.PINK],[.766,.678,CYAN]])rim(f,c,y,r,.051,26);
  rim(f,CYAN,.13,1.985,.034,40);rim(f,pink,.13,1.804,.076,40);
  radial(move(f,'spin','y',-.12,0),3,1.972,.133,q=>oval(q,SUN,0,0,0,.175,.175,.175,8));
  add(f,crescent(.312),SUN,0,1.198,0,0,0,.37);add(f,star(.151),CYAN,.165,1.278,0);
}]
};
