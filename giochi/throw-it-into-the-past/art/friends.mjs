import * as THREE from 'three';
import * as K from './kit.mjs';
const {PI, sin, cos, add, node, move, around, ball, box, cone, cyl, torus, lathe, horn, tube, shape, extrude, star, gear, paint, glow, GOLD, IVORY, SNOW, CYAN, SUN, RED, TURQ, LAPIS} = K;
const sides = [-1,1], H = PI/2, ink = paint('20183C'), blush = paint('FF8196'), frost = paint('67CDFF');
const oval = (g,c,x,y,z,w,h=w,l=w,n=10,rz=0,rx=0,ry=0) => add(g,ball(1,n),c,x,y,z,rx,ry,rz,w,h,l);
const plate = (p,d,b=.02) => extrude(shape(p),d,b);
const disc = (g,c,x,y,z,r,h,n=20) => add(g,cyl(r,r,h,n),c,x,y,z,H);
const wag = (g,y,z) => move(g,'swing','y',.36,1.1,0,y,z);
function eyes(g,x,y,z,r,white=SNOW,angle=.42){
  for(const d of sides){
    const e=node(g,d*x,y,z,0,d*angle);
    oval(e,white,0,0,0,r*1.19,r*1.32,r*.58,12);
    oval(e,ink,-d*r*.07,0,r*.27,r,r*1.12,r*.55,12);
    oval(e,white,-r*.31,r*.43,r*.74,r*.28,r*.28,r*.13,7);
    oval(e,white,r*.39,-r*.37,r*.74,r*.13,r*.13,r*.09,6);
  }
}
function smile(g,y,z,w){
  add(g,tube([[-w,y,z-.03],[0,y-w*.4,z],[w,y,z-.03]],w*.13,8,5),ink);
}
function dial(g,r,white=IVORY){
  const f=node(g,0,0,0,0,0,0,r);
  disc(f,GOLD,0,0,0,1,.27,32);
  disc(f,white,0,0,.13,.87,.1,32);
  around(12,(a,i)=>add(f,box(.07,i%3?.13:.22,.05),ink,.7*sin(a),.7*cos(a),.19,0,0,-a));
  for(const [a,l,z] of [[1,.48,.23],[-.8,.63,.26]]) add(node(f,0,0,z,0,0,a),box(.095,l,.061),ink,0,l/2);
  disc(f,GOLD,0,0,.3,.12,.12,12);
}
function bird(g,viking){
  const c=viking?paint('4746A1'):RED, trim=viking?CYAN:paint('21D6CF');
  oval(g,c,0,1,-.12,.81,.89,.83,16);
  oval(g,viking?trim:IVORY,0,.92,.38,.59,.69,.4,14);
  oval(g,c,0,1.92,.21,1.02,.95,.93,16);
  eyes(g,.5,1.96,.99,.273,IVORY);
  add(g,horn([[0,1.93,1.07],[0,1.85,1.38],[0,1.58,1.53],[0,1.43,1.49]],u=>.34*(1-u*u),10,12),GOLD);
  const t=move(g,'swing','x',.23,1,0,.88,-.49);
  for(let i=-1;i<=1;i++) oval(t,trim,i*.27,-.19,-.65,.22,.14,i?.77:1.04,10,0,-.27,-i*.37);
  for(const d of sides){
    for(let i=-1;i<=1;i++) oval(g,GOLD,d*.35+i*.12,.145,.17,.109,.145,.29,8,0,0,i*.17);
    const a=node(g,d*.63,1.22,-.08,.32,d*.36,-d*.32);
    for(let i=0;i<4;i++) oval(a,trim,d*(.22+i*.12),-.13+i*.14,-.56,.155,.16,.74+i*.07,10,0,i*.14);
    oval(a,c,d*.23,.01,-.04,.36,.51,.63,12);
    if(viking){
      add(g,horn([[d*.78,2.52,.14],[d*1.21,2.59,.1],[d*1.44,2.94,.04],[d*1.39,3.32,-.06]],u=>.229*(1-u*u),10),IVORY);
      const rune=node(g,d*.56,2.55,1.063,0,d*.58);
      add(rune,plate([[0,-.188],[.115,0],[0,.188],[-.115,0]],.065,.009),trim);
    }
  }
  if(viking){
    add(g,lathe([[0,2.4],[1.025,2.4],[.98,2.64],[.74,2.92],[.36,3.08],[0,3.13]],20),ink,0,0,.21);
    for(const y of [2.39,2.71]) add(g,torus(y<2.5?1.01:.93,.066,24,6),GOLD,0,y,.21,H);
    add(g,plate([[0,-.36],[.19,0],[0,.42],[-.19,0]],.12),GOLD,0,2.58,1.22);
    add(g,plate([[0,-.17],[.08,0],[0,.19],[-.08,0]],.05),trim,0,2.58,1.3);
  }else{
    const hat=node(g,0,2.47,.16,-.09,0,-.1);
    oval(hat,ink,0,.15,0,1,.58,.86,16);
    oval(hat,ink,0,0,0,1.38,.15,1.04,16);
    const p=[[-1.3,.12],[-.78,.22],[-.34,.69],[0,.76],[.34,.69],[.78,.22],[1.3,.12],[.93,-.08],[0,-.16],[-.93,-.08]];
    add(hat,plate(p,.14,.045),ink,0,0,.83);
    add(hat,tube(p.slice(0,7).map(([x,y])=>[x,y,.925]),.045,22,6),GOLD);
    oval(hat,IVORY,0,.33,.95,.23,.2,.08);
    add(hat,box(.24,.13,.11),IVORY,0,.15,.96);
    for(const d of sides) oval(hat,ink,d*.094,.33,1.02,.06,.07,.03,7);
  }
}

