import * as K from './kit.mjs';
const {PI,TAU,sin,cos,abs,max,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,rock,cut,crystal,star,heart,paint,glow,GOLD,SILVER,IVORY,NIGHT,CYAN,SUN,RUBY,ICE,SNOW,LAPIS,TURQ,PINK} = K;
const ink=paint('171332'), wine=paint('771734'), cherry=paint('F52345'), sea=paint('086482'), mint=glow('68FFCF'), brass=K.metal('B35A21'), duo=[-1,1];
const plate=(p,t,b=.015)=>extrude(shape(p),t,b);
const hoop=(g,y,r,t,c=GOLD,n=24)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const rim=(g,y,r,h,c,n=24)=>add(g,lathe([[r-.15,0],[r,0],[r,h],[r-.15,h],[r-.15,0]],n),c,0,y,0);
const wheel=(g,n,r,y,fn,o=0)=>around(n,(a,i)=>fn(node(g,r*sin(a),y,r*cos(a),0,a),i,a),o);
const disc=(g,r,t,c,x,y,z,n=20)=>add(g,cyl(r,r,t,n),c,x,y,z,PI/2);
const oval=(g,c,x,y,z,w,h,d,n=10,a=0)=>add(g,ball(1,n),c,x,y,z,0,0,a,w,h,d);
const kite=(g,c,x,y,z,w,h,d,a=0)=>add(g,octa(1),c,x,y,z,0,0,a,w,h,d);
function sparks(g,c,r,y,n=7){
  const h=move(g,'spin','y',.055,1,0,y);
  around(n,(a,i)=>kite(h,c,r*sin(a),.32*sin(3*a),r*cos(a),.056,.14,.056));
}
function point(g,w,h,c,j){
  add(g,plate([[-w,0],[-w*.45,h*.34],[0,h],[w*.45,h*.34],[w,0]],.16,.025),c);
  kite(g,j,0,h*.34,.12,w*.31,h*.29,.095);
}
function wings(g,c,j){
  for(const d of duo) for(let i=0;i<4;i++){
    const h=node(g,d*.26,-.1*i,-.055*i,0,-d*.24,d*(.4-i*.24));
    h.scale.x=d*(1-i*.12);
    add(h,plate([[0,-.13],[.63,-.16],[1.29,.05],[1.6,.42],[.73,.21],[0,.18]],.12,.025),c);
    add(h,plate([[.26,0],[.8,-.054],[1.23,.1],[1.4,.29],[.78,.13]],.045,0),i%2?j:IVORY,0,0,.106);
  }
}
export const crown={
  base:['Crown',g=>{
    rim(g,0,1.39,.57,GOLD); rim(g,.13,1.415,.3,wine);
    hoop(g,.09,1.38,.072); hoop(g,.52,1.39,.08);
    wheel(g,8,1.334,.503,(p,i)=>{
      const h=node(p,0,0,0,.24), k=i%2?.82:1.24;
      point(h,.512,k,GOLD,i%2?CYAN:RUBY);
      add(h,rock(.136,0),GOLD,0,k,0);
      kite(p,GOLD,0,-.2,.09,.24,.24,.1); kite(p,i%2?RUBY:CYAN,0,-.2,.16,.15,.16,.095);
    });
    sparks(g,SUN,1.61,1.24,5);
  }],
  grandpa:['Midnight Chimes',g=>{
    const velvet=paint('074550'), wood=paint('612437');
    add(g,lathe([[0,0],[1.55,0],[1.76,.12],[1.76,.23],[1.55,.34],[1.48,.52],[0,.52]],32),wood);
    hoop(g,.2,1.75,.048); hoop(g,.48,1.48,.055);
    oval(g,velvet,0,1.38,0,1.46,1.34,1.46,20);
    rim(g,.52,1.51,.64,brass); rim(g,.66,1.535,.34,wood);
    for(const y of [.58,1.09]) hoop(g,y,1.51,.087);
    wheel(g,8,0,0,(p,i)=>{
      add(p,tube([[0,1,1.42],[0,1.98,1.51],[0,2.56,1.16],[0,2.66,.55],[0,2.53,0]],.086,12,6),GOLD);
      for(let j=0;j<4;j++) add(p,rock(.075,0),IVORY,0,1.72+j*.24,[1.578,1.585,1.538,1.37][j]);
      const h=node(p,0,1.02,1.48,.14);
      point(h,.54,i%2?.85:.65,GOLD,velvet);
      kite(p,SUN,0,.83,1.55,.13,.16,.1);
    });
    for(const d of duo){
      const h=move(g,'spin','z',d*.12,1,d*.962,1.32,1.355);
      add(h,K.gear(.434,12),GOLD); disc(h,.14,.18,brass,0,0,0);
    }
    const f=node(g,0,1.53,1.6,-.1);
    disc(f,.815,.3,brass,0,0,0); disc(f,.7,.1,IVORY,0,0,.15);
    add(f,torus(.733,.073,32,6),GOLD,0,0,.18);
    around(12,(a,i)=>add(f,box(.062,i%3?.115:.21,.05),wood,sin(a)*.55,cos(a)*.55,.23,0,0,-a));
    for(const d of duo) add(node(move(f,'spin','z',d<0?-.075:-.00625,1,0,0,.297+d*.035),0,0,0,0,0,d*.97),box(.067,d<0?.67:.45,.044),velvet,0,d<0?.2:.12,0,0,0,0);
    disc(f,.111,.1,SUN,0,0,.35);
    add(f,torus(.484,.018,24,4),brass,0,0,.216);
    add(g,cyl(.29,.43,.22),GOLD,0,2.76,0);
    const key=move(g,'spin','y',.13,1,0,2.86);
    add(key,cyl(.094,.12,.49),brass,0,.19,0);
    for(const d of duo) add(key,torus(.224,.079,16,6),GOLD,.236*d,.46,0);
  }],
  pirate:['Kraken King',g=>{
    const purple=paint('8823B0'),pink=paint('FF6A9E');
    add(g,lathe([[0,0],[1.48,0],[1.8,.13],[1.64,.4],[1.24,.54],[0,.54]]),sea);
    wheel(g,10,1.46,.28,p=>add(p,horn([[-.6,0,0],[0,.04,.22],[.55,.39,.09],[.31,.49,0]],u=>.24*(1-u)+.035,7,5),TURQ));
    rim(g,.43,1.49,.82,ink); rim(g,.62,1.52,.42,cherry);
    for(const y of [.5,1.19]) hoop(g,y,1.49,.088);
    wheel(g,10,1.427,1.16,(p,i)=>{
      if(i) point(node(p,0,0,0,.22),.455,i%2?.88:.57,GOLD,sea);
      disc(p,.21,.1,GOLD,0,-.34,.132,10); kite(p,mint,0,-.34,.207,.096,.15,.062);
    });
    for(const d of duo){
      const h=move(g,'swing','z',.085,.39,d*1.09,1.05,0,d);
      h.rotation.y=-d*.29; h.scale.x=d;
      add(h,horn([[-.1,-.545,0],[0,0,0],[.68,.78,0],[.87,1.54,0],[.48,2,0],[.07,1.74,0],[.29,1.44,0],[.42,1.61,0]],u=>.34*(1-u)+.044,24,9),purple);
      for(const [x,y,r] of [[.36,.5,.153],[.61,.85,.14],[.79,1.2,.12],[.83,1.56,.102],[.7,1.81,.086],[.45,1.97,.073]]) disc(h,r,.1,pink,x,y,.33-(y-.5)*.14,9);
      hoop(node(h,.27,.33,0,0,0,-.742),0,.358,.064);
    }
    const f=node(g,0,1.53,1.395,0,0,-.11,1.42);
    K.skull(f,1,0,0,0,IVORY,ink);
    oval(f,mint,-.19,.107,.516,.081,.09,.04,8);
    disc(f,.185,.08,ink,.195,.1,.492,12);
    add(f,tube([[-.316,.363,.307],[.042,.218,.491],[.28,.061,.462],[.448,-.028,.161]],.036,8,6),ink);
    add(f,star(.113,.034,4),GOLD,.19,.1,.545);
    add(f,cut(.114,6),GOLD,0,.483,.463,PI/2);
    oval(f,cherry,0,.436,0,.517,.29,.492,14);
    hoop(f,.352,.48,.072,cherry);
    for(const d of duo) oval(f,cherry,-.56,.38+.12*d,0,.22,.097,.1,8,-.49*d);
    add(f,torus(.121,.03,12,5),GOLD,.44,-.114,.179);
    sparks(g,mint,1.13,2.69);
  }],
  castle:['Roseheart Keep',g=>{
    const blush=paint('FF8DAA'),berry=paint('A20E47');
    add(g,lathe([[0,0],[1.36,0],[1.71,.18],[1.76,.41],[1.52,.63],[0,.63]],32),berry);
    hoop(g,.28,1.744,.047);
    rim(g,.49,1.61,.43,IVORY);
    wheel(g,16,1.615,.68,p=>kite(p,wine,0,0,0,.047,.112,.043));
    oval(g,cherry,0,1.33,0,1.49,.96,1.49,18);
    rim(g,.9,1.53,.44,blush);
    for(const y of [.91,1.31]) hoop(g,y,1.53,.079);
    wheel(g,8,1.46,1.27,(p,i)=>{
      const h=i%2?1.21:.81;
      add(p,cyl(.184,.235,h,8),IVORY,0,h/2,0);
      add(p,cyl(.266,.18,.19,8),GOLD,0,h-.065,0);
      add(p,cone(.325,.79,8),berry,0,h+.42,0);
      add(p,rock(.106,0),GOLD,0,h+.84,0);
      add(p,plate([[-.079,0],[-.079,.29],[0,.4],[.079,.29],[.079,0]],.044),wine,0,h-.63,.2);
      kite(p,PINK,0,h-.45,.24,.053,.139,.03);
      kite(p,GOLD,0,-.15,.112,.143,.157,.075);
      const q=node(g,0,1.26,0,0,(i+.5)*PI/4);
      for(const d of duo) add(q,tube([[d*.54,.195,1.35],[d*.204,.488,1.436],[0,.863,1.45]],.064,7,5),GOLD);
      kite(q,PINK,0,.79,1.49,.127,.227,.097);
    });
    const f=node(g,0,1.81,1.65);
    wings(node(f,0,0,0,0,0,0,.82),GOLD,blush);
    add(f,heart(.67,.18),GOLD,0,0,.15);
    add(f,heart(.555,.16),berry,0,0,.303);
    add(move(f,'bob','y',.05,.7,0,0,.49),heart(.4,.13),PINK);
    add(g,cyl(.19,.41,.36),GOLD,0,2.36,0);
    const rose=move(g,'spin','y',.085,1,0,2.48);
    K.petals(rose,6,.89,.71,.81,cherry,0,0,-.16);
    K.petals(rose,5,.92,.55,.39,blush,.51,0,-.15);
    oval(rose,PINK,0,.81,0,.25,.32,.25);
  }],
  pharaoh:['Sunwing Diadem',g=>{
    const blue=paint('102375');
    add(g,lathe([[0,0],[1.65,0],[1.65,.15],[1.48,.27],[1.32,.48],[0,.48]],12),blue);
    hoop(g,.14,1.63,.069,GOLD,12);
    add(g,lathe([[1.41,.34],[1.63,.56],[1.63,.7],[1.32,.85],[1.23,1.45],[1.46,2.11],[1.59,2.19],[1.38,2.19],[1.1,1.43],[1.2,.34],[1.41,.34]]),LAPIS);
    for(const [y,r,t] of [[.52,1.61,.095],[.8,1.41,.074],[1.43,1.25,.08],[2.15,1.54,.105]]) hoop(g,y,r,t);
    wheel(g,24,1.33,.79,(p,i)=>{
      add(p,box(.208,.58,.112),i%2?GOLD:TURQ,0,.325,-.025,-.188);
      kite(p,IVORY,0,-.137,.299,.058,.08,.047);
    });
    wheel(g,12,1.39,1.45,(p,i)=>{
      kite(p,i%2?GOLD:TURQ,0,.36,.05,.29,.329,.117);
      point(node(p,0,.7,.1,.37),.383,i%2?.64:.97,GOLD,i%2?LAPIS:cherry);
    });
    const f=node(g,0,1.52,1.62);
    wings(node(f,0,0,0,0,0,0,.895),GOLD,TURQ);
    oval(f,blue,0,0,.15,.47,.65,.25,12);
    for(const d of duo){
      oval(f,TURQ,d*.205,-.108,.325,.197,.465,.133,12,d*-.19);
      add(f,tube([[d*.28,.23,.19],[d*.55,.59,.16],[d*.39,.956,.14]],.063,7,6),GOLD);
    }
    oval(f,GOLD,0,.385,.32,.299,.16,.143);
    oval(f,blue,0,.556,.23,.21,.176,.174);
    const sun=move(f,'bob','y',.091,.53,0,1.39,.32);
    disc(sun,.559,.166,GOLD,0,0,0);
    oval(sun,cherry,0,0,0,.487,.487,.21,16);
    add(sun,star(.33,.08,8,.56),SUN,0,0,.235);
    for(const d of duo) oval(f,SUN,d*.096,.578,.382,.044,.05,.033,7);
    const rays=move(sun,'spin','z',.048,1);
    around(12,a=>kite(rays,GOLD,.628*sin(a),.628*cos(a),0,.076,.173,.07,-a));
  }],
  ice:['Aurora Antlers',g=>{
    const dusk=paint('2947AB');
    add(g,K.flat(lathe([[0,0],[1.39,0],[1.82,.22],[1.59,.46],[1.24,.52],[0,.52]],11)),ICE);
    add(g,lathe([[1.48,.43],[1.16,.7],[1.27,.97],[1.51,1.24],[1.39,1.24],[1.04,.66],[1.48,.43]],22),dusk);
    hoop(g,.48,1.424,.073,CYAN); hoop(g,1.18,1.47,.085,SILVER);
    K.icicles(g,1.466,22,1.16);
    wheel(g,14,1.38,1.14,(p,i,a)=>{
      const h=1.04-.68*cos(a)+.21*(i%2);
      add(p,crystal(.318,h,5),i%2?ICE:K.DEEP,0,0,0,.27);
      kite(p,SNOW,0,.25,.26,.18,.43,.126);
      kite(p,mint,0,.38,.35,.084,.215,.06);
    });
    for(const d of duo){
      const h=node(g,0,0,1.49); h.scale.x=d;
      add(h,horn([[.17,1.18,0],[1.03,1.55,-.23],[1.68,2.17,-.51],[1.9,3,-.7],[1.78,3.56,-.72]],u=>.184*(1-u)+.018,12,7),SNOW);
      for(const [x,y,z,a] of [[.92,1.53,-.2,-.3],[1.52,1.99,-.44,-.38],[1.83,2.66,-.63,.48]])
        add(h,horn([[x,y,z],[x+a*.68,y+.45,z],[x+a,y+.83,z]],u=>.122*(1-u),6,6),SNOW);
    }
    const f=move(g,'spin','z',.046,1,0,2.54,1.745);
    f.scale.setScalar(.84);
    around(6,a=>{
      const h=node(f,0,0,0,0,0,a);
      add(h,box(.153,.891,.11),sea,0,.55,-.076);
      add(h,box(.093,.84,.087),SNOW,0,.55,0);
      for(const d of duo) add(h,box(.085,.4,.086),SNOW,d*.135,.694,.014,0,0,-d*.79);
      kite(h,SNOW,0,.97,0,.1,.177,.09);
    });
    add(f,cut(.489,6),sea,0,0,.045,PI/2);
    add(f,cut(.386,6),mint,0,0,.157,PI/2);
    kite(f,SNOW,0,0,.415,.129,.22,.064);
    sparks(g,SNOW,1.59,3.19,9);
  }],
  dino:['Hatchling Highness',g=>{
    const fern=paint('087649'),lime=paint('91DD30'),jade=paint('13C587');
    add(g,lathe([[0,0],[1.38,0],[1.63,.18],[1.52,.46],[1.31,.64],[0,.64]],14),K.WOOD);
    wheel(g,14,1.14,.48,(p,i)=>{
      for(const q of K.petal(.91,.78,-.4)) add(p,q,i%2?lime:fern,0,0,0,1.59);
    });
    rim(g,.52,1.515,.78,fern);
    for(const y of [.58,1.24]) hoop(g,y,1.49,.104,GOLD);
    wheel(g,10,1.46,1.2,(p,i,a)=>{
      add(p,horn([[0,0,0],[0,.5,.19],[0,1-.39*cos(a),.12]],u=>.284*(1-u),7,6),IVORY);
      kite(p,GOLD,0,-.303,.096,.331,.326,.157);
      kite(p,SUN,0,-.303,.197,.209,.227,.14);
      for(const d of duo) kite(p,lime,d*.36,-.297,.02,.097,.175,.057);
    });
    const h=move(g,'bob','y',.108,.43,0,2.25,.03);
    oval(h,jade,0,-1.038,0,.866,.818,.886,12);
    oval(h,lime,0,-1.146,.632,.535,.527,.391,10);
    oval(h,jade,0,-.12,0,1.15,1.024,1,16);
    oval(h,fern,0,.22,-.497,1.412,1.301,.43,14);
    around(11,(a,i)=>{
      const p=node(h,1.28*sin(a),.22+1.19*cos(a),-.49,0,0,-a);
      add(p,cone(.202,.511,6),i%2?lime:IVORY,0,.13,0);
      kite(p,lime,0,-.18,.27,.153,.231,.067);
      kite(p,lime,0,-.351,-.333,.137,.227,.089);
    });
    for(const d of duo){
      oval(h,ink,d*.576,.074,.8,.224,.292,.138,12);
      oval(h,IVORY,d*.54,.174,.917,.077,.087,.041,8);
      add(h,horn([[d*.56,.4,.49],[d*.779,.767,.732],[d*.852,1.134,.832]],u=>.21*(1-u),7,7),IVORY);
      oval(h,jade,d*.716,-.875,1.02,.308,.21,.252,8);
      for(let i=-1;i<=1;i++) oval(h,IVORY,d*.716+i*.127,-.925,1.219,.057,.096,.085,6);
    }
    oval(h,ink,0,-.506,.913,.617,.246,.364,12);
    oval(h,lime,0,-.321,.974,.72,.337,.426,14);
    for(const d of duo) oval(h,fern,d*.247,-.277,1.367,.063,.079,.034,7);
    add(h,cone(.132,.36,7),IVORY,0,.133,1.217,.58);
    kite(h,SUN,0,.516,.859,.139,.218,.077);
  }],
  lava:['Emberhorn',g=>{
    const coal=paint('301D3D'),red=paint('BD2031'),fire=K.LAVA;
    add(g,K.flat(lathe([[0,0],[1.54,0],[1.78,.19],[1.37,.57],[1.45,1.16],[1.22,1.16],[1.16,.28],[0,.28]],12)),fire);
    wheel(g,12,1.44,0,(p,i)=>{
      add(p,rock(.48,0),coal,0,.274,0,.1,i,0,1,.63,1);
      add(p,plate([[-.353,.49],[-.19,.29],[.327,.43],[.361,1.19],[0,1.58],[-.325,1.14]],.19),coal);
      const h=node(p,0,1,0,.29);
      add(h,crystal(.344,i%2?1.07:1.64,5),red);
      add(h,crystal(.228,i%2?.88:1.36,5),coal,0,0,.156);
      kite(p,fire,0,.978,.143,.135,.44,.083);
      kite(p,SUN,0,.904,.208,.059,.221,.049);
    });
    for(const d of duo){
      const p=node(g,0,0,.52); p.scale.x=d;
      const path=[[1.23,1.18,0],[1.973,1.92,0],[2.081,2.732,-.11],[1.747,3.482,-.21],[1.835,3.98,-.24]];
      add(p,horn(path,u=>.433*(1-u),16,8),coal);
      for(const [x,y,r,a] of [[1.61,1.496,.379,-.82],[1.95,1.866,.31,-.48],[2.103,2.35,.249,-.09]])
        add(node(p,x,y,-.03,0,0,a),torus(r,.055,12,5),fire,0,0,0,PI/2);
      const f=node(g,0,0,1.762); f.scale.x=d;
      add(f,plate([[0,.54],[.85,.901],[1.415,1.98],[.97,1.685],[.52,1.788],[0,1.39]],.22,.042),coal);
      add(f,plate([[.117,1.2],[1.03,1.54],[.64,1.041],[.301,.922]],.07),SUN,0,0,.191);
      add(f,plate([[0,1.245],[.989,1.742],[1.408,2.113],[1.189,1.586],[0,1.057]],.122),red,0,0,.25);
    }
    kite(g,GOLD,0,1.53,2.082,.279,.644,.133);
    kite(g,fire,0,1.53,2.183,.179,.443,.128);
    kite(g,SUN,0,1.53,2.277,.081,.273,.075);
    const h=move(g,'bob','y',.152,.63,0,1.14);
    around(7,(a,i)=>add(h,horn([[.59*sin(a),0,.59*cos(a)],[.708*sin(a+.52),.96,.708*cos(a+.52)],[.59*sin(a+.81),1.44+.52*sin(a*3),.59*cos(a+.81)]],u=>.398*(1-u),7,6),i%2?SUN:fire));
    add(h,horn([[0,0,0],[-.232,1,0],[.16,1.94,0],[-.049,2.748,0]],u=>.611*(1-u),12,8),SUN);
    sparks(g,SUN,1.49,3.46,11);
  }],
  space:['Saturn Moonrise',g=>{
    const plum=paint('501D96'),violet=K.VIOLET;
    add(g,lathe([[0,0],[1.36,0],[1.54,.128],[1.38,.23],[.77,.33],[.43,.54],[1.31,.821],[0,.821]]),NIGHT);
    hoop(g,.13,1.493,.051,violet);
    hoop(g,.385,.742,.051,CYAN);
    rim(g,.75,1.51,.58,plum);
    for(const y of [.78,1.31]) hoop(g,y,1.5,.069,GOLD);
    wheel(g,10,1.412,1.215,(p,i,a)=>{
      const k=1.19-.581*cos(a)+.236*(i%2);
      const q=node(p,0,0,0,.244);
      add(q,plate([[-.462,0],[-.158,k*.54],[0,k],[.158,k*.54],[.462,0]],.161,.035),NIGHT);
      kite(q,i%2?PINK:CYAN,0,k*.324,.114,.136,k*.312,.088);
      if(i) add(q,star(.188,.092),GOLD,0,k,.021);
      add(p,star(.168,.084,4),i%2?CYAN:PINK,0,-.194,.128);
      for(const d of duo) kite(p,GOLD,d*.282,-.194,.083,.048,.075,.041);
    });
    add(g,K.moon(.861,.234),GOLD,0,1.671,1.658,0,0,1.39);
    add(g,K.moon(.729,.104),SUN,0,1.665,1.835,0,0,1.39);
    add(move(g,'swing','z',.18,.45,0,2.116,1.984),star(.292,.106),CYAN);
    const h=move(g,'bob','y',.115,.41,0,3.28,.222);
    const p=node(h,0,0,0,.22,0,.36);
    add(p,ball(.871,20),plum);
    for(const [y,r,t,c] of [[.38,.771,.094,violet],[.179,.843,.042,CYAN],[-.42,.726,.102,violet]]) hoop(p,y,r,t,c);
    hoop(p,0,1.315,.077,CYAN,36); hoop(p,0,1.564,.034,violet,36);
    const sat=move(p,'spin','y',.114,1);
    add(sat,ball(.177,9),SUN,1.32,0,0);
    add(sat,rock(.122),SUN,-1.564,0,0);
    sparks(g,CYAN,1.883,3.348,9);
  }]
};

