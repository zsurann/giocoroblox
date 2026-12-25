import * as K from './kit.mjs';
const {PI,TAU,sin,cos,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,flat,cut,crystal,rock,paint,glow,GOLD,IVORY,SUN,CYAN,PANE,ICE,SNOW,LAPIS,TURQ,RED,NIGHT,PINK,LAVA}=K;
const ink=paint('171533'), wine=paint('681D37'), mint=glow('63FFCA'), jade=paint('008A78'), plum=paint('512699'), half=PI/2;
const plate=(p,d,b=.012)=>K.extrude(K.shape(p),d,b);
const band=(g,y,r,h,c,n=20)=>add(g,cyl(r,r,h,n),c,0,y);
const hoop=(g,y,r,t,c,n=20)=>add(g,torus(r,t,n,5),c,0,y,0,half);
const sides=[-1,1];
function gems(g,y,r,n,c,s=.095) {
  around(n,a=>add(g,octa(s),c,r*sin(a),y,r*cos(a),0,a,0,1,1.35,.8));
}
function eyes(g,x,y,z,r,c=IVORY) {
  for(const d of sides) {
    add(g,ball(r,9),ink,d*x,y,z,0,0,0,.84,1.18,.65);
    add(g,ball(r*.31,6),c,d*x-.024,y+r*.38,z+r*.54);
  }
}
// Il getto resta continuo mentre i grani descrivono una spirale attorno al collo.
function sand(g,c,l,t=GOLD,small=false) {
  const n=small?12:20;
  add(g,lathe([[.52,-1.22],[.74,-1.12],[.84,-.91],[.82,-.72],[.69,-.51],[.18,-.09],[.14,0],[.18,.09],[.69,.51],[.82,.72],[.84,.91],[.74,1.12],[.52,1.22]],n),PANE);
  add(g,lathe([[.06,.03],[.13,.1],[.64,.54],[.73,.7],[0,.7]],n),c);
  add(g,lathe([[0,-1.22],[.46,-1.22],[.68,-1.09],[.77,-.88],[.72,-.74],[.48,-.71],[0,-.44]],n),c);
  add(g,lathe([[0,-.55],[.15,-.51],[.042,-.4],[.047,.12],[.19,.19],[0,.2]],9),l);
  band(g,0,.21,.115,t,12);
  add(g,lathe([[0,.727],[.64,.727],[.735,.69],[.68,.61]],n),l);
  const h=move(g,'spin','y',.21,0);
  around(small?8:18,(a,i)=>{
    const y=-.6+i%6*.21,r=y>0?y+.17:.2+i%4*.09;
    add(h,octa(.03+i%3*.012),l,r*cos(a*5),y,r*sin(a*5),0,0,0,1,1.6,1);
  });
  if(!small) for(const d of sides) for(const f of sides) {
    const h=node(g,0,0,0,0,f*half-.54,d<0?PI:0);
    add(h,horn([[0,.44,.65],[0,.65,.825],[0,.88,.87],[0,1,.83]],u=>.036*sin(PI*u),6,4),IVORY);
    add(h,octa(.045),IVORY,0,.36,.555);
  }
}
function rim(g,y,r,c,t=GOLD,j=null,n=20) {
  const h=node(g,0,y,0,0,0,y<0?PI:0);
  add(h,lathe([[0,-.13],[r*.88,-.13],[r,-.07],[r,.09],[r*.79,.18],[0,.18]],n),c);
  for(const d of sides) band(h,d*.096,r*(d<0?.97:1.03),.064,t,n);
  if(j) gems(h,.008,r,12,j,.068);
}
export const hourglass={
  base:['Hourglass',g=>{
    const h=node(g,0,1.47); sand(h,K.AMBER,SUN,GOLD,true);
    for(const d of sides) {
      rim(h,d*1.29,1,NIGHT,GOLD,CYAN,12);
      add(h,lathe([[.14,-1.24],[.14,-1.04],[.075,-.91],[.065,.91],[.14,1.04],[.14,1.24]],7),GOLD,d*.93);
      add(h,octa(.145),CYAN,d*.93,0,0,0,0,0,1,1.8,1);
    }
  }],
  grandpa:['Tick Tock Twins',g=>{
    const red=paint('AD2630'),h=node(g,0,2.012);
    sand(h,GOLD,SUN); for(const d of sides) rim(h,d*1.29,.93,red,GOLD,IVORY);
    add(h,torus(1.69,.123,40,8),wine); add(h,torus(1.69,.043,40,5),GOLD,0,0,.113);
    around(36,(a,i)=>add(h,box(.052,i%3?.095:.19,.055),IVORY,1.69*sin(a),1.69*cos(a),.144,0,0,-a));
    for(const d of sides) add(h,cyl(.08,.08,1.6,10),GOLD,d*.949,0,0,0,0,half);
    add(h,torus(.44,.065,24,6),GOLD,0,1.71);
    for(const d of sides) {
      const b=node(h,d*1.07,1.43,0,0,0,-d*.64);
      band(b,.17,.085,.52,GOLD);
      add(b,lathe([[0,.18],[.55,.18],[.52,.33],[.4,.52],[.22,.61],[0,.63]],18),red);
      hoop(b,.2,.54,.053,GOLD); add(b,ball(.105,8),GOLD,0,.65);
      add(h,cyl(.125,.24,.59,10),GOLD,d*.98,-1.64,0,0,0,d*.48);
      const w=move(h,'spin','z',d*.1,0,d*1.46,0,.2);
      add(w,K.gear(.49,12,.15),GOLD); add(h,cyl(.234,.234,.22,14),wine,d*1.46,0,.2,half);
      add(h,cut(.18),SUN,d*1.46,0,.34,half);
      add(h,cyl(.22,.22,.2,12),GOLD,d*1.65,0,-.13,half);
    }
    const m=move(h,'swing','z',.45,2.4,0,1.78);
    band(m,.16,.035,.35,GOLD); add(m,box(.33,.15,.17),wine,0,.36);
  }],
  pirate:['Kraken Curse',g=>{
    const sea=paint('08547C'),h=node(g,0,1.79); sand(h,TURQ,mint);
    rim(h,-1.31,1.06,wine,GOLD,mint); rim(h,1.28,.96,wine);
    add(g,lathe([[0,0],[1.35,0],[1.5,.14],[1.34,.32],[0,.36]],22),sea);
    around(8,a=>{const p=node(g,0,0,0,0,a);
      add(p,horn([[-.6,.15,1.22],[0,.21,1.37],[.46,.46,1.23],[.27,.52,1.2]],u=>.2*(1-u*.9),8,5),TURQ);
    });
    for(const d of sides) {
      for(const f of sides) {
        const p=node(h,0,0,0,0,f<0?PI:0),k=f*d;
        const arm=f<0?node(p):move(p,'swing','z',.055,.42,0,0,0,k);
        const path=[[0,0,0],[.52,.5,-.15],[.61,1.1,-.23],[.26,1.64,-.1],[.36,2,.02],[.64,2.04,.07],[.72,1.81,.12],[.56,1.76,.14]].map(([x,y,z])=>[k*x,y,z]);
        arm.position.set(k*.85,-1.45,f<0?.55:.28);
        arm.scale.setScalar(f<0?.85:1);
        add(arm,horn(path,u=>.29*(1-u)+.037,22,8),RED);
        for(const [i,[x,y,z]] of path.slice(1,6).entries()) add(arm,cyl(.105-i*.012,.118-i*.012,.07,8),IVORY,x,y,z+.26-i*.041,half);
      }
      add(h,horn([[d*.86,1.29,0],[d*.98,.68,-.1],[d*1.27,.14,.032],[d*1.47,-.34,.05]],u=>.105+.079*u,10,7),RED);
      for(let i=0;i<3;i++) add(h,cyl(.145,.145,.068,9),GOLD,d*(.914+i*.027),.91-i*.122,-.08,0,0,d*.216);
    }
    const hat=node(h,0,1.45);
    add(hat,ball(.8,14),ink,0,.14,0,0,0,0,1,.74,.9);
    for(const d of sides) {
      const p=node(hat,0,0,0,0,d<0?PI:0);
      const line=[[-1.31,.5],[-.84,.38],[-.38,.71],[0,.79],[.38,.71],[.84,.38],[1.31,.5]];
      add(p,plate([...line,[.91,-.04],[-.91,-.04]],.18,.04),ink,0,0,.47);
      add(p,tube(line.map(([x,y])=>[x,y,.58]),.057,16,5),GOLD);
      K.skull(p,.6,0,.32,.66,IVORY,ink);
      for(const k of sides) add(p,box(.82,.077,.074),IVORY,0,.28,.607,0,0,k*.46);
    }
  }],
  castle:['Rosebell Keep',g=>{
    const h=node(g,0,1.57), rose=paint('EE2866');
    sand(h,rose,PINK); rim(h,-1.3,1.13,IVORY,GOLD,rose,12); rim(h,1.29,.96,IVORY,GOLD,rose,12);
    band(g,.085,1.27,.17,NIGHT,12);
    function spire(p,s,x,y,z) {
      const a=node(p,x,y,z,0,0,0,s);
      band(a,.32,.34,.7,IVORY,10);band(a,.59,.396,.14,GOLD,10);
      add(a,flat(lathe([[0,.62],[.5,.62],[.28,.99],[.06,1.64],[0,1.7]],10)),NIGHT);
      band(a,.85,.39,.065,rose,10); add(a,octa(.13),GOLD,0,1.65);
      around(5,b=>{
        const w=node(a,0,.28,0,0,b);
        add(w,plate([[-.111,-.2],[-.111,.08],[0,.21],[.111,.08],[.111,-.2]],.065,0),NIGHT,0,0,.33);
        add(w,octa(.072),PINK,0,0,.371,0,0,0,1,2,.6);
      });
    }
    spire(h,1,0,1.42,0);
    const flag=move(h,'swing','y',.43,.6,0,3.03);
    band(flag,.19,.028,.46,GOLD,6);
    add(flag,plate([[0,.4],[.34,.43],[.95,.27],[.65,.17],[.83,.01],[.36,.14],[0,.1]],.05),rose);
    for(const d of sides) {
      spire(h,.62,d*.57,1.39,.14);
      const a=node(h,d*1.21,-1.49);
      add(a,lathe([[0,-.08],[.46,-.08],[.46,.16],[.32,.4],[.25,1.7],[.34,1.94],[0,1.94]],10),IVORY);
      for(const y of [.15,.44,1.91]) band(a,y,y===.15?.475:.364,.1,GOLD,10);
      spire(a,.96,0,1.95,0);
      for(const f of sides) {
        const p=node(a,0,0,0,0,f<0?PI:0);
        add(p,plate([[-.19,1.88],[.19,1.88],[.19,.91],[0,.65],[-.19,.91]],.055),rose,0,0,.32);
        add(p,octa(.14),GOLD,0,1.39,.38,0,0,0,1,1.85,.5);
        add(p,octa(.084),PINK,0,1.39,.45);
      }
    }
    for(const d of sides) {
      const p=node(h,0,-1.21,d*1.16,0,d<0?PI:0);
      for(const k of sides) {
        add(p,octa(.19),jade,k*.31,.04,0,0,0,k*.39,1.42,.64,.45);
        add(p,octa(.13),jade,k*.235,.19,0,0,0,k*.97,1.4,.59,.52);
      }
      around(6,a=>add(p,rock(.119,0),rose,.144*sin(a),.144*cos(a),.05,0,0,a));
      add(p,cut(.13),GOLD,0,0,.13,half);
    }
    around(10,a=>add(h,box(.26,.21,.19),IVORY,.94*sin(a),-1.086,.94*cos(a),0,a));
  }],
  pharaoh:['Scarab Sunrise',g=>{
    const h=node(g,0,1.86); sand(h,GOLD,SUN,jade);
    for(let i=0;i<3;i++){
      const r=2.45-i*.26; add(g,box(r,.16,r),i===1?LAPIS:GOLD,0,.08+.16*i);
    }
    rim(h,-1.29,1.04,LAPIS,GOLD,mint); rim(h,1.29,1.04,LAPIS,GOLD,mint);
    for(const d of sides) {
      const p=node(h,0,0,0,0,d<0?PI:0);
      add(p,flat(lathe([[.24,-1.44],[.16,.99],[0,1.4]],4)),GOLD,1.03,0,0,0,.785);
      for(let i=0;i<6;i++) add(p,box(.265,.075,.27),LAPIS,1.03,-.96+i*.35);
      const w=node(p,1.02,0,0);
      for(let i=0;i<7;i++){
        const f=node(w,0,.36-.135*i,0,0,0,-.78-i*.225),l=1.46-i*.109;
        add(f,plate([[-.115,0],[-.121,l*.78],[0,l],[.121,l*.78],[.115,0]],.142),GOLD);
        add(f,plate([[-.072,.09],[-.076,l*.72],[0,l*.89],[.076,l*.72],[.072,.09]],.2,0),i%2?LAPIS:TURQ);
      }
      add(p,ball(.32,10),jade,1.04,0,0,0,0,0,.87,1.6,.86);
      add(p,octa(.19),mint,1.04,0,.24,0,0,0,1,1.7,.6);
      add(p,octa(.19),mint,1.04,0,-.24,0,0,0,1,1.7,.6);
      if(d>0) for(const k of sides) add(p,horn([[k*.2,1.46,0],[k*.65,1.75,0],[k*.7,2.08,0],[k*.49,2.46,0]],u=>.16*(1-u),10,6),GOLD);
      add(p,ball(.28,10),jade,0,1.52,.64,0,0,0,1,1.35,.72);
      for(const k of sides) add(p,ball(.21,9),TURQ,k*.156,1.46,.797,0,0,k*.24,.68,1.25,.42);
      add(p,octa(.13),SUN,0,1.8,.83);
      for(const k of sides) add(p,tube([[k*.15,1.49,.78],[k*.39,1.61,.71],[k*.39,1.86,.54],[k*.21,1.94,.37]],.041,8,5),GOLD);
    }
    const sun=move(h,'spin','z',.065,0,0,2);
    add(sun,cyl(.505,.505,.18,24),GOLD,0,0,0,half);
    add(sun,ball(.45,16),SUN,0,0,0,0,0,0,1,1,.55);
    around(12,a=>add(sun,octa(.106),GOLD,.526*sin(a),.526*cos(a),0,0,0,-a,1,1.7,.7));
  }],
  ice:['Snowdrop Slide',g=>{
    const h=node(g,0,1.77), blue=paint('2356B7');
    sand(h,SNOW,CYAN,blue); rim(h,-1.29,1.1,blue,ICE); rim(h,1.29,.95,blue,SNOW,CYAN);
    add(g,flat(lathe([[0,0],[1.33,0],[1.53,.25],[1.32,.43],[0,.43]],12)),ICE);
    K.icicles(h,.9,17,1.24);
    gems(h,-1.32,1.108,12,SNOW,.081);
    const path=u=>[(1.29-.37*u)*cos(PI*1.16*u-.46),-1.41+2.87*u,-(1.29-.37*u)*sin(PI*1.16*u-.46)];
    const track=Array.from({length:19},(_,i)=>path(i/18));
    add(h,tube(track,.19,32,7),blue);add(h,tube(track,.17,32,7),SNOW,0,.085);
    for(const d of sides) {
      for(let i=0;i<5;i++) add(h,crystal(.21,1.35-i*.208),i%2?CYAN:ICE,d*(1+i*.075),-1.49,-.48+i*.28,.19*i,0,-d*(.24+i*.12));
    }
    function chick(p,s,x,y,z) {
      const a=node(p,x,y,z,0,0,0,s);
      add(a,ball(.57,14),ink,0,.57,0,0,0,0,1,1.14,.91);
      add(a,ball(.45,12),IVORY,0,.535,.238,0,0,0,1,1.16,.91);
      eyes(a,.198,.705,.592,.09); add(a,cone(.112,.22,6),GOLD,0,.59,.677,half);
      for(const d of sides) {
        add(a,ball(.16,8),GOLD,d*.24,.077,.24,0,0,0,1,.51,1.5);
        add(a,ball(.16,8),ink,d*.596,.46,0,0,0,d*.66,.8,2.06,1);
      }
      hoop(a,1.05,.43,.072,RED,14); add(a,cone(.456,.45,12),RED,0,1.25);
      add(a,ball(.133,8),SNOW,0,1.49);
    }
    chick(move(h,'swing','z',.13,.56,0,1.44),.88,0,0,0);
    const snow=move(h,'spin','y',.065,0);
    around(13,(a,i)=>add(snow,K.star(.075,.026,4,.32),CYAN,1.55*sin(a),i*7%13*.21-1.04,1.55*cos(a),0,a));
  }],
  dino:['Hatchling Hollow',g=>{
    const h=node(g,0,1.81), lime=paint('96DE30'), bark=paint('83402C');
    sand(h,K.AMBER,SUN,bark);
    add(g,flat(lathe([[0,0],[1.35,0],[1.47,.19],[1.21,.49],[0,.49]],14)),bark);
    rim(h,-1.3,1.12,jade,bark,SUN); rim(h,1.3,.98,bark,jade);
    for(const d of sides){
      const p=node(h,0,0,0,0,d<0?PI:0);
      add(p,horn([[1,-1.5,0],[1.31,-.8,-.2],[1.23,.48,-.42],[.75,1.37,-.18]],u=>.24-.13*u,12,7),bark);
      for(let i=0;i<8;i++){
        const b=i*.74,x=1.3-.11*(i/7)**2,z=-.18-i*.032;
        add(p,horn([[x,-.94+i*.226,z],[x+.28*cos(b),-.7+i*.226,z+.28*sin(b)],[x+.5*cos(b),-.78+i*.226,z+.5*sin(b)]],u=>.115*sin(PI*u),6,4),i%2?jade:lime);
      }
      for(let i=0;i<5;i++){
        const a=node(p,1.05,-1.47,0,0,i*1.23,-.46+i*.08);
        add(a,horn([[0,0,0],[0,.56,.23],[0,.76,.82]],u=>.205*sin(PI*u),7,4),i%2?jade:lime);
      }
      for(let i=0;i<6;i++){
        const a=node(p,.84,1.39,0,0,i*1.047);
        add(a,horn([[0,0,0],[0,.27,.49],[0,-.22,1]],u=>.183*sin(PI*u),8,4),i%2?lime:jade);
      }
      for(let i=0;i<3;i++) add(p,ball(.26,9),IVORY,.42+i*.26,-1.42,1.14-i*.16,0,0,-i*.25,.8,1.21,.8);
    }
    const a=move(h,'swing','y',.39,.32,0,1.54);
    add(a,ball(.62,16),lime,0,.42,0,0,0,0,1.09,.94,1);
    add(a,ball(.46,12),lime,0,.24,.454,0,0,0,1.1,.69,.84);
    eyes(a,.339,.587,.457,.158);
    for(const d of sides){
      add(a,ball(.059,7),jade,d*.17,.37,.8);
      add(a,cone(.075,.178,5),IVORY,d*.33,.062,.666,PI);
      for(let i=0;i<3;i++) add(a,octa(.049),jade,d*(.476+i*.049),.372,.497-i*.064);
      add(a,ball(.17,9),lime,d*.57,.112,.52);
    }
    for(let i=0;i<5;i++) add(a,crystal(.156,.37),K.AMBER,0,.42+.48*cos(i*.54),-.49*sin(i*.54),-i*.54);
    add(h,lathe([[0,1.35],[.57,1.4],[.73,1.65]],16),IVORY);
    around(10,(b,i)=>add(h,cone(.259,.27+i%3*.085,4),IVORY,.615*sin(b),1.69,.615*cos(b),.18*cos(b),b,-.18*sin(b)));
  }],
  lava:['The Ember Maw',g=>{
    const h=node(g,0,1.89), coal=paint('30223C'), rust=paint('A22823');
    sand(h,rust,SUN,coal);
    add(g,flat(lathe([[0,0],[1.28,0],[1.42,.18],[1.24,.52],[0,.52]],10)),LAVA);
    around(10,(a,i)=>{
      const p=node(g,0,0,0,0,a);
      add(p,crystal(.465,.57+i%3*.115,5),coal,0,0,1.13,.15);
      add(p,octa(.122),LAVA,0,.22,1.493,0,0,0,1,1.51,.5);
      add(p,cone(.15,.45+i%2*.17,5),IVORY,0,.68,1,-.24);
    });
    rim(h,-1.33,1,coal,rust);
    for(const d of sides){
      const p=node(h,0,0,0,0,d<0?PI:0);
      add(p,flat(horn([[1,-1.6,0],[1.46,-.64,0],[1.36,.49,0],[.8,1.48,0]],u=>.23+.085*cos(u*TAU*3),13,6)),coal);
      for(let i=0;i<4;i++) add(p,crystal(.228,.85-i*.09,5),i%2?rust:LAVA,1.32,-.94+i*.52,0,0,0,-.96);
      for(const k of sides){
        add(p,plate([[0,1.52],[k*.86,1.87],[k*.68,1.49],[k*.32,1.38]],.15),SUN,0,0,.97);
        add(p,plate([[0,1.54],[k*.94,1.85],[k*1.13,2.15],[k*.38,1.97],[0,1.75]],.19),rust,0,0,1.02);
        add(p,cone(.155,.57,6),IVORY,k*.68,.994,.714,PI,0,-k*.18);
      }
      add(p,octa(.21),SUN,0,1.88,1.19,0,0,0,1,1.65,.47);
      add(p,flat(horn([[.8,1.66,0],[1.43,1.88,0],[1.65,2.33,0],[1.56,2.83,0]],u=>.404*(1-u),10,7)),IVORY);
    }
    add(h,flat(lathe([[0,1.12],[.98,1.12],[1.21,1.44],[1.17,1.81],[.85,2],[0,2]],10)),coal);
    const f=move(h,'spin','y',.14,0);
    around(9,(a,i)=>add(f,crystal(.225,.53+.32*(i%3)),i%2?SUN:LAVA,.49*sin(a),1.93,.49*cos(a),.46*cos(a),0,-.46*sin(a)));
    add(f,crystal(.38,1.23),SUN,0,1.92);
  }],
  space:['Stardust Express',g=>{
    const h=node(g,0,2.22), p=node(h,0,0,0,0,0,-.23);
    sand(p,plum,PINK,CYAN);
    for(const d of sides) {
      rim(p,1.31*d,1,NIGHT,CYAN,PINK);
      const a=node(p,0,1.43*d,0,0,0,d<0?PI:0);
      add(a,lathe([[0,0],[.86,0],[.72,.17],[.41,.31],[0,.36]],20),plum);
      hoop(a,.19,.67,.044,GOLD);
      if(d>0) add(a,K.star(.165,.13),SUN,0,.398);
    }
    add(g,lathe([[0,0],[1.14,0],[1.31,.13],[1.19,.24],[.65,.4],[0,.4]],24),NIGHT);
    hoop(g,.152,1.28,.039,PINK);gems(g,.293,1.06,16,CYAN);
    const a=node(h,0,0,0,.27,0,.49);
    hoop(a,0,2.66,.046,GOLD,48);hoop(a,0,2.38,.023,PINK,44);
    const m=move(a,'spin','y',.058,0);
    around(3,(b,i)=>{
      const q=node(m,2.66*sin(b),0,2.66*cos(b),0,b,.46);
      add(q,ball(i?.26:.38,14),[GOLD,CYAN,PINK][i]);
      if(!i) hoop(q,0,.514,.042,CYAN);
    },1.04);
    const b=node(h);
    add(b,torus(1.94,.044,48,5),plum);
    around(12,(a,i)=>add(b,K.star(i%3?.088:.14,.055,4,.38),i%3?CYAN:SUN,1.94*cos(a),1.94*sin(a),0,0,0,a));
  }]
};