export const friends = {
  pal_ticktock: ['',g=>{
    const c=paint('C18B64');
    oval(g,c,0,.84,-.13,.76,.8,.68,14);
    oval(g,c,0,1.86,.16,1.04,.91,.91,16);
    for(const d of sides){
      const e=node(g,d*.9,2.58,-.04,0,d*.32);
      oval(e,GOLD,0,0,0,.76,.77,.27,16);
      oval(e,blush,0,0,.105,.61,.62,.22,14);
      oval(g,blush,d*.71,1.63,.82,.17,.081,.08);
      oval(g,c,d*.69,.88,.24,.2,.34,.22,10,-d*.43);
      oval(g,IVORY,d*.45,.21,.21,.32,.21,.42);
      oval(g,IVORY,d*.154,1.56,1.018,.232,.194,.187);
      add(g,torus(.211,.067,16,6),GOLD,d*.21,1.27,-1.03);
    }
    eyes(g,.48,1.96,.936,.246,IVORY);
    oval(g,ink,0,1.71,1.183,.146,.109,.088);
    add(g,box(.14,.14,.42),GOLD,0,1.19,-.86);
    dial(node(g,0,.69,.59),.475);
    const t=wag(g,.61,-.54);
    add(t,tube([[0,0,0],[.53,-.21,-.62],[1.22,.06,-.77],[1.5,.74,-.58],[1.12,.91,-.55],[1.08,.6,-.55]],.079,22),blush);
  }],
  pal_parrot: ['',g=>bird(g,false)],
  pal_dragonet: ['',g=>{
    const c=paint('9095BB'), plume=paint('BB4A82');
    oval(g,c,0,.95,-.16,.81,.89,.86,14);
    oval(g,IVORY,0,.88,.34,.58,.66,.42);
    oval(g,c,0,1.98,.22,1.1,.96,.96,16);
    oval(g,c,0,1.63,1.07,.68,.39,.49,14);
    eyes(g,.565,2.102,.985,.257,IVORY);
    smile(g,1.548,1.551,.29);
    for(const d of sides){
      oval(g,ink,d*.235,1.786,1.488,.065,.082,.04,8);
      add(g,horn([[d*.67,2.52,.07],[d*.89,2.94,-.1],[d*.91,3.36,-.43]],u=>.248*(1-u),8,7),IVORY);
      oval(g,c,d*.58,.287,.21,.4,.287,.5);
      for(let i=-1;i<=1;i++) oval(g,IVORY,d*.58+i*.166,.17,.64-.05*Math.abs(i),.092,.105,.12,7);
      const a=node(g,d*.51,1.19,-.6,0,d*.35);
      a.scale.x=d;
      add(a,plate([[0,0],[.45,1],[1.42,1.45],[1.28,.92],[1.6,.46],[1.07,.51],[.98,-.05],[.59,.19],[.28,-.26]],.115,.04),plume);
      for(const [x,y] of [[1.42,1.45],[1.6,.46],[.98,-.05]]) add(a,horn([[0,0,0],[.54,.94,.111],[x,y,.074]],u=>.128*(1-u*.73),8,6),IVORY);
    }
    for(let i=0;i<4;i++) add(g,cone(.235,.55,5),GOLD,0,2.92-i*i*.082,.28-i*.37,-.18-i*.32);
    const t=wag(g,.75,-.72);
    add(t,horn([[0,0,0],[-.32,-.28,-.67],[-.91,-.07,-1.1],[-1.26,.45,-1.23]],u=>.42*(1-u),14),c);
  }],
  pal_raven: ['',g=>bird(g,true)],
  pal_scarab: ['',g=>{
    const lapis=paint('3154C9');
    oval(g,GOLD,0,1.03,-.13,.96,1.03,1.03,16);
    for(const d of sides){
      oval(g,lapis,d*.413,1.22,-.62,.472,.931,.605,14,-d*.16);
      for(let i=0;i<3;i++){
        const z=.52-i*.65;
        add(g,tube([[d*.54,.83,z],[d*1.06,.7,z],[d*1.29,.28,z*1.5]],.086,6,6),GOLD);
        oval(g,lapis,d*1.29,.25,z*1.5,.138,.156,.19,8);
      }
      const wing=move(g,'flap','z',d*.4,2, d*.66,1.33,-.15);
      for(let i=0;i<5;i++) oval(wing,CYAN,d*(.71-i*.05),.53-i*.205,-.23-i*.046,.184,.99-i*.094,.127,8,-d*(.88+i*.16));
      add(g,horn([[d*.43,2.31,.33],[d*.56,2.81,.27],[d*.35,3.19,.24]],u=>.128*(1-u),9),GOLD);
    }
    oval(g,lapis,0,1.92,.384,1.01,.8,.87,16);
    eyes(g,.48,1.962,1.118,.268,CYAN);
    oval(g,GOLD,0,1.65,1.197,.294,.194,.126);
    smile(g,1.674,1.329,.125);
    for(const y of [.46,.72,.98]) add(g,torus(.94*Math.sqrt(1-(1-y)**2),.055,22,5),lapis,0,y,-.13,H,0,0,1,1.09,1);
    oval(g,GOLD,0,2.91,.35,.444,.444,.276,16);
    oval(g,CYAN,0,2.92,.503,.32,.32,.165,14);
    add(g,star(.25,.084,4),GOLD,0,2.459,1.065,-.49);
  }],
  pal_mammoth: ['',g=>{
    const wool=paint('A5F3FF');
    oval(g,frost,0,1.21,-.37,1.064,1.11,1.24,16);
    oval(g,wool,0,1.86,.44,1.167,1.143,1.05,16);
    for(const d of sides){
      for(const z of [-.93,.52]){
        oval(g,frost,d*.613,.528,z,.398,.528,.433);
        oval(g,SNOW,d*.613,.188,z,.4,.188,.42);
      }
      oval(g,frost,d*1.102,1.884,.133,.621,.77,.31,12,-d*.25);
      oval(g,blush,d*1.179,1.905,.287,.414,.543,.22,12,-d*.25);
      add(g,horn([[d*.406,1.41,1.161],[d*.577,1.012,1.606],[d*.839,1.167,1.878],[d*.914,1.494,1.932]],u=>.153*(1-u*u),13),SNOW);
      oval(g,blush,d*.79,1.716,1.185,.154,.073,.087);
    }
    eyes(g,.541,2.032,1.334,.269);
    add(g,horn([[0,1.919,1.18],[0,1.495,1.53],[0,.803,1.656],[.144,.662,2.009],[.275,.92,2.151]],u=>.34-.222*u+.097*u**9,18,12),frost);
    oval(g,ink,.277,.923,2.157,.126,.062,.137,10,-.34,.37);
    for(let i=-2;i<=2;i++) oval(g,SNOW,i*.322,2.85-i*i*.065,.706,.323,.452,.53,10,-i*.29,.75);
    for(let i=-1;i<=1;i++) add(g,K.crystal(.198,.69),frost,i*.258,2.658,.307,-.35,0,-i*.45);
    const t=wag(g,1.36,-1.44);
    add(t,tube([[0,0,0],[0,-.37,-.262],[0,-.748,-.32]],.082,7),SNOW);
    oval(t,SNOW,0,-.756,-.326,.173,.262,.173);
  }],
  pal_raptor: ['',g=>{
    const skin=paint('54D979'), crest=paint('FF7137'), spot=paint('19A392');
    oval(g,skin,0,1.195,-.07,.782,.94,.761,16);
    oval(g,skin,0,2.176,.12,1.077,.955,.971,16);
    oval(g,IVORY,0,1.802,1.041,.748,.351,.579,14);
    oval(g,skin,0,1.97,1.051,.762,.334,.593,14);
    eyes(g,.605,2.369,.896,.27,IVORY);
    smile(g,1.871,1.63,.34);
    for(const d of sides){
      oval(g,ink,d*.257,2.134,1.513,.061,.05,.07,7);
      add(g,cone(.073,.176,7),IVORY,d*.438,1.828,1.526,PI);
      oval(g,skin,d*.736,1.198,.438,.229,.408,.238,10,d*.49,.65);
      for(let i=0;i<3;i++) oval(g,spot,d*(1.035-i*.062),2.22+i*.102,.34-i*.286,.072,.108,.12,8);
    }
    for(let i=0;i<4;i++) oval(g,crest,0,3.127-i*i*.061,.198-i*.358,.147,.369,.19,10,0,-.51-i*.16);
    // Bordo spezzato del mezzo guscio
    const shell=lathe([[0,0],[.49,0],[.803,.27],[.949,.636],[.975,1],[.864,.952],[.746,.381],[0,.15]],20);
    const p=shell.attributes.position;
    for(let i=0;i<p.count;i++) if(p.getY(i)>.9) p.setY(i,p.getY(i)+(Math.floor(i/8)%2?.181:-.123));
    shell.computeVertexNormals();
    add(g,shell,IVORY);
    around(10,(a,i)=>oval(g,spot,.922*sin(a),.57+i%2*.113,.922*cos(a),i%2?.082:.142,i%2?.109:.159,.053,8,0,0,a));
    const t=wag(g,1.21,-.524);
    add(t,horn([[0,0,0],[.25,.019,-.68],[.937,.046,-1.14],[1.523,.676,-1.248]],u=>.363*(1-u),15),skin);
  }],
  pal_nebula: ['',g=>whale(g,false)],
  train_engine: ['',g=>engine(g)],
  train_car: ['',g=>car(g)],
  train_station: ['',g=>station(g)],
  giant_longneck: ['',g=>longneck(g)],
  giant_mammoth: ['',g=>mammoth(g)],
  giant_starwhale: ['',g=>whale(g,true)],
};

