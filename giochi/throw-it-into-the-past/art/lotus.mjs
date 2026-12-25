import * as K from './kit.mjs';
const { PI, sin, cos, add, node, move, around, ball, box, cyl, cone, torus, octa, lathe, tube, horn, extrude, shape, petal, rock, flat, paint, GOLD, IVORY, TURQ, CYAN, SUN, RUBY, SNOW, LIGHT, LAVA, PINK, ICE, LIME } = K;
const INK = paint('191735'), JADE = paint('05877B'), ROSE = paint('F33578'), BLUSH = paint('FFA2BC'), PEACH = paint('FF824E'), WINE = paint('832139'), SEA = paint('105392');
const plate = (p,t,b=.015) => extrude(shape(p),t,b);
const hoop = (g,y,r,t,c=GOLD,n=24) => add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const oval = (g,c,x,y,z,w,h,d,n=10) => add(g,ball(1,n),c,x,y,z,0,0,0,w,h,d);
const spark = (g,c,x,y,z,r) => add(g,octa(r),c,x,y,z,0,0,0,.68,1.5,.68);
const drop = (g,c,y,r) => add(g,flat(lathe([[0,-.78],[.65,-.51],[.83,.06],[.61,.63],[0,1.76]],9)),c,0,y,0,0,0,0,r);
function eyes(g,x,y,z,r,c=INK,l=LIGHT) {
  for(const d of [-1,1]){
    oval(g,c,d*x,y,z,r,r*1.24,r*.65,8);
    oval(g,l,d*x-r*.25,y+r*.45,z+r*.58,r*.31,r*.36,r*.19,6);
  }
}
// Il lato concavo guarda il centro. Le punte esterne portano una goccia di rugiada.
function bloom(g,y,s,colors,n=7,open=1.43,dew=GOLD,z=0){
  const f=node(g,0,y,z,-.12,0,0,s);
  colors.forEach((c,j)=>{
    const l=[1.53,1.33,1.06][j], t=open-j*.37, k=n-(j===2?1:0), p=petal(l,7.5/k*(1-j*.09),-.23,-.21,.073);
    around(k,a=>{
      const h=node(f,0,j*.085,0,0,a), b=node(h,0,0,.09+j*.045,t);
      for(const q of p)add(b,q,c);
      if(j===1&&dew){
        add(b,octa(.097),dew,0,.742,-.108,-.3,0,0,1,2.79,.44);
        add(b,octa(.044),dew,0,1.054,-.212);
      }
      if(!j&&dew) add(b,octa(.074),dew,0,l,-.23*l-.1,0,0,0,1,1.52,1);
    },j===1?0:PI/k);
  });
  return f;
}
function pollen(f,c=SUN){
  around(8,(a,i)=>{
    const h=node(f,0,.41,0,0,a), y=.61+.13*(i%2);
    add(h,cyl(.018,.033,y,5),GOLD,0,y/2,.32,.36);
    add(h,rock(.087,0),c,0,y,.32+y*.18);
  });
  return move(f,'bob','y',.085,.63,0,1.33,0);
}
function dust(g,y,r,c,n=7){
  const h=move(g,'spin','y',.062,0,0,y,0);
  around(n,(a,i)=>spark(h,c,r*cos(a),.42*sin(3*a),r*sin(a),.06+.022*(i%3)));
}
export const lotus = {
  base:['Light Lotus',g=>{
    add(g,lathe([[0,0],[.55,0],[.785,.15],[.51,.273],[.21,.42],[0,.42]],10),JADE);
    around(8,a=>{
      const h=node(g,0,.17,0,0,a);
      add(h,octa(1),TURQ,0,0,.635,-.115,0,0,.364,.128,.591);
    });
    const f=bloom(g,.33,1,[ROSE,BLUSH],6,1.47,SUN);
    around(6,a=>spark(f,IVORY,.37*sin(a),.86,.37*cos(a),.14));
    const h=move(f,'bob','y',.11,.62);
    drop(h,SUN,1.34,.47);
    around(3,a=>spark(h,LIGHT,.322*sin(a),1.439,.322*cos(a),.139));
  }],
  grandpa:['Ticktock Nectar',g=>{
    const green=paint('09323E');
    for(const d of [-1,1]){
      oval(g,GOLD,d*.67,.16,0,.25,.16,.39,8);
      const h=node(g,d*.98,.98,0,0,0,-d*.32);
      add(h,torus(.265,.066,16,5),GOLD,0,.11,0);
      add(h,torus(.265,.066,16,5),GOLD,0,.62,0);
    }
    add(g,lathe([[0,.21],[1,.21],[1.09,.29],[1,.4],[.85,.46],[.75,1.21],[1,1.52],[1.1,1.65],[0,1.65]],24),green);
    add(g,cyl(.76,1.06,.171,24),GOLD,0,1.716);
    add(g,cyl(.689,.731,.082,22),WINE,0,1.818);
    for(const [y,r] of [[.32,1.05],[.48,.85],[1.48,.96],[1.64,1.1]])hoop(g,y,r,.047);
    around(12,a=>add(g,octa(.113),GOLD,.81*sin(a),.95,.81*cos(a),0,a,0,.8,3.55,.7));
    for(const a of [0,PI]){
      const h=node(g,0,.99,0,0,a);
      add(h,cyl(.68,.68,.26,24),GOLD,0,0,.84,PI/2);
      add(h,cyl(.593,.593,.08,24),IVORY,0,0,.99,PI/2);
      around(12,(b,i)=>add(h,box(.053,i%3?.09:.16,.04),WINE,.48*sin(b),.48*cos(b),1.05,0,0,-b));
      for(const [v,l,t] of [[.028,.39,-.93],[.004,.28,.78]])add(move(h,'spin','z',-v,0,0,0,1.1+(l>.3?.045:0)),box(.055,l,.04),green,-sin(t)*l/2,cos(t)*l/2,0,0,0,t);
      add(h,K.cut(.103),WINE,0,0,1.18,PI/2);
    }
    const f=bloom(g,1.833,1,[WINE,PEACH,IVORY]);
    const nectar=pollen(f);
    drop(nectar,SUN,.115,.43);
    around(4,a=>spark(nectar,IVORY,.325*sin(a),.128,.325*cos(a),.103));
    hoop(nectar,-.154,.331,.035,IVORY,16);
    dust(g,3.26,.79,SUN);
  }],
  pirate:['Pearl Buccaneer',g=>{
    const coral=paint('F03B47'), foam=paint('46FFE5');
    add(g,lathe([[0,0],[1.28,0],[1.46,.13],[1.37,.27],[0,.35]],20),SEA);
    hoop(g,.19,1.38,.048,TURQ);
    around(8,(a,i)=>{
      const h=node(g,0,0,0,0,a), up=i===2||i===6;
      const path=up?[[0,.65,.52],[0,.47,1.2],[0,.7,1.74],[0,1.27,1.77],[0,1.36,1.49],[0,1.16,1.48]]:[[0,.8,.38],[0,.42,.96],[.24,.4,1.46],[.44,.62,1.53],[.52,.69,1.36]];
      add(h,horn(path,u=>.31*(1-u)+.045,12,6),coral);
      for(const [x,y,z] of up?[[0,1.22,1.87],[0,.963,1.954],[0,.7,1.925]]:[[.09,.535,1.304],[.204,.534,1.449],[.328,.589,1.527]])
        add(h,rock(.079,0),BLUSH,x,y,z);
    },0);
    oval(g,coral,0,1.05,0,1,.93,.93,13);
    oval(g,INK,-.39,1.1,.855,.214,.255,.117);
    oval(g,IVORY,-.44,1.19,.953,.069,.079,.04,7);
    add(g,tube([[-.86,1.52,.16],[-.33,1.43,.76],[.37,1.13,.892],[.88,.86,.43]],.056,10,6),INK);
    oval(g,INK,.384,1.11,.86,.282,.25,.115);
    K.skull(g,.334,.39,1.12,.979,IVORY,INK);
    add(g,torus(.13,.044,13,5),GOLD,0,.845,.942);
    add(g,cyl(.763,.908,.22,20),INK,0,1.574);
    hoop(g,1.514,.903,.047,GOLD);
    hoop(g,1.687,.781,.055,GOLD);
    around(12,a=>add(g,octa(.064),GOLD,.84*sin(a),1.601,.84*cos(a)));
    for(const d of [-1,1])add(g,torus(.144,.047,12,5),GOLD,d*.949,.967,.335);
    const f=bloom(g,1.66,.99,[SEA,TURQ,foam],7,1.52);
    const pearl=pollen(f,CYAN);
    oval(pearl,IVORY,0,.21,0,.467,.467,.467,12);
    oval(pearl,LIGHT,-.122,.365,.406,.134,.126,.054,8);
    dust(g,3.22,1.13,CYAN);
  }],
  castle:['Ruby Rose Keep',g=>{
    const stone=paint('B6A0DD'), roof=paint('53217D'), red=paint('D50F3B');
    add(g,cyl(1.13,1.3,.26,12),roof,0,.13);
    hoop(g,.22,1.18,.058,GOLD,12);
    add(g,cyl(1.03,1.12,.93,12),stone,0,.69);
    add(g,cyl(1.21,1.05,.23,12),roof,0,1.18);
    hoop(g,1.28,1.19,.056,GOLD,12);
    around(12,a=>{
      const h=node(g,0,0,0,0,a);
      add(h,box(.31,.23,.19),stone,0,1.39,1.09);
      add(h,octa(.078),GOLD,0,1.39,1.2);
    });
    around(2,a=>{
      const h=node(g,0,0,0,0,a);
      for(const [r,c,z] of [[.445,GOLD,1.08],[.36,roof,1.14],[.245,PINK,1.2]]){
        add(h,plate([[-r,.29],[r,.29],[r,.65],[.69*r,.84],[0,.65+r],[-.69*r,.84],[-r,.65]],.084),c,0,0,z);
      }
      add(h,octa(.14),GOLD,0,.58,1.265,0,0,0,.76,1.53,.31);
    });
    around(6,a=>{
      const b=node(g,0,.723,0,0,a);
      add(b,octa(.154),roof,0,0,1.06,0,0,0,1,2.394,.54);
      add(b,octa(.088),PINK,0,0,1.134,0,0,0,1,2.629,.48);
    },PI/6);
    for(const d of [-1,1]){
      const h=node(g,d*1.24,0,-.49);
      add(h,cyl(.31,.46,1.92,10),stone,0,1);
      add(h,cyl(.49,.49,.25,10),roof,0,.19);
      add(h,cyl(.454,.31,.25,10),GOLD,0,1.93);
      around(5,a=>{
        const b=node(h,0,1.5,0,0,a);
        add(b,octa(.133),roof,0,0,.35,0,0,0,1,2.34,.49);
        add(b,octa(.073),PINK,0,0,.402,0,0,0,1,2.55,.47);
      });
      for(let i=0;i<3;i++)add(h,cone(.53-i*.125,.86-i*.06,10),roof,0,2.45+i*.26);
      add(h,rock(.1,0),GOLD,0,3.31);
      add(h,cyl(.026,.035,.58,6),GOLD,0,3.53);
      const flag=move(h,'swing','y',.4,.47,0,3.8,0);
      add(flag,plate([[0,0],[d*.73,-.12],[d*.49,-.24],[d*.63,-.41],[0,-.32]],.045),red);
      add(flag,octa(.096),GOLD,d*.23,-.189,.035);
    }
    const f=bloom(g,1.43,.95,[red,ROSE,BLUSH],7,1.35,GOLD,.15);
    const h=move(f,'spin','y',.12,0,0,1.78,0);
    add(h,K.cut(.55),RUBY,0,.04,0,0,0,0,1,1.45,1);
    hoop(h,.136,.56,.049);
    around(6,a=>{
      const b=node(h,0,0,0,0,a);
      add(b,octa(.18),GOLD,0,.3,.53,.14,0,0,1,2,.34);
      spark(b,PINK,0,.69,.58,.085);
    });
    spark(h,PINK,0,.72,0,.225);
  }],
  pharaoh:['Dawn Scarab',g=>{
    const blue=paint('172998'), scarlet=paint('E53736');
    add(g,lathe([[0,0],[1.14,0],[1.14,.14],[.91,.29],[.68,.34],[.44,.96],[.75,1.24],[0,1.26]],12),GOLD);
    add(g,cyl(.96,1.1,.133,12),blue,0,.211);
    for(const [r,y] of [[.62,.49],[.55,.71],[.67,1.17]])hoop(g,y,r,.077,blue,12);
    around(12,a=>add(g,octa(.081),TURQ,1.042*sin(a),.204,1.042*cos(a),0,a));
    for(const d of [-1,1]){
      const h=node(g,0,.84,0,0,d===1?0:PI);
      add(h,plate([[.12,.14],[.79,.49],[1.42,1.02],[2.05,1.72],[1.88,1.06],[1.48,.64],[.76,.19],[.24,-.05]],.272,.037),GOLD);
      for(let i=0;i<6;i++){
        const x=.52+i*.231,y=.217+i*.102+.02*i*i;
        const b=node(h,x,y,0,0,0,.49+i*.036);
        add(b,plate([[-.151,0],[.151,0],[.148,-.58],[0,-.85],[-.126,-.61]],.143),GOLD);
        for(const z of [-.097,.097])add(b,plate([[-.111,-.06],[.11,-.06],[.099,-.55],[0,-.742],[-.094,-.55]],.036,0),i%2?blue:TURQ,0,0,z);
      }
      for(const z of [-.181,.181])add(h,tube([[.32,.165,z],[1.16,.657,z],[1.65,1.058,z],[1.97,1.553,z]],.051,8,5),scarlet);
      const b=node(g,0,.97,0,0,d===1?0:PI);
      oval(b,blue,0,0,.618,.467,.575,.22);
      oval(b,GOLD,0,.416,.719,.277,.251,.18);
      for(const m of [-1,1]){
        oval(b,TURQ,m*.184,-.065,.785,.158,.363,.103).rotation.z=-m*.24;
        add(b,horn([[m*.34,.14,.73],[m*.46,.46,.69],[m*.255,.696,.68],[0,.78,.68]],u=>.061*(1-u*.63),6,5),GOLD);
      }
      oval(b,scarlet,0,.766,.72,.199,.199,.134,8);
    }
    const f=bloom(g,1.47,.92,[blue,TURQ,IVORY],8,1.4);
    const h=move(f,'bob','y',.095,.48,0,1.94,0);
    add(h,cyl(.548,.548,.19,24),SUN,0,0,0,PI/2);
    add(h,torus(.565,.061,24,6),GOLD);
    for(const z of [-.121,.121])add(h,K.star(.347,.034,4,.39),IVORY,0,0,z);
    const rays=move(h,'spin','z',.036,0);
    around(12,(a,i)=>add(rays,octa(.105),i%2?GOLD:SUN,.746*sin(a),.746*cos(a),0,0,0,-a,.78,i%2?2.11:1.33,.55));
  }],
  ice:['Snow Swan',g=>{
    const blue=paint('4775ED'), mauve=paint('ABA1FF');
    add(g,flat(lathe([[0,.04],[1.25,.04],[1.46,.18],[1.33,.38],[0,.4]],11)),ICE);
    add(g,cyl(1.31,1.41,.12,11),SNOW,0,.376);
    add(g,cyl(1.691,1.784,.16,18),blue,0,.08);
    hoop(g,.185,1.621,.047,ICE);
    around(12,a=>add(g,octa(.088),LIGHT,1.712*sin(a),.133,1.712*cos(a),0,a,0,1.322,.668,.854));
    oval(g,SNOW,0,.88,0,1.22,.691,1.09,16);
    for(const d of [-1,1]){
      const h=node(g,d*.66,.75,0,0,0,-d*.74);
      for(let i=0;i<6;i++){
        const b=node(h,0,0,.51-i*.13,-.21-i*.132,0,d*.093*i);
        add(b,K.crystal(.245,1.08+.186*i,5),i%2?SNOW:ICE);
      }
    }
    around(9,a=>{
      const h=node(g,0,.751,0,0,a);
      add(h,K.crystal(.173,.562,5),ICE,0,-.28,1.013,.544);
    });
    const neck=node(g,-.64,0,.54,0,-.57);
    add(neck,horn([[0,.7,0],[0,1.06,.71],[0,1.54,.97],[0,2.47,.78],[0,2.81,1.05]],u=>.41-.23*sin(1.93*u),17,9),SNOW);
    oval(neck,SNOW,0,2.77,1.176,.346,.32,.395,13);
    eyes(neck,.209,2.8,1.447,.084);
    add(neck,cone(.172,.48,8),GOLD,0,2.65,1.685,1.34,0,0,1,1,.68);
    hoop(node(neck,0,2.326,.81),0,.205,.044);
    spark(neck,blue,0,2.237,1.033,.115);
    hoop(node(neck,0,3,1.09),0,.224,.046);
    around(5,a=>spark(neck,GOLD,.184*sin(a),3.097,1.09+.184*cos(a),.108));
    const f=bloom(g,1.37,.844,[blue,mauve,ICE],7,1.34,LIGHT);
    const h=move(f,'bob','y',.094,.5,0,2.13,0), snow=move(h,'spin','z',.05,0);
    around(6,a=>{
      const b=node(snow,0,0,0,0,0,a);
      add(b,box(.079,1,.085),LIGHT,0,.42);
      for(const d of [-1,1])add(b,box(.077,.383,.08),LIGHT,d*.113,.62,0,0,0,-d*.721);
      spark(b,ICE,0,.91,0,.108);
    });
    add(snow,K.cut(.332,6),blue,0,0,0,PI/2);
    spark(snow,LIGHT,0,0,.2,.152);
    dust(g,2.87,1.3,LIGHT);
  }],
  dino:['Sproutasaurus',g=>{
    const leaf=paint('148442'), shell=paint('FFE1A1'), melon=paint('FFAD16');
    add(g,lathe([[0,0],[.86,0],[1.03,.15],[.96,.28],[0,.34]],14),leaf);
    around(9,(a,i)=>{
      const h=node(g,0,.23,0,0,a);
      for(const p of petal(1.44,.69,.207,-.17))add(h,p,i%2?LIME:leaf,0,0,.15,1.202);
    });
    const egg=node(g); egg.scale.y=.807;
    add(egg,lathe([[0,.16],[.62,.23],[.95,.64],[1.008,1.04],[.96,1.27],[0,1.27]],16),shell);
    around(12,(a,i)=>{
      const h=node(egg,0,0,0,0,a);
      add(h,plate([[-.28,1.21],[.28,1.21],[.06,1.51+i%3*.091]],.13,0),shell,0,0,.92);
      add(h,rock(.119+i%3*.052,0),melon,0,.79+.196*sin(4*a),.968,.17,0,0,1,1.28,.5);
    });
    add(g,cyl(.49,.679,.277,12),leaf,0,1.157);
    const f=bloom(g,1.257,1.09,[WINE,PEACH,melon],8,1.59,SUN);
    const h=move(g,'swing','z',.121,.39,0,1.57,0);
    add(h,horn([[0,0,0],[.035,.69,-.117],[.251,1.28,-.14],[.183,1.69,0]],u=>.451-.148*sin(PI*u),10,9),LIME);
    for(let i=0;i<5;i++)add(h,rock(.193,0),leaf,.18,1.04+i*.26,-.429-i*.068,0,0,0,1,1.16,1.63);
    const b=node(h,.171,1.84,0,0,-.34,.086);
    oval(b,LIME,0,0,0,.72,.663,.68,16);
    oval(b,shell,0,-.272,.511,.618,.346,.485,12);
    eyes(b,.342,.081,.553,.175);
    for(const d of [-1,1]){
      oval(b,leaf,d*.181,-.137,.934,.047,.056,.035,7);
      oval(b,PEACH,d*.536,-.107,.512,.101,.063,.044,7);
      add(b,horn([[d*.36,.41,0],[d*.572,.627,-.12],[d*.634,.855,-.33]],u=>.162*(1-u),6,6),shell);
      oval(h,LIME,d*.387,.522,.253,.201,.243,.52,9).rotation.y=d*.428;
      for(let j=-1;j<=1;j++)add(h,rock(.068,0),shell,d*.578+j*.116,.605,.725);
    }
    for(let i=0;i<3;i++)spark(b,shell,.134*(i-1),.361+i%2*.094,.552-i%2*.062,.063);
    add(b,tube([[-.27,-.334,.932],[0,-.418,.951],[.27,-.334,.932]],.022,6,4),INK);
    dust(g,2.89,1.121,SUN,9);
  }],
  lava:['Firebird Bloom',g=>{
    const coal=paint('38213D'), fire=paint('E62419');
    add(g,flat(lathe([[0,0],[1.423,0],[1.437,.19],[1.1,.39],[.79,1.21],[0,1.25]],12)),LAVA);
    around(12,(a,i)=>{
      const h=node(g,0,0,0,0,a);
      add(h,cyl(.186,.399,1.04+i%3*.06,5),coal,0,.709,1.069,-.39);
      add(h,rock(.28,0),coal,.19,.232,1.388,0,0,.42,1,.75,1);
      add(h,octa(.095),LAVA,0,.632,1.376,-.51,0,.095,1,2.27,1);
    });
    const f=bloom(g,1.17,.97,[coal,fire,LAVA],8,1.509,SUN);
    const h=move(f,'bob','y',.094,.45,0,1.27,0);
    oval(h,fire,0,.245,0,.43,.748,.394);
    drop(node(h,0,.055,.311),SUN,0,.315);
    oval(h,fire,0,.964,0,.409,.409,.405,12);
    for(const d of [-1,1]){
      const w=move(h,'flap','z',d*.182,.54,d*.265,.433,0);
      for(let i=0;i<5;i++){
        const b=node(w,0,0,0,0,0,-d*(.649+.252*i));
        const l=2.13-i*.251;
        for(const p of petal(l,.547,-.131,-.08))add(b,p,i%2?LAVA:fire);
        add(b,octa(.122),SUN,0,l*.709,-.07,-.269,0,0,1,l*1.93,.49);
      }
      oval(w,fire,d*.398,.112,0,.54,.32,.162).rotation.z=d*.521;
      add(w,rock(.18,0),SUN,d*.543,.185,.138);
      add(h,horn([[d*.11,1.139,0],[d*.211,1.417,-.137],[d*.378,1.683,-.296]],u=>.152*(1-u),6,5),LAVA);
    }
    eyes(h,.208,.997,.337,.084,coal,SUN);
    add(h,octa(.155),SUN,0,.89,.435,0,0,0,.93,1,1.42);
    spark(h,SUN,0,1.226,.3,.105);
    around(10,a=>spark(h,SUN,1.52*sin(a),-.382+.34*sin(3*a),1.52*cos(a),.089));
    around(6,a=>{
      const b=node(g,0,0,0,0,a+PI/12);
      oval(b,LAVA,0,.107,1.63,.246,.099,.331,7);
      add(b,horn([[0,1.149,.638],[0,.944,1.123],[0,.538,1.414],[0,.321,1.543],[0,.173,1.724]],u=>.122+.049*sin(u*8),8,6),LAVA);
    });
  }],
  space:['Moonbeam Garden',g=>{
    const violet=paint('7338EC'), dusk=paint('251663'), lilac=paint('BD69FF');
    add(g,lathe([[0,0],[1.09,0],[1.221,.126],[1.09,.257],[.607,.347],[.454,.52],[0,.6]],24),dusk);
    hoop(g,.151,1.168,.041,CYAN);
    around(12,a=>spark(g,lilac,1.065*sin(a),.251,1.065*cos(a),.074));
    const moon=node(g,-.178,1.98,-.48,0,0,-.284);
    const arc=Array.from({length:21},(_,i)=>PI*(i-10)*.071);
    const edge=(t,r)=>[-r*cos(t),r*sin(t)];
    add(moon,plate([...arc.map(t=>edge(t,1.792)),...arc.slice(1,-1).reverse().map(t=>edge(t,1.034+.758*(t/2.23)**2))],.314,.044),GOLD);
    for(const z of [-.212,.212]){
      for(let i=-2;i<=2;i++){
        const t=i*.475;
        add(moon,K.star(i%2?.126:.188,.055,4),i%2?LIGHT:dusk,-1.466*cos(t),1.466*sin(t),z,0,0,t);
      }
    }
    const chain=move(moon,'swing','z',.23,.39,1.053,1.403,0);
    add(chain,cyl(.022,.022,.537,6),LIGHT,0,-.254);
    add(chain,K.star(.226,.095),LIGHT,0,-.64);
    const f=bloom(g,.505,.966,[dusk,violet,lilac],7,1.426,PINK,.262);
    const h=move(f,'bob','y',.105,.44,0,1.84,0);
    oval(h,PINK,0,0,0,.568,.568,.568,16);
    oval(h,LIGHT,-.165,.18,.478,.124,.118,.08,8);
    const b=node(h,0,0,0,.173,0,.399);
    hoop(b,0,.859,.057,CYAN);
    hoop(b,0,1.047,.025,LIGHT);
    const orbit=move(b,'spin','y',.102,0);
    orbit.rotation.y=1.05;
    add(orbit,K.star(.212,.085),GOLD,.859,0,0);
    add(orbit,rock(.137),LIGHT,-.859,0,0);
    dust(g,2.662,1.3,CYAN,8);
  }]
};
