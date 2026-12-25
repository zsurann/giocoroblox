import * as K from './kit.mjs';
const {PI,sin,cos,sqrt,add,node,move,around,ball,box,cyl,cone,torus,octa,lathe,tube,horn,extrude,shape,rock,flat,paint,GOLD,IVORY,SNOW,TURQ,CYAN,PANE,SUN,NIGHT,LAVA,LAPIS,ICE,PINK,star,crystal}=K;
const ink=paint('151636'), wine=paint('682133'), pine=paint('097268'), coral=paint('F53156'), grape=paint('6022A4');
const pair=[-1,1], plate=(p,d,b=.015)=>extrude(shape(p),d,b);
const orb=(g,c,x,y,z,w,h=w,t=w,n=10)=>add(g,ball(1,n),c,x,y,z,0,0,0,w,h,t);
const rim=(g,c,y,r,t=.05,n=24)=>add(g,torus(r,t,n,5),c,0,y,0,PI/2);
const turn=(g,n,f,a=0)=>around(n,(u,i)=>f(node(g,0,0,0,0,u),i),a);
const gem=(g,c,x,y,z,r)=>add(g,octa(r),c,x,y,z,0,0,0,1,1.42,.7);
function globe(g,c=SNOW,n=30,count=34){
  const p=Array.from({length:n/2+1},(_,i)=>{const a=-.84+2.411*i/(n/2);return [1.52*cos(a),1.86+1.52*sin(a)]});
  p.at(-1)[0]=0; add(g,lathe(p,n),PANE);
  for(const [a,b,l] of [[-.77,.44,.46],[-.77,.27,.08],[1.46,-.37,.33],[2.64,.4,.48]]){
    const h=node(g,0,1.86,0,0,a);
    add(h,horn(Array.from({length:5},(_,i)=>[0,1.55*sin(b+l*i/4),1.55*cos(b+l*i/4)]),u=>.044*sin(PI*u)**.6,5,4),c);
  }
  const s=move(g,'spin','y',.055,0,0,1.86,0);
  around(count,(a,i)=>{const y=(i*1.354%2.19)-.91,r=sqrt(1.405**2-y*y);gem(s,c,r*cos(a),y,r*sin(a),.018+.025*(i%5)/4)});
}
function drum(g,c,t,j){
  add(g,lathe([[0,0],[1.18,0],[1.33,.1],[1.32,.21],[1.16,.32],[1.12,.56],[1.23,.69],[1.17,.77],[0,.77]]),c);
  rim(g,t,.18,1.3,.055);rim(g,t,.7,1.2,.06);
  turn(g,16,(h,i)=>gem(h,i%2?t:j,0,.44,1.16,i%2?.05:.105));
}
function eyes(g,x,y,z,r,d=ink,c=SNOW){
  for(const s of pair){
    orb(g,d,s*x,y,z,r,1.23*r,.56*r);
    orb(g,c,s*x-.28*r,y+.47*r,z+.5*r,.32*r,.32*r,.17*r,6);
    orb(g,c,s*x+.34*r,y-.42*r,z+.5*r,.15*r,.15*r,.1*r,6);
  }
}
function wing(g,x,y,z,c,t,s=1){
  for(const d of pair){
    const h=node(g,x*d,y,z,0,d<0?PI:0,0,s);
    for(let i=0;i<3;i++){
      const k=node(h,0,-i*.12,d*i*.056,0,0,-i*.32);
      add(k,plate([[0,-.13],[.5,-.06],[1-i*.09,.52],[.44,.29],[0,.24]],.14,.024),i===1?t:c);
    }
  }
}
export const world={
base:['Snow Globe',g=>{
  globe(g,SNOW,16,18);
  add(g,lathe([[0,0],[1.15,0],[1.27,.09],[1.1,.56],[1.2,.72],[0,.72]],16),coral);
  rim(g,GOLD,.66,1.17,.067,16);rim(g,GOLD,.12,1.23,.045,16);
  turn(g,12,h=>gem(h,SUN,0,.38,1.17,.082));
  orb(g,SNOW,0,.76,0,1.1,.2,1.1,10);
  for(const d of pair)K.tree(g,d*.77,.84,-.28,d<0?1.53:1.23,pine,ink);
  orb(g,SNOW,0,1.34,.14,.59,.59,.55,9);orb(g,SNOW,0,2.05,.14,.47,.45,.46,10);
  for(const d of pair)orb(g,ink,d*.18,2.1,.568,.057,.076,.05,7);
  add(g,cone(.096,.38,7),SUN,0,2,.73,PI/2,0,-.3);
  for(let i=0;i<2;i++)add(g,octa(.08),ink,0,1.23+.23*i,.69);
  for(const d of pair)add(g,cyl(.027,.045,.55,5),ink,d*.656,1.499,.147,0,0,-d*.96);
  const h=node(g,0,2.39,.14,0,0,-.17);
  add(h,lathe([[0,0],[.56,0],[.56,.075],[.35,.08],[.39,.5],[0,.5]],12),ink);
  add(h,cyl(.38,.37,.12,12),coral,0,.16,0);gem(h,SUN,0,.16,.39,.08);
  rim(node(g,0,0,.14),coral,1.75,.39,.105,12);add(g,box(.18,.53,.11),coral,.29,1.53,.62,0,0,.27);
}],
grandpa:['Ticktock Town',g=>{
  globe(g,IVORY);drum(g,wine,GOLD,SUN);
  for(const d of pair){
    const b=node(g,d*.91,3.04,0,0,0,-d*.63);
    add(b,cyl(.084,.084,.36,8),wine);
    add(b,lathe([[0,.11],[.57,.11],[.57,.2],[.47,.39],[.29,.51],[0,.54]],16),GOLD);
    add(b,cyl(.178,.21,.084,10),GOLD,0,-.018,0);rim(b,wine,.21,.55,.035,16);orb(b,GOLD,0,.56,0,.105);
    add(g,K.gear(.39,10,.09),GOLD,d*1.22,.5,.05,0,d*.36,0);
  }
  add(g,tube([[-.81,3.18,0],[-.55,3.66,0],[0,3.84,0],[.55,3.66,0],[.81,3.18,0]],.064,16,6),GOLD);
  const t=node(g,0,.77,-.19,0,.22);
  add(t,box(.82,1.5,.82),wine,0,.75,0);
  for(const y of [.1,.69,1.51])add(t,box(.97,.09,.97),GOLD,0,y);
  add(t,flat(lathe([[.81,1.55],[.39,1.84],[.23,2.17],[0,2.39]],4)),pine,0,0,0,0,PI/4);
  add(t,flat(lathe([[.469,1.801],[.345,1.906]],4)),GOLD,0,0,0,0,PI/4);
  orb(t,SUN,0,2.36,0,.087);
  turn(t,4,h=>{
    for(const d of pair)add(h,box(.066,1.42,.075),GOLD,d*.39,.8,.41);
    add(h,cyl(.4,.4,.09,20),GOLD,0,1.1,.45,PI/2);
    add(h,cyl(.337,.337,.07,20),IVORY,0,1.1,.51,PI/2);
    around(12,a=>add(h,box(.03,.064,.03),wine,.28*sin(a),1.1+.28*cos(a),.555,0,0,-a));
    add(h,box(.055,.22,.045),ink,-.065,1.17,.58,0,0,.75);
    add(move(h,'spin','z',-.16,0,0,1.1,.61),box(.038,.28,.035),ink,0,.104,0);
    orb(h,coral,0,1.1,.64,.057,.057,.04,7);
    add(h,box(.21,.48,.08),SUN,0,.37,.43);
  });
  turn(g,7,(h,i)=>{
    const v=node(h,0,.77,.775,0,0,0,i%2?.84:1);
    add(v,box(.48,.47,.41),IVORY,0,.23,0);
    add(v,plate([[-.31,0],[0,.32],[.31,0]],.53),i%2?pine:coral,0,.46,0);
    add(v,box(.098,.295,.104),wine,.134,.571,-.096);
    add(v,box(.135,.31,.06),wine,0,.16,.21);
    for(const d of pair){
      add(v,box(.094,.15,.05),SUN,d*.157,.29,.211);
      add(v,box(.051,.174,.14),wine,d*.24,.266,0);
      add(v,box(.06,.124,.095),SUN,d*.251,.266,0);
    }
  },.42);
}],
pirate:['Kraken Cove',g=>{
  globe(g,IVORY);drum(g,ink,GOLD,TURQ);
  orb(g,TURQ,0,.79,0,1.11,.17,1.11,16);
  for(const d of pair){
    const h=node(g,0,0,0,0,d<0?PI:0);
    add(h,horn([[.73,.35,.65],[1.44,.5,.51],[1.89,1.09,.23],[1.93,1.77,0],[1.88,2.33,0],[1.645,2.51,0],[1.56,2.27,.08]],u=>.265*(1-u)**.68,22,8),grape);
    for(const [x,y,r,z] of [[1.1,.41,.115,.8],[1.43,.56,.106,.7],[1.69,.79,.095,.55],[1.86,1.11,.085,.38],[1.96,1.45,.065,.23],[1.93,1.73,.065,.152],[1.95,2,.055,.119],[1.87,2.33,.041,.087]])orb(h,PINK,x,y,z,r,r,.063,7);
  }
  for(const d of pair)for(const [x,y,r,z] of [[1.85,1.11,.081,.067],[1.96,1.45,.076,-.053],[1.93,1.73,.062,-.154],[1.95,2,.051,-.119],[1.87,2.33,.041,-.087]])orb(g,PINK,d*x,y,z*d,r,r,.058,7);
  const b=move(g,'swing','z',.075,.34,0,1.02,0);
  add(b,plate([[-1,.42],[-.73,-.08],[.48,-.14],[.83,.1],[1.12,.54],[.52,.32],[-.58,.28]],.64,.045),wine);
  for(const d of pair){
    add(b,tube([[-1,.42,d*.36],[-.47,.29,d*.36],[.55,.33,d*.36],[1.12,.54,d*.36]],.047,9,5),GOLD);
    for(let i=-2;i<=2;i++)orb(b,GOLD,i*.29,.126,.36*d,.077,.077,.042,7);
  }
  for(const [x,s] of [[-.62,.66],[.21,1]]){
    const h=node(b,x,.31,0,0,0,0,s);
    add(h,cyl(.034,.057,1.72,8),GOLD,0,.86,0);
    for(const [y,w,l] of [[.13,.98,.76],[.99,.71,.46]]){
      add(h,cyl(.041,.041,w+.18,7),GOLD,0,y+l,0,0,0,PI/2);
      for(const d of pair)for(const f of pair)add(h,box(.081,l,.046),IVORY,d*w*.322,y+l/2,.07+f*.113,0,0,d*.087);
      add(h,plate([[-w/2,0],[0,.075],[w/2,0],[w*.41,l],[-w*.41,l]],.16,.025),coral,0,y,.07);
    }
    add(h,plate([[0,0],[-.63,-.06],[-.49,.09],[-.66,.21],[0,.28]],.055),ink,0,1.49,0);
    gem(h,GOLD,-.25,1.6,.04,.08);
    if(x>0)for(const d of pair)K.skull(h,.56,0,.47,d>0?.222:-.11,IVORY,ink).rotation.y=d<0?PI:0;
  }
  for(const d of pair)for(let i=-2;i<=2;i++)add(g,rock(.22,0),IVORY,i*.37,.91,d*(.56-.05*i*i),0,.3,0,1,.58,.7);
}],
castle:['Cloudbell Keep',g=>{
  globe(g,SNOW);drum(g,grape,GOLD,PINK);wing(g,1.03,.76,0,SNOW,GOLD,1.14);
  turn(g,12,(h,i)=>orb(h,SNOW,0,.84,.92,.34,i%2?.22:.31,.31,8));
  const h=move(g,'bob','y',.065,.34,0,1.05,0);
  add(h,cyl(.94,.51,.35,10),grape,0,-.04,0);
  add(h,cyl(.98,.96,.09,10),GOLD,0,.14,0);
  for(const [x,z,y,r] of [[0,-.23,1.22,.38],[-.62,-.11,.82,.24],[.62,-.11,.82,.24],[-.45,.48,.53,.205],[.45,.48,.53,.205]]){
    const t=node(h,x,.16,z);
    add(t,cyl(r,r*1.07,y,12),IVORY,0,y/2,0);
    for(const v of [y-.04,.07])add(t,cyl(r*1.19,r*1.19,.08,12),GOLD,0,v,0);
    add(t,flat(lathe([[r*1.4,y],[r*.79,y+r*.63],[0,y+r*2.08]],12)),z>0?grape:coral);
    orb(t,SUN,0,y+r*2.08,0,.068,.068,.068,7);
    turn(t,5,k=>{
      add(k,plate([[-.076,0],[.076,0],[.076,.19],[0,.28],[-.076,.19]],.058,0),grape,0,y-.41,r);
      gem(k,PINK,0,y-.28,r+.045,.057);
    });
  }
  for(const d of pair)add(h,box(.079,.82,.071),GOLD,d*.18,.623,-.557);
  add(h,box(.86,.63,.61),IVORY,0,.48,.34);
  add(h,plate([[-.23,0],[.23,0],[.23,.34],[0,.59],[-.23,.34]],.13),grape,0,.17,.67);
  add(h,K.heart(.125,.06),PINK,0,.695,-.63);
  add(h,K.heart(.138,.08),PINK,0,.44,.76);
  for(let i=-2;i<=2;i++)add(h,box(.11,.15,.14),GOLD,i*.18,.83,.59);
  add(g,cyl(.34,.25,.18,12),GOLD,0,3.4,0);
  turn(g,6,k=>{add(k,cone(.156,.35,4),GOLD,0,3.61,.245,.34);gem(k,PINK,0,3.77,.31,.055)});
}],
pharaoh:['Sun Jackal',g=>{
  globe(g,SUN);
  add(g,flat(lathe([[0,0],[1.56,0],[1.56,.15],[1.28,.29],[1.15,.7],[0,.78]],8)),LAPIS,0,0,0,0,PI/8);
  for(const [y,r] of [[.14,1.59],[.3,1.32],[.69,1.24]])add(g,cyl(r-.04,r,.09,8),GOLD,0,y,0,0,PI/8);
  turn(g,8,h=>{for(let i=-2;i<=2;i++)add(h,box(.095,.36,.08),i?GOLD:CYAN,i*.17,.495,1.135,-.31,0,i*.07)});
  for(const d of pair){
    const h=node(g,0,0,0,0,d<0?PI:0);
    for(let i=0;i<5;i++){
      const f=node(h,1.03,.39,d*(-.15+i*.061),0,0,i*.174);
      add(f,plate([[0,0],[.89-i*.08,.18],[1.15-i*.08,.47],[.1,.25]],.16),i%2?TURQ:GOLD);
    }
  }
  const a=node(g,0,0,0,0,.23);
  add(a,lathe([[0,.76],[.91,.76],[.97,1.04],[.53,1.48],[0,1.5]],18),LAPIS);
  for(let i=0;i<4;i++)rim(a,i%2?TURQ:GOLD,1.07+i*.12,.94-i*.122,.068,18);
  gem(a,SUN,0,1.24,.91,.21);
  for(const d of pair){
    const h=node(a,.46*d,1.92,0,0,0,-d*.28);
    add(h,plate([[-.29,0],[.29,0],[.21,.72],[0,1.11],[-.21,.72]],.25,.05),ink);
    add(h,plate([[-.17,.14],[.17,.14],[0,.98]],.065),GOLD,0,0,.186);
    add(h,plate([[-.105,.23],[.105,.23],[0,.78]],.05),coral,0,0,.24);
    for(let i=0;i<6;i++)add(a,box(.36,.154,.58),i%2?GOLD:LAPIS,d*(.79-i*.039),1.32+i*.15,-.21,0,0,d*.25);
  }
  orb(a,ink,0,1.97,0,.73,.63,.62,16);orb(a,ink,0,1.74,.56,.41,.31,.53,14);
  orb(a,GOLD,0,1.85,1.035,.2,.114,.092);
  for(const d of pair){
    const e=node(a,d*.369,2.035,.505,0,d*.48,d*.24);
    add(e,octa(.213),GOLD,0,0,0,0,0,0,1,.66,.43);
    add(e,octa(.16),CYAN,0,0,.055,0,0,0,1,.58,.38);
    gem(e,ink,0,0,.117,.053);
  }
  rim(a,GOLD,2.31,.593,.065);gem(a,CYAN,0,2.32,.65,.13);
  const s=move(g,'spin','z',.074,0,0,2.73,-.22);
  orb(s,SUN,0,0,0,.308,.308,.13,14);add(s,torus(.37,.034,18,5),GOLD);
  around(12,u=>gem(s,GOLD,.45*sin(u),.45*cos(u),0,.044));
}],
ice:['Polar Pebble',g=>{
  globe(g,SNOW,30,51);
  add(g,flat(lathe([[0,0],[1.29,0],[1.42,.21],[1.12,.55],[1.2,.76],[0,.76]],12)),LAPIS);
  rim(g,CYAN,.21,1.39);rim(g,SNOW,.73,1.2,.094);
  K.icicles(g,1.23,22,.74);
  turn(g,12,h=>gem(h,CYAN,0,.42,1.29,.1));
  for(const d of pair)for(let i=0;i<4;i++)add(g,crystal(.25,1.71-i*.22),i%2?CYAN:ICE,d*(1.13-.06*i),.27,-.49+.32*i,.07,0,-d*(.27+i*.17));
  orb(g,SNOW,0,.83,0,1.14,.23,1.14,16);
  for(const d of pair)orb(g,GOLD,d*.28,1.06,.36,.24,.118,.32);
  const p=move(g,'swing','z',.089,.38,0,1.13,0);
  orb(p,ink,0,.47,0,.65,.68,.56,14);orb(p,SNOW,0,.44,.18,.555,.58,.47,14);
  for(const d of pair)orb(p,ink,d*.729,.52,0,.184,.468,.21).rotation.z=-d*.85;
  orb(p,ink,0,1.115,0,.756,.677,.67,16);
  for(const d of pair)orb(p,SNOW,d*.243,1.08,.37,.396,.429,.334,12);
  eyes(p,.298,1.1,.696,.128);add(p,octa(.171),GOLD,0,.97,.749,0,0,0,1,.69,1.15);
  rim(p,coral,.745,.602,.13);add(p,box(.207,.55,.132),coral,.32,.51,.636,0,0,.43);
  add(p,box(.222,.082,.15),SNOW,.398,.337,.639,0,0,.43);
  const cap=node(p,0,1.546,0,0,0,-.18);
  add(cap,lathe([[.664,0],[.555,.21],[.32,.4],[0,.474]],16),coral);
  rim(cap,coral,0,.62,.103,18);orb(cap,SNOW,0,.5,0,.154);
  add(cap,star(.113,.044),CYAN,0,.12,.65);
}],
dino:['Ferny First Steps',g=>{
  const green=paint('74DB38'),egg=paint('FFF0BC');
  globe(g,SUN);drum(g,pine,green,SUN);
  turn(g,9,(h,i)=>{
    add(h,horn([[0,.18,1],[.08,.51,1.45],[.24,.98,1.6],[.37,1.24+i%3*.18,1.5]],u=>.286*sin(PI*u)**.7,7,5),i%2?pine:green);
    add(h,tube([[0,.25,1.12],[.08,.51,1.72],[.22,.96,1.81],[.34,1.19+i%3*.18,1.58]],.026,5,4),SUN);
    orb(h,coral,.31,.39,1.31,.143,.17,.143,6);
  },.22);
  add(g,lathe([[0,.722],[.53,.8],[.784,1.05],[.862,1.375],[.72,1.375],[.68,1.06],[0,1]],10),egg,0,0,0,0,PI/10);
  turn(g,10,(h,i)=>{
    add(h,plate([[-.269,0],[.269,0],[.109,.166+i%3*.079]],.12),egg,0,1.337,.766,.103);
    add(h,rock(.114,0),GOLD,.05,1.2,.791);
  });
  turn(g,2,h=>add(h,tube([[.125,1.542,.852],[-.081,1.375,.851],[.042,1.29,.82],[-.122,1.141,.799]],.032,5,4),pine),.628);
  const a=move(g,'swing','y',.29,.27,0,1.44,0);
  orb(a,green,0,.37,0,.59,.6,.52,12);
  orb(a,green,0,.863,-.06,.79,.693,.66,13);
  for(let i=0;i<5;i++){
    const f=node(a,0,.85,-.06,-i*.6);
    add(f,cone(.19,.42,7),coral,0,.706,0);
  }
  orb(a,green,0,.651,.55,.64,.332,.479,12);
  orb(a,egg,0,.511,.54,.532,.25,.411,12);
  eyes(a,.395,1.085,.489,.17,ink,egg);
  for(const d of pair){
    orb(a,pine,d*.209,.752,.989,.052,.068,.033,7);
    orb(a,green,d*.444,.268,.705,.198,.154,.2);
    for(let i=-1;i<=1;i++)add(a,cone(.048,.132,5),egg,d*.444+i*.092,.243,.891,2.18);
    for(let i=0;i<3;i++)orb(a,pine,d*.74,.878-i*.085,.145-i*.146,.059,.068,.078,6);
    K.palm(g,d*.579,.825,-.588,.66,pine,GOLD).rotation.y=d>0?0:PI;
  }
}],
lava:['Emberwing',g=>{
  const coal=paint('30213D'),red=paint('BC1034');
  globe(g,SUN);add(g,cyl(1.12,1.31,.78,12),LAVA,0,.39,0);
  turn(g,12,(h,i)=>{
    add(h,plate([[-.35,0],[.35,0],[.28,.47],[.06,.85+i%3*.11],[-.27,.53]],.32,.024),coal,0,.035,1.24,-.29);
    gem(h,i%2?LAVA:SUN,0,.335,1.35,.106);
  });
  for(const d of pair){
    const h=node(g,0,0,0,0,d<0?PI:0);
    add(h,horn([[.84,.24,0],[1.58,.57,0],[1.86,1.22,0],[1.765,2.05,0]],u=>.378*(1-u)**.77,12,7),coal);
    add(h,horn([[1.19,.41,.33*d],[1.59,.72,.273*d],[1.79,1.28,.161*d],[1.77,1.92,.044*d]],u=>.073*(1-u),9,5),LAVA);
  }
  add(g,flat(lathe([[1.14,.72],[.73,.97],[.425,1.44],[0,1.44]],11)),coal);
  rim(g,LAVA,1.428,.43,.082,14);
  turn(g,7,h=>add(h,tube([[0,1.44,.41],[.08,1.2,.62],[-.067,1,.74],[.12,.78,1.06]],.053,6,5),LAVA));
  add(g,cyl(.396,.39,.055,16),SUN,0,1.449,0);
  rim(g,LAVA,.082,1.399,.054);
  const b=move(g,'bob','y',.106,.43,0,2.04,0);
  for(const d of pair){
    const w=node(b,.179*d,0,0,0,d<0?PI:0,0,.935);
    const fan=[[0,.34],[.53,.48],[.919,.777],[.819,.407],[.69,.269],[1.25,.34],[.979,.027],[.745,-.064],[1.183,-.173],[.789,-.381],[.579,-.336],[.886,-.591],[.424,-.572],[.092,-.322],[0,-.15]];
    add(w,plate(fan,.137,.017),red);
    for(const j of pair){
      add(w,plate(fan,.043,.009),LAVA,0,0,j*.093,0,0,0,.884);
      for(const [x,y,u,v] of [[.696,.516,.284,.234],[.989,.211,.357,.082],[.936,-.204,.337,-.071],[.683,-.492,.281,-.223]])
        add(w,plate([[.085,.024],[u,v+.065],[x,y],[u,v-.065]],.036,0),SUN,0,0,j*.129);
    }
  }
  for(const d of pair)add(b,horn([[0,.13,0],[d*.164,-.274,-.119],[d*.36,-.511,-.15],[d*.292,-.69,-.14]],u=>.136*(1-u),9,6),red);
  add(b,horn([[0,.26,.18],[0,-.12,.11],[-.12,-.39,.02],[.07,-.82,0]],u=>.316*(1-u),10,9),LAVA);
  orb(b,red,0,.295,.226,.386,.391,.353,14);
  for(let i=-1;i<=1;i++)add(b,cone(.134,i?.414:.65,6),LAVA,i*.13,.679,.1,-.34,0,-i*.47);
  eyes(b,.158,.324,.539,.105,ink,SUN);add(b,octa(.153),SUN,0,.193,.616,0,0,0,1,.77,1.23);
  add(b,star(.171,.06,4),SUN,0,-.11,.422);
}],
space:['Cosmic Whiskers',g=>{
  globe(g,CYAN);
  add(g,lathe([[0,0],[.85,0],[.97,.21],[1.63,.38],[1.64,.54],[1.13,.82],[0,.82]]),NIGHT);
  rim(g,PINK,.47,1.633,.054);rim(g,CYAN,.12,.929,.044);
  rim(g,grape,.365,1.596,.055);rim(g,CYAN,.78,1.19,.041);
  const s=move(g,'spin','y',.096,0);
  turn(s,14,h=>orb(h,CYAN,0,.655,1.436,.089,.068,.094,7));
  const r=node(g,0,1.85,0,.388,0,.433);
  rim(r,grape,0,1.89,.107,36);rim(r,PINK,0,2.05,.032,36);
  const m=move(r,'spin','y',.056,0);
  orb(m,CYAN,1.92,0,0,.21);add(m,star(.26),CYAN,-1.92,0,0);
  const h=move(g,'bob','y',.102,.29,0,1.956,0);
  add(h,K.moon(1.025,.207),SUN,-.14,.055,-.327,0,0,.648);
  for(const [x,y] of [[-.81,.184],[-.692,-.367],[-.448,-.622]])add(h,star(.092,.051,4),PINK,x,y,-.457);
  const p=node(h,.152,-.27,.24,0,0,-.16);
  orb(p,IVORY,0,0,0,.456,.526,.394,12);
  add(p,horn([[.28,-.22,0],[.794,-.272,0],[.99,.03,0],[.81,.199,0],[.746,.077,0]],u=>.126-.055*u,14,7),IVORY);
  rim(p,grape,.21,.451,.092,16);gem(p,PINK,0,.171,.508,.131);
  for(const d of pair){
    orb(p,IVORY,d*.338,-.296,.248,.169,.199,.215);
    const e=node(p,d*.415,.911,0,0,0,-.296*d);
    add(e,cone(.274,.563,6),IVORY);
    add(e,plate([[-.146,-.117],[.146,-.117],[0,.176]],.054),PINK,0,0,.146);
  }
  for(const d of pair)orb(p,IVORY,d*.226,-.111,.366,.116,.164,.102,8);
  orb(p,IVORY,0,.587,0,.666,.544,.505,16);
  eyes(p,.257,.57,.465,.134,NIGHT,IVORY);
  add(p,octa(.085),PINK,0,.457,.516,0,0,0,1,.674,.68);
  for(const d of pair)for(let i=0;i<2;i++)add(p,box(.26,.031,.04),grape,d*.521,.422-.083*i,.351,0,d*.57,d*(.127-i*.3));
  for(const [x,y,k] of [[.73,.81,.173],[-.25,1,.122],[.972,-.489,.11]])add(h,star(k,.071,4),PINK,x,y,0);
}]
};