// Pinne e coda a falce. Il dorso è una serie di sezioni ellittiche lungo Z.
function whale(root,big){
  const violet=paint('6652D9'), light=glow('92F5FF'), gold=big?light:SUN;
  const g=node(root), stretch=big?1.49:1;
  const rings=[[-2.68,2.11,.137,.147],[-2.22,1.57,.271,.322],[-1.55,1.31,.565,.598],[-.82,1.29,1,.972],[0,1.32,1.312,1.253],[.79,1.37,1.448,1.366],[1.5,1.38,1.358,1.281],[2.07,1.37,1.078,1.02],[2.44,1.36,.594,.612],[2.55,1.36,.01,.01]];
  const points=[],ix=[],N=28;
  rings.forEach(([z,y,w,h],i)=>around(N,(a,j)=>{
    points.push(w*cos(a),y+h*sin(a),z*stretch);
    const k=i*N+j,l=i*N+(j+1)%N;
    if(i) ix.push(k-N,l-N,k,l-N,l,k);
  }));
  for(let j=1;j<N-1;j++){ const k=points.length/3-N; ix.push(0,j+1,j,k,k+j,k+j+1); }
  const body=new THREE.BufferGeometry();
  body.setAttribute('position',new THREE.Float32BufferAttribute(points,3));body.setIndex(ix);body.computeVertexNormals();
  add(g,body,violet);
  oval(g,light,0,.81,.658*stretch,1.278,.838,1.83*stretch,20);
  if(!big){
    eyes(g,.767,1.47,2.286,.276,SNOW,.64);
    smile(g,1.247,2.552,.25);
    add(g,star(.255,.072,4),gold,0,2.137,2.282,-.66);
  }
  const t=move(g,'swing','x',.26,big?.26:.73,0,1.585,-2.16*stretch);
  add(t,horn([[0,0,0],[0,.346,-.33*stretch],[0,.65,-.61*stretch]],u=>.293-.158*u,10),light);
  for(const d of sides){
    const fluke=node(t,0,.535,-.53*stretch);
    fluke.scale.x=d;
    add(fluke,plate([[0,-.06],[.53,-.107],[.922,.038],[1.338,.516],[1.43,.828],[.99,.65],[.534,.649],[.21,.52],[0,.248],[-.072,.086]],.138,.06),light,0,0,d*.014,-.75);
    const fin=big?move(g,'flap','z',d*.33,.23,d*.92,1.14,.38):node(g,d*.92,1.14,.38);
    add(fin,horn([[0,0,0],[d*.746,-.205,-.26],[d*1.391,-.181,-.87],[d*1.72,.156,-1.402]],u=>.37*(1-u**2),16,10),light,0,0,0,0,0,0,1,.55,1);
    if(big) oval(g,ink,d*1.123,1.478,1.948*stretch,.122,.151,.15,12);
    for(const [i,a] of [[2,.42],[3,.72],[4,.31],[5,.663],[6,.435],[5,1.13],[4,1.28]]){
      const [z,y,w,h]=rings[i], r=i%2?.135:.082;
      add(g,star(r,.069,4),gold,d*w*cos(a),y+h*sin(a),z*stretch,0,d*H,0);
    }
  }
  for(const [x,y,z,r] of [[0,3.14,.61,.232],[.45,2.941,.493,.091],[-.396,2.886,.74,.128]]) add(g,star(r,.069,4),gold,x,y,z*stretch);
  fit(g,null,big?90:null);
}
function fit(g,height,length){
  const b=new THREE.Box3().setFromObject(g,true), size=b.getSize(K.V());
  const k=height?height/size.y:length?length/size.z:1;
  g.scale.setScalar(k); g.position.set(0,-b.min.y*k,-(b.min.z+b.max.z)*.5*k);
}

