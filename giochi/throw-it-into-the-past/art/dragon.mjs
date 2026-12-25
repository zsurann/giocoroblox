import * as K from './kit.mjs';
const { PI, TAU, sin, cos, abs, add, node, move, around, ball, box, cyl, cone, torus, octa, lathe, tube, horn, extrude, shape, crystal, paint, glow, GOLD, IVORY, TURQ, CYAN, SUN, LIGHT, LAVA, RED, LAPIS, SNOW, ICE, BRASS } = K;
const ink = paint('19142F'), plum = paint('58213A'), coral = paint('FF476A'), mint = glow('72FFDD'), sides = [-1,1];
const oval = (g,c,x,y,z,w,h=w,d=w,n=9,rz=0) => add(g,ball(1,n),c,x,y,z,0,0,rz,w,h,d);
const plate = (p,d=.06,b=.015) => extrude(shape(p),d,b);
const hoop = (g,c,y,r,t,n=20) => add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const spike = (g,c,p,r,n=7,k=6) => add(g,horn(p,u=>r*(1-u**1.45),n,k),c);
const line = (g,c,p,r,n=8) => add(g,tube(p,r,n,5),c);
const spark = (g,c,x,y,z,r) => add(g,octa(r),c,x,y,z,0,0,0,.58,1,.58);
const disc = (g,c,x,y,z,r,t,n=16) => add(g,cyl(r,r,t,n),c,x,y,z,PI/2);
function face(g,c,a,t,mode='',tilt=0,turn=.213) {
  const h=node(g,0,2.02,.24,0,turn,tilt), small=mode==='tiny', sleep=mode==='sleep';
  // Le guance si allungano in avanti fino al naso.
  const profile=[[0,-.69,.2],[.44,-.61,.19],[.68,-.46,.15],[.84,-.24,.1],[.87,.02,.03],[.8,.33,0],[.58,.57,0],[.32,.68,0],[0,.72,0]];
  const n=small?16:22, geo=lathe(profile,n), v=geo.attributes.position;
  for(let i=0;i<v.count;i++){
    const j=i%profile.length, z=v.getZ(i);
    v.setZ(i,z*.91+profile[j][2]+[0,.2,.31,.3,.02,0,0,0,0][j]*Math.max(0,cos(Math.floor(i/profile.length)*TAU/n))**6);
  }
  geo.computeVertexNormals(); add(h,geo,c);
  line(h,ink,[[-.59,-.29,.68],[-.42,-.37,.875],[0,-.415,1.147],[.42,-.37,.875],[.59,-.29,.68]],.023,small?7:16);
  for(const s of sides){
    const e=node(h,.476*s,.087,.647,-.245,s*.589,-s*.084);
    e.rotation.order="YXZ";
    if(sleep){
      line(e,ink,[[-.235,0,.02],[0,-.12,.074],[.235,0,.02]],.037);
      line(e,ink,[[.14*s,-.07,.056],[.24*s,-.11,.04]],.023,2);
    }else{
      oval(e,a,0,0,0,.276,.332,.128,small?6:11);
      oval(e,ink,0,.026,.054,.209,.274,.117,small?7:10);
      add(e,small?K.rock(1,0):ball(1,7),LIGHT,-.062,.139,.151,0,0,0,.078,.095,.044);
      if(!small) oval(e,LIGHT,.086,-.066,.158,.033,.034,.024,5);
    }
    add(h,K.rock(.046,0),ink,s*.155,-.149,1.028);
    add(h,cone(.055,.148,6),IVORY,s*.326,-.427,.979,PI+.22,0,-s*.1);
    if(!small) for(let j=0;j<3;j++) oval(h,sleep?coral:t,s*(.653+.068*j),-.247+.043*(j%2),.605-.092*j,.041,.035,.043,5);
    if(!['hat','frill','ram','ice','sun'].includes(mode)) spike(h,t,[[s*.49,.45,-.12],[s*.71,.79,-.28],[s*.68,1.13,-.45]],.19,small?3:8);
    if(!['sun','frill'].includes(mode)) for(let j=0;j<(small?1:2);j++)
      spike(h,c,[[.69*s,.02-.24*j,0],[.97*s,.08-.21*j,-.13],[1.16*s,.36-.3*j,-.27]],.159,4,5);
  }
  if(['tiny','sleep'].includes(mode)) for(let i=0;i<4;i++) add(h,cone(.14,.35,5),a,0,.78-i*i*.056,.16-.29*i,-i*.44);
  return h;
}
function pup(g,c,b,t,pose='sit'){
  const tiny=pose==='tiny', n=tiny?7:12;
  oval(g,c,0,.837,0,.682,.854,.62,n);
  oval(g,b,0,.813,.395,.49,.675,.295,n);
  for(const s of sides){
    if(pose!=='peek'){
      oval(g,c,.555*s,.34,.234,.345,.378,.44,n);
      oval(g,c,.57*s,.224,.545,.289,.242,.34,n);
      for(let j=-1;j<=1;j++) add(g,cone(.064,.198,5),t,.57*s+j*.146,.187,.896-.05*abs(j),1.76);
    }
    const [x,y,z]=({hug:[.43,.99,.965],peek:[.59,.84,.91],fly:[.94,.83,.38],down:[.43,.22,.96]})[pose]||[.51,.716,.62];
    add(g,horn([[s*.435,1.22,.181],[s*(x+.103),.62+.42*y,z*.64],[s*x,y,z]],u=>.183-.024*u,tiny?3:6,6),c);
    oval(g,c,s*x,y,z,.201,.193,.197,tiny?6:8);
    if(!tiny) for(let j=-1;j<=1;j++) add(g,cone(.042,.13,5),t,s*x+.086*j,y-.1,z+.167-.026*abs(j),2.27);
  }
}
function tail(g,c,a,small=false){
  const h=node(g,0,.49,-.33);
  add(h,horn([[0,0,0],[.44,-.127,-.595],[1.17,-.1,-.486],[1.492,.155,-.064],[1.5,.5,.21]],u=>.311-.236*u,small?7:14,small?6:9),c);
  add(h,octa(.29),a,1.5,.616,.28,.522,0,.2,.74,1.28,.54);
  if(!small) for(const [x,y,z] of [[.47,.113,-.91],[.86,.09,-.92],[1.2,.066,-.782],[1.5,.14,-.53]]) add(h,cone(.117,.295,5),a,x,y,z,-.67,0,-.41);
}
function wings(g,c,t,scale=1,angle=0,small=false,stained=false,still=false){
  for(const s of sides){
    const w=node(still?node(g,s*.38,1.2,-.32):move(g,'flap','y',.18,.68,s*.38,1.2,-.32,s<0?PI:0),0,0,0,0,s*.195,s*angle,scale);
    const p=[[0,0],[.43,.74],[1.06,1.24],[1.78,1.49],[1.61,1.11],[1.62,.83],[1.86,.52],[1.53,.51],[1.28,.37],[1.16,.04],[.86,.24],[.58,.22],[.42,-.118]];
    add(w,plate(p.map(([x,y])=>[s*x,y]),.071,0),c);
    for(const i of [3,6,9]){
      const [x,y]=p[i];
      if(small&&i!==3){
        add(w,box(Math.hypot(x-.43,y-.74),.031,.081),t,s*(x+.43)/2,(y+.74)/2,0,0,0,Math.atan2(y-.74,s*(x-.43)));
        continue;
      }
      line(w,t,i===3?[[0,0,0],[.43*s,.74,0],[1.06*s,1.24,0],[x*s,y,0]]:[[.43*s,.74,0],[x*s,y,0]],i===3?.064:.045,i===3?6:2);
      if(stained){
        const u=node(w,.45*s,.74,0,0,0,Math.atan2(y-.74,s*(x-.45)));
        add(u,octa(.29),stained,.81,0,0,0,0,0,1.18,.48,.287);
        if(i!==9) add(w,octa(.381),stained,s*(i===3?1.18:.958),i===3?.94:.531,0,0,0,i===3?s*.249:-s*.32,1,.317,.187);
      }
    }
  }
}
export const dragon = {
  base:['Baby Dragon',g=>{
    g=node(g,0,.038,0); pup(g,TURQ,IVORY,GOLD,'tiny'); face(g,TURQ,coral,GOLD,'tiny',-.08);
    wings(g,coral,GOLD,.86,-.08,true); tail(g,TURQ,coral,true);
  }],
  grandpa:['Tick Tock Tinker',g=>{
    const c=paint('DA6932'), b=paint('552337'), a=mint;
    K.foot(g,1.39,b,a,BRASS);
    const d=node(g,0,.57,0), h=face(d,c,a,IVORY,'pilot',.084);
    pup(d,c,IVORY,IVORY,'hug'); tail(d,c,BRASS);
    const clock=node(d,0,.818,.898,-.12);
    disc(clock,b,0,0,0,.558,.22); disc(clock,IVORY,0,0,.119,.47,.044);
    add(clock,torus(.493,.056,22,6),GOLD,0,0,.13);
    around(12,i=>add(clock,box(.036,.083,.037),b,.369*sin(i),.369*cos(i),.159,0,0,-i));
    const hand=move(clock,'spin','z',-.22,0,0,0,.187);
    add(hand,box(.043,.374,.037),ink,0,.119,0); add(clock,box(.057,.234,.035),ink,-.085,.063,.183,0,0,.96);
    disc(clock,a,0,0,.226,.082,.045,8);
    hoop(h,b,.356,.738,.077);
    for(const s of sides){
      const lens=node(h,s*.313,.488,.48,-.64,s*.32);
      disc(lens,b,0,0,0,.286,.177); disc(lens,a,0,0,.095,.204,.05);
      add(lens,torus(.222,.046,14,5),GOLD,0,0,.118);
      add(lens,box(.057,.217,.025),LIGHT,-.057,.02,.132,0,0,-.55);
      const w=node(d,s*.46,1.08,-.38,0,s*.18,s*.41);
      for(let j=0;j<3;j++){
        const l=node(w,0,0,0,0,0,-s*.36*j);
        add(l,plate([[0,0],[.86*s,.52],[1.57*s,.59],[1.34*s,.25],[.95*s,.134]],.114,.025),j===1?GOLD:BRASS);
        add(l,octa(.25),a,1.16*s,.37,.061,0,0,.25*s,1.14,.24,.145);
      }
      const wheel=move(w,'spin','z',s*.11,0,.54*s,.065,.129);
      add(wheel,K.gear(.377,10,.092),b); disc(wheel,GOLD,0,0,.061,.155,.061,10);
      disc(wheel,b,0,0,.109,.08,.068,8);
      add(d,torus(.244,.073,14,5),GOLD,s*.215,1.334,-1.015);
    }
    disc(d,BRASS,0,1.08,-.665,.134,.77);
    add(d,box(.097,.337,.094),GOLD,0,1.204,-1.014);
  }],
  pirate:['Captain Cherry',g=>{
    const c=paint('EE3248'), sea=paint('07658A'), wood=paint('843334');
    oval(g,sea,0,.201,0,1.68,.201,1.29,16);
    const ship=node(g,0,.12,0);
    for(const [p,t] of [[[[0,.012],[.77,.012],[1.16,.522],[1.21,.79],[0,.79]],wood],[[[.834,.076],[.91,.076],[.974,.16]],GOLD],[[[1.17,.661],[1.278,.704],[1.278,.815],[1.14,.815]],GOLD]]){
      add(ship,flatHull(p),t,0,0,0,0,0,0,1,.99,.9);
    }
    function flatHull(p){return K.flat(lathe(p,10))}
    around(10,i=>{
      const w=node(ship,0,0,0,0,i+PI/10);
      disc(w,GOLD,0,.439,1.005-.104*cos(i+PI/10)**2,.156,.115,9);
      disc(w,ink,0,.439,1.071-.104*cos(i+PI/10)**2,.106,.041,9);
    });
    const d=node(g,0,.26,0), h=face(d,c,CYAN,IVORY,'hat',-.095);
    pup(d,c,IVORY,IVORY,'peek'); tail(node(d,0,.447,-.241,0,-.286,0,.744),c,GOLD);
    wings(d,sea,GOLD,.85,-.31,false,false,true);
    const hat=node(h,0,.516,0,0,0,.09);
    oval(hat,ink,0,.186,-.027,.929,.554,.819,12);
    hoop(hat,c,.121,.821,.092);
    const brim=[[-1.22,.274],[-.788,.432],[-.357,.765],[0,.867],[.357,.765],[.788,.432],[1.22,.274],[1.021,-.004],[.46,.076],[0,.11],[-.46,.076],[-1.021,-.004]];
    add(hat,plate(brim,.274,.04),ink,0,0,.608);
    line(hat,GOLD,brim.slice(0,7).map(([x,y])=>[x,y,.763]),.044,15);
    K.skull(hat,.532,0,.422,.808,IVORY,ink);
    spike(hat,IVORY,[[.775,.237,.44],[1.124,.821,.372],[1.61,.941,.179]],.173);
    const eye=node(h,.5,.094,.673,0,.52,-.1);
    disc(eye,ink,0,0,.107,.321,.195); add(eye,K.star(.148,.038),GOLD,0,0,.233);
    line(h,ink,[[.23,.391,.622],[.58,.152,.67],[.859,.043,.22],[.826,.05,-.256]],.059);
    const surf=move(g,'bob','y',.06,.59);
    for(const s of sides){
      const wave=surf;
      spike(wave,sea,[[.52*s,.36,.82],[1.32*s,.527,.59],[1.67*s,.925,.39],[1.432*s,1.185,.36],[1.31*s,.99,.391]],.29,13,8);
      line(wave,CYAN,[[.33*s,.24,1.105],[1.24*s,.37,.897],[1.76*s,.93,.489],[1.518*s,1.207,.438]],.063,10);
      for(let j=0;j<3;j++) oval(wave,IVORY,s*(1.54+.17*j),1.22+.21*sin(j*2),.433,.067,.089,.067,6);
    }
    disc(ship,ink,0,.546,1.045,.341,.251); add(ship,torus(.313,.043,16,5),GOLD,0,.546,1.185);
    add(ship,K.star(.247,.084),CYAN,0,.546,1.193);
  }],
  castle:['Rosekeep Ruby',g=>{
    const c=paint('AD61F6'), stone=paint('FFDFCC');
    add(g,K.flat(lathe([[0,0],[1.193,0],[1.193,.15],[.94,.336],[.862,1.317],[1.044,1.434],[1.044,1.656],[0,1.656]],12)),stone);
    add(g,cyl(1.055,1.055,.216,12),plum,0,1.57,0);
    for(const [r,y] of [[1.174,.143],[.95,.347],[1.035,1.453]]) hoop(g,GOLD,y,r,.056,12);
    around(10,i=>{
      const p=node(g,0,0,0,0,i);
      add(p,box(.358,.28,.3),plum,0,1.745,.899);
      add(p,box(.382,.071,.331),GOLD,0,1.886,.899);
      spark(p,SUN,0,1.743,1.062,.083);
      if(cos(i)<.9){
        add(p,plate([[-.147,0],[-.147,.39],[0,.595],[.147,.39],[.147,0]],.081),plum,0,.592,.879);
        spark(p,SUN,0,.921,.937,.176);
      }
    });
    const d=node(g,0,.955,-.099),h=face(d,c,SUN,IVORY,'queen',.12);
    pup(d,c,plum,IVORY,'peek'); wings(d,RED,GOLD,1.146,.127,false,SUN,true);
    add(h,cyl(.405,.346,.185,12),GOLD,0,.724,0);
    around(6,i=>{
      const p=node(h,0,.778,0,0,i);
      add(p,cone(.146,.383,5),GOLD,0,.161,.326,.246); oval(p,RED,0,.351,.408,.068,.068,.068,6);
    });
    add(h,K.heart(.154,.066),RED,0,.808,.426);
    const path=Array.from({length:15},(_,i)=>{const a=2.93+i*.327;return [1.078*sin(a),1.756-i*.093,1.078*cos(a)]});
    add(g,horn(path,u=>.296-.17*u,26,9),c);
    for(let i=2;i<14;i++) add(g,cone(.113,.272,5),GOLD,path[i][0],path[i][1]+.219,path[i][2]);
    const rose=move(g,'spin','z',.053,0,0,.809,1.3);
    for(let j=0;j<2;j++) around(6,i=>{const p=node(rose,0,0,0,0,0,i+j*.52);oval(p,j?coral:RED,0,j?.134:.26,j*.111,.166,.203,.123,7,.488)});
    add(rose,K.cut(.156),SUN,0,0,.245,PI/2);
  }],
  pharaoh:['Sunny Sphinx',g=>{
    const c=paint('263362'),a=mint;
    for(const [w,y,d,t] of [[2.63,.087,2.65,GOLD],[2.41,.26,2.45,LAPIS],[2.54,.416,2.56,GOLD]]) add(g,box(w,.174,d),t,0,y,0);
    for(let i=-3;i<=3;i++) for(const s of sides){
      spark(g,a,i*.331,.26,1.236*s,.084);spark(g,a,1.216*s,.26,i*.331,.084);
    }
    const d=node(g,0,.496,0),h=face(d,c,a,GOLD,'sun',0,.11);
    pup(d,c,GOLD,GOLD,'down'); tail(d,c,GOLD);
    oval(h,LAPIS,0,.21,-.247,1.041,.861,.752,14);
    for(const s of sides){
      const ear=node(h,s*.753,.621,-.241,0,0,-s*.263);
      add(ear,cone(.301,.87,5),GOLD,0,.248,0);add(ear,cone(.201,.606,5),c,0,.284,.099);
      for(let j=0;j<7;j++) add(h,cyl(.213+j*.01,.223+j*.01,.178,8),j%2?GOLD:LAPIS,s*(.837+j*.009),.322-j*.171,.012+.051*j);
      const w=node(move(d,'flap','y',.134,.42,.45*s,1.016,-.297,s<0?PI:0),0,0,0,0,.103*s);
      for(let j=0;j<7;j++){
        const p=node(w,0,0,-j*.058,0,0,-s*(.193+j*.239));
        const l=2.22-.11*j;
        add(p,plate([[-.114,.36],[-.216,l-.48],[0,l],[.216,l-.48],[.114,.36]],.088),j%2?GOLD:LAPIS);
        add(p,octa(.28),j%2?LAPIS:a,0,l-.546,.065,0,0,0,.386,1.179,.129);
      }
      spike(w,GOLD,[[0,.06,.061],[.922*s,.453,.043],[1.121*s,1.458,.026]],.211);
    }
    line(h,GOLD,[[-.913,.394,.134],[-.58,.563,.429],[0,.658,.496],[.58,.563,.429],[.913,.394,.134]],.076,14);
    disc(h,GOLD,0,1.085,.011,.408,.155); disc(h,SUN,0,1.085,.024,.331,.185);
    add(h,K.star(.224,.043,8,.53),GOLD,0,1.085,.122);
    spark(h,a,0,.616,.602,.226);
    for(let j=0;j<3;j++) hoop(d,j===1?a:GOLD,1.326-j*.142,.563+j*.047,.086);
    add(d,K.cut(.204),LAPIS,0,.95,.745,PI/2);
  }],
  ice:['Frostwing',g=>{
    const c=SNOW,b=paint('4775D9'),a=glow('55FFE3');
    add(g,K.flat(lathe([[0,0],[.975,0],[1.263,.26],[1.124,.483],[0,.53]],9)),b);
    around(13,(i,j)=>{
      const p=node(g,0,0,0,0,i);
      add(p,crystal(.231,.56+.214*(j%3)),j%2?b:ICE,0,.206,.83,.458);
      spark(p,a,0,.236,1.203,.123);
    });
    around(9,i=>oval(g,c,1.013*cos(i),.388,1.013*sin(i),.363,.157,.353,7));
    add(g,crystal(.452,.917),ICE,0,.344,0);
    around(7,i=>add(g,crystal(.144,.536),a,.503*sin(i),.411,.503*cos(i),.38*cos(i),0,-.38*sin(i)));
    const d=move(g,'bob','y',.106,.507,0,1.562,0);
    pup(d,c,b,b,'fly'); const h=face(d,c,b,ICE,'ice',-.108);
    tail(d,c,ICE);
    for(const s of sides){
      const branch=[[.493*s,.459,-.153],[.792*s,.772,-.216],[1.124*s,.914,-.252],[1.237*s,1.344,-.254]];
      spike(h,b,branch,.154,9);
      for(let j=1;j<=2;j++){
        const [x,y,z]=branch[j]; add(h,crystal(.108,.55),ICE,x,y,z,0,0,j===1?.164*s:-.85*s);
      }
      const w=node(d,.296*s,1.143,-.421,0,.114*s);
      for(let j=0;j<6;j++){
        const p=node(w,0,0,-j*.076,0,0,-s*(.581+.234*j)),l=2.419-.164*j;
        add(p,crystal(.236,l,5),j%2?ICE:b);
        add(p,crystal(.103,l*.831,5),a,0,.092,.137);
      }
    }
    add(h,K.star(.153,.052,4),b,0,.447,.609,-.48);
    const snow=move(d,'spin','z',.113,0,0,.855,.887);
    around(6,i=>{
      const arm=node(snow,0,0,0,0,0,i);
      add(arm,box(.058,.477,.079),LIGHT,0,.24,0);
      for(const s of sides) add(arm,box(.048,.19,.065),LIGHT,.064*s,.325,0,0,0,-s*.824);
      spark(arm,a,0,.492,0,.093);
    });
    add(snow,K.cut(.167),a,0,0,.055,PI/2);
  }],
  dino:['Mango Hatchling',g=>{
    const c=paint('FF9725'),leaf=paint('138F66'),lime=paint('A9DF40');
    add(g,K.flat(lathe([[0,0],[1,0],[1.283,.176],[1.138,.419],[0,.465]],11)),plum);
    around(13,(i,j)=>{
      const p=node(g,0,.286,0,0,i);
      const l=j%3===0?1.74:1.46;
      add(p,plate([[0,.07],[-.331,.779],[-.374,1.216],[0,l],[.374,1.216],[.331,.779]],.074),j%2?leaf:lime,0,0,0,1.311);
      add(p,octa(.548),j%2?lime:leaf,0,.313,1.002,1.311,0,0,.099,1,.064);
    });
    const d=node(g,0,.59,0),h=face(d,c,leaf,IVORY,'frill',.125);
    pup(d,c,leaf,IVORY,'peek');
    for(let j=-4;j<=4;j++){
      const p=node(h,0,0,-.376,0,0,j*.445);
      oval(p,leaf,0,.889,0,.367,.586,.156,9);
      oval(p,lime,0,.978,.047,.299,.415,.158,8);
      spark(p,leaf,0,1.154,.198,.14);
      add(p,cone(.128,.317,6),IVORY,0,1.512,0);
    }
    for(const s of sides) spike(h,IVORY,[[.416*s,.414,.372],[.543*s,.718,.498],[.72*s,.887,.614]],.159);
    add(h,cone(.12,.27,7),IVORY,0,.017,.926,.748);
    wings(d,coral,plum,.844,-.444);
    hoop(g,leaf,.144,1.238,.067,11);
    around(11,i=>spark(g,SUN,1.272*sin(i),.174,1.272*cos(i),.092));
    const shell=lathe([[0,.32],[.697,.418],[.94,.747],[1.026,1.126],[1.013,1.427],[.93,1.427],[.928,1.178],[0,1.07]],20);
    const v=shell.attributes.position;
    for(let i=0;i<v.count;i++) if(i%8===4||i%8===5) v.setY(i,v.getY(i)+.201*(Math.floor(i/8)%2?1:-1));
    shell.computeVertexNormals();add(g,shell,IVORY);
    around(10,i=>{
      const p=node(g,0,0,0,0,i);
      disc(p,leaf,0,.95,.988,.138,.058,8); disc(p,lime,.188,.779,.936,.071,.053,7);
    });
    for(const s of sides){
      const p=move(g,'bob','y',.099,.7,1.41*s,1.506,.73,s);
      add(p,K.star(.165,.079,4,.37),SUN);spark(p,SUN,.242*s,.228,0,.089);
    }
  }],
  lava:['Cinderheart',g=>{
    const c=paint('382944'),r=paint('D6273B');
    add(g,lathe([[0,0],[1.24,0],[1.39,.154],[1.166,.59],[0,.59]],12),LAVA);
    add(g,K.flat(cyl(1.104,1.241,.138,12)),c,0,.586,0);
    around(12,(i,j)=>{
      const p=node(g,0,0,0,0,i);
      add(p,K.flat(cyl(.319,.376,.51+.13*(j%2),6)),c,0,.396,1.132,-.267,PI/6);
      line(p,LAVA,[[.058,.169,1.531],[-.058,.281,1.491],[.073,.389,1.452],[-.036,.537,1.396]],.027,5);
      add(p,crystal(.159,.452+j%3*.177),j%2?r:LAVA,0,.357,1.091,.424);
    });
    const d=node(g,0,.626,0),h=face(d,c,LAVA,IVORY,'ram',.054);
    pup(d,c,r,IVORY,'hug'); wings(d,LAVA,c,1.17,.196,false,SUN);
    tail(node(d,0,0,0,0,-.238),c,LAVA);
    for(const s of sides){
      const p=[[s*.525,.409,-.179],[s*.868,.662,-.189],[s*1.18,1.018,-.19],[s*.907,1.371,-.176],[s*.757,1.214,-.118]];
      spike(h,IVORY,p,.256,14,9);
      for(let i=0;i<3;i++) add(h,torus(.255-i*.021,.047,10,4),r,s*(.667+.151*i),.518+.137*i,-.187,PI/2,0,-.736).rotation.order="ZXY";
    }
    for(let j=0;j<5;j++) spike(h,j%2?r:LAVA,[[0,.518,.32-j*.24],[0,.933,.258-j*.24],[0,1.054+sin(j)*.214,-.103-j*.24]],.183);
    const heart=move(d,'bob','y',.059,.85,0,.907,.968);
    add(heart,K.heart(.471,.241),LAVA);add(heart,K.heart(.311,.107),SUN,0,0,.167);
    around(8,(i,j)=>spark(heart,SUN,.653*sin(i),.496*cos(i),.018,.062+j%3*.029));
  }],
  space:['Pillow Comet',g=>{
    const c=paint('BA89FF'), b=paint('37238D'),a=K.PINK;
    const world=node(g,0,1.082,0,.24,0,.294);
    oval(g,b,0,1.082,0,1.33,1.082,1.264,16);
    const ring=move(world,'spin','y',.047,0);
    hoop(ring,a,0,1.62,.122,32); hoop(ring,CYAN,0,1.932,.042,32);
    around(9,(i,j)=>{
      const p=node(ring,0,0,0,0,i);
      oval(p,j%2?SUN:CYAN,0,0,1.935,j%3?.064:.135,.102,.108,7);
      add(p,octa(.136),SUN,0,0,1.614,0,0,0,1.22,1.54,1.21);
    });
    around(10,(i,j)=>{
      const p=node(g,0,1.082,0,0,i);
      add(p,K.star(j%2?.114:.167,.071,4),j%2?CYAN:SUN,0,.207,.02+1.245+.068*sin(i)**2,-.244);
    });
    around(11,(i,j)=>oval(g,j%2?c:IVORY,.981*sin(i),1.929,.91*cos(i),.426,.294,.388,8));
    const d=node(g,-.114,2.16,-.148,0,-.238);
    oval(d,c,.287,.337,0,.989,.616,.628,13);
    oval(d,c,.803,.241,.396,.398,.353,.441,10);
    for(const s of sides) oval(d,c,-.625,.101,s*.373+.358,.588,.239,.267,10);
    const h=face(node(d,-.68,-1.385,.347,0,0,0,.93),c,a,IVORY,'sleep',-.163,.378);
    add(h,K.star(.146,.048),SUN,0,.456,.613,-.375);
    const t=node(d,.819,.418,-.012);
    add(t,horn([[0,0,0],[.655,-.225,.071],[.752,-.625,.551],[.318,-.888,1.095],[.109,-1.176,1.134]],u=>.303-.219*u,17,9),c);
    add(t,K.star(.282,.141),SUN,.111,-1.22,1.134,0,0,-.243);
    for(const j of [0,1]){
    const w=node(d,.272,.701,-.274-j*.204,0,.221+j*.99,.154+j*.432,j?.814:1);
    add(w,plate([[0,0],[.382,.922],[1.089,1.606],[1.942,1.68],[1.556,1.194],[1.547,.857],[1.776,.491],[1.232,.551],[.901,.209],[.596,.326]],.125),b);
    for(const s of sides){
      if(j) continue;
      const p=[[.174,.287],[.685,1.043],[1.587,1.531],[1.156,1.021],[1.436,.667],[.881,.544],[.685,1.043]];
      for(let j=1;j<p.length;j++) line(w,CYAN,[p[j-1],p[j]].map(([x,y])=>[x,y,.082*s]),.022,2);
      for(const [x,y] of p.slice(0,-1)) add(w,K.star(.1,.044,4),LIGHT,x,y,.104*s);
    }
    }
    const sky=move(g,'bob','y',.073,.384,0,0,-.77);
    add(sky,K.moon(.547,.133),SUN,-1.093,3.634,0,0,0,.419);
    for(const [x,y] of [[-.44,3.658],[-.129,4.13],[.254,3.675],[-1.87,3.248]]) add(sky,K.star(.119,.069,4),LIGHT,x,y,.03);
  }]
};
