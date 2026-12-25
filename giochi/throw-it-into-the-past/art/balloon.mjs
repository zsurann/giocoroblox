import * as K from './kit.mjs';
const { PI, TAU, sin, cos, abs, max, node, add, move, around, ball, box, cyl, cone, lathe, flat, torus, tube, horn, octa, rock, crystal, shape, extrude, star, paint, glow, GOLD, IVORY, WOOD, OAK, SUN, CYAN, TURQ, RED, SNOW, SILVER, LAPIS, ICE, PINK, LAVA } = K;
const ink = paint('181631'), wine = paint('931537'), sea = paint('086779'), pink = paint('FF76AA'), violet = paint('6134BC'), mint = glow('76FFCB');
const plate = (p,t=.1,b=.015) => extrude(shape(p),t,b);
const hoop = (g,y,r,t,c=GOLD,n=20) => add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const egg = (g,c,x,y,z,w,h=w,d=w,a=0,n=10) => add(g,ball(1,n),c,x,y,z,0,0,a,w,h,d);
const sides = fn => { for(const s of [-1,1]) fn(s); };
const lift = g => move(g,'bob','y',.085,.32,0,.09);
const pearl = (g,c,x,y,z,r) => add(g,octa(r),c,x,y,z,0,0,0,1,1.5,1);
function eye(g,x,y,z,r,c=ink) {
  egg(g,c,x,y,z,r,r*1.16,r*.65);
  egg(g,SNOW,x-r*.28,y+r*.4,z+r*.55,r*.32,r*.36,r*.18,0,7);
}
function rig(g,w,d,h,W,D,H,c=GOLD,t=.032) {
  sides(s=>sides(k=>add(g,tube([[s*w,h,k*d],[s*W,H,k*D]],t,2,5),c)));
}
function burner(g,y,r,c=GOLD,light=SUN){
  add(g,cyl(r,r*.76,.14,12),c,0,y,0);
  add(g,lathe([[0,-.34],[.12,-.22],[.105,-.12],[.04,0]],8),light,0,y,0);
}
// Ogni spicchio si gonfia fra le due cuciture.
function silk(g,p,n,colors,b=.065,m=4) {
  around(n,(a,i)=>{
    const geo=lathe(p,m,a-PI/n,TAU/n), v=geo.attributes.position;
    for(let j=0;j<v.count;j++){
      const k=1+b*sin(PI*Math.floor(j/p.length)/m);
      v.setXYZ(j,v.getX(j)*k,v.getY(j),v.getZ(j)*k);
    }
    geo.computeVertexNormals(); add(g,geo,colors[i%colors.length]);
  });
}
function basket(g,c,trim,r=.48) {
  add(g,cyl(r,r*.74,.44,12),c,0,.27,0);
  hoop(g,.49,r,.055,trim,12); hoop(g,.075,r*.75,.04,trim,12);
  around(6,a=>add(node(g,0,0,0,0,a),box(.046,.42,.046),trim,0,.275,r*.907,.28));
}
export const balloon = {
  base: ['Balloon',g=>{
    const f=lift(g);
    silk(f,[[.23,1.21],[.41,1.43],[.88,1.98],[1.09,2.37],[1.13,2.72],[1.04,3.14],[.8,3.46],[.46,3.66],[0,3.74]],10,[RED,IVORY],.085);
    hoop(f,2.62,1.18,.065); burner(f,1.2,.265);
    rig(f,.346,.305,.47,.456,.372,1.7,GOLD,.029);
    basket(f,sea,GOLD); egg(f,GOLD,0,3.74,0,.125);
    around(5,a=>{
      const h=node(f,0,0,0,0,a);
      add(h,star(.255,.125),SUN,0,2.62,1.24);
      pearl(h,sea,0,2.62,1.327,.086);
    });
  }],
  grandpa: ['Tick Tock Express',g=>{
    const f=lift(g);
    silk(f,[[.31,1.35],[.55,1.51],[.94,1.91],[1.14,2.34],[1.16,2.7],[1.03,3.06],[.78,3.31],[.41,3.48],[0,3.53]],12,[sea,sea,paint('12968F')]);
    hoop(f,2.52,1.22,.055); burner(f,1.35,.37);
    around(12,a=>{
      const h=node(f,0,0,0,0,a+PI/12);
      add(h,tube([[0,1.35,.31],[0,1.92,.95],[0,2.48,1.175],[0,2.96,1.09],[0,3.34,.75],[0,3.446,.39]],.027,10,4),GOLD);
      pearl(h,SUN,0,2.52,1.23,.081);
    });
    sides(s=>{
      const h=node(f,0,2.54,0,0,s<0?PI:0);
      add(h,cyl(.69,.69,.25,28),GOLD,0,0,1.11,PI/2);
      add(h,cyl(.59,.59,.08,28),IVORY,0,0,1.24,PI/2);
      around(12,a=>add(h,box(.047,.112,.035),ink,.48*sin(a),.48*cos(a),1.297,0,0,-a));
      add(h,box(.073,.36,.05),ink,-.115,.087,1.33,0,0,.92);
      add(move(h,'spin','z',-.09,0,0,0,1.36),box(.043,.45,.04),wine,0,.196,0);
      egg(h,GOLD,0,0,1.39,.09);
      add(f,cyl(.22,.16,.35,10),GOLD,s*1.24,2.5,0,0,0,PI/2);
      const p=move(f,'spin','x',s*.55,0,s*1.45,2.5,0);
      around(3,a=>egg(node(p,0,0,0,a),OAK,0,.35,0,.06,.36,.123,0,8));
      egg(f,GOLD,s*1.46,2.5,0,.15);
    });
    const hat=node(f,0,3.474,0,0,0,-.076);
    add(hat,cyl(.76,.76,.09,24),ink,0,.02,0);
    add(hat,cyl(.59,.5,.56,20),ink,0,.33,0);
    add(hat,cyl(.55,.53,.16,20),wine,0,.17,0);
    hoop(hat,.61,.58,.035); add(hat,K.gear(.19,9,.045),GOLD,0,.247,.541);
    rig(f,.56,.33,.64,.67,.42,1.87);
    add(f,box(1.31,.61,.83),OAK,0,.36,0);
    for(const y of [.085,.65]) add(f,box(1.39,.105,.91),wine,0,y,0);
    sides(s=>{
      add(f,box(.105,.7,.94),GOLD,s*.46,.36,0);
      add(f,box(1.02,.34,.04),ink,0,.39,s*.42);
      for(let i=-1;i<=1;i++) add(f,box(.19,.24,.05),SUN,i*.245,.39,s*.45);
      add(f,cyl(.2,.2,.06,12),GOLD,.68*s,.36,0,0,0,PI/2);
      add(f,cyl(.14,.14,.07,12),SUN,.71*s,.36,0,0,0,PI/2);
    });
  }],
  pirate: ['Skyhigh Buccaneer',g=>{
    const f=lift(g), red=paint('E52F49');
    egg(f,red,0,2.56,0,1.14,1.1,1.04,0,20);
    hoop(f,2.97,1.07,.095,IVORY);
    const arms=move(f,'swing','y',.148,.43,0,1.98,0);
    around(8,a=>{
      const p=node(node(arms,0,0,0,0,a+PI/8),0,0,.66);
      add(p,horn([[0,.12,0],[0,-.19,.29],[0,-.32,.63],[0,-.13,.87],[0,.09,.79]],u=>.187*(1-u**1.6),10,7),red);
      for(const [z,y,r] of [[.37,-.405,.078],[.56,-.461,.068],[.76,-.363,.056]]) egg(p,IVORY,0,y,z,r,r*.62,r,0,6);
    });
    eye(f,-.43,2.54,.945,.208);
    egg(f,ink,.425,2.56,.966,.295,.26,.11,-.2);
    add(f,tube([[-.42,3.14,.82],[.13,2.8,1.04],[.73,2.4,.81],[1.1,2.2,.2]],.058,10,6),ink);
    add(f,torus(.115,.054,12,5),wine,0,2.28,1.01);
    egg(f,ink,0,2.28,1.01,.088);
    const hat=node(f,0,3.03,0,0,0,.09);
    egg(hat,ink,0,.26,0,1.11,.615,.984,0,16);
    add(hat,cyl(1.01,1.077,.12,20),ink,0,.067,0);
    const brim=[[-1.43,.64],[-.91,.48],[-.69,.55],[-.37,.91],[0,1.02],[.37,.91],[.69,.55],[.91,.48],[1.43,.64],[1.16,.1],[.66,-.03],[-.66,-.03],[-1.16,.1]];
    sides(s=>{
      add(hat,plate(brim,.16,.035),ink,0,0,s*.69);
      add(hat,tube(brim.slice(0,9).map(([x,y])=>[x,y,s*.8]),.046,24,5),GOLD);
      K.skull(node(hat,0,.48,s*.918,0,s<0?PI:0),.67,0,0,0,IVORY,ink);
    });
    sides(s=>{
      const h=node(hat,s*1.138,0,0,0,s*PI/2);
      add(h,plate([[-.736,.58],[0,.36],[.736,.58],[.717,.116],[0,.015],[-.717,.116]],.207),ink,0,0,0,.363);
      add(h,tube([[-.726,.58,.302],[0,.353,.221],[.726,.58,.302]],.044,8,5),GOLD);
    });
    rig(f,.7,.31,.529,.768,.392,2.05,GOLD,.042);
    const hull=[[-1.23,.82],[-.58,.55],[.72,.55],[1.24,.74],[.8,.13],[.44,.03],[-.63,.03],[-1,.27]];
    add(f,plate(hull,.78,.03),WOOD);
    sides(s=>{
      add(f,tube(hull.slice(0,4).map(([x,y])=>[x,y,s*.39]),.052,10,5),GOLD);
      for(let i=-2;i<=2;i++){
        add(f,cyl(.111,.111,.06,10),GOLD,i*.336,.304,s*.42,PI/2);
        add(f,cyl(.072,.072,.07,10),CYAN,i*.336,.304,s*.456,PI/2);
      }
    });
    add(f,box(.47,.32,.68),wine,.81,.785,0); add(f,box(.58,.077,.78),GOLD,.81,.97,0);
    add(f,box(.35,.127,.72),CYAN,.813,.79,0);
    burner(f,1.49,.33,GOLD,CYAN);
  }],
  castle: ['Queen of Hearts',g=>{
    const f=lift(g);
    silk(f,[[.23,1.421],[.46,1.563],[.875,1.947],[1.079,2.339],[1.12,2.736],[.973,3.116],[.713,3.403],[.415,3.534],[0,3.561]],12,[pink,RED],.091);
    hoop(f,2.843,1.168,.053);
    around(12,a=>{
      const h=node(f,0,2.843,0,0,a);
      add(h,tube([[-.296,0,1.117],[0,-.235,1.24],[.296,0,1.117]],.028,6,4),GOLD);
      pearl(h,IVORY,0,-.247,1.244,.068);
    });
    sides(s=>{
      const h=node(f,0,0,0,0,s<0?PI:0);
      add(h,K.heart(.686,.233),GOLD,0,2.617,1.156);
      add(h,K.heart(.568,.071),wine,0,2.604,1.357);
      add(h,star(.351,.065,4,.391),IVORY,0,2.547,1.462);
      pearl(h,CYAN,0,2.547,1.51,.149);
      const w=move(f,'flap','y',.23,.51,s*1.053,2.31,0);
      for(let i=0;i<4;i++) egg(w,IVORY,s*(.47-i*.056),.34-i*.175,-.035*i,.157,.69-i*.083,.109,-s*(.83+i*.26));
      egg(w,GOLD,0,0,0,.19);
      const t=node(f,.54*s,.01,0);
      add(t,cyl(.22,.27,.74,10),IVORY,0,.38,0);
      add(t,cone(.324,.66,10),violet,0,1.03,0);
      hoop(t,.733,.286,.04,GOLD,10); pearl(t,SUN,0,1.36,0,.082);
      sides(k=>add(t,box(.092,.21,.05),violet,0,.452,k*.236));
    });
    const crown=node(f,0,3.428,0);
    add(crown,cyl(.54,.43,.26,12),GOLD,0,.132,0);
    around(8,a=>{
      const h=node(crown,0,0,0,0,a);
      add(h,cone(.224,.42,4),GOLD,0,.42,.493,.24,PI/4);
      pearl(h,CYAN,0,.62,.545,.069);
      pearl(h,RED,0,.156,.49,.089);
    });
    rig(f,.734,.128,.735,1.115,.259,2.493);
    sides(s=>{
      add(f,cyl(.316,.267,.12,10),GOLD,s*.54,.695,0);
      for(let i=-1;i<=1;i++) pearl(f,pink,s*.54+i*.119,.706,.29-.025*abs(i),.041);
    });
    add(f,box(1.05,.48,.57),IVORY,0,.27,0);
    add(f,box(1.24,.097,.72),GOLD,0,.059,0);
    for(let i=-2;i<=2;i++)add(f,box(.123,.16,.57),IVORY,i*.21,.57,0);
    sides(s=>{
      add(f,box(.254,.27,.05),violet,0,.233,.302*s);
      add(f,cyl(.126,.126,.06,12),violet,0,.36,s*.306,PI/2);
      add(f,K.heart(.093,.04),SUN,0,.3,s*.351);
    });
    burner(f,1.415,.307);
  }],
  pharaoh: ['Sunwing Ra',g=>{
    const f=lift(g);
    silk(f,[[.29,1.26],[.59,1.49],[.86,1.96],[1,2.54],[.96,2.97],[.78,3.34],[.44,3.56],[0,3.63]],16,[LAPIS,LAPIS,GOLD,GOLD],.034,3);
    hoop(f,2.9,1,.073); hoop(f,1.74,.755,.06);
    const wings=move(f,'swing','z',.076,.43,0,2.27,0);
    sides(s=>{
      const h=node(f,0,2.56,0,0,s<0?PI:0);
      egg(h,GOLD,0,0,.807,.82,.785,.301,0,16);
      egg(h,TURQ,0,-.086,1,.648,.59,.16,0,14);
      sides(k=>{
        egg(h,ink,k*.315,.04,1.153,.232,.127,.044,k*.25);
        egg(h,IVORY,k*.305,.05,1.19,.129,.076,.033,k*.25);
        egg(h,ink,k*.287,.055,1.218,.057);
        add(h,plate([[.33*k,.02],[.456*k,-.285],[.35*k,-.218]],.054),ink,0,0,1.141);
        add(h,tube([[.12*k,.198,1.153],[.34*k,.277,1.102],[.591*k,.26,1.021]],.041,5,5),ink);
      });
      add(h,horn([[0,-.08,1.13],[0,-.152,1.394],[0,-.436,1.36]],u=>.203*(1-u**1.6),7,7),GOLD);
      pearl(h,CYAN,0,.49,1.054,.141);
      const w=node(wings,s*.855,0,0);
      for(let i=0;i<7;i++){
        const l=1.49-.099*i;
        const t=node(w,0,-i*.072,0,0,0,-s*(.76+i*.215));
        add(t,plate([[-.114,0],[-.107,l*.79],[0,l],[.107,l*.79],[.114,0]],.09,.016),i%2?LAPIS:CYAN);
        add(t,plate([[-.104,0],[-.095,l*.48],[0,l*.64],[.095,l*.48],[.104,0]],.15),GOLD);
      }
      egg(w,TURQ,0,-.15,0,.268,.412,.148);
      pearl(w,GOLD,0,-.12,.147,.138);
    });
    add(f,cyl(.423,.423,.167,24),GOLD,0,3.847,0,PI/2);
    add(f,cyl(.344,.344,.19,24),SUN,0,3.847,0,PI/2);
    burner(f,1.26,.32); rig(f,.561,.232,.49,.698,.38,1.941);
    add(f,plate([[-1.24,.94],[-.808,.56],[-.48,.505],[.48,.505],[.808,.56],[1.24,.94],[.975,.31],[.54,.04],[-.54,.04],[-.975,.31]],.61,.034),GOLD);
    sides(s=>{
      add(f,plate([[-.934,.509],[-.49,.406],[.49,.406],[.934,.509],[.557,.152],[-.557,.152]],.04),LAPIS,0,0,.36*s);
      for(let i=-2;i<=2;i++) pearl(f,i?TURQ:SUN,.258*i,.285,s*.4,.079);
      pearl(f,CYAN,1.185*s,.938,0,.139);
    });
  }],
  ice: ['Polar Post',g=>{
    const f=lift(g), blue=paint('233C82'), scarf=paint('FF385D');
    egg(f,blue,0,2.49,0,1.129,1.283,1.055,0,22);
    sides(s=>{
      egg(f,SNOW,s*.325,2.698,.773,.565,.612,.344,s*-.21,14);
      eye(f,s*.411,2.719,1.117,.148);
      egg(f,pink,s*.62,2.502,1.061,.132,.059,.044);
      const w=move(f,'flap','z',.206,.52,s*.955,2.24,0);
      egg(w,blue,s*.383,-.215,0,.21,.606,.225,s*1.02,12);
      egg(f,GOLD,.423*s,1.506,.531,.254,.133,.32);
      egg(f,scarf,s*1.082,2.901,0,.22,.414,.404);
      egg(f,SNOW,s*1.251,2.901,0,.104,.303,.313);
      pearl(f,ICE,s*1.348,2.901,0,.183);
    });
    add(f,tube([[-1.1,2.93,0],[-.823,3.565,0],[0,3.867,0],[.823,3.565,0],[1.1,2.93,0]],.098,18,6),scarf);
    egg(f,GOLD,0,2.507,1.162,.218,.116,.196);
    egg(f,SNOW,0,1.863,.507,.695,.532,.395,0,14);
    hoop(f,2.183,1.068,.161,scarf,26);
    const tail=move(f,'swing','y',.21,.48,-.653,2.148,.79);
    add(tail,plate([[0,.13],[-.51,.251],[-.974,.156],[-1.376,.33],[-1.227,.076],[-1.34,-.109],[-.931,-.167],[-.45,-.067],[0,-.157]],.114),scarf);
    for(const x of [-1,-.849])add(tail,box(.069,.334,.158),SNOW,x,0,0);
    const flake=node(f,0,2.185,1.24);
    around(6,a=>{
      const h=node(flake,0,0,0,0,0,a);
      add(h,box(.037,.246,.044),CYAN,0,.119,0);
      sides(s=>add(h,box(.034,.097,.042),CYAN,s*.038,.169,0,0,0,-s*.842));
    });
    add(flake,octa(.085),SNOW,0,0,.042);
    burner(f,1.25,.316,SILVER,CYAN); rig(f,.489,.29,.52,.761,.43,2.02,SILVER);
    add(f,box(1.254,.33,.68),scarf,0,.422,0);
    add(f,box(1.332,.078,.74),SNOW,0,.599,0);
    sides(s=>{
      add(f,tube([[-.868,.084,.37*s],[.719,.084,.37*s],[.935,.202,.37*s],[.968,.398,.37*s],[.811,.423,.37*s]],.068,14,6),ICE);
      for(const x of [-.466,.466]) add(f,box(.078,.364,.078),SILVER,x,.226,s*.338);
      add(f,box(.54,.295,.06),SNOW,0,.423,.357*s);
      add(f,cyl(.063,.063,.037,10),scarf,0,.384,.422*s,PI/2);
      add(f,tube([[-.261,.557,.395*s],[0,.381,.395*s],[.261,.557,.395*s]],.021,4,4),blue);
    });
  }],
  dino: ['Tricera Treetop',g=>{
    const f=lift(g), green=paint('79CE32'), jade=paint('098B60'), peach=paint('FF922B');
    around(12,a=>{
      const h=node(f,0,2.768,-.32,0,0,a);
      egg(h,jade,0,.949,0,.426,.618,.263,0,8);
      egg(h,green,0,1.087,.061,.315,.38,.231,0,8);
      add(h,cone(.134,.409,7),IVORY,0,1.655,0);
      sides(s=>pearl(h,SUN,0,1.223,s*.251,.14));
    });
    egg(f,green,0,2.49,.043,1.16,1.19,1.021,0,18);
    egg(f,green,0,2.203,.916,.806,.52,.563,0,16);
    egg(f,IVORY,0,1.945,.937,.688,.324,.477,0,14);
    const grin=Array.from({length:11},(_,i)=>{
      const x=(i-5)*.112,y=2.015+.284*x*x;
      return [x,y,.921+.563*Math.sqrt(1-(x/.806)**2-((y-2.203)/.52)**2)];
    });
    add(f,tube(grin,.028,12,5),ink);
    sides(s=>{
      eye(f,s*.564,2.755,.938,.226);
      egg(f,ink,s*.295,2.326,1.422,.067,.087,.045,s*.342);
      add(f,horn([[s*.562,3.075,.6],[s*.713,3.368,.882],[s*.893,3.813,1.025]],u=>.209*(1-u),8,8),IVORY);
      for(let i=0;i<3;i++)egg(f,jade,s*(.893+.068*i),2.34+.136*(i%2),.666-.084*i,.069);
    });
    add(f,horn([[0,2.522,1.24],[0,2.716,1.369],[0,2.911,1.435]],u=>.149*(1-u),6,7),IVORY);
    for(let i=-1;i<=1;i++)pearl(f,jade,i*.198,3.189-abs(i)*.121,.899+abs(i)*.025,.11-abs(i)*.036);
    burner(f,1.327,.324,OAK); rig(f,.473,.35,.48,.702,.544,2,OAK,.048);
    add(f,cyl(.655,.409,.441,11),WOOD,0,.28,0);
    for(let i=0;i<3;i++) hoop(f,.121+i*.179,.454+i*.098,.081,OAK,12);
    around(9,a=>add(node(f,0,.433,0,0,a),rock(.19,0),jade,0,0,.653,.66,0,0,.712,1.53,.407));
    const eggs=move(f,'swing','z',.108,.619,0,.485,0);
    for(let i=-1;i<=1;i++){
      egg(eggs,i?IVORY:peach,.349*i,.105,i?-.073:.205,.214,.289,.203,-i*.392);
      for(let j=-1;j<=1;j++)egg(eggs,i?peach:SUN,.349*i+.096*j,.129+(j%2)*.083,i?.098:.375,.042);
    }
  }],
  lava: ['Caldera King',g=>{
    const f=lift(g), coal=paint('352134'), iron=paint('634052'), hot=glow('FF3622');
    const p=[[.291,1.24],[.602,1.519],[.991,1.967],[1.193,2.476],[1.122,2.972],[.769,3.39],[.573,3.535]];
    add(f,lathe(p,24),hot);
    // Placche sfalsate con fiumi di magma nelle fughe.
    for(let j=0;j<6;j++)around(12,(a,i)=>{
      const arc=PI/6, o=j%2*.238, q=p.slice(j,j+2);
      const b=lathe([[0,0],[0,1],[0,2],[0,3]],4,a+o,arc),v=b.attributes.position;
      for(let l=0;l<v.count;l++){
        const k=l%4,m=Math.floor(l/4),u=(max(1,Math.min(m,3))-1)/2;
        const A=a+o+.042+u*(arc-.084),t=(k<2?.117:.883)+sin(5*(i+u)+3*j)*.104;
        const [r,y]=q[0],R=r+t*(q[1][0]-r)+(k===0||k===3||!m||m===4?-.028:.054);
        v.setXYZ(l,R*sin(A),y+t*(q[1][1]-y),R*cos(A));
      }
      add(f,flat(b),i%3===j%3?iron:coal);
    });
    hoop(f,3.524,.586,.109,coal,12);
    add(f,cyl(.58,.58,.071,16),SUN,0,3.551,0);
    const blaze=move(f,'bob','y',.067,.86,0,3.422,0);
    around(7,(a,i)=>add(blaze,horn([[.304*sin(a),0,.304*cos(a)],[.435*sin(a),.446,.435*cos(a)],[.684*sin(a),.725+.203*sin(i*4),.684*cos(a)]],u=>.18*(1-u),5,5),LAVA));
    add(blaze,horn([[0,0,0],[0,.492,0],[.198,.838,0],[.041,1.245,0]],u=>.378*(1-u),8,7),SUN);
    sides(s=>{
      const h=node(f,0,2.53,0,0,s<0?PI:0);
      sides(k=>{
        const t=node(h,k*.462,0,1.152,0,k*.418,k*.389);
        add(t,plate([[-.41,.126],[.419,.142],[.19,-.175],[-.191,-.167]],.174,.04),coal);
        add(t,plate([[-.313,.057],[.31,.072],[.148,-.105],[-.143,-.105]],.051),SUN,0,0,.134);
      });
      pearl(h,coal,0,.425,1.179,.224);
      pearl(h,LAVA,0,.425,1.279,.159);
      pearl(h,SUN,0,.425,1.392,.071);
      add(f,horn([[s*1,2.692,0],[s*1.479,2.828,0],[s*1.71,3.248,0],[s*1.64,3.751,0]],u=>.336*(1-u),10,8),coal);
      for(const [x,y,r,a] of [[1.417,2.79,.225,.93],[1.563,2.919,.184,.664],[1.652,3.056,.151,.433]])
        add(node(f,s*x,y,0,0,0,-s*a),torus(r,.037,12,5),r===.184?SUN:LAVA,0,0,0,PI/2);
    });
    burner(f,1.214,.36,coal,LAVA); rig(f,.432,.31,.568,.707,.413,1.917,iron,.057);
    add(f,cyl(.602,.411,.512,10),coal,0,.321,0);
    hoop(f,.105,.427,.059,iron,10); hoop(f,.558,.606,.085,iron,10);
    add(f,cyl(.587,.587,.069,10),LAVA,0,.624,0);
    around(10,a=>pearl(f,SUN,.527*sin(a),.347,.527*cos(a),.091));
    around(6,(a,i)=>{
      const h=node(f,0,.63,0,0,a);
      add(h,crystal(.073,.107+.09*(i%3),5),SUN,0,0,.349);
    });
    around(11,(a,i)=>pearl(blaze,i%2?SUN:LAVA,(.862+i%3*.215)*sin(a),.178+.553*sin(i*7),(.862+i%3*.215)*cos(a),.046+i%3*.019));
  }],
  space: ['Starberry Orbit',g=>{
    const f=lift(g), lilac=paint('A86AFF');
    const planet=node(f,0,2.644,0,.095,0,.328);
    const p=[[.351,-1.303],[.655,-1.049],[.941,-.714],[1.121,-.4],[1.177,-.149],[1.176,.147],[1.098,.449],[.918,.744],[.651,.968],[.348,1.096],[0,1.158]];
    p.slice(1).forEach((q,i)=>add(planet,lathe([p[i],q],32),[ink,violet,lilac,violet,ink,ink,violet,lilac,violet,ink][i]));
    const orbit=move(planet,'spin','y',.072,0);
    hoop(orbit,0,1.629,.084,PINK,36); hoop(orbit,0,1.869,.026,CYAN,36);
    add(orbit,lathe([[1.369,0],[1.604,0]],40),lilac);
    add(orbit,lathe([[1.604,-.023],[1.369,-.023]],40),lilac);
    around(3,(a,i)=>{
      const h=node(orbit,0,0,0,0,a);
      egg(h,[SUN,CYAN,PINK][i],0,0,1.703,.202-i*.029);
      add(h,torus(.242-i*.027,.022,14,4),CYAN,0,0,1.703,1,0,.44);
    },1.157);
    around(12,(a,i)=>{
      const h=node(planet,0,0,0,0,a);
      add(h,star(i%3?.102:.22,.06,4,.32),i%3?SNOW:SUN,0,i%2?.116:-.021,1.187);
      pearl(h,CYAN,.21,.304,1.13,.043);
    });
    around(8,(a,i)=>{
      const h=node(planet,0,0,0,0,a);
      add(h,i%4?star(.128,.069,4):K.moon(.182,.075),SUN,0,.759,.933,-.698,0,.365);
    });
    add(f,star(.322,.119,4,.398),SUN,0,3.966,0);
    sides(s=>pearl(f,violet,0,3.966,s*.097,.088));
    burner(f,1.354,.414,SILVER,CYAN); rig(f,.611,.397,.469,.698,.456,1.981,CYAN);
    add(f,lathe([[0,.029],[.37,.029],[.614,.263],[.895,.349],[.728,.498],[.458,.544],[0,.544]],24),SILVER);
    hoop(f,.341,.862,.051,violet);
    around(12,a=>egg(f,PINK,.831*sin(a),.408,.831*cos(a),.057,.057,.057,0,7));
    const pilot=node(f,0,.718,0);
    egg(pilot,mint,0,0,0,.319,.285,.251);
    sides(s=>{
      eye(pilot,s*.129,.029,.221,.072);
      add(pilot,cone(.058,.206,6),mint,s*.198,.211,0,0,0,-s*.472);
      egg(pilot,mint,s*.248,.314,0,.052);
    });
    add(f,lathe([[.484,.503],[.476,.788],[.419,.968],[.283,1.104],[0,1.175]],18),K.PANE);
  }]
};