// Ferrovia: le due ruote di ciascun asse condividono perno e movimento.
const jade=paint('087E79'), wine=paint('D22748'), lamp=glow('FFEE97'), wood=paint('BA6334');
function axle(g,z,r){
  const m=move(g,'spin','x',.92/r,0,0,r,z);
  for(const d of sides){
    const w=node(g,d*3.61,r,z,0,d*H), hub=node(m,d*3.61,0,0,0,d*H);
    disc(w,ink,0,0,0,r,.69,32);
    disc(w,wine,0,0,.34,r*.847,.081,32);
    add(w,torus(.91*r,.061,32,5),GOLD,0,0,.35);
    around(10,a=>add(hub,box(.093*r,.66*r,.105),GOLD,.482*r*sin(a),.482*r*cos(a),.422,0,0,-a));
    disc(hub,GOLD,0,0,.497,.251*r,.21);
    disc(w,jade,0,0,.603,.139*r,.094);
    disc(hub,GOLD,0,.57*r,.53,.115*r,.16,12);
  }
}
function lantern(g,x,y,z,k=1){
  const l=node(g,x,y,z,0,0,0,k);
  add(l,lathe([[0,-.7],[.38,-.56],[.31,-.38],[.43,.33],[.24,.58],[0,.58]],8),lamp);
  for(const d of sides) add(l,lathe([[0,.34],[.51,.34],[.5,.45],[.18,.714],[0,.74]],8),GOLD,0,0,0,d<0?PI:0);
  around(4,a=>add(l,cyl(.038,.038,.89,6),ink,.368*sin(a),0,.368*cos(a),.139*cos(a),0,-.139*sin(a)),PI/4);
}
function engine(g){
  for(const [z,r] of [[-7,2.33],[-1.97,2.33],[2.96,2.33],[7.32,1.57]]) axle(g,z,r);
  add(g,box(6.55,1.44,19.6),ink,0,3,-.52);
  add(g,box(7,.35,19.9),wine,0,3.825,-.54);
  add(g,box(7.2,.163,20),GOLD,0,4.042,-.56);
  // Cabina con oblò e tetto curvo
  add(g,box(7.33,2.89,6.66),jade,0,5.45,-7.15);
  add(g,box(7.58,.23,6.87),GOLD,0,6.848,-7.15);
  for(const d of sides){
    const wall=node(g,0,0,-7.15,0,d<0?PI:0);
    add(wall,box(7.27,3.726,.38),jade,0,8.75,3.114);
    for(const s of sides){
      add(wall,box(.41,4,.42),GOLD,s*3.47,8.741,3.084);
      disc(wall,lamp,s*1.85,8.77,3.31,1.186,.169,24);
      add(wall,torus(1.2,.142,24,6),GOLD,s*1.85,8.77,3.38);
      add(wall,box(.117,2.26,.127),jade,s*1.85,8.77,3.428);
    }
    const a=node(g,d*3.509,0,-7.15,0,d*H);
    add(a,box(6,3.68,.28),jade,0,8.75);
    for(const s of sides){
      add(a,plate([[-1.15,0],[-1.15,2.11],[-.82,2.65],[0,2.88],[.82,2.65],[1.15,2.11],[1.15,0]],.19,.06),lamp,s*1.398,7.216,.168);
      add(a,box(.132,2.78,.11),GOLD,s*1.398,8.58,.317);
    }
    add(a,gear(.872,10,.163),GOLD,0,5.69,.219);
    disc(a,wine,0,5.69,.319,.301,.119);
    for(const s of sides) for(let i=0;i<3;i++) add(a,box(1.68-.35*i,.103,.126),GOLD,s*(1.94-.175*i),5.95-i*.269,.169);
    add(g,tube([[d*2.37,7.83,-4.17],[d*2.98,7.541,-2.46],[d*2.99,7.43,5.92],[d*2.45,6,7.21]],.144,18),GOLD);
    lantern(g,d*3.273,5.047,8.2,1.126);
  }
  add(g,box(8.63,.334,7.52),GOLD,0,10.663,-7.16);
  add(g,plate([[-4.43,0],[-4.43,.34],[-3.24,.855],[-1.56,1.16],[1.56,1.16],[3.24,.855],[4.43,.34],[4.43,0]],7.5,.07),wine,0,10.731,-7.18);
  for(let i=-2;i<=2;i++) add(g,box(.71,.23,6.82),GOLD,i*1.57,11.93-.108*i*i,-7.19,0,0,-i*.169);
  // Caldaia, fasce e quadrante
  disc(g,jade,0,6.552,2.053,2.86,11.65,32);
  for(const z of [-3.28,-.14,3.11,6.664,7.86]) disc(g,GOLD,0,6.552,z,2.962,.291,32);
  disc(g,wine,0,6.552,8.025,2.82,.36,32);
  around(16,a=>disc(g,GOLD,2.567*sin(a),6.552+2.567*cos(a),8.235,.119,.108,8));
  dial(node(g,0,6.552,8.39),2.255);
  add(g,lathe([[0,8.9],[1.385,9.24],[1.385,9.61],[.978,9.874],[.978,10.72],[1.852,12.359],[1.852,12.84],[1.4,12.84],[.721,10.7],[0,10.68]],24),ink,0,0,5.006);
  for(const [r,y,h] of [[1.472,9.49,.311],[1.09,10.59,.29],[1.998,12.735,.53]]) add(g,cyl(r,r,h,24),GOLD,0,y,5.006);
  add(g,cyl(1.612,1.612,.072,24),ink,0,12.964,5.006);
  add(g,lathe([[0,8.97],[1.317,9.28],[1.317,10.363],[1.192,10.753],[.81,11.153],[0,11.421]],20),wine,0,0,-1.615);
  for(const y of [9.427,10.39]) add(g,cyl(1.387,1.387,.176,20),GOLD,0,y,-1.615);
  // Cacciapietre
  add(g,box(8.733,.818,.787),wine,0,3.177,9.176);
  add(g,box(8.91,.167,.869),GOLD,0,3.49,9.186);
  for(let i=-6;i<=6;i++) add(g,box(.344,2.965,.326),i%2?wine:GOLD,i*.594,1.761,9.966,-.577);
  add(g,box(8.611,.328,.593),wine,0,.532,10.7035);
}

function car(g){
  for(const z of [-6.64,-3.746,3.746,6.64]) axle(g,z,1.313);
  add(g,box(6.63,1.11,16.89),ink,0,2);
  add(g,box(8.8,.384,17.59),jade,0,2.517);
  add(g,box(9,.129,17.71),GOLD,0,2.727);
  add(g,box(8.711,.243,17.543),wood,0,2.8785);
  for(const z of [-6,-2,2,6]){
    add(g,box(7.19,.351,1.94),wood,0,4.047,z);
    add(g,box(7.093,.263,1.843),wine,0,4.287,z);
    add(g,box(7.22,1.833,.31),jade,0,5.03,z-.93,-.122);
    add(g,box(7.051,1.36,.29),wine,0,5.116,z-.752,-.122);
    add(g,box(7.32,.17,.43),GOLD,0,5.923,z-1.046);
    for(const d of sides){
      const end=node(g,d*3.649,0,z,0,d*H); end.scale.x=d;
      add(end,plate([[-.916,0],[-.916,1.65],[-.624,2.035],[.63,2.035],[1.074,2.872],[1.266,2.872],[1.073,0]],.38,.046),jade,0,3.002);
      add(end,tube([[-.931,1.566,0],[-.696,2.02,0],[.496,2.09,0],[.929,2.568,0],[1.142,2.919,0]],.119,12,6),GOLD,0,3.04);
      add(end,star(.514,.108,4),GOLD,0,4.033,.219);
      disc(end,wine,0,4.033,.329,.144,.08,10);
    }
  }
  for(const d of sides){
    const rail=node(g,0,0,d*8.475,0,d===1?0:PI);
    add(rail,box(8,.147,.21),GOLD,0,4.651);
    for(let i=-4;i<=4;i++) add(rail,cyl(.071,.087,1.72,8),GOLD,i*.898,3.794);
    for(const s of sides){
      add(rail,cyl(.154,.222,2,8),jade,s*3.918,3.966);
      lantern(rail,s*3.918,5.492,0,.884);
    }
    disc(rail,jade,0,3.897,0,.86,.268);
    dial(node(rail,0,3.897,.21),.753);
    add(rail,box(8.926,.47,.42),wine,0,2.437,.315);
  }
}
function station(g){
  add(g,box(29.7,.55,11.75),jade,0,.275);
  add(g,box(30,.218,12),GOLD,0,.57);
  add(g,box(29.853,.276,11.943),IVORY,0,.779);
  for(const d of sides){
    add(g,box(29.67,.059,.35),wine,0,.918,d*5.49);
    for(const x of [-13,-4.58,4.58,13]){
      const a=node(g,x,0,d*3.89);
      add(a,lathe([[0,.8],[.793,.8],[.793,1.34],[.569,1.62],[.536,2.53],[.342,2.885],[.269,9.535],[.636,10.233],[.649,10.66],[0,10.66]],8),jade);
      for(const [r,y] of [[.814,1.244],[.581,2.522],[.412,2.92],[.389,9.445],[.71,10.256]]) add(a,cyl(r,r,.165,8),GOLD,0,y);
      for(const s of sides){
        if(Math.abs(x+s*3)>15)continue;
        add(a,tube([[0,7.163,0],[s*.659,8.669,0],[s*1.745,9.735,0],[s*3.788,10.418,0]],.184,8,5),jade);
        add(a,torus(.542,.098,12,4),GOLD,s*1.038,9.716);
      }
      if(d===1) lantern(a,0,7.119,.532,1.033);
    }
    add(g,box(29.34,.39,.576),jade,0,10.515,d*3.89);
    const roof=node(g,0,10.685,d*2.954,d*.376);
    add(roof,box(29.82,.407,6.319),jade);
    for(let i=-12;i<=12;i++) add(roof,box(.098,.119,6.316),TURQ,i*1.191,.221);
    add(g,box(29.933,.385,.366),GOLD,0,9.586,d*5.817);
    for(let i=-12;i<=12;i++){
      const fringe=node(g,i*1.18,9.43,d*5.72);
      add(fringe,plate([[-.558,.11],[-.558,-.304],[-.42,-.56],[0,-.717],[.42,-.56],[.558,-.304],[.558,.11]],.187,0),i%2?wine:IVORY);
    }
    const o=node(g,0,10.986,d*4.734,0,d<0?PI:0);
    disc(o,wine,0,0,0,2.944,.616,32);
    dial(node(o,0,0,.332),2.557);
    for(const s of sides){
      add(o,gear(1.145,11,.31),GOLD,s*3.476,-.44);
      disc(o,wine,s*3.476,-.44,.17,.359,.134);
      for(let i=0;i<3;i++) add(o,box(3.1-i*.605,.173,.227),GOLD,s*(5.96-i*.3025),-.052-i*.39);
    }
    add(g,box(.324,.39,8.38),jade,d*13,10.364);
    for(const s of sides) add(g,box(.199,.282,6.316),GOLD,d*14.778,10.724,s*2.951,s*.376);
  }
  add(g,box(29.949,.406,.544),GOLD,0,11.91);
  // Campanile aperto
  for(const d of sides) for(const s of sides) add(g,cyl(.17,.236,4.58,8),wine,d*2,14.014,s*1.535);
  add(g,box(5.416,.27,4.549),GOLD,0,16.174);
  add(g,K.flat(lathe([[3.678,16.27],[2.18,16.976],[.796,18.105],[0,19.345]],4)),jade,0,0,0,0,PI/4,0,1,1,.86);
  add(g,star(.723,.264,4),SUN,0,19.462);
  const bell=move(g,'swing','z',.21,.47,0,16.11,0);
  add(bell,lathe([[0,0],[.56,-.29],[.937,-.812],[1.092,-1.984],[1.528,-2.533],[1.549,-2.749],[1.276,-2.749],[.69,-1.415],[0,-1.334]],24),GOLD);
  add(bell,cyl(.116,.122,1.68,8),ink,0,-2.061);
  oval(bell,wine,0,-2.808,0,.377);
}

// Grandi masse e segni larghi per la lettura in lontananza.
function longneck(root){
  const g=node(root), hide=paint('28B99B'), belly=paint('FFDD90'), crest=paint('F86943'), spots=paint('95EB58');
  const path=[[9,8,-43],[6,6,-35],[-1,10,-24],[-3,17,-13],[0,19,-1],[1,21,9],[2,28,15],[2,41,15],[0,51,17],[0,55,23]];
  const spine=new THREE.CatmullRomCurve3(path.map(p=>K.V(...p)));
  const widths=[.09,1.19,2.63,5.56,9.666,10.89,9.24,6.13,4.61,3.79,3.26,2.98,3.07];
  const radius=u=>{
    const v=u*(widths.length-1), i=Math.min(widths.length-2,Math.floor(v));
    return widths[i]+(widths[i+1]-widths[i])*(v-i);
  };
  add(g,horn(path,radius,60,18),hide);
  add(g,horn(path.map(([x,y,z],i)=>[x,y-(i<7?1.65:.27),z+(i>5?1.13:0)]),u=>radius(u)*.886,60,16),belly);
  for(let i=0;i<26;i++){
    const u=.104+i*.034, v=spine.getPointAt(u), t=spine.getTangentAt(u), r=radius(u), a=-Math.atan2(t.y,t.z);
    const s=node(g,v.x,v.y,v.z,a);
    add(s,cone(Math.min(1.83,.71+r*.176),Math.min(5.3,1.431+r*.473),7),crest,0,r+.357,0,-.29);
    if(i%2) for(const d of sides) oval(s,spots,d*r*.911,r*.34,0,r*.133,Math.min(2.29,r*.298),Math.min(2.351,r*.315),9,d*.29);
  }
  for(const d of sides){
    for(const z of [-9,7]){
      const leg=node(g,d*5.1-(z<0?1.54:0),0,z+d*1.776);
      add(leg,lathe([[0,0],[3.453,0],[3.741,1.38],[2.861,6.473],[3.08,10.86],[4.205,16.357],[3.729,19.73],[0,21]],12),hide);
      for(let i=-1;i<=1;i++) oval(leg,IVORY,i*1.794,1.033,3.316-i*i*.597,1.034,1.033,.768,8);
    }
    oval(g,hide,d*2.97,57.46,22.19,1.114,1.992,1.129,10,-d*.623,-.68);
  }
  oval(g,hide,0,55.3,23.38,4.919,4.555,5.15,16);
  oval(g,belly,0,53.81,27.32,4.15,2.479,4.21,14);
  eyes(g,3.33,56.671,26.449,1.121,IVORY,.791);
  for(const d of sides) oval(g,ink,d*1.74,55.318,30,.449,.317,.617,8);
  fit(g,60);
}
function mammoth(root){
  const g=node(root), coat=paint('974131'), mane=paint('DB7334'), tan=paint('FFBA60'), ear=paint('EE886D');
  oval(g,coat,0,22,-3,13.88,14.113,19.952,20);
  oval(g,mane,0,27,1,13.46,13.909,16.172,18);
  around(26,(a,i)=>{
    const x=sin(a)*12.02,z=cos(a)*16.81-2;
    add(g,horn([[x*.75,30,z*.75],[x*1.008,23,z],[x*1.18,14-i%3*1.276,z*1.131]],u=>3.184*(1-u**2),6,6),i%3?mane:coat);
  });
  for(const d of sides){
    for(const z of [-12,8]){
      const foot=node(g,d*7.428,0,z+d*2.311);
      add(foot,lathe([[0,0],[4.504,0],[4.966,1.51],[4.296,8],[5.556,19],[0,21]],12),coat);
      for(let i=-1;i<=1;i++) oval(foot,tan,i*2.269,1.28,4.601-i*i*.706,1.381,1.28,.765,8);
    }
    oval(g,coat,d*11.777,29.371,11.76,6.844,8.721,3.681,14,-d*.336);
    oval(g,ear,d*12.565,29.685,13.152,4.869,6.292,2.881,14,-d*.336);
    add(g,horn([[d*4.29,25,20],[d*7.97,18,26],[d*14.68,15,32],[d*20.57,20.5,33.543],[d*21.335,28,30],[d*19.056,30.51,25.39]],u=>2.601*(1-u**1.52),24,12),IVORY);
    for(let i=0;i<4;i++) add(g,cone(2.921,10.875,7),mane,d*(6.8+i*1.386),22.28+i*1.21,19.88-i*1.79,PI-.272,0,d*.23);
  }
  oval(g,mane,0,29.611,15,11.442,12.996,10.661,18);
  eyes(g,5.995,30.256,23.671,1.865,IVORY,.5);
  add(g,horn([[0,30,22],[0,25,25],[0,13,25.995],[-1.51,9.23,31],[-4.9,11.86,36],[-6.61,18.92,37.183]],u=>4.31-2.831*u+1.038*u**9,29,14),coat);
  for(let i=-3;i<=3;i++) add(g,horn([[i*1.819,39.721,15],[i*2.569,39.36-i*i*.5,20.764],[i*3.053,33.163+i%2*1.438,25.07-i*i*.578]],u=>(3.712-.32*Math.abs(i))*(1-u**2),8,7),tan);
  add(g,horn([[0,24,-20],[0,15,-24],[2.9,10,-24.58]],u=>1.296-.51*u,11),coat);
  oval(g,mane,3.02,9.14,-24.59,1.867,2.855,1.708);
  fit(g,45);
}
